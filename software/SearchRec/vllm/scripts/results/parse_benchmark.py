#!/usr/bin/env python3
"""Aggregate the vllm harness measurements into per-scenario metrics.

Each scenario runs ``scripts/bench_vllm.py`` once per repetition with a fixed
model revision, greedy sampling (temperature 0) and a fixed seed.  The parser
keeps every raw sample and fails when a declared scenario is incomplete, when a
repetition exited non-zero, when the harness record is missing or disagrees
with the declared scenario/model/revision, when the generated token count is
below the workload target, or when a value is not a positive finite number.
It never fills in, estimates or zero-pads a missing measurement.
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
    {"scenario": "gen_64_batch1", "prompts": 1, "max_tokens_per_prompt": 64},
    {"scenario": "gen_64_batch8", "prompts": 8, "max_tokens_per_prompt": 64},
)

EXPECTED_VERSION_PREFIX = "0.35.0"


def fail(message: str) -> None:
    print(f"[vllm-parse] ERROR: {message}", file=sys.stderr)


def load_sample(run_dir: Path, label: str, scenario: dict[str, Any], model: str, revision: str) -> dict[str, Any]:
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

    harness_path = run_dir / f"{label}.harness.json"
    if not harness_path.is_file():
        raise RuntimeError(f"missing harness record: {harness_path}")
    try:
        harness = json.loads(harness_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise RuntimeError(f"invalid harness record {harness_path}: {exc}") from exc
    if not isinstance(harness, dict):
        raise RuntimeError(f"harness record is not an object: {harness_path}")
    if harness.get("scenario") != scenario["scenario"]:
        raise RuntimeError(f"{harness_path} recorded scenario {harness.get('scenario')!r}")
    if harness.get("model") != model or harness.get("revision") != revision:
        raise RuntimeError(f"{harness_path} recorded model/revision {harness.get('model')!r}/{harness.get('revision')!r}")
    version = harness.get("vllm_version")
    if not isinstance(version, str) or not version.startswith(EXPECTED_VERSION_PREFIX):
        raise RuntimeError(f"{harness_path} reports vllm version {version!r}")
    tokens = harness.get("tokens_generated")
    expected_tokens = scenario["prompts"] * scenario["max_tokens_per_prompt"]
    if not isinstance(tokens, int) or tokens < expected_tokens:
        raise RuntimeError(
            f"{harness_path} generated {tokens} tokens, expected at least {expected_tokens}"
        )
    rate = harness.get("tokens_per_second")
    if not isinstance(rate, (int, float)) or isinstance(rate, bool) or not math.isfinite(rate) or rate <= 0:
        raise RuntimeError(f"{harness_path} has an invalid tokens_per_second")
    return {
        "label": label,
        "wall_seconds": round(float(wall), 6),
        "max_rss_mib": round(float(rss), 3),
        "tokens_generated": tokens,
        "tokens_per_second": float(rate),
        "vllm_version": version,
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
        "group": "vllm",
        "prompts": scenario["prompts"],
        "max_tokens_per_prompt": scenario["max_tokens_per_prompt"],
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
    parser.add_argument("--model", required=True)
    parser.add_argument("--revision", required=True)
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
                load_sample(run_dir, f"warmup{index}", scenario, args.model, args.revision)
            samples = [
                load_sample(run_dir, f"rep{index}", scenario, args.model, args.revision)
                for index in range(1, args.reps + 1)
            ]
        except RuntimeError as exc:
            fail(f"scenario {scenario['scenario']}: {exc}")
            return 1
        wall = [sample["wall_seconds"] for sample in samples]
        rss = [sample["max_rss_mib"] for sample in samples]
        rate = [sample["tokens_per_second"] for sample in samples]
        extra = {
            "raw_log": f"runs/{scenario['scenario']}/rep1.log",
            "vllm_version": samples[0]["vllm_version"],
            "model": args.model,
            "revision": args.revision,
        }
        for metric, unit, direction, values in (
            ("wall_seconds", "s", "lower_is_better", wall),
            ("tokens_per_second", "tokens/s", "higher_is_better", rate),
            ("peak_rss_mib", "MiB", "lower_is_better", rss),
        ):
            entry = build_result(scenario, metric, unit, direction, values, extra)
            results[entry["source_name"]] = entry

    payload = {
        "software": "vllm",
        "category": "SearchRec",
        "benchmark": "offline generation (greedy, fixed seed)",
        "generated_at": None,
        "parameters": {
            "measurement_reps": args.reps,
            "warmup_reps": args.warmup_reps,
            "offline_measurement": True,
            "strict_parser": True,
            "invocation": "bench_vllm.py --scenario <name> (one engine per process)",
            "model": args.model,
            "revision": args.revision,
            "scenarios": {
                scenario["scenario"]: {
                    "prompts": scenario["prompts"],
                    "max_tokens_per_prompt": scenario["max_tokens_per_prompt"],
                    "expected_tokens": scenario["prompts"] * scenario["max_tokens_per_prompt"],
                }
                for scenario in SCENARIOS
            },
        },
        "scenarios": [scenario["scenario"] for scenario in SCENARIOS],
        "results": results,
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"[vllm-parse] wrote {len(results)} metrics to {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
