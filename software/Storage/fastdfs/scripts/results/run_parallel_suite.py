#!/usr/bin/env python3
"""Run the upstream FastDFS benchmarks as N single-threaded processes.

The FastDFS 6.15.4 C client cannot be driven from several threads inside one
process (concurrent tracker connections fail with EBADF), but independent
processes are stable.  This runner therefore starts N copies of each benchmark
with ``--threads 1``, splits the workload across them, collects their JSON and
merges everything into the same combined document that
``benchmarks/scripts/run_all_benchmarks.sh`` produces, so the upstream
``generate_report.py`` keeps working unchanged.
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import time
from pathlib import Path

# benchmark -> (binary, per-process argument builder, merge profile)
BENCHMARKS = (
    "upload",
    "download",
    "concurrent",
    "small_files",
    "large_files",
    "metadata",
)

LATENCY_FIELDS = {
    "upload": ("latency_ms", "operations"),
    "download": ("latency_ms", "operations"),
    "small_files": ("latency_ms", "operations"),
    "large_files": ("latency_seconds", "operations"),
    "metadata": ("latency", "operations"),
}

SUM_FIELDS = ("throughput_mbps", "iops", "per_second", "ops_per_second",
              "total_mb", "total_gb")


class SuiteError(RuntimeError):
    pass


def build_args(benchmark: str, index: int, total: int, settings: dict) -> list[str]:
    """Return the CLI arguments for one worker process."""
    def split(value: int) -> int:
        return max(1, value // total)

    if benchmark == "upload":
        return ["--files", str(split(settings["upload_files"])),
                "--size", str(settings["upload_file_size"])]
    if benchmark == "download":
        return ["--iterations", str(split(settings["download_iterations"])),
                "--prepare", str(split(settings["download_prepare"]))]
    if benchmark == "concurrent":
        return ["--users", "1", "--duration", str(settings["concurrent_duration"]),
                "--mix", settings["concurrent_mix"],
                "--size", str(settings["concurrent_file_size"])]
    if benchmark == "small_files":
        return ["--count", str(split(settings["small_files_count"])),
                "--min-size", str(settings["small_files_min_size"]),
                "--max-size", str(settings["small_files_max_size"])]
    if benchmark == "large_files":
        return ["--count", str(split(settings["large_files_count"])),
                "--min-size", str(settings["large_files_min_size"]),
                "--max-size", str(settings["large_files_max_size"])]
    if benchmark == "metadata":
        return ["--operations", str(split(settings["metadata_operations"])),
                "--mix", settings["metadata_mix"]]
    raise SuiteError(f"unknown benchmark {benchmark}")


def extract_json(text: str, benchmark: str) -> dict:
    start = text.find("{")
    if start < 0:
        raise SuiteError(f"{benchmark}: worker produced no JSON")
    # The suite prints "inf" for success_rate when its own counter is zero;
    # that is not valid JSON.  The runner recomputes the rate anyway.
    text = re.sub(r"(?<=: )-?(?:inf|nan)\b", "0", text, flags=re.IGNORECASE)
    try:
        return json.loads(text[start:])
    except json.JSONDecodeError as exc:
        raise SuiteError(f"{benchmark}: worker JSON is invalid: {exc}") from exc


def run_workers(benchmark: str, args_list: list[list[str]], exec_prefix: list[str],
                binary: str, tracker: str) -> list[dict]:
    processes = []
    for args in args_list:
        if benchmark == "concurrent":
            # benchmark_concurrent uses --users instead of --threads.
            command = exec_prefix + [binary, "--tracker", tracker] + args
        elif benchmark in ("upload", "download"):
            command = exec_prefix + [binary, "--tracker", tracker, "--threads", "1",
                                     "--warmup", "0"] + args
        else:
            command = exec_prefix + [binary, "--tracker", tracker, "--threads", "1"] + args
        processes.append((command, subprocess.Popen(command, stdout=subprocess.PIPE,
                                                    stderr=subprocess.PIPE, text=True)))
    results = []
    stderrs = []
    for command, process in processes:
        stdout, stderr = process.communicate()
        if process.returncode != 0:
            raise SuiteError(f"{benchmark}: worker failed ({process.returncode}): "
                             f"{stderr.strip()[-400:]}")
        results.append(extract_json(stdout, benchmark))
        if stderr.strip():
            stderrs.append((benchmark, stderr))
    return results, stderrs


def worker_counts(benchmark: str, metrics: dict) -> tuple[int, int, int]:
    """Return (successful, failed, total) for one worker, per benchmark schema."""
    operations = metrics.get("operations", {})
    if benchmark == "concurrent":
        total = int(operations.get("total", 0))
        successful = sum(int(operations.get(k, {}).get("successful", 0))
                         for k in ("uploads", "downloads", "deletes"))
        return successful, max(total - successful, 0), total
    if benchmark == "metadata":
        total = int(metrics.get("total_operations", 0))
        successful = sum(int(operations.get(k, {}).get("successful", 0))
                         for k in ("query", "update", "delete"))
        return successful, max(total - successful, 0), total
    successful = int(operations.get("successful", 0))
    failed = int(operations.get("failed", 0))
    return successful, failed, successful + failed


def merge_benchmark(benchmark: str, workers: list[dict], process_count: int) -> dict:
    metrics = {"throughput_mbps": 0.0, "iops": 0.0}
    operations = {"total": 0, "successful": 0, "failed": 0}
    latency_name = LATENCY_FIELDS.get(benchmark, (None, None))[0]
    latency_weighted: dict[str, float] = {}
    weight = 0
    durations = []

    for worker in workers:
        worker_metrics = worker.get("metrics", {})
        if benchmark == "concurrent":
            # benchmark_concurrent nests the aggregate rate under operations.
            nested = worker_metrics.get("operations", {})
            if "per_second" in nested:
                worker_metrics = {**worker_metrics, "per_second": nested["per_second"]}
        for field in SUM_FIELDS:
            if field in worker_metrics:
                metrics[field] = metrics.get(field, 0.0) + float(worker_metrics[field])
        successful, failed, _total = worker_counts(benchmark, worker_metrics)
        operations["successful"] += successful
        operations["failed"] += failed
        durations.append(float(worker_metrics.get("duration_seconds", 0.0)))

        if benchmark == "metadata":
            # latency is nested per operation type: {query,update,delete:{count,...}}
            for sub in worker_metrics.get("latency", {}).values():
                if not isinstance(sub, dict):
                    continue
                count = int(sub.get("count", 0))
                if count <= 0:
                    continue
                weight += count
                for key, value in sub.items():
                    if isinstance(value, (int, float)):
                        latency_weighted[key] = latency_weighted.get(key, 0.0) + float(value) * count
            durations.append(float(worker_metrics.get("duration_seconds", 0.0)))
            continue

        latency = worker_metrics.get(latency_name) if latency_name else None
        if isinstance(latency, dict) and successful > 0:
            weight += successful
            for key, value in latency.items():
                if isinstance(value, (int, float)):
                    latency_weighted[key] = latency_weighted.get(key, 0.0) + float(value) * successful

    operations["total"] = operations["successful"] + operations["failed"]
    success_rate = (operations["successful"] / operations["total"] * 100.0
                    if operations["total"] else 0.0)

    merged = dict(metrics)
    if latency_weighted and weight:
        merged[latency_name] = {key: round(value / weight, 2)
                                for key, value in latency_weighted.items()}
    merged["success_rate"] = round(success_rate, 2)
    merged["operations"] = {**operations, "success_rate": round(success_rate, 2)}
    merged["duration_seconds"] = round(max(durations) if durations else 0.0, 2)

    return {
        "benchmark": benchmark,
        "timestamp": str(int(time.time())),
        "configuration": {"threads": process_count, "mode": "processes"},
        "metrics": merged,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--exec-prefix", required=True,
                        help="command prefix used to execute inside the container, "
                             "for example: docker exec <container>")
    parser.add_argument("--binary-dir", required=True, type=Path)
    parser.add_argument("--tracker", required=True)
    parser.add_argument("--processes", type=int, default=10)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--only", action="append", choices=BENCHMARKS, default=None)
    parser.add_argument("--reset-command",
                        help="command run between benchmarks to free the storage "
                             "disk (for example: restart storage with empty data)")
    parser.add_argument("--quick", action="store_true",
                        help="tiny workload for smoke tests, not for measurements")
    args = parser.parse_args()

    if args.processes < 1:
        print("process count must be positive", file=sys.stderr)
        return 2

    settings = {
        "upload_files": 1000, "upload_file_size": 1048576,
        "download_iterations": 1000, "download_prepare": 100,
        "concurrent_duration": 60, "concurrent_mix": "50:45:5",
        "concurrent_file_size": 1048576,
        "small_files_count": 10000, "small_files_min_size": 1024,
        "small_files_max_size": 102400,
        "large_files_count": 10, "large_files_min_size": 104857600,
        "large_files_max_size": 524288000,
        "metadata_operations": 10000, "metadata_mix": "70:20:10",
    }

    if args.quick:
        settings.update({
            "upload_files": 40, "upload_file_size": 65536,
            "download_iterations": 40, "download_prepare": 10,
            "concurrent_duration": 5,
            "small_files_count": 40,
            "large_files_count": 2,
            "large_files_min_size": 1048576, "large_files_max_size": 2097152,
            "metadata_operations": 40,
        })

    selected = args.only or list(BENCHMARKS)
    exec_prefix = args.exec_prefix.split()
    results = {}
    worker_logs = []
    for index, benchmark in enumerate(selected):
        if index > 0 and args.reset_command:
            print(f"[fastdfs-suite] resetting storage before {benchmark}", flush=True)
            reset = subprocess.run(args.reset_command, shell=True, text=True,
                                   capture_output=True, check=False)
            if reset.returncode != 0:
                raise SuiteError(f"storage reset failed ({reset.returncode}): "
                                 f"{reset.stderr.strip()[-400:]}")

        binary = str(args.binary_dir / f"benchmark_{benchmark}")
        args_list = [build_args(benchmark, i, args.processes, settings)
                     for i in range(args.processes)]
        print(f"[fastdfs-suite] {benchmark}: {args.processes} processes", flush=True)
        workers, stderrs = run_workers(benchmark, args_list, exec_prefix, binary, args.tracker)
        results[benchmark] = merge_benchmark(benchmark, workers, args.processes)
        for name, text in stderrs:
            worker_logs.append((name, text))
            # Also surface the first errors in the job log so a failed run can
            # be diagnosed without the artifact upload.
            preview = text.strip().splitlines()[:3]
            for line in preview:
                print(f"[fastdfs-suite] {name} stderr: {line[:300]}", flush=True)

    document = {
        "benchmark_suite": "FastDFS Performance Benchmark",
        "version": "1.0.0",
        "timestamp": time.strftime("%Y-%m-%dT%H:%M:%S"),
        "configuration": {"tracker_server": args.tracker,
                          "threads": args.processes, "mode": "processes"},
        "results": results,
    }
    if worker_logs:
        # Keep the client-side errors of failed operations for diagnosis; each
        # worker contributes at most the last 120 lines.
        log_path = args.output.with_suffix(".workers.log")
        with log_path.open("w", encoding="utf-8") as handle:
            for name, text in worker_logs:
                handle.write(f"===== {name} worker stderr =====\n")
                handle.write("\n".join(text.strip().splitlines()[-120:]))
                handle.write("\n")
        print(f"[fastdfs-suite] worker errors saved to {log_path}")

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(document, indent=2) + "\n", encoding="utf-8")
    print(f"[fastdfs-suite] merged {len(results)} benchmarks into {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
