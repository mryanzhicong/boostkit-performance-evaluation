#!/usr/bin/env python3
"""Write standalone Celeborn results without depending on the repository Framework."""

from __future__ import annotations

import argparse
import json
import os
import platform
import subprocess
from datetime import datetime, timezone
from pathlib import Path


# The standalone summary keeps the same contract as the Framework path: a passed
# run has to carry the metrics the workload always produces.  Shuffle metrics are
# not part of the required set because the shuffle_bytes sample can be missing on
# a run where Celeborn never wrote a shuffle file.
REQUIRED_METRICS = (
    "celeborn.tpcds.suite.elapsed",
    "celeborn.tpcds.statement.median.mean",
    "celeborn.tpcds.statements.executed",
)


def now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def write(path: Path, value: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_name(f".{path.name}.tmp")
    temporary.write_text(
        json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    temporary.replace(path)


def load(path: Path) -> dict:
    if not path.is_file():
        return {}
    value = json.loads(path.read_text(encoding="utf-8"))
    return value if isinstance(value, dict) else {}


def command(*args: str) -> str:
    try:
        result = subprocess.run(
            args, capture_output=True, text=True, timeout=10, check=False
        )
    except (OSError, subprocess.SubprocessError):
        return ""
    return result.stdout.strip() if result.returncode == 0 else ""


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "action", choices=("system", "runtime", "build-info", "finalize")
    )
    parser.add_argument("path", type=Path)
    parser.add_argument("rest", nargs="*")
    args = parser.parse_args()
    if args.action == "system":
        write(
            args.path,
            {
                "collected_at": now(),
                "architecture": platform.machine(),
                "platform": platform.platform(),
                "kernel": platform.release(),
                "cpu_count": os.cpu_count() or 0,
                "cpu_model": command("lscpu"),
            },
        )
    elif args.action == "runtime":
        write(args.path, {"collected_at": now(), "memory": command("free", "-b")})
    elif args.action == "build-info":
        version, actual_path, arch, run_id = args.rest
        actual = Path(actual_path).read_text(encoding="utf-8").strip()
        if actual != version:
            raise ValueError(
                f"installed Celeborn version {actual!r} differs from {version!r}"
            )
        write(
            args.path,
            {
                "recorded_at": now(),
                "category": "Bigdata",
                "software": "celeborn",
                "requested_version": version,
                "actual_version": actual,
                "architecture": arch,
                "run_id": run_id,
            },
        )
    else:
        version, arch, run_id, status, cleanup, failed_stage = args.rest
        benchmark = load(args.path / "benchmark_celeborn.json")
        metrics = benchmark.get("results", {}) if status == "passed" else {}
        missing = [name for name in REQUIRED_METRICS if name not in metrics]
        if status == "passed" and missing:
            raise ValueError(
                "Celeborn benchmark metrics are missing from benchmark_celeborn.json: "
                + ", ".join(missing)
            )
        result = {
            "software": "celeborn",
            "category": "Bigdata",
            "version": version,
            "architecture": arch,
            "run_id": run_id,
            "status": status,
            "cleanup_status": cleanup,
            "failed_stage": failed_stage or None,
            "build_info": load(args.path / "build_info.json"),
            "build_variant": load(args.path / "build_variant.json"),
            "system_info": load(args.path / "system_info.json"),
            "metrics": metrics,
            "parameters": benchmark.get("parameters", {}),
        }
        write(args.path / "results.json", result)
        lines = [
            f"# Celeborn {version} 独立性能测试报告",
            "",
            f"- 架构：{arch}",
            f"- 状态：{status}",
            f"- 清理：{cleanup}",
            "",
            "| 指标 | 数值 | 单位 | 方向 |",
            "|---|---:|---|---|",
        ]
        for name in sorted(metrics):
            metric = metrics[name] or {}
            value = metric.get("value")
            unit = metric.get("unit", "")
            direction = metric.get("direction", "")
            lines.append(f"| `{name}` | {value} | {unit} | {direction} |")
        (args.path / "report.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
