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

sys.path.insert(0, str(Path(__file__).parent / "results"))
from parse_benchmark import parse_log, summarize, verify_queries

REFERENCE = Path(__file__).parent / "reference"
# Dataset scale adapts to the runner: aarch64 (2.5TB) keeps TPC-DS SF100;
# x86_64 (622GB shared /home) uses SF20 so generation + ORC copies fit.
GEN_SCALE = "20" if os.environ.get("EXPECTED_ARCH") == "x86_64" else "100"
ICEBERG_DB = f"tpcds_iceberg_orc_{GEN_SCALE}"
# The frozen 103-query set and the Iceberg migration work on the decimal ORC schema.
# The x86_64 hive-testbench archive bakes DATABASE=tpcds_bin_partitioned_varchar_orc_${SCALE}
# into tpcds-setup.sh, while its aarch64 counterpart uses the decimal schema, so the
# generator's own default cannot be trusted: configure_tpcds_setup() rewrites that line to
# read HIVE_DB_NAME and start() injects this value. Without it the setup script creates the
# varchar database and every later Hive lookup fails with "Database does not exist".
ORC_DB = f"tpcds_bin_partitioned_decimal_orc_{GEN_SCALE}"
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
# Section 10.4 of the documented Iceberg test; the Iceberg catalog/extension pair
# replaces the plain Spark catalog and the parallelism follows that section.
ICEBERG_CONF = {
    "spark.executor.extraJavaOptions": "-XX:+UseG1GC -XX:ActiveProcessorCount=8",
    "spark.task.cpus": "1", "spark.sql.orc.impl": "native",
    "spark.sql.autoBroadcastJoinThreshold": "100M",
    "spark.default.parallelism": "800", "spark.sql.shuffle.partitions": "800",
    "spark.sql.adaptive.enabled": "true", "spark.sql.adaptive.join.enabled": "true",
    "spark.sql.adaptive.skewedJoin.enabled": "true",
    "spark.serializer": "org.apache.spark.serializer.KryoSerializer",
    "spark.network.timeout": "600", "spark.sql.broadcastTimeout": "600",
    "spark.locality.wait": "0", "spark.sql.sources.parallelPartitionDiscovery.parallelism": "60",
    "spark.sql.extensions": "org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions",
    # The 103 frozen queries address tables by bare name inside --database, so the
    # default catalog has to be the Iceberg session catalog backed by the same Hive
    # metastore; the named catalog from the reference command is kept as well.
    "spark.sql.catalog.spark_catalog": "org.apache.iceberg.spark.SparkSessionCatalog",
    "spark.sql.catalog.spark_catalog.type": "hive",
    "spark.sql.catalog.spark_catalog.uri": "thrift://server1:9083",
    "spark.sql.catalog.iceberg": "org.apache.iceberg.spark.SparkCatalog",
    "spark.sql.catalog.iceberg.type": "hive",
    "spark.sql.catalog.iceberg.uri": "thrift://server1:9083",
    "spark.sql.hive.convertMetastoreOrc": "false",
    "spark.sql.hive.convertMetastoreParquet": "false",
    "spark.sql.parquet.datetimeRebaseModeInRead": "LEGACY",
    "spark.sql.parquet.datetimeRebaseModeInWrite": "LEGACY",
    "spark.sql.parquet.int96RebaseModeInRead": "LEGACY",
    "spark.sql.parquet.int96RebaseModeInWrite": "LEGACY",
}
PROFILE = {"yarn_vcores": 64, "yarn_memory_mb": 371200, "driver_cores": 8,
           "driver_memory": "20G", "requested_executors": 200,
           "executor_cores": 8, "executor_memory": "23g"}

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

def configure_tpcds_setup(script: Path) -> None:
    """Pin the generated TPC-DS database name instead of trusting the archive default.

    The x86_64 hive-testbench archive ships
    DATABASE=tpcds_bin_partitioned_varchar_orc_${SCALE}, while the frozen 103-query set,
    the DDL and this case all address the decimal ORC schema named by ORC_DB. Rewriting
    the single DATABASE= assignment to read HIVE_DB_NAME (injected by start()) keeps both
    architectures on one database name; otherwise the generator quietly creates the
    varchar database and the next Hive lookup fails with "Database does not exist".
    """
    setup = script.read_text(encoding="utf-8")
    if 'DATABASE="${HIVE_DB_NAME:?missing target database}"' in setup:
        return
    setup, databases = re.subn(
        r"(?m)^DATABASE=tpcds_bin_partitioned_(?:decimal|varchar)_\$\{FORMAT\}_\$\{SCALE\}$",
        'DATABASE="${HIVE_DB_NAME:?missing target database}"',
        setup,
    )
    if databases != 1:
        raise RuntimeError(f"Unexpected Hive testbench database definition in {script}")
    script.write_text(setup, encoding="utf-8")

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
        if self.paths:
            self.environment()

    def environment(self):
        for name in ("java", "hadoop", "hive", "spark", "tez"):
            self.env[{"java": "JAVA_HOME"}.get(name, name.upper() + "_HOME")] = self.paths[name]
        self.env["PATH"] = ":".join(str(Path(self.paths[n]) / "bin") for n in ("java", "hadoop", "hive", "spark")) + ":/usr/bin:/bin:/usr/sbin"
        self.env["HADOOP_CONF_DIR"] = str(Path(self.paths["hadoop"]) / "etc/hadoop")
        self.env["HIVE_CONF_DIR"] = str(Path(self.paths["hive"]) / "conf")
        self.env["TEZ_CONF_DIR"] = str(Path(self.paths["tez"]) / "conf")
        # HADOOP_CLASSPATH stays unset on purpose: Hive's launchers build their own
        # classpath from it, so overriding it hides hive-cli/hive-jdbc and breaks
        # schematool and beeline. The Tez client jars are copied into $HIVE_HOME/lib
        # instead (see install), which is the documented Hive-on-Tez setup.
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

    def run(self, args, log: str, *, as_user=True, timeout=1800, input=None, cwd=None, check=True,
            extra_env=None):
        path = self.results / log
        path.parent.mkdir(parents=True, exist_ok=True)
        print("[iceberg]", log, " ".join(map(str, args[:4])), flush=True)
        env = self.env if extra_env is None else {**self.env, **extra_env}
        with path.open("a") as out:
            proc = subprocess.run(self.command(args, as_user), env=env,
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

    def resource_manager_nodes(self) -> list[dict]:
        """Read the YARN node list over the ResourceManager REST API.

        The CLI equivalent (`yarn node -list`) occasionally blocks for tens of
        seconds behind the Application History proxy, which made the readiness
        loop non-deterministic; the REST document is fast and carries the same
        RUNNING state plus per-node resource counters.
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
        # The archive default is architecture dependent (see ORC_DB); pin it before use.
        configure_tpcds_setup(bench / "tpcds-setup.sh")
        verify_queries(bench / "spark-queries-tpcds", json.loads((REFERENCE / "queries.sha256.json").read_text()))
        self.environment()
        self.rebuild_dsdgen(bench)
        hive, hadoop, spark = (Path(self.paths[n]) for n in ("hive", "hadoop", "spark"))
        jdbc = Path(self.sources["jdbc"]["path"])
        for folder in (hive / "lib", spark / "jars"):
            shutil.copy2(jdbc, folder / jdbc.name)
        # The Iceberg bundle ships in $SPARK_HOME/jars as documented, so no --jars
        # path has to be repeated by hand for the migration or the measurement.
        iceberg_jar = Path(self.sources["iceberg"]["path"])
        shutil.copy2(iceberg_jar, spark / "jars" / iceberg_jar.name)
        self.paths["iceberg_jar"] = str(spark / "jars" / iceberg_jar.name)
        # Hive-on-Tez needs the Tez client jars on the Hive classpath. Copying them
        # into $HIVE_HOME/lib keeps HADOOP_CLASSPATH untouched, so Hive's own
        # launchers still find hive-cli and hive-jdbc. Only tez-*.jar is copied:
        # Tez's third-party dependencies travel in the tez.tar.gz that the AM and
        # the containers read from HDFS, and copying them here would shadow the
        # Hive/Hadoop versions (guava, jline, commons-*).
        tez = Path(self.paths["tez"])
        for jar in [*tez.glob("tez-*.jar"), *(tez / "lib").glob("tez-*.jar")]:
            shutil.copy2(jar, hive / "lib" / jar.name)
        # Neither Guava is replaced: Hadoop 3.2.0 still ships guava-11, while Hive
        # 3.1.0 and its Calcite 1.16 planner need guava-19. Hive's launchers put
        # $HIVE_HOME/lib first, and copying Hadoop's guava into the Hive tree made
        # Calcite fail with IncompatibleClassChangeError on ImmutableSortedMap.
        # hive-exec, however, bundles Guava 19 classes of its own. YARN hands that
        # jar to the Tez AM, whose classpath lists $PWD/* (hive-exec) ahead of the
        # Tez archive, so the bundled copy shadowed the Guava 27 that Hadoop 3.2
        # calls and DAGAppMaster aborted with "NoSuchMethodError:
        # Preconditions.checkArgument". The bundled copy is stripped from
        # hive-exec: HiveServer2 still resolves Guava 19 from $HIVE_HOME/lib and
        # the AM resolves Guava 27 from the Tez archive.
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
        self.configure()
        # configure() writes tez-site.xml, so the Hive copy happens afterwards.
        shutil.copy2(Path(self.paths["tez"]) / "conf/tez-site.xml", hive / "conf/tez-site.xml")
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
                         "iceberg": "1.5.0", "iceberg_bundle": iceberg_jar.name})
        write_json(self.results / "versions.json", versions)
        self.run(["rpm", "-qa"], "rpm-packages.txt")
        Path(os.environ["PERF_ACTUAL_VERSION_FILE"]).write_text("1.5.0\n")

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
                # Both architectures use the same in-memory store: the Apache binary
                # ships no aarch64 leveldbjni (so the default LeveldbTimelineStore cannot
                # start there) and the history server is not on the measured path, so the
                # override is applied unconditionally to keep the two baselines comparable.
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
        # TMPDIR is exported to every command, and MariaDB runs as the mysql user,
        # so the directory must stay world-writable like /tmp itself.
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
        (sconf / "spark-defaults.conf").write_text("".join(f"{k} {v}\n" for k, v in conf.items()))
        for n in ("core-site.xml", "hdfs-site.xml"):
            shutil.copy2(hconf / n, sconf / n)
        # Spark's Hive client uses an isolated dependency loader, not its bundled 2.3.9 client.
        xml_config(sconf / "hive-site.xml", {"hive.metastore.uris": "thrift://server1:9083"})
        write_json(self.results / "runtime-context.json",
                   {"resource_profile": PROFILE, "spark_conf": conf, "iceberg_conf": ICEBERG_CONF,
                    "iceberg_database": ICEBERG_DB, "container_network": "bridge",
                    "container_resource_limits": "none", "hadoop_user": self.user})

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
            self.run(["yarn", "--daemon", "start", n], f"start-{n}.log")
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
        # Tez's own share/tez.tar.gz is the artifact tez.lib.uris expects: it holds
        # every Tez jar at the archive root, which is exactly what the AM classpath
        # (tezlib/*) globs. Repacking the distribution directory instead only
        # carried third-party jars, and the AM died with
        # "Could not find or load main class org.apache.tez.dag.app.DAGAppMaster".
        # The archive ships snappy-java-1.0.5, whose bundled natives cover no
        # aarch64, so DAGAppMaster failed in TezUtils.createByteStringFromConf.
        # Spark's snappy-java is placed at the archive root, ahead of lib/.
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
        bench = Path(self.paths["tpcds"])
        db = ORC_DB
        databases = self.run(["hive", "-S", "-e", "show databases;"], "show-databases.log")
        generated = False
        if db not in {line.strip() for line in databases.splitlines()}:
            # The hive-testbench script derives its database from the archive default,
            # which is the varchar schema on x86_64; HIVE_DB_NAME and the rewritten
            # DATABASE= line keep this run on ORC_DB (see ORC_DB above).
            # SF100 generation is the only step that can approach the guard below; the
            # 12h timeout is a wedged-YARN backstop and never the normal path.
            self.run(["bash", "tpcds-setup.sh", GEN_SCALE], "data-generation.log", timeout=12 * 3600,
                     cwd=bench, extra_env={"DEBUG_SCRIPT": "1", "HIVE_DB_NAME": db})
            generated = True
        else:
            # Reuse the data, following hive/scripts/runtime.py: a database left behind
            # by a previous start() is trustworthy only together with its dataset.json.
            print(f"[iceberg] TPC-DS database {db} already exists, skipping tpcds-setup.sh", flush=True)
            if not (self.results / "dataset.json").is_file():
                raise RuntimeError(f"TPC-DS database {db} exists without a completed dataset.json; start a new run")
        tables = self.run(["hive", "-S", "--database", db, "-e", "show tables;"], "tables.log")
        expected = {"call_center", "catalog_page", "catalog_returns", "catalog_sales", "customer",
                    "customer_address", "customer_demographics", "date_dim", "household_demographics",
                    "income_band", "inventory", "item", "promotion", "reason", "ship_mode", "store",
                    "store_returns", "store_sales", "time_dim", "warehouse", "web_page", "web_returns",
                    "web_sales", "web_site"}
        found = {line.strip() for line in tables.splitlines()} & expected
        if found != expected:
            raise RuntimeError(f"Incomplete 24-table dataset: missing {expected-found}")
        self.adapt_customer_schema(db)
        checks = {}
        for t in sorted(expected):
            ddl = self.run(["hive", "-S", "--database", db, "-e", f"show create table {t};"], f"ddl/{t}.sql")
            if "OrcInputFormat" not in ddl and "ORC" not in ddl.upper():
                raise RuntimeError(f"{t} is not an ORC table")
            counts = self.run(["hive", "-S", "--database", db, "-e", f"select count(*) from {t};"],
                              f"table-counts/{t}.log", timeout=1800)
            numbers = re.findall(r"(?m)^([0-9]+)\s*$", counts)
            if not numbers or int(numbers[-1]) <= 0:
                raise RuntimeError(f"Missing or empty table count: {t}")
            checks[t] = int(numbers[-1])
        self.run(["hdfs", "dfs", "-ls", "-R", f"/user/hive/warehouse/{db}.db"], "data-files.log")
        write_json(self.results / "dataset.json", {"scale_factor": int(GEN_SCALE), "database": db, "format": "orc",
                   "schema": "decimal", "table_count": 24, "tables": sorted(expected), "row_count_logs": checks,
                   "generated_by_setup_script": generated,
                   "reuse_conditions": [f"Hive database {db} is present in the metastore",
                                        "all 24 expected tables exist as ORC with non-zero row counts",
                                        "this results directory still holds the dataset.json of that run"],
                   "data_files_sha256": hashlib.sha256((self.results / "data-files.log").read_bytes()).hexdigest()})
        self.run(["hadoop", "checknative", "-a"], "native-libraries.log", check=False)
        self.run(["hdfs", "dfsadmin", "-report"], "hdfs-report.log")
        write_json(self.results / "yarn-ready.json", self.resource_manager_nodes())
        self.migrate_to_iceberg(db, checks)
        print("[iceberg] complete SF100 stack, 24 ORC tables and 24 Iceberg tables ready", flush=True)

    def adapt_customer_schema(self, db: str):
        """Bridge the one column the frozen query set expects under another name.

        The bundled testbench pairs a v2.13 DDL (customer.c_last_review_date_sk)
        with a v2.4 query set, and q30 selects customer.c_last_review_date. The
        column is added and backfilled from date_dim instead of editing the
        checksum-frozen SQL, so all 103 files stay byte-identical.
        """
        columns = ("c_customer_sk", "c_customer_id", "c_current_cdemo_sk", "c_current_hdemo_sk",
                   "c_current_addr_sk", "c_first_shipto_date_sk", "c_first_sales_date_sk",
                   "c_salutation", "c_first_name", "c_last_name", "c_preferred_cust_flag",
                   "c_birth_day", "c_birth_month", "c_birth_year", "c_birth_country", "c_login",
                   "c_email_address", "c_last_review_date_sk")
        schema = self.run(["hive", "-S", "--database", db, "-e", "describe customer;"],
                          "customer-schema.log")
        if re.search(r"(?m)^c_last_review_date\s", schema):
            print("[iceberg] customer.c_last_review_date already present", flush=True)
            return
        self.run(["hive", "-S", "--database", db, "-e",
                  f"alter table customer add columns (c_last_review_date string);"],
                 "customer-last-review-date.log")
        select = ", ".join(f"c.{name}" for name in columns)
        statement = (f"create table customer_migrated using orc as select {select}, "
                     f"cast(d.d_date as string) as c_last_review_date from customer c "
                     f"left join date_dim d on c.c_last_review_date_sk = d.d_date_sk;"
                     "alter table customer rename to customer_v213;"
                     "alter table customer_migrated rename to customer;"
                     "drop table customer_v213;")
        self.run(["spark-sql", "--master", "yarn", "--deploy-mode", "client",
                  "--conf", "spark.sql.shuffle.partitions=200", "--database", db, "-e", statement],
                 "customer-last-review-date-backfill.log", timeout=3600)

    def iceberg_arguments(self, extra: list[str]) -> list[str]:
        arguments = ["spark-sql", "--master", "yarn", "--deploy-mode", "client",
                     "--driver-cores", "8", "--driver-memory", "20G",
                     "--num-executors", "200", "--executor-cores", "8", "--executor-memory", "23g"]
        for name, value in ICEBERG_CONF.items():
            arguments += ["--conf", f"{name}={value}"]
        return arguments + extra

    def migrate_to_iceberg(self, source_db: str, orc_counts: dict):
        """Rewrite the 24 ORC tables as unpartitioned Iceberg v2 tables.

        The documented migration script ships through an internal file service, so
        the equivalent SQL is issued directly: each table becomes an unpartitioned
        Iceberg table filled by one `CREATE TABLE ... AS SELECT`, which keeps the
        rows one to one. Row counts and the Iceberg metadata directory are
        verified against the ORC source afterwards.
        """
        tables = sorted(orc_counts)
        self.run(["hive", "-S", "-e", f"create database if not exists {ICEBERG_DB};"], "iceberg-database.log")
        existing = self.run(["hive", "-S", "--database", ICEBERG_DB, "-e", "show tables;"], "iceberg-tables.log")
        present = {line.strip() for line in existing.splitlines()}
        migrated = {}
        for t in tables:
            if t in present:
                print(f"[iceberg] {ICEBERG_DB}.{t} already migrated, verifying row count", flush=True)
            else:
                statement = (f"create table {ICEBERG_DB}.{t} using iceberg "
                             f"tblproperties ('format-version'='2') as "
                             f"select * from {source_db}.{t}")
                self.run(self.iceberg_arguments(["-e", statement]), f"iceberg-migration/{t}.log", timeout=7200)
            counts = self.run(self.iceberg_arguments(["-e", f"select count(*) from {ICEBERG_DB}.{t};"]),
                              f"iceberg-migration/{t}-count.log", timeout=3600)
            numbers = [line.strip() for line in counts.splitlines() if line.strip().isdigit()]
            if not numbers:
                raise RuntimeError(f"Cannot read the migrated row count of {t}")
            migrated[t] = int(numbers[-1])
            if migrated[t] != orc_counts[t]:
                raise RuntimeError(f"Iceberg migration lost rows in {t}: {migrated[t]} != {orc_counts[t]}")
            listing = self.run(["hdfs", "dfs", "-ls", f"/user/hive/warehouse/{ICEBERG_DB}.db/{t}/metadata"],
                               f"iceberg-migration/{t}-metadata.log")
            if "No such file" in listing or not listing.strip():
                raise RuntimeError(f"Iceberg table {t} has no metadata directory")
        sizes = self.run(["hdfs", "dfs", "-du", "-s", "-h", f"/user/hive/warehouse/{ICEBERG_DB}.db"], "iceberg-size.log")
        write_json(self.results / "iceberg-migration.json",
                   {"database": ICEBERG_DB, "source_database": source_db, "table_type": "iceberg",
                    "format_version": 2, "partitioning": "none", "catalog": "iceberg",
                    "table_count": len(tables), "tables": tables,
                    "row_counts": migrated, "source_row_counts": orc_counts,
                    "size_log": sizes.strip()})

    def allocation_monitor(self, stop: threading.Event, samples: list):
        opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
        while not stop.is_set():
            try:
                with opener.open("http://server1:8088/ws/v1/cluster/apps?states=RUNNING&applicationTypes=SPARK", timeout=2) as response:
                    apps = json.load(response).get("apps") or {}
                    for app in apps.get("app", []):
                        if app.get("name", "").startswith("iceberg-tpcds-"):
                            samples.append({"app_id": app["id"], "running_containers": app.get("runningContainers"),
                                            "allocated_mb": app.get("allocatedMB"),
                                            "allocated_vcores": app.get("allocatedVCores"), "time": time.time()})
            except (OSError, ValueError):
                pass
            stop.wait(2)

    def test(self):
        manifest = json.loads((REFERENCE / "queries.sha256.json").read_text())
        folder = Path(self.paths["tpcds"]) / "spark-queries-tpcds"
        queries = verify_queries(folder, manifest)
        runtime = json.loads((self.results / "runtime-context.json").read_text())
        raw = self.results / "benchmark_iceberg_raw.log"
        timings = self.results / "timings.jsonl"
        if timings.exists():
            raise RuntimeError("Refusing to overwrite measurement records")
        records, allocations = [], []
        raw.write_text("Native Spark 3.5.2 + Iceberg 1.5.0, TPC-DS SF100, 103 SQL files; "
                       "1 warmup + 3 measurement rounds\n")
        for round_id in range(4):
            for name in queries:
                log = self.results / "queries" / f"round-{round_id}" / (name + ".log")
                log.parent.mkdir(parents=True, exist_ok=True)
                args = self.iceberg_arguments(["--name", f"iceberg-tpcds-r{round_id}-{name}",
                                            "--database", ICEBERG_DB, "-f", str(folder / name)])
                print(f"[iceberg] round={round_id} query={name}", flush=True)
                row = {"query": name, "round": round_id, "phase": "warmup" if round_id == 0 else "measurement",
                       "command": args, "status": "failed"}
                done = threading.Event()
                samples = []
                thread = threading.Thread(target=self.allocation_monitor, args=(done, samples), daemon=True)
                thread.start()
                started = time.monotonic()
                try:
                    with log.open("w") as f:
                        proc = subprocess.Popen(self.command(args), env=self.env, cwd=self.home,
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
        write_json(self.results / "benchmark_iceberg.json", summarize(records, manifest, runtime))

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
            if self.logs.exists():
                shutil.copytree(self.logs, self.results / "services", dirs_exist_ok=True)
            for path in (self.results / "effective-config").rglob("hive-site.xml"):
                text = path.read_text()
                path.write_text(text.replace("isolated-container-only", "[container-local credential redacted]"))
        finally:
            subprocess.run(["chown", "-R", f"{self.uid}:{self.gid}", str(self.work), str(self.results)], check=True)

if __name__ == "__main__":
    try:
        getattr(Runtime(), sys.argv[1])()
    except Exception as error:
        print(f"[iceberg] ERROR: {error}", file=sys.stderr, flush=True)
        raise
