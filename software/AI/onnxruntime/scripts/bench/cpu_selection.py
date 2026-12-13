#!/usr/bin/env python3
"""Derive the measurement CPU slice from the live host topology.

The ORT kit measures on a 16-core / 32-thread slice (``numactl -C "0-31"`` on the
Kunpeng 950, ``-C "0-15,192-207"`` on the EPYC 9654).  Hardcoding either range
would break on the other machine, so the slice is rebuilt from
``/sys/devices/system/cpu/<cpu>/topology`` every run:

  1. restrict to CPUs this process may actually use (the runner's affinity mask),
  2. group them by (package, core) so SMT siblings stay together,
  3. keep the first N cores of one package (NUMA-local, like the kit's slices),
  4. return every allowed thread of those cores, compressed to docker's
     ``--cpuset-cpus`` syntax.

Only the Python standard library is used: the helper runs on the host before the
container exists.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
from pathlib import Path

CPU_ROOT = Path("/sys/devices/system/cpu")


def _read(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8").strip()
    except OSError:
        return ""


def allowed_cpus() -> list[int]:
    try:
        return sorted(os.sched_getaffinity(0))
    except AttributeError:  # pragma: no cover - non-Linux hosts
        return list(range(os.cpu_count() or 1))


def cpu_topology(cpu: int) -> dict[str, int] | None:
    base = CPU_ROOT / f"cpu{cpu}" / "topology"
    package = _read(base / "physical_package_id")
    core = _read(base / "core_id")
    if not package or not core:
        return None
    return {"package": int(package), "core": int(core)}


def group_cores(cpus: list[int]) -> dict[tuple[int, int], list[int]]:
    cores: dict[tuple[int, int], list[int]] = {}
    for cpu in cpus:
        topo = cpu_topology(cpu)
        if topo is None:
            # Container-visible CPU without host topology: treat it as its own core.
            cores[(cpu, cpu)] = [cpu]
            continue
        cores.setdefault((topo["package"], topo["core"]), []).append(cpu)
    return cores


def select_slice(cores: int) -> dict[str, object]:
    if cores < 1:
        raise SystemExit("ERROR: --cores must be positive")
    cpus = allowed_cpus()
    if not cpus:
        raise SystemExit("ERROR: the process has no usable CPU in its affinity mask")
    grouped = group_cores(cpus)
    if not grouped:
        raise SystemExit("ERROR: cannot read any CPU topology from /sys")
    ordered = sorted(grouped.items(), key=lambda item: (item[0][0], item[0][1], min(item[1])))
    first_package = ordered[0][0][0]
    local = [item for item in ordered if item[0][0] == first_package]
    chosen = (local if len(local) >= cores else ordered)[:cores]
    selected = sorted(cpu for _key, siblings in chosen for cpu in siblings)
    threads_per_core = max(len(siblings) for _key, siblings in chosen)
    return {
        "cpu_list": compress(selected),
        "cpus": selected,
        "cores": len(chosen),
        "threads": len(selected),
        "threads_per_core": threads_per_core,
        "package": first_package,
        "remaining_cores": len(ordered) - len(chosen),
    }


def compress(cpus: list[int]) -> str:
    ranges: list[str] = []
    start = previous = cpus[0]
    for cpu in cpus[1:]:
        if cpu == previous + 1:
            previous = cpu
            continue
        ranges.append(f"{start}-{previous}" if start != previous else str(start))
        start = previous = cpu
    ranges.append(f"{start}-{previous}" if start != previous else str(start))
    return ",".join(ranges)


def parse_cpu_list(text: str) -> list[int]:
    cpus: list[int] = []
    for token in re.split(r"[,\s]+", text.strip()):
        if not token:
            continue
        if "-" in token:
            lo, hi = token.split("-", 1)
            cpus.extend(range(int(lo), int(hi) + 1))
        else:
            cpus.append(int(token))
    return cpus


def main() -> int:
    parser = argparse.ArgumentParser(description="select the measurement CPU slice")
    parser.add_argument("--cores", type=int, default=16)
    parser.add_argument("--json", type=Path, default=None, help="write the selection here")
    args = parser.parse_args()

    result = select_slice(args.cores)
    payload = json.dumps(result, indent=2, sort_keys=True)
    if args.json is not None:
        args.json.parent.mkdir(parents=True, exist_ok=True)
        args.json.write_text(payload + "\n", encoding="utf-8")
    print(json.dumps(result, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
