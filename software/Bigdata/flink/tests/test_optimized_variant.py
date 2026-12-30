"""Checks for the OmniStream (optimized) variant wiring and native evidence parsing."""

from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

CASE_DIR = Path(__file__).resolve().parents[1]
SCRIPTS = CASE_DIR / "scripts"
VERIFY = SCRIPTS / "results/verify_native.py"
sys.path.insert(0, str(SCRIPTS))

from results import verify_native  # noqa: E402


def test_optimized_builder_deploys_the_pinned_release() -> None:
    common = (SCRIPTS / "common.sh").read_text(encoding="utf-8")
    builder = (SCRIPTS / "builders/optimized.sh").read_text(encoding="utf-8")

    assert 'OMNI_VERSION="1.4.0"' in common
    assert 'OMNI_RELEASE_TAG="tag_BoostKit_26.2.RC1.B024"' in common
    assert 'OMNI_PACKAGE_SHA256="09e695f047ba6174ff7e0dec06d7b5106eb23c4e0d9edbfea5afad98f34dea55"' in common
    assert 'OMNI_DEPS_SHA256="960a7c6fb392a9d24b80cb095c7b15eb4a9a3cf1011ee53eece4c5be5fd58092"' in common
    assert 'OMNI_ADAPTOR_JAR="flink-tnel-0.1-SNAPSHOT.jar"' in common
    # 补丁版 TaskManagerRunner 需要 org.json / gson，否则 TM 会在 native 初始化后退出。
    assert 'OMNI_JSON_JAR="json-20240303.jar"' in common
    assert 'OMNI_JSON_SHA256="3cf6cd6892e32e2b4c1c39e0f52f5248a2f5b37646fdfbb79a66b46b618414ed"' in common
    assert 'OMNI_GSON_JAR="gson-2.11.0.jar"' in common
    assert 'OMNI_GSON_SHA256="57928d6e5a6edeb2abd3770a8f95ba44dce45f3b23b7a9dc2b309c581552a78b"' in common
    assert '"https://repo.huaweicloud.com/repository/maven"' in common
    # aarch64 调优构建必须自己完成校验、部署和配置；基础版构建只允许出现在
    # 非 aarch64 的上游原版回退分支。
    assert "build_flink_base || return $?" in builder
    for call in (
        "prepare_flink_release || return $?",
        "prepare_nexmark || return $?",
        "omnistream_verify_archive",
        "omnistream_verify_package",
        "omnistream_verify_shared_libraries",
        "omnistream_install_runtime_jars || return $?",
        "omnistream_configure_flink",
        "omnistream_write_build_variant",
    ):
        assert call in builder
    assert '"flink_runtime_jars"' in builder
    # 发布包支持表不含 datagen/blackhole，需支持预置自建原生产物
    assert "omnistream_deploy_prebuilt_native || return $" in builder
    assert "omnistream_first_existing" in builder
    assert "omnistream_link_native_library_names" in builder
    assert "omnistream_patch_classpath || return $" in builder
    assert "omnistream_stage_prebuilt_from_build_tree" in builder
    assert "OMNI_NATIVE_BUILD_DIR" in (SCRIPTS / "common.sh").read_text(encoding="utf-8")
    assert "OMNI_REQUIRE_PREBUILT" in builder
    assert "prebuilt native artifacts were requested" in builder
    assert "omnistream_write_deployment || return $" in builder
    common = (SCRIPTS / "common.sh").read_text(encoding="utf-8")
    assert 'OMNI_PREBUILT_DIR=' in common
    assert 'OMNI_REQUIRE_PREBUILT="${OMNI_REQUIRE_PREBUILT:-0}"' in common
    assert "omnistream_load_deployment" in (SCRIPTS / "common.sh").read_text(encoding="utf-8")
    # 包内文件名在版本间变过（flink-tnel/libtnel vs boostkit-omniadaptor/libboostkit-omnistream），
    # 必须按实际内容识别而不是写死
    assert "libboostkit-omnistream.so.[0-9]*" in builder
    assert "boostkit-omniadaptor-flink-*.jar" in builder
    # 标准形态：保持 Flink 默认算子链，不引入 CSV 负载，也不注入 SET 语句
    assert "omnistream_disable_chaining_in_queries" not in builder
    assert "pipeline.operator-chaining" not in builder
    assert "csv-source.sql" not in builder
    assert 'cp -f "${target}" "${FLINK_HOME}/lib/"' in builder


def test_dispatch_keeps_the_optimized_provenance() -> None:
    dispatch = (SCRIPTS / "builders/dispatch.sh").read_text(encoding="utf-8")

    assert 'source "${SCRIPT_DIR}/scripts/builders/optimized.sh"' in dispatch
    assert "build_flink_optimized || return $?" in dispatch
    # 调优构建写出的 build_variant.json 不能被分流的兜底内容覆盖。
    assert 'if [[ ! -s "${RESULTS_DIR}/build_variant.json" ]]; then' in dispatch


def test_optimized_build_uses_the_stock_distribution_off_aarch64(tmp_path: Path) -> None:
    """A non-AArch64 target builds stock Flink and records the native tuning as absent."""
    results = tmp_path / "results"
    script = (
        'source "$1"\n'
        'initialize_runtime() { mkdir -p "$RESULTS_DIR"; }\n'
        'build_flink_base() { log_message "stub: stock Apache Flink"; return 0; }\n'
        "PERF_VARIANT=optimized EXPECTED_ARCH=x86_64 build_flink_optimized\n"
    )
    result = subprocess.run(
        ["bash", "-c", script, "bash", str(SCRIPTS / "builders/optimized.sh")],
        env={
            **os.environ,
            "PERF_VARIANT": "optimized",
            "EXPECTED_ARCH": "x86_64",
            "SOFTWARE_VERSION": "1.16.3",
            "PERF_RUN_ID": "test-run",
            "PERF_WORK_DIR": str(tmp_path / "work"),
            "RESULTS_DIR": str(results),
        },
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 0, result.stdout + result.stderr
    assert "aarch64 artifacts only" in result.stdout
    assert "stub: stock Apache Flink" in result.stdout
    payload = json.loads((results / "build_variant.json").read_text(encoding="utf-8"))
    assert payload["variant"] == "optimized"
    assert payload["architecture"] == "x86_64"
    assert payload["source"]["mode"] == "upstream-stock"
    assert payload["optimization"]["tuned_paths_effective"] is False
    assert payload["parameters"]["omnistream"] is False


def test_start_and_test_activate_native_only_for_optimized() -> None:
    common = (SCRIPTS / "common.sh").read_text(encoding="utf-8")
    start = (SCRIPTS / "stages/start.sh").read_text(encoding="utf-8")
    test = (SCRIPTS / "stages/test.sh").read_text(encoding="utf-8")

    assert "flink_optimized_native_enabled" in common
    assert "flink_optimized_native_enabled || return 0" in common
    assert "NATIVE_TNEL_ENABLE=1" in common
    assert 'export OMNI_HOME FLINK_PERFORMANCE NATIVE_TNEL_ENABLE WRITE_TO_FILE LD_LIBRARY_PATH' in common
    assert "omnistream_patch_classpath" in (SCRIPTS / "builders/optimized.sh").read_text(encoding="utf-8")
    assert "omnistream_wait_for_tm_load || return $?" in start
    # 集群起不来时要把 JM/TM 日志尾部打到流水线日志，便于直接定位。
    assert "dump_runtime_log_tails" in common
    assert "dump_runtime_log_tails" in start
    # sender 用 jps 找 TM：Runner 上 jps 返回空，改用本任务 pid 文件驱动的 shim。
    assert "prepare_nexmark_jps_shim" in common
    assert "prepare_nexmark_jps_shim || return $?" in start
    assert "wait_for_cpu_metric_sender || return $?" in start
    assert "Start to monitor process" in common
    assert "export_omnistream_environment || return $?" in start
    assert "export_omnistream_environment || return $?" in test
    assert "--require-native" in test


def test_library_path_finds_the_jvm_libraries(tmp_path: Path) -> None:
    """Bisheng JDK8 的 libjvm.so 在 jre/lib/<arch>/server，不能只给 jre/lib/<arch>。"""

    java_home = tmp_path / "bisheng-jdk"
    (java_home / "jre/lib/aarch64/server").mkdir(parents=True)
    (java_home / "jre/lib/aarch64/server/libjvm.so").write_bytes(b"")
    (java_home / "jre/lib/aarch64/libjawt.so").write_bytes(b"")
    script = "\n".join([
        f'source "{SCRIPTS}/common.sh"',
        "OMNI_DIR=/opt/omnistream",
        "OMNI_DEPS_DIR=/opt/omnistream-deps",
        f'JAVA_HOME="{java_home}"',
        "omnistream_library_path",
    ])
    completed = subprocess.run(["bash", "-c", script], capture_output=True, text=True, check=False)
    assert completed.returncode == 0, completed.stderr
    entries = completed.stdout.strip().split(":")
    assert entries[0] == "/opt/omnistream"
    assert entries[1] == "/opt/omnistream-deps"
    assert f"{java_home}/jre/lib/aarch64/server" in entries
    assert f"{java_home}/jre/lib/aarch64" in entries
    assert len(entries) == len(set(entries))


def test_native_gate_runs_after_the_whole_warmup_phase() -> None:
    """q0/q1/q2 无状态查询在开着 checkpoint 时本就整体回退，不能据此提前失败。"""

    runner = (SCRIPTS / "run_nexmark.py").read_text(encoding="utf-8")
    common = (SCRIPTS / "common.sh").read_text(encoding="utf-8")
    test = (SCRIPTS / "stages/test.sh").read_text(encoding="utf-8")
    assert "except the known fallbacks" in runner
    assert "OMNI_KNOWN_FALLBACK_QUERIES" in runner
    assert "OMNI_KNOWN_FALLBACK_QUERIES" in common
    assert "--require-all-queries-native" in test
    assert "--allow-fallback-queries" in test
    assert "--require-all-queries-native" in (SCRIPTS / "results/verify_native.py").read_text(encoding="utf-8")
    assert "NATIVE_GATE_QUERIES" not in runner


def test_native_gate_allows_only_the_known_fallback_queries(tmp_path: Path) -> None:
    evidence = tmp_path / "native_evidence.json"
    queries = [{"phase": "warmup", "query": q,
                "use_omni_flag_true": 0 if q in {"q10", "q12"} else 1,
                "use_omni_flag_false": 2 if q in {"q10", "q12"} else 0,
                "welcome_to_native": 0 if q in {"q10", "q12"} else 1}
               for q in ("q0", "q10", "q12", "q13")]
    evidence.write_text(json.dumps({"queries": queries}) + "\n", encoding="utf-8")

    log_dir = tmp_path / "log"
    log_dir.mkdir()
    (log_dir / "taskexecutor-0-localhost.log").write_text(
        "Loading Task Native Execution Library\n"
        "Task name is Source -> Calc and useOmniFlag is true \n"
        "welcome to native\n",
        encoding="utf-8",
    )
    accepted = subprocess.run(
        [sys.executable, str(VERIFY), "--flink-log-dir", str(log_dir),
         "--results-dir", str(tmp_path), "--evidence", str(evidence),
         "--require-all-queries-native", "--allow-fallback-queries", "q10,q12"],
        capture_output=True, text=True, check=False,
    )
    assert accepted.returncode == 0, accepted.stdout + accepted.stderr
    status = json.loads((tmp_path / "native_status.json").read_text(encoding="utf-8"))
    assert status["allowed_fallback_queries"] == ["q10", "q12"]
    assert status["unexpected_fallback_queries"] == []

    queries[3]["use_omni_flag_true"] = 0
    queries[3]["welcome_to_native"] = 0
    evidence.write_text(json.dumps({"queries": queries}) + "\n", encoding="utf-8")
    rejected = subprocess.run(
        [sys.executable, str(VERIFY), "--flink-log-dir", str(log_dir),
         "--results-dir", str(tmp_path), "--evidence", str(evidence),
         "--require-all-queries-native", "--allow-fallback-queries", "q10,q12"],
        capture_output=True, text=True, check=False,
    )
    assert rejected.returncode == 1
    status = json.loads((tmp_path / "native_status.json").read_text(encoding="utf-8"))
    assert status["unexpected_fallback_queries"] == ["q13"]


def test_task_logs_includes_rotated_taskmanager_logs(tmp_path: Path) -> None:
    log_dir = tmp_path / "log"
    log_dir.mkdir()
    (log_dir / "taskexecutor-0.log").write_text("a\n", encoding="utf-8")
    (log_dir / "taskexecutor-0.log.1").write_text("b\n", encoding="utf-8")
    (log_dir / "taskmanager-0.log.2").write_text("c\n", encoding="utf-8")
    (log_dir / "other.log").write_text("d\n", encoding="utf-8")
    names = sorted(path.name for path in verify_native.task_logs(log_dir))
    assert names == ["taskexecutor-0.log", "taskexecutor-0.log.1", "taskmanager-0.log.2"]


def test_count_markers_splits_native_and_fallback_tasks() -> None:
    text = (
        "Loading Task Native Execution Library\n"
        "Task name is Source -> Calc and useOmniFlag is true \n"
        "Task name is Window -> Sink and useOmniFlag is false \n"
        "welcome to native\n"
    )
    counts = verify_native.count_markers(text)
    assert counts["loading_marker"] == 1
    assert counts["use_omni_flag_true"] == 1
    assert counts["use_omni_flag_false"] == 1
    assert counts["welcome_to_native"] == 1
    assert counts["native_tasks"] == ["Source -> Calc"]
    assert counts["fallback_tasks"] == ["Window -> Sink"]


def test_classify_requires_native_evidence() -> None:
    assert verify_native.classify({"welcome_to_native": 2, "use_omni_flag_true": 3}) == verify_native.NATIVE
    assert verify_native.classify({"welcome_to_native": 1, "use_omni_flag_true": 0}) == verify_native.PARTIAL
    assert verify_native.classify({"welcome_to_native": 0, "use_omni_flag_true": 0}) == verify_native.FALLBACK


def test_verify_native_fails_a_fully_fallback_run(tmp_path: Path) -> None:
    log_dir = tmp_path / "log"
    log_dir.mkdir()
    (log_dir / "taskexecutor-0-localhost.log").write_text(
        "Loading Task Native Execution Library\n"
        "Task name is Source -> Calc -> Sink and useOmniFlag is false \n",
        encoding="utf-8",
    )
    review = subprocess.run(
        [sys.executable, str(VERIFY), "--flink-log-dir", str(log_dir),
         "--results-dir", str(tmp_path), "--require-native"],
        capture_output=True, text=True, check=False,
    )
    assert review.returncode == 1
    status = json.loads((tmp_path / "native_status.json").read_text(encoding="utf-8"))
    assert status["status"] == verify_native.FALLBACK
    assert status["use_omni_flag_false"] == 1


def test_verify_native_accepts_a_native_run_and_keeps_per_query_evidence(tmp_path: Path) -> None:
    log_dir = tmp_path / "log"
    log_dir.mkdir()
    (log_dir / "taskexecutor-0-localhost.log").write_text(
        "Loading Task Native Execution Library\n"
        "Task name is Source -> Calc and useOmniFlag is true \n"
        "welcome to native\n",
        encoding="utf-8",
    )
    evidence = tmp_path / "native_evidence.json"
    evidence.write_text(
        json.dumps({"queries": [
            {"phase": "warmup", "query": "q0", "use_omni_flag_true": 1,
             "use_omni_flag_false": 0, "welcome_to_native": 1},
            {"phase": "warmup", "query": "q1", "use_omni_flag_true": 0,
             "use_omni_flag_false": 2, "welcome_to_native": 0},
        ]}) + "\n",
        encoding="utf-8",
    )
    review = subprocess.run(
        [sys.executable, str(VERIFY), "--flink-log-dir", str(log_dir),
         "--results-dir", str(tmp_path), "--evidence", str(evidence), "--require-native"],
        capture_output=True, text=True, check=False,
    )
    assert review.returncode == 0
    status = json.loads((tmp_path / "native_status.json").read_text(encoding="utf-8"))
    assert status["status"] == verify_native.NATIVE
    assert status["queries_with_native_tasks"] == ["q0"]
    assert status["queries_without_native_tasks"] == ["q1"]


def _run_stock_test_stage(tmp_path: Path, architecture: str) -> list[str]:
    """Run the test stage with a stubbed Nexmark runner and return its arguments."""
    results = tmp_path / "results"
    results.mkdir()
    nexmark = tmp_path / "nexmark"
    (nexmark / "conf").mkdir(parents=True)
    (nexmark / "conf" / "nexmark.yaml").write_text("workload: {}\n", encoding="utf-8")
    flink = tmp_path / "flink"
    (flink / "log").mkdir(parents=True)
    script = (
        'source "$1"\n'
        'source "$2"\n'
        'initialize_runtime() { :; }\n'
        'load_java() { :; }\n'
        'export_omnistream_environment() { :; }\n'
        'python3() { if [[ "$1" == *run_nexmark.py ]]; then printf "%s\\n" "$@" > "${RESULTS_DIR}/nexmark_args.txt"; fi; return 0; }\n'
        "run_flink_benchmark\n"
    )
    result = subprocess.run(
        ["bash", "-c", script, "bash", str(SCRIPTS / "common.sh"), str(SCRIPTS / "stages/test.sh")],
        env={
            **os.environ,
            "PERF_VARIANT": "optimized",
            "EXPECTED_ARCH": architecture,
            "FLINK_HOME": str(flink),
            "NEXMARK_HOME": str(nexmark),
            "RESULTS_DIR": str(results),
            "PERF_WORK_DIR": str(tmp_path / "work"),
            "FLINK_REST_PORT": "8081",
        },
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 0, result.stdout + result.stderr
    return (results / "nexmark_args.txt").read_text(encoding="utf-8").splitlines()


def test_stock_x86_test_stage_does_not_request_native_evidence(tmp_path: Path) -> None:
    """The stock fallback must not enable the native tracker; otherwise warmup fails."""
    args = _run_stock_test_stage(tmp_path, "x86_64")
    assert "--native-log-dir" not in args
    assert "--native-evidence" not in args


def test_aarch64_test_stage_requests_native_evidence(tmp_path: Path) -> None:
    args = _run_stock_test_stage(tmp_path, "aarch64")
    assert "--native-log-dir" in args
    assert "--native-evidence" in args
