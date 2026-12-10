#!/usr/bin/env python3
"""Write the build_variant.json evidence file for one DiskANN variant."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--variant", required=True)
    parser.add_argument("--architecture", required=True)
    parser.add_argument("--version", required=True)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--image", required=True)
    parser.add_argument("--compiler", required=True)
    parser.add_argument("--patch-name", required=True)
    parser.add_argument("--patch-sha", required=True)
    parser.add_argument("--fast-diskann", choices=("ON", "OFF"), required=True)
    parser.add_argument("--build-dir", type=Path, required=True)
    parser.add_argument("--data-dir", type=Path, required=True)
    parser.add_argument("--index-dir", type=Path, required=True)
    parser.add_argument("--build-threads", type=int, required=True)
    parser.add_argument("--search-threads", type=int, required=True)
    parser.add_argument("--beamwidth", type=int, required=True)
    parser.add_argument("--k", type=int, required=True)
    parser.add_argument("--l-values", required=True)
    parser.add_argument("--reps", type=int, required=True)
    parser.add_argument("--warmups", type=int, required=True)
    parser.add_argument("--source-sha", required=True)
    parser.add_argument("--dataset-sha", required=True)
    return parser.parse_args()


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def main() -> int:
    args = parse_args()
    binaries = {
        name: {
            "path": str(args.build_dir / "apps" / name),
            "sha256": sha256(args.build_dir / "apps" / name),
        }
        for name in ("build_disk_index", "search_disk_index")
    }
    dataset = {}
    for key, filename in (
        ("base", "sift_learn.fbin"),
        ("query", "sift_query.fbin"),
        ("ground_truth", "sift_query_learn_gt100"),
    ):
        path = args.data_dir / filename
        dataset[key] = {"path": str(path), "sha256": sha256(path)}

    seconds_file = args.index_dir / "build-seconds.txt"
    build_seconds = None
    if seconds_file.is_file():
        build_seconds = int(seconds_file.read_text(encoding="utf-8").strip())

    payload = {
        "variant": args.variant,
        "architecture": args.architecture,
        "version": args.version,
        "run_id": args.run_id,
        "container_image": args.image,
        "compiler": args.compiler,
        "fast_diskann": args.fast_diskann == "ON",
        "patches": {args.patch_name: args.patch_sha},
        "archives": {
            "DiskANN-0.7.0.tar.gz": args.source_sha,
            "sift-128-euclidean.hdf5": args.dataset_sha,
        },
        "parameters": {
            "variant": args.variant,
            "benchmark": "build_disk_index + search_disk_index",
            "dataset": "SIFT1M (sift-128-euclidean)",
            "points": 1_000_000,
            "dimensions": 128,
            "queries": 10_000,
            "k": args.k,
            "l_values": [int(value) for value in args.l_values.split()],
            "beamwidth": args.beamwidth,
            "build_threads": args.build_threads,
            "search_threads": args.search_threads,
            "reps": args.reps,
            "warmups": args.warmups,
            "index": {
                "R": 64,
                "L": 100,
                "M": 1,
                "QD": 64,
                "search_DRAM_budget_gb": 0.5,
            },
        },
        "binaries": binaries,
        "dataset": dataset,
        "index_prefix": str(args.index_dir / "sift_R64_L100"),
        "index_build_seconds": build_seconds,
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"[diskann] wrote {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
