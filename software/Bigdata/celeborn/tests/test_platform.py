#!/usr/bin/env python3
"""Architecture gate and standalone-report contract for the Celeborn case."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
from pathlib import Path

import pytest

CASE_DIR = Path(__file__).resolve().parents[1]
COMMON = CASE_DIR / "scripts" / "common.sh"
STANDALONE = CASE_DIR / "scripts" / "results" / "standalone_runtime.py"


def run_sourced(snippet: str, **values: str) -> subprocess.CompletedProcess[str]:
    """Source common.sh and run snippet with a stubbed uname and fixed env."""
    environment = {
        "PATH": os.environ["PATH"],
        "HOME": os.environ.get("HOME", "/tmp"),
        "PERF_RUN_ID": "test-run",
        "SOFTWARE_VERSION": "0.5.3",
        "PERF_VARIANT": "base",
        **values,
    }
    return subprocess.run(
        ["bash", "-c", f'source "{COMMON}" >/dev/null 2>&1; {snippet}'],
        env=environment,
        capture_output=True,
        text=True,
        check=False,
    )


@pytest.mark.parametrize(
    "machine,expected_arch",
    [
        ("x86_64", "x86_64"),
        ("amd64", "x86_64"),
        ("aarch64", "aarch64"),
        ("arm64", "aarch64"),
    ],
)
def test_architecture_gate_accepts_matching_host_names(machine: str, expected_arch: str) -> None:
    """EXPECTED_ARCH arrives as x86_64/aarch64 while uname -m may answer amd64/arm64."""
    result = run_sourced(
        f'uname() {{ echo {machine}; }}; if configure_runtime_paths; then echo "rc=0"; else echo "rc=$?"; fi',
        EXPECTED_ARCH=expected_arch,
    )
    assert "rc=0" in result.stdout, result.stderr


@pytest.mark.parametrize("machine,expected_arch", [("amd64", "aarch64"), ("arm64", "x86_64")])
def test_architecture_gate_rejects_a_foreign_runner(machine: str, expected_arch: str) -> None:
    result = run_sourced(
        f'uname() {{ echo {machine}; }}; if configure_runtime_paths; then echo "rc=0"; else echo "rc=$?"; fi',
        EXPECTED_ARCH=expected_arch,
    )
    assert "rc=20" in result.stdout, result.stderr
    assert "differs from EXPECTED_ARCH" in result.stdout + result.stderr


def test_architecture_gate_normalises_both_sides() -> None:
    result = run_sourced("declare -f configure_runtime_paths")
    assert "celeborn_gate_arch" in result.stdout
    assert '== "$(uname -m)"' not in result.stdout


def test_container_image_archive_name_follows_the_arch() -> None:
    body = COMMON.read_text(encoding="utf-8")
    assert 'archive_name="openEuler-docker.${arch}.tar.xz"' in body
    assert "x86_64:amd64|aarch64:arm64" in body
    # A checksum file next to the staged archive must be enforced, not ignored.
    assert "sha256sum -c" in body


def write_benchmark(directory: Path, metrics: dict) -> None:
    payload = {
        "software": "celeborn",
        "version": "0.5.3",
        "scale_factor": 3.0,
        "statements": 99,
        "results": metrics,
        "parameters": {"scale_factor": 3},
    }
    (directory / "benchmark_celeborn.json").write_text(json.dumps(payload), encoding="utf-8")


def run_finalize(directory: Path, status: str = "passed") -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["python3", str(STANDALONE), "finalize", str(directory),
         "0.5.3", "x86_64", "test-run", status, "passed", ""],
        capture_output=True,
        text=True,
        check=False,
    )


def metric(value: float, unit: str, direction: str, group: str) -> dict:
    return {"value": value, "unit": unit, "direction": direction, "group": group}


def test_standalone_finalize_writes_a_celeborn_report(tmp_path: Path) -> None:
    write_benchmark(
        tmp_path,
        {
            "celeborn.tpcds.suite.elapsed": metric(120.5, "s", "lower_is_better", "suite"),
            "celeborn.tpcds.statement.median.mean": metric(1.2, "s", "lower_is_better", "statements"),
            "celeborn.tpcds.statements.executed": metric(99, "statements", "higher_is_better", "workload"),
            "celeborn.shuffle.bytes.written": metric(1234, "bytes", "lower_is_better", "shuffle"),
        },
    )
    result = run_finalize(tmp_path)
    assert result.returncode == 0, result.stderr
    results = json.loads((tmp_path / "results.json").read_text())
    assert results["software"] == "celeborn"
    assert results["architecture"] == "x86_64"
    assert results["metrics"]["celeborn.tpcds.suite.elapsed"]["value"] == 120.5
    report = (tmp_path / "report.md").read_text()
    assert report.startswith("# Celeborn 0.5.3 独立性能测试报告")
    assert "celeborn.tpcds.suite.elapsed" in report
    assert "Kafka" not in report


def test_standalone_finalize_requires_the_suite_metrics(tmp_path: Path) -> None:
    write_benchmark(
        tmp_path,
        {"celeborn.tpcds.suite.elapsed": metric(120.5, "s", "lower_is_better", "suite")},
    )
    result = run_finalize(tmp_path)
    assert result.returncode != 0
    assert "celeborn.tpcds.statements.executed" in result.stderr


def test_standalone_finalize_keeps_a_failed_run_without_metrics(tmp_path: Path) -> None:
    write_benchmark(tmp_path, {"celeborn.tpcds.suite.elapsed": metric(1.0, "s", "lower_is_better", "suite")})
    result = run_finalize(tmp_path, status="failed")
    assert result.returncode == 0, result.stderr
    results = json.loads((tmp_path / "results.json").read_text())
    assert results["metrics"] == {}


def test_standalone_build_info_names_celeborn(tmp_path: Path) -> None:
    actual = tmp_path / "actual-version.txt"
    actual.write_text("0.5.3\n", encoding="utf-8")
    output = tmp_path / "build_info.json"
    result = subprocess.run(
        ["python3", str(STANDALONE), "build-info", str(output),
         "0.5.3", str(actual), "x86_64", "test-run"],
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 0, result.stderr
    assert json.loads(output.read_text())["software"] == "celeborn"
    actual.write_text("0.5.2\n", encoding="utf-8")
    mismatch = subprocess.run(
        ["python3", str(STANDALONE), "build-info", str(output),
         "0.5.3", str(actual), "x86_64", "test-run"],
        capture_output=True,
        text=True,
        check=False,
    )
    assert mismatch.returncode != 0
    assert "Celeborn version" in mismatch.stderr
