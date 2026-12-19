#!/usr/bin/env python3
"""PyTorch CPU tensor-op benchmark harness.

One invocation measures one fixed scenario: a deterministic workload with a
fixed seed, a warmup pass and N timed iterations.  The harness writes a JSON
record with per-iteration milliseconds, the thread count actually used and the
torch build version so the strict parser can verify every sample.
"""

from __future__ import annotations

import argparse
import json
import statistics
import sys
import time
from pathlib import Path


def atomic_write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_name(f".{path.name}.tmp")
    temporary.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    temporary.replace(path)


def scenario_matmul_fp32(iterations: int, warmup: int) -> dict:
    import torch

    torch.manual_seed(42)
    a = torch.randn(4096, 4096, dtype=torch.float32)
    b = torch.randn(4096, 4096, dtype=torch.float32)
    for _ in range(warmup):
        c = a @ b
    per_iter = []
    total = 0.0
    for _ in range(iterations):
        started = time.monotonic()
        c = a @ b
        elapsed = time.monotonic() - started
        per_iter.append(elapsed)
        total += elapsed
    flops = 2.0 * 4096 * 4096 * 4096
    return {
        "workload": "matmul_fp32_4096",
        "check": float(c[0, 0]),
        "total_seconds": round(total, 6),
        "iterations": iterations,
        "per_iter_ms": [round(x * 1000.0, 6) for x in per_iter],
        "gflops_mean": round(flops / (statistics.fmean(per_iter)) / 1e9, 6),
    }


def scenario_conv2d_fp32(iterations: int, warmup: int) -> dict:
    import torch

    torch.manual_seed(42)
    conv = torch.nn.Conv2d(64, 64, kernel_size=3, padding=1, bias=False, dtype=torch.float32)
    with torch.no_grad():
        input_tensor = torch.randn(32, 64, 224, 224, dtype=torch.float32)
        for _ in range(warmup):
            out = conv(input_tensor)
        per_iter = []
        total = 0.0
        for _ in range(iterations):
            started = time.monotonic()
            out = conv(input_tensor)
            elapsed = time.monotonic() - started
            per_iter.append(elapsed)
            total += elapsed
    macs = 32 * 64 * 64 * 3 * 3 * 224 * 224
    return {
        "workload": "conv2d_fp32_n32_64c_224",
        "check": float(out[0, 0, 0, 0]),
        "total_seconds": round(total, 6),
        "iterations": iterations,
        "per_iter_ms": [round(x * 1000.0, 6) for x in per_iter],
        "gflops_mean": round(2.0 * macs / (statistics.fmean(per_iter)) / 1e9, 6),
    }


def scenario_elementwise_fp32(iterations: int, warmup: int) -> dict:
    import torch

    torch.manual_seed(42)
    a = torch.randn(64_000_000, dtype=torch.float32)
    b = torch.randn(64_000_000, dtype=torch.float32)
    for _ in range(warmup):
        c = a + b
    per_iter = []
    total = 0.0
    for _ in range(iterations):
        started = time.monotonic()
        c = a + b
        elapsed = time.monotonic() - started
        per_iter.append(elapsed)
        total += elapsed
    return {
        "workload": "add_fp32_64m",
        "check": float(c[0]),
        "total_seconds": round(total, 6),
        "iterations": iterations,
        "per_iter_ms": [round(x * 1000.0, 6) for x in per_iter],
        "gbps_mean": round((64_000_000 * 3 * 4) / (statistics.fmean(per_iter)) / 1e9, 6),
    }


SCENARIOS = {
    "matmul_fp32": scenario_matmul_fp32,
    "conv2d_fp32": scenario_conv2d_fp32,
    "elementwise_fp32": scenario_elementwise_fp32,
}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--scenario", required=True, choices=sorted(SCENARIOS))
    parser.add_argument("--json", required=True, type=Path)
    parser.add_argument("--iterations", type=int, default=20)
    parser.add_argument("--warmup", type=int, default=2)
    args = parser.parse_args()

    import torch

    torch.set_num_threads(torch.get_num_threads())
    record = SCENARIOS[args.scenario](args.iterations, args.warmup)
    payload = {
        "scenario": args.scenario,
        "torch_version": torch.__version__,
        "threads": torch.get_num_threads(),
        "seed": 42,
        **record,
    }
    atomic_write_json(args.json, payload)
    print(
        f"[pytorch-bench] {args.scenario}: per_iter_median="
        f"{statistics.median(payload['per_iter_ms']):.3f}ms iters={args.iterations}",
        flush=True,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
