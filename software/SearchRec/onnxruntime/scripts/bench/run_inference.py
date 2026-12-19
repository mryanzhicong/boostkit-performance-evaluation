#!/usr/bin/env python3
"""Run one ORT inference sample: 1000 inferences over a dense subgraph.

Ported from the kit's ``run_dense.py`` with the same measurement semantics:

  * the session keeps ONNX Runtime's default ``ORT_ENABLE_ALL`` graph
    optimisation, ``ORT_PARALLEL`` execution mode and spinning disabled,
  * inputs are random (``np.random.RandomState(seed)``, one seed per inference)
    and generated *before* the timed window in chunks of ``--chunk`` so memory
    stays bounded,
  * only ``session.run`` calls are accumulated into the reported elapsed time,
  * output is a single JSON line prefixed with ``ONNX_RESULT `` so the driver can
    parse it without regexes over free text.

The kit additionally imports ``onnx`` to ``onnx.load`` the model, but never uses
the result (input metadata comes from ``session.get_inputs()``), so this port
drops that dependency.
"""

from __future__ import annotations

import argparse
import concurrent.futures
import json
import logging
import os
import sys
import time

import numpy as np
import onnxruntime as ort

LOGGER = logging.getLogger("onnxruntime.run_inference")

ONNX_DTYPE_TO_NP = {
    1: np.float32, 2: np.uint8, 3: np.int8, 4: np.uint16,
    5: np.int16, 6: np.int32, 7: np.int64, 8: object,
    9: np.bool_, 10: np.float16, 11: np.float64, 12: np.uint32,
    13: np.uint64,
}


def parse_shape(shape_list: list[object], batch_size: int) -> list[int]:
    """Resolve a model input shape, replacing dynamic dimensions with the batch."""
    resolved: list[int] = []
    for dim in shape_list:
        if isinstance(dim, int) and dim > 0:
            resolved.append(dim)
        else:
            resolved.append(batch_size)
    return resolved or [batch_size]


def generate_random_input(name, shape, dtype_int, batch_size, rng):
    """Generate one input tensor, mirroring the kit's sparse/embedding rules."""
    np_dtype = ONNX_DTYPE_TO_NP.get(dtype_int, np.float32)
    resolved = parse_shape(shape, batch_size)

    if name.endswith("/shape:0"):
        return np.array([batch_size, 1], dtype=np.int64)
    if name.endswith("/indices:0"):
        n = resolved[0] if resolved else batch_size
        indices = np.zeros((n, 2), dtype=np.int64)
        indices[:, 0] = np.arange(min(n, batch_size), dtype=np.int64) % batch_size
        indices[:, 1] = np.arange(n, dtype=np.int64)
        return indices
    if name.endswith("/values:0"):
        n = resolved[0] if resolved else batch_size
        if np.issubdtype(np_dtype, np.integer):
            return rng.randint(0, 100, size=n).astype(np_dtype)
        return rng.randn(n).astype(np_dtype)
    if name.startswith("EmbeddingLookupCombineOp"):
        if np.issubdtype(np_dtype, np.floating):
            return rng.randn(*resolved).astype(np_dtype)
        return rng.randint(0, 100, size=resolved).astype(np_dtype)
    if np.issubdtype(np_dtype, np.integer):
        return rng.randint(0, 10, size=resolved).astype(np_dtype)
    return rng.randn(*resolved).astype(np_dtype)


def dtype_int_for(type_str: str) -> int:
    """Map an ORT input type string to the kit's ONNX dtype id."""
    if "float16" in type_str:
        return 10
    if "float64" in type_str or "double" in type_str:
        return 11
    if "float" in type_str:
        return 1
    if "int64" in type_str:
        return 7
    if "int32" in type_str:
        return 6
    if "int16" in type_str:
        return 5
    if "uint8" in type_str:
        return 2
    if "int8" in type_str:
        return 3
    if "bool" in type_str:
        return 9
    return 7


def build_feed(task):
    seed, input_meta, batch_size = task
    rng = np.random.RandomState(seed)
    feed = {}
    for name, shape, dtype_int in input_meta:
        feed[name] = generate_random_input(name, shape, dtype_int, batch_size, rng)
    return feed


def create_session(model_path: str, intra_threads: int, inter_threads: int):
    options = ort.SessionOptions()
    options.graph_optimization_level = ort.GraphOptimizationLevel.ORT_ENABLE_ALL
    options.log_severity_level = 3
    options.add_session_config_entry("session.intra_op.allow_spinning", "0")
    options.add_session_config_entry("session.inter_op.allow_spinning", "0")
    options.execution_mode = ort.ExecutionMode.ORT_PARALLEL
    options.intra_op_num_threads = intra_threads
    options.inter_op_num_threads = inter_threads
    try:
        # The kit enables ORT custom ops when the build exposes them (the dense
        # recommendation kernels live there); the plain session is the fallback.
        import onnxruntime.capi.onnxruntime_pybind11_state as rtpy

        rtpy.get_all_opkernel_def()
        session = ort.InferenceSession(model_path, options, providers=["CPUExecutionProvider"])
        rtpy.enable_ort_custom_ops(options)
    except Exception:  # noqa: BLE001 - mirror the kit's best-effort behaviour
        session = ort.InferenceSession(model_path, options, providers=["CPUExecutionProvider"])
    return session


def main() -> int:
    parser = argparse.ArgumentParser(description="one ORT inference sample")
    parser.add_argument("--model-path", required=True)
    parser.add_argument("--model", required=True, help="scenario name (bst_mmoe/wd_dcn)")
    parser.add_argument("--batch-size", type=int, required=True)
    parser.add_argument("--inferences", type=int, default=1000)
    parser.add_argument("--chunk", type=int, default=50)
    parser.add_argument("--seed", type=int, default=42)
    parser.add_argument("--intra-threads", type=int, default=32)
    parser.add_argument("--inter-threads", type=int, default=16)
    parser.add_argument("--gen-workers", type=int, default=None)
    parser.add_argument("--output-json", default=None)
    args = parser.parse_args()

    logging.basicConfig(
        level=logging.INFO,
        format="[%(asctime)s] %(levelname)-8s %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
        stream=sys.stderr,
    )

    if not os.path.isfile(args.model_path):
        LOGGER.error("model file does not exist: %s", args.model_path)
        return 30
    if args.inferences < 1 or args.chunk < 1:
        LOGGER.error("--inferences and --chunk must be positive")
        return 20

    LOGGER.info("loading model %s (%.1f MB)", args.model_path, os.path.getsize(args.model_path) / 1024 / 1024)
    load_start = time.time()
    session = create_session(args.model_path, args.intra_threads, args.inter_threads)
    load_seconds = time.time() - load_start
    inputs = session.get_inputs()
    outputs = session.get_outputs()
    LOGGER.info(
        "session ready in %.2fs: %d inputs, %d outputs, intra=%d inter=%d",
        load_seconds, len(inputs), len(outputs), args.intra_threads, args.inter_threads,
    )
    input_meta = [
        (item.name, list(item.shape), dtype_int_for(item.type)) for item in inputs
    ]
    for name, shape, dtype_int in input_meta:
        LOGGER.info("  input %s shape=%s dtype_id=%d", name, shape, dtype_int)

    try:
        n_cpus = len(os.sched_getaffinity(0))
    except AttributeError:  # pragma: no cover - non-Linux hosts
        n_cpus = os.cpu_count() or 1
    workers = args.gen_workers or min(n_cpus, args.inferences)
    chunk = max(1, min(args.chunk, args.inferences))

    total_elapsed = 0.0
    result = None
    inference_start = time.time()
    with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as executor:
        for start in range(0, args.inferences, chunk):
            end = min(start + chunk, args.inferences)
            feeds = list(executor.map(
                build_feed,
                [(args.seed + index, input_meta, args.batch_size) for index in range(start, end)],
            ))
            window_start = time.time()
            for feed in feeds:
                result = session.run(None, feed)
            total_elapsed += time.time() - window_start

    ms_per_inference = total_elapsed * 1000.0 / args.inferences
    payload = {
        "model": args.model,
        "batch_size": args.batch_size,
        "inferences": args.inferences,
        "elapsed_s": round(total_elapsed, 6),
        "ms_per_inference": round(ms_per_inference, 4),
        "intra_threads": args.intra_threads,
        "inter_threads": args.inter_threads,
        "seed": args.seed,
        "chunk": chunk,
        "workers": workers,
        "load_seconds": round(load_seconds, 3),
        "wall_seconds": round(time.time() - inference_start, 3),
        "affinity_cpus": n_cpus,
        "output_shapes": [list(array.shape) for array in (result or [])],
        "output_dtypes": [str(array.dtype) for array in (result or [])],
    }
    if args.output_json:
        with open(args.output_json, "w", encoding="utf-8") as handle:
            json.dump(payload, handle, indent=2, sort_keys=True)
            handle.write("\n")
    print("Inference succeeded in %.3fs (%.4f ms/inference)" % (total_elapsed, ms_per_inference))
    print("ONNX_RESULT " + json.dumps(payload, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
