#!/usr/bin/env python3
"""Choose a 32-CPU cpuset when the runner differs from the reference x86 host.

The historical x86_64 reference cpuset is ``24-39,216-231``.  A replacement
runner may expose a different topology, so fall back to the first 32 CPUs in
this process' affinity mask, skipping CPU 0 when possible.  The selected set is
recorded in the run log and result metadata by the caller; it is never silently
mixed with an aarch64 cpuset.
"""

from __future__ import annotations

import os
import sys

CPUSET_SIZE = 32


def select_cpuset(cpus: list[int] | None = None) -> list[int]:
    available = sorted(os.sched_getaffinity(0) if cpus is None else cpus)
    if len(available) < CPUSET_SIZE:
        raise SystemExit(
            f"only {len(available)} CPUs are available; {CPUSET_SIZE} are required"
        )
    start = 1 if available[0] == 0 else 0
    chosen = available[start : start + CPUSET_SIZE]
    if len(chosen) < CPUSET_SIZE:
        chosen = available[:CPUSET_SIZE]
    return chosen


def format_cpuset(cpus: list[int]) -> str:
    return ",".join(str(cpu) for cpu in cpus)


def main() -> int:
    print(format_cpuset(select_cpuset()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
