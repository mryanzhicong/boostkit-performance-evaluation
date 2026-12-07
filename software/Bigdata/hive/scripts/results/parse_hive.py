#!/usr/bin/env python3
"""Aggregate the wall-clock TPC-DS summary into the Hive metric document."""

from __future__ import annotations

import argparse
import csv
import json
import math
import statistics
import sys
from pathlib import Path


class ParseError(RuntimeError):
    pass


def read_summary(path: Path) -> list[tuple[str, float, int]]:
    try:
        with path.open(encoding="utf-8", newline="") as handle:
            rows = list(csv.reader(handle))
    except OSError as exc:
        raise ParseError(f"cannot read summary: {exc}") from exc
    if not rows or rows[0][:3] != ["sql_name", "elapsed_ms", "return_code"]:
        raise ParseError("summary.csv header is invalid")
    entries: list[tuple[str, float, int]] = []
    seen: set[str] = set()
    for row in rows[1:]:
        if len(row) < 3 or not row[0]:
            continue
        name, elapsed, code = row[0], row[1], row[2]
        if name in seen:
            raise ParseError(f"duplicate sql name: {name}")
        seen.add(name)
        if not elapsed.isdigit() or not code.lstrip("-").isdigit():
            raise ParseError(f"invalid summary row: {row}")
        entries.append((name, int(elapsed) / 1000.0, int(code)))
    if not entries:
        raise ParseError("summary.csv has no SQL rows")
    return entries


def percentile(values: list[float], fraction: float) -> float:
    ordered = sorted(values)
    if not ordered:
        raise ParseError("cannot compute a percentile of an empty set")
    index = max(0, math.ceil(fraction * len(ordered)) - 1)
    return ordered[index]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--summary", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    try:
        entries = read_summary(args.summary)
        elapsed = [value for _, value, _ in entries]
        succeeded = [value for _, value, code in entries if code == 0]
        if any(value <= 0 for value in elapsed):
            raise ParseError("every SQL must report a positive elapsed time")
        if not succeeded:
            raise ParseError("no SQL completed successfully")
        total = sum(elapsed)
        results = {
            "sql_count": {
                "value": len(entries), "unit": "queries",
                "direction": "higher_is_better", "group": "queries",
            },
            "success_rate": {
                "value": round(len(succeeded) / len(entries) * 100, 2), "unit": "%",
                "direction": "higher_is_better", "group": "queries",
            },
            "total_time_s": {
                "value": round(total, 3), "unit": "s",
                "direction": "lower_is_better", "group": "time",
            },
            "avg_time_s": {
                "value": round(total / len(succeeded), 3), "unit": "s",
                "direction": "lower_is_better", "group": "time",
            },
            "median_time_s": {
                "value": round(statistics.median(elapsed), 3), "unit": "s",
                "direction": "lower_is_better", "group": "time",
            },
            "p95_time_s": {
                "value": round(percentile(elapsed, 0.95), 3), "unit": "s",
                "direction": "lower_is_better", "group": "time",
            },
            "max_time_s": {
                "value": round(max(elapsed), 3), "unit": "s",
                "direction": "lower_is_better", "group": "time",
            },
        }
        document = {
            "parameters": {"sql_total": len(entries), "successful": len(succeeded)},
            "results": results,
        }
    except ParseError as exc:
        print(f"[hive-parser] ERROR: {exc}", file=sys.stderr)
        return 1

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(document, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"[hive-parser] wrote {len(results)} metrics to {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
