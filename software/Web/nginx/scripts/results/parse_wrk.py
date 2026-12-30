#!/usr/bin/env python3
"""Parse the saved wrk output of the nginx static-file benchmark.

The parser is deliberately strict: every scenario declared on the command line
must appear exactly once in the raw log, every required field must be present,
values must be finite and positive, and socket errors must stay within the
allowed budget.  A missing or duplicated scenario is an error, never a silent
skip.
"""

from __future__ import annotations

import argparse
import json
import math
import re
import sys
from pathlib import Path

SCENARIO_RE = re.compile(
    r"^===== scenario (?P<name>\S+) file=(?P<file>\S+) bytes=(?P<bytes>\d+) "
    r"threads=(?P<threads>\d+) connections=(?P<connections>\d+) duration=(?P<duration>\S+) =====$"
)
END_RE = re.compile(r"^===== end (?P<name>\S+) =====$")
THREADS_RE = re.compile(r"^\s*(?P<threads>\d+) threads and (?P<connections>\d+) connections$")
LATENCY_STATS_RE = re.compile(
    r"^\s*Latency\s+(?P<avg>[\d.]+(?:us|ms|s|m))\s+(?P<stdev>[\d.]+(?:us|ms|s|m))\s+"
    r"(?P<max>[\d.]+(?:us|ms|s|m))\s+(?P<within>[\d.]+)%$"
)
LATENCY_PCT_RE = re.compile(r"^\s*(?P<pct>\d+)%\s+(?P<value>[\d.]+(?:us|ms|s|m))$")
REQUESTS_RE = re.compile(r"^\s*(?P<count>\d+) requests in (?P<seconds>[\d.]+)s, (?P<read>\S+) read$")
SOCKET_RE = re.compile(
    r"^\s*Socket errors: connect (?P<connect>\d+), read (?P<read>\d+), "
    r"write (?P<write>\d+), timeout (?P<timeout>\d+)$"
)
REQ_PER_SEC_RE = re.compile(r"^\s*Requests/sec:\s+(?P<value>[\d.]+)$")
TRANSFER_RE = re.compile(r"^\s*Transfer/sec:\s+(?P<value>[\d.]+)(?P<unit>K|M|G)?B$")

SIZE_UNIT = {"": 1, "K": 1024, "M": 1024 ** 2, "G": 1024 ** 3}
TIME_UNIT_MS = {"us": 1e-3, "ms": 1.0, "s": 1000.0, "m": 60000.0}


class ParseError(RuntimeError):
    pass


def to_ms(text: str) -> float:
    match = re.fullmatch(r"(?P<value>[\d.]+)(?P<unit>us|ms|s|m)", text)
    if not match:
        raise ParseError(f"unsupported latency value: {text}")
    return float(match.group("value")) * TIME_UNIT_MS[match.group("unit")]


def to_bytes(text: str) -> float:
    match = re.fullmatch(r"(?P<value>[\d.]+)(?P<unit>K|M|G)?(?P<suffix>B)?", text)
    if not match:
        raise ParseError(f"unsupported size value: {text}")
    return float(match.group("value")) * SIZE_UNIT[match.group("unit") or ""]


def finite_positive(value: float, label: str) -> float:
    if not math.isfinite(value) or value <= 0:
        raise ParseError(f"{label} must be a finite positive number, got {value}")
    return value


def split_blocks(lines: list[str]) -> dict[str, list[str]]:
    blocks: dict[str, list[str]] = {}
    current: str | None = None
    for line in lines:
        start = SCENARIO_RE.match(line)
        if start:
            name = start.group("name")
            if name in blocks:
                raise ParseError(f"scenario {name} appears more than once")
            blocks[name] = []
            current = name
            continue
        end = END_RE.match(line)
        if end:
            if current != end.group("name"):
                raise ParseError(f"unexpected end marker for {end.group('name')}")
            current = None
            continue
        if current is not None:
            blocks[current].append(line)
    if current is not None:
        raise ParseError(f"scenario {current} has no end marker")
    return blocks


def parse_block(name: str, lines: list[str], header: re.Match[str]) -> dict[str, object]:
    latency_avg = None
    latency_max = None
    latencies: dict[int, float] = {}
    requests = None
    requests_seconds = None
    read_bytes = None
    # wrk only prints the "Socket errors" line when at least one counter is
    # non-zero, so an absent line means "no socket errors".
    socket_errors = {"connect": 0, "read": 0, "write": 0, "timeout": 0}
    requests_per_sec = None
    transfer_per_sec = None

    for line in lines:
        match = THREADS_RE.match(line)
        if match:
            if match.group("threads") != header.group("threads") or \
               match.group("connections") != header.group("connections"):
                raise ParseError(
                    f"scenario {name}: wrk reported {match.group('threads')} threads and "
                    f"{match.group('connections')} connections, expected "
                    f"{header.group('threads')} and {header.group('connections')}"
                )
            continue
        match = LATENCY_STATS_RE.match(line)
        if match:
            latency_avg = to_ms(match.group("avg"))
            latency_max = to_ms(match.group("max"))
            continue
        match = LATENCY_PCT_RE.match(line)
        if match:
            latencies[int(match.group("pct"))] = to_ms(match.group("value"))
            continue
        match = REQUESTS_RE.match(line)
        if match:
            requests = int(match.group("count"))
            requests_seconds = float(match.group("seconds"))
            read_bytes = to_bytes(match.group("read"))
            continue
        match = SOCKET_RE.match(line)
        if match:
            socket_errors = {
                key: int(match.group(key)) for key in ("connect", "read", "write", "timeout")
            }
            continue
        match = REQ_PER_SEC_RE.match(line)
        if match:
            requests_per_sec = float(match.group("value"))
            continue
        match = TRANSFER_RE.match(line)
        if match:
            transfer_per_sec = float(match.group("value")) * SIZE_UNIT[match.group("unit") or ""]
            continue

    missing = [
        label
        for label, value in (
            ("latency average", latency_avg),
            ("latency max", latency_max),
            ("requests", requests),
            ("Requests/sec", requests_per_sec),
            ("Transfer/sec", transfer_per_sec),
        )
        if value is None
    ]
    if missing:
        raise ParseError(f"scenario {name}: missing fields: {', '.join(missing)}")
    for percentile in (50, 99):
        if percentile not in latencies:
            raise ParseError(f"scenario {name}: missing {percentile}% latency distribution")

    assert latency_avg is not None and latency_max is not None
    assert requests is not None and requests_seconds is not None and read_bytes is not None
    assert requests_per_sec is not None and transfer_per_sec is not None

    finite_positive(requests_per_sec, f"{name} Requests/sec")
    finite_positive(latency_avg, f"{name} latency average")

    group = name
    results = {
        f"{group}/requests_per_sec": {
            "value": round(requests_per_sec, 2),
            "unit": "requests/s",
            "direction": "higher_is_better",
            "group": group,
        },
        f"{group}/transfer_bytes_per_sec": {
            "value": round(transfer_per_sec, 2),
            "unit": "bytes/s",
            "direction": "higher_is_better",
            "group": group,
        },
        f"{group}/latency_avg_ms": {
            "value": round(latency_avg, 3),
            "unit": "ms",
            "direction": "lower_is_better",
            "group": group,
        },
        f"{group}/latency_p50_ms": {
            "value": round(latencies[50], 3),
            "unit": "ms",
            "direction": "lower_is_better",
            "group": group,
        },
        f"{group}/latency_p99_ms": {
            "value": round(latencies[99], 3),
            "unit": "ms",
            "direction": "lower_is_better",
            "group": group,
        },
    }

    return {
        "file": header.group("file"),
        "file_bytes": int(header.group("bytes")),
        "threads": int(header.group("threads")),
        "connections": int(header.group("connections")),
        "duration": header.group("duration"),
        "requests": requests,
        "requests_seconds": requests_seconds,
        "read_bytes": read_bytes,
        "read_bytes_per_sec": round(read_bytes / requests_seconds, 2),
        "latency_max_ms": round(latency_max, 3),
        "socket_errors": socket_errors,
        "results": results,
    }


def parse(raw_text: str, expected: dict[str, dict[str, int]], allow_socket_errors: int) -> dict:
    lines = raw_text.splitlines()
    blocks = split_blocks(lines)
    missing = sorted(set(expected) - set(blocks))
    unexpected = sorted(set(blocks) - set(expected))
    if missing:
        raise ParseError(f"missing scenarios in raw output: {', '.join(missing)}")
    if unexpected:
        raise ParseError(f"unexpected scenarios in raw output: {', '.join(unexpected)}")

    headers: dict[str, re.Match[str]] = {}
    for line in lines:
        match = SCENARIO_RE.match(line)
        if match:
            headers[match.group("name")] = match

    scenarios: dict[str, dict] = {}
    results: dict[str, dict] = {}
    for name, spec in expected.items():
        header = headers[name]
        if int(header.group("bytes")) != spec["file_bytes"]:
            raise ParseError(
                f"scenario {name}: raw log declares {header.group('bytes')} bytes, "
                f"expected {spec['file_bytes']}"
            )
        parsed = parse_block(name, blocks[name], header)
        total_errors = sum(parsed["socket_errors"].values())  # type: ignore[arg-type]
        if total_errors > allow_socket_errors:
            raise ParseError(
                f"scenario {name}: {total_errors} socket errors "
                f"(allowed {allow_socket_errors}): {parsed['socket_errors']}"
            )
        scenarios[name] = parsed
        results.update(parsed["results"])  # type: ignore[arg-type]

    first = next(iter(scenarios.values()))
    parameters = {
        "threads": first["threads"],
        "connections": first["connections"],
        "duration_seconds": int(first["duration"].rstrip("s")),
        "http_version": "1.1",
        "file_sizes_bytes": {name: spec["file_bytes"] for name, spec in expected.items()},
    }
    return {
        "parameters": parameters,
        "scenarios": {
            name: {
                key: value
                for key, value in parsed.items()
                if key not in {"results", "socket_errors"}
            }
            | {"socket_errors": parsed["socket_errors"]}
            for name, parsed in scenarios.items()
        },
        "results": results,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--raw", type=Path, required=True, help="saved wrk raw output")
    parser.add_argument("--output", type=Path, required=True, help="benchmark JSON path")
    parser.add_argument("--scenario", action="append", required=True,
                        help="scenario name=file_bytes, repeatable")
    parser.add_argument("--allow-socket-errors", type=int, default=0)
    args = parser.parse_args()

    expected: dict[str, dict[str, int]] = {}
    for item in args.scenario:
        name, _, size = item.partition("=")
        if not name or not size.isdigit():
            print(f"invalid --scenario value: {item}", file=sys.stderr)
            return 2
        expected[name] = {"file_bytes": int(size)}

    try:
        raw = args.raw.read_text(encoding="utf-8", errors="strict")
    except OSError as exc:
        print(f"cannot read raw output: {exc}", file=sys.stderr)
        return 2

    try:
        document = parse(raw, expected, args.allow_socket_errors)
    except ParseError as exc:
        print(f"[nginx-parser] ERROR: {exc}", file=sys.stderr)
        return 1

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(document, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"[nginx-parser] wrote {len(document['results'])} metrics to {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
