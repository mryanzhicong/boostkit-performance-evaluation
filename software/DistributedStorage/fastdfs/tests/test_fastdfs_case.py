"""Offline contract tests for the FastDFS single-node case."""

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
PARSER = CASE_DIR / "scripts" / "results" / "parse_fastdfs.py"
SUITE_CHECK = CASE_DIR / "scripts" / "results" / "check_suite.py"
CASE_YAML = CASE_DIR / "case.yaml"
README = CASE_DIR / "README.md"
STANDALONE = CASE_DIR / "fastdfs_test.sh"

WORKFLOWS = (
    REPO_ROOT / ".github" / "workflows" / "performance-test.yml",
    REPO_ROOT / ".github" / "workflows" / "performance-test-blue.yml",
    REPO_ROOT / ".github" / "workflows" / "development-performance-test.yml",
)


def combined_document() -> dict:
    latency = {"mean": 1.5, "median": 1.4, "p50": 1.3, "p95": 2.0, "p99": 2.5, "min": 0.5, "max": 9.0}
    common = {"throughput_mbps": 120.0, "iops": 800.0, "latency_ms": latency, "success_rate": 100.0}
    return {
        "benchmark_suite": "FastDFS Performance Benchmark",
        "results": {
            "upload": {"benchmark": "upload", "metrics": dict(common)},
            "download": {"benchmark": "download", "metrics": dict(common)},
            "small_files": {"benchmark": "small_files", "metrics": dict(common)},
            "large_files": {"benchmark": "large_files",
                            "metrics": {"throughput_mbps": 90.0, "iops": 2.0, "success_rate": 100.0,
                                        "latency_seconds": {"mean": 0.5, "min": 0.4, "max": 0.9}}},
            "concurrent": {"benchmark": "concurrent",
                           "metrics": {"per_second": 150.0, "success_rate": 100.0}},
            "metadata": {"benchmark": "metadata",
                         "metrics": {"ops_per_second": 500.0, "success_rate": 100.0,
                                     "latency": {"mean_ms": 0.2, "min_ms": 0.1, "max_ms": 1.0}}},
        },
    }


def run_parser(document: dict, tmp_path: Path, extra: list[str] | None = None) -> subprocess.CompletedProcess[str]:
    source = tmp_path / "combined.json"
    source.write_text(json.dumps(document), encoding="utf-8")
    output = tmp_path / "benchmark_fastdfs.json"
    args = [sys.executable, str(PARSER), "--input", str(source), "--output", str(output)]
    if extra:
        args += extra
    return subprocess.run(args, capture_output=True, text=True, check=False)


def test_case_yaml_wiring_matches_scripts() -> None:
    case = yaml.safe_load(CASE_YAML.read_text(encoding="utf-8"))
    assert case["name"] == CASE_DIR.name
    assert case["category"] == CASE_DIR.parent.name
    assert "6.15.4" in case["versions"]
    stages = case["execution"]["stages"]
    assert stages["build"]["script"] == "scripts/builders/dispatch.sh"
    expected = {
        "build": (DISPATCH, "build_fastdfs"),
        "start": (START_STAGE, "start_fastdfs_runtime"),
        "test": (TEST_STAGE, "run_fastdfs_benchmarks"),
        "stop": (STOP_STAGE, "stop_fastdfs_runtime"),
    }
    for stage, (script, function) in expected.items():
        assert stages[stage]["function"] == function
        assert re.search(rf"(?m)^\s*{re.escape(function)}\s*\(\s*\)", script.read_text(encoding="utf-8"))
    assert case["metrics"]["source"] == "benchmark_fastdfs_result"
    assert case["metrics"]["collection"]["group_path"] == "group"


def test_workflows_expose_fastdfs() -> None:
    for workflow in WORKFLOWS:
        text = workflow.read_text(encoding="utf-8")
        options = text.split("options:", 1)[1]
        listed = re.findall(r"(?m)^          - (\S+)$", options)
        assert "fastdfs" in listed, workflow.name
        assert listed.index("fastdfs") < listed.index("fio-4k-randrw-qd1")


def test_categories_registration() -> None:
    categories = yaml.safe_load((REPO_ROOT / "config" / "categories.yaml").read_text(encoding="utf-8"))
    assert "fastdfs" in categories["categories"]["DistributedStorage"]


def test_required_files_exist() -> None:
    for path in (README, STANDALONE, COMMON, BASE, DISPATCH, OPTIMIZED, START_STAGE,
                 TEST_STAGE, STOP_STAGE, PARSER, SUITE_CHECK):
        assert path.is_file(), path


def test_container_matches_reference_lifecycle() -> None:
    body = COMMON.read_text(encoding="utf-8")
    assert "--ulimit nofile=65535:65535" in body
    assert "--cpus" not in body and "--memory" not in body
    assert '--label "boostkit.fastdfs.run-id=${PERF_RUN_ID}"' in body
    assert "container_exec()" in body and "container_exec_root()" in body
    assert "with_network_proxy()" in body


def test_start_and_test_stages_never_create_containers() -> None:
    for stage in (START_STAGE, TEST_STAGE):
        body = stage.read_text(encoding="utf-8")
        assert not re.search(r"(?m)^\s*docker\s+(?:run|load)\b", body), stage.name


def test_optimized_variant_fails_without_build_variant(tmp_path: Path) -> None:
    results = tmp_path / "results"
    process = subprocess.run(
        ["bash", "-c", f'source "{DISPATCH}"; build_fastdfs'],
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


def test_parser_accepts_complete_suite(tmp_path: Path) -> None:
    process = run_parser(combined_document(), tmp_path)
    assert process.returncode == 0, process.stderr
    document = json.loads((tmp_path / "benchmark_fastdfs.json").read_text(encoding="utf-8"))
    results = document["results"]
    assert results["upload/throughput_mbps"]["value"] == 120.0
    assert results["large_files/latency_mean_s"]["unit"] == "s"
    assert results["metadata/latency_mean_ms"]["value"] == 0.2
    assert results["concurrent/ops_per_second"]["group"] == "concurrent"
    assert set(document["parameters"]) >= {"suite", "threads", "large_files_count"}


def test_parser_rejects_missing_benchmark(tmp_path: Path) -> None:
    document = combined_document()
    del document["results"]["metadata"]
    process = run_parser(document, tmp_path)
    assert process.returncode == 1
    assert "missing benchmarks" in process.stderr


def test_parser_rejects_low_success_rate(tmp_path: Path) -> None:
    document = combined_document()
    document["results"]["small_files"]["metrics"]["success_rate"] = 90.0
    process = run_parser(document, tmp_path)
    assert process.returncode == 1
    assert "success rate" in process.stderr


def test_parser_rejects_missing_metric(tmp_path: Path) -> None:
    document = combined_document()
    del document["results"]["upload"]["metrics"]["iops"]
    process = run_parser(document, tmp_path)
    assert process.returncode == 1
    assert "missing field" in process.stderr


def test_suite_check_requires_all_benchmarks(tmp_path: Path) -> None:
    source = tmp_path / "combined.json"
    document = combined_document()
    source.write_text(json.dumps(document), encoding="utf-8")
    ok = subprocess.run([sys.executable, str(SUITE_CHECK), str(source)], capture_output=True, text=True, check=False)
    assert ok.returncode == 0, ok.stderr
    del document["results"]["upload"]
    source.write_text(json.dumps(document), encoding="utf-8")
    bad = subprocess.run([sys.executable, str(SUITE_CHECK), str(source)], capture_output=True, text=True, check=False)
    assert bad.returncode == 1
