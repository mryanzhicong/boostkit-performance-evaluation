#!/usr/bin/env python3
"""Environment capture and report rendering for standalone Milvus runs."""

from __future__ import annotations

import argparse
import json
import platform
import shutil
import subprocess
import sys
from pathlib import Path


def run(command: list[str]) -> str:
    try:
        completed = subprocess.run(command, capture_output=True, text=True, check=False)
        return completed.stdout.strip()
    except OSError:
        return ""


def system_info() -> dict:
    lscpu = run(["lscpu"])
    info = {
        "hostname": platform.node(),
        "kernel": platform.release(),
        "architecture": platform.machine(),
        "python": platform.python_version(),
        "cpu_model": "",
        "cpu_count": 0,
        "memory_kib": 0,
        "docker_version": run(["docker", "version", "--format", "{{.Server.Version}}"]),
    }
    for line in lscpu.splitlines():
        if line.startswith("Model name:"):
            info["cpu_model"] = line.split(":", 1)[1].strip()
        elif line.startswith("CPU(s):") and not info["cpu_count"]:
            info["cpu_count"] = int(line.split(":", 1)[1].strip())
    meminfo = Path("/proc/meminfo")
    if meminfo.is_file():
        for line in meminfo.read_text(encoding="utf-8").splitlines():
            if line.startswith("MemTotal:"):
                info["memory_kib"] = int(line.split()[1])
                break
    return info


def runtime_state() -> dict:
    containers = run(["docker", "ps", "--format", "{{.Names}}\t{{.Image}}\t{{.Status}}"])
    images = run(["docker", "images", "--format", "{{.Repository}}:{{.Tag}}"])
    return {
        "containers": [line for line in containers.splitlines() if line],
        "images": [line for line in images.splitlines() if "boostkit-" in line],
    }


def render_report(results_dir: Path, version: str, architecture: str,
                  run_id: str, command_status: str, cleanup_status: str,
                  failed_stage: str) -> None:
    result_path = results_dir / "benchmark_milvus.json"
    if not result_path.is_file():
        (results_dir / "report.md").write_text(
            f"# Milvus {version} 独立测试报告\n\n"
            f"- 运行 ID：`{run_id}`\n- 架构：`{architecture}`\n"
            f"- 命令状态：`{command_status}`\n- 清理状态：`{cleanup_status}`\n"
            f"- 失败阶段：`{failed_stage or 'none'}`\n\n"
            "未生成 `benchmark_milvus.json`，无可报告的指标。\n",
            encoding="utf-8",
        )
        return
    payload = json.loads(result_path.read_text(encoding="utf-8"))
    lines = [
        f"# Milvus {version} 独立测试报告",
        "",
        f"- 运行 ID：`{run_id}`",
        f"- 架构：`{architecture}`",
        f"- 索引：{', '.join(payload.get('index_types', []))}"
        "（同一集合、同一批 base 向量，逐个建索引测量）",
        f"- 数据集：`{payload.get('dataset')}`，base={payload.get('base_vectors')}，"
        f"queries={payload.get('query_vectors')}，dim={payload.get('dimension')}",
        f"- 采样：{payload.get('warmup_rounds')} 轮预热 + "
        f"{payload.get('measured_rounds')} 轮测量，每轮 "
        f"至少 {payload.get('min_queries_per_round')} 次查询",
        f"- 命令状态：`{command_status}`，清理状态：`{cleanup_status}`，"
        f"失败阶段：`{failed_stage or 'none'}`",
        "",
    ]
    for index in payload.get("indexes", []):
        lines.extend([
            f"## {index.get('index_type')}",
            "",
            f"- index_params=`{json.dumps(index.get('index_params'), sort_keys=True)}`，"
            f"search_params=`{json.dumps(index.get('search_params'), sort_keys=True)}`",
            "",
            "| 线程数 | QPS | recall@10 | p50 (ms) | p99 (ms) |",
            "|---:|---:|---:|---:|---:|",
        ])
        for scenario in index.get("scenarios", []):
            lines.append(
                f"| {scenario['threads']} | {scenario['median_qps']:.1f} | "
                f"{scenario['median_recall_at_10']:.4f} | "
                f"{scenario['median_latency_p50_ms']:.3f} | "
                f"{scenario['median_latency_p99_ms']:.3f} |"
            )
        lines.append("")
    (results_dir / "report.md").write_text("\n".join(lines), encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(dest="command", required=True)
    system = sub.add_parser("system")
    system.add_argument("output")
    runtime = sub.add_parser("runtime")
    runtime.add_argument("output")
    finalize = sub.add_parser("finalize")
    finalize.add_argument("results_dir")
    finalize.add_argument("version")
    finalize.add_argument("architecture")
    finalize.add_argument("run_id")
    finalize.add_argument("command_status")
    finalize.add_argument("cleanup_status")
    finalize.add_argument("failed_stage")
    args = parser.parse_args()

    if args.command == "system":
        Path(args.output).write_text(json.dumps(system_info(), indent=2) + "\n",
                                     encoding="utf-8")
    elif args.command == "runtime":
        Path(args.output).write_text(json.dumps(runtime_state(), indent=2) + "\n",
                                     encoding="utf-8")
    else:
        render_report(Path(args.results_dir), args.version, args.architecture,
                      args.run_id, args.command_status, args.cleanup_status,
                      args.failed_stage)
    return 0


if __name__ == "__main__":
    sys.exit(main())
