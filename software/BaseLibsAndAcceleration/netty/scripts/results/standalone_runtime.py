#!/usr/bin/env python3
"""Record standalone execution and cleanup status alongside the Netty metrics."""

import json
import sys
from pathlib import Path


def write_json(path, payload):
    path.write_text(json.dumps(payload, indent=2, allow_nan=False) + "\n", encoding="utf-8")


def finalize(root, version, actual_version, arch, run_id, run_code, cleanup_code, failed_stage):
    passed = run_code == cleanup_code == "0"
    status = {
        "software": "netty",
        "category": "BaseLibsAndAcceleration",
        "version": version,
        "actual_version": actual_version or None,
        "architecture": arch,
        "run_id": run_id,
        "status": "passed" if passed else "failed",
        "cleanup_status": "passed" if cleanup_code == "0" else "failed",
        "failed_stage": failed_stage or ("stop" if cleanup_code != "0" else None),
    }
    write_json(root / "status.json", status)
    if not passed:
        return
    metrics = json.loads((root / "benchmark.json").read_text(encoding="utf-8"))
    write_json(root / "results.json", {**status, "parameters": metrics["parameters"], "metrics": metrics["results"]})
    lines = [f"# Netty {version} 独立测试报告", "",
             f"- 架构：`{arch}`", f"- 负载：`{metrics['parameters']['profile']}`", "",
             "| 指标 | 数值 | 单位 |", "| --- | ---: | --- |"]
    for name, metric in metrics["results"].items():
        lines.append(f"| {name} | {metric['value']} | {metric['unit']} |")
    (root / "report.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    finalize(Path(sys.argv[1]), *sys.argv[2:])
