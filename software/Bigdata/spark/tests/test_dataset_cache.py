"""Tests for the reusable TPC-DS dataset cache."""
from __future__ import annotations

import json
import sys
from pathlib import Path
from types import SimpleNamespace

SCRIPTS = Path(__file__).resolve().parents[1] / "scripts"
sys.path.insert(0, str(SCRIPTS))
from runtime import TPCDS_TABLES, Runtime, align_tpcds_database


def fake_runtime(tmp_path, monkeypatch, cache):
    runtime = Runtime.__new__(Runtime)
    runtime.results = tmp_path / "results"
    runtime.results.mkdir()
    runtime.extension = SimpleNamespace(scale=100, source_db="tpcds_bin_partitioned_decimal_orc_100")
    runtime.calls = []
    runtime.run = lambda args, log, **kw: runtime.calls.append((list(args), log)) or ""
    if cache is None:
        monkeypatch.delenv("PERF_TPCDS_CACHE", raising=False)
    else:
        monkeypatch.setenv("PERF_TPCDS_CACHE", str(cache))
    return runtime


def build_cache(tmp_path, tables=TPCDS_TABLES):
    root = tmp_path / "cache" / "sf100"
    orc = root / "orc"
    tables_data = {}
    for table in tables:
        (orc / table).mkdir(parents=True)
        (orc / table / "part-00000.orc").write_bytes(b"orc")
        tables_data[table] = {"columns": "  id bigint\n, name string", "rows": 1, "files": 1}
    (root / "manifest.json").write_text(json.dumps({"scale": 100, "orc": str(orc), "tables": tables_data}))
    return tmp_path / "cache"


def test_missing_cache_falls_back(tmp_path, monkeypatch):
    runtime = fake_runtime(tmp_path, monkeypatch, None)
    assert runtime.cached_dataset() is None


def test_incomplete_cache_is_ignored(tmp_path, monkeypatch):
    runtime = fake_runtime(tmp_path, monkeypatch, build_cache(tmp_path, {"store_sales"}))
    assert runtime.cached_dataset() is None


def test_valid_cache_returns_manifest(tmp_path, monkeypatch):
    runtime = fake_runtime(tmp_path, monkeypatch, build_cache(tmp_path))
    data = runtime.cached_dataset()
    assert data is not None and data["scale"] == 100
    assert set(data["tables"]) == set(TPCDS_TABLES)


def test_install_creates_external_orc_tables(tmp_path, monkeypatch):
    runtime = fake_runtime(tmp_path, monkeypatch, build_cache(tmp_path))
    data = runtime.cached_dataset()
    runtime.install_cached_dataset(data)
    (args, log), = runtime.calls
    assert args[0] == "hive" and log == "dataset-install.log"
    script = args[2]
    assert "create database if not exists tpcds_bin_partitioned_decimal_orc_100;" in script
    for table in TPCDS_TABLES:
        assert f"create external table if not exists tpcds_bin_partitioned_decimal_orc_100.{table}(" in script
        assert f" location 'file://{data['orc']}/{table}';" in script


def test_align_tpcds_database_rewrites_pinned_script(tmp_path):
    script = tmp_path / "tpcds-setup.sh"
    script.write_text("#!/bin/bash\nDATABASE=tpcds_bin_partitioned_varchar_${FORMAT}_${SCALE}\n")
    assert align_tpcds_database(script, "tpcds_bin_partitioned_decimal_orc_100")
    assert "DATABASE=tpcds_bin_partitioned_decimal_${FORMAT}_${SCALE}" in script.read_text()
    assert not align_tpcds_database(script, "tpcds_bin_partitioned_decimal_orc_100")
