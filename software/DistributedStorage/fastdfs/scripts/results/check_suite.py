#!/usr/bin/env python3
"""Validate that the combined suite result contains all six benchmarks."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

EXPECTED = (
    "upload", "download", "concurrent",
    "small_files", "large_files", "metadata",
)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path)
    args = parser.parse_args()
    try:
        document = json.loads(args.input.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        print(f"[fastdfs-suite] ERROR: cannot read {args.input}: {exc}", file=sys.stderr)
        return 1
    results = document.get("results") if isinstance(document, dict) else None
    if not isinstance(results, dict):
        print("[fastdfs-suite] ERROR: combined result has no results object", file=sys.stderr)
        return 1
    missing = [name for name in EXPECTED if name not in results]
    if missing:
        print(f"[fastdfs-suite] ERROR: missing benchmarks: {', '.join(missing)}", file=sys.stderr)
        return 1
    print(f"[fastdfs-suite] all {len(EXPECTED)} benchmarks present")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
