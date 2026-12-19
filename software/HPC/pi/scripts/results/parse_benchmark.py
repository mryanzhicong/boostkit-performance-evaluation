#!/usr/bin/env python3
"""Aggregate the SuperPI pi_css5 measurements into per-scenario metrics.

Each scenario runs the upstream ``pi_css5`` program once per repetition with a
single digit-count argument.  The parser keeps every raw sample and fails when
a declared scenario is incomplete, when a repetition exited non-zero, when the
program's timing line is missing or duplicated, when the computed digit count
differs between repetitions, or when the result digit file is missing or does
not start with the expected pi digits.  It never fills in, estimates or
zero-pads a missing measurement.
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

SCENARIOS: tuple[dict[str, Any], ...] = (
    {"scenario": "pi_1m", "requested_digits": 1048576},
    {"scenario": "pi_4m", "requested_digits": 4194304},
)

PROGRAM_TIME = re.compile(r"^([0-9]+\.[0-9]{2}) sec\. \(real time\)$")
DIGITS_LINE = re.compile(r"^calculating ([0-9]+) digits of PI\.\.\.$")
# The first ten decimals of pi; the upstream digit writer packs the first ten
# digits into one contiguous group before inserting separators.
PI_PREFIX = "1415926535"
DIGIT_FILE_GLOB = "pi*.txt"


def fail(message: str) -> None:
    print(f"[pi-parse] ERROR: {message}", file=sys.stderr)


def parse_program_log(log_path: Path) -> tuple[float, int]:
    try:
        text = log_path.read_text(encoding="utf-8", errors="replace")
    except OSError as exc:
        raise RuntimeError(f"cannot read {log_path}: {exc}") from exc
    program_times: list[float] = []
    digits_values: list[int] = []
    for line in text.splitlines():
        time_match = PROGRAM_TIME.match(line.strip())
        if time_match is not None:
            program_times.append(float(time_match.group(1)))
            continue
        digits_match = DIGITS_LINE.match(line.strip())
        if digits_match is not None:
            digits_values.append(int(digits_match.group(1)))
    if len(program_times) != 1:
        raise RuntimeError(
            f"{log_path} must contain exactly one '<seconds> sec. (real time)' line, found {len(program_times)}"
        )
    if len(digits_values) != 1:
        raise RuntimeError(
            f"{log_path} must contain exactly one 'calculating <digits> digits of PI...' line, found {len(digits_values)}"
        )
    seconds = program_times[0]
    if not math.isfinite(seconds) or seconds <= 0.0:
        raise RuntimeError(f"{log_path} reports an implausible program time: {seconds}")
    return seconds, digits_values[0]


def verify_digit_file(sample_dir: Path, log_path: Path, digits: int) -> None:
    expected = sample_dir / f"pi{digits}.txt"
    matches = sorted(sample_dir.glob(DIGIT_FILE_GLOB))
    if len(matches) != 1 or matches[0] != expected:
        raise RuntimeError(
            f"{log_path}: expected exactly one {DIGIT_FILE_GLOB} result file named "
            f"{expected.name} in {sample_dir}, found {[m.name for m in matches]}"
        )
    try:
        head = expected.read_bytes()[:64].decode("utf-8", "replace")
    except OSError as exc:
        raise RuntimeError(f"cannot read {expected}: {exc}") from exc
    if PI_PREFIX not in head:
        raise RuntimeError(f"{expected} does not start with the expected pi digits ({PI_PREFIX})")


def load_sample(run_dir: Path, label: str, check_value: bool) -> dict[str, Any]:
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
    sample: dict[str, Any] = {
        "label": label,
        "wall_seconds": round(float(wall), 6),
        "max_rss_mib": round(float(rss), 3),
    }
    if check_value:
        seconds, digits = parse_program_log(log_path)
        verify_digit_file(run_dir / f"{label}.d", log_path, digits)
        sample["program_seconds"] = seconds
        sample["digits_computed"] = digits
    return sample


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
        "group": "pi",
        "requested_digits": scenario["requested_digits"],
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
                load_sample(run_dir, f"warmup{index}", check_value=False)
            samples = [
                load_sample(run_dir, f"rep{index}", check_value=True)
                for index in range(1, args.reps + 1)
            ]
        except RuntimeError as exc:
            fail(f"scenario {scenario['scenario']}: {exc}")
            return 1
        digits_values = {sample["digits_computed"] for sample in samples}
        if len(digits_values) != 1:
            fail(
                f"scenario {scenario['scenario']}: repetitions disagree on the computed digit count: "
                + ", ".join(sorted(str(value) for value in digits_values))
            )
            return 1
        digits_computed = digits_values.pop()
        if digits_computed <= 0:
            fail(f"scenario {scenario['scenario']}: implausible digit count {digits_computed}")
            return 1
        wall = [sample["wall_seconds"] for sample in samples]
        program = [sample["program_seconds"] for sample in samples]
        rss = [sample["max_rss_mib"] for sample in samples]
        extra = {
            "digits_computed": digits_computed,
            "raw_log": f"runs/{scenario['scenario']}/rep1.log",
        }
        for metric, unit, direction, values in (
            ("wall_seconds", "s", "lower_is_better", wall),
            ("program_seconds", "s", "lower_is_better", program),
            ("peak_rss_mib", "MiB", "lower_is_better", rss),
        ):
            entry = build_result(scenario, metric, unit, direction, values, extra)
            results[entry["source_name"]] = entry
        digits_entry = build_result(
            scenario, "digits_computed", "digits", "neutral", [float(digits_computed)], extra
        )
        results[digits_entry["source_name"]] = digits_entry

    payload = {
        "software": "pi",
        "category": "HPC",
        "benchmark": "upstream pi_css5",
        "generated_at": None,
        "parameters": {
            "measurement_reps": args.reps,
            "warmup_reps": args.warmup_reps,
            "offline_measurement": True,
            "strict_parser": True,
            "invocation": "./pi_css5 <digits> (one digit-count argument per process)",
            "requested_digits": {scenario["scenario"]: scenario["requested_digits"] for scenario in SCENARIOS},
            "digit_prefix_check": PI_PREFIX,
        },
        "scenarios": [scenario["scenario"] for scenario in SCENARIOS],
        "results": results,
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"[pi-parse] wrote {len(results)} metrics to {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
