"""Offline contract tests for the Elasticsearch 7.10.2 ESRally case."""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import Any

import yaml

CASE_DIR = Path(__file__).resolve().parents[1]
REPO_ROOT = CASE_DIR.parents[2]
SCRIPTS_DIR = CASE_DIR / "scripts"
COMMON = SCRIPTS_DIR / "common.sh"
DISPATCH = SCRIPTS_DIR / "builders" / "dispatch.sh"
BASE = SCRIPTS_DIR / "builders" / "base.sh"
OPTIMIZED = SCRIPTS_DIR / "builders" / "optimized.sh"
START_STAGE = SCRIPTS_DIR / "stages" / "start.sh"
TEST_STAGE = SCRIPTS_DIR / "stages" / "test.sh"
STOP_STAGE = SCRIPTS_DIR / "stages" / "stop.sh"
PARSER = SCRIPTS_DIR / "results" / "parse_esrally.py"
STANDALONE_RUNTIME = SCRIPTS_DIR / "results" / "standalone_runtime.py"
CASE_YAML = CASE_DIR / "case.yaml"
README = CASE_DIR / "README.md"
STANDALONE = CASE_DIR / "elasticsearch_test.sh"

WORKFLOWS = (
    REPO_ROOT / ".github" / "workflows" / "performance-test.yml",
    REPO_ROOT / ".github" / "workflows" / "performance-test-blue.yml",
    REPO_ROOT / ".github" / "workflows" / "development-performance-test.yml",
    REPO_ROOT / ".github" / "workflows" / "compare-existing-results.yml",
)

GEONAMES_DOCS = 11396503
GEONAMES_UNCOMPRESSED_BYTES = 3547613828

sys.path.insert(0, str(PARSER.parent))
import parse_esrally  # noqa: E402


def make_race_payload(
    *,
    race_id: str = "boostkit-test-r1",
    index_duration_ms: float = 180000.0,
    merge_duration_ms: float = 45000.0,
    scale: float = 1.0,
    drop_task: str | None = None,
    error_task: str | None = None,
    omit_p99: bool = False,
    track: str = "geonames",
    challenge: str = "append-no-conflicts",
) -> dict[str, Any]:
    op_metrics: list[dict[str, Any]] = [
        {
            "task": "index-append",
            "operation": "index-append",
            "throughput": {"min": 55000.0 * scale, "mean": 62000.0 * scale, "median": 63000.0 * scale, "max": 70000.0 * scale, "unit": "docs/s"},
            "latency": {"50_0": 45.0, "90_0": 90.0, "99_0": 150.0, "100_0": 210.0, "mean": 55.0, "unit": "ms"},
            "service_time": {"50_0": 42.0, "90_0": 85.0, "99_0": 140.0, "100_0": 200.0, "mean": 50.0, "unit": "ms"},
            "error_rate": 0.05 if error_task == "index-append" else 0.0,
            "duration": index_duration_ms,
        },
        {
            "task": "force-merge",
            "operation": "force-merge",
            "throughput": {"min": None, "mean": None, "median": None, "max": None, "unit": "ops/s"},
            "latency": {"100_0": merge_duration_ms, "mean": merge_duration_ms, "unit": "ms"},
            "service_time": {"100_0": merge_duration_ms, "mean": merge_duration_ms, "unit": "ms"},
            "error_rate": 0.0,
            "duration": merge_duration_ms,
        },
    ]
    for idx, (task_name, _group) in enumerate(parse_esrally.GEONAMES_QUERY_GROUPS, start=1):
        if task_name == drop_task:
            continue
        latency: dict[str, Any] = {
            "50_0": round(5.0 * idx / scale, 3),
            "90_0": round(10.0 * idx / scale, 3),
            "100_0": round(25.0 * idx / scale, 3),
            "mean": round(7.0 * idx / scale, 3),
            "unit": "ms",
        }
        if not omit_p99:
            latency["99_0"] = round(18.0 * idx / scale, 3)
        op_metrics.append(
            {
                "task": task_name,
                "operation": task_name,
                "throughput": {
                    "min": 10.0 * scale,
                    "mean": 50.0 * scale,
                    "median": round((50.0 + idx) * scale, 2),
                    "max": 80.0 * scale,
                    "unit": "ops/s",
                },
                "latency": latency,
                "service_time": dict(latency),
                "error_rate": 0.01 if error_task == task_name else 0.0,
                "duration": 15000.0,
            }
        )
    return {
        "rally-version": "2.13.0",
        "race-id": race_id,
        "track": track,
        "challenge": challenge,
        "pipeline": "benchmark-only",
        "results": {
            "op_metrics": op_metrics,
            "total_time": 420000,
            "merge_time": 45000,
            "store_size": 3100000000,
            "young_gc_time": 3200,
            "old_gc_time": 120,
        },
    }


def run_parser(
    tmp_path: Path,
    races: list[dict[str, Any]],
    counts: list[int],
    *,
    test_mode: bool = False,
) -> tuple[subprocess.CompletedProcess[str], Path]:
    tmp_path.mkdir(parents=True, exist_ok=True)
    output = tmp_path / "benchmark_elasticsearch.json"
    cmd = [
        sys.executable,
        str(PARSER),
        "--track", "geonames",
        "--challenge", "append-no-conflicts",
        "--es-version", "7.10.2",
        "--rally-version", "2.13.0",
        "--heap", "31g",
        "--shards", "5",
        "--replicas", "0",
        "--bulk-clients", "8",
        "--bulk-size", "5000",
        "--rounds", str(len(races)),
        "--expected-docs", str(GEONAMES_DOCS),
        "--uncompressed-bytes", str(GEONAMES_UNCOMPRESSED_BYTES),
        "--output", str(output),
    ]
    if test_mode:
        cmd.append("--test-mode")
    for idx, (race_payload, doc_count) in enumerate(zip(races, counts), start=1):
        race_file = tmp_path / f"race_{idx}.json"
        count_file = tmp_path / f"count_{idx}.json"
        race_file.write_text(json.dumps(race_payload), encoding="utf-8")
        count_file.write_text(json.dumps({"count": doc_count, "_shards": {"total": 5}}), encoding="utf-8")
        cmd.extend(["--race", str(race_file), "--count", str(count_file)])
    completed = subprocess.run(cmd, capture_output=True, text=True, check=False)
    return completed, output


def test_case_yaml_wiring_matches_scripts() -> None:
    case = yaml.safe_load(CASE_YAML.read_text(encoding="utf-8"))
    assert case["name"] == CASE_DIR.name
    assert case["category"] == CASE_DIR.parent.name
    assert case["versions"] == ["7.10.2"]
    assert case["test_tools"]["esrally"]["version"] == "2.13.0"
    stages = case["execution"]["stages"]
    assert stages["build"]["script"] == "scripts/builders/dispatch.sh"
    expected = {
        "build": (DISPATCH, "build_elasticsearch"),
        "start": (START_STAGE, "start_elasticsearch_runtime"),
        "test": (TEST_STAGE, "run_elasticsearch_benchmarks"),
        "stop": (STOP_STAGE, "stop_elasticsearch_runtime"),
    }
    for stage, (script, function) in expected.items():
        assert stages[stage]["function"] == function
        assert re.search(rf"(?m)^\s*{re.escape(function)}\s*\(\s*\)", script.read_text(encoding="utf-8"))
    assert case["outputs"]["benchmark_elasticsearch_raw"]["path"] == "esrally_race.log"
    assert case["outputs"]["benchmark_elasticsearch_race"]["path"] == "race.json"
    assert case["metrics"]["source"] == "benchmark_elasticsearch_result"
    assert case["metrics"]["collection"]["group_path"] == "group"


def test_workflows_and_categories_expose_elasticsearch() -> None:
    categories = yaml.safe_load((REPO_ROOT / "config" / "categories.yaml").read_text(encoding="utf-8"))
    assert "elasticsearch" in categories["categories"]["Bigdata"]
    for workflow in WORKFLOWS:
        text = workflow.read_text(encoding="utf-8")
        options = text.split("options:", 1)[1]
        listed = re.findall(r"(?m)^          - (\S+)$", options)
        assert "elasticsearch" in listed, workflow.name


def test_required_files_exist_and_legacy_files_removed() -> None:
    for path in (
        README,
        STANDALONE,
        COMMON,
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
    assert not (SCRIPTS_DIR / "host_tuning.sh").exists()
    assert not (SCRIPTS_DIR / "results" / "parse_es.py").exists()


def test_scripts_never_use_privileged_or_modify_host_kernel() -> None:
    forbidden = ("--privileged", "sysctl -w", "swapoff", "firewalld", "/etc/security/limits.conf", "drop_caches")
    for script in SCRIPTS_DIR.rglob("*.sh"):
        body = script.read_text(encoding="utf-8")
        for token in forbidden:
            assert token not in body, f"{token!r} found in {script}"


def test_optimized_variant_fails_without_writing_build_variant(tmp_path: Path) -> None:
    env = os.environ.copy()
    env.update(
        {
            "PERF_VARIANT": "optimized",
            "PERF_RUN_ID": "test-opt-fail",
            "PERF_WORK_DIR": str(tmp_path / "work"),
            "RESULTS_DIR": str(tmp_path / "results"),
            "EXPECTED_ARCH": "x86_64",
        }
    )
    completed = subprocess.run(
        ["bash", "-c", f'source "{DISPATCH}" && build_elasticsearch'],
        env=env,
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode != 0
    assert not (tmp_path / "results" / "build_variant.json").exists()


def test_parser_extracts_all_geonames_metrics_single_round(tmp_path: Path) -> None:
    completed, output = run_parser(tmp_path, [make_race_payload()], [GEONAMES_DOCS])
    assert completed.returncode == 0, completed.stderr
    doc = json.loads(output.read_text(encoding="utf-8"))
    results = doc["results"]
    # 4 write metrics + 25 query/stat tasks * 5 metrics = 129 metrics
    assert len(results) == 4 + 25 * 5
    assert results["write/index_append_docs_per_sec"]["unit"] == "docs/s"
    assert results["write/index_append_docs_per_sec"]["direction"] == "higher_is_better"
    assert results["write/index_append_mb_per_sec"]["unit"] == "MB/s"
    assert results["write/index_append_duration_s"]["value"] == 180.0
    assert results["write/force_merge_duration_s"]["value"] == 45.0
    assert results["term/throughput_ops_s"]["direction"] == "higher_is_better"
    assert results["term/latency_p99_ms"]["direction"] == "lower_is_better"
    assert doc["parameters"]["test_mode"] is False
    assert doc["summary"]["aggregation"] == "single_round"


def test_parser_reads_force_merge_duration_from_detail_log(tmp_path: Path) -> None:
    payload = make_race_payload()
    payload["results"]["op_metrics"].pop(1)
    race_path = tmp_path / "race.json"
    count_path = tmp_path / "count.json"
    log_path = tmp_path / "rally.log"
    race_path.write_text(json.dumps(payload), encoding="utf-8")
    count_path.write_text(json.dumps({"count": GEONAMES_DOCS}), encoding="utf-8")
    log_path.write_text(
        "esrally.driver.driver INFO Worker[0] finished executing tasks ['force-merge'] in 1.029094 seconds\n",
        encoding="utf-8",
    )
    metrics, _ = parse_esrally.parse_single_round(
        race_path,
        count_path,
        expected_track="geonames",
        expected_challenge="append-no-conflicts",
        expected_docs=GEONAMES_DOCS,
        uncompressed_bytes=GEONAMES_UNCOMPRESSED_BYTES,
        test_mode=False,
        rally_log_path=log_path,
    )
    assert metrics["write/force_merge_duration_s"]["value"] == 1.029094


def test_parser_aggregates_three_rounds_by_median(tmp_path: Path) -> None:
    races = [
        make_race_payload(race_id="r1", index_duration_ms=200000.0, scale=0.9),
        make_race_payload(race_id="r2", index_duration_ms=150000.0, scale=1.2),
        make_race_payload(race_id="r3", index_duration_ms=180000.0, scale=1.0),
    ]
    completed, output = run_parser(tmp_path, races, [GEONAMES_DOCS] * 3)
    assert completed.returncode == 0, completed.stderr
    doc = json.loads(output.read_text(encoding="utf-8"))
    assert doc["summary"]["aggregation"] == "median"
    assert doc["results"]["write/index_append_duration_s"]["value"] == 180.0
    assert len(doc["summary"]["rounds"]) == 3


def test_parser_rejects_nonzero_error_rate(tmp_path: Path) -> None:
    completed, _ = run_parser(tmp_path, [make_race_payload(error_task="phrase")], [GEONAMES_DOCS])
    assert completed.returncode != 0
    assert "error_rate" in completed.stderr


def test_parser_rejects_missing_query_task(tmp_path: Path) -> None:
    completed, _ = run_parser(tmp_path, [make_race_payload(drop_task="scroll")], [GEONAMES_DOCS])
    assert completed.returncode != 0
    assert "scroll" in completed.stderr


def test_parser_rejects_document_count_mismatch(tmp_path: Path) -> None:
    completed, _ = run_parser(tmp_path, [make_race_payload()], [GEONAMES_DOCS - 10])
    assert completed.returncode != 0
    assert "documents" in completed.stderr


def test_parser_rejects_missing_p99_in_formal_mode_but_allows_test_mode(tmp_path: Path) -> None:
    formal_dir = tmp_path / "formal"
    completed, _ = run_parser(formal_dir, [make_race_payload(omit_p99=True)], [GEONAMES_DOCS], test_mode=False)
    assert completed.returncode != 0
    assert "99_0" in completed.stderr

    smoke_dir = tmp_path / "smoke"
    completed_smoke, smoke_out = run_parser(smoke_dir, [make_race_payload(omit_p99=True)], [1000], test_mode=True)
    assert completed_smoke.returncode == 0, completed_smoke.stderr
    smoke_doc = json.loads(smoke_out.read_text(encoding="utf-8"))
    assert smoke_doc["parameters"]["test_mode"] is True


def test_cross_arch_comparison_pairs_cleanly(tmp_path: Path) -> None:
    x86_completed, x86_out = run_parser(tmp_path / "x86", [make_race_payload(scale=1.0)], [GEONAMES_DOCS])
    arm_completed, arm_out = run_parser(tmp_path / "arm", [make_race_payload(scale=1.1)], [GEONAMES_DOCS])
    assert x86_completed.returncode == 0
    assert arm_completed.returncode == 0

    x86_bench = json.loads(x86_out.read_text(encoding="utf-8"))
    arm_bench = json.loads(arm_out.read_text(encoding="utf-8"))
    assert x86_bench["parameters"] == arm_bench["parameters"]

    sys.path.insert(0, str(REPO_ROOT / "framework"))
    import generate_comparison  # noqa: E402

    x86_result = {
        "category": "Bigdata",
        "software": "elasticsearch",
        "version": "7.10.2",
        "architecture": "x86_64",
        "variant": "base",
        "status": "passed",
        "parameters": x86_bench["parameters"],
        "metrics": x86_bench["results"],
    }
    arm_result = {
        "category": "Bigdata",
        "software": "elasticsearch",
        "version": "7.10.2",
        "architecture": "aarch64",
        "variant": "base",
        "status": "passed",
        "parameters": arm_bench["parameters"],
        "metrics": arm_bench["results"],
    }
    comparison = generate_comparison.compare_pair(x86_result, arm_result)
    assert len(comparison["metrics"]) == 129
