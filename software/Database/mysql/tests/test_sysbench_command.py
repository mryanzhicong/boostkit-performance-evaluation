"""Keep the private Sysbench binary paired with its own Lua workloads."""

import hashlib
import os
import subprocess
from pathlib import Path

import pytest

CASE_DIR = Path(__file__).resolve().parents[1]
COMMON = CASE_DIR / "scripts" / "common.sh"
TEST_SH = CASE_DIR / "scripts" / "stages" / "test.sh"
START_SH = CASE_DIR / "scripts" / "stages" / "start.sh"
STOP_SH = CASE_DIR / "scripts" / "stages" / "stop.sh"


def test_run_sysbench_uses_private_lua_workload(tmp_path: Path) -> None:
    fake_sysbench = tmp_path / "sysbench"
    fake_sysbench.write_text(
        '#!/bin/sh\nprintf "LUA_PATH=%s\\n" "$LUA_PATH"\n'
        'printf "ARG=%s\\n" "$@"\n',
        encoding="utf-8",
    )
    fake_sysbench.chmod(0o755)
    lua_directory = tmp_path / "src" / "lua"
    results = tmp_path / "results"
    environment = os.environ | {
        "TEST_SCRIPT": str(COMMON),
        "TEST_BIN": str(fake_sysbench),
        "TEST_LUA_DIR": str(lua_directory),
        "TEST_RESULTS_DIR": str(results),
    }
    completed = subprocess.run(
        [
            "bash", "-c",
            'source "$TEST_SCRIPT"; SYSBENCH_BIN="$TEST_BIN"; '
            'SYSBENCH_LUA_DIR="$TEST_LUA_DIR"; RESULTS_DIR="$TEST_RESULTS_DIR"; '
            'mkdir -p "$RESULTS_DIR/sysbench-runs"; '
            'run_sysbench read_write 2 0 prepare',
        ],
        env=environment,
        capture_output=True,
        text=True,
        check=True,
    )
    assert f"LUA_PATH={lua_directory}/?.lua;;" in completed.stdout
    assert f"ARG={lua_directory}/oltp_read_write.lua" in completed.stdout
    assert "ARG=prepare" in completed.stdout
    assert "ARG=--table_size=10000000" in completed.stdout
    assert "ARG=--tables=64" in completed.stdout


def test_sysbench_links_the_client_library_of_the_deployed_server() -> None:
    script = (CASE_DIR / "scripts" / "prepare_sysbench.sh").read_text(encoding="utf-8")
    assert 'mysql_library_directory="$(cd "$(dirname "${mysql_config}")/.." && pwd)/lib"' in script
    assert "-L${mysql_library_directory}" in script
    assert "-Wl,-rpath,${mysql_library_directory}" in script


def test_run_sysbench_exports_the_deployed_client_library(tmp_path: Path) -> None:
    fake_sysbench = tmp_path / "sysbench"
    fake_sysbench.write_text(
        '#!/bin/sh\nprintf "LD_LIBRARY_PATH=%s\n" "$LD_LIBRARY_PATH"\n',
        encoding="utf-8",
    )
    fake_sysbench.chmod(0o755)
    mysql_base = tmp_path / "mysql"
    (mysql_base / "lib").mkdir(parents=True)
    environment = os.environ | {
        "TEST_SCRIPT": str(COMMON),
        "TEST_BIN": str(fake_sysbench),
        "TEST_LUA_DIR": str(tmp_path / "lua"),
        "TEST_RESULTS_DIR": str(tmp_path / "results"),
        "TEST_MYSQL_BASE_DIR": str(mysql_base),
    }
    completed = subprocess.run(
        [
            "bash", "-c",
            'source "$TEST_SCRIPT"; SYSBENCH_BIN="$TEST_BIN"; '
            'SYSBENCH_LUA_DIR="$TEST_LUA_DIR"; RESULTS_DIR="$TEST_RESULTS_DIR"; '
            'MYSQL_BASE_DIR="$TEST_MYSQL_BASE_DIR"; '
            'mkdir -p "$RESULTS_DIR/sysbench-runs"; '
            'run_sysbench read_write 2 0 prepare',
        ],
        env=environment,
        capture_output=True,
        text=True,
        check=True,
    )
    assert f"LD_LIBRARY_PATH={mysql_base}/lib" in completed.stdout


def test_run_sysbench_pins_the_client_to_its_cpu_set(tmp_path: Path) -> None:
    fake_sysbench = tmp_path / "sysbench"
    fake_sysbench.write_text('#!/bin/sh\nprintf "ARG=%s\\n" "$@"\n', encoding="utf-8")
    fake_sysbench.chmod(0o755)
    fake_taskset = tmp_path / "taskset"
    fake_taskset.write_text(
        '#!/bin/sh\nprintf "PIN=%s\\n" "$2"\nshift 2\nexec "$@"\n', encoding="utf-8"
    )
    fake_taskset.chmod(0o755)
    results = tmp_path / "results"
    completed = subprocess.run(
        [
            "bash", "-c",
            'source "$TEST_SCRIPT"; SYSBENCH_BIN="$TEST_BIN"; '
            'SYSBENCH_LUA_DIR="$TEST_LUA_DIR"; RESULTS_DIR="$TEST_RESULTS_DIR"; '
            'MYSQL_SYSBENCH_CPUS="300-307"; '
            'mkdir -p "$RESULTS_DIR/sysbench-runs"; '
            'run_sysbench read_only 32 1 read_only',
        ],
        env=os.environ | {
            "PATH": f"{tmp_path}:{os.environ['PATH']}",
            "TEST_SCRIPT": str(COMMON),
            "TEST_BIN": str(fake_sysbench),
            "TEST_LUA_DIR": str(tmp_path / "lua"),
            "TEST_RESULTS_DIR": str(results),
        },
        capture_output=True,
        text=True,
        check=True,
    )
    assert "PIN=300-307" in completed.stdout


def test_run_sysbench_rejects_fatal_worker_error_even_when_exit_is_zero(tmp_path: Path) -> None:
    fake_sysbench = tmp_path / "sysbench"
    fake_sysbench.write_text('#!/bin/sh\nprintf "FATAL: error 1040: Too many connections\\n"\n', encoding="utf-8")
    fake_sysbench.chmod(0o755)
    completed = subprocess.run(
        ["bash", "-c", f'source "{COMMON}"; SYSBENCH_BIN="{fake_sysbench}"; '
         f'SYSBENCH_LUA_DIR="{tmp_path}"; RESULTS_DIR="{tmp_path}"; '
         'mkdir -p "$RESULTS_DIR/sysbench-runs"; run_sysbench read_write 256 0 prepare'],
        capture_output=True, text=True, check=False,
    )
    assert completed.returncode == 50
    assert "reported FATAL errors despite exit code 0" in completed.stdout


@pytest.mark.parametrize("table_count,expected_success", [(64, True), (63, False)])
def test_prepared_table_count_checked_before_snapshot(
    tmp_path: Path, table_count: int, expected_success: bool,
) -> None:
    fake_mysql = tmp_path / "mysql"
    fake_mysql.write_text('#!/bin/sh\nprintf "%s\\n" "$TEST_TABLE_COUNT"\n', encoding="utf-8")
    fake_mysql.chmod(0o755)
    completed = subprocess.run(
        ["bash", "-c", f'source "{TEST_SH}"; MYSQL_BIN="{fake_mysql}"; '
         'MYSQL_HOST=127.0.0.1; MYSQL_PORT=3307; MYSQL_DB_USER=root; '
         'MYSQL_PASSWORD=test-password; validate_prepared_sysbench_tables'],
        env=os.environ | {"TEST_TABLE_COUNT": str(table_count)},
        capture_output=True, text=True, check=False,
    )
    assert (completed.returncode == 0) is expected_success
    assert ("verified all 64" if expected_success else "63 of 64") in completed.stdout


@pytest.mark.parametrize(
    "primary_avail,fallback_avail,expected_selected,expected_success",
    [
        (20_000_000_000, 0, "workspace", True),
        (1_000, 20_000_000_000, "fallback", True),
        (1_000, 1_000, None, False),
    ],
)
def test_snapshot_uses_fallback_when_workspace_cannot_hold_it(
    tmp_path: Path,
    primary_avail: int,
    fallback_avail: int,
    expected_selected: str | None,
    expected_success: bool,
) -> None:
    fallback_root = tmp_path / "fallback"
    fallback_root.mkdir()
    fallback_dir = fallback_root / "boostkit-mysql-snapshot-unit-test-1"
    environment = os.environ | {
        "TEST_SCRIPT": str(COMMON),
        "PERF_WORK_DIR": str(tmp_path),
        "TEST_PRIMARY": str(tmp_path),
        "TEST_FALLBACK": str(fallback_root),
        "TEST_PRIMARY_AVAIL": str(primary_avail),
        "TEST_FALLBACK_AVAIL": str(fallback_avail),
        "TEST_FALLBACK_DIR": str(fallback_dir),
    }
    script = (
        'source "$TEST_SCRIPT"\n'
        'df() {\n'
        '  case "${!#}" in\n'
        '    "$TEST_PRIMARY") printf "%s\\n" "$TEST_PRIMARY_AVAIL" ;;\n'
        '    "$TEST_FALLBACK") printf "%s\\n" "$TEST_FALLBACK_AVAIL" ;;\n'
        '    *) return 1 ;;\n'
        '  esac\n'
        '}\n'
        'MYSQL_SNAPSHOT_DIR="$PERF_WORK_DIR/instances/1/snapshot"\n'
        'MYSQL_SNAPSHOT_FALLBACK_ROOT="$TEST_FALLBACK"\n'
        'MYSQL_SNAPSHOT_FALLBACK_DIR="$TEST_FALLBACK_DIR"\n'
        'if select_mysql_snapshot_dir 1000000000; then\n'
        '  printf "selected=%s\\n" "$MYSQL_SNAPSHOT_DIR"\n'
        'else\n'
        '  printf "failed\\n"\n'
        'fi\n'
    )
    completed = subprocess.run(
        ["bash", "-c", script], env=environment,
        capture_output=True, text=True, check=False,
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    if expected_success:
        selected = (
            tmp_path / "instances" / "1" / "snapshot"
            if expected_selected == "workspace"
            else fallback_dir
        )
        assert f"selected={selected}" in completed.stdout
        assert ("using" in completed.stdout) is (expected_selected == "fallback")
    else:
        assert "failed" in completed.stdout
        assert "insufficient disk space" in completed.stdout


def test_formal_sysbench_runs_highest_thread_count_first() -> None:
    assert "threads_for_scenario=(256 128 32 1)" in TEST_SH.read_text(encoding="utf-8")


def test_instance_resources_are_numbered_and_only_one_is_enabled(tmp_path: Path) -> None:
    environment = os.environ | {
        "PERF_WORK_DIR": str(tmp_path),
        "PERF_RUN_ID": "unit-test",
        "RESULTS_DIR": str(tmp_path / "results"),
        "EXPECTED_ARCH": os.uname().machine,
        "MYSQL_PORT": "3307",
    }
    script = (
        f'source "{COMMON}"; initialize_runtime; '
        'printf "%s|%s|%s|%s|%s\n" "$MYSQL_INSTANCE_COUNT" "$MYSQL_PORT" '
        '"$SERVICE_DIR" "$MYSQL_SNAPSHOT_DIR" "$MYSQL_CONTAINER_NAME"; '
        'if configure_mysql_instance 2 >/dev/null; then exit 90; fi; '
        'MYSQL_INSTANCE_COUNT=2; configure_mysql_instance 2; '
        'printf "%s|%s|%s|%s\n" "$MYSQL_PORT" "$SERVICE_DIR" '
        '"$MYSQL_SNAPSHOT_DIR" "$MYSQL_CONTAINER_NAME"'
    )
    completed = subprocess.run(
        ["bash", "-c", script], env=environment, capture_output=True, text=True,
        check=True,
    )
    first, second = completed.stdout.splitlines()
    assert first == (
        f"1|3307|{tmp_path}/instances/1|{tmp_path}/instances/1/snapshot|"
        f"boostkit-mysql-{os.uname().machine}-unit-test-1"
    )
    assert second == (
        f"3308|{tmp_path}/instances/2|{tmp_path}/instances/2/snapshot|"
        f"boostkit-mysql-{os.uname().machine}-unit-test-2"
    )


def test_stop_cleans_only_enabled_instance(tmp_path: Path) -> None:
    instance_one = tmp_path / "instances" / "1"
    instance_two = tmp_path / "instances" / "2"
    instance_one.mkdir(parents=True)
    instance_two.mkdir(parents=True)
    (instance_one / "data-marker").write_text("one", encoding="utf-8")
    (instance_two / "data-marker").write_text("two", encoding="utf-8")
    fallback_root = tmp_path / "fallback"
    fallback_root.mkdir()
    fallback_snapshot = fallback_root / "boostkit-mysql-snapshot-unit-test-1"
    fallback_snapshot.mkdir()
    environment = os.environ | {
        "PERF_WORK_DIR": str(tmp_path),
        "PERF_RUN_ID": "unit-test",
        "RESULTS_DIR": str(tmp_path / "results"),
        "EXPECTED_ARCH": os.uname().machine,
        "MYSQL_SNAPSHOT_FALLBACK_ROOT": str(fallback_root),
    }
    completed = subprocess.run(
        [
            "bash", "-c",
            f'source "{STOP_SH}"; '
            'shutdown_mysql_server() { return 0; }; '
            'remove_mysql_container() { return 0; }; '
            'stop_mysql_service',
        ],
        env=environment, capture_output=True, text=True, check=False,
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    assert not instance_one.exists()
    assert (instance_two / "data-marker").read_text(encoding="utf-8") == "two"
    assert not fallback_snapshot.exists()


def test_start_visits_only_instance_one(tmp_path: Path) -> None:
    bin_dir = tmp_path / "mysql" / "bin"
    bin_dir.mkdir(parents=True)
    for name in ("mysqld", "mysql"):
        binary = bin_dir / name
        binary.write_text("#!/bin/sh\nexit 0\n", encoding="utf-8")
        binary.chmod(0o755)
    environment = os.environ | {
        "PERF_WORK_DIR": str(tmp_path),
        "PERF_RUN_ID": "unit-test",
        "RESULTS_DIR": str(tmp_path / "results"),
        "EXPECTED_ARCH": os.uname().machine,
    }
    completed = subprocess.run(
        [
            "bash", "-c",
            f'source "{START_SH}"; '
            'start_mysql_instance() { printf "%s|%s\n" "$MYSQL_INSTANCE_ID" "$SERVICE_DIR"; }; '
            'start_mysql_service',
        ],
        env=environment, capture_output=True, text=True, check=False,
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    assert completed.stdout.splitlines() == [f"1|{tmp_path}/instances/1"]
    assert not (tmp_path / "instances" / "2").exists()


@pytest.mark.parametrize("proxy_enabled", [False, True])
def test_single_container_is_limited_and_keeps_sysbench_on_host(
    tmp_path: Path, proxy_enabled: bool,
) -> None:
    archive_name = f"openEuler-docker.{os.uname().machine}.tar.xz"
    archive = tmp_path / archive_name
    archive.write_bytes(b"test image archive")
    (tmp_path / f"{archive_name}.sha256sum").write_text(
        f"{hashlib.sha256(archive.read_bytes()).hexdigest()}  {archive_name}\n",
        encoding="utf-8",
    )
    fake_docker = tmp_path / "docker"
    fake_docker.write_text(
        '#!/bin/sh\n'
        'printf "%s\\n" "$*" >> "$DOCKER_CALLS"\n'
        'case "$1 $2" in\n'
        '  "container inspect") exit 1 ;;\n'
        '  "image inspect") if [ "$3" = "--format" ]; then printf "%s\\n" "$DOCKER_TEST_ARCH"; fi; exit 0 ;;\n'
        'esac\n'
        'if [ "$1" = info ]; then exit 0; fi\n'
        'if [ "$1" = load ]; then printf "Loaded image: openeuler-24.03-lts-sp4:latest\\n"; exit 0; fi\n'
        'if [ "$1" = run ] && [ "$2" = --rm ]; then printf "ID=\\\"openEuler\\\"\\nVERSION=\\\"24.03 (LTS-SP4)\\\"\\n"; exit 0; fi\n'
        'if [ "$1" = run ]; then printf "test-container-id\\n"; exit 0; fi\n'
        'if [ "$1" = exec ]; then exit 0; fi\n'
        'exit 1\n', encoding="utf-8"
    )
    fake_docker.chmod(0o755)
    cert_dir = tmp_path / "anchors"
    cert_dir.mkdir()
    (cert_dir / "proxy-ca.crt").write_text("test CA fixture\n", encoding="utf-8")
    environment = os.environ | {
        "PATH": f"{tmp_path}:{os.environ['PATH']}",
        "DOCKER_CALLS": str(tmp_path / "docker-calls.log"),
        "PERF_WORK_DIR": str(tmp_path),
        "PERF_RUN_ID": "unit-test",
        "RESULTS_DIR": str(tmp_path / "results"),
        "EXPECTED_ARCH": os.uname().machine,
        "MYSQL_IMAGE_ARCHIVE_DIR": str(tmp_path),
        "MYSQL_CA_ANCHORS_DIR": str(cert_dir),
        "PERF_PROXY": "http://proxy.example.invalid:8080" if proxy_enabled else "",
        "DOCKER_TEST_ARCH": "amd64" if os.uname().machine == "x86_64" else "arm64",
    }
    completed = subprocess.run(
        ["bash", "-c", f'source "{COMMON}"; select_container_cpu_set() {{ printf "288-383 3\\n"; }}; initialize_runtime; require_mysql_container'],
        env=environment, capture_output=True, text=True, check=False,
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    calls = (tmp_path / "docker-calls.log").read_text(encoding="utf-8")
    assert "--cpus=8" in calls
    assert "--memory=32g" in calls
    assert "--ulimit nofile=65535:65535" in calls
    assert "--cpuset-cpus=288-383" in calls
    assert "--cpuset-mems=3" in calls
    assert "--network=host" in calls
    assert f"source={tmp_path},target={tmp_path}" in calls
    assert f"load --input {archive}" in calls
    assert "pull" not in calls
    assert "sysbench" not in calls
    assert "sed -i -e /^meta/" in calls
    assert "repo.huaweicloud.com\\/openeuler" in calls
    assert "/etc/yum.repos.d/openEuler.repo" in calls
    if proxy_enabled:
        assert f"source={cert_dir},target=/etc/pki/ca-trust/source/anchors,readonly" in calls
        assert f"exec --user 0 boostkit-mysql-{os.uname().machine}-unit-test-1 update-ca-trust extract" in calls
        assert calls.index("update-ca-trust extract") < calls.index("sed -i")
    else:
        assert "update-ca-trust" not in calls


def test_rejects_wrong_openeuler_image_release(tmp_path: Path) -> None:
    fake_docker = tmp_path / "docker"
    fake_docker.write_text(
        '#!/bin/sh\n'
        'printf "ID=\\\"openEuler\\\"\\nVERSION=\\\"22.03 (LTS-SP4)\\\"\\n"\n',
        encoding="utf-8",
    )
    fake_docker.chmod(0o755)
    completed = subprocess.run(
        ["bash", "-c", f'source "{COMMON}"; MYSQL_CONTAINER_IMAGE=old-image; verify_mysql_image_release'],
        env=os.environ | {"PATH": f"{tmp_path}:{os.environ['PATH']}"},
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode == 30
    assert "not openEuler 24.03 LTS SP4" in completed.stdout


@pytest.mark.parametrize("mode", ["prepare", "benchmark"])
def test_mysql_launch_sets_and_checks_prepared_statement_limit(tmp_path: Path, mode: str) -> None:
    fake_docker = tmp_path / "docker"
    fake_docker.write_text(
        '#!/bin/sh\n'
        'if [ "$1" = inspect ]; then printf "true\\n"; exit 0; fi\n'
        'if [ "$1" = exec ]; then shift 2; "$@"; exit $?; fi\n'
        'exit 1\n', encoding="utf-8"
    )
    fake_docker.chmod(0o755)
    fake_mysqld = tmp_path / "mysqld"
    fake_mysqld.write_text('#!/bin/sh\nprintf "ARG=%s\\n" "$@"\n', encoding="utf-8")
    fake_mysqld.chmod(0o755)
    fake_mysql = tmp_path / "mysql"
    fake_mysql.write_text(
        '#!/bin/sh\nprintf "%s %s %s %s %s %s\\n" "$TEST_EFFECTIVE_LIMIT" '
        '"$TEST_EFFECTIVE_CONNECTIONS" "$TEST_EFFECTIVE_OPEN_FILES" '
        '"$TEST_EFFECTIVE_BUFFER_POOL" "$TEST_EFFECTIVE_IO_CAPACITY" '
        '"$TEST_EFFECTIVE_FLUSH_METHOD"\n',
        encoding="utf-8",
    )
    fake_mysql.chmod(0o755)
    fake_mysqladmin = tmp_path / "mysqladmin"
    fake_mysqladmin.write_text("#!/bin/sh\nexit 0\n", encoding="utf-8")
    fake_mysqladmin.chmod(0o755)
    environment = os.environ | {
        "PATH": f"{tmp_path}:{os.environ['PATH']}",
        "TEST_SCRIPT": str(COMMON),
        "TEST_MYSQLD": str(fake_mysqld),
        "TEST_MYSQL": str(fake_mysql),
        "TEST_MYSQLADMIN": str(fake_mysqladmin),
        "TEST_MODE": mode,
        "TEST_EFFECTIVE_LIMIT": "1048576",
        "TEST_EFFECTIVE_CONNECTIONS": "2048",
        "TEST_EFFECTIVE_OPEN_FILES": "65535",
        "TEST_EFFECTIVE_BUFFER_POOL": "8589934592",
        "TEST_EFFECTIVE_IO_CAPACITY": "20000",
        "TEST_EFFECTIVE_FLUSH_METHOD": "O_DIRECT",
        "TEST_ROOT": str(tmp_path),
        "TEST_CONFIG": str(tmp_path / "my.cnf"),
    }
    command = (
        'source "$TEST_SCRIPT"; MYSQLD_BIN="$TEST_MYSQLD"; MYSQL_BIN="$TEST_MYSQL"; '
        'MYSQLADMIN_BIN="$TEST_MYSQLADMIN"; MYSQL_BASE_DIR="$TEST_ROOT"; '
        'printf "[mysqld]\\n" > "$TEST_CONFIG"; '
        'MYSQL_CONFIG_FILE="$TEST_CONFIG"; '
        'DATADIR="$TEST_ROOT/data"; MYSQL_TMP_DIR="$TEST_ROOT/tmp"; '
        'SOCKET_PATH="$TEST_ROOT/mysql.sock"; PID_FILE="$TEST_ROOT/mysql.pid"; '
        'ERR_LOG="$TEST_ROOT/mysql.err"; MYSQL_HOST=127.0.0.1; MYSQL_PORT=3307; '
        'MYSQL_DB_USER=root; MYSQL_PASSWORD=test-password; '
        'MYSQL_CONTAINER_NAME=test-mysql; '
        'launch_mysql_server "$TEST_MODE"'
    )
    completed = subprocess.run(
        ["bash", "-c", command], env=environment, capture_output=True, text=True
    )
    assert completed.returncode == 0, completed.stderr
    assert "ARG=--defaults-file=" in completed.stdout
    assert "ARG=--max-prepared-stmt-count=1048576" in completed.stdout
    assert "mysqld is ready" in completed.stdout
    assert "verified MySQL limits: max_connections=2048, open_files_limit=65535" in completed.stdout

    environment["TEST_EFFECTIVE_LIMIT"] = "16382"
    completed = subprocess.run(
        ["bash", "-c", command], env=environment, capture_output=True, text=True
    )
    assert completed.returncode != 0
    assert "max_prepared_stmt_count is 16382, expected 1048576" in completed.stdout

    environment["TEST_EFFECTIVE_LIMIT"] = "1048576"
    environment["TEST_EFFECTIVE_CONNECTIONS"] = "214"
    environment["TEST_EFFECTIVE_OPEN_FILES"] = "1024"
    completed = subprocess.run(
        ["bash", "-c", command], env=environment, capture_output=True, text=True,
    )
    assert completed.returncode != 0
    assert "max_connections is 214, expected at least 2048" in completed.stdout
