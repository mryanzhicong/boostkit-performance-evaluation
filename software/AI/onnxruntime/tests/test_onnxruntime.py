"""Unit tests for the onnxruntime case: parser strictness and container wiring.

The tests never need Docker or the ONNX models: they exercise the pure functions
the measurement depends on (raw-result validation, metric naming) and grep the
shell sources for the container contract (name pattern, run-id label, cpuset
pinning) that the generated container block must keep.
"""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

import pytest

CASE_DIR = Path(__file__).resolve().parents[1]
SCRIPTS = CASE_DIR / "scripts"
sys.path.insert(0, str(SCRIPTS / "results"))
sys.path.insert(0, str(SCRIPTS / "bench"))

import parse_benchmark  # noqa: E402


def raw_payload(reps: int = 3, **overrides) -> dict:
    payload = {
        "schema": 1,
        "software": "onnxruntime",
        "version": "1.26.0",
        "architecture": "aarch64",
        "cpu_list": "0-15,48-63",
        "cores": 16,
        "threads": 32,
        "params": {
            "models": ["bst_mmoe", "wd_dcn"],
            "batch_sizes": [32, 64, 128],
            "inferences_per_sample": 1000,
            "chunk": 50,
            "seed": 42,
            "intra_threads": 32,
            "inter_threads": 16,
            "reps": reps,
            "warmups": 1,
        },
        "started_at": "2026-12-13T00:00:00Z",
        "finished_at": "2026-12-13T01:00:00Z",
        "duration_s": 3600.0,
        "scenarios": [],
    }
    for model in ("bst_mmoe", "wd_dcn"):
        for batch in (32, 64, 128):
            samples = [10.0 + index for index in range(reps)]
            payload["scenarios"].append({
                "model": model,
                "batch_size": batch,
                "slug": f"{model}-bs{batch}",
                "samples": samples,
                "median_ms": sorted(samples)[len(samples) // 2],
            })
    payload.update(overrides)
    return payload


def test_accepts_a_complete_matrix():
    raw = raw_payload()
    parse_benchmark.validate(raw, reps=3, version="1.26.0")
    results = parse_benchmark.build_results(raw)
    assert results["summary"]["metric_count"] == 6
    assert results["summary"]["total_samples"] == 18
    # The framework reads `results` as an object keyed by metric name.
    assert isinstance(results["results"], dict)
    assert sorted(results["results"]) == [
        "bst_mmoe/bs128", "bst_mmoe/bs32", "bst_mmoe/bs64",
        "wd_dcn/bs128", "wd_dcn/bs32", "wd_dcn/bs64",
    ]
    first = results["results"]["bst_mmoe/bs32"]
    assert first["unit"] == "ms"
    assert first["direction"] == "lower_is_better"
    assert first["group"] == "bst_mmoe"
    assert first["subgroup"] == "batch 32"
    assert first["value"] == pytest.approx(11.0)
    assert len(first["samples"]) == 3


def test_rejects_a_missing_sample():
    raw = raw_payload()
    raw["scenarios"][0]["samples"] = raw["scenarios"][0]["samples"][:-1]
    with pytest.raises(SystemExit, match="samples, expected"):
        parse_benchmark.validate(raw, reps=3, version="1.26.0")


def test_rejects_a_missing_scenario():
    raw = raw_payload()
    raw["scenarios"] = raw["scenarios"][:-1]
    with pytest.raises(SystemExit, match="scenarios missing"):
        parse_benchmark.validate(raw, reps=3, version="1.26.0")


def test_rejects_a_tampered_median():
    raw = raw_payload()
    raw["scenarios"][0]["median_ms"] = 999.0
    with pytest.raises(SystemExit, match="recomputed"):
        parse_benchmark.validate(raw, reps=3, version="1.26.0")


def test_rejects_zero_latency_and_wrong_inference_count():
    raw = raw_payload()
    raw["scenarios"][1]["samples"][0] = 0.0
    with pytest.raises(SystemExit, match="plausible latency"):
        parse_benchmark.validate(raw, reps=3, version="1.26.0")

    raw = raw_payload()
    raw["params"]["inferences_per_sample"] = 100
    with pytest.raises(SystemExit, match="inferences"):
        parse_benchmark.validate(raw, reps=3, version="1.26.0")


def test_rejects_a_version_drift_and_a_missing_cpu_slice():
    raw = raw_payload()
    with pytest.raises(SystemExit, match="version"):
        parse_benchmark.validate(raw, reps=3, version="1.27.0")

    raw = raw_payload()
    raw["cpu_list"] = ""
    with pytest.raises(SystemExit, match="CPU slice"):
        parse_benchmark.validate(raw, reps=3, version="1.26.0")


def test_parser_cli_writes_results(tmp_path):
    raw_path = tmp_path / "raw.json"
    out_path = tmp_path / "results.json"
    raw_path.write_text(json.dumps(raw_payload()), encoding="utf-8")
    completed = subprocess.run(
        [sys.executable, str(SCRIPTS / "results" / "parse_benchmark.py"),
         str(raw_path), str(out_path), "--reps", "3", "--version", "1.26.0"],
        capture_output=True, text=True,
    )
    assert completed.returncode == 0, completed.stderr
    payload = json.loads(out_path.read_text(encoding="utf-8"))
    assert payload["statistic"] == "median"
    assert payload["summary"]["metric_count"] == 6


def test_cpu_selection_compresses_ranges():
    import cpu_selection

    assert cpu_selection.compress([0, 1, 2, 3, 48, 49]) == "0-3,48-49"
    assert cpu_selection.compress([7]) == "7"
    assert cpu_selection.parse_cpu_list("0-3,48-49") == [0, 1, 2, 3, 48, 49]
    selection = cpu_selection.select_slice(16)
    # The slice is capped by whatever the current affinity mask exposes, so the
    # assertion is a bound, not the runner's literal core count.
    assert 1 <= selection["cores"] <= 16
    assert selection["threads"] == len(selection["cpus"])
    assert selection["threads"] >= selection["cores"]
    assert selection["cpu_list"]
    assert selection["threads_per_core"] >= 1


def test_common_sh_declares_the_pinned_measurement_shape():
    common = (SCRIPTS / "common.sh").read_text(encoding="utf-8")
    assert 'ONNX_ORT_VERSION="1.26.0"' in common
    assert 'ONNX_NUMPY_VERSION="2.4.6"' in common
    assert "ONNX_CORES=16" in common
    assert "ONNX_INFERENCES=1000" in common
    assert "ONNX_BATCH_SIZES=(32 64 128)" in common
    assert "ONNX_MODELS=(bst_mmoe wd_dcn)" in common
    assert "--cpuset-cpus=" in common
    assert "container-runtime:begin" in common
    assert "container-runtime:end" in common


def test_generated_container_block_keeps_the_contract():
    common = (SCRIPTS / "common.sh").read_text(encoding="utf-8")
    begin = common.find("container-runtime:begin")
    end = common.find("container-runtime:end")
    block = common[begin:end]
    if "--detach" not in block:
        pytest.skip("container block not generated yet; run adaptation/scripts/add-container-block.py")
    assert '--label "boostkit.onnxruntime.run-id=${PERF_RUN_ID}"' in block
    assert "boostkit-onnxruntime-" in block
    assert "--network=host" in block
    assert "ONNXRUNTIME_CONTAINER_EXTRA_ARGS" in block


def test_optimized_variant_fails_instead_of_reusing_base():
    optimized = (SCRIPTS / "builders" / "optimized.sh").read_text(encoding="utf-8")
    assert "return 30" in optimized
    assert "not implemented" in optimized
