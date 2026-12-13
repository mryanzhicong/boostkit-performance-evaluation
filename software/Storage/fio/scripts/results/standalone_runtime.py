#!/usr/bin/env python3
"""Environment capture and result files for standalone fio runs."""

from __future__ import annotations

import json
import platform
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

METRIC_COUNT = 12
METRICS_PER_PROFILE = 12


def stamp() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def load_json(path: Path) -> dict:
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
        return value if isinstance(value, dict) else {}
    except (OSError, json.JSONDecodeError):
        return {}


def command(*args: str) -> str:
    try:
        result = subprocess.run(args, text=True, capture_output=True, timeout=10, check=False)
        return result.stdout.strip() if result.returncode == 0 else ""
    except (OSError, subprocess.SubprocessError):
        return ""


def finalize(args: list[str]) -> int:
    output, version, arch, run_id, command_status, cleanup_status, failed_stage = args
    root = Path(output)
    benchmark = load_json(root / "benchmark_fio.json")
    profiles = benchmark.get("samples", {}).get("profiles", {})
    expected_metrics = METRICS_PER_PROFILE * len(profiles) if profiles else METRIC_COUNT
    metrics = {}
    if command_status == "passed":
        for name, item in benchmark.get("results", {}).items():
            metrics[name] = {key: item[key] for key in ("value", "unit", "direction", "group")}
        if len(metrics) != expected_metrics:
            command_status, failed_stage = "failed", "test"
    status = "passed" if command_status == cleanup_status == "passed" else "failed"
    result = {
        "software": "fio",
        "category": "Storage",
        "version": version,
        "architecture": arch,
        "run_id": run_id,
        "status": status,
        "cleanup_status": cleanup_status,
        "failed_stage": failed_stage or None,
        "system_info": load_json(root / "system_info.json"),
        "runtime_before": load_json(root / "runtime_before.json"),
        "runtime_after": load_json(root / "runtime_after.json"),
        "parameters": benchmark.get("parameters", {}),
        "samples": benchmark.get("samples", {}),
        "metrics": metrics,
        "error": "incomplete fio result" if command_status == "failed" and len(metrics) != METRIC_COUNT else None,
    }
    write_json(root / "results.json", result)
    write_json(
        root / "status.json",
        {
            key: result[key]
            for key in (
                "software",
                "category",
                "version",
                "architecture",
                "run_id",
                "status",
                "failed_stage",
                "cleanup_status",
                "error",
            )
        },
    )
    profile_desc = ", ".join(
        "{}(numjobs={}, iodepth={})".format(name, spec.get("numjobs"), spec.get("iodepth"))
        for name, spec in (result["samples"].get("profiles") or {}).items()
    )
    lines = [
        f"# fio {version} 独立测试报告",
        "",
        f"- 架构：`{arch}`",
        f"- 状态：`{status}`",
        f"- 轮次：共 {result['samples'].get('total', '?')} 轮（每个 workload 1 轮预热 + {result['samples'].get('measured', '?')} 轮有效）",
        f"- workload profile：{profile_desc}",
        "",
        "## 指标（5 轮有效样本的中位数）",
        "",
        "| 指标 | 数值 | 单位 | 方向 |",
        "|---|---:|---|---|",
    ]
    for name, item in metrics.items():
        lines.append(f"| `{name}` | {item['value']} | {item['unit']} | {item['direction']} |")
    (root / "report.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    return 0 if status == "passed" else 60


def main() -> int:
    action, *args = sys.argv[1:]
    if action == "system":
        write_json(
            Path(args[0]),
            {
                "collected_at": stamp(),
                "architecture": platform.machine(),
                "platform": platform.platform(),
                "kernel": platform.release(),
                "cpu_count": command("nproc"),
                "cpu_model": command("lscpu"),
                "accelerator_device": command("ls", "-l", "/dev/kvm"),
                "logical_volumes": command("lvs", "--noheadings", "-o", "vg_name,lv_name,lv_size"),
            },
        )
    elif action == "runtime":
        write_json(Path(args[0]), {"collected_at": stamp(), "memory": command("free", "-b")})
    elif action == "finalize":
        return finalize(args)
    else:
        raise ValueError(f"unknown action: {action}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
