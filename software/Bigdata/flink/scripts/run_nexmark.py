#!/usr/bin/env python3
"""Run upstream Nexmark V1 queries and parse its result table."""

from __future__ import annotations

import argparse
import json
import os
import re
import signal
import subprocess
import sys
import time
from pathlib import Path
from urllib.request import ProxyHandler, build_opener

from results.parse_benchmark import BENCH_EVENTS, QUERIES, RESULT_RE, parse_result
from results.verify_native import count_markers, merge_counts, task_logs

WARMUP_EVENTS = 500_000
BENCH_TPS = 1_000_000
WARMUP_TPS = 5_000
SLOTS = 16
# 已知 native 能力缺口：q10 的 filesystem sink 链把 datagen source 送进
# DataStream 校验（只认 KafkaSource）；q12 的 processing-time TUMBLE 窗口不被
# WindowAggregate 支持。这两条允许回退，其余查询必须 native。
KNOWN_FALLBACK_QUERIES = {
    query
    for query in os.environ.get("OMNI_KNOWN_FALLBACK_QUERIES", "").replace(",", " ").split()
    if query
}
# 调优版在 warmup 阶段（23 条 × 500K 事件，约数分钟）跑完后逐条判定：名单外
# 查询没有 native 证据就立刻失败，否则要跑完 23 条 10M 事件的正式用例才能发现
# “整体回退”。不能只抽查前几条：开着 checkpoint 时 OmniStream 会对“没有受支持的
# 状态算子”的作业整体回退（StreamingJobGraphGenerator 的 rollback 日志），而
# q0/q1/q2 正是无状态投影/过滤查询，天然属于这一类。
DIRECT_OPENER = build_opener(ProxyHandler({}))


class NativeTracker:
    """按查询读取 TaskManager 日志增量，避免把整段历史重复计数。"""

    def __init__(self, log_dir: Path):
        self.log_dir = log_dir
        self.log_dir.mkdir(parents=True, exist_ok=True)

    def snapshot(self) -> dict[Path, int]:
        return {path: path.stat().st_size for path in task_logs(self.log_dir)}

    def collect(self, before: dict[Path, int]) -> dict:
        counts: dict = {}
        for path in task_logs(self.log_dir):
            try:
                data = path.read_bytes()
            except OSError:
                continue
            offset = before.get(path, 0)
            if len(data) < offset:
                offset = 0
            merge_counts(counts, count_markers(data[offset:].decode("utf-8", "replace")))
        return counts



def rest_json(port: int, endpoint: str) -> dict:
    try:
        with DIRECT_OPENER.open(f"http://127.0.0.1:{port}{endpoint}", timeout=3) as response:
            return json.load(response)
    except (OSError, ValueError):
        return {}


def job_states(port: int) -> dict[str, str]:
    return {
        entry["jid"]: entry["state"]
        for entry in rest_json(port, "/jobs/overview").get("jobs", [])
        if "jid" in entry and "state" in entry
    }


def wait_idle(port: int) -> None:
    next_status = time.monotonic() + 60
    while True:
        overview = rest_json(port, "/overview")
        if overview.get("jobs-running") == 0 and overview.get("slots-available", 0) >= SLOTS:
            return
        if time.monotonic() >= next_status:
            print(
                f"[flink] waiting for idle cluster: running={overview.get('jobs-running')}, "
                f"available_slots={overview.get('slots-available')}",
                flush=True,
            )
            next_status = time.monotonic() + 60
        time.sleep(2)


def set_workload(conf: Path, events: int, tps: int) -> None:
    text = conf.read_text(encoding="utf-8")
    updates = {
        "nexmark.workload.suite.100m.events.num": events,
        "nexmark.workload.suite.100m.tps": tps,
        "nexmark.workload.suite.100m.warmup.duration": "0s",
        "nexmark.workload.suite.100m.warmup.events.num": 0,
        "nexmark.workload.suite.100m.warmup.tps": 0,
    }
    for key, value in updates.items():
        pattern = re.compile(rf"^{re.escape(key)}:.*$", re.MULTILINE)
        text, count = pattern.subn(f"{key}: {value}", text)
        if count != 1:
            raise RuntimeError(f"expected exactly one upstream Nexmark key: {key}")
    conf.write_text(text, encoding="utf-8")


def require_cpu_metrics(log_path: Path) -> None:
    output = log_path.read_text(encoding="utf-8", errors="replace") if log_path.exists() else ""
    if not re.search(r"Report CPU metric: \[\s*\{", output):
        raise RuntimeError(
            "Nexmark CPU sender produced no TaskManager metrics during the first warmup; "
            f"check {log_path} and the nexmark.metric.reporter.port configuration"
        )


def terminate(process: subprocess.Popen) -> None:
    if process.poll() is not None:
        return
    os.killpg(process.pid, signal.SIGTERM)
    try:
        process.wait(timeout=5)
    except subprocess.TimeoutExpired:
        os.killpg(process.pid, signal.SIGKILL)
        process.wait(timeout=5)


def run_query(home: Path, port: int, phase: str, query: str, log_path: Path) -> tuple[int, bool]:
    previous = set(job_states(port))
    env = dict(os.environ)
    env["NEXMARK_HOME"] = str(home)
    with log_path.open("w+", encoding="utf-8") as output:
        process = subprocess.Popen(
            ["bash", "bin/run_query.sh", query], cwd=home, env=env,
            stdout=output, stderr=subprocess.STDOUT, start_new_session=True,
        )
        finished_at: float | None = None
        printed_at = 0
        observed_finish = False
        started_at = time.monotonic()
        next_status = started_at + 60
        # sql-client 侧异常退出时，Nexmark 的非守护线程会让客户端进程一直不退出，
        # 而集群里已经没有作业（states 恒为空）。没有这个上界就会像 run 46854310147
        # 那样在 q0 上挂 7 小时。上界之外先杀客户端，再按下面已有的判定收口。
        no_job_deadline = started_at + (180 if phase == "warmup" else 600)
        while process.poll() is None:
            output.flush()
            with log_path.open(encoding="utf-8", errors="replace") as reader:
                reader.seek(printed_at)
                chunk = reader.read()
                printed_at = reader.tell()
            if chunk:
                print(chunk, end="", flush=True)
            states = {jid: state for jid, state in job_states(port).items() if jid not in previous}
            if any(state in {"FAILED", "CANCELED"} for state in states.values()):
                terminate(process)
                raise RuntimeError(f"{phase}/{query}: Flink job failed: {states}")
            if "FINISHED" in states.values():
                observed_finish = True
                finished_at = finished_at or time.monotonic()
            if finished_at is not None and time.monotonic() - finished_at > (5 if phase == "warmup" else 15):
                terminate(process)
                break
            if not states and time.monotonic() > no_job_deadline:
                terminate(process)
                raise RuntimeError(
                    f"{phase}/{query}: the client never exposed a running Flink job and "
                    f"produced no result after {int(time.monotonic() - started_at)}s; "
                    "see the client output above (a sql-client startup failure looks like "
                    "'Process execution failed due error')"
                )
            if time.monotonic() >= next_status:
                print(
                    f"[flink] {phase}/{query} still running after "
                    f"{int(time.monotonic() - started_at)}s; Flink jobs={states}",
                    flush=True,
                )
                next_status = time.monotonic() + 60
            time.sleep(1)
        with log_path.open(encoding="utf-8", errors="replace") as reader:
            reader.seek(printed_at)
            print(reader.read(), end="", flush=True)
        return process.returncode or 0, observed_finish


def execute(args: argparse.Namespace) -> None:
    home = args.nexmark_home
    result_dir = args.results_dir
    result_dir.mkdir(parents=True, exist_ok=True)
    tracker = NativeTracker(args.native_log_dir) if args.native_log_dir else None
    evidence: list[dict] = []
    native_signals = 0
    raw = result_dir / "benchmark_flink_raw.log"
    with raw.open("w", encoding="utf-8") as record:
        for phase, events, tps in (
            ("warmup", WARMUP_EVENTS, WARMUP_TPS),
            ("bench", BENCH_EVENTS, BENCH_TPS),
        ):
            set_workload(home / "conf/nexmark.yaml", events, tps)
            for index, query in enumerate(QUERIES, 1):
                log_path = result_dir / f"{phase}-{query}.log"
                wait_idle(args.rest_port)
                print(f"[flink] {phase} {index}/{len(QUERIES)}: {query}", flush=True)
                before = tracker.snapshot() if tracker else None
                rc, observed_finish = run_query(home, args.rest_port, phase, query, log_path)
                output = log_path.read_text(encoding="utf-8", errors="replace")
                record.write(f"## {phase}/{query} rc={rc}\n{output}\n")
                record.flush()
                if tracker is not None:
                    counts = tracker.collect(before or {})
                    entry = {
                        "phase": phase,
                        "query": query,
                        "loading_marker": counts.get("loading_marker", 0),
                        "use_omni_flag_true": counts.get("use_omni_flag_true", 0),
                        "use_omni_flag_false": counts.get("use_omni_flag_false", 0),
                        "welcome_to_native": counts.get("welcome_to_native", 0),
                        "native_task_names": counts.get("native_tasks", []),
                        "fallback_task_names": counts.get("fallback_tasks", []),
                    }
                    evidence.append(entry)
                    native_signals += entry["use_omni_flag_true"] + entry["welcome_to_native"]
                    if args.native_evidence is not None:
                        args.native_evidence.parent.mkdir(parents=True, exist_ok=True)
                        args.native_evidence.write_text(
                            json.dumps({"queries": evidence}, indent=2, sort_keys=True) + "\n",
                            encoding="utf-8",
                        )
                    if phase == "warmup" and index == len(QUERIES):
                        silent = [
                            entry["query"]
                            for entry in evidence
                            if entry["phase"] == "warmup"
                            and entry["use_omni_flag_true"] == 0
                            and entry["welcome_to_native"] == 0
                        ]
                        unexpected = [
                            query for query in silent if query not in KNOWN_FALLBACK_QUERIES
                        ]
                        allowed = [
                            query for query in silent if query in KNOWN_FALLBACK_QUERIES
                        ]
                        if allowed:
                            print(
                                "[flink] known native fallbacks (allowed): "
                                f"{', '.join(allowed)}",
                                flush=True,
                            )
                        if unexpected:
                            raise RuntimeError(
                                "OmniStream ran stock Flink for "
                                f"{len(unexpected)}/{len(QUERIES)} warmup queries outside the "
                                f"known fallback list: {', '.join(unexpected)}. Every Nexmark "
                                "query except the known fallbacks must run natively, so the "
                                "10M benchmark will not start. Check "
                                f"{args.native_log_dir} and the OmniStream configuration"
                            )
                if phase == "warmup":
                    if not observed_finish and not any(RESULT_RE.match(line) for line in output.splitlines()):
                        raise RuntimeError(f"warmup/{query} has no FINISHED Flink job or Nexmark result row")
                    if rc != 0 and not observed_finish:
                        raise RuntimeError(f"warmup/{query}: Nexmark runner failed with exit {rc}")
                    if query == QUERIES[0]:
                        require_cpu_metrics(home / "log/metric-client.log")
                    continue
                # x86 stock 的短查询偶尔在第一次采样前就结束，Nexmark 抛
                # "metric reporter doesn't collect any metrics" 并丢掉结果行。
                # 同一查询重跑最多 3 次；只有这个已知竞态才重试。
                for attempt in range(3):
                    try:
                        parse_result(output, query, BENCH_EVENTS)
                        break
                    except ValueError as exc:
                        retryable = (
                            "metric reporter doesn't collect any metrics" in output
                            or "expected one Nexmark Results row" in str(exc)
                        )
                        if attempt == 2 or not retryable:
                            raise
                        print(
                            f"[flink] bench/{query}: no metrics/result, retry {attempt + 2}/3",
                            flush=True,
                        )
                        wait_idle(args.rest_port)
                        rc, observed_finish = run_query(
                            home, args.rest_port, phase, query, log_path
                        )
                        output = log_path.read_text(encoding="utf-8", errors="replace")
                        record.write(f"## {phase}/{query} retry={attempt + 1} rc={rc}\n{output}\n")
                        record.flush()
                if rc != 0 and not observed_finish:
                    raise RuntimeError(f"bench/{query}: Nexmark runner failed with exit {rc}")
    print(f"[flink] completed {len(QUERIES)} official Nexmark queries; parsing results next", flush=True)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--nexmark-home", required=True, type=Path)
    parser.add_argument("--flink-home", required=True, type=Path)
    parser.add_argument("--rest-port", required=True, type=int)
    parser.add_argument("--results-dir", required=True, type=Path)
    parser.add_argument("--native-log-dir", type=Path, default=None)
    parser.add_argument("--native-evidence", type=Path, default=None)
    args = parser.parse_args()
    os.environ["FLINK_HOME"] = str(args.flink_home)
    try:
        execute(args)
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as exc:
        print(f"[flink] ERROR: {exc}", file=sys.stderr, flush=True)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
