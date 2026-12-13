#!/usr/bin/env python3
"""Drive the full ORT scenario matrix: 2 models x 3 batch sizes.

For every scenario the driver spawns one fresh ``run_inference.py`` process per
sample -- exactly the kit's ``bench_mark.py`` shape (a new interpreter, a new
session and new random inputs per sample), which keeps a stray thread pool or
allocator state from leaking between samples.  The first ``--warmups`` samples
are discarded; every remaining sample is recorded verbatim.

Outputs (all under the framework's result directory):
    runs/<model>-bs<batch>/rep<i>.log     full stdout/stderr of the sample
    runs/<model>-bs<batch>/rep<i>.json    the sample's structured result
    benchmark_onnxruntime.json            every sample plus median/min/max
"""

from __future__ import annotations

import argparse
import json
import os
import statistics
import subprocess
import sys
import time
from pathlib import Path

RESULT_PREFIX = "ONNX_RESULT "


def scenario_slug(model: str, batch: int) -> str:
    return f"{model}-bs{batch}"


def parse_sample(stdout: str) -> dict | None:
    for line in reversed(stdout.splitlines()):
        if line.startswith(RESULT_PREFIX):
            return json.loads(line[len(RESULT_PREFIX):])
    return None


def run_sample(args, model: str, batch: int, rep_dir: Path, stem: str) -> dict:
    label = f"{scenario_slug(model, batch)}-{stem}"
    command = [
        sys.executable,
        str(Path(__file__).resolve().parent / "run_inference.py"),
        "--model-path", str(Path(args.models_dir) / f"{model}.onnx"),
        "--model", model,
        "--batch-size", str(batch),
        "--inferences", str(args.inferences),
        "--chunk", str(args.chunk),
        "--seed", str(args.seed),
        "--intra-threads", str(args.intra_threads),
        "--inter-threads", str(args.inter_threads),
    ]
    started = time.time()
    completed = subprocess.run(command, capture_output=True, text=True, encoding="utf-8", errors="replace")
    wall = time.time() - started
    log_path = rep_dir / f"{stem}.log"
    log_path.write_text(
        "command: " + " ".join(command) + "\n"
        + f"returncode: {completed.returncode}\n"
        + f"wall_seconds: {wall:.3f}\n"
        + "---- stdout ----\n" + completed.stdout
        + "---- stderr ----\n" + completed.stderr,
        encoding="utf-8",
    )
    if completed.returncode != 0:
        raise SystemExit(f"ERROR: sample {label} exited {completed.returncode}; see {log_path}")
    sample = parse_sample(completed.stdout)
    if sample is None:
        raise SystemExit(f"ERROR: sample {label} printed no {RESULT_PREFIX.strip()} line; see {log_path}")
    if sample["inferences"] != args.inferences:
        raise SystemExit(f"ERROR: sample {label} ran {sample['inferences']} inferences, expected {args.inferences}")
    if sample["batch_size"] != batch or sample["model"] != model:
        raise SystemExit(f"ERROR: sample {label} reported {sample['model']}/bs{sample['batch_size']}")
    if not (0 < sample["elapsed_s"] < 86400):
        raise SystemExit(f"ERROR: sample {label} reported an implausible elapsed time {sample['elapsed_s']}")
    return sample


def main() -> int:
    parser = argparse.ArgumentParser(description="run the ORT scenario matrix")
    parser.add_argument("--models-dir", required=True)
    parser.add_argument("--runs-dir", required=True)
    parser.add_argument("--raw-json", required=True)
    parser.add_argument("--models", default="bst_mmoe,wd_dcn")
    parser.add_argument("--batch-sizes", default="32,64,128")
    parser.add_argument("--reps", type=int, default=6)
    parser.add_argument("--warmups", type=int, default=1)
    parser.add_argument("--inferences", type=int, default=1000)
    parser.add_argument("--chunk", type=int, default=50)
    parser.add_argument("--seed", type=int, default=42)
    parser.add_argument("--intra-threads", type=int, default=32)
    parser.add_argument("--inter-threads", type=int, default=16)
    parser.add_argument("--architecture", default=os.uname().machine)
    parser.add_argument("--version", default="1.26.0")
    parser.add_argument("--cpu-list", default="")
    parser.add_argument("--cores", type=int, default=0)
    parser.add_argument("--threads", type=int, default=0)
    args = parser.parse_args()

    models = [item for item in args.models.split(",") if item]
    batches = [int(item) for item in args.batch_sizes.split(",") if item]
    if args.reps < 1 or args.warmups < 1:
        raise SystemExit("ERROR: --reps and --warmups must be positive")

    for model in models:
        model_path = Path(args.models_dir) / f"{model}.onnx"
        if not model_path.is_file():
            raise SystemExit(f"ERROR: model file is missing: {model_path}")

    started_at = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
    started = time.time()
    scenarios: list[dict] = []
    for model in models:
        for batch in batches:
            slug = scenario_slug(model, batch)
            rep_dir = Path(args.runs_dir) / slug
            rep_dir.mkdir(parents=True, exist_ok=True)
            samples: list[dict] = []
            for index in range(1, args.warmups + 1):
                sample = run_sample(args, model, batch, rep_dir, f"warmup{index}")
                print(f"[{slug}] warmup {index}/{args.warmups}: {sample['ms_per_inference']:.4f} ms/inference (discarded)", flush=True)
            for index in range(1, args.reps + 1):
                sample = run_sample(args, model, batch, rep_dir, f"rep{index}")
                (rep_dir / f"rep{index}.json").write_text(
                    json.dumps(sample, indent=2, sort_keys=True) + "\n", encoding="utf-8"
                )
                samples.append(sample)
                print(f"[{slug}] rep {index}/{args.reps}: {sample['ms_per_inference']:.4f} ms/inference", flush=True)
            values = [item["ms_per_inference"] for item in samples]
            scenarios.append({
                "model": model,
                "batch_size": batch,
                "slug": slug,
                "samples": values,
                "elapsed_s": [item["elapsed_s"] for item in samples],
                "load_seconds": [item["load_seconds"] for item in samples],
                "median_ms": round(statistics.median(values), 4),
                "min_ms": round(min(values), 4),
                "max_ms": round(max(values), 4),
                "stdev_ms": round(statistics.stdev(values), 4) if len(values) > 1 else 0.0,
            })
            print(f"[{slug}] median {scenarios[-1]['median_ms']:.4f} ms/inference over {len(values)} samples", flush=True)

    payload = {
        "schema": 1,
        "software": "onnxruntime",
        "version": args.version,
        "architecture": args.architecture,
        "cpu_list": args.cpu_list,
        "cores": args.cores,
        "threads": args.threads,
        "params": {
            "models": models,
            "batch_sizes": batches,
            "inferences_per_sample": args.inferences,
            "chunk": args.chunk,
            "seed": args.seed,
            "intra_threads": args.intra_threads,
            "inter_threads": args.inter_threads,
            "reps": args.reps,
            "warmups": args.warmups,
        },
        "started_at": started_at,
        "finished_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "duration_s": round(time.time() - started, 3),
        "scenarios": scenarios,
    }
    raw_path = Path(args.raw_json)
    raw_path.parent.mkdir(parents=True, exist_ok=True)
    raw_path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    total = sum(len(item["samples"]) for item in scenarios)
    print(f"recorded {total} samples across {len(scenarios)} scenarios in {payload['duration_s']:.1f}s -> {raw_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
