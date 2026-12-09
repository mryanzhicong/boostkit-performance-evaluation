"""Unit tests for the Milvus benchmark result validator (two indexes per run)."""

from __future__ import annotations

import importlib.util
import json
import sys
from pathlib import Path

import pytest

CASE_ROOT = Path(__file__).resolve().parents[1]
MODULE_PATH = CASE_ROOT / "scripts" / "results" / "parse_benchmark.py"
INDEXES = ("HNSW", "SCANN")


def load_module():
    spec = importlib.util.spec_from_file_location("milvus_parse_benchmark", MODULE_PATH)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def make_payload(threads=(1, 16, 64, 128), reps=2, recall=0.98, indexes=INDEXES):
    sections = []
    results = {}
    for index_type in indexes:
        scenarios = []
        for thread in threads:
            samples = [
                {
                    "queries": 1200,
                    "elapsed_s": 3.0,
                    "qps": 400.0 + thread,
                    "recall_at_10": recall,
                    "latency_p50_ms": 2.5,
                    "latency_p99_ms": 9.0,
                }
                for _ in range(reps)
            ]
            scenarios.append({
                "index_type": index_type,
                "threads": thread,
                "samples": samples,
                "median_qps": 400.0 + thread,
                "median_recall_at_10": recall,
                "median_latency_p50_ms": 2.5,
                "median_latency_p99_ms": 9.0,
            })
            group = f"{index_type} threads={thread}"
            prefix = index_type.lower()
            results[f"qps_{prefix}_threads_{thread}"] = {
                "value": 400.0 + thread, "unit": "queries/s",
                "direction": "higher_is_better", "group": group}
            results[f"recall_at_10_{prefix}_threads_{thread}"] = {
                "value": recall, "unit": "ratio",
                "direction": "higher_is_better", "group": group}
            results[f"latency_p50_ms_{prefix}_threads_{thread}"] = {
                "value": 2.5, "unit": "ms",
                "direction": "lower_is_better", "group": group}
            results[f"latency_p99_ms_{prefix}_threads_{thread}"] = {
                "value": 9.0, "unit": "ms",
                "direction": "lower_is_better", "group": group}
        sections.append({
            "index_type": index_type,
            "index_params": {"M": 16} if index_type == "HNSW" else {"nlist": 1024},
            "search_params": {"ef": 128} if index_type == "HNSW" else {"nprobe": 64},
            "scenarios": scenarios,
        })
    return {
        "software": "milvus",
        "version": "2.5.4",
        "architecture": "aarch64",
        "index_types": list(indexes),
        "dataset": "sift-128-euclidean.hdf5",
        "warmup_rounds": 1,
        "measured_rounds": reps,
        "indexes": sections,
        "results": results,
    }


def test_valid_payload_passes():
    module = load_module()
    lines = module.validate(make_payload(), [1, 16, 64, 128], list(INDEXES), 2, 0.95)
    joined = "\n".join(lines)
    assert "validated" in joined
    assert "32 metrics" in joined


def test_recall_below_target_fails():
    module = load_module()
    with pytest.raises(module.ValidationError, match="below"):
        module.validate(make_payload(recall=0.93), [1, 16, 64, 128], list(INDEXES), 2, 0.95)


def test_missing_index_section_fails():
    module = load_module()
    payload = make_payload()
    payload["indexes"] = payload["indexes"][:1]
    with pytest.raises(module.ValidationError, match="measured indexes"):
        module.validate(payload, [1, 16, 64, 128], list(INDEXES), 2, 0.95)


def test_missing_samples_fail():
    module = load_module()
    payload = make_payload()
    payload["indexes"][1]["scenarios"][1]["samples"] = \
        payload["indexes"][1]["scenarios"][1]["samples"][:1]
    with pytest.raises(module.ValidationError, match="samples"):
        module.validate(payload, [1, 16, 64, 128], list(INDEXES), 2, 0.95)


def test_thread_mismatch_fails():
    module = load_module()
    with pytest.raises(module.ValidationError, match="thread counts"):
        module.validate(make_payload(threads=(1, 16, 64)), [1, 16, 64, 128],
                        list(INDEXES), 2, 0.95)


def test_non_finite_sample_fails():
    module = load_module()
    payload = make_payload()
    payload["indexes"][0]["scenarios"][0]["samples"][0]["qps"] = float("nan")
    with pytest.raises(module.ValidationError, match="finite"):
        module.validate(payload, [1, 16, 64, 128], list(INDEXES), 2, 0.95)


def test_missing_group_fails():
    module = load_module()
    payload = make_payload()
    for name in list(payload["results"]):
        if name.endswith("_scann_threads_64"):
            payload["results"].pop(name)
    with pytest.raises(module.ValidationError, match="groups"):
        module.validate(payload, [1, 16, 64, 128], list(INDEXES), 2, 0.95)


def test_missing_metric_for_group_fails():
    module = load_module()
    payload = make_payload()
    payload["results"].pop("recall_at_10_hnsw_threads_64")
    with pytest.raises(module.ValidationError, match="missing metric"):
        module.validate(payload, [1, 16, 64, 128], list(INDEXES), 2, 0.95)


def test_extra_group_fails():
    module = load_module()
    payload = make_payload()
    payload["results"]["qps_hnsw_threads_512"] = {
        "value": 1.0, "unit": "queries/s",
        "direction": "higher_is_better", "group": "HNSW threads=512"}
    with pytest.raises(module.ValidationError, match="groups"):
        module.validate(payload, [1, 16, 64, 128], list(INDEXES), 2, 0.95)


def test_cli_writes_summary(tmp_path):
    module = load_module()
    payload = make_payload()
    input_path = tmp_path / "benchmark_milvus.json"
    input_path.write_text(json.dumps(payload), encoding="utf-8")
    summary_path = tmp_path / "summary.txt"
    argv = [
        "parse_benchmark.py",
        "--input", str(input_path),
        "--expected-threads", "1,16,64,128",
        "--expected-indexes", "HNSW,SCANN",
        "--expected-reps", "2",
        "--recall-target", "0.95",
        "--summary", str(summary_path),
    ]
    original = sys.argv
    sys.argv = argv
    try:
        assert module.main() == 0
    finally:
        sys.argv = original
    text = summary_path.read_text(encoding="utf-8")
    assert "recall@10" in text
    assert "index_type=HNSW" in text and "index_type=SCANN" in text
