#!/usr/bin/env python3
"""Parse and validate the measured DiskANN search repetitions.

The measurement unit is one complete search_disk_index invocation that walks
the fixed L ladder.  A run is accepted only when every repetition reports the
same six L values and every numeric column is finite and physically sensible.
"""

from __future__ import annotations

import argparse
import json
import math
import re
import statistics
from pathlib import Path

LADDER = (10, 20, 30, 40, 50, 100)
ANSI = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--runs-dir", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--raw-output", type=Path, required=True)
    parser.add_argument("--version", required=True)
    parser.add_argument("--architecture", required=True)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--variant", required=True)
    parser.add_argument("--reps", type=int, required=True)
    parser.add_argument("--warmups", type=int, required=True)
    parser.add_argument("--l-values", default="10 20 30 40 50 100")
    parser.add_argument("--k", type=int, default=10)
    return parser.parse_args()


def rows_from_log(path: Path) -> dict[int, dict[str, float]]:
    if not path.is_file():
        raise RuntimeError(f"missing repetition log: {path}")
    lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
    header_index = None
    for index, line in enumerate(lines):
        clean = ANSI.sub("", line).strip()
        if "QPS" in clean and "Recall" in clean and clean.split()[:1] == ["L"]:
            header_index = index
            break
    if header_index is None:
        raise RuntimeError(f"no DiskANN result header in {path}")

    rows: dict[int, dict[str, float]] = {}
    for line in lines[header_index + 1 :]:
        clean = ANSI.sub("", line).strip()
        if not clean:
            continue
        fields = clean.split()
        if len(fields) != 8:
            if rows:
                break
            continue
        try:
            l_value = int(fields[0])
            values = [float(item) for item in fields[1:]]
        except ValueError:
            if rows:
                break
            continue
        if len(values) != 7:
            raise RuntimeError(f"unexpected DiskANN row in {path}: {clean}")
        if l_value in rows:
            raise RuntimeError(f"duplicate L={l_value} row in {path}")
        rows[l_value] = {
            "beamwidth": values[0],
            "qps": values[1],
            "mean_latency_us": values[2],
            "p999_latency_us": values[3],
            "mean_ios": values[4],
            "mean_cpu_us": values[5],
            "recall_percent": values[6],
        }
    return rows


def validate_rows(rows: dict[int, dict[str, float]], expected: tuple[int, ...], path: Path) -> None:
    if tuple(sorted(rows)) != expected:
        raise RuntimeError(
            f"{path}: expected L values {list(expected)}, got {sorted(rows)}"
        )
    for l_value, row in rows.items():
        for field, value in row.items():
            if not math.isfinite(value):
                raise RuntimeError(f"{path}: non-finite {field} at L={l_value}")
        if row["qps"] <= 0:
            raise RuntimeError(f"{path}: non-positive QPS at L={l_value}")
        if row["mean_latency_us"] <= 0 or row["p999_latency_us"] <= 0:
            raise RuntimeError(f"{path}: non-positive latency at L={l_value}")
        if row["mean_ios"] < 0 or row["mean_cpu_us"] < 0:
            raise RuntimeError(f"{path}: negative IO/CPU value at L={l_value}")
        if not 0.0 <= row["recall_percent"] <= 100.0:
            raise RuntimeError(
                f"{path}: recall outside [0, 100] at L={l_value}: {row['recall_percent']}"
            )


def summarize(values: list[float]) -> dict[str, float]:
    return {
        "median": round(float(statistics.median(values)), 6),
        "mean": round(float(statistics.fmean(values)), 6),
        "min": round(float(min(values)), 6),
        "max": round(float(max(values)), 6),
    }


def main() -> int:
    args = parse_args()
    expected = tuple(int(value) for value in args.l_values.split())
    if expected != LADDER:
        raise SystemExit(f"the DiskANN ladder must be {list(LADDER)}, got {list(expected)}")
    if args.reps < 5:
        raise SystemExit("at least five measured repetitions are required")

    logs = [args.runs_dir / f"rep{index}.log" for index in range(1, args.reps + 1)]
    if args.warmups >= 1:
        warmup = args.runs_dir / "warmup.log"
        if not warmup.is_file():
            raise SystemExit(f"missing warmup log: {warmup}")
        warmup_rows = rows_from_log(warmup)
        validate_rows(warmup_rows, expected, warmup)
        (warmup.with_suffix(".json")).write_text(
            json.dumps({"log": warmup.name, "rows": {str(key): value for key, value in warmup_rows.items()}},
                       ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )

    samples: dict[int, list[dict[str, float]]] = {l_value: [] for l_value in expected}
    raw_parts = []
    for log in logs:
        rows = rows_from_log(log)
        validate_rows(rows, expected, log)
        (log.with_suffix(".json")).write_text(
            json.dumps({"log": log.name, "rows": {str(key): value for key, value in rows.items()}},
                       ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        for l_value, row in rows.items():
            samples[l_value].append(row)
        raw_parts.append(f"===== {log.name} =====\n{log.read_text(encoding='utf-8', errors='replace')}")

    fields = (
        ("qps", "QPS", "queries/s", "higher_is_better"),
        ("mean_latency_us", "mean_latency_us", "us", "lower_is_better"),
        ("p999_latency_us", "p999_latency_us", "us", "lower_is_better"),
        ("mean_ios", "mean_ios", "IOs/query", "lower_is_better"),
        ("mean_cpu_us", "mean_cpu_us", "us", "lower_is_better"),
        ("recall_percent", "recall_at_10", "%", "higher_is_better"),
    )
    results = []
    collection = {}
    summary = []
    for l_value in expected:
        rows = samples[l_value]
        if len(rows) != args.reps:
            raise RuntimeError(f"L={l_value}: expected {args.reps} samples, got {len(rows)}")
        for field, label, unit, direction in fields:
            values = [row[field] for row in rows]
            payload = summarize(values)
            source_name = f"L{l_value}_{label}"
            item = {
                "source_name": source_name,
                "value": payload["median"],
                "unit": unit,
                "direction": direction,
                "group": f"L{l_value}",
                "samples": values,
                "statistics": payload,
            }
            results.append(item)
            collection[source_name] = dict(item)
        summary.append(
            {
                "L": l_value,
                "beamwidth": rows[0]["beamwidth"],
                "qps": summarize([row["qps"] for row in rows])["median"],
                "mean_latency_us": summarize([row["mean_latency_us"] for row in rows])["median"],
                "p999_latency_us": summarize([row["p999_latency_us"] for row in rows])["median"],
                "mean_ios": summarize([row["mean_ios"] for row in rows])["median"],
                "mean_cpu_us": summarize([row["mean_cpu_us"] for row in rows])["median"],
                "recall_percent": summarize([row["recall_percent"] for row in rows])["median"],
            }
        )

    args.raw_output.parent.mkdir(parents=True, exist_ok=True)
    args.raw_output.write_text("\n".join(raw_parts), encoding="utf-8")

    payload = {
        "software": "diskann",
        "version": args.version,
        "architecture": args.architecture,
        "run_id": args.run_id,
        "variant": args.variant,
        "workload": "SIFT1M DiskANN disk index, build once then search the fixed L ladder",
        "parameters": {
            "k": args.k,
            "l_values": list(expected),
            "reps": args.reps,
            "warmups": args.warmups,
            "statistic": "median",
        },
        "results": results,
        "metrics": collection,
        "summary": summary,
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"[diskann] parsed {len(logs)} repetitions x {len(expected)} L values")
    for row in summary:
        print(
            f"[diskann] L={row['L']:<3} QPS={row['qps']:.2f} "
            f"lat={row['mean_latency_us']:.1f}us recall@10={row['recall_percent']:.2f}%"
        )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, RuntimeError) as exc:
        print(f"ERROR: {exc}")
        raise SystemExit(1)
