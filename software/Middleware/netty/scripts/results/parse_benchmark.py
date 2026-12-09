#!/usr/bin/env python3
"""Validate Bombardier runs and emit metrics from the measured rounds."""

import json
import math
import sys
from pathlib import Path


def unique_fields(items):
    result = {}
    for key, value in items:
        if key in result:
            raise ValueError(f"duplicate Bombardier field: {key}")
        result[key] = value
    return result


def number(value, minimum):
    if type(value) not in (int, float) or not math.isfinite(value) or value < minimum:
        raise ValueError(f"invalid number: {value!r}")
    return value


def read_run(path, concurrency, requests, measured):
    payload = json.loads(path.read_text(encoding="utf-8"), object_pairs_hook=unique_fields)
    spec = payload["spec"]
    expected = {
        "numberOfConnections": concurrency, "numberOfRequests": requests,
        "testType": "number-of-requests", "method": "GET", "client": "net/http.v1",
        "url": "http://127.0.0.1:8080/benchmark/payload", "timeoutSeconds": 10,
    }
    if any(type(spec[key]) is not type(value) or spec[key] != value for key, value in expected.items()):
        raise ValueError(f"{path.name}: unexpected Bombardier workload")
    result = payload["result"]
    counts = {"req2xx": requests, **dict.fromkeys(("req1xx", "req3xx", "req4xx", "req5xx", "others"), 0)}
    if result.get("errors") or any(type(result[key]) is not int or result[key] != value for key, value in counts.items()):
        raise ValueError(f"{path.name}: errors, non-2xx responses, or incomplete request count")
    elapsed = number(result["timeTakenSeconds"], 0)
    if elapsed == 0:
        raise ValueError(f"{path.name}: elapsed time must be positive")
    if not measured:
        return {}
    latency = result["latency"]["percentiles"]
    p50, p95, p99 = (number(latency[key], 0) for key in ("50", "95", "99"))
    if not p50 <= p95 <= p99:
        raise ValueError(f"{path.name}: invalid latency percentile order")
    return {
        "throughput": (number(requests / elapsed, 0), "req/s", "higher_is_better"),
        "p50": (p50 / 1000, "ms", "lower_is_better"),
        "p95": (p95 / 1000, "ms", "lower_is_better"),
        "p99": (p99 / 1000, "ms", "lower_is_better"),
    }


def parse(root, profile, warmup, requests):
    expected_logs = {f"{round_name}-c{concurrency}.json"
                     for round_name in ("warmup", "formal") for concurrency in (1, 32)}
    logs = root / "bombardier"
    if {path.name for path in logs.glob("*.json")} != expected_logs:
        raise ValueError("expected four Bombardier reports for concurrency 1 and 32")
    metrics = {}
    for concurrency in (1, 32):
        read_run(logs / f"warmup-c{concurrency}.json", concurrency, warmup, measured=False)
        measured = read_run(logs / f"formal-c{concurrency}.json", concurrency, requests, measured=True)
        group = f"HTTP GET c={concurrency}"
        for key, (value, unit, direction) in measured.items():
            metrics[f"c{concurrency}/{key}"] = {
                "value": value, "unit": unit, "direction": direction, "group": group,
            }
    packages = dict(line.split() for line in (root / "runtime-packages.txt").read_text().splitlines())
    parameters = {
        "profile": profile, "transport": "java-nio", "http_version": "1.1", "path": "/benchmark/payload", "payload_bytes": 1024,
        "payload_sha256": (root / "payload-sha256.txt").read_text().strip(),
        "concurrency": [1, 32], "keep_alive": True, "warmup_requests": warmup,
        "requests": requests, "bombardier": "2.0.2",
        "jdk": packages["java-17-openjdk-headless"],
    }
    return {"parameters": parameters, "results": metrics}


def main():
    root = Path(sys.argv[1])
    try:
        result = parse(root, sys.argv[2], int(sys.argv[3]), int(sys.argv[4]))
        (root / "benchmark.json").write_text(
            json.dumps(result, indent=2, allow_nan=False) + "\n", encoding="utf-8"
        )
    except (OSError, KeyError, TypeError, ValueError, OverflowError) as exc:
        print(f"Bombardier results: {exc}", file=sys.stderr)
        return 50
    return 0


if __name__ == "__main__":
    sys.exit(main())
