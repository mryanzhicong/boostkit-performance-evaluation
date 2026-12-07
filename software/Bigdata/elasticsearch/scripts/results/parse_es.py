#!/usr/bin/env python3
"""Build the Elasticsearch metric document from wall-clock timings.

The guide measures everything as wall-clock time around the es-perf process:
write throughput is documents (and bytes) divided by the write elapsed time,
each query type is ``ops / elapsed`` with the average latency derived from the
same numbers.
"""

from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path


class ParseError(RuntimeError):
    pass


def read_timings(path: Path) -> dict[str, float]:
    timings: dict[str, float] = {}
    try:
        lines = path.read_text(encoding="utf-8").splitlines()
    except OSError as exc:
        raise ParseError(f"cannot read timings: {exc}") from exc
    for line in lines:
        if not line.strip():
            continue
        label, _, milliseconds = line.partition("\t")
        if not label or not milliseconds.isdigit():
            raise ParseError(f"invalid timing line: {line!r}")
        if label in timings:
            raise ParseError(f"duplicate timing entry: {label}")
        timings[label] = int(milliseconds) / 1000.0
    return timings


def positive(value: float, label: str) -> float:
    if not math.isfinite(value) or value <= 0:
        raise ParseError(f"{label} must be a finite positive number, got {value}")
    return value


def read_count(path: Path) -> int:
    try:
        document = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise ParseError(f"cannot read document count: {exc}") from exc
    count = document.get("count")
    if not isinstance(count, int) or count < 0:
        raise ParseError("document count is missing or invalid")
    return count


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--timings", type=Path, required=True)
    parser.add_argument("--count", type=Path, required=True)
    parser.add_argument("--docs", type=int, required=True)
    parser.add_argument("--doc-bytes", type=int, required=True)
    parser.add_argument("--ops", type=int, required=True)
    parser.add_argument("--query-types", required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    try:
        timings = read_timings(args.timings)
        count = read_count(args.count)
        if "write" not in timings:
            raise ParseError("write timing is missing")
        write_elapsed = positive(timings["write"], "write elapsed")
        if count < args.docs:
            raise ParseError(f"index holds {count} documents, expected {args.docs}")
        total_mb = args.docs * args.doc_bytes / 1_000_000
        results = {
            "write/elapsed_s": {
                "value": round(write_elapsed, 3), "unit": "s",
                "direction": "lower_is_better", "group": "write",
            },
            "write/docs_per_sec": {
                "value": round(args.docs / write_elapsed, 2), "unit": "docs/s",
                "direction": "higher_is_better", "group": "write",
            },
            "write/mb_per_sec": {
                "value": round(total_mb / write_elapsed, 2), "unit": "MB/s",
                "direction": "higher_is_better", "group": "write",
            },
        }
        types = args.query_types.split()
        if not types:
            raise ParseError("no query types configured")
        for query_type in types:
            key = f"query:{query_type}"
            if key not in timings:
                raise ParseError(f"missing timing for {key}")
            elapsed = positive(timings[key], f"{key} elapsed")
            group = f"query_{query_type}"
            results[f"{group}/elapsed_s"] = {
                "value": round(elapsed, 3), "unit": "s",
                "direction": "lower_is_better", "group": group,
            }
            results[f"{group}/qps"] = {
                "value": round(args.ops / elapsed, 2), "unit": "ops/s",
                "direction": "higher_is_better", "group": group,
            }
            results[f"{group}/latency_ms"] = {
                "value": round(elapsed * 1000 / args.ops, 3), "unit": "ms",
                "direction": "lower_is_better", "group": group,
            }
        document = {
            "parameters": {
                "instances": 4,
                "index_shards": 8,
                "index_replicas": 1,
                "write_docs": args.docs,
                "doc_bytes": args.doc_bytes,
                "query_ops": args.ops,
                "query_types": types,
            },
            "results": results,
        }
    except ParseError as exc:
        print(f"[elasticsearch-parser] ERROR: {exc}", file=sys.stderr)
        return 1

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(document, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"[elasticsearch-parser] wrote {len(results)} metrics to {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
