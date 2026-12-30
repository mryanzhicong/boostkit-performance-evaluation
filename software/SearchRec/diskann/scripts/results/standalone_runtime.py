#!/usr/bin/env python3
"""Self-contained environment/report helper for the DiskANN standalone entry."""

from __future__ import annotations

import argparse
import json
import math
import platform
import shlex
import subprocess
from datetime import datetime, timezone
from pathlib import Path
from typing import Any


def timestamp() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def command(args: list[str]) -> str:
    try:
        completed = subprocess.run(
            args, capture_output=True, text=True, encoding="utf-8", errors="replace",
            timeout=10, check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return ""
    return completed.stdout.strip() if completed.returncode == 0 else ""


def atomic_json(path: Path, payload: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_name(f".{path.name}.tmp")
    temporary.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    temporary.replace(path)


def os_pretty_name() -> str:
    try:
        lines = Path("/etc/os-release").read_text(encoding="utf-8", errors="replace").splitlines()
    except OSError:
        return "ERROR"
    for line in lines:
        field, separator, value = line.partition("=")
        if separator and field.strip() == "PRETTY_NAME":
            try:
                parsed = shlex.split(value, posix=True)
            except ValueError:
                return "ERROR"
            return " ".join(parsed) if parsed else "ERROR"
    return "ERROR"


def cpu_model() -> str:
    for line in command(["lscpu"]).splitlines():
        field, separator, value = line.partition(":")
        if separator and field.strip().casefold() == "model name" and value.strip():
            return value.strip()
    return "unknown"


def gcc_version() -> str:
    value = command(["gcc", "-dumpfullversion", "-dumpversion"])
    return value.splitlines()[0] if value else "unknown"


def collect_system() -> dict[str, Any]:
    return {
        "collected_at": timestamp(),
        "architecture": platform.machine(),
        "platform": os_pretty_name(),
        "kernel": platform.release(),
        "cpu_model": cpu_model(),
        "cpu_count": __import__("os").cpu_count() or 0,
        "python_version": platform.python_version(),
        "gcc_version": gcc_version(),
        "glibc_version": command(["getconf", "GNU_LIBC_VERSION"]),
        "numa": command(["numactl", "--hardware"]),
    }


def collect_runtime() -> dict[str, Any]:
    return {
        "collected_at": timestamp(),
        "memory": command(["free", "-b"]),
        "cpu_governor": command(
            ["sh", "-c", "cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null"]
        ),
    }


def write_build_info(output: Path, version: str, actual_version_file: Path, architecture: str, run_id: str) -> None:
    actual = actual_version_file.read_text(encoding="utf-8").strip()
    if not actual:
        raise RuntimeError("actual version file is empty")
    atomic_json(output, {
        "recorded_at": timestamp(),
        "category": "AI",
        "software": "diskann",
        "requested_version": version,
        "actual_version": actual,
        "architecture": architecture,
        "run_id": run_id,
    })


def load_json(path: Path) -> dict[str, Any]:
    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return {}
    return payload if isinstance(payload, dict) else {}


def finalize(output_dir: Path, version: str, architecture: str, run_id: str,
             command_status: str, cleanup_status: str, failed_stage: str) -> int:
    benchmark = load_json(output_dir / "benchmark_result.json")
    results = benchmark.get("results")
    if not isinstance(results, list) or not results:
        raise RuntimeError("benchmark_result.json has no measurements")
    for item in results:
        value = item.get("value")
        if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(float(value)):
            raise RuntimeError(f"invalid metric value in benchmark_result.json: {item}")
    status = "passed" if command_status == "passed" and cleanup_status == "passed" and not failed_stage else "failed"
    payload = {
        "software": "diskann",
        "version": version,
        "architecture": architecture,
        "run_id": run_id,
        "status": status,
        "command_status": command_status,
        "cleanup_status": cleanup_status,
        "failed_stage": failed_stage or None,
        "finished_at": timestamp(),
        "measurements": len(results),
        "summary": benchmark.get("summary", []),
    }
    atomic_json(output_dir / "status.json", payload)

    lines = [
        f"# DiskANN {version} 独立性能测试报告",
        "",
        f"- Run ID：`{run_id}`",
        f"- 架构：`{architecture}`",
        f"- 状态：`{status}`",
        f"- 清理状态：`{cleanup_status}`",
        "",
        "## SIFT1M 搜索结果（5 次有效重复的中位数）",
        "",
        "| L | QPS | 平均延迟 (us) | 99.9 延迟 (us) | 平均 IOs | CPU (us) | Recall@10 (%) |",
        "|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for row in benchmark.get("summary", []):
        lines.append(
            f"| {row.get('L')} | {row.get('qps')} | {row.get('mean_latency_us')} | "
            f"{row.get('p999_latency_us')} | {row.get('mean_ios')} | "
            f"{row.get('mean_cpu_us')} | {row.get('recall_percent')} |"
        )
    lines.extend([
        "",
        "## 产物",
        "",
        "- `benchmark_result.json`：36 项指标（6 个 L × 6 个字段），取 5 次中位数",
        "- `raw-output.log`：五次 `search_disk_index` 原始 stdout",
        "- `runs/search/rep{1..5}.{log,json}`：逐次原始日志和结构化行",
        "- `build_variant.json`：源码/补丁/二进制/数据指纹与固定参数",
    ])
    (output_dir / "report.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"[diskann] finalized: status={status}, measurements={len(results)}")
    return 0 if status == "passed" else 70


def main() -> int:
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(dest="command", required=True)
    system = sub.add_parser("system")
    system.add_argument("output", type=Path)
    runtime = sub.add_parser("runtime")
    runtime.add_argument("output", type=Path)
    build = sub.add_parser("build-info")
    build.add_argument("output", type=Path)
    build.add_argument("version")
    build.add_argument("actual_version_file", type=Path)
    build.add_argument("architecture")
    build.add_argument("run_id")
    final = sub.add_parser("finalize")
    final.add_argument("output_dir", type=Path)
    final.add_argument("version")
    final.add_argument("architecture")
    final.add_argument("run_id")
    final.add_argument("command_status")
    final.add_argument("cleanup_status")
    final.add_argument("failed_stage")
    args = parser.parse_args()

    if args.command == "system":
        atomic_json(args.output, collect_system())
    elif args.command == "runtime":
        atomic_json(args.output, collect_runtime())
    elif args.command == "build-info":
        write_build_info(args.output, args.version, args.actual_version_file, args.architecture, args.run_id)
    elif args.command == "finalize":
        return finalize(args.output_dir, args.version, args.architecture, args.run_id,
                        args.command_status, args.cleanup_status, args.failed_stage)
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, RuntimeError) as exc:
        print(f"ERROR: {exc}")
        raise SystemExit(1)
