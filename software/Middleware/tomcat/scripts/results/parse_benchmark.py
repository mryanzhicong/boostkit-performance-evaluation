#!/usr/bin/env python3
"""Validate ApacheBench runs and emit metrics from the measured rounds."""

import json
import math
import platform
import re
import sys
from pathlib import Path


def read_field(text, field, pattern):
    matches = re.findall(rf"^{re.escape(field)}:([^\n]*)$", text, re.MULTILINE)
    if len(matches) != 1 or not re.fullmatch(pattern, matches[0].strip()):
        raise ValueError(f"expected one valid {field} field")
    return matches[0].strip()


def positive(value):
    value = float(value)
    if not math.isfinite(value) or value <= 0:
        raise ValueError("expected a finite positive number")
    return value


def read_run(path, concurrency, requests, measured):
    text = path.read_text(encoding="utf-8")
    expected = {"Concurrency Level": concurrency, "Document Length": 1024,
                "Complete requests": requests, "Failed requests": 0}
    for field, value in expected.items():
        if int(read_field(text, field, r"[0-9]+(?: bytes)?").split()[0]) != value:
            raise ValueError(f"{path.name}: unexpected {field}")
    if "Non-2xx responses:" in text and int(read_field(text, "Non-2xx responses", r"[0-9]+")):
        raise ValueError(f"{path.name}: unsuccessful HTTP responses")
    keepalive = int(read_field(text, "Keep-Alive requests", r"[0-9]+"))
    if not 0 < keepalive <= requests:
        raise ValueError(f"{path.name}: invalid keep-alive request count")
    if not measured:
        return {}
    number = r"[0-9]+(?:\.[0-9]+)?"
    throughput = positive(read_field(text, "Requests per second", number + r"[ \t]+\[#/sec\] \(mean\)").split()[0])
    latency = {}
    for percentile in (50, 95, 99):
        matches = re.findall(rf"^[ \t]*{percentile}%[ \t]+({number})[ \t]*$", text, re.MULTILINE)
        if len(matches) != 1:
            raise ValueError(f"{path.name}: missing or duplicate p{percentile}")
        latency[f"p{percentile}"] = float(matches[0])
    if not 0 <= latency["p50"] <= latency["p95"] <= latency["p99"] < math.inf:
        raise ValueError(f"{path.name}: invalid latency percentiles")
    return {"throughput": (throughput, "req/s", "higher_is_better"),
            **{key: (value, "ms", "lower_is_better") for key, value in latency.items()}}


def parse(root, profile, warmup, requests):
    expected_logs = {f"{round_name}-c{concurrency}.log"
                     for round_name in ("warmup", "formal") for concurrency in (1, 32)}
    logs = root / "ab"
    if {path.name for path in logs.glob("*.log")} != expected_logs:
        raise ValueError("expected four ApacheBench logs for concurrency 1 and 32")
    metrics = {}
    for concurrency in (1, 32):
        read_run(logs / f"warmup-c{concurrency}.log", concurrency, warmup, measured=False)
        measured = read_run(logs / f"formal-c{concurrency}.log", concurrency, requests, measured=True)
        group = f"HTTP GET c={concurrency}"
        for key, (value, unit, direction) in measured.items():
            metrics[f"c{concurrency}/{key}"] = {
                "value": value, "unit": unit, "direction": direction, "group": group,
            }
    packages = dict(line.split() for line in (root / "runtime-packages.txt").read_text().splitlines())
    parameters = {
        "profile": profile, "path": "/benchmark/payload", "payload_bytes": 1024,
        "payload_sha256": (root / "payload-sha256.txt").read_text().strip(),
        "concurrency": [1, 32], "keep_alive": True, "warmup_requests": warmup,
        "requests": requests, "httpd_tools": packages["httpd-tools"],
        "jdk": packages["java-17-openjdk-headless"],
    }
    return {"parameters": parameters, "results": metrics}


def write_report(root, actual_version_file, run_id):
    benchmark = json.loads((root / "benchmark.json").read_text(encoding="utf-8"))
    version = actual_version_file.read_text(encoding="utf-8").strip()
    result = {
        "software": "tomcat", "category": "Middleware", "version": version,
        "architecture": platform.machine(), "run_id": run_id,
        "status": "passed", "cleanup_status": "passed",
        "parameters": benchmark["parameters"], "metrics": benchmark["results"],
    }
    (root / "results.json").write_text(json.dumps(result, indent=2, allow_nan=False) + "\n", encoding="utf-8")
    lines = [f"# Tomcat {version}",
             "", f"Profile: {benchmark['parameters']['profile']}", "",
             "| Metric | Value | Unit |", "| --- | ---: | --- |"]
    for name, metric in benchmark["results"].items():
        lines.append(f"| {name} | {metric['value']} | {metric['unit']} |")
    (root / "report.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def main():
    root = Path(sys.argv[1])
    try:
        if sys.argv[2] == "--report":
            actual_version_file = Path(sys.argv[3]) if len(sys.argv) > 3 else root / "actual-version.txt"
            run_id = sys.argv[4] if len(sys.argv) > 4 else None
            write_report(root, actual_version_file, run_id)
        else:
            result = parse(root, sys.argv[2], int(sys.argv[3]), int(sys.argv[4]))
            (root / "benchmark.json").write_text(
                json.dumps(result, indent=2, allow_nan=False) + "\n", encoding="utf-8"
            )
    except (OSError, KeyError, ValueError) as exc:
        print(f"[tomcat] results: {exc}", file=sys.stderr)
        return 50
    return 0


if __name__ == "__main__":
    sys.exit(main())
