#!/usr/bin/env python3
"""Preflight gate, proxy plumbing and standalone-report contract for the Iceberg case."""

from __future__ import annotations

import importlib.util
import json
import os
import sys
from pathlib import Path

import pytest

CASE_DIR = Path(__file__).resolve().parents[1]
ASSETS = CASE_DIR / "scripts" / "assets.py"
STANDALONE = CASE_DIR / "scripts" / "results" / "standalone_runtime.py"


def load_assets():
    spec = importlib.util.spec_from_file_location("iceberg_assets_platform", ASSETS)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_requirements_are_declared_for_both_architectures():
    assets = load_assets()
    assert set(assets.ARCH_REQUIREMENTS) == {"aarch64", "x86_64"}
    for values in assets.ARCH_REQUIREMENTS.values():
        assert set(values) == {"cpus", "memory_bytes", "disk_bytes"}


def test_requirement_override_comes_from_the_environment(monkeypatch):
    assets = load_assets()
    monkeypatch.setenv("PERF_REQUIRED_CPUS", "8")
    assert assets.required("x86_64", "cpus", "PERF_REQUIRED_CPUS") == 8
    monkeypatch.delenv("PERF_REQUIRED_CPUS")
    assert assets.required("x86_64", "cpus", "PERF_REQUIRED_CPUS") == assets.ARCH_REQUIREMENTS["x86_64"]["cpus"]


def test_proxy_environment_mirrors_the_shell_helper(monkeypatch):
    assets = load_assets()
    monkeypatch.delenv("PERF_PROXY", raising=False)
    assert assets.curl_environment() == {}
    monkeypatch.setenv("PERF_PROXY", "http://proxy.example:3128")
    env = assets.curl_environment()
    assert env["http_proxy"] == env["https_proxy"] == "http://proxy.example:3128"
    assert "no_proxy" in env


@pytest.mark.skipif(not sys.platform.startswith("linux"), reason="reads /proc/meminfo")
def test_preflight_rejects_a_shortfall_and_records_the_contract(tmp_path, monkeypatch):
    assets = load_assets()
    monkeypatch.setenv("PERF_REQUIRED_CPUS", "100000")
    with pytest.raises(RuntimeError, match="Insufficient resources"):
        assets.preflight(tmp_path, tmp_path)
    info = json.loads((tmp_path / "preflight.json").read_text())
    assert info["executor_memory"] == "23g"
    assert info["required_cpus"] == 100000
    assert info["disk_partition"] == str(tmp_path)
    monkeypatch.setenv("PERF_REQUIRED_CPUS", "1")
    monkeypatch.setenv("PERF_REQUIRED_MEMORY_GIB", "1")
    monkeypatch.setenv("PERF_REQUIRED_DISK_GB", "1")
    assets.preflight(tmp_path, tmp_path)
    assert json.loads((tmp_path / "preflight.json").read_text())["required_memory_bytes"] == 1024**3


def write_benchmark(directory: Path, count: int = 103) -> None:
    metrics = {
        f"q{index}/query_time": {"value": float(index), "unit": "s",
                                 "direction": "lower_is_better", "group": f"q{index}"}
        for index in range(1, count + 1)
    }
    (directory / "benchmark_iceberg.json").write_text(
        json.dumps({"results": metrics, "parameters": {"scale_factor": 100}}), encoding="utf-8")


def finalize(directory: Path, stage: str = "passed") -> "os.CompletedProcess[str]":
    import subprocess
    return subprocess.run(
        ["python3", str(STANDALONE), str(directory), "1.5.0", "x86_64", "run-1",
         stage, "passed", ""],
        capture_output=True, text=True, check=False)


def test_standalone_finalize_writes_an_iceberg_report(tmp_path):
    write_benchmark(tmp_path)
    result = finalize(tmp_path)
    assert result.returncode == 0, result.stderr
    payload = json.loads((tmp_path / "results.json").read_text())
    assert payload["software"] == "iceberg"
    assert payload["architecture"] == "x86_64"
    assert len(payload["metrics"]) == 103
    report = (tmp_path / "report.md").read_text()
    assert report.startswith("# Iceberg 1.5.0 TPC-DS SF100 独立测试报告")
    assert "q1/query_time" in report


def test_standalone_finalize_needs_the_full_query_set(tmp_path):
    write_benchmark(tmp_path, count=102)
    result = finalize(tmp_path)
    assert result.returncode == 60
    payload = json.loads((tmp_path / "results.json").read_text())
    assert payload["status"] == "failed" and payload["metrics"] == {}
