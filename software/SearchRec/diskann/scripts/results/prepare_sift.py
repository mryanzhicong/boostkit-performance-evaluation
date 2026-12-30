#!/usr/bin/env python3
"""Convert the ann-benchmarks SIFT1M HDF5 file to DiskANN binary inputs."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import h5py
import numpy as np


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", type=Path, required=True)
    parser.add_argument("--output-dir", type=Path, required=True)
    parser.add_argument("--expected-points", type=int, default=1_000_000)
    parser.add_argument("--expected-dimension", type=int, default=128)
    parser.add_argument("--expected-queries", type=int, default=10_000)
    parser.add_argument("--expected-neighbors", type=int, default=100)
    return parser.parse_args()


def require_dataset(handle: h5py.File, name: str) -> h5py.Dataset:
    if name not in handle:
        raise RuntimeError(f"HDF5 file has no dataset {name!r}; keys: {sorted(handle.keys())}")
    return handle[name]


def write_fbin(path: Path, array: np.ndarray) -> None:
    array = np.ascontiguousarray(array, dtype="<f4")
    if array.ndim != 2:
        raise RuntimeError(f"expected a 2-D array for {path}, got {array.shape}")
    with path.open("wb") as handle:
        np.asarray(array.shape, dtype="<i4").tofile(handle)
        array.tofile(handle)


def write_groundtruth(path: Path, neighbors: np.ndarray, distances: np.ndarray) -> None:
    neighbors = np.ascontiguousarray(neighbors, dtype="<i4")
    distances = np.ascontiguousarray(distances, dtype="<f4")
    if neighbors.shape != distances.shape or neighbors.ndim != 2:
        raise RuntimeError(
            f"ground truth shape mismatch: neighbors={neighbors.shape}, distances={distances.shape}"
        )
    with path.open("wb") as handle:
        np.asarray(neighbors.shape, dtype="<i4").tofile(handle)
        neighbors.tofile(handle)
        distances.tofile(handle)


def main() -> int:
    args = parse_args()
    if not args.input.is_file():
        raise SystemExit(f"input HDF5 is missing: {args.input}")
    args.output_dir.mkdir(parents=True, exist_ok=True)

    with h5py.File(args.input, "r") as handle:
        train = require_dataset(handle, "train")[:]
        query = require_dataset(handle, "test")[:]
        neighbors = require_dataset(handle, "neighbors")[:]
        distances = require_dataset(handle, "distances")[:]

    expected = (
        args.expected_points,
        args.expected_dimension,
    )
    if train.shape != expected:
        raise SystemExit(f"train shape {train.shape} does not match expected {expected}")
    if query.shape != (args.expected_queries, args.expected_dimension):
        raise SystemExit(
            f"query shape {query.shape} does not match "
            f"{(args.expected_queries, args.expected_dimension)}"
        )
    if neighbors.shape != (args.expected_queries, args.expected_neighbors):
        raise SystemExit(
            f"neighbors shape {neighbors.shape} does not match "
            f"{(args.expected_queries, args.expected_neighbors)}"
        )
    if distances.shape != neighbors.shape:
        raise SystemExit(f"distances shape {distances.shape} != neighbors {neighbors.shape}")
    if not np.isfinite(train).all() or not np.isfinite(query).all():
        raise SystemExit("SIFT vectors contain NaN or infinity")
    if not np.isfinite(distances).all():
        raise SystemExit("SIFT ground-truth distances contain NaN or infinity")
    if neighbors.min() < 0 or neighbors.max() >= train.shape[0]:
        raise SystemExit("ground-truth neighbour IDs are outside the base set")

    base_file = args.output_dir / "sift_learn.fbin"
    query_file = args.output_dir / "sift_query.fbin"
    gt_file = args.output_dir / "sift_query_learn_gt100"
    write_fbin(base_file, train)
    write_fbin(query_file, query)
    write_groundtruth(gt_file, neighbors, distances)

    summary = {
        "input": str(args.input),
        "base": {"path": str(base_file), "points": int(train.shape[0]), "dimensions": int(train.shape[1])},
        "query": {"path": str(query_file), "queries": int(query.shape[0]), "dimensions": int(query.shape[1])},
        "ground_truth": {
            "path": str(gt_file),
            "queries": int(neighbors.shape[0]),
            "neighbors": int(neighbors.shape[1]),
        },
    }
    print(json.dumps(summary, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, RuntimeError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        raise SystemExit(1)
