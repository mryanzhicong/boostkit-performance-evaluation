#!/usr/bin/env python3
"""Summarize OmniStream native-execution evidence from the TaskManager logs.

调优版只有在 C++ 侧真正执行时才把结果算作 native：`useOmniFlag is true` 是 task
级判定，`welcome to native` 是 native 运行时自己打出来的加载日志。两者都为 0 时
说明作业整条回退，此时继续产出的只是基础版性能，不能当成 optimized 结果。
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

LOADING_MARKER = "Loading Task Native Execution Library"
RUN_MARKER = "welcome to native"
TASK_FLAG_RE = re.compile(r"Task name is (?P<task>.*?) and useOmniFlag is (?P<flag>true|false)")

NATIVE = "native"
PARTIAL = "partial"
FALLBACK = "fallback"


def count_markers(text: str) -> dict:
    """Count the three native markers inside one chunk of TaskManager output."""

    tasks_true = []
    tasks_false = []
    for match in TASK_FLAG_RE.finditer(text):
        name = match.group("task").strip()
        if match.group("flag") == "true":
            tasks_true.append(name)
        else:
            tasks_false.append(name)
    return {
        "loading_marker": text.count(LOADING_MARKER),
        "use_omni_flag_true": len(tasks_true),
        "use_omni_flag_false": len(tasks_false),
        "welcome_to_native": text.count(RUN_MARKER),
        "native_tasks": tasks_true,
        "fallback_tasks": tasks_false,
    }


def merge_counts(target: dict, addition: dict) -> dict:
    for key in ("loading_marker", "use_omni_flag_true", "use_omni_flag_false", "welcome_to_native"):
        target[key] = target.get(key, 0) + addition.get(key, 0)
    target.setdefault("native_tasks", []).extend(addition.get("native_tasks", []))
    target.setdefault("fallback_tasks", []).extend(addition.get("fallback_tasks", []))
    return target


def task_logs(log_dir: Path) -> list[Path]:
    # 第二个 TM 与第一个 TM 共用 FLINK_IDENT_STRING，日志会被 log4j 滚到
    # taskexecutor-0.log.1；只读 *.log 会把落在第二个 TM 上的查询误判成 stock。
    candidates = []
    for pattern in (
        "*taskexecutor*.log",
        "*taskexecutor*.log.*",
        "*taskmanager*.log",
        "*taskmanager*.log.*",
    ):
        candidates.extend(log_dir.glob(pattern))
    return sorted({path for path in candidates if path.is_file()})


def scan_logs(log_dir: Path) -> dict:
    totals = {
        "loading_marker": 0,
        "use_omni_flag_true": 0,
        "use_omni_flag_false": 0,
        "welcome_to_native": 0,
        "native_tasks": [],
        "fallback_tasks": [],
    }
    logs = task_logs(log_dir)
    for path in logs:
        merge_counts(totals, count_markers(path.read_text(encoding="utf-8", errors="replace")))
    totals["log_files"] = [str(path) for path in logs]
    return totals


def classify(totals: dict) -> str:
    native_signals = totals.get("welcome_to_native", 0)
    flag_true = totals.get("use_omni_flag_true", 0)
    if native_signals > 0 and flag_true > 0:
        return NATIVE
    if native_signals > 0 or flag_true > 0:
        return PARTIAL
    return FALLBACK


def build_status(log_dir: Path, evidence: Path | None) -> dict:
    totals = scan_logs(log_dir)
    status = {
        "status": classify(totals),
        "loading_marker": totals["loading_marker"],
        "use_omni_flag_true": totals["use_omni_flag_true"],
        "use_omni_flag_false": totals["use_omni_flag_false"],
        "welcome_to_native": totals["welcome_to_native"],
        "native_tasks": totals["native_tasks"],
        "fallback_tasks": totals["fallback_tasks"],
        "log_files": totals["log_files"],
    }
    if evidence is not None and evidence.is_file():
        payload = json.loads(evidence.read_text(encoding="utf-8"))
        queries = payload.get("queries", [])
        status["per_query"] = queries
        status["queries_with_native_tasks"] = sorted(
            {entry["query"] for entry in queries if entry.get("use_omni_flag_true", 0) > 0}
            or {entry["query"] for entry in queries if entry.get("welcome_to_native", 0) > 0}
        )
        status["queries_without_native_tasks"] = sorted(
            {entry["query"] for entry in queries} - set(status["queries_with_native_tasks"])
        )
    return status


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--flink-log-dir", required=True, type=Path)
    parser.add_argument("--results-dir", required=True, type=Path)
    parser.add_argument("--evidence", type=Path, default=None)
    parser.add_argument("--require-native", action="store_true")
    parser.add_argument("--require-all-queries-native", action="store_true")
    parser.add_argument(
        "--allow-fallback-queries",
        default="",
        help="Comma/space separated Nexmark queries whose native fallback is known and accepted.",
    )
    args = parser.parse_args()

    status = build_status(args.flink_log_dir, args.evidence)
    allowed = {
        query
        for query in args.allow_fallback_queries.replace(",", " ").split()
        if query
    }
    without_native = status.get("queries_without_native_tasks", [])
    status["configured_fallback_queries"] = sorted(allowed)
    status["allowed_fallback_queries"] = sorted(q for q in without_native if q in allowed)
    status["unexpected_fallback_queries"] = sorted(q for q in without_native if q not in allowed)
    args.results_dir.mkdir(parents=True, exist_ok=True)
    output = args.results_dir / "native_status.json"
    output.write_text(json.dumps(status, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(
        "[flink] OmniStream native evidence: status={status} loading={loading} "
        "useOmniFlag(true/false)={t}/{f} welcome_to_native={w}".format(
            status=status["status"],
            loading=status["loading_marker"],
            t=status["use_omni_flag_true"],
            f=status["use_omni_flag_false"],
            w=status["welcome_to_native"],
        ),
        flush=True,
    )
    if status["allowed_fallback_queries"]:
        print(
            "[flink] known native fallbacks (allowed): "
            f"{', '.join(status['allowed_fallback_queries'])}",
            flush=True,
        )
    if args.require_all_queries_native:
        missed = status["unexpected_fallback_queries"]
        if missed:
            print(
                "[flink] ERROR: OmniStream did not run natively for "
                f"{len(missed)} Nexmark queries outside the known fallback list: "
                f"{', '.join(missed)}. See {output}",
                file=sys.stderr,
                flush=True,
            )
            return 1
    if args.require_native and status["status"] == FALLBACK:
        print(
            "[flink] ERROR: no TaskManager task ran natively; the optimized run only "
            f"reproduced stock behaviour. See {output}",
            file=sys.stderr,
            flush=True,
        )
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
