"""Offline contract, NUMA pinning, parser, and cross-arch comparison tests for Hive 3.1.0."""

from __future__ import annotations

import importlib.util
import json
import re
import subprocess
import sys
from pathlib import Path

import pytest
import yaml

CASE_DIR = Path(__file__).resolve().parents[1]
REPO_ROOT = CASE_DIR.parents[2]
CASE_YAML = CASE_DIR / "case.yaml"
README = CASE_DIR / "README.md"
STANDALONE = CASE_DIR / "hive_test.sh"
COMMON = CASE_DIR / "scripts" / "common.sh"
ASSETS = CASE_DIR / "scripts" / "assets.py"
RUNTIME = CASE_DIR / "scripts" / "runtime.py"
DISPATCH = CASE_DIR / "scripts" / "builders" / "dispatch.sh"
BASE = CASE_DIR / "scripts" / "builders" / "base.sh"
OPTIMIZED = CASE_DIR / "scripts" / "builders" / "optimized.sh"
START_STAGE = CASE_DIR / "scripts" / "stages" / "start.sh"
TEST_STAGE = CASE_DIR / "scripts" / "stages" / "test.sh"
STOP_STAGE = CASE_DIR / "scripts" / "stages" / "stop.sh"
PARSER = CASE_DIR / "scripts" / "results" / "parse_hive.py"
STANDALONE_RUNTIME = CASE_DIR / "scripts" / "results" / "standalone_runtime.py"

WORKFLOWS = (
    REPO_ROOT / ".github" / "workflows" / "performance-test.yml",
    REPO_ROOT / ".github" / "workflows" / "performance-test-blue.yml",
    REPO_ROOT / ".github" / "workflows" / "development-performance-test.yml",
    REPO_ROOT / ".github" / "workflows" / "compare-existing-results.yml",
)


def load_module(name: str, path: Path):
    spec = importlib.util.spec_from_file_location(name, path)
    assert spec is not None and spec.loader is not None
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def make_full_summary(overrides: dict[int, tuple[int, int]] | None = None, skip: set[int] | None = None) -> str:
    overrides = overrides or {}
    skip = skip or set()
    rows = ["sql_name,elapsed_ms,return_code"]
    for i in range(1, 100):
        if i in skip:
            continue
        ms, rc = overrides.get(i, (i * 1000, 0))
        rows.append(f"query{i},{ms},{rc}")
    return "\n".join(rows) + "\n"


def make_clean_logs(log_dir: Path, corrupt: dict[str, str] | None = None) -> None:
    log_dir.mkdir(parents=True, exist_ok=True)
    corrupt = corrupt or {}
    for i in range(1, 100):
        name = f"query{i}"
        content = corrupt.get(name, f"OK\nTime taken: {i}.0 seconds, Fetched: 10 row(s)\n")
        (log_dir / f"{name}.log").write_text(content, encoding="utf-8")


def run_parser(
    tmp_path: Path,
    body: str,
    *,
    with_logs: bool = False,
    corrupt_logs: dict[str, str] | None = None,
) -> subprocess.CompletedProcess[str]:
    summary = tmp_path / "summary.csv"
    summary.write_text(body, encoding="utf-8")
    cmd = [
        sys.executable,
        str(PARSER),
        "--summary",
        str(summary),
        "--output",
        str(tmp_path / "benchmark_hive.json"),
    ]
    if with_logs:
        log_dir = tmp_path / "sql-logs"
        make_clean_logs(log_dir, corrupt=corrupt_logs)
        cmd.extend(["--sql-log-dir", str(log_dir)])
    return subprocess.run(cmd, capture_output=True, text=True, check=False)


def test_case_yaml_wiring_matches_scripts() -> None:
    case = yaml.safe_load(CASE_YAML.read_text(encoding="utf-8"))
    assert case["name"] == CASE_DIR.name
    assert case["category"] == CASE_DIR.parent.name
    assert case["enabled"] is True
    assert case["versions"] == ["3.1.0"]
    stages = case["execution"]["stages"]
    expected = {
        "build": (DISPATCH, "build_hive"),
        "start": (START_STAGE, "start_hive_runtime"),
        "test": (TEST_STAGE, "run_hive_benchmarks"),
        "stop": (STOP_STAGE, "stop_hive_runtime"),
    }
    for stage, (script, function) in expected.items():
        assert stages[stage]["function"] == function
        assert re.search(rf"(?m)^\s*{re.escape(function)}\s*\(\s*\)", script.read_text(encoding="utf-8"))
    assert case["execution"]["timeout_minutes"] == 720
    assert case["metrics"]["source"] == "benchmark_result"


def test_required_files_exist() -> None:
    for path in (
        README,
        STANDALONE,
        COMMON,
        ASSETS,
        RUNTIME,
        BASE,
        DISPATCH,
        OPTIMIZED,
        START_STAGE,
        TEST_STAGE,
        STOP_STAGE,
        PARSER,
        STANDALONE_RUNTIME,
    ):
        assert path.is_file(), path


def test_container_is_unprivileged_and_leaves_host_alone() -> None:
    body = COMMON.read_text(encoding="utf-8")
    assert "--privileged" not in body
    assert "--network bridge" in body
    assert "--hostname server1" in body
    assert '--ulimit "nofile=${HIVE_NOFILE}:${HIVE_NOFILE}"' in body
    assert '--ulimit "nproc=${HIVE_NPROC}:${HIVE_NPROC}"' in body
    assert '--ulimit "memlock=-1:-1"' in body
    assert '--cpuset-cpus="${HIVE_CPUSET}"' in body
    assert '--cpuset-mems="${HIVE_MEMSET}"' in body
    for forbidden in ("sysctl", "swapoff", "setenforce", "firewalld", "limits.conf", "drop_caches"):
        assert forbidden not in body
    usage_text = STANDALONE.read_text(encoding="utf-8")
    assert "FastDFS" not in usage_text


def test_workflows_and_categories_expose_hive() -> None:
    categories = yaml.safe_load((REPO_ROOT / "config" / "categories.yaml").read_text(encoding="utf-8"))
    assert "hive" in categories["categories"]["Bigdata"]
    for workflow in WORKFLOWS:
        options = workflow.read_text(encoding="utf-8").split("options:", 1)[1]
        assert "hive" in re.findall(r"(?m)^          - (\S+)$", options), workflow.name


def test_numa_pinning_matches_kunpeng_and_epyc_topologies() -> None:
    assets = load_module("hive_assets", ASSETS)
    # Kunpeng 950: 4 nodes x 96 CPUs -> aarch64 uses 1 NUMA node (0-63, mems=0)
    kunpeng = [(i, list(range(i * 96, (i + 1) * 96))) for i in range(4)]
    cpuset, memset = assets.select_numa_pinning(kunpeng, requested_cpus=64, target_nodes=1)
    assert cpuset == "0-63"
    assert memset == "0"
    assert len(assets.parse_cpulist(cpuset)) == 64

    # EPYC 9654: 8 nodes x 48 CPUs (24 physical + 24 SMT per node) -> x86_64 uses 2 NUMA nodes (32 + 32)
    epyc = [
        (i, list(range(i * 24, (i + 1) * 24)) + list(range(192 + i * 24, 192 + (i + 1) * 24)))
        for i in range(8)
    ]
    cpuset_x86, memset_x86 = assets.select_numa_pinning(epyc, requested_cpus=64, target_nodes=2)
    assert memset_x86 == "0-1"
    picked = assets.parse_cpulist(cpuset_x86)
    assert len(picked) == 64
    assert set(picked).issubset(set(epyc[0][1]) | set(epyc[1][1]))
    # Every physical core on node 0 (0..23) and node 1 (24..47) is included first
    assert set(range(0, 48)).issubset(set(picked))

    # Insufficient CPUs across target nodes raises RuntimeError
    with pytest.raises(RuntimeError):
        assets.select_numa_pinning(epyc, requested_cpus=64, target_nodes=1)

    # Explicit overrides take precedence
    assert assets.select_numa_pinning(epyc, 64, 2, override_cpuset="0-15", override_memset="0") == ("0-15", "0")


def test_download_all_uses_offline_cache_before_network(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    assets = load_module("hive_assets_offline", ASSETS)
    offline = tmp_path / "offline"
    offline.mkdir()
    work = tmp_path / "work"
    results = tmp_path / "results"
    work.mkdir()
    results.mkdir()

    fake_content = b"offline-hive-test-artifact"
    fake_sha256 = assets.hashlib.sha256(fake_content).hexdigest()
    (offline / "dummy-pkg.tar.gz").write_bytes(fake_content)

    monkeypatch.setenv("HIVE_OFFLINE_DIR", str(offline))
    monkeypatch.setattr(assets, "COMMON_SOURCES", {"dummy": (["https://example.invalid/dummy-pkg.tar.gz"], "sha256", fake_sha256)})
    monkeypatch.setattr(assets, "ARCH_SOURCES", {"aarch64": {}})

    def _forbid_curl(*_args, **_kwargs):
        raise AssertionError("curl should not be invoked when offline cache matches")

    monkeypatch.setattr(assets.subprocess, "run", _forbid_curl)
    assets.download_all(work, results, "aarch64")

    records = json.loads((results / "sources.json").read_text(encoding="utf-8"))
    assert records["dummy"]["source"] == str(offline / "dummy-pkg.tar.gz")
    assert records["dummy"]["sha256"] == fake_sha256
    assert (work / "downloads" / "dummy-pkg.tar.gz").read_bytes() == fake_content


def test_server_and_session_hive_parameters_align_with_guide() -> None:
    rt = load_module("hive_runtime", RUNTIME)
    server_props = rt.hive_server_tuning_properties()
    assert len(server_props) == 29
    assert server_props["hive.auto.convert.join.noconditionaltask.size"] == "5798205849"
    assert server_props["hive.tez.auto.reducer.parallelism"] == "true"
    assert server_props["hive.tez.cartesian-product.enabled"] == "true"
    assert server_props["hive.optimize.index.filter"] == "true"
    assert "-XX:+UseG1GC" in server_props["hive.tez.java.opts"]

    args = rt.session_hiveconf_args(7168, 200, "query1")
    conf_pairs = [args[i + 1] for i in range(0, len(args), 2)]
    assert len(conf_pairs) == 19
    assert "hive.execution.engine=tez" in conf_pairs
    assert "hive.tez.container.size=7168" in conf_pairs
    assert "hive.exec.reducers.max=200" in conf_pairs
    assert "hive.fetch.task.conversion=none" in conf_pairs
    assert "hive.session.id=query1" in conf_pairs
    # Hive 3.1.0 deadlocks in HiveSplitGenerator when dynamic partition pruning is enabled on
    # large DAGs (query14), so the base variant disables it for every benchmark session.
    assert "hive.tez.dynamic.partition.pruning=false" in conf_pairs


def test_query_overrides_separate_problem_queries_from_the_base_parameter_set() -> None:
    rt = load_module("hive_runtime_overrides", RUNTIME)

    baseline = rt.session_hiveconf_args(7168, 200, "query1")
    assert not any("hive.exec.reducers.bytes.per.reducer" in a for a in baseline), (
        "the reducer sizing override must stay scoped to query53"
    )

    # query53 and query63 both died with the PTF empty-partition NPE on the aarch64 runners; the
    # override covers every window-function query so a different reducer split cannot resurface it.
    for window_query in ("query36", "query44", "query49", "query51", "query53",
                         "query63", "query67", "query70", "query86"):
        args = rt.session_hiveconf_args(7168, 200, window_query)
        assert "hive.exec.reducers.bytes.per.reducer=4294967296" in args, window_query
    assert rt.session_hiveconf_args(7168, 200, "query63") and \
        "hive.tez.dynamic.partition.pruning=false" in rt.session_hiveconf_args(7168, 200, "query63")

    # query63 keeps the NPE at 4 GiB (five consecutive failures), so it is pinned to one reducer;
    # the value must be appended after the base 200 for the last --hiveconf to win.
    q63 = rt.session_hiveconf_args(7168, 200, "query63")
    reducer_caps = [a.split("=", 1)[1] for a in q63 if a.startswith("hive.exec.reducers.max=")]
    assert reducer_caps == ["200", "1"], reducer_caps
    assert len(rt.PTF_QUERY_NAMES) == 9

    assert rt.query_timeout_seconds("query64", 1800) == 7200
    assert rt.query_timeout_seconds("query72", 1800) == 3600
    assert rt.query_timeout_seconds("query1", 1800) == 1800
    assert rt.query_timeout_seconds("query1", 900) == 900

    # query72 needs pruning enabled (74.4% park for 35+ minutes without it, 508 s with it), and
    # the per-query value must come after the global "off" so the last --hiveconf wins.
    q72 = rt.session_hiveconf_args(7168, 200, "query72")
    assert q72.count("hive.tez.dynamic.partition.pruning=true") == 1
    assert q72.index("hive.tez.dynamic.partition.pruning=true") > q72.index(
        "hive.tez.dynamic.partition.pruning=false"
    )
    assert not any("hive.exec.reducers.bytes.per.reducer" in a for a in q72)

    # A DAG that reports 0% with only its AM container alive is a DAG-initialization stall;
    # once tasks are running the same query must not be treated as stalled.
    assert rt.HiveRuntime.is_dag_init_stall(0.0, 1) is True
    assert rt.HiveRuntime.is_dag_init_stall(None, 1) is True
    assert rt.HiveRuntime.is_dag_init_stall(0.0, 32) is False
    assert rt.HiveRuntime.is_dag_init_stall(74.4, 32) is False

    # query18 stayed at 0% for the whole budget with tasks allocated, so the watchdog also
    # fires on a motionless low progress even when containers are running, while a heavy DAG
    # that keeps a high but frozen progress (query64 at 65.8%, query72 at 74.4%) is left to
    # the per-query timeout.
    assert rt.HiveRuntime.is_low_progress_stall(0.0, 600, 600) is True
    assert rt.HiveRuntime.is_low_progress_stall(0.0, 599, 600) is False
    assert rt.HiveRuntime.is_low_progress_stall(3.2, 900, 600) is True
    assert rt.HiveRuntime.is_low_progress_stall(65.8, 3600, 600) is False
    assert rt.HiveRuntime.is_low_progress_stall(None, 700, 600) is True

    # query72 needs ~10 minutes in DAG initialization on the container stack, so its
    # below-ceiling rule is disabled; a DAG that truly freezes is still caught at any level
    # once it has not moved for STALL_FLAT_SECONDS.
    assert rt.dag_init_stall_seconds("query72", 600) == 0
    assert rt.dag_init_stall_seconds("query1", 600) == 600
    assert rt.HiveRuntime.is_flat_stall(1800, 1800) is True
    assert rt.HiveRuntime.is_flat_stall(1799, 1800) is False


def test_query_record_reports_applied_budget_and_attempts() -> None:
    rt = load_module("hive_runtime_record", RUNTIME)
    obj = object.__new__(rt.HiveRuntime)
    obj.query_timeout = 1800
    final = {"elapsed_ms": 1234, "rc": 0, "timed_out": False, "stalled": False, "result_rows": 7}

    heavy = obj._query_record(64, "query64", final, [final])
    assert heavy["timeout_seconds"] == 7200
    assert heavy["sql_name"] == "query64"
    assert heavy["attempts"] == 1
    assert heavy["result_rows"] == 7

    retried = obj._query_record(1, "query1", final, [final, final])
    assert retried["timeout_seconds"] == 1800
    assert retried["attempts"] == 2


def test_failed_query_is_retried_once(tmp_path: Path) -> None:
    rt = load_module("hive_runtime_failure_retry", RUNTIME)

    obj = object.__new__(rt.HiveRuntime)
    obj.query_retries = 1
    seen: list[str] = []

    def run_once(sqlname: str, cmd: list, log_file: Path, timeout_s: int) -> dict:
        seen.append(sqlname)
        rc = 2 if len(seen) == 1 else 0
        return {"sql": sqlname, "rc": rc, "elapsed_ms": 1, "timed_out": False,
                "stalled": False, "result_rows": 1, "attempts": 1}

    obj._run_query_once = run_once  # type: ignore[method-assign]
    obj._wait_for_yarn_idle = lambda timeout_s=0: None  # type: ignore[method-assign]
    obj.query_timeout = 1800

    attempts = obj._run_query_with_retries("query63", ["hive"], tmp_path / "query63.log")
    assert [a["rc"] for a in attempts] == [2, 0]
    assert len(seen) == 2


def test_ownership_handover_keeps_mariadb_datadir_with_mysql(tmp_path: Path) -> None:
    rt = load_module("hive_runtime_ownership", RUNTIME)
    work = tmp_path / "work"
    results = tmp_path / "results"
    runtime_dir = work / "runtime"
    (runtime_dir / "mariadb" / "hive").mkdir(parents=True)
    results.mkdir()

    commands = rt.ownership_commands(work, results, runtime_dir, 1000, 1000)
    assert commands[0] == ["chown", "-R", "1000:1000", str(work), str(results)]
    assert commands[1] == ["chown", "-R", "mysql:mysql", str(runtime_dir / "mariadb")]

    # Without a MariaDB datadir the Runner handover is a single recursive chown.
    fresh_work = tmp_path / "fresh"
    fresh_results = tmp_path / "fresh-results"
    fresh_work.mkdir()
    fresh_results.mkdir()
    assert rt.ownership_commands(fresh_work, fresh_results, fresh_work / "runtime", 0, 0) == [
        ["chown", "-R", "0:0", str(fresh_work), str(fresh_results)]
    ]


def test_optimized_variant_fails_without_build_variant(tmp_path: Path) -> None:
    results = tmp_path / "results"
    process = subprocess.run(
        ["bash", "-c", f'source "{DISPATCH}"; build_hive'],
        capture_output=True,
        text=True,
        check=False,
        env={
            "PATH": "/usr/local/bin:/usr/bin:/bin",
            "PERF_VARIANT": "optimized",
            "PERF_RUN_ID": "pytest-optimized",
            "RESULTS_DIR": str(results),
            "PERF_WORK_DIR": str(tmp_path / "work"),
            "EXPECTED_ARCH": subprocess.run(["uname", "-m"], capture_output=True, text=True, check=False).stdout.strip(),
            "HOME": str(tmp_path),
        },
    )
    assert process.returncode == 10
    assert "not implemented" in process.stdout + process.stderr
    assert not (results / "build_variant.json").exists()


def test_parser_builds_104_metrics_for_99_successful_queries(tmp_path: Path) -> None:
    process = run_parser(tmp_path, make_full_summary(), with_logs=True)
    assert process.returncode == 0, process.stderr
    payload = json.loads((tmp_path / "benchmark_hive.json").read_text(encoding="utf-8"))
    results = payload["results"]
    params = payload["parameters"]

    assert len(results) == 104
    assert params["sql_count"] == 99
    assert params["successful_queries"] == 99
    assert params["scale_factor"] == 100
    assert params["replication"] == 1
    assert params["rounds"] == 1
    assert params["cache_policy"] == "warm_no_host_drop"

    # 1 + 2 + ... + 99 = 4950 s
    assert results["tpcds-99-total/total_time_s"]["value"] == 4950.0
    assert results["tpcds-99-total/avg_time_s"]["value"] == 50.0
    assert results["tpcds-99-total/median_time_s"]["value"] == 50.0
    assert results["tpcds-99-total/p95_time_s"]["value"] == 94.0
    assert results["tpcds-99-total/max_time_s"]["value"] == 99.0
    assert results["tpcds-q01/duration_s"]["value"] == 1.0
    assert results["tpcds-q99/duration_s"]["value"] == 99.0
    assert all(m["direction"] == "lower_is_better" and m["unit"] == "s" for m in results.values())


def test_parser_output_pairs_cleanly_in_cross_arch_comparison(tmp_path: Path) -> None:
    sys.path.insert(0, str(REPO_ROOT / "framework"))
    from generate_comparison import compare_pair

    x86_dir = tmp_path / "x86"
    arm_dir = tmp_path / "arm"
    x86_dir.mkdir()
    arm_dir.mkdir()
    assert run_parser(x86_dir, make_full_summary()).returncode == 0
    assert run_parser(arm_dir, make_full_summary({1: (500, 0), 99: (49500, 0)})).returncode == 0

    x86_doc = json.loads((x86_dir / "benchmark_hive.json").read_text(encoding="utf-8"))
    arm_doc = json.loads((arm_dir / "benchmark_hive.json").read_text(encoding="utf-8"))
    x86_norm = {
        "category": "Bigdata",
        "software": "hive",
        "version": "3.1.0",
        "parameters": x86_doc["parameters"],
        "parameter_signature": "sig-1",
        "test_tools": {"hive-testbench": {"version": "hdp3"}},
        "metrics": x86_doc["results"],
    }
    arm_norm = {
        "category": "Bigdata",
        "software": "hive",
        "version": "3.1.0",
        "parameters": arm_doc["parameters"],
        "parameter_signature": "sig-1",
        "test_tools": {"hive-testbench": {"version": "hdp3"}},
        "metrics": arm_doc["results"],
    }
    compared = compare_pair(x86_norm, arm_norm)
    assert len(compared["metrics"]) == 104
    assert compared["metrics"]["tpcds-q01/duration_s"]["relative_performance"] == 2.0
    assert compared["metrics"]["tpcds-q99/duration_s"]["relative_performance"] == 2.0


@pytest.mark.parametrize(
    ("summary_text", "expected_error"),
    [
        ("name,ms,rc\nquery1,1000,0\n", "header"),
        (make_full_summary(skip={50}), "missing 1 SQL"),
        (make_full_summary(overrides={20: (5000, 1)}), "1 of 99 SQL queries failed"),
        (make_full_summary(overrides={1: (0, 0)}), "non-positive"),
        (make_full_summary() + "query1,1000,0\n", "duplicate"),
        ("sql_name,elapsed_ms,return_code\nquery100,1000,0\n", "unexpected sql_name"),
    ],
)
def test_parser_rejects_invalid_or_incomplete_summaries(
    tmp_path: Path, summary_text: str, expected_error: str
) -> None:
    process = run_parser(tmp_path, summary_text)
    assert process.returncode == 1
    assert expected_error in process.stderr


def test_parser_rejects_fatal_error_in_sql_logs(tmp_path: Path) -> None:
    process = run_parser(
        tmp_path,
        make_full_summary(),
        with_logs=True,
        corrupt_logs={"query42": "INFO starting\nFAILED: SemanticException line 1:0 table not found\n"},
    )
    assert process.returncode == 1
    assert "fatal errors detected" in process.stderr
    assert "query42" in process.stderr


def test_standalone_runtime_finalizes_104_metrics(tmp_path: Path) -> None:
    assert run_parser(tmp_path, make_full_summary()).returncode == 0
    actual_ver = tmp_path / "actual-version.txt"
    actual_ver.write_text("3.1.0\n", encoding="utf-8")

    for cmd in (
        [sys.executable, str(STANDALONE_RUNTIME), "system", str(tmp_path / "system_info.json")],
        [sys.executable, str(STANDALONE_RUNTIME), "runtime", str(tmp_path / "runtime_before.json")],
        [
            sys.executable,
            str(STANDALONE_RUNTIME),
            "build-info",
            str(tmp_path / "build_info.json"),
            "3.1.0",
            str(actual_ver),
            "aarch64",
            "local-test-1",
        ],
        [
            sys.executable,
            str(STANDALONE_RUNTIME),
            "finalize",
            str(tmp_path),
            "3.1.0",
            "aarch64",
            "local-test-1",
            "passed",
            "passed",
            "",
        ],
    ):
        proc = subprocess.run(cmd, capture_output=True, text=True, check=False)
        assert proc.returncode == 0, proc.stderr

    final_doc = json.loads((tmp_path / "results.json").read_text(encoding="utf-8"))
    assert final_doc["status"] == "passed"
    assert len(final_doc["metrics"]) == 104
    assert (tmp_path / "report.md").is_file()


def test_tez_am_heap_capacity_scheduler_and_mv_registry_config(tmp_path: Path) -> None:
    import xml.etree.ElementTree as ET

    rt = load_module("hive_runtime_tez_fix", RUNTIME)
    assert rt.tez_am_launch_cmd_opts(7168) == "-Xmx5734m -XX:+UseG1GC -XX:+ExitOnOutOfMemoryError"
    assert rt.tez_am_launch_cmd_opts(1024) == "-Xmx1024m -XX:+UseG1GC -XX:+ExitOnOutOfMemoryError"
    assert rt.extract_yarn_app_ids(
        "App id application_1796704899186_0208\nretry application_1796704899186_0208 and application_1796704899186_0209"
    ) == ["application_1796704899186_0208", "application_1796704899186_0209"]

    work = tmp_path / "work"
    results = tmp_path / "results"
    hadoop = work / "packages/hadoop"
    hive = work / "packages/hive"
    tez = work / "packages/tez"
    zk = work / "packages/zookeeper"
    java = work / "packages/java"
    for d in (
        hadoop / "etc/hadoop",
        hive / "conf",
        tez / "conf",
        zk / "conf",
        java,
        results,
    ):
        d.mkdir(parents=True, exist_ok=True)

    (hadoop / "etc/hadoop/hadoop-env.sh").write_text("#!/bin/bash\n", encoding="utf-8")
    (hadoop / "etc/hadoop/yarn-env.sh").write_text("#!/bin/bash\n", encoding="utf-8")
    (hadoop / "etc/hadoop/capacity-scheduler.xml").write_text(
        "<configuration><property><name>yarn.scheduler.capacity.maximum-am-resource-percent</name>"
        "<value>0.1</value></property></configuration>\n",
        encoding="utf-8",
    )

    obj = object.__new__(rt.HiveRuntime)
    obj.work = work
    obj.runtime_dir = work / "runtime"
    obj.logs = obj.runtime_dir / "logs"
    obj.results = results
    obj.user = "bench"
    obj.replication = 1
    obj.yarn_memory_mb = 230000
    obj.yarn_vcores = 64
    obj.tez_container_mb = 7168
    obj.paths = {
        "hadoop": str(hadoop),
        "hive": str(hive),
        "tez": str(tez),
        "zookeeper": str(zk),
        "java": str(java),
    }
    obj._write_configs()

    def read_xml_props(path: Path) -> dict[str, str]:
        root = ET.parse(path).getroot()
        return {
            p.findtext("name", "").strip(): p.findtext("value", "").strip()
            for p in root.findall("property")
        }

    for tez_xml in (tez / "conf/tez-site.xml", hive / "conf/tez-site.xml"):
        tprops = read_xml_props(tez_xml)
        assert tprops["tez.am.resource.memory.mb"] == "7168"
        assert tprops["tez.am.launch.cmd-opts"] == "-Xmx5734m -XX:+UseG1GC -XX:+ExitOnOutOfMemoryError"

    hprops = read_xml_props(hive / "conf/hive-site.xml")
    assert hprops["hive.server2.materializedviews.registry.impl"] == "DUMMY"

    csprops = read_xml_props(hadoop / "etc/hadoop/capacity-scheduler.xml")
    assert csprops["yarn.scheduler.capacity.maximum-am-resource-percent"] == "0.5"
