#!/usr/bin/env python3
"""Validate the Milvus benchmark result contract and render a summary.

The case measures two indexes (default: HNSW and SCANN) in a single run, so the
contract covers ``len(index_types) * len(threads)`` groups; each group must
carry exactly the four metrics qps / recall@10 / latency_p50_ms /
latency_p99_ms for that (index, parallelism) pair.
"""

from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path

REQUIRED_SAMPLE_FIELDS = ("queries", "elapsed_s", "qps", "recall_at_10",
                          "latency_p50_ms", "latency_p99_ms")
REQUIRED_METRICS = ("qps", "recall_at_10", "latency_p50_ms", "latency_p99_ms")


class ValidationError(Exception):
    pass


def fail(message: str) -> None:
    raise ValidationError(message)


def validate_index(index: dict, expected_threads: list[int], expected_reps: int,
                   recall_target: float, lines: list[str]) -> None:
    index_type = index.get("index_type")
    if not index_type:
        fail("an index section is missing index_type")
    scenarios = index.get("scenarios")
    if not isinstance(scenarios, list) or not scenarios:
        fail(f"index {index_type} has no scenarios")
    threads = [int(scenario["threads"]) for scenario in scenarios]
    if sorted(threads) != sorted(expected_threads):
        fail(f"index {index_type} thread counts {threads} do not match "
             f"{expected_threads}")
    lines.append(f"index_type={index_type} "
                 f"index_params={json.dumps(index.get('index_params'), sort_keys=True)} "
                 f"search_params={json.dumps(index.get('search_params'), sort_keys=True)}")
    lines.append(f"{'threads':>8} {'qps':>14} {'recall@10':>10} "
                 f"{'p50_ms':>10} {'p99_ms':>10}")
    for scenario in scenarios:
        samples = scenario.get("samples")
        if not isinstance(samples, list) or len(samples) != expected_reps:
            fail(f"index {index_type} threads={scenario.get('threads')} has "
                 f"{0 if not isinstance(samples, list) else len(samples)} samples, "
                 f"expected {expected_reps}")
        for sample in samples:
            for field in REQUIRED_SAMPLE_FIELDS:
                value = sample.get(field)
                if not isinstance(value, (int, float)) or isinstance(value, bool):
                    fail(f"index {index_type} threads={scenario['threads']} "
                         f"sample field {field} is not numeric")
                if not math.isfinite(float(value)):
                    fail(f"index {index_type} threads={scenario['threads']} "
                         f"sample field {field} is not finite")
            if float(sample["qps"]) <= 0:
                fail(f"index {index_type} threads={scenario['threads']} has a "
                     f"non-positive qps sample")
        median_recall = float(scenario["median_recall_at_10"])
        if median_recall < recall_target:
            fail(f"index {index_type} threads={scenario['threads']} median "
                 f"recall@10 {median_recall:.4f} is below the {recall_target} target")
        lines.append(f"{int(scenario['threads']):>8} "
                     f"{float(scenario['median_qps']):>14.1f} "
                     f"{median_recall:>10.4f} "
                     f"{float(scenario['median_latency_p50_ms']):>10.3f} "
                     f"{float(scenario['median_latency_p99_ms']):>10.3f}")


def validate(payload: dict, expected_threads: list[int], expected_indexes: list[str],
             expected_reps: int, recall_target: float) -> list[str]:
    lines: list[str] = []
    if payload.get("warmup_rounds", 0) < 1:
        fail("at least one warm-up round is required")
    if payload.get("measured_rounds") != expected_reps:
        fail(f"measured rounds {payload.get('measured_rounds')} != {expected_reps}")

    indexes = payload.get("indexes")
    if not isinstance(indexes, list) or not indexes:
        fail("result has no index sections")
    measured_types = [index.get("index_type") for index in indexes]
    if sorted(measured_types) != sorted(expected_indexes):
        fail(f"measured indexes {measured_types} do not match {expected_indexes}")
    lines.append(f"dataset={payload.get('dataset')} "
                 f"base={payload.get('base_vectors')} "
                 f"queries={payload.get('query_vectors')} "
                 f"reps={expected_reps}")
    for index in indexes:
        validate_index(index, expected_threads, expected_reps, recall_target, lines)
        lines.append("")

    results = payload.get("results")
    if not isinstance(results, dict) or not results:
        fail("result has no flattened metrics")
    expected_groups = {f"{index_type} threads={thread}"
                       for index_type in expected_indexes
                       for thread in expected_threads}
    groups: dict[str, set[str]] = {}
    for name, item in results.items():
        if not isinstance(item, dict):
            fail(f"metric {name} is not an object")
        group = item.get("group")
        groups.setdefault(group, set()).add(name)
        for field in ("value", "unit", "direction"):
            if field not in item:
                fail(f"metric {name} is missing {field}")
    if set(groups) != expected_groups:
        fail(f"flattened metrics cover {len(groups)} groups "
             f"{sorted(groups)}, expected {len(expected_groups)} groups")
    for index_type in expected_indexes:
        prefix = index_type.lower()
        for thread in expected_threads:
            group = f"{index_type} threads={thread}"
            names = groups[group]
            for metric in REQUIRED_METRICS:
                if not any(name.startswith(f"{metric}_{prefix}_") for name in names):
                    fail(f"group {group} is missing metric {metric}")
    expected_metrics = len(expected_indexes) * len(expected_threads) * len(REQUIRED_METRICS)
    if len(results) != expected_metrics:
        fail(f"flattened metrics count {len(results)} != {expected_metrics}")
    lines.append(f"validated: {len(results)} metrics, "
                 f"{len(groups)} groups, recall target met for every "
                 f"index and thread scenario")
    return lines


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True)
    parser.add_argument("--expected-threads", default="1,16,64,128")
    parser.add_argument("--expected-indexes", default="HNSW,SCANN")
    parser.add_argument("--expected-reps", type=int, default=5)
    parser.add_argument("--recall-target", type=float, default=0.95)
    parser.add_argument("--summary")
    args = parser.parse_args()

    path = Path(args.input)
    if not path.is_file():
        print(f"ERROR: benchmark result is missing: {path}", file=sys.stderr)
        return 60
    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
        expected_threads = [int(value) for value in args.expected_threads.split(",") if value]
        expected_indexes = [value for value in args.expected_indexes.split(",") if value]
        lines = validate(payload, expected_threads, expected_indexes,
                         args.expected_reps, args.recall_target)
    except ValidationError as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 60
    except json.JSONDecodeError as error:
        print(f"ERROR: benchmark result is not valid JSON: {error}", file=sys.stderr)
        return 60

    text = "\n".join(lines) + "\n"
    print(text, end="")
    if args.summary:
        Path(args.summary).write_text(text, encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
