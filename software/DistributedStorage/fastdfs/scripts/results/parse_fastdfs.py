#!/usr/bin/env python3
"""Parse the combined FastDFS benchmark JSON into the framework metric format.

The upstream runner writes six per-benchmark JSON documents; this parser checks
that every benchmark is present, that each required metric is a finite number and
that the reported success rate is acceptable, then emits one flat metric map.
"""

from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path

EXPECTED = (
    "upload", "download", "concurrent",
    "small_files", "large_files", "metadata",
)

# benchmark -> ((json path, metric suffix, unit, direction), ...)
MAPPING = {
    "upload": (
        (("metrics", "throughput_mbps"), "throughput_mbps", "MB/s", "higher_is_better"),
        (("metrics", "iops"), "iops", "ops/s", "higher_is_better"),
        (("metrics", "latency_ms", "mean"), "latency_mean_ms", "ms", "lower_is_better"),
        (("metrics", "success_rate"), "success_rate", "%", "higher_is_better"),
    ),
    "download": (
        (("metrics", "throughput_mbps"), "throughput_mbps", "MB/s", "higher_is_better"),
        (("metrics", "iops"), "iops", "ops/s", "higher_is_better"),
        (("metrics", "latency_ms", "mean"), "latency_mean_ms", "ms", "lower_is_better"),
        (("metrics", "success_rate"), "success_rate", "%", "higher_is_better"),
    ),
    "small_files": (
        (("metrics", "throughput_mbps"), "throughput_mbps", "MB/s", "higher_is_better"),
        (("metrics", "iops"), "iops", "ops/s", "higher_is_better"),
        (("metrics", "latency_ms", "mean"), "latency_mean_ms", "ms", "lower_is_better"),
        (("metrics", "success_rate"), "success_rate", "%", "higher_is_better"),
    ),
    "large_files": (
        (("metrics", "throughput_mbps"), "throughput_mbps", "MB/s", "higher_is_better"),
        (("metrics", "iops"), "iops", "ops/s", "higher_is_better"),
        (("metrics", "latency_seconds", "mean"), "latency_mean_s", "s", "lower_is_better"),
        (("metrics", "success_rate"), "success_rate", "%", "higher_is_better"),
    ),
    "concurrent": (
        (("metrics", "per_second"), "ops_per_second", "ops/s", "higher_is_better"),
        (("metrics", "success_rate"), "success_rate", "%", "higher_is_better"),
    ),
    "metadata": (
        (("metrics", "ops_per_second"), "ops_per_second", "ops/s", "higher_is_better"),
        (("metrics", "latency", "mean_ms"), "latency_mean_ms", "ms", "lower_is_better"),
        (("metrics", "success_rate"), "success_rate", "%", "higher_is_better"),
    ),
}

PARAMETERS = {
    "suite": "upstream benchmarks/scripts/run_all_benchmarks.sh",
    "threads": 10,
    "large_files_threads": 5,
    "concurrent_users": 10,
    "concurrent_duration_seconds": 60,
    "concurrent_mix": "50:45:5",
    "metadata_operations": 10000,
    "metadata_mix": "70:20:10",
    "upload_files": 1000,
    "upload_file_size": 1048576,
    "download_iterations": 1000,
    "small_files_count": 10000,
    "small_files_min_size": 1024,
    "small_files_max_size": 102400,
    "large_files_count": 10,
    "large_files_min_size": 104857600,
    "large_files_max_size": 524288000,
}


class ParseError(RuntimeError):
    pass


def dig(document: dict, path: tuple[str, ...]) -> float:
    cursor: object = document
    for key in path:
        if not isinstance(cursor, dict) or key not in cursor:
            raise ParseError(f"missing field: {'.'.join(path)}")
        cursor = cursor[key]
    if isinstance(cursor, bool) or not isinstance(cursor, (int, float)):
        raise ParseError(f"{'.'.join(path)} is not a number")
    value = float(cursor)
    if not math.isfinite(value) or value < 0:
        raise ParseError(f"{'.'.join(path)} is not a finite non-negative number")
    return value


def parse(document: dict, minimum_success_rate: float) -> dict:
    results = document.get("results")
    if not isinstance(results, dict):
        raise ParseError("combined result has no results object")
    missing = [name for name in EXPECTED if name not in results]
    if missing:
        raise ParseError(f"missing benchmarks: {', '.join(missing)}")

    metrics: dict[str, dict] = {}
    for benchmark in EXPECTED:
        section = results[benchmark]
        if not isinstance(section, dict):
            raise ParseError(f"benchmark {benchmark} is not an object")
        for path, suffix, unit, direction in MAPPING[benchmark]:
            value = dig(section, path)
            if suffix == "success_rate" and value < minimum_success_rate:
                raise ParseError(
                    f"{benchmark} success rate {value}% is below the required {minimum_success_rate}%"
                )
            metrics[f"{benchmark}/{suffix}"] = {
                "value": round(value, 4),
                "unit": unit,
                "direction": direction,
                "group": benchmark,
            }
    return {"parameters": dict(PARAMETERS), "results": metrics}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--min-success-rate", type=float, default=95.0,
                        help="concurrent 场景包含 delete，允许低于 100%% 的成功率")
    args = parser.parse_args()
    try:
        document = json.loads(args.input.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        print(f"[fastdfs-parser] ERROR: cannot read {args.input}: {exc}", file=sys.stderr)
        return 1
    try:
        parsed = parse(document, args.min_success_rate)
    except ParseError as exc:
        print(f"[fastdfs-parser] ERROR: {exc}", file=sys.stderr)
        return 1
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(parsed, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"[fastdfs-parser] wrote {len(parsed['results'])} metrics to {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
