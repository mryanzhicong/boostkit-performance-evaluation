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
ORC_DB = "tpcds_bin_partitioned_decimal_orc_100"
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
# Section 10.2 of the documented Velox test: Gluten's Velox backend replaces the
# native Spark operators, the columnar buffers live in 35g of off-heap memory and
# the executor heap drops to 5g, keeping the documented 960 parallelism.
VELOX_CONF = {
    "spark.executor.extraJavaOptions": "-XX:+UseG1GC -XX:ActiveProcessorCount=8",
    "spark.task.cpus": "1", "spark.sql.orc.impl": "native",
    "spark.sql.autoBroadcastJoinThreshold": "100M",
    "spark.default.parallelism": "960", "spark.sql.shuffle.partitions": "960",
    "spark.sql.adaptive.enabled": "true", "spark.sql.adaptive.join.enabled": "true",
    "spark.sql.adaptive.skewedJoin.enabled": "true",
    "spark.serializer": "org.apache.spark.serializer.KryoSerializer",
    "spark.network.timeout": "600", "spark.sql.broadcastTimeout": "600",
    "spark.locality.wait": "0", "spark.sql.sources.parallelPartitionDiscovery.parallelism": "60",
    "spark.memory.offHeap.enabled": "true",
    "spark.memory.offHeap.size": "35g",
    "spark.plugins": "org.apache.gluten.GlutenPlugin",
    "spark.shuffle.manager": "org.apache.spark.shuffle.sort.ColumnarShuffleManager",
    # The backend is unpacked in /opt/velox (libgluten.so, libvelox.so) and found
    # through ldconfig, exactly as the documented workspace does it.
    "spark.gluten.loadLibFromJar": "false",
    # The staged onebox bundle is built on openEuler, which upstream Gluten's OS
    # whitelist does not know; the CentOS entry is the ABI-compatible one and only
    # selects the loader list, not the operator implementation. Both architectures
    # declare the same entry: the aarch64 bundle is an openEuler rebuild and the
    # x86_64 bundle is the upstream centos_7 build, and upstream Gluten 1.3.0
    # publishes no CentOS 7 list, so the version stays 8 on both sides.
    "spark.gluten.loadLibOS": "CentOS Linux",
    "spark.gluten.loadLibOSVersion": "8",
    "spark.gluten.sql.columnar.backend.lib": "velox",
    "spark.gluten.sql.columnar.maxBatchSize": "8192",
    "spark.gluten.sql.columnar.physicalJoinOptimizeEnable": "true",
    "spark.gluten.sql.columnar.physicalJoinOptimizationLevel": "19",
    "spark.gluten.sql.orc.charType.scan.fallback.enabled": "false",
    "spark.sql.adaptive.coalescePartitions.initialPartitionNum": "400",
    "spark.sql.sources.useV1SourceList": "avro",
    "spark.sql.optimizer.runtime.bloomFilter.enabled": "true",
}
PROFILE = {"yarn_vcores": 64, "yarn_memory_mb": 371200, "driver_cores": 8,
           "driver_memory": "20G", "requested_executors": 200,
           "executor_cores": 8, "executor_memory": "5g", "offheap_memory": "35g"}
# e_machine of the ELF header at offset 18: the TPC-DS generator that the
# testbench archive ships is a native binary, so its header is the cheapest proof
# that the archive matches the runner before a multi-hour generation starts.
# 183 = EM_AARCH64, 62 = EM_X86_64.
ELF_MACHINE = {"aarch64": 183, "x86_64": 62}
# Directory the Gluten bundle keeps its unpacked natives under. The aarch64
# onebox bundle uses linux/aarch64; a vendor rebuild may spell the x86_64 slot
# either way, so both spellings are accepted and the error names what was found.
NATIVE_DIRS = {"aarch64": ("aarch64",), "x86_64": ("x86_64", "amd64")}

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
        self.dataset_db = ORC_DB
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

    def run(self, args, log: str, *, as_user=True, timeout=1800, input=None, cwd=None, check=True):
        path = self.results / log
        path.parent.mkdir(parents=True, exist_ok=True)
        print("[velox]", log, " ".join(map(str, args[:4])), flush=True)
        with path.open("a") as out:
            proc = subprocess.run(self.command(args, as_user), env=self.env,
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

    def ldconfig(self) -> None:
        subprocess.run([self.ldconfig_path()], check=True)

    def ldconfig_path(self) -> str:
        for candidate in ("/sbin/ldconfig", "/usr/sbin/ldconfig"):
            if Path(candidate).is_file():
                return candidate
        raise RuntimeError("ldconfig is missing from the container")

    def sonames(self) -> set:
        """Every soname the loader can already resolve from the distribution.

        The bundle must not shadow these: openEuler ships its own zstd, lz4,
        openssl and icu, and the rest of the stack was built against them.
        """
        text = subprocess.run([self.ldconfig_path(), "-p"], capture_output=True,
                              text=True, check=True).stdout
        return {line.split()[0] for line in text.splitlines() if line.split()}

    def missing_native_dependencies(self) -> dict:
        """Resolve the natives the way the JVM does and return what is missing.

        build is the cheap place to discover this: the JVM reports one missing
        symbol at a time after YARN is up and the SF100 dataset exists, while
        ldd names every missing soname, and an immediate-binding dlopen names
        every unresolved symbol at once. The latter also sees symbols supplied
        by the other deliverables in /opt/velox, which ldd cannot.
        """
        missing, report = {}, []
        names = ("libgluten.so", "libvelox.so", "libarrow_cdata_jni.so",
                 "libarrow_dataset_jni.so")
        for name in names:
            library = Path("/opt/velox") / name
            if not library.is_file():
                continue
            proc = subprocess.run(["ldd", str(library)], capture_output=True, text=True, check=False)
            report.append(f"== ldd {library} (exit {proc.returncode})\n{proc.stdout}{proc.stderr}")
            if proc.returncode:
                raise RuntimeError(f"ldd failed on {library}: {proc.stderr.strip()}")
            for line in proc.stdout.splitlines():
                fields = line.split()
                if len(fields) >= 2 and "not found" in line:
                    missing.setdefault(fields[0], []).append(name)
        # ldd -r on one library cannot see symbols another deliverable provides
        # (libgluten and libvelox resolve each other) nor the deps directories
        # the JVM picks up from ld.so.conf, so ask the real loader for both:
        # RTLD_NOW makes it report every unresolved symbol immediately.
        probe = subprocess.run(
            [sys.executable, "-c",
             "import ctypes, os\n"
             "for name in ('libgluten.so', 'libvelox.so', 'libarrow_cdata_jni.so', 'libarrow_dataset_jni.so'):\n"
             "    path = os.path.join('/opt/velox', name)\n"
             "    if not os.path.isfile(path):\n"
             "        continue\n"
             "    try:\n"
             "        ctypes.CDLL(path, mode=os.RTLD_GLOBAL | os.RTLD_NOW)\n"
             "        print('loaded ' + name)\n"
             "    except OSError as exc:\n"
             "        print(name + ': ' + str(exc))\n"],
            capture_output=True, text=True, check=False,
            env={**os.environ, "LD_LIBRARY_PATH": "/opt/velox:/opt/velox/deps/lib:/opt/velox/deps/lib64:" + os.environ.get("LD_LIBRARY_PATH", "")})
        report.append(f"== native load probe (exit {probe.returncode})\n{probe.stdout}{probe.stderr}")
        for line in probe.stdout.splitlines():
            match = re.match(r"^([^:]+): .*undefined symbol: (\S+)", line)
            if match:
                missing.setdefault(f"undefined symbol {match.group(2)}", []).append(match.group(1))
        (self.results / "native-dependencies.log").write_text("\n".join(report))
        return missing

    def build_dependency(self, name: str, directory: str) -> list:
        """Build one pinned native dependency and install it under /opt/velox/deps.

        The bundle fixes the sonames (libglog.so.1, libgflags.so.2.2, libre2.so.9)
        and openEuler 24.03 packages different ones, so the versions have to be
        pinned by the staged sources rather than left to the distribution.
        """
        archive = Path(self.sources[name]["path"])
        tree = self.work / f"{name}-source"
        shutil.rmtree(tree, ignore_errors=True)
        tree.mkdir(parents=True)
        with tarfile.open(archive) as source:
            for member in source.getmembers():
                target = (tree / member.name).resolve()
                if not target.is_relative_to(tree.resolve()) or member.isdev():
                    raise ValueError(f"Unsafe {name} archive")
            source.extractall(tree)
        build = tree / "build"
        build.mkdir()
        # gflags and re2 default to static archives, so the shared libraries the
        # bundle links only appear when the build is told to produce them.
        options = {
            "gflags": ["-DBUILD_TESTING=OFF"],
            "glog": ["-DBUILD_TESTING=OFF", "-DWITH_GFLAGS=OFF", "-DWITH_GTEST=OFF"],
            "re2": ["-DRE2_BUILD_TESTING=OFF"],
        }[name]
        self.run(["cmake", "-S", str(tree / directory), "-B", str(build),
                  "-DCMAKE_BUILD_TYPE=Release", "-DBUILD_SHARED_LIBS=ON",
                  "-DCMAKE_INSTALL_PREFIX=/opt/velox/deps", *options],
                 f"{name}-configure.log", as_user=False, timeout=900)
        self.run(["cmake", "--build", str(build), f"-j{os.cpu_count()}"],
                 f"{name}-build.log", as_user=False, timeout=1800)
        self.run(["cmake", "--install", str(build)], f"{name}-install.log",
                 as_user=False, timeout=600)
        shutil.rmtree(tree)
        soname = {"gflags": "libgflags.so.2.2", "glog": "libglog.so.1",
                  "re2": "libre2.so.9"}[name]
        if not any(Path("/opt/velox/deps").rglob(soname)):
            raise RuntimeError(f"{name} did not install {soname} under /opt/velox/deps")
        return self.dependency_libraries(name)

    def dependency_libraries(self, name: str) -> list:
        root = Path("/opt/velox/deps")
        return sorted(lib.name for libdir in (root / "lib", root / "lib64")
                      for lib in libdir.glob(f"lib{name}*.so.*"))

    def unpack_natives(self, bundle: Path, velox_root: Path) -> tuple:
        """Take the backend and every library it links against out of the bundle.

        The bundle spells its third-party libraries with their versioned soname
        (libglog.so.1, libre2.so.11), so a filter that only accepts names ending in
        .so leaves libgluten.so without the libraries it was linked against - the
        "libglog.so.1: cannot open shared object file" failure the JVM reported on
        x86_64 while aarch64 passed, because the latter also gets a velox_deps
        archive. Libraries the distribution already ships are never overwritten:
        openEuler's own zstd, lz4, openssl and icu must keep resolving.
        """
        natives, bundled, skipped = [], [], []
        shipped = self.sonames()
        arch = os.environ["EXPECTED_ARCH"]
        prefixes = tuple(f"linux/{alias}/" for alias in NATIVE_DIRS[arch])
        with zipfile.ZipFile(bundle) as archive:
            names = archive.namelist()
            for member in names:
                if not member.startswith(prefixes) or member.endswith("/"):
                    continue
                name = Path(member).name
                if not re.search(r"\.so(\.|$)", name):
                    continue
                if name in shipped:
                    skipped.append(name)
                    continue
                target = velox_root / name
                target.write_bytes(archive.read(member))
                target.chmod(0o755)
                (natives if name in ("libgluten.so", "libvelox.so") else bundled).append(name)
        (self.results / "bundle-entries.txt").write_text("".join(f"{member}\n" for member in names))
        if not {"libgluten.so", "libvelox.so"} <= set(natives):
            shipped_dirs = sorted({name.split("/")[1] for name in names
                                   if name.startswith("linux/") and name.count("/") > 2})
            raise RuntimeError(
                "Gluten bundle carries no native libraries for "
                f"{arch} (accepted directories: {', '.join('linux/' + a + '/' for a in NATIVE_DIRS[arch])}; "
                f"bundle ships: {', '.join('linux/' + a + '/' for a in shipped_dirs) or 'none'})")
        return natives, bundled, skipped

    def optimized_bundle(self) -> Path:
        """The bundle to install: the optimized build's jar when one was produced.

        The optimized builder compiles Velox and Gluten in the same container and
        passes the resulting jar through VELOX_OPTIMIZED_BUNDLE; the base path
        keeps using the staged bundle from sources.json.
        """
        override = os.environ.get("VELOX_OPTIMIZED_BUNDLE")
        if override:
            path = Path(override)
            if not path.is_file():
                raise RuntimeError(f"VELOX_OPTIMIZED_BUNDLE does not exist: {path}")
            return path
        return Path(self.sources["velox_bundle"]["path"])

    def build_provenance(self) -> dict:
        """Source commits and archive digests the optimized builder pinned."""
        path = self.results / "build_provenance.json"
        try:
            return json.loads(path.read_text())
        except (OSError, ValueError):
            return {}

    def verify_optimized(self):
        """Refuse a results run whose bundle is not the tuned build.

        The install gate already proves that every native library resolves.  This
        gate proves the other half: that the library set came from the pinned
        GitCode sources rather than from the staged base bundle, because an
        optimized run that silently benchmarked the base jar would publish a
        fabricated tuning speedup.
        """
        bundle = self.optimized_bundle()
        provenance = self.build_provenance()
        libraries = json.loads((self.results / "velox-libraries.json").read_text())
        base = self.sources.get("velox_bundle") or {}
        problems = []
        if os.environ.get("PERF_VARIANT", "base") != "optimized":
            problems.append("PERF_VARIANT is not optimized")
        if provenance.get("build") == "x86_64-base-equivalent":
            # The vendor publishes no tuned x86_64 build, so the optimized variant
            # there *is* the base bundle.  That is the recorded contract, not a
            # fallback: the equivalence has to be stated in the provenance to pass.
            if os.environ.get("EXPECTED_ARCH") != "x86_64" or not provenance.get("note"):
                problems.append("the base-equivalence provenance is incomplete")
            write_json(self.results / "optimized-verification.json", {
                "variant": "optimized",
                "bundle": bundle.name,
                "bundle_sha256": libraries.get("bundle_sha256"),
                "base_bundle": base.get("name"),
                "equivalent_to_base": True,
                "note": provenance.get("note"),
                "problems": problems,
            })
            if problems:
                raise RuntimeError("the optimized variant is not in use: " + "; ".join(problems))
            return
        if bundle.resolve() == Path(base.get("path", "/nonexistent")).resolve():
            problems.append("the installed bundle is the staged base bundle")
        for key in ("velox_source", "gluten_source"):
            commit = (provenance.get(key) or {}).get("commit", "")
            if len(commit) != 40:
                problems.append(f"build_provenance.json carries no 40-character {key} commit")
        if libraries.get("variant") != "optimized":
            problems.append("velox-libraries.json does not record the optimized variant")
        if libraries.get("bundle_sha256") == (base.get("sha256") or ""):
            problems.append("the installed bundle has the base bundle's digest")
        archive = Path(self.paths.get("spark", "")) / "jars" / bundle.name
        if not archive.is_file():
            problems.append(f"the bundle was not installed into the Spark classpath ({archive})")
        write_json(self.results / "optimized-verification.json", {
            "variant": "optimized",
            "bundle": bundle.name,
            "bundle_sha256": libraries.get("bundle_sha256"),
            "base_bundle": base.get("name"),
            "velox_source": (provenance.get("velox_source") or {}).get("commit"),
            "gluten_source": (provenance.get("gluten_source") or {}).get("commit"),
            "problems": problems,
        })
        if problems:
            raise RuntimeError("the optimized bundle is not in use: " + "; ".join(problems))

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
                machine = ELF_MACHINE[os.environ["EXPECTED_ARCH"]]
                if header[:4] != b"\x7fELF" or int.from_bytes(header[18:20], "little") != machine:
                    raise RuntimeError(f"Wrong native generator architecture: {binary}")
        verify_queries(bench / "spark-queries-tpcds", json.loads((REFERENCE / "queries.sha256.json").read_text()))
        self.environment()
        self.rebuild_dsdgen(bench)
        hive, hadoop, spark = (Path(self.paths[n]) for n in ("hive", "hadoop", "spark"))
        jdbc = Path(self.sources["jdbc"]["path"])
        for folder in (hive / "lib", spark / "jars"):
            shutil.copy2(jdbc, folder / jdbc.name)
        # Gluten/Velox: the bundle is placed under /opt/velox exactly like the
        # documented workspace and referenced through the driver/executor extra
        # class path. Both bundles carry their third-party libraries next to the
        # backend, so unpack_natives copies them onto the loader path; the extra
        # velox_deps archive that only the aarch64 staging set has is then linked
        # into /usr/lib64, again only for names the distribution does not ship.
        bundle = self.optimized_bundle()
        velox_root = Path("/opt/velox")
        velox_root.mkdir(parents=True, exist_ok=True)
        shutil.copy2(bundle, velox_root / bundle.name)
        # The Spark entry points that Gluten replaces (the shuffle manager among
        # them) are resolved before the plugin starts, so the bundle also has to
        # sit on Spark's own class path; driver/executor extraClassPath alone is
        # too late for the shuffle manager lookup.
        shutil.copy2(bundle, Path(self.paths["spark"]) / "jars" / bundle.name)
        self.paths["velox_jar"] = str(velox_root / bundle.name)
        # Gluten loads the backend from an unpacked directory: libgluten.so and
        # libvelox.so are taken out of the bundle and linked through ldconfig, so
        # loadLibFromJar can stay false as the vendor document specifies.
        natives, bundled, skipped = self.unpack_natives(bundle, velox_root)
        Path("/etc/ld.so.conf.d/velox.conf").write_text(
            "/opt/velox\n/opt/velox/deps/lib\n/opt/velox/deps/lib64\n")
        installed = []
        deps = self.sources.get("velox_deps")
        if deps:
            staging = self.work / "velox-deps"
            staging.mkdir(exist_ok=True)
            with tarfile.open(Path(deps["path"])) as archive:
                for member in archive.getmembers():
                    target = (staging / member.name).resolve()
                    if not target.is_relative_to(staging.resolve()) or member.isdev():
                        raise ValueError("Unsafe Velox library archive")
                archive.extractall(staging)
            for lib in sorted((staging / "lib64").iterdir()):
                destination = Path("/usr/lib64") / lib.name
                if not lib.is_file() or destination.exists():
                    continue
                shutil.copy2(lib, destination)
                installed.append(lib.name)
            self.ldconfig()
            shutil.rmtree(staging)
        # The aarch64 onebox bundle links libboost_{atomic,thread,system,regex,
        # program_options,filesystem,context}.so.1.84.0, while openEuler 24.03
        # ships Boost 1.83 and Gluten's loader refuses to start without those
        # exact sonames, so the seven libraries are built from the pinned
        # upstream source in the container.  The x86_64 bundle links the 1.83
        # set instead, which the builder installs from the distribution.
        boost_libs = []
        if os.environ["EXPECTED_ARCH"] == "aarch64":
            boost_archive = Path(self.sources["boost"]["path"])
            boost_tree = self.work / "boost-source"
            shutil.rmtree(boost_tree, ignore_errors=True)
            boost_tree.mkdir(parents=True)
            with tarfile.open(boost_archive) as archive:
                for member in archive.getmembers():
                    target = (boost_tree / member.name).resolve()
                    if not target.is_relative_to(boost_tree.resolve()) or member.isdev():
                        raise ValueError("Unsafe Boost archive")
                archive.extractall(boost_tree)
            boost_source = boost_tree / "boost-1.84.0"
            self.run(["./bootstrap.sh", "--prefix=/usr/local"], "boost-bootstrap.log",
                     cwd=boost_source, as_user=False, timeout=1800)
            self.run(["./b2", f"-j{os.cpu_count()}",
                      "--with-atomic", "--with-thread", "--with-system", "--with-regex",
                      "--with-program_options", "--with-filesystem", "--with-context",
                      "link=shared", "threading=multi", "variant=release", "cxxstd=17",
                      "install"], "boost-build.log", cwd=boost_source, as_user=False,
                     timeout=3600)
            # The baseline image ships its own Boost 1.84 under /usr/local, so
            # the install prefix cannot be counted as a whole: only the seven
            # sonames this build needs are collected.
            want = ("atomic", "thread", "system", "regex", "program_options",
                    "filesystem", "context")
            boost_libs = []
            for name in want:
                matches = sorted(Path("/usr/local/lib").glob(f"libboost_{name}.so.1.84.0"))
                if not matches:
                    raise RuntimeError(f"Boost 1.84 did not install libboost_{name}")
                boost_libs.append(matches[0])
            for lib in boost_libs:
                shutil.copy2(lib, Path("/usr/lib64") / lib.name)
                installed.append(lib.name)
            self.ldconfig()
            shutil.rmtree(boost_tree)
        # The centos_7 x86_64 bundle also links libglog.so.1, libgflags.so.2.2 and
        # libre2.so.9, which openEuler 24.03 does not package at those sonames,
        # so those three are built from pinned sources as well.  The ldd gate
        # below is what proves the whole set really resolves.
        dependency_libraries = []
        if os.environ["EXPECTED_ARCH"] == "x86_64":
            for name, directory in (("gflags", "gflags-2.2.2"),
                                    ("glog", "glog-0.6.0"),
                                    ("re2", "re2-2022-06-01")):
                dependency_libraries.extend(self.build_dependency(name, directory))
            installed.extend(dependency_libraries)
            self.ldconfig()
        digest = hashlib.sha256(bundle.read_bytes()).hexdigest()
        missing = self.missing_native_dependencies()
        write_json(self.results / "velox-libraries.json",
                   {"variant": os.environ.get("PERF_VARIANT", "base"),
                    "bundle": bundle.name, "bundle_sha256": digest,
                    "provenance": self.build_provenance(),
                    "natives": sorted(natives), "bundle_libraries": sorted(bundled),
                    "system_libraries": sorted(skipped),
                    "boost": [lib.name for lib in boost_libs],
                    "dependency_libraries": sorted(dependency_libraries),
                    "external_deps": Path(deps["path"]).name if deps else None,
                    "installed_libraries": installed, "installed_count": len(installed),
                    "missing_dependencies": missing})
        if missing:
            raise RuntimeError(
                "libgluten.so/libvelox.so still miss "
                + ", ".join(f"{soname} (needed by {', '.join(users)})" for soname, users in sorted(missing.items()))
                + "; see native-dependencies.log")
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
                         "gluten": "1.3.0", "velox": "1.3.0", "velox_bundle": bundle.name,
                         "variant": os.environ.get("PERF_VARIANT", "base")})
        write_json(self.results / "versions.json", versions)
        self.run(["rpm", "-qa"], "rpm-packages.txt")
        Path(os.environ["PERF_ACTUAL_VERSION_FILE"]).write_text("1.3.0\n")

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
                # The Apache binary ships no aarch64 leveldbjni, so the default
                # LeveldbTimelineStore cannot start; the history server is not
                # part of the measured path, use the in-memory store instead.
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
                   {"resource_profile": PROFILE, "variant": os.environ.get("PERF_VARIANT", "base"),
                    "spark_conf": conf, "velox_conf": VELOX_CONF,
                    "orc_database": ORC_DB, "container_network": "bridge",
                    "container_resource_limits": "none", "hadoop_user": self.user})

    def detect_dataset_database(self) -> str:
        """The bundled testbench names its ORC schema after the DDL flavour.

        The aarch64 bundle ships the decimal DDL and creates
        tpcds_bin_partitioned_decimal_orc_<scale>; the x86_64 bundle ships the
        varchar one. Both load the same 24 tables.
        """
        listing = self.run(["hive", "-S", "-e", "show databases;"], "databases.log")
        pattern = re.compile(r"(?m)^(?P<db>tpcds_bin_partitioned_[a-z]+_orc_100)$")
        names = sorted({match.group("db") for match in pattern.finditer(listing)})
        if ORC_DB in names:
            database = ORC_DB
        elif len(names) == 1:
            database = names[0]
            print(f"[velox] dataset database {database} (testbench DDL flavour)", flush=True)
        else:
            raise RuntimeError(f"Cannot determine the TPC-DS database, found: {names}")
        self.dataset_db = database
        context_path = self.results / "runtime-context.json"
        context = json.loads(context_path.read_text())
        if context.get("orc_database") != database:
            context["orc_database"] = database
            context_path.write_text(json.dumps(context, ensure_ascii=False, indent=2, sort_keys=True) + "\n")
        return database

    def recorded_dataset_database(self) -> str:
        """The schema start actually created, not the decimal default.

        The bundled testbench names its ORC schema after the DDL flavour: the
        aarch64 bundle creates tpcds_bin_partitioned_decimal_orc_100 while the
        x86_64 one creates tpcds_bin_partitioned_varchar_orc_100. start detects it
        and records it in runtime-context.json and dataset.json, but every stage is
        a separate process, so test has to read it back instead of trusting the
        module constant - a Spark query against a missing database fails instantly
        and takes the whole measurement run with it.
        """
        context = json.loads((self.results / "runtime-context.json").read_text())
        database = context.get("orc_database") or self.detect_dataset_database()
        dataset = self.results / "dataset.json"
        if dataset.exists():
            recorded = json.loads(dataset.read_text()).get("database")
            if recorded and recorded != database:
                raise RuntimeError(
                    f"dataset.json records {recorded} but runtime-context.json says {database}")
        if database != self.dataset_db:
            print(f"[velox] dataset database {database}", flush=True)
        return database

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
        self.run(["bash", "tpcds-setup.sh", "100"], "data-generation.log", timeout=12 * 3600, cwd=bench)
        db = self.detect_dataset_database()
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
        flavoured = "decimal" if "decimal" in db else "varchar"
        write_json(self.results / "dataset.json", {"scale_factor": 100, "database": db, "format": "orc",
                   "schema": flavoured, "table_count": 24, "tables": sorted(expected), "row_count_logs": checks,
                   "data_files_sha256": hashlib.sha256((self.results / "data-files.log").read_bytes()).hexdigest()})
        self.run(["hadoop", "checknative", "-a"], "native-libraries.log", check=False)
        self.run(["hdfs", "dfsadmin", "-report"], "hdfs-report.log")
        write_json(self.results / "yarn-ready.json", self.resource_manager_nodes())
        print("[velox] complete SF100 stack and 24 ORC tables ready for Spark+Velox", flush=True)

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
            print("[velox] customer.c_last_review_date already present", flush=True)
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

    def velox_arguments(self, extra: list[str]) -> list[str]:
        jar = self.paths["velox_jar"]
        arguments = ["spark-sql", "--master", "yarn", "--deploy-mode", "client",
                     "--driver-cores", "8", "--driver-memory", "20G",
                     "--num-executors", "200", "--executor-cores", "8", "--executor-memory", "5g"]
        for name, value in VELOX_CONF.items():
            arguments += ["--conf", f"{name}={value}"]
        arguments += ["--conf", f"spark.driver.extraClassPath={jar}",
                      "--conf", f"spark.executor.extraClassPath={jar}"]
        return arguments + extra

    def allocation_monitor(self, stop: threading.Event, samples: list):
        opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
        while not stop.is_set():
            try:
                with opener.open("http://server1:8088/ws/v1/cluster/apps?states=RUNNING&applicationTypes=SPARK", timeout=2) as response:
                    apps = json.load(response).get("apps") or {}
                    for app in apps.get("app", []):
                        if app.get("name", "").startswith("velox-tpcds-"):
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
        self.dataset_db = self.recorded_dataset_database()
        runtime = json.loads((self.results / "runtime-context.json").read_text())
        raw = self.results / "benchmark_velox_raw.log"
        timings = self.results / "timings.jsonl"
        if timings.exists():
            raise RuntimeError("Refusing to overwrite measurement records")
        records, allocations = [], []
        raw.write_text("Spark 3.5.2 + Gluten 1.3.0 (Velox backend), TPC-DS SF100 ORC, "
                       "103 SQL files; 1 warmup + 3 measurement rounds\n")
        for round_id in range(4):
            for name in queries:
                log = self.results / "queries" / f"round-{round_id}" / (name + ".log")
                log.parent.mkdir(parents=True, exist_ok=True)
                args = self.velox_arguments(["--name", f"velox-tpcds-r{round_id}-{name}",
                                            "--database", self.dataset_db, "-f", str(folder / name)])
                print(f"[velox] round={round_id} query={name}", flush=True)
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
        write_json(self.results / "benchmark_velox.json", summarize(records, manifest, runtime))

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
        print(f"[velox] ERROR: {error}", file=sys.stderr, flush=True)
        raise
