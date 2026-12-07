"""Offline contract tests for the Hive 3.1.0 case."""

from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path

import yaml

CASE_DIR = Path(__file__).resolve().parents[1]
REPO_ROOT = CASE_DIR.parents[2]
CASE_YAML = CASE_DIR / "case.yaml"
README = CASE_DIR / "README.md"
STANDALONE = CASE_DIR / "hive_test.sh"
COMMON = CASE_DIR / "scripts" / "common.sh"
DISPATCH = CASE_DIR / "scripts" / "builders" / "dispatch.sh"
BASE = CASE_DIR / "scripts" / "builders" / "base.sh"
OPTIMIZED = CASE_DIR / "scripts" / "builders" / "optimized.sh"
START_STAGE = CASE_DIR / "scripts" / "stages" / "start.sh"
TEST_STAGE = CASE_DIR / "scripts" / "stages" / "test.sh"
STOP_STAGE = CASE_DIR / "scripts" / "stages" / "stop.sh"
PARSER = CASE_DIR / "scripts" / "results" / "parse_hive.py"

WORKFLOWS = (
    REPO_ROOT / ".github" / "workflows" / "performance-test.yml",
    REPO_ROOT / ".github" / "workflows" / "performance-test-blue.yml",
    REPO_ROOT / ".github" / "workflows" / "development-performance-test.yml",
)


def run_parser(tmp_path: Path, body: str) -> subprocess.CompletedProcess[str]:
    summary = tmp_path / "summary.csv"
    summary.write_text(body, encoding="utf-8")
    return subprocess.run(
        [sys.executable, str(PARSER), "--summary", str(summary),
         "--output", str(tmp_path / "benchmark_hive.json")],
        capture_output=True, text=True, check=False,
    )


def test_case_yaml_wiring_matches_scripts() -> None:
    case = yaml.safe_load(CASE_YAML.read_text(encoding="utf-8"))
    assert case["name"] == CASE_DIR.name
    assert case["category"] == CASE_DIR.parent.name
    assert "3.1.0" in case["versions"]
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
    assert case["metrics"]["source"] == "benchmark_hive_result"


def test_required_files_exist() -> None:
    for path in (README, STANDALONE, COMMON, BASE, DISPATCH, OPTIMIZED,
                 START_STAGE, TEST_STAGE, STOP_STAGE, PARSER):
        assert path.is_file(), path


def test_container_is_unprivileged_and_leaves_host_alone() -> None:
    body = COMMON.read_text(encoding="utf-8")
    assert "--privileged" not in body
    assert "--network=host" in body
    assert '--ulimit "nofile=${HIVE_NOFILE}:${HIVE_NOFILE}"' in body
    assert '--ulimit "nproc=${HIVE_NPROC}:${HIVE_NPROC}"' in body
    for forbidden in ("sysctl", "swapoff", "setenforce", "firewalld", "limits.conf"):
        assert forbidden not in body


def test_workflows_and_categories_expose_hive() -> None:
    categories = yaml.safe_load((REPO_ROOT / "config" / "categories.yaml").read_text(encoding="utf-8"))
    assert "hive" in categories["categories"]["Bigdata"]
    for workflow in WORKFLOWS:
        options = workflow.read_text(encoding="utf-8").split("options:", 1)[1]
        assert "hive" in re.findall(r"(?m)^          - (\S+)$", options), workflow.name


def test_optimized_variant_fails_without_build_variant(tmp_path: Path) -> None:
    results = tmp_path / "results"
    process = subprocess.run(
        ["bash", "-c", f'source "{DISPATCH}"; build_hive'],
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
    assert "not implemented" in process.stdout + process.stderr
    assert not (results / "build_variant.json").exists()


def test_parser_aggregates_wall_clock(tmp_path: Path) -> None:
    rows = ["sql_name,elapsed_ms,return_code"]
    rows += [f"query{i},{i * 1000},0" for i in range(1, 20)]
    rows += ["query20,5000,1"]
    process = run_parser(tmp_path, "\n".join(rows) + "\n")
    assert process.returncode == 0, process.stderr
    results = json.loads((tmp_path / "benchmark_hive.json").read_text(encoding="utf-8"))["results"]
    assert results["sql_count"]["value"] == 20
    assert results["success_rate"]["value"] == 95.0
    assert results["max_time_s"]["value"] == 5.0
    assert results["median_time_s"]["direction"] == "lower_is_better"


def test_parser_rejects_bad_header(tmp_path: Path) -> None:
    process = run_parser(tmp_path, "name,ms,rc\nquery1,1000,0\n")
    assert process.returncode == 1
    assert "header" in process.stderr


def test_parser_rejects_zero_elapsed(tmp_path: Path) -> None:
    process = run_parser(tmp_path, "sql_name,elapsed_ms,return_code\nquery1,0,0\n")
    assert process.returncode == 1
    assert "positive" in process.stderr


def test_parser_rejects_duplicate_sql(tmp_path: Path) -> None:
    process = run_parser(tmp_path, "sql_name,elapsed_ms,return_code\nquery1,1000,0\nquery1,2000,0\n")
    assert process.returncode == 1
    assert "duplicate" in process.stderr
