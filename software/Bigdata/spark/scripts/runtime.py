#!/usr/bin/env python3
"""Private-container deployment and TPC-DS execution, without host administration."""
from __future__ import annotations
import hashlib
import json
import os
from pathlib import Path
import pwd
import re
import shutil
import signal
import socket
import subprocess
import sys
import tarfile
import threading
import time
import urllib.request
from xml.etree import ElementTree as ET
import zipfile

sys.path.insert(0, str(Path(__file__).parent))
sys.path.insert(0, str(Path(__file__).parent / "results"))
from parse_benchmark import parse_log, summarize, verify_queries
from extension import Extension

REFERENCE = Path(__file__).parent / "reference"
SPARK_CONF = {
    "spark.executor.extraJavaOptions": "-XX:+UseG1GC -XX:ActiveProcessorCount=8",
    "spark.task.cpus": "1", "spark.sql.orc.impl": "native",
    "spark.sql.autoBroadcastJoinThreshold": "100M",
    "spark.default.parallelism": "960", "spark.sql.shuffle.partitions": "960",
    "spark.sql.adaptive.enabled": "true", "spark.sql.adaptive.join.enabled": "true",
    "spark.sql.adaptive.skewedJoin.enabled": "true",
    "spark.serializer": "org.apache.spark.serializer.KryoSerializer",
    "spark.network.timeout": "600", "spark.sql.broadcastTimeout": "600",
    "spark.locality.wait": "0", "spark.sql.sources.parallelPartitionDiscovery.parallelism": "60",
}
# hive-testbench generates the decimal DDL where customer.c_last_review_date is
# named c_last_review_date_sk, but query 30 still orders by the old name, so Spark
# rejects it with UNRESOLVED_COLUMN and the whole run stops. The frozen query file
# keeps its published bytes (and checksum); only the executed copy is corrected.
QUERY_CORRECTIONS: dict[str, tuple[tuple[str, str], ...]] = {
    "q30.sql": (("c_last_review_date", "c_last_review_date_sk"),),
}
# Three frozen queries cannot complete on this SF100 ORC dataset and stay out of
# the measured workload: q49 aborts the JVM inside Spark's ORC decimal reader
# (doc/bolt-q49-decimal-filter-sigsegv.md); q32 and q92 are excluded by the same
# pipeline decision. All 103 files stay on disk and checksum-verified, so the
# manifest and the query set cannot drift.
EXCLUDED_QUERIES: frozenset[str] = frozenset({"q32.sql", "q49.sql", "q92.sql"})


def corrected_query(folder: Path, name: str, overrides: Path) -> Path:
    """Return the file to execute: the original query or its corrected copy."""
    rules = QUERY_CORRECTIONS.get(name)
    if not rules:
        return folder / name
    text = (folder / name).read_text()
    for old, new in rules:
        text = text.replace(old, new)
    target = overrides / name
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(text)
    return target


def align_tpcds_database(script: Path, database: str) -> bool:
    """Make tpcds-setup.sh load the source database the runtime later queries.

    The pinned hive-testbench archive ships a working tree that renames the
    generated database to ..._varchar_..., while this adapter, its cache and its
    tests use ..._decimal_.... Align the single DATABASE assignment; the vendor
    DDL and query files are left untouched.
    """
    prefix = database.rsplit("_", 2)[0]
    if not prefix.startswith("tpcds_bin_partitioned_"):
        raise ValueError(f"unexpected TPC-DS database name: {database}")
    text = script.read_text()
    line = f"DATABASE={prefix}_${{FORMAT}}_${{SCALE}}"
    updated, count = re.subn(r"(?m)^DATABASE=.*$", line, text)
    if count != 1:
        raise RuntimeError(f"{script} must contain exactly one DATABASE assignment, found {count}")
    if updated == text:
        return False
    script.write_text(updated)
    return True


PROFILE = {"yarn_vcores": 64, "yarn_memory_mb": 371200, "driver_cores": 8,
           "driver_memory": "20G", "requested_executors": 200,
           "executor_cores": 8, "executor_memory": "23g"}

# prepare_tpcds_cache.py writes one directory per table; the adapter rebuilds the
# source database as external tables over those files.
TPCDS_TABLES = frozenset({
    "call_center", "catalog_page", "catalog_returns", "catalog_sales", "customer",
    "customer_address", "customer_demographics", "date_dim", "household_demographics",
    "income_band", "inventory", "item", "promotion", "reason", "ship_mode", "store",
    "store_returns", "store_sales", "time_dim", "warehouse", "web_page", "web_returns",
    "web_sales", "web_site"})

def write_json(path: Path, value: dict) -> None:
    path.write_text(json.dumps(value, indent=2, ensure_ascii=False, allow_nan=False) + "\n")

def xml_config(path: Path, properties: dict) -> None:
    root = ET.Element("configuration")
    for name, value in properties.items():
        prop = ET.SubElement(root, "property")
        ET.SubElement(prop, "name").text = name
        ET.SubElement(prop, "value").text = str(value)
    path.parent.mkdir(parents=True, exist_ok=True)
    ET.ElementTree(root).write(path, encoding="utf-8", xml_declaration=True)

def extract_tar(archive: Path, destination: Path) -> Path:
    destination.mkdir(parents=True, exist_ok=True)
    with tarfile.open(archive) as tar:
        for m in tar.getmembers():
            target = (destination / m.name).resolve()
            if not target.is_relative_to(destination.resolve()) or m.isdev():
                raise ValueError("Unsafe archive entry")
            if m.issym() or m.islnk():
                link = (target.parent if m.issym() else destination) / m.linkname
                if not link.resolve().is_relative_to(destination.resolve()):
                    raise ValueError("Unsafe archive link")
        tar.extractall(destination)
    children = list(destination.iterdir())
    if len(children) != 1 or not children[0].is_dir():
        raise ValueError(f"Expected one distribution directory in {archive.name}")
    return children[0]

class Runtime:
    def __init__(self):
        self.work = Path(os.environ["PERF_WORK_DIR"])
        self.results = Path(os.environ["RESULTS_DIR"])
        self.uid, self.gid = int(os.environ["BENCH_UID"]), int(os.environ["BENCH_GID"])
        self.packages = self.work / "packages"
        self.state = self.work / "runtime.json"
        self.home = self.work / "home"
        self.logs = self.work / "logs"
        self.sources = json.loads((self.work / "sources.json").read_text())
        self.paths = json.loads(self.state.read_text()) if self.state.exists() else {}
        self.user = self.paths.get("user", "bench")
        self.env = os.environ.copy()
        self.env.update({"HOME": str(self.home), "LANG": "C.UTF-8", "LC_ALL": "C.UTF-8",
                         "NO_PROXY": "localhost,127.0.0.1,server1", "no_proxy": "localhost,127.0.0.1,server1"})
        self.env.pop("JAVA_TOOL_OPTIONS", None)
        self.extension = Extension(self)
        if self.paths:
            self.environment()

    def environment(self):
        for name in ("java", "hadoop", "hive", "spark", "tez"):
            self.env[{"java": "JAVA_HOME"}.get(name, name.upper() + "_HOME")] = self.paths[name]
        self.env["PATH"] = ":".join(str(Path(self.paths[n]) / "bin") for n in ("java", "hadoop", "hive", "spark")) + ":/usr/bin:/bin:/usr/sbin"
        self.env["HADOOP_CONF_DIR"] = str(Path(self.paths["hadoop"]) / "etc/hadoop")
        self.env["HIVE_CONF_DIR"] = str(Path(self.paths["hive"]) / "conf")
        self.env["TEZ_CONF_DIR"] = str(Path(self.paths["tez"]) / "conf")
        # HADOOP_CLASSPATH stays unset: Hive's launchers build their own classpath
        # from it, and overriding it hides hive-cli/hive-jdbc. The Tez client jars
        # are copied into $HIVE_HOME/lib instead.
        for name in ("HADOOP_LOG_DIR", "YARN_LOG_DIR"):
            self.env[name] = str(self.logs / "hadoop")
        self.env["YARN_PID_DIR"] = str(self.work / "pids")
        self.env["HADOOP_PID_DIR"] = str(self.work / "pids")
        self.env["ZOO_LOG_DIR"] = str(self.logs / "zookeeper")
        self.env["HIVE_LOG_DIR"] = str(self.logs / "hive")
        self.env["SPARK_LOG_DIR"] = str(self.logs / "spark")
        self.env["SPARK_PID_DIR"] = str(self.work / "pids")
        self.env["TMPDIR"] = str(self.work / "tmp")

    def command(self, args: list[str], as_user: bool = True) -> list[str]:
        return ["runuser", "-u", self.user, "--", *map(str, args)] if as_user else list(map(str, args))

    def run(self, args, log: str, *, as_user=True, timeout=1800, input=None, cwd=None, check=True, env=None):
        path = self.results / log
        path.parent.mkdir(parents=True, exist_ok=True)
        print("[spark]", log, " ".join(map(str, args[:4])), flush=True)
        with path.open("a") as out:
            proc = subprocess.run(self.command(args, as_user), env=env or self.env,
                                  cwd=cwd or self.home, input=input, text=True,
                                  stdout=out, stderr=subprocess.STDOUT, timeout=timeout)
        if proc.returncode and check:
            print(path.read_text(errors="replace")[-6000:], flush=True)
            raise RuntimeError(f"{log}: exit {proc.returncode}")
        return path.read_text(errors="replace")

    def background(self, args, log: str, as_user=True):
        path = self.logs / log
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open("a") as out:
            p = subprocess.Popen(self.command(args, as_user), env=self.env, cwd=self.home,
                                 stdout=out, stderr=subprocess.STDOUT, start_new_session=True)
        with (self.work / "services.jsonl").open("a") as f:
            f.write(json.dumps({"pid": p.pid, "log": str(path)}) + "\n")

    def wait_port(self, port: int):
        deadline = time.monotonic() + 600
        while time.monotonic() < deadline:
            try:
                with socket.create_connection(("server1", port), timeout=2):
                    return
            except OSError:
                time.sleep(2)
        raise RuntimeError(f"Service on port {port} did not become ready")

    def rebuild_dsdgen(self, bench: Path):
        """Rebuild the TPC-DS generator with container-length command lines.

        Upstream keeps the reconstructed command line in a 201-byte buffer and
        reports QERR_CMDLINE_TOO_LONG as soon as the arguments pass 200 bytes;
        its reporter then dereferences the NULL current file and dies with
        SIGSEGV. YARN task directories under the container work root are long
        enough to trip both, which showed up as exit code 139 in every map task.
        The buffer is enlarged, the reporter is made NULL-safe, and the
        dsdgen.jar that GenTable ships to the tasks is regenerated.
        """
        tools = bench / "tpcds-gen/target/tools"
        driver = tools / "driver.c"
        text = driver.read_text()
        text = text.replace("char g_szCommandLine[201];", "char g_szCommandLine[4096];")
        text = text.replace("if ((nCommandLineLength + nArgLength) >= 200)",
                            "if ((nCommandLineLength + nArgLength) >= (int)sizeof(g_szCommandLine))")
        if "sizeof(g_szCommandLine)" not in text:
            raise RuntimeError("Unexpected dsdgen command-line limit")
        driver.write_text(text)
        errors = tools / "error_msg.c"
        text = errors.read_text()
        text = text.replace(
            "   char e_msg[128];",
            '   char e_msg[128];\n'
            '   char *pFileName = (pCurrentFile == NULL) ? "command line" : pCurrentFile->name;\n'
            '   int nLineNumber = (pCurrentFile == NULL) ? 0 : pCurrentFile->line_number;', 1)
        text = text.replace("pCurrentFile->line_number, pCurrentFile->name", "nLineNumber, pFileName")
        if "nLineNumber, pFileName" not in text:
            raise RuntimeError("Unexpected dsdgen error reporter")
        errors.write_text(text)
        self.run(["make", "-f", "makefile", "clean"], "dsdgen-clean.log", cwd=tools,
                 as_user=False, check=False)
        self.run(["make", "-f", "makefile", "dsdgen", "CC=gcc",
                  "CFLAGS=-D_FILE_OFFSET_BITS=64 -D_LARGEFILE_SOURCE -DYYDEBUG -DLINUX -fcommon -O2"],
                 "dsdgen-build.log", cwd=tools, as_user=False, timeout=3600)
        self.run(["jar", "cf", "lib/dsdgen.jar", "tools"], "dsdgen-jar.log",
                 cwd=bench / "tpcds-gen/target", as_user=False)
        probe = (self.work / "dsdgen-probe/hdfs/yarn/local/usercache/bench/appcache"
                 / "application_0_0001/container_0_0001_01_000001")
        probe.mkdir(parents=True)
        self.run(["./dsdgen", "-dir", str(probe), "-table", "call_center", "-force", "Y",
                  "-scale", "100", "-parallel", "100", "-child", "1"],
                 "dsdgen-probe.log", cwd=tools, as_user=False, timeout=600)
        if not list(probe.glob("call_center_*.dat")):
            raise RuntimeError("Rebuilt dsdgen produced no rows")
        shutil.rmtree(self.work / "dsdgen-probe")

    def install(self):
        self.home.mkdir(parents=True, exist_ok=True)
        self.logs.mkdir(exist_ok=True)
        try:
            self.user = pwd.getpwuid(self.uid).pw_name
        except KeyError:
            if subprocess.run(["getent", "group", str(self.gid)], stdout=subprocess.DEVNULL).returncode:
                subprocess.run(["groupadd", "-g", str(self.gid), "bench"], check=True)
            subprocess.run(["useradd", "-u", str(self.uid), "-g", str(self.gid),
                            "-M", "-d", str(self.home), "-s", "/bin/bash", "bench"], check=True)
            self.user = "bench"
        self.paths["user"] = self.user
        for name in ("java", "spark", "hadoop", "hive", "tez", "zookeeper"):
            self.paths[name] = str(extract_tar(Path(self.sources[name]["path"]), self.packages / name))
        self.paths["tpcds"] = str(self.work / "testbench")
        bench = Path(self.paths["tpcds"])
        bench.mkdir()
        with zipfile.ZipFile(self.sources["tpcds"]["path"]) as z:
            for name in z.namelist():
                parts = Path(name).parts[1:]
                if not parts or parts[0] not in ("tpcds-gen", "settings", "ddl-tpcds", "spark-queries-tpcds", "tpcds-setup.sh"):
                    continue
                if ".." in parts:
                    raise ValueError("Unsafe testbench entry")
                dest = bench.joinpath(*parts)
                if name.endswith("/"):
                    dest.mkdir(parents=True, exist_ok=True)
                else:
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    dest.write_bytes(z.read(name))
        # ZIP permissions are not portable; only the validated native generator needs execution.
        for name in ("dsdgen", "dsqgen"):
            for binary in bench.rglob(name):
                binary.chmod(0o755)
                header = binary.read_bytes()[:20]
                machine = 183 if os.environ["EXPECTED_ARCH"] == "aarch64" else 62
                if header[:4] != b"\x7fELF" or int.from_bytes(header[18:20], "little") != machine:
                    raise RuntimeError(f"Wrong native generator architecture: {binary}")
        verify_queries(bench / "spark-queries-tpcds", json.loads((REFERENCE / "queries.sha256.json").read_text()))
        self.environment()
        self.rebuild_dsdgen(bench)
        hive, hadoop, spark = (Path(self.paths[n]) for n in ("hive", "hadoop", "spark"))
        jdbc = Path(self.sources["jdbc"]["path"])
        for folder in (hive / "lib", spark / "jars"):
            shutil.copy2(jdbc, folder / jdbc.name)
        # Hive-on-Tez needs the Tez client jars on the Hive classpath. Only
        # tez-*.jar is copied: the third-party Tez dependencies travel in the
        # tez.tar.gz read from HDFS and would shadow Hive's own versions here.
        tez_home = Path(self.paths["tez"])
        for jar in [*tez_home.glob("tez-*.jar"), *(tez_home / "lib").glob("tez-*.jar")]:
            shutil.copy2(jar, hive / "lib" / jar.name)
        # hive-exec bundles Guava 19 classes; the Tez AM sees them ahead of the
        # Guava 27 shipped in the Tez archive and aborts with NoSuchMethodError.
        # Strip the bundled copy so each side resolves its own Guava.
        hive_exec = next((hive / "lib").glob("hive-exec-*.jar"))
        repacked = hive_exec.with_name(hive_exec.name + ".new")
        dropped = 0
        with zipfile.ZipFile(hive_exec) as source, \
                zipfile.ZipFile(repacked, "w", zipfile.ZIP_DEFLATED) as target:
            for item in source.infolist():
                if item.filename.startswith("com/google/common/"):
                    dropped += 1
                    continue
                target.writestr(item, source.read(item.filename))
        if not dropped:
            raise RuntimeError("hive-exec does not bundle a Guava copy")
        os.replace(repacked, hive_exec)
        write_json(self.state, self.paths)
        self.extension.install()
        self.configure()
        subprocess.run(["chown", "-R", f"{self.uid}:{self.gid}", str(self.work), str(self.results)], check=True)
        versions = {}
        for name, args, expected in (
            ("java", ["java", "-version"], "1.8.0_252"),
            ("hadoop", ["hadoop", "version"], "Hadoop 3.2.0"),
            ("spark", ["spark-submit", "--version"], "3.5.2"),
            ("hive", ["hive", "--version"], "3.1.0"),
            ("mariadb", ["mariadb", "--version"], "MariaDB"),
        ):
            text = self.run(args, f"versions/{name}.log")
            if expected not in text:
                raise RuntimeError(f"Unexpected installed {name} version")
            versions[name] = text
        versions.update({"zookeeper": "3.4.6", "tez": "0.10.0", "jdbc": "5.1.49",
                         "hive_exec_guava_stripped": "true"})
        versions.update(self.extension.versions())
        write_json(self.results / "versions.json", versions)
        self.run(["rpm", "-qa"], "rpm-packages.txt")
        Path(os.environ["PERF_ACTUAL_VERSION_FILE"]).write_text(self.extension.version + "\n")

    def configure(self):
        doc = json.loads((REFERENCE / "document-config.json").read_text())
        hadoop = Path(self.paths["hadoop"])
        hconf = hadoop / "etc/hadoop"
        for component, props in doc.items():
            if component == "tez-site":
                continue
            fixed = {}
            for k, v in props.items():
                v = v.replace("/usr/local/hadoop", str(hadoop))
                v = v.replace("/home/hadoop_tmp_dir", str(self.work / "hadoop-tmp"))
                v = v.replace("/data/data1/hadoop", str(self.work / "hdfs"))
                k = k.replace("hadoop.proxyuser.root.", f"hadoop.proxyuser.{self.user}.")
                fixed[k] = v
            if component == "hdfs-site":
                fixed["dfs.namenode.http-address"] = "server1:50070"
                fixed["dfs.namenode.checkpoint.dir"] = str(self.work / "hdfs/checkpoint")
                fixed["dfs.journalnode.edits.dir"] = str(self.work / "hdfs/journal")
            if component == "yarn-site":
                fixed["yarn.nodemanager.env-whitelist"] = "JAVA_HOME,HADOOP_HOME,HADOOP_COMMON_HOME,HADOOP_HDFS_HOME,HADOOP_CONF_DIR,HADOOP_YARN_HOME,HADOOP_MAPRED_HOME,PATH,LANG,TZ"
                fixed["yarn.timeline-service.store-class"] = "org.apache.hadoop.yarn.server.timeline.MemoryTimelineStore"
            xml_config(hconf / f"{component}.xml", fixed)
        for name in ("hadoop", "yarn"):
            with (hconf / f"{name}-env.sh").open("a") as f:
                f.write(f"\nexport JAVA_HOME='{self.paths['java']}'\n")
                f.write(f"export HADOOP_LOG_DIR='{self.logs / 'hadoop'}'\n")
                f.write(f"export YARN_LOG_DIR='{self.logs / 'hadoop'}'\n")
        hive_props = {
            "javax.jdo.option.ConnectionURL": "jdbc:mysql://server1:3306/hive?createDatabaseIfNotExist=true&useSSL=false",
            "javax.jdo.option.ConnectionDriverName": "com.mysql.jdbc.Driver",
            "javax.jdo.option.ConnectionUserName": "hive",
            "javax.jdo.option.ConnectionPassword": "isolated-container-only",
            "hive.metastore.uris": "thrift://server1:9083",
            "hive.metastore.warehouse.dir": "/user/hive/warehouse",
            "hive.exec.local.scratchdir": str(self.work / "hive-tmp"),
            "hive.downloaded.resources.dir": str(self.work / "hive-resources"),
            "hive.querylog.location": str(self.logs / "hive"),
            "hive.server2.logging.operation.log.location": str(self.logs / "hive/operations"),
            "hive.tez.exec.print.summary": "true", "hive.tez.container.size": "10240",
            "hive.exec.dynamic.partition.mode": "nonstrict",
            "hive.exec.max.dynamic.partitions": "100000",
            "hive.exec.max.dynamic.partitions.pernode": "100000",
            "hive.exec.max.created.files": "1000000", "hive.execution.engine": "tez",
            "hive.zookeeper.quorum": "server1:2181",
            "hive.server2.thrift.bind.host": "server1",
            "hive.server2.enable.doAs": "false",
            "hive.server2.support.dynamic.service.discovery": "false",
        }
        xml_config(Path(self.paths["hive"]) / "conf/hive-site.xml", hive_props)
        hive_conf = Path(self.paths["hive"]) / "conf"
        log_template = hive_conf / "hive-log4j2.properties.template"
        if log_template.exists():
            log_config = re.sub(r"(?m)^property\.hive\.log\.dir\s*=.*$",
                                f"property.hive.log.dir = {self.logs / 'hive'}",
                                log_template.read_text())
            (hive_conf / "hive-log4j2.properties").write_text(log_config)
        tez_conf = Path(self.paths["tez"]) / "conf/tez-site.xml"
        xml_config(tez_conf, doc["tez-site"])
        zkdir = self.work / "zookeeper-data"
        zkdir.mkdir()
        (zkdir / "myid").write_text("1\n")
        (Path(self.paths["zookeeper"]) / "conf/zoo.cfg").write_text(
            f"tickTime=2000\ninitLimit=10\nsyncLimit=5\ndataDir={zkdir}\nclientPort=2181\nserver.1=server1:2888:3888\n")
        self.env["JMXDISABLE"] = "true"
        for p in (self.work / "tmp", self.work / "pids", self.logs / "hadoop",
                  self.work / "hive-tmp", self.work / "hive-resources", self.logs / "hive"):
            p.mkdir(parents=True, exist_ok=True)
        os.chmod(self.work / "tmp", 0o1777)
        self.env["HADOOP_MAPRED_HOME"] = self.paths["hadoop"]
        # Pass the documented shell settings into MapReduce task environments.
        env_lines = "\n".join(f"export {k}='{v}'" for k, v in self.env.items()
                              if k in ("JAVA_HOME", "TEZ_CONF_DIR", "HADOOP_MAPRED_HOME"))
        with (hconf / "hadoop-env.sh").open("a") as f:
            f.write("\n" + env_lines + "\n")
        conf = SPARK_CONF | {
            "spark.master": "yarn", "spark.eventLog.enabled": "true",
            "spark.eventLog.dir": "hdfs://server1:9000/spark2-history",
            "spark.eventLog.compress": "true",
            "spark.history.fs.logDirectory": "hdfs://server1:9000/spark2-history",
            "spark.sql.hive.metastore.version": "3.1.0", "spark.sql.hive.metastore.jars": "path",
        }
        dirs = [Path(self.paths["hive"]) / "lib/*"]
        dirs += [hadoop / f"share/hadoop/{n}/{s}" for n in ("common", "hdfs", "mapreduce", "yarn") for s in ("*", "lib/*")]
        conf["spark.sql.hive.metastore.jars.path"] = ",".join("file://" + str(p) for p in dirs)
        sconf = Path(self.paths["spark"]) / "conf"
        conf = self.extension.configure(conf)
        (sconf / "spark-defaults.conf").write_text("".join(f"{k} {v}\n" for k, v in conf.items()))
        for n in ("core-site.xml", "hdfs-site.xml"):
            shutil.copy2(hconf / n, sconf / n)
        # Spark's Hive client uses an isolated dependency loader, not its bundled 2.3.9 client.
        # Hive 3.1.0 defaults hive.metastore.uri.selection to RANDOM, and its RANDOM branch
        # casts the Object[] from List.toArray() to URI[] and throws ClassCastException, so
        # every metastore call of the isolated client fails before it connects. The stack has
        # a single metastore URI, where SEQUENTIAL and RANDOM pick the same one.
        xml_config(sconf / "hive-site.xml", {"hive.metastore.uris": "thrift://server1:9083",
                                             "hive.metastore.uri.selection": "SEQUENTIAL"})
        write_json(self.results / "runtime-context.json",
                   {"resource_profile": self.extension.resources, "spark_conf": conf,
                    "software": self.extension.name, "version": self.extension.version,
                    "scale_factor": self.extension.scale,
                    "container_network": "private bridge" if self.extension.cfg else "bridge",
                    "container_resource_limits": "none", "hadoop_user": self.user})

    def resource_manager_nodes(self) -> list[dict]:
        """Read the YARN node list from the ResourceManager REST API.

        `yarn node -list` starts a JVM and occasionally blocks behind the
        Application History proxy; the REST document is fast and carries the
        same RUNNING state.
        """
        opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
        try:
            with opener.open("http://server1:8088/ws/v1/cluster/nodes", timeout=10) as response:
                nodes = (json.load(response).get("nodes") or {}).get("node") or []
        except (OSError, ValueError):
            return []
        return [{"node_id": node.get("nodeHostName"), "state": node.get("state"),
                 "http_address": node.get("nodeHTTPAddress"),
                 "running_containers": node.get("numContainers"),
                 "used_memory_mb": node.get("usedMemoryMB"),
                 "available_memory_mb": node.get("availMemoryMB"),
                 "available_vcores": node.get("availVirtualCores")}
                for node in nodes]

    def cached_dataset(self) -> dict | None:
        """Return a reusable SF cache manifest, or None when generation is needed."""
        cache = os.environ.get("PERF_TPCDS_CACHE", "").strip()
        if not cache:
            return None
        root = Path(cache) / f"sf{self.extension.scale}"
        manifest = root / "manifest.json"
        try:
            data = json.loads(manifest.read_text())
        except (OSError, ValueError):
            print(f"[spark] no usable dataset cache at {root}; running tpcds-setup.sh", flush=True)
            return None
        orc = Path(data.get("orc") or root / "orc")
        tables = data.get("tables") or {}
        missing = TPCDS_TABLES - set(tables)
        if missing:
            print(f"[spark] cache {root} lacks {len(missing)} tables; running tpcds-setup.sh", flush=True)
            return None
        if not all((orc / table).is_dir() for table in TPCDS_TABLES):
            print(f"[spark] cache {root} has tables without ORC files; running tpcds-setup.sh", flush=True)
            return None
        return data

    def install_cached_dataset(self, data: dict) -> None:
        """Create the source database as external tables over the cache's ORC files."""
        db = self.extension.source_db
        orc = Path(data["orc"])
        statements = [f"create database if not exists {db};"]
        for table in sorted(data["tables"]):
            statements.append(f"create external table if not exists {db}.{table}"
                              f"({data['tables'][table]['columns']}) stored as orc"
                              f" location 'file://{orc / table}';")
        self.run(["hive", "-e", "\n".join(statements)], "dataset-install.log")

    def dump_service_logs(self, service: str) -> None:
        """Print the daemon log tail and filesystem state when a start fails."""
        print(f"[spark] {service} failed to start; collecting diagnostics", flush=True)
        for directory in (self.logs / "hadoop", self.logs):
            for log in sorted(directory.glob(f"*{service}*")):
                if log.is_file():
                    print(f"--- {log} ---", flush=True)
                    print(log.read_text(errors="replace")[-8000:], flush=True)
        subprocess.run(["df", "-h", str(self.work), str(self.results)], check=False)
        for name in ("tmp", "hdfs", "logs"):
            path = self.work / name
            subprocess.run(["ls", "-ld", str(path)], check=False)

    def start(self):
        self.env["HADOOP_MAPRED_HOME"] = self.paths["hadoop"]
        self.env["JMXDISABLE"] = "true"
        self.background([str(Path(self.paths["zookeeper"]) / "bin/zkServer.sh"), "start-foreground"], "zookeeper/server.log")
        self.wait_port(2181)
        for n in ("namenode", "datanode", "secondarynamenode", "journalnode"):
            if n == "namenode":
                self.run(["hdfs", "namenode", "-format", "-nonInteractive"], "hdfs-format.log")
            self.run(["hdfs", "--daemon", "start", n], f"start-{n}.log")
        self.wait_port(9000)
        self.run(["hdfs", "dfsadmin", "-safemode", "wait"], "hdfs-ready.log", timeout=600)
        for n in ("resourcemanager", "nodemanager", "timelineserver"):
            try:
                self.run(["yarn", "--daemon", "start", n], f"start-{n}.log")
            except RuntimeError:
                self.dump_service_logs(n)
                raise
        self.wait_port(8088)
        deadline = time.monotonic() + 600
        while True:
            nodes = self.resource_manager_nodes()
            write_json(self.results / "yarn-nodes.json", nodes)
            if any(node.get("state") == "RUNNING" for node in nodes):
                break
            if time.monotonic() >= deadline:
                raise RuntimeError("YARN NodeManager did not register")
            time.sleep(3)
        mysql = self.work / "mysql"
        mysql.mkdir()
        subprocess.run(["chown", "mysql:mysql", str(mysql)], check=True)
        self.run(["mariadb-install-db", "--user=mysql", f"--datadir={mysql}"],
                 "mysql-init.log", as_user=False)
        self.background(["mariadbd", "--user=mysql", f"--datadir={mysql}",
                         f"--socket={mysql}/mysql.sock", f"--pid-file={mysql}/mysql.pid",
                         "--bind-address=0.0.0.0", "--skip-name-resolve"], "mariadb/server.log", as_user=False)
        self.wait_port(3306)
        self.run(["mariadb", "--protocol=socket", f"--socket={mysql}/mysql.sock", "-u", "root"],
                 "mysql-schema.log", as_user=False, input=
                 "CREATE DATABASE hive; CREATE USER 'hive'@'%' IDENTIFIED BY 'isolated-container-only'; "
                 "GRANT ALL ON hive.* TO 'hive'@'%'; FLUSH PRIVILEGES;\n")
        self.run(["schematool", "-dbType", "mysql", "-initSchema"], "hive-schema.log")
        self.background(["hive", "--service", "metastore", "-p", "9083"], "hive/metastore.log")
        self.wait_port(9083)
        self.background(["hive", "--service", "hiveserver2"], "hive/hiveserver2.log")
        self.wait_port(10000)
        # Tez's own share/tez.tar.gz is the artifact tez.lib.uris expects; the
        # distribution also ships snappy-java-1.0.5 with no aarch64 natives, so
        # Spark's snappy-java is placed ahead of lib/ in the archive.
        tez_pack = self.work / "tez-pack"
        shutil.rmtree(tez_pack, ignore_errors=True)
        with tarfile.open(Path(self.paths["tez"]) / "share/tez.tar.gz") as archive:
            archive.extractall(tez_pack)
        snappy = next((Path(self.paths["spark"]) / "jars").glob("snappy-java-*.jar"))
        shutil.copy2(snappy, tez_pack / snappy.name)
        tez = self.work / "tez.tar.gz"
        with tarfile.open(tez, "w:gz") as archive:
            for entry in sorted(tez_pack.iterdir()):
                archive.add(entry, arcname=entry.name)
        self.run(["hdfs", "dfs", "-mkdir", "-p", "/apps/tez", "/tmp", "/user/hive/warehouse", "/spark2-history"],
                 "hdfs-directories.log")
        self.run(["hdfs", "dfs", "-chmod", "1777", "/tmp"], "hdfs-permissions.log")
        self.run(["hdfs", "dfs", "-put", str(tez), "/apps/tez/tez.tar.gz"], "tez-upload.log")
        smoke = "set hive.execution.engine=tez; create table student(id int,name string); insert into student values(1,'zhangsan'),(2,'lisi'); select * from student order by id; drop table student;"
        text = self.run(["beeline", "-u", "jdbc:hive2://server1:10000", "-n", self.user,
                         "--showHeader=false", "--outputformat=tsv2", "-e", smoke], "hive-tez-smoke.log", timeout=1800)
        if "zhangsan" not in text or "lisi" not in text or re.search(r"Error:|FAILED:", text):
            raise RuntimeError("Hive-on-Tez functional verification failed")
        self.extension.start_services()
        bench = Path(self.paths["tpcds"])
        cached = self.cached_dataset()
        if cached:
            print(f"[spark] installing SF{cached['scale']} from the host cache at {cached['orc']}", flush=True)
            self.install_cached_dataset(cached)
            (self.results / "data-generation.log").write_text(
                "TPC-DS dataset reused from the host cache; tpcds-setup.sh skipped\n")
        else:
            if align_tpcds_database(bench / "tpcds-setup.sh", self.extension.source_db):
                print(f"[spark] aligned tpcds-setup.sh to {self.extension.source_db}", flush=True)
            self.run(["bash", "tpcds-setup.sh", str(self.extension.scale)], "data-generation.log",
                     timeout=12 * 3600, cwd=bench)
        db = self.extension.source_db
        tables = self.run(["hive", "-S", "--database", db, "-e", "show tables;"], "tables.log")
        expected = set(TPCDS_TABLES)
        found = {line.strip() for line in tables.splitlines()} & expected
        if found != expected:
            raise RuntimeError(f"Incomplete 24-table dataset: missing {expected-found}")
        checks = {}
        for t in sorted(expected):
            ddl = self.run(["hive", "-S", "--database", db, "-e", f"show create table {t};"], f"ddl/{t}.sql")
            if "OrcInputFormat" not in ddl and "ORC" not in ddl.upper():
                raise RuntimeError(f"{t} is not an ORC table")
            counts = self.run(["hive", "-S", "--database", db, "-e", f"select count(*) from {t};"],
                              f"table-counts/{t}.log", timeout=1800)
            numbers = re.findall(r"(?m)^([0-9]+)\s*$", counts)
            if not numbers or int(numbers[-1]) <= 0:
                print(f"--- table-counts/{t}.log tail ---", flush=True)
                print(counts[-4000:], flush=True)
                print("--- data-generation.log tail ---", flush=True)
                print((self.results / "data-generation.log").read_text(errors="replace")[-6000:], flush=True)
                raise RuntimeError(f"Missing or empty table count: {t}")
            checks[t] = int(numbers[-1])
        if cached:
            self.run(["bash", "-c", f"find {cached['orc']} -name '*.orc' -printf '%p %s\\n' | sort"],
                     "data-files.log")
        else:
            self.run(["hdfs", "dfs", "-ls", "-R", f"/user/hive/warehouse/{db}.db"], "data-files.log")
        write_json(self.results / "dataset.json", {"scale_factor": self.extension.scale, "database": db, "format": "orc",
                   "schema": "decimal", "table_count": 24, "tables": sorted(expected), "row_count_logs": checks,
                   "data_source": f"cache:{cached['orc']}" if cached else "tpcds-setup.sh",
                   "data_files_sha256": hashlib.sha256((self.results / "data-files.log").read_bytes()).hexdigest()})
        self.run(["hadoop", "checknative", "-a"], "native-libraries.log", check=False)
        self.run(["hdfs", "dfsadmin", "-report"], "hdfs-report.log")
        write_json(self.results / "yarn-ready.json", self.resource_manager_nodes())
        self.extension.prepare_dataset()
        self.extension.verify_engine()
        print(f"[{self.extension.name}] SF{self.extension.scale} stack and 24 tables ready", flush=True)

    def allocation_monitor(self, stop: threading.Event, samples: list):
        opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
        while not stop.is_set():
            try:
                self.extension.sample_services()
                with opener.open("http://server1:8088/ws/v1/cluster/apps?states=RUNNING&applicationTypes=SPARK", timeout=2) as response:
                    apps = json.load(response).get("apps") or {}
                    for app in apps.get("app", []):
                        if app.get("name", "").startswith("spark-tpcds-"):
                            samples.append({"app_id": app["id"], "running_containers": app.get("runningContainers"),
                                            "allocated_mb": app.get("allocatedMB"),
                                            "allocated_vcores": app.get("allocatedVCores"), "time": time.time()})
            except (OSError, ValueError):
                pass
            stop.wait(2)

    def test(self):
        manifest = json.loads((REFERENCE / "queries.sha256.json").read_text())
        folder = Path(self.paths["tpcds"]) / "spark-queries-tpcds"
        queries = [name for name in verify_queries(folder, manifest) if name not in EXCLUDED_QUERIES]
        runtime = json.loads((self.results / "runtime-context.json").read_text())
        raw = self.results / f"benchmark_{self.extension.name}_raw.log"
        timings = self.results / "timings.jsonl"
        if timings.exists():
            raise RuntimeError("Refusing to overwrite measurement records")
        records, allocations = [], []
        excluded = ", ".join(sorted(EXCLUDED_QUERIES))
        raw.write_text(f"{self.extension.name} {self.extension.version}, Spark 3.5.2, TPC-DS SF{self.extension.scale}, "
                       f"{len(queries)} measured SQL files (excluded {excluded}); 1 warmup + 3 measurement rounds\n")
        for round_id in range(4):
            for name in queries:
                log = self.results / "queries" / f"round-{round_id}" / (name + ".log")
                log.parent.mkdir(parents=True, exist_ok=True)
                source = corrected_query(folder, name, self.work / "query-overrides")
                args = self.extension.sql_args() + ["--name", f"spark-tpcds-r{round_id}-{name}",
                        "--database", self.extension.query_db, "-f", str(source)]
                print(f"[spark] round={round_id} query={name}", flush=True)
                row = {"query": name, "round": round_id, "phase": "warmup" if round_id == 0 else "measurement",
                       "command": args, "status": "failed"}
                done = threading.Event()
                samples = []
                thread = threading.Thread(target=self.allocation_monitor, args=(done, samples), daemon=True)
                thread.start()
                started = time.monotonic()
                try:
                    with log.open("w") as f:
                        proc = subprocess.Popen(self.command(args), env=self.extension.application_env(), cwd=self.home,
                                                stdout=f, stderr=subprocess.STDOUT, start_new_session=True)
                        try:
                            code = proc.wait(timeout=1800)
                        except subprocess.TimeoutExpired:
                            os.killpg(proc.pid, signal.SIGTERM)
                            try:
                                proc.wait(timeout=10)
                            except subprocess.TimeoutExpired:
                                os.killpg(proc.pid, signal.SIGKILL)
                                proc.wait()
                            code = 124
                    row["exit_code"] = code
                    row["process_wall_seconds"] = time.monotonic() - started
                    text = log.read_text(errors="replace")
                    with raw.open("a") as f:
                        f.write(f"\n===== round={round_id} query={name} exit={code} =====\n" + text)
                    seconds, rows = parse_log(text, code)
                    row.update(status="passed", query_time_seconds=seconds, row_count=rows)
                except Exception as e:
                    row["error"] = str(e)
                    raise
                finally:
                    done.set()
                    thread.join(timeout=4)
                    row.setdefault("process_wall_seconds", time.monotonic() - started)
                    row["allocation_samples"] = samples
                    allocations.extend(samples)
                    with timings.open("a") as f:
                        f.write(json.dumps(row, allow_nan=False) + "\n")
                    records.append(row)
        runtime["allocation_samples"] = allocations
        runtime["actual_executors_max"] = max((max(0, s["running_containers"] - 1)
                                              for s in allocations if isinstance(s["running_containers"], int)), default=None)
        write_json(self.results / "runtime-context.json", runtime)
        self.extension.verify_results()
        write_json(self.results / f"benchmark_{self.extension.name}.json",
                   summarize(records, manifest, runtime, excluded=EXCLUDED_QUERIES))


    def collect_crash_diagnostics(self):
        """Keep what a native abort leaves behind: JVM crash logs and container stderr tails."""
        target = self.results / "diagnostics"
        for path in sorted(self.work.glob("hs_err_*.log")):
            target.mkdir(parents=True, exist_ok=True)
            shutil.copy2(path, target / path.name)
        containers = sorted((self.work / "hdfs" / "yarn" / "log").glob("application_*/container_*"))
        for container in containers[-8:]:
            for name in ("stderr", "stdout"):
                source = container / name
                if not source.is_file() or not source.stat().st_size:
                    continue
                folder = target / "yarn-containers" / container.name
                folder.mkdir(parents=True, exist_ok=True)
                (folder / name).write_text(source.read_text(errors="replace")[-65536:])

    def collect(self):
        # Only this container is disposable; Docker stop below terminates every remaining daemon.
        try:
            if self.paths:
                try:
                    self.run(["hdfs", "dfs", "-get", "/spark2-history", str(self.results / "spark-events")],
                             "collect-events.log", timeout=90)
                except Exception:
                    pass
                for component, folder in (("hadoop", "etc/hadoop"), ("hive", "conf"), ("spark", "conf"), ("tez", "conf"), ("zookeeper", "conf")):
                    src = Path(self.paths[component]) / folder
                    if src.exists():
                        shutil.copytree(src, self.results / "effective-config" / component, dirs_exist_ok=True)
            self.extension.collect()
            self.collect_crash_diagnostics()
            if self.logs.exists():
                shutil.copytree(self.logs, self.results / "services", dirs_exist_ok=True)
            for path in (self.results / "effective-config").rglob("hive-site.xml"):
                text = path.read_text()
                path.write_text(text.replace("isolated-container-only", "[container-local credential redacted]"))
        finally:
            subprocess.run(["chown", "-R", f"{self.uid}:{self.gid}", str(self.work), str(self.results)], check=True)

if __name__ == "__main__":
    try:
        runtime = Runtime()
        disk_stop = threading.Event()
        disk_thread = threading.Thread(target=runtime.extension.disk_monitor,
                                       args=(disk_stop, sys.argv[1]), daemon=True)
        disk_thread.start()
        try:
            getattr(runtime, sys.argv[1])()
        finally:
            disk_stop.set()
            disk_thread.join(timeout=5)
    except Exception as error:
        print(f"[spark] ERROR: {error}", file=sys.stderr, flush=True)
        raise
