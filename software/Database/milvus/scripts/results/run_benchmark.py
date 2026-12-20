#!/usr/bin/env python3
"""Milvus + ann-benchmarks baseline harness (client side), two indexes per run.

The Milvus standalone server runs inside the case container (16 CPU / 64 GiB
limits, embedded etcd and local storage).  This harness runs on the runner
host: it loads an ann-benchmarks dataset (default: sift-128-euclidean), inserts
the base vectors **once**, then loops over the configured indexes (default:
HNSW and SCANN), building each index on the same collection and measuring
search throughput and recall@10 for several client process counts, following
the ann-benchmarks protocol (single-vector queries, `--parallelism` workers,
ground truth taken from the dataset file).

Every (index, parallelism) scenario runs one warm-up round plus the requested
number of measured rounds; all samples are kept in the result file and the run
fails when any scenario's median recall@10 drops below 0.95.
"""

from __future__ import annotations

import argparse
import json
import multiprocessing as mp
import statistics
import sys
import time
from pathlib import Path

import h5py
import numpy as np

RECALL_K = 10
INSERT_BATCH = 1000
INDEX_FIELD = "vector"
INDEX_NAME = "vector"


def log(message: str) -> None:
    print(f"[milvus-benchmark] {message}", flush=True)


def load_dataset(path: Path, limit_base: int | None) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    with h5py.File(path, "r") as handle:
        base = np.asarray(handle["train"], dtype=np.float32)
        queries = np.asarray(handle["test"], dtype=np.float32)
        neighbours = np.asarray(handle["neighbors"], dtype=np.int64)
    if limit_base is not None and limit_base < len(base):
        base = base[:limit_base]
        distances = (
            (queries ** 2).sum(1)[:, None]
            + (base ** 2).sum(1)[None, :]
            - 2.0 * queries @ base.T
        )
        neighbours = np.argsort(distances, axis=1)[:, :RECALL_K]
    return base, queries, np.asarray(neighbours, dtype=np.int64)


def connect_with_retry(host: str, port: str, version: str, attempts: int = 60) -> None:
    from pymilvus import connections, utility

    last_error: Exception | None = None
    for _ in range(attempts):
        try:
            connections.connect("default", host=host, port=port)
            server_version = utility.get_server_version()
            normalized_server_version = server_version.strip()
            if normalized_server_version.startswith("pkg/"):
                normalized_server_version = normalized_server_version[4:]
            if normalized_server_version.lstrip("v") != version.strip().lstrip("v"):
                raise RuntimeError(
                    f"server version {server_version} != expected {version}")
            log(f"connected to Milvus {server_version} at {host}:{port}")
            return
        except Exception as exc:  # pragma: no cover - start-up retry
            last_error = exc
            time.sleep(2)
    raise RuntimeError(f"cannot connect to Milvus at {host}:{port}: {last_error}")


def create_collection(collection_name: str, dim: int, base: np.ndarray):
    """Create the collection and insert the base vectors once per run."""
    from pymilvus import (Collection, CollectionSchema, DataType, FieldSchema,
                          utility)

    if utility.has_collection(collection_name):
        utility.drop_collection(collection_name)
    schema = CollectionSchema(
        fields=[
            FieldSchema("id", DataType.INT64, is_primary=True),
            FieldSchema(INDEX_FIELD, DataType.FLOAT_VECTOR, dim=dim),
        ],
        description="ann-benchmarks baseline",
    )
    collection = Collection(collection_name, schema, consistency_level="Bounded")
    rows = len(base)
    for start in range(0, rows, INSERT_BATCH):
        stop = min(start + INSERT_BATCH, rows)
        collection.insert([list(range(start, stop)), base[start:stop].tolist()])
    collection.flush()
    if collection.num_entities != rows:
        raise RuntimeError(f"inserted {collection.num_entities} entities, expected {rows}")
    log(f"inserted {collection.num_entities} base vectors once for all indexes")
    return collection


def apply_index(collection, index_type: str, index_params: dict, collection_name: str) -> None:
    """(Re)build the vector index so the next index type can be measured."""
    from pymilvus import utility

    collection.release()
    if collection.has_index():
        collection.drop_index(index_name=INDEX_NAME)
        log(f"dropped the previous index before measuring {index_type}")
    collection.create_index(
        INDEX_FIELD,
        {"index_type": index_type, "metric_type": "L2", "params": index_params},
        index_name=INDEX_NAME,
    )
    utility.wait_for_index_building_complete(collection_name, index_name=INDEX_NAME)
    log(f"index {index_type} ready: "
        f"{utility.index_building_progress(collection_name, index_name=INDEX_NAME)}")
    collection.load()
    utility.wait_for_loading_complete(collection_name)


_WORKER_STATE: dict = {}


def worker_init(host: str, port: str, collection_name: str) -> None:
    from pymilvus import Collection, connections

    connections.connect("worker", host=host, port=port)
    _WORKER_STATE["collection"] = Collection(collection_name, using="worker")


def worker_search(task: tuple[int, list[float], dict]) -> tuple[int, list[int], float]:
    query_index, vector, search_params = task
    collection = _WORKER_STATE["collection"]
    started = time.perf_counter()
    hits = collection.search([vector], INDEX_FIELD, search_params, limit=RECALL_K)
    latency_ms = (time.perf_counter() - started) * 1000.0
    return query_index, [hit.id for hit in hits[0]], latency_ms


def run_round(pool: mp.pool.Pool, queries: np.ndarray, search_params: dict,
              total_queries: int) -> dict:
    tasks = []
    for index in range(total_queries):
        query_index = index % len(queries)
        tasks.append((query_index, queries[query_index].tolist(), search_params))
    started = time.perf_counter()
    results = pool.map(worker_search, tasks, chunksize=max(1, len(tasks) // 64))
    elapsed = time.perf_counter() - started
    latencies = [item[2] for item in results]
    answers = [(item[0], item[1]) for item in results]
    return {
        "queries": len(results),
        "elapsed_s": elapsed,
        "qps": len(results) / elapsed if elapsed > 0 else 0.0,
        "latency_p50_ms": statistics.median(latencies) if latencies else 0.0,
        "latency_p99_ms": float(np.percentile(latencies, 99)) if latencies else 0.0,
        "answers": answers,
    }


def recall_of(answers: list[tuple[int, list[int]]], truth: np.ndarray) -> float:
    hits = 0
    total = 0
    for query_index, found in answers:
        expected = set(int(value) for value in truth[query_index])
        hits += len(expected & set(found))
        total += RECALL_K
    return hits / total if total else 0.0


def measure_index(index_type: str, search_params: dict, parallelisms: list[int],
                  args, queries: np.ndarray, truth: np.ndarray,
                  collection_name: str) -> list[dict]:
    scenarios = []
    for parallelism in parallelisms:
        context = mp.get_context("spawn")
        pool = context.Pool(processes=parallelism, initializer=worker_init,
                            initargs=(args.host, args.port, collection_name))
        try:
            for _ in range(args.warmup):
                run_round(pool, queries, search_params, args.min_queries)
            samples = []
            for rep in range(args.reps):
                sample = run_round(pool, queries, search_params, args.min_queries)
                answers = sample.pop("answers")
                sample["recall_at_10"] = recall_of(answers, truth)
                samples.append(sample)
                log(f"index={index_type} parallelism={parallelism} rep={rep} "
                    f"qps={sample['qps']:.1f} "
                    f"recall@10={sample['recall_at_10']:.4f} "
                    f"p50={sample['latency_p50_ms']:.3f}ms")
        finally:
            pool.close()
            pool.join()
        scenarios.append({
            "index_type": index_type,
            "threads": parallelism,
            "samples": samples,
            "median_qps": statistics.median(item["qps"] for item in samples),
            "median_recall_at_10": statistics.median(
                item["recall_at_10"] for item in samples),
            "median_latency_p50_ms": statistics.median(
                item["latency_p50_ms"] for item in samples),
            "median_latency_p99_ms": statistics.median(
                item["latency_p99_ms"] for item in samples),
        })
    return scenarios


def flatten(index_type: str, scenarios: list[dict]) -> dict:
    """Flatten one index's scenarios into metric-name keyed entries."""
    prefix = index_type.lower()
    flat: dict = {}
    for scenario in scenarios:
        threads = scenario["threads"]
        group = f"{index_type} threads={threads}"
        flat.update({
            f"qps_{prefix}_threads_{threads}": {
                "value": round(scenario["median_qps"], 3), "unit": "queries/s",
                "direction": "higher_is_better", "group": group},
            f"recall_at_10_{prefix}_threads_{threads}": {
                "value": round(scenario["median_recall_at_10"], 6), "unit": "ratio",
                "direction": "higher_is_better", "group": group},
            f"latency_p50_ms_{prefix}_threads_{threads}": {
                "value": round(scenario["median_latency_p50_ms"], 3), "unit": "ms",
                "direction": "lower_is_better", "group": group},
            f"latency_p99_ms_{prefix}_threads_{threads}": {
                "value": round(scenario["median_latency_p99_ms"], 3), "unit": "ms",
                "direction": "lower_is_better", "group": group},
        })
    return flat


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--data", required=True)
    parser.add_argument("--results", required=True)
    parser.add_argument("--index-configs", required=True,
                        help='JSON list, e.g. [{"index_type":"HNSW",'
                             '"index_params":{"M":16,"efConstruction":200},'
                             '"search_params":{"ef":128}}]')
    parser.add_argument("--parallelism", default="1,16,64,128")
    parser.add_argument("--reps", type=int, default=5)
    parser.add_argument("--warmup", type=int, default=1)
    parser.add_argument("--min-queries", type=int, default=1000)
    parser.add_argument("--max-base", type=int, default=0)
    parser.add_argument("--version", required=True)
    parser.add_argument("--architecture", required=True)
    parser.add_argument("--collection", default="ann_benchmarks")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", default="19530")
    args = parser.parse_args()

    results_dir = Path(args.results)
    results_dir.mkdir(parents=True, exist_ok=True)
    data_path = Path(args.data)
    if not data_path.is_file():
        log(f"ERROR: dataset is missing: {data_path}")
        return 50

    parallelisms = [int(value) for value in args.parallelism.split(",") if value]
    try:
        index_configs = json.loads(args.index_configs)
    except json.JSONDecodeError as error:
        log(f"ERROR: --index-configs is not valid JSON: {error}")
        return 50
    if not isinstance(index_configs, list) or not index_configs:
        log("ERROR: --index-configs must be a non-empty JSON list")
        return 50
    for entry in index_configs:
        if not isinstance(entry, dict) or not entry.get("index_type"):
            log(f"ERROR: index config is missing index_type: {entry}")
            return 50
        entry.setdefault("index_params", {})
        entry.setdefault("search_params", {})
    index_types = [entry["index_type"] for entry in index_configs]
    if len(set(index_types)) != len(index_types):
        log(f"ERROR: duplicate index types in --index-configs: {index_types}")
        return 50

    limit_base = args.max_base if args.max_base > 0 else None

    base, queries, truth = load_dataset(data_path, limit_base)
    dim = int(base.shape[1])
    log(f"dataset {data_path.name}: base={base.shape} queries={queries.shape} dim={dim}")
    log(f"indexes to measure: {', '.join(index_types)}")

    connect_with_retry(args.host, args.port, args.version)
    collection = create_collection(args.collection, dim, base)

    indexes: list[dict] = []
    flat_results: dict = {}
    failures: list[str] = []
    for entry in index_configs:
        index_type = entry["index_type"]
        apply_index(collection, index_type, entry["index_params"], args.collection)
        scenarios = measure_index(index_type, entry["search_params"],
                                  parallelisms, args, queries, truth,
                                  args.collection)
        indexes.append({
            "index_type": index_type,
            "index_params": entry["index_params"],
            "search_params": entry["search_params"],
            "scenarios": scenarios,
        })
        flat_results.update(flatten(index_type, scenarios))
        failures.extend(
            f"{index_type} parallelism={scenario['threads']} median recall@10 "
            f"{scenario['median_recall_at_10']:.4f} is below 0.95"
            for scenario in scenarios
            if scenario["median_recall_at_10"] < 0.95)

    from pymilvus import utility
    utility.drop_collection(args.collection)

    payload = {
        "software": "milvus",
        "version": args.version,
        "architecture": args.architecture,
        "index_types": index_types,
        "dataset": data_path.name,
        "base_vectors": int(base.shape[0]),
        "query_vectors": int(queries.shape[0]),
        "dimension": dim,
        "warmup_rounds": args.warmup,
        "measured_rounds": args.reps,
        "min_queries_per_round": args.min_queries,
        "recall_k": RECALL_K,
        "indexes": indexes,
        "results": flat_results,
    }
    output = results_dir / "benchmark_milvus.json"
    output.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n",
                      encoding="utf-8")
    log(f"wrote {output} ({len(flat_results)} metrics, {len(indexes)} indexes)")
    if failures:
        for failure in failures:
            log(f"ERROR: {failure}")
        return 60
    log("recall target met for every index and parallelism scenario")
    return 0


if __name__ == "__main__":
    sys.exit(main())
