#!/usr/bin/env python3
"""Normalize three SF10 measurement rounds per resource and load combination."""
import argparse
from collections import defaultdict
import csv
import json
import math
from pathlib import Path
import re
from statistics import mean, stdev
import sys


SPECS = ("4C16G", "16C64G")
TCR = {"1": "0.56", "2": "0.28", "4": "0.14", "8": "0.07"}
HEADER = ["operation_type", "scheduled_start_time", "actual_start_time",
          "execution_duration_MICROSECONDS", "result_code", "original_start_time"]


def operation_type(name):
    name = name.rsplit(".", 1)[-1]
    for prefix, label, limit in (("LdbcQuery", "IC", 14), ("LdbcShortQuery", "IS", 7), ("LdbcUpdate", "IU", 8)):
        match = re.fullmatch(prefix + r"(\d+)[A-Za-z]*", name)
        if match and 1 <= int(match[1]) <= limit:
            return f"{label}{int(match[1])}"
    raise ValueError(f"unknown SF10 operation: {name!r}")


def measurement(path):
    samples = defaultdict(list)
    first = None
    last = count = 0
    with path.open(newline="", encoding="utf-8") as input_file:
        rows = csv.reader(input_file, delimiter="|")
        if next(rows, []) != HEADER:
            raise ValueError(f"unexpected LDBC measurement CSV header: {path}")
        for row in rows:
            if len(row) != len(HEADER):
                raise ValueError(f"invalid row in {path}")
            operation = operation_type(row[0])
            start_us = int(row[2]) * 1000
            duration = int(row[3])
            if start_us <= 0 or duration < 0:
                raise ValueError(f"invalid LDBC time in {path}")
            first = start_us if first is None else min(first, start_us)
            last = max(last, start_us + duration)
            samples[operation].append(duration)
            count += 1
    if first is None or last <= first:
        raise ValueError(f"empty or zero-duration measurement: {path}")
    return count * 1_000_000 / (last - first), count, samples


def parse(root):
    results = {}
    round_details = {}
    expected = {f"{spec}-x{load}-r{rep}" for spec in SPECS for load in TCR for rep in range(1, 4)}
    if {entry.name for entry in root.iterdir() if entry.is_dir()} != expected:
        raise ValueError("expected 24 SF10 rounds across all resource and load combinations")

    def add(group, key, value, unit, direction):
        if not math.isfinite(value):
            raise ValueError(f"non-finite metric: {group}/{key}")
        results[f"{group}/{key}"] = {"group": group, "value": value, "unit": unit, "direction": direction}

    missing_operations = {}
    operation_samples = {}
    expected_operations = {f"{kind}{i}" for kind, limit in (("IC", 14), ("IS", 7), ("IU", 8))
                           for i in range(1, limit + 1)}
    for spec in SPECS:
        for load in TCR:
            group = f"{spec}/x{load}"
            samples = defaultdict(list)
            rates = []
            round_details[group] = []
            for rep in range(1, 4):
                name = f"{spec}-x{load}-r{rep}"
                directory = root / name
                if ((directory / "exit-code.txt").read_text().strip() != "0" or
                        "Workload completed successfully" not in (directory / "driver.log").read_text()):
                    raise ValueError(f"Driver did not complete: {name}")
                logs = sorted(directory.glob("*-results_log.csv"))
                if len(logs) != 2 or sum("-WARMUP-" in log.name for log in logs) != 1:
                    raise ValueError(f"expected one warmup and one measurement CSV: {name}")
                path = next(log for log in logs if "-WARMUP-" not in log.name)
                rate, count, by_operation = measurement(path)
                rates.append(rate)
                round_details[group].append({"round": rep, "throughput": rate, "operations": count})
                for operation, latencies in by_operation.items():
                    samples[operation].extend(latencies)
            average = mean(rates)
            for metric, value in (("throughput", average), ("throughput_min", min(rates)), ("throughput_max", max(rates))):
                add(group, metric, value, "ops/s", "higher_is_better")
            add(group, "throughput_cv", stdev(rates) / average, "ratio", "lower_is_better")
            if absent := expected_operations - samples.keys():
                missing_operations[group] = sorted(absent)
            operation_samples[group] = {operation: len(values) for operation, values in sorted(samples.items())}
            for operation, latencies in sorted(samples.items()):
                latencies.sort()
                add(group, f"{operation}/mean", mean(latencies) / 1000, "ms", "lower_is_better")
                add(group, f"{operation}/p99", latencies[math.ceil(0.99 * len(latencies)) - 1] / 1000, "ms", "lower_is_better")
    manifest = Path(__file__).resolve().parents[1] / "sf10-inputs.txt"
    dataset_hashes = {filename: checksum for _, filename, _, checksum in
                      (line.split() for line in manifest.read_text().splitlines())}
    return {"parameters": {
        "dataset_sha256": dataset_hashes,
        "scale_factor": 10, "warmup_scan": 6000, "measurement_scan": 30994, "rounds": 3,
        "update_interleave_ms": 466, "short_read_dissipation": 0.2, "read_workers": 16,
        "driver_heap": "8G", "driver_logical_cpus": 32, "time_compression_ratios": TCR,
        "database_resources": {"4C16G": {"memory_gib": 16, "heap_gib": 4, "pagecache_gib": 8},
                               "16C64G": {"memory_gib": 64, "heap_gib": 16, "pagecache_gib": 32}},
        "driver_commit": "4cd13735f964406ad34f34ccd5bef4d6e6c284d0",
        "cypher_commit": "faee974fd8f2648abafb3e471fd8be779ca947d5",
    }, "results": results, "rounds": round_details, "unobserved_operations": missing_operations, "operation_samples": operation_samples}


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("rounds", type=Path)
    cli.add_argument("output", type=Path)
    args = cli.parse_args()
    try:
        result = parse(args.rounds)
        args.output.write_text(json.dumps(result, indent=2, allow_nan=False) + "\n", encoding="utf-8")
    except (OSError, ValueError) as exc:
        print(f"Neo4j SF10 results: {exc}", file=sys.stderr)
        sys.exit(50)
