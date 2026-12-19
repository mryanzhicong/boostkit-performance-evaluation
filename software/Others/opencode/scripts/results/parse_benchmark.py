#!/usr/bin/env python3
"""Aggregate the opencode CLI measurements into per-scenario metrics.

Each scenario runs one opencode CLI invocation once per repetition.  The parser
keeps every raw sample and fails when a declared scenario is incomplete, when a
repetition exited non-zero, when the expected output marker is missing, or when
a wall/RSS value is not a positive finite number.  It never fills in, estimates
or zero-pads a missing measurement.
"""

from __future__ import annotations

import argparse
import json
import math
import statistics
import sys
from pathlib import Path
from typing import Any

SCENARIOS: tuple[dict[str, Any], ...] = (
    {"scenario": "version", "args": ["--version"], "marker": None, "marker_source": "version"},
    {"scenario": "help", "args": ["--help"], "marker": "Usage", "marker_source": "log"},
)

MARKER_RULE = "each measured run must exit 0 and print its expected output marker"


def fail(message: str) -> None:
    print(f"[opencode-parse] ERROR: {message}", file=sys.stderr)


def load_sample(run_dir: Path, label: str, scenario: dict[str, Any], version: str) -> dict[str, Any]:
    sample_path = run_dir / f"{label}.json"
    if not sample_path.is_file():
        raise RuntimeError(f"missing sample: {sample_path}")
    try:
        payload = json.loads(sample_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise RuntimeError(f"invalid sample {sample_path}: {exc}") from exc
    if not isinstance(payload, dict):
        raise RuntimeError(f"sample is not an object: {sample_path}")
    if payload.get("exit_code") != 0:
        raise RuntimeError(f"{sample_path} failed with exit code {payload.get('exit_code')}")
    if payload.get("timed_out") is True:
        raise RuntimeError(f"{sample_path} timed out")
    wall = payload.get("wall_seconds")
    rss = payload.get("max_rss_mib")
    if isinstance(wall, bool) or not isinstance(wall, (int, float)):
        raise RuntimeError(f"{sample_path} has no numeric wall time")
    if isinstance(rss, bool) or not isinstance(rss, (int, float)):
        raise RuntimeError(f"{sample_path} has no numeric RSS")
    if not math.isfinite(float(wall)) or wall <= 0.0:
        raise RuntimeError(f"{sample_path} wall time must be positive")
    if not math.isfinite(float(rss)) or rss <= 0.0:
        raise RuntimeError(f"{sample_path} RSS must be positive")
    log_path = run_dir / f"{label}.log"
    if not log_path.is_file() or log_path.stat().st_size == 0:
        raise RuntimeError(f"missing raw log: {log_path}")
    marker = scenario.get("marker")
    if scenario.get("marker_source") == "version":
        marker = version
    if marker is not None:
        text = log_path.read_text(encoding="utf-8", errors="replace")
        if marker not in text:
            raise RuntimeError(f"{log_path} does not contain the expected marker {marker!r}")
    return {
        "label": label,
        "wall_seconds": round(float(wall), 6),
        "max_rss_mib": round(float(rss), 3),
    }


def summarize(values: list[float]) -> dict[str, float]:
    return {
        "min": round(float(min(values)), 9),
        "max": round(float(max(values)), 9),
        "mean": round(float(statistics.fmean(values)), 9),
        "median": round(float(statistics.median(values)), 9),
        "stdev": round(float(statistics.stdev(values)), 9) if len(values) > 1 else 0.0,
    }


def build_result(
    scenario: dict[str, Any],
    metric: str,
    unit: str,
    direction: str,
    values: list[float],
    extra: dict[str, Any],
) -> dict[str, Any]:
    return {
        "source_name": f"{scenario['scenario']}.{metric}",
        "scenario": scenario["scenario"],
        "group": "opencode",
        "cli_args": " ".join(scenario["args"]),
        "unit": unit,
        "direction": direction,
        "value": round(float(statistics.median(values)), 9),
        "samples": [round(float(value), 9) for value in values],
        "statistics": summarize(values),
        "repetitions": len(values),
        **extra,
    }


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--runs", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--reps", required=True, type=int)
    parser.add_argument("--warmup-reps", type=int, default=1)
    parser.add_argument("--version", required=True)
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    if args.reps < 1:
        fail("--reps must be at least 1")
        return 1
    results: dict[str, Any] = {}
    for scenario in SCENARIOS:
        run_dir = args.runs / scenario["scenario"]
        try:
            for index in range(1, args.warmup_reps + 1):
                load_sample(run_dir, f"warmup{index}", scenario, args.version)
            samples = [
                load_sample(run_dir, f"rep{index}", scenario, args.version)
                for index in range(1, args.reps + 1)
            ]
        except RuntimeError as exc:
            fail(f"scenario {scenario['scenario']}: {exc}")
            return 1
        wall = [sample["wall_seconds"] for sample in samples]
        rss = [sample["max_rss_mib"] for sample in samples]
        extra = {"raw_log": f"runs/{scenario['scenario']}/rep1.log"}
        for metric, unit, direction, values in (
            ("wall_seconds", "s", "lower_is_better", wall),
            ("peak_rss_mib", "MiB", "lower_is_better", rss),
        ):
            entry = build_result(scenario, metric, unit, direction, values, extra)
            results[entry["source_name"]] = entry

    payload = {
        "software": "opencode",
        "category": "Others",
        "benchmark": "CLI startup invocations",
        "generated_at": None,
        "parameters": {
            "measurement_reps": args.reps,
            "warmup_reps": args.warmup_reps,
            "offline_measurement": True,
            "strict_parser": True,
            "invocation": "opencode <args> (one CLI invocation per process)",
            "version": args.version,
            "marker_rule": MARKER_RULE,
        },
        "scenarios": [scenario["scenario"] for scenario in SCENARIOS],
        "results": results,
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"[opencode-parse] wrote {len(results)} metrics to {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
