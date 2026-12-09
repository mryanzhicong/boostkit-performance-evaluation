"""Offline contract tests for the nginx static-file case.

They run without Docker, without an nginx build and without the openEuler image,
so a regression in the case wiring, the variant split, the workflow registration
or the strict wrk parser fails in a plain ``pytest`` run.
"""

from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

import pytest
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
PARSER = CASE_DIR / "scripts" / "results" / "parse_wrk.py"
CASE_YAML = CASE_DIR / "case.yaml"
README = CASE_DIR / "README.md"
STANDALONE = CASE_DIR / "nginx_test.sh"

WORKFLOWS = (
    REPO_ROOT / ".github" / "workflows" / "performance-test.yml",
    REPO_ROOT / ".github" / "workflows" / "performance-test-blue.yml",
    REPO_ROOT / ".github" / "workflows" / "development-performance-test.yml",
)

SCENARIOS = {"bench_1k": 1024, "bench_64k": 65536}

WRK_SAMPLE = """\
===== scenario bench_1k file=bench_1k.html bytes=1024 threads=4 connections=100 duration=30s =====
Running 30s test @ http://127.0.0.1:23450/bench_1k.html
  4 threads and 100 connections
  Thread Stats   Avg      Stdev     Max   +/- Stdev
    Latency    12.34ms   10.00ms  95.00ms   85.00%
    Req/Sec     2.10k   100.00     3.00k    70.00%
  Latency Distribution
     50%   10.00ms
     75%   15.00ms
     90%   20.00ms
     99%   50.00ms
  300000 requests in 30.05s, 292.97MB read
  Socket errors: connect 0, read 0, write 0, timeout 0
Requests/sec:   9983.36
Transfer/sec:      9.75MB
===== end bench_1k =====
===== scenario bench_64k file=bench_64k.html bytes=65536 threads=4 connections=100 duration=30s =====
Running 30s test @ http://127.0.0.1:23450/bench_64k.html
  4 threads and 100 connections
  Thread Stats   Avg      Stdev     Max   +/- Stdev
    Latency     1.23ms  400.00us   8.00ms   90.00%
    Req/Sec     8.20k   200.00    10.00k    75.00%
  Latency Distribution
     50%  900.00us
     75%    1.40ms
     90%    1.80ms
     99%    3.20ms
  246000 requests in 30.02s, 15.02GB read
  Socket errors: connect 0, read 0, write 0, timeout 0
Requests/sec:   8194.54
Transfer/sec:    512.16MB
===== end bench_64k =====
"""


def run_parser(raw_text: str, tmp_path: Path, scenarios: dict[str, int] | None = None) -> subprocess.CompletedProcess[str]:
    raw = tmp_path / "raw.log"
    raw.write_text(raw_text, encoding="utf-8")
    output = tmp_path / "benchmark_nginx.json"
    args = [sys.executable, str(PARSER), "--raw", str(raw), "--output", str(output)]
    for name, size in (scenarios or SCENARIOS).items():
        args += ["--scenario", f"{name}={size}"]
    return subprocess.run(args, capture_output=True, text=True, check=False)


def test_case_yaml_wiring_matches_scripts() -> None:
    case = yaml.safe_load(CASE_YAML.read_text(encoding="utf-8"))
    assert case["name"] == CASE_DIR.name
    assert case["category"] == CASE_DIR.parent.name
    assert "1.30.8" in case["versions"]

    stages = case["execution"]["stages"]
    assert stages["build"]["script"] == "scripts/builders/dispatch.sh"
    expected = {
        "build": (DISPATCH, "build_nginx"),
        "start": (START_STAGE, "start_nginx_runtime"),
        "test": (TEST_STAGE, "run_nginx_benchmarks"),
        "stop": (STOP_STAGE, "stop_nginx_runtime"),
    }
    for stage, (script, function) in expected.items():
        assert stages[stage]["function"] == function
        body = script.read_text(encoding="utf-8")
        assert re.search(rf"(?m)^\s*{re.escape(function)}\s*\(\s*\)", body), stage

    outputs = case["outputs"]
    assert outputs["build_variant"]["stage"] == "build"
    assert outputs["benchmark_nginx_raw"]["stage"] == "test"
    assert outputs["benchmark_nginx_result"]["format"] == "json"
    assert case["metrics"]["source"] == "benchmark_nginx_result"
    assert case["metrics"]["collection"]["group_path"] == "group"


def test_workflows_expose_nginx() -> None:
    for workflow in WORKFLOWS:
        text = workflow.read_text(encoding="utf-8")
        options = text.split("options:", 1)[1]
        listed = re.findall(r"(?m)^          - (\S+)$", options)
        assert "nginx" in listed, workflow.name
        assert listed.index("nextjs") < listed.index("nginx") < listed.index("npm"), workflow.name


def test_categories_registration() -> None:
    categories = yaml.safe_load((REPO_ROOT / "config" / "categories.yaml").read_text(encoding="utf-8"))
    assert "nginx" in categories["categories"]["Middleware"]


def test_required_files_exist() -> None:
    for path in (README, STANDALONE, COMMON, BASE, DISPATCH, OPTIMIZED, START_STAGE, TEST_STAGE, STOP_STAGE, PARSER):
        assert path.is_file(), path


def test_optimized_variant_fails_without_build_variant(tmp_path: Path) -> None:
    results = tmp_path / "results"
    process = subprocess.run(
        ["bash", "-c",
         f'source "{DISPATCH}"; build_nginx'],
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


def test_start_and_test_stages_never_create_containers() -> None:
    for stage in (START_STAGE, TEST_STAGE):
        body = stage.read_text(encoding="utf-8")
        assert not re.search(r"(?m)^\s*docker\s+(?:run|load)\b", body), stage.name


def test_container_matches_reference_lifecycle() -> None:
    """Follow the Lance reference: no CPU/memory cap, ulimit 65535, label + mount set."""
    body = COMMON.read_text(encoding="utf-8")
    assert "--ulimit nofile=65535:65535" in body
    assert "--cpus" not in body and "--memory" not in body
    assert '--label "boostkit.nginx.run-id=${PERF_RUN_ID}"' in body
    assert '--mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}"' in body
    assert "container_exec()" in body and "container_exec_root()" in body
    assert "with_network_proxy()" in body


def test_common_rejects_unknown_architecture(tmp_path: Path) -> None:
    process = subprocess.run(
        ["bash", "-c", f'source "{COMMON}"; configure_runtime_paths'],
        capture_output=True, text=True, check=False,
        env={
            "PATH": "/usr/local/bin:/usr/bin:/bin",
            "PERF_VARIANT": "base",
            "PERF_RUN_ID": "pytest-arch",
            "RESULTS_DIR": str(tmp_path / "results"),
            "PERF_WORK_DIR": str(tmp_path / "work"),
            "EXPECTED_ARCH": "mips64",
            "HOME": str(tmp_path),
        },
    )
    assert process.returncode == 20
    assert "unsupported expected architecture" in (process.stdout + process.stderr)


def test_parser_accepts_real_output(tmp_path: Path) -> None:
    process = run_parser(WRK_SAMPLE, tmp_path)
    assert process.returncode == 0, process.stderr
    document = __import__("json").loads((tmp_path / "benchmark_nginx.json").read_text(encoding="utf-8"))
    assert document["parameters"]["threads"] == 4
    assert document["parameters"]["connections"] == 100
    assert document["parameters"]["file_sizes_bytes"] == SCENARIOS
    results = document["results"]
    assert len(results) == 10
    assert results["bench_1k/requests_per_sec"]["value"] == pytest.approx(9983.36)
    assert results["bench_1k/requests_per_sec"]["direction"] == "higher_is_better"
    assert results["bench_1k/latency_p50_ms"]["value"] == pytest.approx(10.0)
    assert results["bench_64k/latency_p50_ms"]["value"] == pytest.approx(0.9)
    assert results["bench_64k/latency_p99_ms"]["direction"] == "lower_is_better"
    assert document["scenarios"]["bench_1k"]["socket_errors"] == {
        "connect": 0, "read": 0, "write": 0, "timeout": 0,
    }


def test_parser_accepts_output_without_socket_error_line(tmp_path: Path) -> None:
    """wrk omits the socket-error line when every counter is zero."""
    without_line = "\n".join(
        line for line in WRK_SAMPLE.splitlines()
        if not line.strip().startswith("Socket errors:")
    ) + "\n"
    process = run_parser(without_line, tmp_path)
    assert process.returncode == 0, process.stderr
    assert (tmp_path / "benchmark_nginx.json").is_file()


def test_parser_rejects_missing_scenario(tmp_path: Path) -> None:
    broken = WRK_SAMPLE.split("===== scenario bench_64k")[0]
    process = run_parser(broken, tmp_path)
    assert process.returncode == 1
    assert "missing scenarios" in process.stderr


def test_parser_rejects_duplicate_scenario(tmp_path: Path) -> None:
    block = WRK_SAMPLE.split("===== scenario bench_64k")[0]
    process = run_parser(WRK_SAMPLE + block, tmp_path)
    assert process.returncode == 1
    assert "more than once" in process.stderr


def test_parser_rejects_socket_errors(tmp_path: Path) -> None:
    broken = WRK_SAMPLE.replace(
        "Socket errors: connect 0, read 0, write 0, timeout 0",
        "Socket errors: connect 3, read 0, write 0, timeout 0",
        1,
    )
    process = run_parser(broken, tmp_path)
    assert process.returncode == 1
    assert "socket errors" in process.stderr


def test_parser_rejects_thread_mismatch(tmp_path: Path) -> None:
    broken = WRK_SAMPLE.replace("  4 threads and 100 connections", "  8 threads and 100 connections", 1)
    process = run_parser(broken, tmp_path)
    assert process.returncode == 1
    assert "expected 4" in process.stderr


def test_parser_rejects_declared_size_mismatch(tmp_path: Path) -> None:
    process = run_parser(WRK_SAMPLE, tmp_path, {"bench_1k": 2048, "bench_64k": 65536})
    assert process.returncode == 1
    assert "bytes" in process.stderr
