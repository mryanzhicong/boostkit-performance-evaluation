#!/usr/bin/env python3
"""Validate and aggregate Hive TPC-DS 99-query wall-clock timings."""

from __future__ import annotations

import argparse
import csv
import json
import math
import re
import statistics
import sys
from pathlib import Path
from typing import Any

EXPECTED_QUERY_COUNT = 99
QUERY_NAME_RE = re.compile(r"^query([1-9][0-9]?)$")
FATAL_LOG_PATTERNS = (
    re.compile(r"(?m)^FAILED:\s"),
    re.compile(r"\bOutOfMemoryError\b"),
    re.compile(r"\bSemanticException\b"),
    re.compile(r"\bParseException\b"),
    re.compile(r"Execution Error,\s+return code\s+[1-9]"),
    re.compile(r"\[hive\]\s+ERROR:"),
)


class ParseError(RuntimeError):
    pass


def read_summary(path: Path) -> list[tuple[int, str, float, int]]:
    try:
        with path.open(encoding="utf-8", newline="") as handle:
            rows = list(csv.reader(handle))
    except OSError as exc:
        raise ParseError(f"cannot read summary: {exc}") from exc
    if not rows or rows[0][:3] != ["sql_name", "elapsed_ms", "return_code"]:
        raise ParseError("summary.csv header is invalid; expected sql_name,elapsed_ms,return_code")

    entries: list[tuple[int, str, float, int]] = []
    seen: set[str] = set()
    for line_no, row in enumerate(rows[1:], start=2):
        if not row or all(not cell.strip() for cell in row):
            continue
        if len(row) < 3:
            raise ParseError(f"summary.csv line {line_no} has fewer than 3 columns: {row}")
        name, elapsed_raw, code_raw = row[0].strip(), row[1].strip(), row[2].strip()
        match = QUERY_NAME_RE.match(name)
        if not match:
            raise ParseError(f"unexpected sql_name on line {line_no}: {name!r}")
        qnum = int(match.group(1))
        if not (1 <= qnum <= EXPECTED_QUERY_COUNT):
            raise ParseError(f"query number out of range (1..{EXPECTED_QUERY_COUNT}): {name!r}")
        if name in seen:
            raise ParseError(f"duplicate sql_name: {name}")
        seen.add(name)
        if not elapsed_raw.isdigit() or not code_raw.lstrip("-").isdigit():
            raise ParseError(f"invalid numeric field on line {line_no}: {row}")
        elapsed_ms = int(elapsed_raw)
        if elapsed_ms <= 0:
            raise ParseError(f"non-positive elapsed_ms for {name}: {elapsed_ms}")
        elapsed_s = elapsed_ms / 1000.0
        if not math.isfinite(elapsed_s):
            raise ParseError(f"non-finite elapsed time for {name}")
        entries.append((qnum, name, elapsed_s, int(code_raw)))

    expected_set = {f"query{i}" for i in range(1, EXPECTED_QUERY_COUNT + 1)}
    missing = sorted(expected_set - seen, key=lambda s: int(s[5:]))
    if missing:
        raise ParseError(f"missing {len(missing)} SQL result(s): {', '.join(missing[:10])}")
    entries.sort(key=lambda item: item[0])
    return entries


def find_fatal_sql_error(log_path: Path) -> str | None:
    text = log_path.read_text(encoding="utf-8", errors="replace")
    return next((pattern.pattern for pattern in FATAL_LOG_PATTERNS if pattern.search(text)), None)


def check_sql_logs(sql_log_dir: Path, entries: list[tuple[int, str, float, int]]) -> None:
    if not sql_log_dir.is_dir():
        raise ParseError(f"sql log directory does not exist: {sql_log_dir}")
    bad_logs: list[str] = []
    for _, name, _, _ in entries:
        log_path = sql_log_dir / f"{name}.log"
        if not log_path.is_file():
            raise ParseError(f"missing SQL log file: {log_path}")
        fatal = find_fatal_sql_error(log_path)
        if fatal is not None:
            bad_logs.append(f"{name} ({fatal})")
    if bad_logs:
        raise ParseError(f"fatal errors detected in SQL logs: {', '.join(bad_logs[:10])}")


def percentile(values: list[float], fraction: float) -> float:
    ordered = sorted(values)
    if not ordered:
        raise ParseError("cannot compute percentile of empty set")
    index = max(0, min(len(ordered) - 1, int(round((len(ordered) - 1) * fraction))))
    return ordered[index]


def build_metrics_document(
    entries: list[tuple[int, str, float, int]],
    parameters: dict[str, Any],
) -> dict[str, Any]:
    failed = [(name, rc) for _, name, _, rc in entries if rc != 0]
    if failed:
        preview = ", ".join(f"{name}(rc={rc})" for name, rc in failed[:10])
        raise ParseError(f"{len(failed)} of {len(entries)} SQL queries failed: {preview}")

    elapsed = [sec for _, _, sec, _ in entries]
    total_s = sum(elapsed)
    results: dict[str, dict[str, Any]] = {
        "tpcds-99-total/total_time_s": {
            "value": round(total_s, 3),
            "unit": "s",
            "direction": "lower_is_better",
            "group": "tpcds-99-total",
        },
        "tpcds-99-total/avg_time_s": {
            "value": round(total_s / len(elapsed), 3),
            "unit": "s",
            "direction": "lower_is_better",
            "group": "tpcds-99-total",
        },
        "tpcds-99-total/median_time_s": {
            "value": round(statistics.median(elapsed), 3),
            "unit": "s",
            "direction": "lower_is_better",
            "group": "tpcds-99-total",
        },
        "tpcds-99-total/p95_time_s": {
            "value": round(percentile(elapsed, 0.95), 3),
            "unit": "s",
            "direction": "lower_is_better",
            "group": "tpcds-99-total",
        },
        "tpcds-99-total/max_time_s": {
            "value": round(max(elapsed), 3),
            "unit": "s",
            "direction": "lower_is_better",
            "group": "tpcds-99-total",
        },
    }
    for qnum, _, sec, _ in entries:
        qlabel = f"tpcds-q{qnum:02d}"
        results[f"{qlabel}/duration_s"] = {
            "value": round(sec, 3),
            "unit": "s",
            "direction": "lower_is_better",
            "group": qlabel,
        }

    return {"parameters": parameters, "results": results}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--summary", type=Path, required=True)
    parser.add_argument("--sql-log-dir", type=Path, default=None)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--scale", type=int, default=100)
    parser.add_argument("--database", default=None)
    parser.add_argument("--replication", type=int, default=1)
    parser.add_argument("--container-cpus", type=int, default=64)
    parser.add_argument("--container-memory", default="256g")
    parser.add_argument("--yarn-memory-mb", type=int, default=230000)
    parser.add_argument("--tez-container-mb", type=int, default=7168)
    parser.add_argument("--reducers-max", type=int, default=200)
    args = parser.parse_args()

    try:
        entries = read_summary(args.summary)
        if args.sql_log_dir is not None:
            check_sql_logs(args.sql_log_dir, entries)
        database = args.database or f"tpcds_bin_partitioned_decimal_orc_{args.scale}"
        parameters = {
            "scale_factor": args.scale,
            "database": database,
            "format": "orc",
            "schema": "decimal",
            "replication": args.replication,
            "expected_queries": EXPECTED_QUERY_COUNT,
            "sql_count": len(entries),
            "successful_queries": sum(1 for _, _, _, rc in entries if rc == 0),
            "rounds": 1,
            "cache_policy": "warm_no_host_drop",
            "container_cpus": args.container_cpus,
            "container_memory": args.container_memory,
            "yarn_memory_mb": args.yarn_memory_mb,
            "tez_container_mb": args.tez_container_mb,
            "reducers_max": args.reducers_max,
            "timing": "client wall-clock around hive -f",
        }
        document = build_metrics_document(entries, parameters)
    except ParseError as exc:
        print(f"[hive-parser] ERROR: {exc}", file=sys.stderr)
        return 1

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(document, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"[hive-parser] wrote {len(document['results'])} metrics to {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
