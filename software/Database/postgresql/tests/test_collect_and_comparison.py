"""Validate PostgreSQL pgbench collection, standalone report, and dual-arch matrix comparison."""

from __future__ import annotations

import importlib.util
import json
import os
import subprocess
import sys
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).resolve().parents[4]
CASE_DIR = Path(__file__).resolve().parents[1]
COLLECTOR_PATH = CASE_DIR / "scripts/results/collect_pgbench.py"
RUNTIME_PATH = CASE_DIR / "scripts/results/standalone_runtime.py"

if str(REPO_ROOT / "framework") not in sys.path:
    sys.path.insert(0, str(REPO_ROOT / "framework"))

import build_info  # noqa: E402
import catalog  # noqa: E402
import context as fw_context  # noqa: E402
import generate_comparison  # noqa: E402
import normalize_results  # noqa: E402
import reporting  # noqa: E402


def _load(name: str, path: Path):
    spec = importlib.util.spec_from_file_location(name, path)
    assert spec and spec.loader
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


COLLECTOR = _load("postgresql_collect_pgbench", COLLECTOR_PATH)
STANDALONE = _load("postgresql_standalone_runtime", RUNTIME_PATH)


def sample_pgbench_log(
    scenario: str, clients: int, tps: float, latency: float, stddev: float
) -> str:
    return (
        f"transaction type: builtin: {scenario}\n"
        "scaling factor: 100\n"
        "query mode: simple\n"
        f"number of clients: {clients}\n"
        f"number of threads: {clients}\n"
        "maximum number of tries: 1\n"
        "duration: 60 s\n"
        "number of transactions actually processed: 60000\n"
        "number of failed transactions: 0 (0.000%)\n"
        f"latency average = {latency:.3f} ms\n"
        f"latency stddev = {stddev:.3f} ms\n"
        "initial connection time = 12.345 ms\n"
        f"tps = {tps:.6f} (without initial connection time)\n"
    )


def populate_runs(runs_dir: Path, scale: float = 1.0) -> None:
    runs_dir.mkdir(parents=True, exist_ok=True)
    for scenario in ("read_only", "read_write", "write_only"):
        (runs_dir / f"warmup-{scenario}.log").write_text(
            sample_pgbench_log("select-only", 64, 999.0, 5.0, 1.0), encoding="utf-8"
        )
        for clients in (1, 32, 128, 256):
            tps = (1000.0 + clients * 10.0) * scale
            latency = max(0.5, 400.0 / clients / scale)
            stddev = max(0.1, latency / 4.0)
            (runs_dir / f"run-{scenario}-clients{clients}.log").write_text(
                sample_pgbench_log(scenario, clients, tps, latency, stddev), encoding="utf-8"
            )


def test_collect_all_36_metrics_and_ignore_warmups(tmp_path: Path) -> None:
    runs_dir = tmp_path / "pgbench-runs"
    populate_runs(runs_dir)
    results = COLLECTOR.collect(runs_dir)
    assert len(results) == 36
    sample = results["pgbench read_only --clients=256: TPS"]
    assert sample["scenario"] == "read_only"
    assert sample["threads"] == 256
    assert sample["source_field"] == "TPS"
    assert sample["unit"] == "transactions/s"
    assert sample["direction"] == "higher_is_better"
    latency = results["pgbench read_write --clients=32: latency average"]
    assert latency["unit"] == "ms"
    assert latency["direction"] == "lower_is_better"


def test_collect_rejects_missing_or_fatal_run(tmp_path: Path) -> None:
    runs_dir = tmp_path / "pgbench-runs"
    populate_runs(runs_dir)
    (runs_dir / "run-write_only-clients256.log").unlink()
    with pytest.raises(ValueError, match="missing 1 pgbench runs"):
        COLLECTOR.collect(runs_dir)

    populate_runs(runs_dir)
    target = runs_dir / "run-read_write-clients128.log"
    target.write_text(
        target.read_text(encoding="utf-8") + "pgbench: fatal: client 3 aborted\n",
        encoding="utf-8",
    )
    with pytest.raises(ValueError, match="fatal error"):
        COLLECTOR.collect(runs_dir)

    populate_runs(runs_dir)
    target = runs_dir / "run-read_write-clients128.log"
    target.write_text(
        target.read_text(encoding="utf-8").replace(
            "number of failed transactions: 0 (0.000%)",
            "number of failed transactions: 7 (0.010%)",
        ),
        encoding="utf-8",
    )
    with pytest.raises(ValueError, match="failed transactions"):
        COLLECTOR.collect(runs_dir)


def test_dual_architecture_matrix_normalization_and_comparison(tmp_path: Path) -> None:
    case, errors = catalog.validate_case(CASE_DIR / "case.yaml", REPO_ROOT)
    assert errors == []
    assert case is not None

    normalized_by_arch = {}
    for arch, scale in (("x86_64", 1.0), ("aarch64", 1.15)):
        work_dir = tmp_path / "work" / arch
        out_dir = tmp_path / "out" / arch
        work_dir.mkdir(parents=True)
        out_dir.mkdir(parents=True)
        ctx = fw_context.RunContext(
            root=REPO_ROOT,
            case_path=CASE_DIR / "case.yaml",
            case=case,
            category="Database",
            software="postgresql",
            version="18.7",
            architecture=arch,
            run_id=f"preflight-{arch}",
            work_dir=work_dir,
            output_dir=out_dir,
        )
        (work_dir / "actual-version.txt").write_text("18.7\n", encoding="utf-8")
        build_info.record_build_info(ctx)
        (out_dir / "build_variant.json").write_text(
            json.dumps({"variant": "base", "parameters": {"variant": "base"}}) + "\n",
            encoding="utf-8",
        )
        (out_dir / "pgbench_raw.log").write_text("# raw pgbench log\n", encoding="utf-8")
        runs_dir = out_dir / "pgbench-runs"
        populate_runs(runs_dir, scale=scale)

        env = os.environ.copy()
        env.update({"SOFTWARE_VERSION": "18.7", "EXPECTED_ARCH": arch, "PERF_VARIANT": "base"})
        proc = subprocess.run(
            [sys.executable, str(COLLECTOR_PATH), str(runs_dir), str(out_dir / "results.json")],
            env=env,
            capture_output=True,
            text=True,
            check=False,
        )
        assert proc.returncode == 0, proc.stderr
        normalized = normalize_results.normalize(ctx, command_status="passed")
        assert normalized["status"] == "passed"
        assert len(normalized["metrics"]) == 36
        normalized_by_arch[arch] = normalized

    compared = generate_comparison.compare_pair(
        normalized_by_arch["x86_64"], normalized_by_arch["aarch64"]
    )
    assert compared["software"] == "postgresql"
    assert compared["version"] == "18.7"
    assert len(compared["metrics"]) == 36
    tps = compared["metrics"]["pgbench read_only --clients=256: TPS"]
    assert tps["relative_performance"] == 1.15
    assert tps["matrix"]["group"] == "read_only"
    assert tps["matrix"]["row"] == 256
    assert tps["matrix"]["column"] == "TPS"

    summary = generate_comparison.build_summary(list(normalized_by_arch.values()), [compared])
    md = reporting.render_summary(summary, [compared])
    assert "postgresql" in md
    assert "read_only" in md
    assert "latency average" in md

    rc = STANDALONE.finalize(
        tmp_path / "out" / "x86_64", "18.7", "x86_64", "standalone-1", "passed", "passed", ""
    )
    assert rc == 0
    payload = json.loads((tmp_path / "out" / "x86_64" / "results.json").read_text())
    assert len(payload["metrics"]) == 36
    assert payload["software"] == "postgresql"
