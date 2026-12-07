"""Offline contract tests for the Elasticsearch 7.10.2 case."""

from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path

import yaml

CASE_DIR = Path(__file__).resolve().parents[1]
REPO_ROOT = CASE_DIR.parents[2]
COMMON = CASE_DIR / "scripts" / "common.sh"
DISPATCH = CASE_DIR / "scripts" / "builders" / "dispatch.sh"
BASE = CASE_DIR / "scripts" / "builders" / "base.sh"
OPTIMIZED = CASE_DIR / "scripts" / "builders" / "optimized.sh"
START_STAGE = CASE_DIR / "scripts" / "stages" / "start.sh"
TEST_STAGE = CASE_DIR / "scripts" / "stages" / "test.sh"
STOP_STAGE = CASE_DIR / "scripts" / "stages" / "stop.sh"
PARSER = CASE_DIR / "scripts" / "results" / "parse_es.py"
CASE_YAML = CASE_DIR / "case.yaml"
README = CASE_DIR / "README.md"
STANDALONE = CASE_DIR / "elasticsearch_test.sh"

WORKFLOWS = (
    REPO_ROOT / ".github" / "workflows" / "performance-test.yml",
    REPO_ROOT / ".github" / "workflows" / "performance-test-blue.yml",
    REPO_ROOT / ".github" / "workflows" / "development-performance-test.yml",
)


def write_inputs(tmp_path: Path) -> tuple[Path, Path]:
    timings = tmp_path / "timings.tsv"
    timings.write_text(
        "write\t600000\n"
        "query:a1\t120000\n"
        "query:default\t300000\n",
        encoding="utf-8",
    )
    count = tmp_path / "count.json"
    count.write_text(json.dumps({"count": 100000000, "_shards": {"total": 8}}), encoding="utf-8")
    return timings, count


def run_parser(tmp_path: Path, ops: int = 100000) -> subprocess.CompletedProcess[str]:
    timings, count = write_inputs(tmp_path)
    output = tmp_path / "benchmark_elasticsearch.json"
    return subprocess.run(
        [sys.executable, str(PARSER),
         "--timings", str(timings), "--count", str(count),
         "--docs", "100000000", "--doc-bytes", "1000", "--ops", str(ops),
         "--query-types", "a1 default", "--output", str(output)],
        capture_output=True, text=True, check=False,
    )


def test_case_yaml_wiring_matches_scripts() -> None:
    case = yaml.safe_load(CASE_YAML.read_text(encoding="utf-8"))
    assert case["name"] == CASE_DIR.name
    assert case["category"] == CASE_DIR.parent.name
    assert "7.10.2" in case["versions"]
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
    assert case["metrics"]["source"] == "benchmark_elasticsearch_result"
    assert case["metrics"]["collection"]["group_path"] == "group"


def test_workflows_expose_elasticsearch() -> None:
    for workflow in WORKFLOWS:
        text = workflow.read_text(encoding="utf-8")
        options = text.split("options:", 1)[1]
        listed = re.findall(r"(?m)^          - (\S+)$", options)
        assert "elasticsearch" in listed, workflow.name


def test_categories_registration() -> None:
    categories = yaml.safe_load((REPO_ROOT / "config" / "categories.yaml").read_text(encoding="utf-8"))
    assert "elasticsearch" in categories["categories"]["Bigdata"]


def test_required_files_exist() -> None:
    for path in (README, STANDALONE, COMMON, BASE, DISPATCH, OPTIMIZED,
                 START_STAGE, TEST_STAGE, STOP_STAGE, PARSER):
        assert path.is_file(), path


def test_container_is_unprivileged_and_never_touches_host_sysctl() -> None:
    body = COMMON.read_text(encoding="utf-8")
    assert "--privileged" not in body
    assert "--network=host" in body
    assert '--ulimit "nofile=${ES_NOFILE}:${ES_NOFILE}"' in body
    assert "sysctl" not in body and "swapoff" not in body
    assert "container_exec()" in body and "container_exec_root()" in body


def test_start_and_test_stages_never_create_containers() -> None:
    for stage in (START_STAGE, TEST_STAGE):
        body = stage.read_text(encoding="utf-8")
        assert not re.search(r"(?m)^\s*docker\s+(?:run|load)\b", body), stage.name


def test_optimized_variant_fails_without_build_variant(tmp_path: Path) -> None:
    results = tmp_path / "results"
    process = subprocess.run(
        ["bash", "-c", f'source "{DISPATCH}"; build_elasticsearch'],
        capture_output=True, text=True, check=False,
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
    assert process.returncode != 0
    assert "not implemented" in (process.stdout + process.stderr)
    assert not (results / "build_variant.json").exists()


def test_parser_accepts_wall_clock_timings(tmp_path: Path) -> None:
    process = run_parser(tmp_path)
    assert process.returncode == 0, process.stderr
    document = json.loads((tmp_path / "benchmark_elasticsearch.json").read_text(encoding="utf-8"))
    results = document["results"]
    assert results["write/elapsed_s"]["value"] == 600.0
    assert results["write/docs_per_sec"]["value"] == round(100000000 / 600.0, 2)
    assert results["write/mb_per_sec"]["value"] == round(100000 / 600.0, 2)
    assert results["query_a1/qps"]["value"] == round(100000 / 120.0, 2)
    assert results["query_a1/latency_ms"]["direction"] == "lower_is_better"
    assert set(document["parameters"]) >= {"instances", "index_shards", "write_docs"}


def test_parser_rejects_missing_query_timing(tmp_path: Path) -> None:
    timings, count = write_inputs(tmp_path)
    output = tmp_path / "out.json"
    process = subprocess.run(
        [sys.executable, str(PARSER), "--timings", str(timings), "--count", str(count),
         "--docs", "100000000", "--doc-bytes", "1000", "--ops", "100000",
         "--query-types", "a1 s1", "--output", str(output)],
        capture_output=True, text=True, check=False,
    )
    assert process.returncode == 1
    assert "missing timing" in process.stderr


def test_parser_rejects_short_count(tmp_path: Path) -> None:
    timings, _ = write_inputs(tmp_path)
    count = tmp_path / "short.json"
    count.write_text(json.dumps({"count": 10}), encoding="utf-8")
    output = tmp_path / "out.json"
    process = subprocess.run(
        [sys.executable, str(PARSER), "--timings", str(timings), "--count", str(count),
         "--docs", "100000000", "--doc-bytes", "1000", "--ops", "100000",
         "--query-types", "a1 default", "--output", str(output)],
        capture_output=True, text=True, check=False,
    )
    assert process.returncode == 1
    assert "expected" in process.stderr


def test_parser_rejects_non_positive_elapsed(tmp_path: Path) -> None:
    timings = tmp_path / "timings.tsv"
    timings.write_text("write\t0\nquery:a1\t1\n", encoding="utf-8")
    count = tmp_path / "count.json"
    count.write_text(json.dumps({"count": 100000000}), encoding="utf-8")
    process = subprocess.run(
        [sys.executable, str(PARSER), "--timings", str(timings), "--count", str(count),
         "--docs", "100000000", "--doc-bytes", "1000", "--ops", "100000",
         "--query-types", "a1", "--output", str(tmp_path / "out.json")],
        capture_output=True, text=True, check=False,
    )
    assert process.returncode == 1
    assert "finite positive" in process.stderr
