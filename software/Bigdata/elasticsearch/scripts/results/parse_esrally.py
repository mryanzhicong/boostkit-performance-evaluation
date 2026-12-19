#!/usr/bin/env python3
"""Parse ESRally race.json outputs for Elasticsearch 7.10.2 into framework metrics.

Strict validation contract (aligned with the Elasticsearch ESRally test guide):
- Every round's race.json must exist and match the expected track and challenge.
- Every operation recorded in results.op_metrics must have error_rate == 0.
- The geonames/append-no-conflicts formal matrix must include index-append,
  force-merge, and all 25 query/stats tasks. Query/stats metrics require finite
  positive throughput and latency (mean, P50, P90, P99) values.
- When Rally omits force-merge from race.json, use its task duration in rally.log.
- The post-race Elasticsearch _count check must match the expected document count.
- Multi-round runs aggregate each metric by median across rounds.
"""

from __future__ import annotations

import argparse
import json
import math
import re
import statistics
import sys
from pathlib import Path
from typing import Any


GEONAMES_QUERY_GROUPS: tuple[tuple[str, str], ...] = (
    # cluster_stats
    ("index-stats", "cluster_stats"),
    ("node-stats", "cluster_stats"),
    # search_query
    ("default", "search_query"),
    ("term", "search_query"),
    ("phrase", "search_query"),
    ("scroll", "search_query"),
    # search_agg
    ("country_agg_uncached", "search_agg"),
    ("country_agg_cached", "search_agg"),
    ("large_terms", "search_agg"),
    ("large_filtered_terms", "search_agg"),
    ("large_prohibited_terms", "search_agg"),
    # search_script
    ("expression", "search_script"),
    ("painless_static", "search_script"),
    ("painless_dynamic", "search_script"),
    ("decay_geo_gauss_function_score", "search_script"),
    ("decay_geo_gauss_script_score", "search_script"),
    ("field_value_function_score", "search_script"),
    ("field_value_script_score", "search_script"),
    # search_sort
    ("desc_sort_population", "search_sort"),
    ("asc_sort_population", "search_sort"),
    ("asc_sort_with_after_population", "search_sort"),
    ("desc_sort_geonameid", "search_sort"),
    ("desc_sort_with_after_geonameid", "search_sort"),
    ("asc_sort_geonameid", "search_sort"),
    ("asc_sort_with_after_geonameid", "search_sort"),
)


class ParseError(RuntimeError):
    pass


def load_json(path: Path, label: str) -> dict[str, Any]:
    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise ParseError(f"cannot read {label} ({path}): {exc}") from exc
    if not isinstance(payload, dict):
        raise ParseError(f"{label} ({path}) must be a JSON object")
    return payload


def positive_float(value: Any, label: str) -> float:
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise ParseError(f"{label} must be a number, got {value!r}")
    number = float(value)
    if not math.isfinite(number) or number <= 0:
        raise ParseError(f"{label} must be finite and > 0, got {number}")
    return number


def non_negative_float(value: Any, label: str) -> float:
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise ParseError(f"{label} must be a number, got {value!r}")
    number = float(value)
    if not math.isfinite(number) or number < 0:
        raise ParseError(f"{label} must be finite and >= 0, got {number}")
    return number


def read_doc_count(path: Path) -> int:
    payload = load_json(path, "index count")
    count = payload.get("count")
    if isinstance(count, bool) or not isinstance(count, int) or count < 0:
        raise ParseError(f"invalid document count in {path}: {count!r}")
    return count


def extract_latency_value(latency: dict[str, Any], key: str, label: str, *, fallback_key: str | None = None) -> float:
    if key in latency and latency[key] is not None:
        return positive_float(latency[key], f"{label}.{key}")
    if fallback_key and fallback_key in latency and latency[fallback_key] is not None:
        return positive_float(latency[fallback_key], f"{label}.{fallback_key}")
    raise ParseError(f"missing {label}.{key}")


def read_force_merge_duration(log_path: Path) -> float:
    try:
        durations = re.findall(
            r"esrally\.driver\.driver INFO Worker\[\d+\] finished executing tasks "
            r"\['force-merge'\] in (\d+(?:\.\d+)?) seconds\s*$",
            log_path.read_text(encoding="utf-8"),
            re.MULTILINE,
        )
    except (OSError, UnicodeError) as exc:
        raise ParseError(f"cannot read ESRally detail log ({log_path}): {exc}") from exc
    if len(durations) != 1:
        raise ParseError(f"{log_path}: expected one force-merge completion, found {len(durations)}")
    return positive_float(float(durations[0]), "force-merge elapsed seconds")


def parse_single_round(
    race_path: Path,
    count_path: Path,
    *,
    expected_track: str,
    expected_challenge: str,
    expected_docs: int,
    uncompressed_bytes: int,
    test_mode: bool,
    rally_log_path: Path | None = None,
) -> tuple[dict[str, dict[str, Any]], dict[str, Any]]:
    race = load_json(race_path, "race.json")
    doc_count = read_doc_count(count_path)

    track = race.get("track")
    challenge = race.get("challenge")
    if track != expected_track:
        raise ParseError(f"{race_path}: track is {track!r}, expected {expected_track!r}")
    if challenge != expected_challenge:
        raise ParseError(f"{race_path}: challenge is {challenge!r}, expected {expected_challenge!r}")

    if test_mode:
        if doc_count <= 0:
            raise ParseError(f"{count_path}: test-mode document count must be > 0, got {doc_count}")
        effective_docs = doc_count
        effective_bytes = uncompressed_bytes * (doc_count / expected_docs)
    else:
        if doc_count != expected_docs:
            raise ParseError(f"{count_path}: index holds {doc_count} documents, expected {expected_docs}")
        effective_docs = expected_docs
        effective_bytes = float(uncompressed_bytes)

    results_block = race.get("results")
    if not isinstance(results_block, dict):
        raise ParseError(f"{race_path}: missing 'results' object")
    op_metrics = results_block.get("op_metrics")
    if not isinstance(op_metrics, list) or not op_metrics:
        raise ParseError(f"{race_path}: missing or empty 'results.op_metrics'")

    by_task: dict[str, dict[str, Any]] = {}
    for entry in op_metrics:
        if not isinstance(entry, dict):
            raise ParseError(f"{race_path}: invalid op_metrics item {entry!r}")
        task_name = entry.get("task") or entry.get("operation")
        if not isinstance(task_name, str) or not task_name:
            raise ParseError(f"{race_path}: op_metrics entry missing task name")
        if task_name in by_task:
            raise ParseError(f"{race_path}: duplicate op_metrics entry for task {task_name!r}")
        err_rate = non_negative_float(entry.get("error_rate", 0.0), f"{task_name}.error_rate")
        if err_rate > 0.0:
            raise ParseError(f"{race_path}: task {task_name!r} reported non-zero error_rate={err_rate}")
        by_task[task_name] = entry

    round_metrics: dict[str, dict[str, Any]] = {}

    # 1. Write metrics: index-append & force-merge
    if "index-append" not in by_task:
        raise ParseError(f"{race_path}: missing required write task 'index-append'")
    index_op = by_task["index-append"]
    index_duration_ms = positive_float(index_op.get("duration"), "index-append.duration")
    index_duration_s = index_duration_ms / 1000.0
    write_docs_per_sec = effective_docs / index_duration_s
    write_mb_per_sec = (effective_bytes / (1024.0 * 1024.0)) / index_duration_s

    round_metrics["write/index_append_docs_per_sec"] = {
        "value": write_docs_per_sec,
        "unit": "docs/s",
        "direction": "higher_is_better",
        "group": "write",
    }
    round_metrics["write/index_append_mb_per_sec"] = {
        "value": write_mb_per_sec,
        "unit": "MB/s",
        "direction": "higher_is_better",
        "group": "write",
    }
    round_metrics["write/index_append_duration_s"] = {
        "value": index_duration_s,
        "unit": "s",
        "direction": "lower_is_better",
        "group": "write",
    }

    if "force-merge" in by_task:
        merge_duration_s = positive_float(by_task["force-merge"].get("duration"), "force-merge.duration") / 1000.0
    elif rally_log_path is not None:
        merge_duration_s = read_force_merge_duration(rally_log_path)
    else:
        raise ParseError(f"{race_path}: missing required task 'force-merge'")
    round_metrics["write/force_merge_duration_s"] = {
        "value": merge_duration_s,
        "unit": "s",
        "direction": "lower_is_better",
        "group": "write",
    }

    # 2. Query / stats metrics: all 25 tasks in geonames append-no-conflicts
    if expected_track == "geonames" and expected_challenge == "append-no-conflicts":
        expected_queries = GEONAMES_QUERY_GROUPS
    else:
        raise ParseError(
            f"unsupported track/challenge combination: {expected_track}/{expected_challenge}"
        )

    missing_tasks = [name for name, _ in expected_queries if name not in by_task]
    if missing_tasks:
        raise ParseError(f"{race_path}: missing expected query tasks: {', '.join(missing_tasks)}")

    for task_name, group in expected_queries:
        op = by_task[task_name]
        tp = op.get("throughput")
        if not isinstance(tp, dict):
            raise ParseError(f"{race_path}: missing throughput dict for task {task_name!r}")
        tp_median = positive_float(tp.get("median"), f"{task_name}.throughput.median")

        latency = op.get("latency")
        if not isinstance(latency, dict) or not latency:
            raise ParseError(f"{race_path}: missing latency dict for task {task_name!r}")

        lat_mean = extract_latency_value(latency, "mean", f"{task_name}.latency")
        lat_p50 = extract_latency_value(latency, "50_0", f"{task_name}.latency", fallback_key="100_0" if test_mode else None)
        lat_p90 = extract_latency_value(latency, "90_0", f"{task_name}.latency", fallback_key="100_0" if test_mode else None)
        lat_p99 = extract_latency_value(latency, "99_0", f"{task_name}.latency", fallback_key="100_0" if test_mode else None)

        round_metrics[f"{task_name}/throughput_ops_s"] = {
            "value": tp_median,
            "unit": "ops/s",
            "direction": "higher_is_better",
            "group": group,
        }
        round_metrics[f"{task_name}/latency_mean_ms"] = {
            "value": lat_mean,
            "unit": "ms",
            "direction": "lower_is_better",
            "group": group,
        }
        round_metrics[f"{task_name}/latency_p50_ms"] = {
            "value": lat_p50,
            "unit": "ms",
            "direction": "lower_is_better",
            "group": group,
        }
        round_metrics[f"{task_name}/latency_p90_ms"] = {
            "value": lat_p90,
            "unit": "ms",
            "direction": "lower_is_better",
            "group": group,
        }
        round_metrics[f"{task_name}/latency_p99_ms"] = {
            "value": lat_p99,
            "unit": "ms",
            "direction": "lower_is_better",
            "group": group,
        }

    index_tp = index_op.get("throughput") if isinstance(index_op.get("throughput"), dict) else {}
    round_summary = {
        "race_id": race.get("race-id"),
        "rally_version": race.get("rally-version"),
        "document_count": doc_count,
        "index_append_steady_throughput": {
            "median": index_tp.get("median"),
            "mean": index_tp.get("mean"),
            "unit": index_tp.get("unit"),
        },
        "total_indexing_time_ms": results_block.get("total_time"),
        "merge_time_ms": results_block.get("merge_time"),
        "store_size_bytes": results_block.get("store_size"),
        "young_gc_time_ms": results_block.get("young_gc_time"),
        "old_gc_time_ms": results_block.get("old_gc_time"),
    }
    return round_metrics, round_summary


def aggregate_rounds(
    round_results: list[dict[str, dict[str, Any]]],
) -> dict[str, dict[str, Any]]:
    if not round_results:
        raise ParseError("no round results to aggregate")
    keys = list(round_results[0].keys())
    aggregated: dict[str, dict[str, Any]] = {}
    for key in keys:
        meta = round_results[0][key]
        values = [r[key]["value"] for r in round_results]
        median_value = statistics.median(values)
        precision = 2 if meta["unit"] in ("docs/s", "MB/s", "ops/s") else 3
        aggregated[key] = {
            "value": round(median_value, precision),
            "unit": meta["unit"],
            "direction": meta["direction"],
            "group": meta["group"],
        }
    return aggregated


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--race", type=Path, action="append", required=True)
    parser.add_argument("--count", type=Path, action="append", required=True)
    parser.add_argument("--rally-log", type=Path, action="append", help="Per-round ESRally detail log")
    parser.add_argument("--track", required=True)
    parser.add_argument("--challenge", required=True)
    parser.add_argument("--es-version", required=True)
    parser.add_argument("--rally-version", required=True)
    parser.add_argument("--heap", required=True)
    parser.add_argument("--shards", type=int, required=True)
    parser.add_argument("--replicas", type=int, required=True)
    parser.add_argument("--bulk-clients", type=int, required=True)
    parser.add_argument("--bulk-size", type=int, required=True)
    parser.add_argument("--rounds", type=int, required=True)
    parser.add_argument("--expected-docs", type=int, required=True)
    parser.add_argument("--uncompressed-bytes", type=int, required=True)
    parser.add_argument("--test-mode", action="store_true")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    try:
        if len(args.race) != args.rounds or len(args.count) != args.rounds:
            raise ParseError(
                f"expected {args.rounds} race/count files, got {len(args.race)} race and {len(args.count)} count"
            )
        round_metrics_list: list[dict[str, dict[str, Any]]] = []
        round_summaries: list[dict[str, Any]] = []
        rally_logs = args.rally_log if args.rally_log is not None else [None] * args.rounds
        if len(rally_logs) != args.rounds:
            raise ParseError(f"expected {args.rounds} ESRally detail logs, got {len(rally_logs)}")
        for race_path, count_path, rally_log_path in zip(args.race, args.count, rally_logs):
            metrics, summary = parse_single_round(
                race_path,
                count_path,
                expected_track=args.track,
                expected_challenge=args.challenge,
                expected_docs=args.expected_docs,
                uncompressed_bytes=args.uncompressed_bytes,
                test_mode=args.test_mode,
                rally_log_path=rally_log_path,
            )
            round_metrics_list.append(metrics)
            round_summaries.append(summary)

        aggregated = aggregate_rounds(round_metrics_list)
        document = {
            "parameters": {
                "elasticsearch_version": args.es_version,
                "esrally_version": args.rally_version,
                "nodes": 1,
                "heap": args.heap,
                "track": args.track,
                "challenge": args.challenge,
                "number_of_shards": args.shards,
                "number_of_replicas": args.replicas,
                "bulk_indexing_clients": args.bulk_clients,
                "bulk_size": args.bulk_size,
                "rounds": args.rounds,
                "expected_documents": args.expected_docs,
                "uncompressed_bytes": args.uncompressed_bytes,
                "test_mode": args.test_mode,
            },
            "summary": {
                "aggregation": "median" if args.rounds > 1 else "single_round",
                "rounds": round_summaries,
            },
            "results": aggregated,
        }
    except ParseError as exc:
        print(f"[elasticsearch-parser] ERROR: {exc}", file=sys.stderr)
        return 1

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(document, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"[elasticsearch-parser] wrote {len(aggregated)} metrics across {args.rounds} round(s) to {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
