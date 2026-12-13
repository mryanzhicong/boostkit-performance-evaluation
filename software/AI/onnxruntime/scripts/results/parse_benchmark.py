#!/usr/bin/env python3
"""Turn the raw benchmark JSON into the case's results.json.

The parser never measures and never repairs: it validates the raw file against
the matrix the case promises (2 models x 3 batch sizes, ``--reps`` samples each,
all with the pinned inference count), recomputes the medians and fails loudly on
any deviation.  A missing or extra sample is an error, not something to fill in.

Metric naming (stable; the dashboard groups on it):
    source_name = <model>/bs<batch>          e.g. bst_mmoe/bs32
    group       = <model>                    e.g. bst_mmoe
    subgroup    = batch <n>                  e.g. batch 32
"""

from __future__ import annotations

import argparse
import json
import statistics
import sys

UNIT = "ms"
DIRECTION = "lower_is_better"
EXPECTED_MODELS = ("bst_mmoe", "wd_dcn")
EXPECTED_BATCHES = (32, 64, 128)
EXPECTED_INFERENCES = 1000


def fail(message: str) -> "NoReturn":  # type: ignore[name-defined]
    raise SystemExit(f"ERROR: {message}")


def validate(raw: dict, reps: int, version: str) -> None:
    if raw.get("schema") != 1:
        fail(f"unsupported raw schema: {raw.get('schema')!r}")
    if raw.get("software") != "onnxruntime":
        fail(f"raw file is for {raw.get('software')!r}, not onnxruntime")
    if version and raw.get("version") != version:
        fail(f"raw file reports version {raw.get('version')!r}, expected {version!r}")

    params = raw.get("params") or {}
    if params.get("inferences_per_sample") != EXPECTED_INFERENCES:
        fail(f"raw file used {params.get('inferences_per_sample')!r} inferences, expected {EXPECTED_INFERENCES}")
    if reps and params.get("reps") != reps:
        fail(f"raw file recorded {params.get('reps')!r} reps, expected {reps}")
    if params.get("warmups", 0) < 1:
        fail("raw file recorded no warm-up sample")
    if list(params.get("batch_sizes") or []) != list(EXPECTED_BATCHES):
        fail(f"raw file measured batches {params.get('batch_sizes')!r}, expected {list(EXPECTED_BATCHES)}")
    if list(params.get("models") or []) != list(EXPECTED_MODELS):
        fail(f"raw file measured models {params.get('models')!r}, expected {list(EXPECTED_MODELS)}")
    if not raw.get("cpu_list"):
        fail("raw file does not record the CPU slice it was pinned to")

    scenarios = raw.get("scenarios") or []
    seen: dict[tuple[str, int], dict] = {}
    for scenario in scenarios:
        key = (scenario.get("model"), scenario.get("batch_size"))
        if key in seen:
            fail(f"duplicate scenario in the raw file: {key}")
        seen[key] = scenario

    expected_keys = {(model, batch) for model in EXPECTED_MODELS for batch in EXPECTED_BATCHES}
    missing = expected_keys - set(seen)
    if missing:
        fail(f"scenarios missing from the raw file: {sorted(missing)}")
    extra = set(seen) - expected_keys
    if extra:
        fail(f"unexpected scenarios in the raw file: {sorted(extra)}")

    for key, scenario in sorted(seen.items()):
        samples = scenario.get("samples") or []
        if len(samples) != reps:
            fail(f"scenario {key} has {len(samples)} samples, expected {reps}")
        for index, value in enumerate(samples, start=1):
            if not isinstance(value, (int, float)) or not (0 < float(value) < 86400):
                fail(f"scenario {key} sample {index} is not a plausible latency: {value!r}")
        median = statistics.median([float(value) for value in samples])
        recorded = scenario.get("median_ms")
        # The driver rounds its medians to 4 decimals, so the recomputation is
        # compared at that granularity.
        if recorded is None or abs(round(float(recorded), 4) - round(median, 4)) > 0:
            fail(f"scenario {key} records median {recorded!r}, recomputed {median!r}")


def build_results(raw: dict) -> dict:
    # The framework's metric collection reads `results` as an object keyed by
    # metric name, so each scenario becomes one key (its source_name).
    results: dict[str, dict] = {}
    for model in EXPECTED_MODELS:
        for batch in EXPECTED_BATCHES:
            scenario = next(
                item for item in raw["scenarios"]
                if item["model"] == model and item["batch_size"] == batch
            )
            samples = [float(value) for value in scenario["samples"]]
            median = statistics.median(samples)
            results[f"{model}/bs{batch}"] = {
                "name": f"{model}/bs{batch}/latency_ms",
                "source_name": f"{model}/bs{batch}",
                "value": round(median, 4),
                "median": round(median, 4),
                "min": round(min(samples), 4),
                "max": round(max(samples), 4),
                "unit": UNIT,
                "direction": DIRECTION,
                "group": model,
                "subgroup": f"batch {batch}",
                "samples": [round(value, 4) for value in samples],
                "inferences_per_sample": raw["params"]["inferences_per_sample"],
            }
    return {
        "schema": 1,
        "software": raw["software"],
        "version": raw["version"],
        "architecture": raw["architecture"],
        "variant": "base",
        "cpu_list": raw["cpu_list"],
        "cores": raw.get("cores", 0),
        "threads": raw.get("threads", 0),
        "params": raw["params"],
        "started_at": raw.get("started_at"),
        "finished_at": raw.get("finished_at"),
        "duration_s": raw.get("duration_s"),
        "statistic": "median",
        "results": results,
        "summary": {
            "metric_count": len(results),
            "samples_per_metric": raw["params"]["reps"],
            "total_samples": len(results) * raw["params"]["reps"],
            "fastest": min(results.values(), key=lambda item: item["value"])["source_name"],
            "slowest": max(results.values(), key=lambda item: item["value"])["source_name"],
        },
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="parse the raw ORT benchmark JSON")
    parser.add_argument("raw_json")
    parser.add_argument("output_json")
    parser.add_argument("--reps", type=int, default=6)
    parser.add_argument("--version", default="1.26.0")
    args = parser.parse_args()

    with open(args.raw_json, "r", encoding="utf-8") as handle:
        raw = json.load(handle)
    validate(raw, args.reps, args.version)
    payload = build_results(raw)
    with open(args.output_json, "w", encoding="utf-8") as handle:
        json.dump(payload, handle, indent=2, sort_keys=True)
        handle.write("\n")

    for item in payload["results"].values():
        print(f"{item['source_name']:<16} median {item['value']:>9.4f} {item['unit']} "
              f"(min {item['min']:.4f}, max {item['max']:.4f}, n={len(item['samples'])})")
    print(f"wrote {args.output_json}: {payload['summary']['metric_count']} metrics, "
          f"{payload['summary']['total_samples']} samples")
    return 0


if __name__ == "__main__":
    sys.exit(main())
