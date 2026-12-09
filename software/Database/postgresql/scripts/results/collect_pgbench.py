#!/usr/bin/env python3
"""Normalize the official pgbench summaries from the PostgreSQL OLTP matrix."""

from __future__ import annotations

import argparse
import json
import math
import os
import re
from datetime import datetime, timezone
from pathlib import Path

RUN_NAME = re.compile(r"run-(read_only|read_write|write_only)-clients(\d+)\.log")
TRANSACTIONS = re.compile(r"^number of transactions actually processed:\s+(\d+)\s*$", re.M)
FAILED = re.compile(r"^number of failed transactions:\s+(\d+)\b", re.M)
LATENCY_AVERAGE = re.compile(r"^latency average = ([0-9.]+) ms\s*$", re.M)
INITIAL_CONNECTION = re.compile(r"^initial connection time = ([0-9.]+) ms\s*$", re.M)
TPS = re.compile(r"^tps = ([0-9.]+) \(without initial connection time\)\s*$", re.M)

# pgbench prints "latency stddev" only when more than one client is used, so it
# cannot appear in a uniform matrix; the third column is the initial connection
# time, which pgbench reports for every client count.
FIELDS = (
    ("TPS", TPS, "transactions/s", "higher_is_better"),
    ("latency average", LATENCY_AVERAGE, "ms", "lower_is_better"),
    ("initial connection time", INITIAL_CONNECTION, "ms", "lower_is_better"),
)
SCENARIOS = ("read_only", "read_write", "write_only")
CLIENTS = (1, 32, 128, 256)


def collect(runs_dir: Path) -> dict[str, dict]:
    expected = {(scenario, clients) for scenario in SCENARIOS for clients in CLIENTS}
    found = set()
    results = {}
    for path in sorted(runs_dir.glob("run-*.log")):
        match = RUN_NAME.fullmatch(path.name)
        if match is None:
            raise ValueError(f"unexpected pgbench run file: {path}")
        scenario, clients_text = match.groups()
        clients = int(clients_text)
        key = (scenario, clients)
        if key not in expected or key in found:
            raise ValueError(f"unexpected or duplicate pgbench scenario: {path}")
        found.add(key)
        output = path.read_text(encoding="utf-8", errors="replace")
        if re.search(r"^(pgbench: (error|fatal)|FATAL:)", output, re.M):
            raise ValueError(f"pgbench run log contains a fatal error: {path}")
        processed = TRANSACTIONS.findall(output)
        if len(processed) != 1:
            raise ValueError(f"expected one processed-transaction summary in {path}, got {len(processed)}")
        if int(processed[0]) <= 0:
            raise ValueError(f"pgbench reported no processed transactions in {path}")
        failed = FAILED.findall(output)
        if failed and any(int(value) != 0 for value in failed):
            raise ValueError(f"pgbench reported failed transactions in {path}: {failed}")
        for field, pattern, unit, direction in FIELDS:
            values = pattern.findall(output)
            if len(values) != 1:
                raise ValueError(f"expected one {field} summary in {path}, got {len(values)}")
            value = float(values[0])
            if not math.isfinite(value) or value <= 0:
                raise ValueError(f"invalid {field} in {path}: {value}")
            source_name = f"pgbench {scenario} --clients={clients}: {field}"
            results[source_name] = {
                "source_name": source_name,
                "scenario": scenario,
                "threads": clients,
                "source_field": field,
                "value": value,
                "unit": unit,
                "direction": direction,
                "source_file": str(path.relative_to(runs_dir.parent)),
            }
    if found != expected:
        missing = sorted(expected - found)
        raise ValueError(f"missing {len(missing)} pgbench runs: {missing[:5]}")
    return results


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("runs_dir", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    try:
        results = collect(args.runs_dir)
    except (OSError, ValueError) as exc:
        parser.exit(1, f"[postgresql] ERROR: {exc}\n")
    args.output.write_text(
        json.dumps(
            {
                "software": "postgresql",
                "version": os.environ["SOFTWARE_VERSION"],
                "architecture": os.environ["EXPECTED_ARCH"],
                "variant": os.environ.get("PERF_VARIANT", "base"),
                "timestamp": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
                "parameters": {
                    "variant": os.environ.get("PERF_VARIANT", "base"),
                    "client": "pgbench 18.7 (upstream tarball, host-side client)",
                    "database": "pgbench (scale 100: 10,000,000 accounts)",
                    "scenarios": list(SCENARIOS),
                    "threads": [256, 128, 32, 1],
                    "warmup_seconds": 60,
                    "measurement_seconds": 60,
                    "container_resources": "8U32G (NUMA node 3)",
                },
                "results": results,
            },
            indent=2,
            allow_nan=False,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"[postgresql] normalized {len(results)} pgbench measurements")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
