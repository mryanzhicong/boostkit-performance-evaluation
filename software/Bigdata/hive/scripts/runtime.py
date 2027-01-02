#!/usr/bin/env python3
"""Container-side Hive 3.1.0 + Tez 0.10.0 + Hadoop 3.2.0 deployment and TPC-DS execution."""

from __future__ import annotations

import hashlib
import json
import os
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
import zipfile
from pathlib import Path
from typing import Any
from xml.etree import ElementTree as ET

TPCDS_TABLES = (
    "call_center",
    "catalog_page",
    "catalog_returns",
    "catalog_sales",
    "customer",
    "customer_address",
    "customer_demographics",
    "date_dim",
    "household_demographics",
    "income_band",
    "inventory",
    "item",
    "promotion",
    "reason",
    "ship_mode",
    "store",
    "store_returns",
    "store_sales",
    "time_dim",
    "warehouse",
    "web_page",
    "web_returns",
    "web_sales",
    "web_site",
)

EXPECTED_QUERY_NAMES = tuple(f"query{i}" for i in range(1, 100))
MARIADB_LOCAL_PASSWORD = "isolated-container-only"
# q72's shuffle scratch reaches ~230 GB; the /home volume cannot hold it next
# to the accumulated formal results, so the NodeManager also spills onto the
# container filesystem (a different disk) via this second local dir.
YARN_SECOND_LOCAL_DIR = "/var/lib/boostkit-yarn-local"


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, indent=2, ensure_ascii=False, allow_nan=False) + "\n", encoding="utf-8")


def write_xml_config(path: Path, properties: dict[str, str]) -> None:
    root = ET.Element("configuration")
    for name, value in properties.items():
        prop = ET.SubElement(root, "property")
        ET.SubElement(prop, "name").text = name
        ET.SubElement(prop, "value").text = str(value)
    path.parent.mkdir(parents=True, exist_ok=True)
    ET.ElementTree(root).write(path, encoding="utf-8", xml_declaration=True)


def extract_tar_safe(archive: Path, destination: Path) -> Path:
    destination.mkdir(parents=True, exist_ok=True)
    dest_resolved = destination.resolve()
    with tarfile.open(archive) as tar:
        for member in tar.getmembers():
            target = (destination / member.name).resolve()
            if not target.is_relative_to(dest_resolved) or member.isdev():
                raise ValueError(f"Unsafe archive entry in {archive.name}: {member.name}")
            if member.issym() or member.islnk():
                link_target = (target.parent if member.issym() else destination) / member.linkname
                if not link_target.resolve().is_relative_to(dest_resolved):
                    raise ValueError(f"Unsafe archive link in {archive.name}: {member.name} -> {member.linkname}")
        tar.extractall(destination)
    children = [p for p in destination.iterdir() if p.is_dir()]
    if len(children) != 1:
        raise ValueError(f"Expected one top-level directory in {archive.name}, found {len(children)}")
    return children[0]


def read_text_safe(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8", errors="replace").strip()
    except OSError:
        return "unavailable"


def configure_tpcds_setup(script: Path) -> None:
    setup = script.read_text(encoding="utf-8")
    # Keep the expected probes in conditional tests when running with bash -e.
    for probe, count in (("which hive > /dev/null 2>&1", 1), ("hdfs dfs -ls ${DIR}/${SCALE} > /dev/null", 2)):
        original = f"{probe}\nif [ $? -ne 0 ]; then"
        if setup.count(original) != count:
            raise RuntimeError(f"Unexpected Hive testbench probe in {script}: {probe}")
        setup = setup.replace(original, f"if ! {probe}; then")
    setup, databases = re.subn(
        r"(?m)^DATABASE=tpcds_bin_partitioned_(?:decimal|varchar)_\$\{FORMAT\}_\$\{SCALE\}$",
        'DATABASE="${HIVE_DB_NAME:?missing target database}"',
        setup,
    )
    setup, constraints = re.subn(
        r'(?m)^#?echo "Loading constraints"\n'
        r'#?runcommand "\$HIVE -f ddl-tpcds/bin_partitioned/add_constraints\.sql --hivevar DB=\$\{DATABASE\}"$',
        'echo "Loading constraints"\n'
        'runcommand "$HIVE --database ${DATABASE} -f ddl-tpcds/bin_partitioned/add_constraints.sql --hivevar DB=${DATABASE}"',
        setup,
    )
    if databases != 1 or constraints != 1:
        raise RuntimeError(f"Unexpected Hive testbench database or constraint setup in {script}")
    script.write_text(setup, encoding="utf-8")


def configure_tpcds_constraints(path: Path) -> str:
    sql = path.read_text(encoding="utf-8")
    # Change VARCHAR to STRING before key constraints bind to the column descriptors.
    changes = re.findall(
        r"(?m)^(alter table \w+ change column (\w+) \2 string) "
        r"constraint \$\{DB\}_\w+ not null disable novalidate rely;",
        sql,
    )
    sql, unique = re.subn(
        r"(?m)^alter table customer change column c_customer_id c_customer_id string "
        r"constraint (\$\{DB\}_cid_uq) unique disable novalidate rely;",
        r"alter table customer add constraint \1 unique (c_customer_id) disable novalidate rely;",
        sql,
    )
    if len(changes) != 14 or unique != 1:
        raise RuntimeError(f"Unexpected Hive testbench column constraints in {path}")
    sql = "\n".join(f"{statement};" for statement, _ in changes) + "\n\n" + sql
    path.write_text(sql, encoding="utf-8")
    return sql


def write_tpcds_plan_check(bench: Path, output: Path, constraints: str) -> None:
    ddl_dir = bench / "ddl-tpcds"
    source_ddl = (ddl_dir / "text/alltables.sql").read_text(encoding="utf-8")
    tables = re.findall(
        r"(?ims)^create external table if not exists (\w+)\s*\((.*?)\)\s*row format",
        source_ddl,
    )
    if sorted(name for name, _ in tables) != sorted(TPCDS_TABLES):
        raise RuntimeError("Invalid TPC-DS table definitions for the query plan check")
    statements = ["create database boostkit_tpcds_plan_check;", "use boostkit_tpcds_plan_check;"]
    for name, columns in tables:
        layout = (ddl_dir / "bin_partitioned" / f"{name}.sql").read_text(encoding="utf-8")
        partition = re.search(r"(?im)^partitioned by\s*\((\w+)\s+(\w+)\)", layout)
        if partition:
            column, column_type = partition.groups()
            columns, removed = re.subn(rf"(?im)^\s*,?\s*{column}\s+{column_type}\s*$", "", columns)
            if removed != 1:
                raise RuntimeError(f"Cannot resolve the partition column for {name}")
        columns = columns.strip().removeprefix(",").strip()
        partition_clause = f" partitioned by ({partition[1]} {partition[2]})" if partition else ""
        statements.append(f"create table {name} ({columns}){partition_clause} stored as orc;")
    statements.append(constraints)

    for name in EXPECTED_QUERY_NAMES:
        path = bench / "sample-queries-tpcds" / f"{name}.sql"
        sql = re.sub(r"(?m)^\s*--[^\n]*", "", path.read_text(encoding="utf-8"))
        queries = [part.strip() for part in sql.split(";") if part.strip()]
        if not queries or any(not re.match(r"(?i)^(?:select|with)\b", part) for part in queries):
            raise RuntimeError(f"Unexpected SQL in {path}")
        statements.append(f"!echo '[hive] compiling {name}';")
        statements.extend(f"explain {query};" for query in queries)
    statements.extend(("use default;", "drop database boostkit_tpcds_plan_check cascade;"))
    output.write_text("\n".join(statements) + "\n", encoding="utf-8")


def tez_am_launch_cmd_opts(tez_container_mb: int) -> str:
    """Scale Tez AM JVM heap to ~80% of container memory instead of Tez's -Xmx1024m default."""
    heap_mb = max(1024, int(tez_container_mb * 0.8))
    return f"-Xmx{heap_mb}m -XX:+UseG1GC -XX:+ExitOnOutOfMemoryError"


def configure_capacity_scheduler(path: Path, max_am_percent: str = "0.5") -> None:
    """Raise YARN CapacityScheduler AM resource cap so transitioning AMs do not queue new queries."""
    if not path.is_file():
        return
    tree = ET.parse(path)
    root = tree.getroot()
    updated = False
    for prop in root.findall("property"):
        name_el = prop.find("name")
        if name_el is not None and (name_el.text or "").strip() == "yarn.scheduler.capacity.maximum-am-resource-percent":
            val_el = prop.find("value")
            if val_el is None:
                val_el = ET.SubElement(prop, "value")
            val_el.text = max_am_percent
            updated = True
    if not updated:
        prop = ET.SubElement(root, "property")
        ET.SubElement(prop, "name").text = "yarn.scheduler.capacity.maximum-am-resource-percent"
        ET.SubElement(prop, "value").text = max_am_percent
    tree.write(path, encoding="utf-8", xml_declaration=True)


def extract_yarn_app_ids(log_text: str) -> list[str]:
    """Return unique YARN application IDs referenced in a Hive query log in order of appearance."""
    seen: list[str] = []
    for app_id in re.findall(r"\bapplication_\d+_\d+\b", log_text):
        if app_id not in seen:
            seen.append(app_id)
    return seen


def hive_server_tuning_properties() -> dict[str, str]:
    """Fixed Hive/Tez server-side properties from guide section 5.5."""
    return {
        "hive.auto.convert.join.noconditionaltask.size": "5798205849",
        "hive.auto.convert.sortmerge.join.to.mapjoin": "true",
        "hive.convert.join.bucket.mapjoin.tez": "false",
        "hive.default.fileformat.managed": "ORC",
        "hive.driver.parallel.compilation": "true",
        "hive.enforce.sortmergebucketmapjoin": "true",
        "hive.limit.optimize.enable": "true",
        "hive.limit.pushdown.memory.usage": "0.04",
        "hive.mapjoin.bucket.cache.size": "10000",
        "hive.mapjoin.hybridgrace.hashtable": "false",
        "hive.mapred.reduce.tasks.speculative.execution": "false",
        "hive.optimize.bucketmapjoin": "true",
        "hive.optimize.dynamic.partition.hashjoin": "true",
        "hive.optimize.index.filter": "true",
        "hive.optimize.metadataonly": "true",
        "hive.prewarm.numcontainers": "3",
        "hive.stats.fetch.column.stats": "false",
        "hive.stats.fetch.partition.stats": "true",
        "hive.tez.auto.reducer.parallelism": "true",
        "hive.tez.bucket.pruning": "true",
        "hive.tez.cartesian-product.enabled": "true",
        "hive.tez.exec.print.summary": "true",
        "hive.tez.java.opts": (
            "-server -Djava.net.preferIPv4Stack=true -XX:NewRatio=8 -XX:+UseNUMA "
            "-XX:+UseG1GC -XX:+ResizeTLAB -XX:+PrintGCDetails -verbose:gc -XX:+PrintGCTimeStamps"
        ),
        "hive.vectorized.execution.mapjoin.minmax.enabled": "true",
        "hive.vectorized.execution.mapjoin.native.fast.hashtable.enabled": "true",
        "hive.vectorized.groupby.checkinterval": "4096",
        "hive.vectorized.groupby.maxentries": "100000",
        "hive.cli.print.current.db": "false",
        "hive.cli.print.header": "false",
    }


# Session-level settings that the benchmark applies to every query on top of the guide's
# section 5.6 / 7.3 parameter set.
#
# Hive 3.1.0 deadlocks inside HiveSplitGenerator when dynamic partition pruning is enabled
# and the DAG is large: the AM thread parks in
# DynamicPartitionPruner.processEvents -> LinkedBlockingQueue.take while waiting for a
# semijoin branch that cannot be scheduled before input initialization completes. The YARN
# application then reports progress 0% with only the AM container alive. query14 reproduces
# this deterministically (26+ minutes, no progress); with DPP disabled the same query
# finishes in ~160 s, so the base variant disables DPP for all 99 queries to keep the
# session parameter set uniform.
SESSION_BASE_OVERRIDES: dict[str, str] = {
    "hive.tez.dynamic.partition.pruning": "false",
}

# Per-query session overrides that keep the upstream engine from failing on a single query.
# Hive 3.1.0 throws NullPointerException in PTFRowContainer.first() while PTFOperator.closeOp
# finishes a window-function partition that received no rows. It reproduces whenever a window
# query's plan allocates more reducers than the grouped input can fill: query53 failed on the
# CRC aarch64 runner and query63 failed on the Blue aarch64 runner, both in Reducer N with
# "Hive Runtime Error while closing operators: null". Raising the bytes-per-reducer input
# collapses the reducer count, so every reducer gets rows and the same queries complete in
# ~34 s / ~27 s with identical result sets. Every TPC-DS query containing a window function is
# covered, not just the two that failed, because which reducer ends up empty depends on the
# runtime split of the filtered input.
PTF_QUERY_NAMES = frozenset(
    {
        "query12",
        "query20",
        "query36",
        "query44",
        "query47",
        "query49",
        "query51",
        "query53",
        "query57",
        "query63",
        "query67",
        "query70",
        "query86",
        "query89",
        "query98",
    }
)
PTF_REDUCER_BYTES_PER_REDUCER = str(4 * 1024**3)

QUERY_SESSION_OVERRIDES: dict[str, dict[str, str]] = {
    sqlname: {"hive.exec.reducers.bytes.per.reducer": PTF_REDUCER_BYTES_PER_REDUCER}
    for sqlname in PTF_QUERY_NAMES
}
# query63 keeps the empty-partition NPE even with fewer, larger reducers: with auto-parallelism
# shrinking the window vertex, a reducer that receives no rows still makes
# PTFRowContainer.first() throw (five consecutive runs failed at the 4 GiB setting, while the
# other eight window queries stayed green). Pinning it to a single reducer removes the empty
# partition completely and keeps the observed runtime at ~34 s.
QUERY_SESSION_OVERRIDES["query63"] = {
    **QUERY_SESSION_OVERRIDES["query63"],
    "hive.exec.reducers.max": "1",
}

# query72 needs the opposite of the global DPP setting: with pruning disabled its DAG parks at
# 74.4% for over 35 minutes on a 64 vCore container, while enabling DPP finishes the same query
# in 508 s. The per-query override is applied after SESSION_BASE_OVERRIDES, so the last
# --hiveconf wins and this query keeps pruning on. query14 keeps DPP off.
QUERY_SESSION_OVERRIDES["query72"] = {"hive.tez.dynamic.partition.pruning": "true"}

# query64 scans a cross-product plan that was still running at 65.8% after 68 minutes on a
# cold 64 vCore container, so it keeps a two hour budget instead of failing the run. It
# completes much faster on a warm cache (72 s measured), which is why the budget is a safety
# net rather than the expected runtime. query72 no longer needs one: with DPP enabled it
# finishes in 508 s.
QUERY_TIMEOUT_OVERRIDES: dict[str, int] = {
    "query64": 7200,
    # query72 spends most of its runtime in DAG initialization on the container stack (the
    # first task does not report before ~10 minutes), so a 30 minute budget cuts it twice
    # before it can reach the reducers. The measured run is 508 s.
    "query72": 3600,
}

# A query that stays below this progress percentage without moving is treated as stalled:
# query18 reproduced a DAG that sat at 0% for the whole 30 minute budget and then completed in
# 39 s when retried. Progress above the ceiling is the long tail of a heavy DAG (query64 sat
# at 65.8%, query72 at 74.4%) and must be left to the per-query timeout instead.
STALL_PROGRESS_CEILING = 5.0

# A frozen DAG is a stall at any progress level once it has not moved for this long. query64
# spent two hours at the same progress in a container run while the wider per-query budget
# waited for it; a warmed retry then finished in 60 s, so hanging on is pure waste.
STALL_FLAT_SECONDS = 1800

# Queries whose DAG initialization legitimately stays below STALL_PROGRESS_CEILING for longer
# than a couple of minutes: query72 needs ~10 minutes there on the container stack and was
# killed twice by the initialization rule. A stalled DAG is still caught by STALL_FLAT_SECONDS.
QUERY_INIT_STALL_OVERRIDES: dict[str, int] = {
    "query72": 0,
}

# Per-query overrides for STALL_FLAT_SECONDS. query72's heaviest vertex sits at a frozen
# YARN progress (74.4%) for over 30 minutes while its tasks are still completing (the
# captured container logs show counters advancing into task _000143), so the flat rule
# kills a healthy run. Its own timeout (3600 s) remains the hard bound; a genuinely
# frozen DAG still cannot outlive it.
QUERY_FLAT_STALL_OVERRIDES: dict[str, int] = {
    "query72": 3600,
}


def dag_init_stall_seconds(sqlname: str, default: int) -> int:
    """Per-query DAG-initialization stall window; 0 disables the below-ceiling rule."""
    return int(QUERY_INIT_STALL_OVERRIDES.get(sqlname, default))


def dag_flat_stall_seconds(sqlname: str, default: int) -> int:
    """Per-query frozen-DAG stall window; the heavy long-tail DAGs defer to their timeout."""
    return int(QUERY_FLAT_STALL_OVERRIDES.get(sqlname, default))


def ownership_commands(work: Path, results: Path, runtime_dir: Path, uid: int, gid: int) -> list[list[str]]:
    """chown commands that hand the task directories back to the Runner user.

    MariaDB runs as the system ``mysql`` user, so its datadir must be handed back to that user
    after the recursive chown to the Runner: otherwise ``./hive/`` becomes unreadable for
    ``mariadbd`` (errno 13) and a metastore restart fails with
    "Required table missing: GLOBAL_PRIVS".
    """
    commands = [["chown", "-R", f"{uid}:{gid}", str(work), str(results)]]
    mysql_dir = runtime_dir / "mariadb"
    if mysql_dir.is_dir():
        commands.append(["chown", "-R", "mysql:mysql", str(mysql_dir)])
    return commands


def query_timeout_seconds(sqlname: str, default: int) -> int:
    """Per-query wall clock budget; heavy cross-product plans get a longer one."""
    return int(QUERY_TIMEOUT_OVERRIDES.get(sqlname, default))


def session_hiveconf_args(tez_container_mb: int, reducers_max: int, sqlname: str) -> list[str]:
    """Fixed session-level --hiveconf arguments from guide section 5.6 / 7.3."""
    # Local scratch must live on the mounted volume: the MapJoin row-container
    # overflow of a heavy query (query72 spills ~190 GB) defaults to
    # java.io.tmpdir inside the container, whose disk is a different and much
    # smaller volume than the work dir.
    work = os.environ.get("PERF_WORK_DIR", "/home/runner/boostkit-perf")
    local_scratch = f"{work}/tmp/hive-local/{sqlname}"
    pairs = [
        ("hive.execution.engine", "tez"),
        ("hive.cbo.enable", "true"),
        ("hive.exec.compress.intermediate", "true"),
        ("hive.exec.local.scratchdir", local_scratch),
        ("hive.downloaded.resources.dir", f"{local_scratch}/resources"),
        ("hive.query.log.location", f"{local_scratch}/querylog.log"),
        ("hive.mapjoin.followby.gby.localtask.max.memory.usage", "0.30"),
        ("hive.mapjoin.localtask.max.memory.usage", "0.30"),
        ("hive.tez.container.size", str(tez_container_mb)),
        ("tez.am.resource.memory.mb", str(tez_container_mb)),
        ("tez.task.resource.memory.mb", str(tez_container_mb)),
        ("tez.runtime.io.sort.mb", "128"),
        ("tez.am.container.reuse.enabled", "true"),
        ("hive.merge.tezfiles", "true"),
        ("hive.exec.reducers.max", str(reducers_max)),
        ("hive.map.aggr", "true"),
        ("hive.vectorized.execution.enabled", "true"),
        ("hive.auto.convert.join", "true"),
        ("hive.auto.convert.join.noconditionaltask", "true"),
        ("hive.convert.join.bucket.mapjoin.tez", "false"),
        ("hive.cli.tez.session.async", "false"),
        ("hive.fetch.task.conversion", "none"),
        ("hive.session.id", sqlname),
    ]
    pairs.extend(SESSION_BASE_OVERRIDES.items())
    pairs.extend(QUERY_SESSION_OVERRIDES.get(sqlname, {}).items())
    args: list[str] = []
    for k, v in pairs:
        args.extend(["--hiveconf", f"{k}={v}"])
    return args


class HiveRuntime:
    def __init__(self) -> None:
        self.work = Path(os.environ["PERF_WORK_DIR"])
        self.results = Path(os.environ["RESULTS_DIR"])
        self.uid = int(os.environ["BENCH_UID"])
        self.gid = int(os.environ["BENCH_GID"])
        self.arch = os.environ["EXPECTED_ARCH"]
        self.version = os.environ.get("SOFTWARE_VERSION", "3.1.0")
        # Dataset scale adapts to the runner (matches assets.py preflight).
        if os.environ.get("EXPECTED_ARCH") == "x86_64":
            # x86_64 runner: fixed SF30 (matches assets.py preflight).
            self.scale = 30
        else:
            self.scale = int(os.environ.get("HIVE_SCALE", "100"))
        self.db_name = os.environ.get("HIVE_DB_NAME", f"tpcds_bin_partitioned_decimal_orc_{self.scale}")
        self.replication = int(os.environ.get("HIVE_REPLICATION", "1"))
        self.yarn_memory_mb = int(os.environ.get("HIVE_YARN_MEMORY_MB", "230000"))
        self.yarn_vcores = int(os.environ.get("HIVE_YARN_VCORES", "64"))
        self.tez_container_mb = int(os.environ.get("HIVE_TEZ_CONTAINER_MB", "7168"))
        self.reducers_max = int(os.environ.get("HIVE_REDUCERS_MAX", "200"))
        self.query_timeout = int(os.environ.get("HIVE_QUERY_TIMEOUT_SECONDS", "1800"))
        self.query_retries = int(os.environ.get("HIVE_QUERY_RETRIES", "1"))
        self.dag_init_stall_seconds = int(os.environ.get("HIVE_DAG_INIT_STALL_SECONDS", "600"))
        self.dag_flat_stall_seconds = int(os.environ.get("HIVE_DAG_FLAT_STALL_SECONDS", "1800"))
        self.datagen_timeout = int(os.environ.get("HIVE_DATA_GEN_TIMEOUT_SECONDS", "28800"))
        self.start_timeout = int(os.environ.get("HIVE_START_TIMEOUT_SECONDS", "600"))

        self.packages = self.work / "packages"
        self.runtime_dir = self.work / "runtime"
        self.home = self.work / "home"
        self.logs = self.runtime_dir / "logs"
        self.state_file = self.work / "runtime.json"
        self.sources = json.loads((self.work / "sources.json").read_text(encoding="utf-8"))
        self.paths: dict[str, str] = (
            json.loads(self.state_file.read_text(encoding="utf-8")) if self.state_file.is_file() else {}
        )
        self.user = self.paths.get("user", "bench")

        self.env = os.environ.copy()
        self.env.update(
            {
                "HOME": str(self.home),
                "LANG": "C.UTF-8",
                "LC_ALL": "C.UTF-8",
                "NO_PROXY": "localhost,127.0.0.1,server1",
                "no_proxy": "localhost,127.0.0.1,server1",
                "TMPDIR": str(self.work / "tmp"),
                "JMXDISABLE": "true",
            }
        )
        self.env.pop("JAVA_TOOL_OPTIONS", None)
        self.env.pop("HADOOP_CLASSPATH", None)
        if self.paths:
            self._configure_env()

    def _configure_env(self) -> None:
        self.env["JAVA_HOME"] = self.paths["java"]
        self.env["HADOOP_HOME"] = self.paths["hadoop"]
        self.env["HADOOP_MAPRED_HOME"] = self.paths["hadoop"]
        self.env["HIVE_HOME"] = self.paths["hive"]
        self.env["TEZ_HOME"] = self.paths["tez"]
        self.env["ZOOKEEPER_HOME"] = self.paths["zookeeper"]
        self.env["HADOOP_CONF_DIR"] = str(Path(self.paths["hadoop"]) / "etc/hadoop")
        self.env["HIVE_CONF_DIR"] = str(Path(self.paths["hive"]) / "conf")
        self.env["TEZ_CONF_DIR"] = str(Path(self.paths["tez"]) / "conf")
        self.env["PATH"] = (
            f"{self.paths['java']}/bin:{self.paths['hadoop']}/bin:{self.paths['hive']}/bin:"
            f"{self.paths['zookeeper']}/bin:/usr/bin:/bin:/usr/sbin:/sbin"
        )
        self.env["HADOOP_LOG_DIR"] = str(self.logs / "hadoop")
        self.env["YARN_LOG_DIR"] = str(self.logs / "hadoop")
        self.env["HADOOP_PID_DIR"] = str(self.runtime_dir / "pids")
        self.env["YARN_PID_DIR"] = str(self.runtime_dir / "pids")
        self.env["ZOO_LOG_DIR"] = str(self.logs / "zookeeper")
        self.env["HIVE_LOG_DIR"] = str(self.logs / "hive")
        self.env["HADOOP_HEAPSIZE"] = "10000"

    def _chown_owned(self) -> None:
        for command in ownership_commands(self.work, self.results, self.runtime_dir, self.uid, self.gid):
            subprocess.run(command, check=False)
        tmp_dir = self.work / "tmp"
        if tmp_dir.is_dir():
            os.chmod(tmp_dir, 0o1777)

    def _cmd(self, args: list[str], as_user: bool = True) -> list[str]:
        if not as_user:
            return [str(a) for a in args]
        return ["runuser", "-u", self.user, "--", *(str(a) for a in args)]

    def run(
        self,
        args: list[str],
        log_rel: str,
        *,
        as_user: bool = True,
        timeout: int = 1800,
        input_text: str | None = None,
        cwd: Path | None = None,
        check: bool = True,
        extra_env: dict[str, str] | None = None,
    ) -> str:
        log_path = self.results / log_rel
        log_path.parent.mkdir(parents=True, exist_ok=True)
        run_env = self.env if extra_env is None else {**self.env, **extra_env}
        print(f"[hive] {log_rel}: {' '.join(map(str, args[:5]))}", flush=True)
        with log_path.open("a", encoding="utf-8") as handle:
            proc = subprocess.run(
                self._cmd(args, as_user=as_user),
                env=run_env,
                cwd=cwd or self.home,
                input=input_text,
                text=True,
                stdout=handle,
                stderr=subprocess.STDOUT,
                timeout=timeout,
                check=False,
            )
        text = log_path.read_text(encoding="utf-8", errors="replace")
        if proc.returncode != 0 and check:
            print(text[-6000:], flush=True)
            raise RuntimeError(f"{log_rel} exited with code {proc.returncode}")
        return text

    def background(self, args: list[str], log_rel: str, *, as_user: bool = True) -> None:
        log_path = self.logs / log_rel
        log_path.parent.mkdir(parents=True, exist_ok=True)
        with log_path.open("a", encoding="utf-8") as handle:
            proc = subprocess.Popen(
                self._cmd(args, as_user=as_user),
                env=self.env,
                cwd=self.home,
                stdout=handle,
                stderr=subprocess.STDOUT,
                start_new_session=True,
            )
        with (self.runtime_dir / "services.jsonl").open("a", encoding="utf-8") as handle:
            handle.write(json.dumps({"pid": proc.pid, "log": str(log_path)}) + "\n")

    def wait_port(self, port: int, timeout: int | None = None) -> None:
        deadline = time.monotonic() + (timeout or self.start_timeout)
        while time.monotonic() < deadline:
            try:
                with socket.create_connection(("server1", port), timeout=2):
                    return
            except OSError:
                time.sleep(2)
        raise RuntimeError(f"Service on server1:{port} did not become ready within {timeout or self.start_timeout}s")

    def yarn_nodes(self) -> list[dict[str, Any]]:
        opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
        try:
            with opener.open("http://server1:8088/ws/v1/cluster/nodes", timeout=10) as resp:
                nodes = (json.load(resp).get("nodes") or {}).get("node") or []
        except (OSError, ValueError):
            return []
        return [
            {
                "node_id": n.get("nodeHostName"),
                "state": n.get("state"),
                "running_containers": n.get("numContainers"),
                "used_memory_mb": n.get("usedMemoryMB"),
                "available_memory_mb": n.get("availMemoryMB"),
                "available_vcores": n.get("availVirtualCores"),
            }
            for n in nodes
        ]

    def yarn_active_apps(self) -> list[dict[str, Any]]:
        opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
        url = "http://server1:8088/ws/v1/cluster/apps?states=NEW,NEW_SAVING,SUBMITTED,ACCEPTED,RUNNING"
        try:
            with opener.open(url, timeout=10) as resp:
                apps = (json.load(resp).get("apps") or {}).get("app") or []
        except (OSError, ValueError):
            return []
        return [
            {
                "id": a.get("id"),
                "name": a.get("name"),
                "state": a.get("state"),
                "allocated_mb": a.get("allocatedMB"),
                "progress": a.get("progress"),
                "running_containers": a.get("runningContainers"),
            }
            for a in apps
        ]

    def query_timeout_seconds(self, sqlname: str) -> int:
        """Per-query wall clock budget; heavy cross-product plans get a longer one."""
        return query_timeout_seconds(sqlname, self.query_timeout)

    @staticmethod
    def is_dag_init_stall(progress: float | None, running_containers: int | None) -> bool:
        """True while a query's DAG sits at 0% with only its AM container alive."""
        return (progress or 0.0) <= 0.0 and (running_containers or 0) <= 1

    @staticmethod
    def is_low_progress_stall(
        progress: float | None, idle_seconds: float, threshold_seconds: int
    ) -> bool:
        """True when a query stays below STALL_PROGRESS_CEILING without any progress."""
        return (progress or 0.0) < STALL_PROGRESS_CEILING and idle_seconds >= threshold_seconds

    @staticmethod
    def is_flat_stall(idle_seconds: float, threshold_seconds: int) -> bool:
        """True when a DAG has not moved at all for a long time, whatever its progress level."""
        return idle_seconds >= threshold_seconds

    def _query_app(self, sqlname: str) -> dict[str, Any] | None:
        """Active YARN application of a benchmark query (its Tez session is named HIVE-<query>)."""
        marker = f"HIVE-{sqlname}"
        for app in self.yarn_active_apps():
            if app.get("name") == marker:
                return app
        return None

    def _kill_process_group(self, proc: subprocess.Popen[Any]) -> None:
        try:
            os.killpg(proc.pid, signal.SIGTERM)
            time.sleep(5)
            if proc.poll() is None:
                os.killpg(proc.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass

    def _kill_query_app(self, app_id: str) -> None:
        if not app_id:
            return
        subprocess.run(
            self._cmd(["yarn", "application", "-kill", app_id], as_user=True),
            env=self.env,
            cwd=self.home,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=60,
            check=False,
        )

    def _wait_for_yarn_idle(self, timeout_s: int = 120) -> None:
        deadline = time.monotonic() + timeout_s
        while True:
            active = self.yarn_active_apps()
            if not active:
                return
            if time.monotonic() >= deadline:
                ids = ", ".join(f"{a.get('id')}({a.get('state')})" for a in active)
                print(f"[hive] WARNING: YARN still has active apps before queries: {ids}", flush=True)
                return
            time.sleep(2)

    def _capture_failed_app_diagnostics(self, sqlname: str, app_id: str, *, timed_out: bool) -> None:
        dest = self.results / "diagnostics" / "failed-apps" / f"{sqlname}-{app_id}"
        dest.mkdir(parents=True, exist_ok=True)
        yarn_log_dir = self.runtime_dir / "yarn/log" / app_id
        if yarn_log_dir.is_dir():
            try:
                shutil.copytree(yarn_log_dir, dest / "container-logs", dirs_exist_ok=True)
            except Exception:
                pass
        if timed_out:
            jstack_bin = Path(self.paths.get("java", "")) / "bin/jstack"
            if jstack_bin.is_file():
                try:
                    pids = subprocess.check_output(["pgrep", "-f", app_id], text=True, timeout=10).split()
                except Exception:
                    pids = []
                dumps: list[str] = []
                for pid in pids:
                    try:
                        dump = subprocess.check_output(
                            self._cmd([str(jstack_bin), pid], as_user=True),
                            env=self.env,
                            text=True,
                            stderr=subprocess.STDOUT,
                            timeout=20,
                        )
                        dumps.append(f"=== jstack pid={pid} ===\n{dump}\n")
                    except Exception as exc:
                        dumps.append(f"=== jstack pid={pid} failed: {exc} ===\n")
                if dumps:
                    (dest / "am-jstack.txt").write_text("\n".join(dumps), encoding="utf-8")
            subprocess.run(
                self._cmd(["yarn", "application", "-kill", app_id], as_user=True),
                env=self.env,
                cwd=self.home,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                timeout=30,
                check=False,
            )
            time.sleep(2)
            if yarn_log_dir.is_dir():
                try:
                    shutil.copytree(yarn_log_dir, dest / "container-logs-after-kill", dirs_exist_ok=True)
                except Exception:
                    pass
        else:
            try:
                out = subprocess.check_output(
                    self._cmd(["yarn", "logs", "-applicationId", app_id], as_user=True),
                    env=self.env,
                    cwd=self.home,
                    text=True,
                    stderr=subprocess.STDOUT,
                    timeout=60,
                )
            except Exception as exc:
                out = f"yarn logs failed: {exc}\n"
            (dest / "yarn-logs.txt").write_text(out[-2_000_000:], encoding="utf-8")

    def _ensure_bench_user(self) -> None:
        try:
            self.user = pwd.getpwuid(self.uid).pw_name
        except KeyError:
            if subprocess.run(["getent", "group", str(self.gid)], stdout=subprocess.DEVNULL).returncode != 0:
                subprocess.run(["groupadd", "-g", str(self.gid), "bench"], check=True)
            subprocess.run(
                [
                    "useradd", "-u", str(self.uid), "-g", str(self.gid),
                    "-M", "-d", str(self.home), "-s", "/bin/bash", "bench",
                ],
                check=True,
            )
            self.user = "bench"
        self.paths["user"] = self.user

    def _rebuild_dsdgen(self, bench: Path) -> None:
        """Rebuild dsdgen with a 4096-byte command buffer and NULL-safe error reporting.

        Upstream dsdgen keeps reconstructed argv in char g_szCommandLine[201] and
        triggers SIGSEGV (exit 139) under long YARN task directories.
        """
        tools = bench / "tpcds-gen/target/tools"
        driver = tools / "driver.c"
        text = driver.read_text(encoding="utf-8")
        text = text.replace("char g_szCommandLine[201];", "char g_szCommandLine[4096];")
        text = text.replace(
            "if ((nCommandLineLength + nArgLength) >= 200)",
            "if ((nCommandLineLength + nArgLength) >= (int)sizeof(g_szCommandLine))",
        )
        if "sizeof(g_szCommandLine)" not in text:
            raise RuntimeError("Unexpected dsdgen driver.c command-line buffer layout")
        driver.write_text(text, encoding="utf-8")

        errors = tools / "error_msg.c"
        etext = errors.read_text(encoding="utf-8")
        etext = etext.replace(
            "   char e_msg[128];",
            '   char e_msg[128];\n'
            '   char *pFileName = (pCurrentFile == NULL) ? "command line" : pCurrentFile->name;\n'
            '   int nLineNumber = (pCurrentFile == NULL) ? 0 : pCurrentFile->line_number;',
            1,
        )
        etext = etext.replace("pCurrentFile->line_number, pCurrentFile->name", "nLineNumber, pFileName")
        if "nLineNumber, pFileName" not in etext:
            raise RuntimeError("Unexpected dsdgen error_msg.c layout")
        errors.write_text(etext, encoding="utf-8")

        self.run(["make", "-f", "makefile", "clean"], "build-logs/dsdgen-clean.log", cwd=tools, as_user=False, check=False)
        self.run(
            [
                "make", "-f", "makefile", "dsdgen", "CC=gcc",
                "CFLAGS=-D_FILE_OFFSET_BITS=64 -D_LARGEFILE_SOURCE -DYYDEBUG -DLINUX -fcommon -O2",
            ],
            "build-logs/dsdgen-build.log",
            cwd=tools,
            as_user=False,
            timeout=1800,
        )
        self.run(
            ["jar", "cf", "lib/dsdgen.jar", "tools"],
            "build-logs/dsdgen-jar.log",
            cwd=bench / "tpcds-gen/target",
            as_user=False,
        )
        probe = (
            self.work
            / "dsdgen-probe/runtime/yarn/local/usercache/bench/appcache/application_0_0001/container_0_0001_01_000001"
        )
        probe.mkdir(parents=True, exist_ok=True)
        self.run(
            [
                "./dsdgen", "-dir", str(probe), "-table", "call_center",
                "-force", "Y", "-scale", "100", "-parallel", "100", "-child", "1",
            ],
            "build-logs/dsdgen-probe.log",
            cwd=tools,
            as_user=False,
            timeout=600,
        )
        if not list(probe.glob("call_center_*.dat")):
            raise RuntimeError("Rebuilt dsdgen probe produced no rows")
        shutil.rmtree(self.work / "dsdgen-probe")

    def _write_configs(self) -> None:
        hadoop = Path(self.paths["hadoop"])
        hconf = hadoop / "etc/hadoop"
        hive = Path(self.paths["hive"])
        tez = Path(self.paths["tez"])
        zk = Path(self.paths["zookeeper"])

        classpath = ",".join(
            [
                str(hconf),
                f"{hadoop}/share/hadoop/common/*",
                f"{hadoop}/share/hadoop/common/lib/*",
                f"{hadoop}/share/hadoop/hdfs/*",
                f"{hadoop}/share/hadoop/hdfs/lib/*",
                f"{hadoop}/share/hadoop/mapreduce/*",
                f"{hadoop}/share/hadoop/mapreduce/lib/*",
                f"{hadoop}/share/hadoop/yarn/*",
                f"{hadoop}/share/hadoop/yarn/lib/*",
            ]
        )

        # 1. core-site.xml
        core_props = {
            "fs.defaultFS": "hdfs://server1:9000",
            "hadoop.tmp.dir": str(self.runtime_dir / "hadoop-tmp"),
            "ipc.client.connect.max.retries": "100",
            "ipc.client.connect.retry.interval": "10000",
            f"hadoop.proxyuser.{self.user}.hosts": "*",
            f"hadoop.proxyuser.{self.user}.groups": "*",
            "hadoop.proxyuser.root.hosts": "*",
            "hadoop.proxyuser.root.groups": "*",
        }
        write_xml_config(hconf / "core-site.xml", core_props)

        # 2. hdfs-site.xml (guide 4.5.3 + 5.4 HDFS tuning; replication=1 default)
        hdfs_props = {
            "dfs.replication": str(self.replication),
            "dfs.namenode.name.dir": str(self.runtime_dir / "hdfs/nn"),
            "dfs.datanode.data.dir": str(self.runtime_dir / "hdfs/dn"),
            "dfs.namenode.checkpoint.dir": str(self.runtime_dir / "hdfs/checkpoint"),
            "dfs.namenode.http-address": "server1:50070",
            "dfs.http.address": "server1:50070",
            "dfs.namenode.http-bind-host": "0.0.0.0",
            "dfs.datanode.handler.count": "600",
            "dfs.namenode.handler.count": "600",
            "dfs.namenode.service.handler.count": "600",
            "ipc.server.handler.queue.size": "300",
            "dfs.webhdfs.enabled": "true",
            # Guide 5.4 HDFS tuning
            "dfs.datanode.max.transfer.threads": "16384",
            "dfs.client.block.write.replace-datanode-on-failure.enable": "true",
            "dfs.client.block.write.replace-datanode-on-failure.policy": "NEVER",
        }
        write_xml_config(hconf / "hdfs-site.xml", hdfs_props)

        # 3. mapred-site.xml (guide 4.5.4)
        mapred_props = {
            "mapreduce.framework.name": "yarn",
            "mapreduce.job.reduce.slowstart.completedmaps": "0.88",
            "mapreduce.application.classpath": classpath,
            "mapreduce.map.memory.mb": "6144",
            "mapreduce.reduce.memory.mb": "6144",
            "mapreduce.map.java.opts": "-Xmx5530m",
            "mapreduce.reduce.java.opts": "-Xmx2765m",
            "mapred.child.java.opts": "-Xmx2048m -Xms2048m",
            "mapred.reduce.parallel.copies": "20",
            "yarn.app.mapreduce.am.env": f"HADOOP_MAPRED_HOME={hadoop}",
            "mapreduce.map.env": f"HADOOP_MAPRED_HOME={hadoop}",
            "mapreduce.reduce.env": f"HADOOP_MAPRED_HOME={hadoop}",
            "mapreduce.job.counters.max": "1000",
        }
        write_xml_config(hconf / "mapred-site.xml", mapred_props)

        # 4. yarn-site.xml (guide 4.5.5 + MemoryTimelineStore for cross-arch compatibility)
        yarn_props = {
            "yarn.nodemanager.aux-services": "mapreduce_shuffle",
            "yarn.resourcemanager.hostname": "server1",
            "yarn.resourcemanager.bind-host": "0.0.0.0",
            "yarn.nodemanager.resource.memory-mb": str(self.yarn_memory_mb),
            "yarn.scheduler.maximum-allocation-mb": str(self.yarn_memory_mb),
            "yarn.scheduler.minimum-allocation-mb": "1024",
            "yarn.nodemanager.resource.cpu-vcores": str(self.yarn_vcores),
            "yarn.scheduler.maximum-allocation-vcores": str(self.yarn_vcores),
            "yarn.scheduler.minimum-allocation-vcores": "1",
            "yarn.log-aggregation-enable": "true",
            "yarn.client.nodemanager-connect.max-wait-ms": "300000",
            "yarn.nodemanager.vmem-pmem-ratio": "2.1",
            "yarn.nodemanager.vmem-check-enabled": "false",
            "yarn.nodemanager.pmem-check-enabled": "false",
            "yarn.application.classpath": classpath,
            "yarn.nodemanager.local-dirs": (
                f"{self.runtime_dir}/yarn/local,{YARN_SECOND_LOCAL_DIR}"
            ),
            "yarn.nodemanager.log-dirs": str(self.runtime_dir / "yarn/log"),
            "yarn.nodemanager.env-whitelist": (
                "JAVA_HOME,HADOOP_HOME,HADOOP_COMMON_HOME,HADOOP_HDFS_HOME,"
                "HADOOP_CONF_DIR,HADOOP_YARN_HOME,HADOOP_MAPRED_HOME,PATH,LANG,TZ"
            ),
            "yarn.timeline-service.enabled": "true",
            "yarn.timeline-service.hostname": "server1",
            "yarn.timeline-service.http-cross-origin.enabled": "true",
            "yarn.resourcemanager.system-metrics-publisher.enabled": "true",
            "yarn.timeline-service.store-class": "org.apache.hadoop.yarn.server.timeline.MemoryTimelineStore",
        }
        write_xml_config(hconf / "yarn-site.xml", yarn_props)
        configure_capacity_scheduler(hconf / "capacity-scheduler.xml", max_am_percent="0.5")
        (hconf / "workers").write_text("server1\n", encoding="utf-8")

        for env_script in ("hadoop-env.sh", "yarn-env.sh"):
            with (hconf / env_script).open("a", encoding="utf-8") as handle:
                handle.write(
                    f"\nexport JAVA_HOME='{self.paths['java']}'\n"
                    f"export HADOOP_HOME='{hadoop}'\n"
                    f"export HADOOP_MAPRED_HOME='{hadoop}'\n"
                    f"export HADOOP_CONF_DIR='{hconf}'\n"
                    f"export TEZ_CONF_DIR='{tez / 'conf'}'\n"
                    f"export HADOOP_LOG_DIR='{self.logs / 'hadoop'}'\n"
                    f"export YARN_LOG_DIR='{self.logs / 'hadoop'}'\n"
                    f"export HADOOP_PID_DIR='{self.runtime_dir / 'pids'}'\n"
                    f"export YARN_PID_DIR='{self.runtime_dir / 'pids'}'\n"
                    f"export HADOOP_HEAPSIZE=10000\n"
                )

        # 5. tez-site.xml (copied into both $TEZ_HOME/conf and $HIVE_HOME/conf)
        # Explicitly scale Tez AM JVM heap with tez.am.resource.memory.mb because
        # upstream Tez 0.10.0 defaults tez.am.launch.cmd-opts to "-Xmx1024m", which
        # exhausts AM heap on large TPC-DS DAGs (e.g. query14 with 65 vertices).
        tez_props = {
            "tez.lib.uris": "${fs.defaultFS}/apps/tez/tez.tar.gz",
            "tez.use.cluster.hadoop-libs": "false",
            "tez.history.logging.service.class": "org.apache.tez.dag.history.logging.ats.ATSHistoryLoggingService",
            "tez.allow.disabled.timeline-domains": "true",
            "tez.tez-ui.history-url.base": "http://server1:8822/tez-ui",
            "tez.am.resource.memory.mb": str(self.tez_container_mb),
            "tez.am.launch.cmd-opts": tez_am_launch_cmd_opts(self.tez_container_mb),
        }
        write_xml_config(tez / "conf/tez-site.xml", tez_props)
        write_xml_config(hive / "conf/tez-site.xml", tez_props)

        # 6. hive-site.xml (guide 4.7.4 + all 29 section 5.5 server-side properties)
        hive_props = {
            "javax.jdo.option.ConnectionURL": (
                "jdbc:mysql://server1:3306/hive?createDatabaseIfNotExist=true"
                "&useUnicode=true&characterEncoding=UTF-8&useSSL=false&useInformationSchema=true"
            ),
            "javax.jdo.option.ConnectionDriverName": "com.mysql.jdbc.Driver",
            "javax.jdo.option.ConnectionUserName": "hive",
            "javax.jdo.option.ConnectionPassword": MARIADB_LOCAL_PASSWORD,
            "hive.metastore.uris": "thrift://server1:9083",
            "hive.metastore.warehouse.dir": "/user/hive/warehouse",
            "hive.execution.engine": "tez",
            "hive.tez.container.size": str(self.tez_container_mb),
            "hive.exec.local.scratchdir": str(self.runtime_dir / "hive-tmp"),
            "hive.exec.scratchdir": "/tmp/hive",
            "hive.downloaded.resources.dir": str(self.runtime_dir / "hive-resources/${hive.session.id}_resources"),
            "hive.querylog.location": str(self.logs / "hive"),
            "hive.server2.logging.operation.log.location": str(self.logs / "hive/operation_logs"),
            "hive.exec.dynamic.partition.mode": "nonstrict",
            "hive.exec.max.dynamic.partitions": "100000",
            "hive.exec.max.dynamic.partitions.pernode": "100000",
            "hive.exec.max.created.files": "1000000",
            "hive.zookeeper.quorum": "server1:2181",
            "hive.server2.thrift.port": "10000",
            "hive.server2.thrift.bind.host": "server1",
            "hive.server2.enable.doAs": "false",
            "hive.server2.support.dynamic.service.discovery": "false",
            # Disable Hive 3.1.0 background materialized-view registry loader in CLI/HS2;
            # otherwise each `hive` CLI invocation spawns a second SessionState on
            # pool-7-thread-1 that leaks an idle Tez AM in YARN for 5 minutes.
            "hive.server2.materializedviews.registry.impl": "DUMMY",
            **hive_server_tuning_properties(),
        }
        write_xml_config(hive / "conf/hive-site.xml", hive_props)

        (hive / "conf/hive-env.sh").write_text(
            f"export JAVA_HOME='{self.paths['java']}'\n"
            f"export HADOOP_HOME='{hadoop}'\n"
            f"export HIVE_CONF_DIR='{hive / 'conf'}'\n"
            f"export TEZ_CONF_DIR='{tez / 'conf'}'\n",
            encoding="utf-8",
        )
        log_tpl = hive / "conf/hive-log4j2.properties.template"
        if log_tpl.is_file():
            rendered = re.sub(
                r"(?m)^property\.hive\.log\.dir\s*=.*$",
                f"property.hive.log.dir = {self.logs / 'hive'}",
                log_tpl.read_text(encoding="utf-8"),
            )
            (hive / "conf/hive-log4j2.properties").write_text(rendered, encoding="utf-8")

        # 7. zoo.cfg
        zk_data = self.runtime_dir / "zookeeper"
        zk_data.mkdir(parents=True, exist_ok=True)
        (zk / "conf/zoo.cfg").write_text(
            f"tickTime=2000\ninitLimit=10\nsyncLimit=5\ndataDir={zk_data}\nclientPort=2181\nmaxClientCnxns=0\n",
            encoding="utf-8",
        )

        for p in (
            self.work / "tmp",
            self.runtime_dir / "pids",
            self.runtime_dir / "hadoop-tmp",
            self.runtime_dir / "hdfs/nn",
            self.runtime_dir / "hdfs/dn",
            self.runtime_dir / "hdfs/checkpoint",
            self.runtime_dir / "yarn/local",
            self.runtime_dir / "yarn/log",
            self.runtime_dir / "hive-tmp",
            self.runtime_dir / "hive-resources",
            self.logs / "hadoop",
            self.logs / "hive",
            self.logs / "zookeeper",
            self.logs / "mariadb",
        ):
            p.mkdir(parents=True, exist_ok=True)
        os.chmod(self.work / "tmp", 0o1777)

    def install(self) -> None:
        try:
            self.home.mkdir(parents=True, exist_ok=True)
            self.logs.mkdir(parents=True, exist_ok=True)
            self._ensure_bench_user()

            for name in ("java", "hadoop", "hive", "tez", "zookeeper"):
                self.paths[name] = str(extract_tar_safe(Path(self.sources[name]["path"]), self.packages / name))

            bench = self.work / "hive-testbench"
            bench.mkdir(parents=True, exist_ok=True)
            self.paths["tpcds"] = str(bench)
            keep_roots = {"tpcds-gen", "settings", "ddl-tpcds", "sample-queries-tpcds", "tpcds-setup.sh"}
            with zipfile.ZipFile(self.sources["tpcds"]["path"]) as zf:
                for name in zf.namelist():
                    parts = Path(name).parts[1:]
                    if not parts or parts[0] not in keep_roots:
                        continue
                    if ".." in parts:
                        raise ValueError(f"Unsafe testbench entry: {name}")
                    dest = bench.joinpath(*parts)
                    if name.endswith("/"):
                        dest.mkdir(parents=True, exist_ok=True)
                    else:
                        dest.parent.mkdir(parents=True, exist_ok=True)
                        dest.write_bytes(zf.read(name))
            configure_tpcds_setup(bench / "tpcds-setup.sh")
            constraints = configure_tpcds_constraints(bench / "ddl-tpcds/bin_partitioned/add_constraints.sql")

            # Validate 99 Hive TPC-DS queries are present and record their SHA-256 manifest.
            query_dir = bench / "sample-queries-tpcds"
            query_manifest: dict[str, str] = {}
            window_queries: set[str] = set()
            for qname in EXPECTED_QUERY_NAMES:
                qfile = query_dir / f"{qname}.sql"
                if not qfile.is_file():
                    raise RuntimeError(f"Missing expected Hive TPC-DS query: {qfile}")
                body = qfile.read_bytes()
                query_manifest[qname] = hashlib.sha256(body).hexdigest()
                # "over" and "(" may be split across lines (query89 writes
                # `avg(x) over\n  (partition by ...)`); match case-insensitively
                # across whitespace so no window-function query is missed.
                if re.search(rb"over\s*\(", body, re.IGNORECASE):
                    window_queries.add(qname)
            if window_queries != set(PTF_QUERY_NAMES):
                raise RuntimeError(
                    "PTF_QUERY_NAMES no longer matches the window-function queries in "
                    f"sample-queries-tpcds: only-in-queries={sorted(window_queries - set(PTF_QUERY_NAMES))}, "
                    f"only-in-list={sorted(set(PTF_QUERY_NAMES) - window_queries)}"
                )
            write_json(self.results / "queries-manifest.json", query_manifest)
            write_tpcds_plan_check(bench, self.work / "tpcds-plan-check.sql", constraints)

            # Validate native generator ELF arch before rebuilding dsdgen.
            expected_machine = 183 if self.arch == "aarch64" else 62
            for bin_name in ("dsdgen", "dsqgen"):
                for binary in bench.rglob(bin_name):
                    binary.chmod(0o755)
                    header = binary.read_bytes()[:20]
                    if header[:4] != b"\x7fELF" or int.from_bytes(header[18:20], "little") != expected_machine:
                        raise RuntimeError(f"Wrong ELF architecture for {binary}")

            self._configure_env()
            self._rebuild_dsdgen(bench)

            hive = Path(self.paths["hive"])
            tez = Path(self.paths["tez"])
            jdbc = Path(self.sources["jdbc"]["path"])
            shutil.copy2(jdbc, hive / "lib" / jdbc.name)

            # Copy only tez-*.jar into $HIVE_HOME/lib so HADOOP_CLASSPATH stays unset and
            # Hive launchers keep hive-cli/hive-jdbc while avoiding third-party jar shadowing.
            for jar in [*tez.glob("tez-*.jar"), *(tez / "lib").glob("tez-*.jar")]:
                shutil.copy2(jar, hive / "lib" / jar.name)

            # Strip bundled Guava 19 classes from hive-exec so Tez AM resolves Guava 27 from
            # tez.tar.gz while HiveServer2/Calcite still resolves Guava 19 from $HIVE_HOME/lib.
            hive_exec = next((hive / "lib").glob("hive-exec-*.jar"))
            repacked = hive_exec.with_name(hive_exec.name + ".new")
            dropped = 0
            with zipfile.ZipFile(hive_exec) as src, zipfile.ZipFile(repacked, "w", zipfile.ZIP_DEFLATED) as dst:
                for item in src.infolist():
                    if item.filename.startswith("com/google/common/"):
                        dropped += 1
                        continue
                    dst.writestr(item, src.read(item.filename))
            if dropped == 0:
                raise RuntimeError("hive-exec jar does not contain expected bundled Guava classes")
            os.replace(repacked, hive_exec)

            write_json(self.state_file, self.paths)
            self._write_configs()
            self._chown_owned()

            versions: dict[str, str] = {}
            for name, cmd, expected in (
                ("java", ["java", "-version"], "1.8.0_252"),
                ("hadoop", ["hadoop", "version"], "Hadoop 3.2.0"),
                ("hive", ["hive", "--version"], f"Hive {self.version}"),
                ("mariadb", ["mariadb", "--version"], "MariaDB"),
            ):
                out = self.run(cmd, f"build-logs/version-{name}.log")
                if expected not in out:
                    raise RuntimeError(f"Unexpected {name} version output: {out[:400]}")
                versions[name] = out.strip()
            versions.update({"tez": "0.10.0", "zookeeper": "3.6.2", "jdbc": "5.1.49", "snappy_java": "1.1.10.5"})
            write_json(self.results / "versions.json", versions)
            self.run(["rpm", "-qa"], "build-logs/rpm-packages.txt")
            Path(os.environ["PERF_ACTUAL_VERSION_FILE"]).write_text(f"{self.version}\n", encoding="utf-8")
            write_json(
                self.results / "runtime-context.json",
                {
                    "architecture": self.arch,
                    "container_network": "bridge",
                    "container_cpus": int(os.environ.get("HIVE_CONTAINER_CPUS", "64")),
                    "container_memory": os.environ.get("HIVE_CONTAINER_MEMORY", "256g"),
                    "cpuset": os.environ.get("HIVE_CPUSET", ""),
                    "memset": os.environ.get("HIVE_MEMSET", ""),
                    "numa_nodes": int(os.environ.get("HIVE_NUMA_NODES", "1")),
                    "hadoop_user": self.user,
                    "scale_factor": self.scale,
                    "replication": self.replication,
                    "database": self.db_name,
                },
            )
            print("[hive] build/install verification completed", flush=True)
        finally:
            self._chown_owned()

    def _record_kernel_state(self) -> None:
        lines = [
            f"uname: {subprocess.check_output(['uname', '-a'], text=True).strip()}",
            f"nproc: {subprocess.check_output(['nproc'], text=True).strip()}",
            f"thp_enabled: {read_text_safe(Path('/sys/kernel/mm/transparent_hugepage/enabled'))}",
            f"thp_defrag: {read_text_safe(Path('/sys/kernel/mm/transparent_hugepage/defrag'))}",
            f"vm_swappiness: {read_text_safe(Path('/proc/sys/vm/swappiness'))}",
            f"swaps: {read_text_safe(Path('/proc/swaps'))}",
        ]
        (self.results / "kernel-state.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")

    def start(self) -> None:
        try:
            self._record_kernel_state()

            # 1. ZooKeeper
            self.background([f"{self.paths['zookeeper']}/bin/zkServer.sh", "start-foreground"], "zookeeper/server.log")
            self.wait_port(2181)

            # 2. HDFS (NameNode + DataNode)
            nn_ver = self.runtime_dir / "hdfs/nn/current/VERSION"
            if not nn_ver.is_file():
                self.run(["hdfs", "namenode", "-format", "-force", "-nonInteractive"], "start-logs/hdfs-format.log")
            self.run(["hdfs", "--daemon", "start", "namenode"], "start-logs/start-namenode.log")
            self.run(["hdfs", "--daemon", "start", "datanode"], "start-logs/start-datanode.log")
            self.wait_port(9000)
            self.run(["hdfs", "dfsadmin", "-safemode", "wait"], "start-logs/hdfs-safemode.log", timeout=600)

            # 3. YARN (ResourceManager + NodeManager + TimelineServer)
            second_local = Path(YARN_SECOND_LOCAL_DIR)
            second_local.mkdir(parents=True, exist_ok=True)
            shutil.chown(second_local, user=self.user, group=self.user)
            for daemon in ("resourcemanager", "nodemanager", "timelineserver"):
                self.run(["yarn", "--daemon", "start", daemon], f"start-logs/start-{daemon}.log")
            self.wait_port(8088)
            deadline = time.monotonic() + self.start_timeout
            while True:
                nodes = self.yarn_nodes()
                write_json(self.results / "yarn-nodes.json", nodes)
                if any(n.get("state") == "RUNNING" for n in nodes):
                    break
                if time.monotonic() >= deadline:
                    raise RuntimeError("YARN NodeManager did not register as RUNNING")
                time.sleep(3)

            # 4. MariaDB (UTF-8 + max_connections=1000)
            mysql_dir = self.runtime_dir / "mariadb"
            mysql_dir.mkdir(parents=True, exist_ok=True)
            subprocess.run(["chown", "-R", "mysql:mysql", str(mysql_dir)], check=True)
            if not (mysql_dir / "mysql").is_dir():
                self.run(
                    ["mariadb-install-db", "--user=mysql", f"--datadir={mysql_dir}", "--skip-test-db"],
                    "start-logs/mariadb-init.log",
                    as_user=False,
                )
            self.background(
                [
                    "mariadbd",
                    "--user=mysql",
                    f"--datadir={mysql_dir}",
                    f"--socket={mysql_dir}/mysql.sock",
                    f"--pid-file={mysql_dir}/mysql.pid",
                    "--port=3306",
                    "--bind-address=0.0.0.0",
                    "--skip-name-resolve",
                    "--character-set-server=utf8",
                    "--collation-server=utf8_unicode_ci",
                    "--max-connections=1000",
                ],
                "mariadb/server.log",
                as_user=False,
            )
            self.wait_port(3306)
            self.run(
                ["mariadb", "--protocol=socket", f"--socket={mysql_dir}/mysql.sock", "-u", "root"],
                "start-logs/mariadb-grant.log",
                as_user=False,
                input_text=(
                    f"CREATE DATABASE IF NOT EXISTS hive CHARACTER SET utf8 COLLATE utf8_unicode_ci;\n"
                    f"CREATE USER IF NOT EXISTS 'hive'@'%' IDENTIFIED BY '{MARIADB_LOCAL_PASSWORD}';\n"
                    f"GRANT ALL PRIVILEGES ON hive.* TO 'hive'@'%';\n"
                    f"FLUSH PRIVILEGES;\n"
                ),
            )

            # 5. Hive schema + Metastore + HiveServer2
            self.run(["schematool", "-dbType", "mysql", "-initSchema"], "start-logs/hive-schema.log")
            self.background(["hive", "--service", "metastore", "-p", "9083"], "hive/metastore.log")
            self.wait_port(9083)
            self.background(["hive", "--service", "hiveserver2"], "hive/hiveserver2.log")
            self.wait_port(10000)

            # 6. Repack Tez share/tez.tar.gz with cross-arch snappy-java-1.1.10.5 (includes aarch64 native)
            tez_pack = self.work / "tez-pack"
            shutil.rmtree(tez_pack, ignore_errors=True)
            tez_pack.mkdir(parents=True, exist_ok=True)
            with tarfile.open(Path(self.paths["tez"]) / "share/tez.tar.gz") as src_tar:
                src_tar.extractall(tez_pack)
            for old_snappy in tez_pack.rglob("snappy-java-1.0.*.jar"):
                old_snappy.unlink()
            snappy_jar = Path(self.sources["snappy_java"]["path"])
            shutil.copy2(snappy_jar, tez_pack / snappy_jar.name)
            tez_archive = self.work / "tez.tar.gz"
            with tarfile.open(tez_archive, "w:gz") as out_tar:
                for entry in sorted(tez_pack.iterdir()):
                    out_tar.add(entry, arcname=entry.name)
            shutil.rmtree(tez_pack, ignore_errors=True)

            self.run(["hdfs", "dfs", "-mkdir", "-p", "/apps/tez", "/tmp", "/user/hive/warehouse"], "start-logs/hdfs-dirs.log")
            self.run(["hdfs", "dfs", "-chmod", "1777", "/tmp"], "start-logs/hdfs-chmod-tmp.log")
            self.run(["hdfs", "dfs", "-chmod", "777", "/user/hive/warehouse"], "start-logs/hdfs-chmod-wh.log")
            self.run(["hdfs", "dfs", "-put", "-f", str(tez_archive), "/apps/tez/tez.tar.gz"], "start-logs/tez-upload.log")
            self.run(["hdfs", "dfs", "-ls", "/apps/tez/tez.tar.gz"], "start-logs/tez-ls.log")

            # 7. Exercise the Metastore add_partition path before generating TPC-DS data.
            smoke_sql = (
                "set hive.execution.engine=tez;"
                "set hive.exec.dynamic.partition.mode=nonstrict;"
                "create database boostkit_hive_smoke;"
                "use boostkit_hive_smoke;"
                "create table student_smoke(id int, name string);"
                "insert into student_smoke values (1, 'zhangsan'), (2, 'lisi'), (3, 'null_partition');"
                "create table student_partition_smoke(id int, name string) "
                "partitioned by (day_id int) stored as orc;"
                "insert overwrite table student_partition_smoke partition(day_id) "
                "select id, name, case when id = 3 then cast(null as int) else id end from student_smoke;"
                "show partitions student_partition_smoke;"
                "select id, name from student_partition_smoke order by id;"
                "alter table student_smoke add constraint boostkit_hive_smoke_pk "
                "primary key (id) disable novalidate rely;"
                "alter table student_partition_smoke add constraint boostkit_hive_smoke_fk "
                "foreign key (id) references student_smoke(id) disable novalidate rely;"
                "use default;"
                "drop database boostkit_hive_smoke cascade;"
            )
            smoke_out = self.run(
                [
                    "beeline", "-u", "jdbc:hive2://server1:10000", "-n", self.user,
                    "--showHeader=false", "--outputformat=tsv2", "-e", smoke_sql,
                ],
                "start-logs/hive-tez-smoke.log",
                timeout=1200,
            )
            expected_smoke_lines = {
                "day_id=1", "day_id=2", "day_id=__HIVE_DEFAULT_PARTITION__",
                "1\tzhangsan", "2\tlisi", "3\tnull_partition",
            }
            if not expected_smoke_lines.issubset(smoke_out.splitlines()) or re.search(r"Error:|FAILED:", smoke_out):
                raise RuntimeError("Hive-on-Tez partition and constraint probe failed; see start-logs/hive-tez-smoke.log")

            planner_log = self.logs / "hive/hive.log"
            planner_log_offset = planner_log.stat().st_size
            print("[hive] compiling all 99 TPC-DS SQL files before data generation", flush=True)
            self.run(
                [
                    "hive", *session_hiveconf_args(self.tez_container_mb, self.reducers_max, "tpcds-plan-check"),
                    "--hiveconf", "hive.cli.errors.ignore=false", "--hivevar", "DB=boostkit_tpcds_plan_check",
                    "-v", "-f", str(self.work / "tpcds-plan-check.sql"),
                ],
                "start-logs/tpcds-plan-check.log",
                timeout=600,
            )
            with planner_log.open("rb") as handle:
                handle.seek(planner_log_offset)
                planner_output = handle.read().decode("utf-8", errors="replace")
            if re.search(r"Column for [^\n]+ definition[^\n]*not found", planner_output):
                raise RuntimeError("Hive CBO could not resolve a constraint column; see diagnostics/service-logs/hive/hive.log")

            self.run(["hadoop", "checknative", "-a"], "start-logs/native-libraries.log", check=False)
            self.run(["hdfs", "dfsadmin", "-report"], "start-logs/hdfs-report.log")
            write_json(self.results / "yarn-ready.json", self.yarn_nodes())
            print("[hive] stack started and Hive-on-Tez smoke test passed", flush=True)
        finally:
            self._chown_owned()

    def _prepare_and_verify_dataset(self) -> dict[str, Any]:
        bench = Path(self.paths["tpcds"])
        dbs = self.run(
            ["hive", "-S", "--hiveconf", "hive.execution.engine=mr", "-e", "show databases;"],
            "test-logs/show-databases.log",
        )
        gen_seconds = 0.0
        if self.db_name not in {line.strip() for line in dbs.splitlines()}:
            print(f"[hive] generating TPC-DS SF={self.scale} dataset via tpcds-setup.sh", flush=True)
            t0 = time.monotonic()
            self.run(
                ["bash", "-e", "tpcds-setup.sh", str(self.scale)],
                "test-logs/data-generation.log",
                cwd=bench,
                timeout=self.datagen_timeout,
                extra_env={"DEBUG_SCRIPT": "1", "HIVE_DB_NAME": self.db_name},
            )
            gen_seconds = round(time.monotonic() - t0, 3)
        elif not (self.results / "dataset.json").is_file():
            raise RuntimeError(f"TPC-DS database {self.db_name} exists without a completed dataset.json; start a new run")

        tables_out = self.run(
            ["hive", "-S", "--hiveconf", "hive.execution.engine=mr", "--database", self.db_name, "-e", "show tables;"],
            "test-logs/show-tables.log",
        )
        found = {line.strip() for line in tables_out.splitlines()} & set(TPCDS_TABLES)
        if found != set(TPCDS_TABLES):
            missing = sorted(set(TPCDS_TABLES) - found)
            raise RuntimeError(f"Incomplete TPC-DS dataset in {self.db_name}: missing {missing}")

        ddl_script = self.work / "verify-ddl.sql"
        ddl_lines: list[str] = []
        for table in TPCDS_TABLES:
            ddl_lines.append(f"!echo ===DDL:{table}===;")
            ddl_lines.append(f"show create table {table};")
        ddl_script.write_text("\n".join(ddl_lines) + "\n", encoding="utf-8")
        ddl_all = self.run(
            [
                "hive",
                "-S",
                "--hiveconf",
                "hive.execution.engine=mr",
                "--hiveconf",
                "hive.cli.errors.ignore=false",
                "--database",
                self.db_name,
                "-f",
                str(ddl_script),
            ],
            "test-logs/verify-ddl.log",
            timeout=600,
        )
        ddl_dir = self.results / "ddl"
        ddl_dir.mkdir(parents=True, exist_ok=True)
        ddl_sections = re.split(r"(?m)^===DDL:(\w+)===\s*$", ddl_all)
        ddl_by_table = {ddl_sections[i]: ddl_sections[i + 1] for i in range(1, len(ddl_sections) - 1, 2)}
        for table in TPCDS_TABLES:
            ddl = ddl_by_table.get(table, "")
            (ddl_dir / f"{table}.sql").write_text(ddl, encoding="utf-8")
            if not re.search(r"\bINPUTFORMAT\s+'org\.apache\.hadoop\.hive\.ql\.io\.orc\.OrcInputFormat'", ddl):
                raise RuntimeError(f"Table {table} is not stored as ORC")

        counts_script = self.work / "verify-table-counts.sql"
        counts_script.write_text(
            "\n".join(f"select '{table}', count(*) from {table};" for table in TPCDS_TABLES) + "\n",
            encoding="utf-8",
        )
        counts_out = self.run(
            [
                "hive",
                "-S",
                "--hiveconf",
                "hive.cli.tez.session.async=false",
                "--hiveconf",
                "hive.cli.errors.ignore=false",
                "--hiveconf",
                "hive.session.id=verify-table-counts",
                "--database",
                self.db_name,
                "-f",
                str(counts_script),
            ],
            "test-logs/table-counts.log",
            timeout=1800,
        )
        counts_dir = self.results / "table-counts"
        counts_dir.mkdir(parents=True, exist_ok=True)
        row_counts: dict[str, int] = {}
        for table in TPCDS_TABLES:
            nums = re.findall(rf"(?m)^{re.escape(table)}\t([0-9]+)\s*$", counts_out)
            if not nums or int(nums[-1]) <= 0:
                raise RuntimeError(f"Table {table} has zero or unparseable row count")
            row_counts[table] = int(nums[-1])
            (counts_dir / f"{table}.log").write_text(f"{row_counts[table]}\n", encoding="utf-8")

        # hive-testbench keeps the TEXT source tables in tpcds_text_<scale>
        # after building the ORC warehouse; at SF100 that is another ~250 GB
        # of dead weight on the same volume as the NameNode data dirs, which
        # made query72 fail with ENOSPC -> SafeModeException. The verified
        # ORC warehouse no longer reads the text tables, so reclaim the space
        # before the benchmark queries start. The text tables are EXTERNAL
        # over /tmp/tpcds-generate, so DROP DATABASE removes only their
        # metadata: the generated flat files must be deleted explicitly.
        self.run(
            [
                "hive",
                "-S",
                "--hiveconf",
                "hive.execution.engine=mr",
                "--hiveconf",
                "hive.cli.errors.ignore=false",
                "-e",
                f"drop database if exists tpcds_text_{self.scale} cascade;",
            ],
            "test-logs/drop-text-database.log",
            timeout=900,
        )
        self.run(
            ["hdfs", "dfs", "-rm", "-r", "-f", "-skipTrash", "/tmp/tpcds-generate"],
            "test-logs/dsdgen-staging-cleanup.log",
            timeout=900,
            check=False,
        )
        # DROP DATABASE CASCADE moves every table directory into the user's
        # HDFS trash instead of freeing the volume; the ~100 GB of text data
        # must leave the trash too or the queries still run out of space.
        self.run(
            ["hdfs", "dfs", "-rm", "-r", "-f", "-skipTrash", "/user/bench/.Trash/*"],
            "test-logs/hdfs-trash-cleanup.log",
            timeout=900,
            check=False,
        )
        freed = self.run(
            ["hdfs", "dfs", "-du", "-h", "/user/hive/warehouse/"],
            "test-logs/warehouse-du-after-drop.log",
            timeout=300,
        )
        print(f"[hive] warehouse after dropping the text database: {freed.strip()}", flush=True)

        du_out = self.run(
            ["hdfs", "dfs", "-du", "-s", "-h", f"/user/hive/warehouse/{self.db_name}.db"],
            "test-logs/hdfs-du.log",
        )
        dataset = {
            "scale_factor": self.scale,
            "database": self.db_name,
            "format": "orc",
            "schema": "decimal",
            "replication": self.replication,
            "data_generation_seconds": gen_seconds,
            "table_count": len(TPCDS_TABLES),
            "row_counts": row_counts,
            "hdfs_du": du_out.strip(),
        }
        write_json(self.results / "dataset.json", dataset)
        return dataset

    def _run_query_once(
        self, sqlname: str, cmd: list[str], log_file: Path, timeout_s: int
    ) -> dict[str, Any]:
        """Run one query under a wall-clock budget and a DAG-initialization stall watchdog."""
        start_t = time.monotonic()
        result_rows = 0
        timed_out = threading.Event()
        stalled = threading.Event()
        stall_app: dict[str, str] = {"id": ""}
        with log_file.open("w", encoding="utf-8") as err_handle:
            proc = subprocess.Popen(
                self._cmd(cmd, as_user=True),
                env=self.env,
                cwd=self.home,
                stdout=subprocess.PIPE,
                stderr=err_handle,
                start_new_session=True,
            )

            def _kill_timed_out() -> None:
                timed_out.set()
                self._kill_process_group(proc)

            def _watch_dag_init() -> None:
                last_progress: float | None = None
                last_change = time.monotonic()
                while proc.poll() is None and not timed_out.is_set():
                    time.sleep(10)
                    app = self._query_app(sqlname)
                    if app is None:
                        last_progress = None
                        last_change = time.monotonic()
                        continue
                    progress = app.get("progress") or 0.0
                    idle_seconds = time.monotonic() - last_change
                    if last_progress is None or progress - last_progress >= 0.1:
                        last_progress = progress
                        last_change = time.monotonic()
                        continue
                    init_window = dag_init_stall_seconds(sqlname, self.dag_init_stall_seconds)
                    stalled_now = init_window > 0 and self.is_low_progress_stall(
                        progress, idle_seconds, init_window
                    )
                    if not stalled_now:
                        stalled_now = self.is_flat_stall(idle_seconds, dag_flat_stall_seconds(sqlname, self.dag_flat_stall_seconds))
                    if not stalled_now:
                        continue
                    stalled.set()
                    stall_app["id"] = str(app.get("id") or "")
                    self._kill_query_app(stall_app["id"])
                    self._kill_process_group(proc)
                    return

            timer = threading.Timer(timeout_s, _kill_timed_out)
            watcher = threading.Thread(target=_watch_dag_init, daemon=True)
            timer.start()
            watcher.start()
            try:
                assert proc.stdout is not None
                for _ in proc.stdout:
                    result_rows += 1
                rc = proc.wait()
            finally:
                timer.cancel()
            if timed_out.is_set():
                rc = 124
                err_handle.write(f"\n[hive] ERROR: query timed out after {timeout_s}s\n")
            elif stalled.is_set():
                rc = 125
                err_handle.write(
                    "\n[hive] ERROR: DAG made no progress for "
                    f"{dag_flat_stall_seconds(sqlname, self.dag_flat_stall_seconds)}s; the query was killed\n"
                )
        return {
            "rc": rc,
            "elapsed_ms": max(1, int(round((time.monotonic() - start_t) * 1000))),
            "result_rows": result_rows,
            "timed_out": timed_out.is_set(),
            "stalled": stalled.is_set(),
            "app_id": stall_app["id"],
        }

    def _query_record(
        self, idx: int, sqlname: str, final: dict[str, Any], attempts: list[dict[str, Any]]
    ) -> dict[str, Any]:
        """Timing record for one benchmark query, including retries and the applied budget."""
        return {
            "index": idx,
            "sql_name": sqlname,
            "elapsed_ms": final["elapsed_ms"],
            "return_code": final["rc"],
            "timed_out": final["timed_out"],
            "stalled": final["stalled"],
            "attempts": len(attempts),
            "timeout_seconds": self.query_timeout_seconds(sqlname),
            "result_rows": final["result_rows"],
            "log": f"sql-logs/{sqlname}.log",
        }

    def _run_query_with_retries(
        self, sqlname: str, cmd: list[str], log_file: Path
    ) -> list[dict[str, Any]]:
        """Run a query, retrying once after a timeout, a stall, or a failed run."""
        timeout_s = self.query_timeout_seconds(sqlname)
        attempts: list[dict[str, Any]] = []
        for attempt in range(1, self.query_retries + 2):
            outcome = self._run_query_once(sqlname, cmd, log_file, timeout_s)
            attempts.append(outcome)
            if outcome["rc"] == 0:
                break
            # A failed run can be a scheduling-dependent flake (for example the
            # PTF close NullPointerException that only appears when a reducer
            # ends up without rows), so a failure is worth one retry as well.
            retryable = outcome["timed_out"] or outcome["stalled"] or outcome["rc"] != 0
            if not retryable or attempt > self.query_retries:
                break
            if outcome["stalled"]:
                reason = "DAG stall"
            elif outcome["timed_out"]:
                reason = "timeout"
            else:
                reason = f"failure rc={outcome['rc']}"
            attempt_log = log_file.with_name(f"{sqlname}.attempt{attempt}.log")
            shutil.copyfile(log_file, attempt_log)
            print(f"[hive] {sqlname} attempt {attempt} hit {reason}; retrying", flush=True)
            self._wait_for_yarn_idle(timeout_s=180)
        return attempts

    def _relieve_namenode(self) -> None:
        """Delete the per-query leftovers that fill the task volume.

        Every finished Tez application leaves its launch cache under
        ``runtime/yarn/local/usercache/bench/appcache/application_*`` (several
        hundred MB of jars each) and every Hive CLI session leaves a
        ``/tmp/hive/bench/_tez_session_dir/<session>`` directory in HDFS.
        After ~70 queries these fill the volume that also hosts the NameNode
        data dirs; the NN then enters resource safe mode and the next query
        dies on SafeModeException. Deleting both between queries keeps the
        volume below ``dfs.namenode.resource.du.reserved`` so the NN leaves
        safe mode on its own resource check.
        """
        appcache = self.work / "runtime" / "yarn" / "local" / "usercache" / "bench" / "appcache"
        if appcache.is_dir():
            for app_dir in appcache.glob("application_*"):
                shutil.rmtree(app_dir, ignore_errors=True)
        yarn_logs = self.work / "runtime" / "yarn" / "log"
        if yarn_logs.is_dir():
            for app_dir in yarn_logs.glob("application_*"):
                shutil.rmtree(app_dir, ignore_errors=True)
        second_appcache = Path(YARN_SECOND_LOCAL_DIR) / "usercache" / self.user / "appcache"
        if second_appcache.is_dir():
            for app_dir in second_appcache.glob("application_*"):
                shutil.rmtree(app_dir, ignore_errors=True)
        # Deletions from the benchmark itself (INSERT OVERWRITE staging, Tez
        # session cleanup, text-table drops) land in the user trash on the
        # same volume; leave nothing in it or the volume still runs out.
        self.run(
            ["hdfs", "dfs", "-rm", "-r", "-f", "-skipTrash", "/user/bench/.Trash/*"],
            "test-logs/hdfs-trash-cleanup.log",
            timeout=300,
            check=False,
        )
        self._disk_audit()

    def _disk_audit(self) -> None:
        """Append a per-query size breakdown of every runtime subdirectory.

        The volume filler between queries was not obvious from the outside;
        this audit (one block per query in disk-audit.log inside the results)
        records exactly which directory grows so the next fix is surgical.
        """
        audit = self.results / "disk-audit.log"
        try:
            with audit.open("a", encoding="utf-8") as handle:
                handle.write(f"=== audit after query at {time.strftime('%F %T')} ===\n")
                handle.write(subprocess.run(["df", "-h", "/home/runner/boostkit-perf"], capture_output=True, text=True, timeout=30).stdout)
                for label, base in (
                    ("work-total", self.work),
                    ("yarn-local", self.work / "runtime/yarn/local"),
                    ("yarn-log", self.work / "runtime/yarn/log"),
                    ("hadoop-tmp", self.work / "runtime/hadoop-tmp"),
                    ("hdfs-nn", self.work / "runtime/hdfs/nn"),
                    ("hdfs-dn", self.work / "runtime/hdfs/dn"),
                    ("packages", self.work / "packages"),
                    ("results", self.results),
                    ("mariadb", self.work / "runtime/mariadb"),
                ):
                    if Path(base).is_dir():
                        out = subprocess.run(["du", "-sh", str(base)], capture_output=True, text=True, timeout=120)
                        handle.write(f"{label}: {out.stdout.strip() or out.stderr.strip()}\n")
                hdfs_du = subprocess.run(
                    self._cmd(["hdfs", "dfs", "-du", "-h", "/tmp/hive", "/user/hive/warehouse", "/user/bench/.Trash"], as_user=True),
                    capture_output=True,
                    text=True,
                    timeout=180,
                    env=self.env,
                )
                handle.write(f"hdfs: {hdfs_du.stdout.strip() or hdfs_du.stderr.strip()}\n")
        except Exception as exc:  # the audit must never break the benchmark
            print(f"[hive] disk audit failed: {exc}", flush=True)
        self.run(
            ["hdfs", "dfs", "-rm", "-r", "-f", "-skipTrash", "/tmp/hive/bench/_tez_session_dir/*"],
            "test-logs/tez-session-cleanup.log",
            timeout=300,
            check=False,
        )

    def _wait_namenode_active(self, timeout_s: int = 600) -> None:
        """Wait out a NameNode resource safe mode before running the next query.

        A hard ``safemode leave`` would bounce straight back while the volume
        is still low, so keep freeing the per-query caches and poll until the
        NN's own resource check lifts safe mode.
        """
        deadline = time.monotonic() + timeout_s
        while True:
            text = self.run(
                ["hdfs", "dfsadmin", "-safemode", "get"],
                "test-logs/hdfs-safemode-get.log",
                timeout=120,
                check=False,
            )
            if "SAFE_MODE is ON" not in text:
                return
            if time.monotonic() >= deadline:
                raise RuntimeError("HDFS NameNode stayed in safe mode; free runner resources and retry")
            print("[hive] NameNode is in safe mode; freeing per-query caches", flush=True)
            self._relieve_namenode()
            time.sleep(30)

    def test(self) -> None:
        from results.parse_hive import find_fatal_sql_error

        try:
            dataset = self._prepare_and_verify_dataset()
            self._wait_for_yarn_idle()
            query_dir = Path(self.paths["tpcds"]) / "sample-queries-tpcds"
            sql_log_dir = self.results / "sql-logs"
            sql_log_dir.mkdir(parents=True, exist_ok=True)
            summary_path = self.results / "summary.csv"
            raw_log = self.results / "benchmark_hive_raw.log"
            timings_path = self.results / "timings.jsonl"

            summary_path.write_text("sql_name,elapsed_ms,return_code\n", encoding="utf-8")
            raw_log.write_text(
                f"Hive {self.version} TPC-DS SF={self.scale} (db={self.db_name}, replication={self.replication}, "
                f"single-round warm cache, 99 queries)\n"
                f"dataset_generation_seconds={dataset['data_generation_seconds']}\n"
                f"hdfs_du={dataset['hdfs_du']}\n\n",
                encoding="utf-8",
            )
            timings_path.write_text("", encoding="utf-8")

            for idx, sqlname in enumerate(EXPECTED_QUERY_NAMES, start=1):
                qfile = query_dir / f"{sqlname}.sql"
                if not qfile.is_file():
                    raise RuntimeError(f"Missing SQL file: {qfile}")
                log_file = sql_log_dir / f"{sqlname}.log"
                cmd = [
                    "hive",
                    "--database",
                    self.db_name,
                    *session_hiveconf_args(self.tez_container_mb, self.reducers_max, sqlname),
                    "-f",
                    str(qfile),
                ]
                self._wait_namenode_active()
                attempts = self._run_query_with_retries(sqlname, cmd, log_file)
                final = attempts[-1]
                elapsed_ms = final["elapsed_ms"]
                result_rows = final["result_rows"]
                rc = final["rc"]
                timed_out = final["timed_out"]
                fatal = find_fatal_sql_error(log_file) if rc == 0 else None
                if fatal is not None:
                    rc = 1
                final["rc"] = rc
                with summary_path.open("a", encoding="utf-8") as sh:
                    sh.write(f"{sqlname},{elapsed_ms},{rc}\n")
                rec = self._query_record(idx, sqlname, final, attempts)
                with timings_path.open("a", encoding="utf-8") as th:
                    th.write(json.dumps(rec, allow_nan=False) + "\n")
                with raw_log.open("a", encoding="utf-8") as rh:
                    rh.write(
                        f"[{idx:02d}/99] {sqlname} rc={rc} elapsed_ms={elapsed_ms} "
                        f"rows={result_rows} attempts={len(attempts)}\n"
                    )
                print(
                    f"[hive] [{idx:02d}/99] {sqlname} rc={rc} elapsed_ms={elapsed_ms} "
                    f"rows={result_rows} attempts={len(attempts)}",
                    flush=True,
                )
                self._relieve_namenode()
                if rc != 0:
                    if fatal is not None:
                        print(f"[hive] ERROR: {sqlname} matched fatal log pattern {fatal}", flush=True)
                    for outcome in attempts:
                        if outcome["app_id"]:
                            self._capture_failed_app_diagnostics(
                                sqlname, outcome["app_id"], timed_out=outcome["timed_out"]
                            )
                    for app_id in extract_yarn_app_ids(log_file.read_text(encoding="utf-8", errors="replace")):
                        self._capture_failed_app_diagnostics(sqlname, app_id, timed_out=timed_out)
                    raise RuntimeError(f"{sqlname} failed (rc={rc}); see {log_file}")
        finally:
            self._chown_owned()

    def collect(self) -> None:
        try:
            diag = self.results / "diagnostics"
            diag.mkdir(parents=True, exist_ok=True)
            if self.paths:
                for comp, rel in (
                    ("hadoop", "etc/hadoop"),
                    ("hive", "conf"),
                    ("tez", "conf"),
                    ("zookeeper", "conf"),
                ):
                    src = Path(self.paths[comp]) / rel
                    if src.is_dir():
                        shutil.copytree(src, diag / "effective-config" / comp, dirs_exist_ok=True)
                for hs in (diag / "effective-config").rglob("hive-site.xml"):
                    hs.write_text(
                        hs.read_text(encoding="utf-8").replace(MARIADB_LOCAL_PASSWORD, "[REDACTED]"),
                        encoding="utf-8",
                    )
            if self.logs.is_dir():
                shutil.copytree(self.logs, diag / "service-logs", dirs_exist_ok=True)
            yarn_container_logs = self.runtime_dir / "yarn/log"
            if yarn_container_logs.is_dir() and any(yarn_container_logs.iterdir()):
                try:
                    shutil.copytree(yarn_container_logs, diag / "yarn-container-logs", dirs_exist_ok=True)
                except Exception:
                    pass
            for fname, cmd, use_env in (
                ("listening-ports.txt", ["ss", "-lnt"], False),
                ("processes.txt", ["ps", "-ef"], False),
                (
                    "yarn-applications.txt",
                    self._cmd(["yarn", "application", "-list", "-appStates", "ALL"], as_user=True),
                    True,
                ),
            ):
                try:
                    out = subprocess.check_output(
                        cmd,
                        text=True,
                        stderr=subprocess.STDOUT,
                        timeout=20,
                        env=self.env if use_env else None,
                    )
                except Exception as exc:
                    out = f"failed: {exc}\n"
                (diag / fname).write_text(out, encoding="utf-8")
        finally:
            self._chown_owned()
            # Hand the MariaDB datadir back to the Runner user AFTER the
            # general chown: ownership_commands deliberately re-assigns the
            # datadir to the mysql user for the running phase, but at this
            # point the container (and with it mysqld) is about to be removed
            # and the framework-wide cleanup of the work root must be able to
            # delete the files (deleting other-user files needs root).
            mysql_dir = self.runtime_dir / "mariadb"
            if mysql_dir.is_dir():
                subprocess.run(["chown", "-R", f"{self.uid}:{self.gid}", str(mysql_dir)], check=False)


def main() -> int:
    if len(sys.argv) < 2 or sys.argv[1] not in {"install", "start", "test", "collect"}:
        raise SystemExit("Usage: runtime.py <install|start|test|collect>")
    getattr(HiveRuntime(), sys.argv[1])()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
