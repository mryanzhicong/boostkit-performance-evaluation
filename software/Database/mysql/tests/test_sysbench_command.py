"""Keep the private Sysbench binary paired with its own Lua workloads."""

import hashlib
import json
import os
import subprocess
from pathlib import Path

import pytest

CASE_DIR = Path(__file__).resolve().parents[1]
COMMON = CASE_DIR / "scripts" / "common.sh"
TEST_SH = CASE_DIR / "scripts" / "stages" / "test.sh"
START_SH = CASE_DIR / "scripts" / "stages" / "start.sh"
STOP_SH = CASE_DIR / "scripts" / "stages" / "stop.sh"


def _write_fake_taskset(directory: Path, calls: Path) -> None:
    fake_taskset = directory / "taskset"
    fake_taskset.write_text(
        '#!/bin/sh\nprintf "%s\\n" "$*" >> "$TASKSET_CALLS"\nshift 2\nexec "$@"\n',
        encoding="utf-8",
    )
    fake_taskset.chmod(0o755)
    assert calls


def test_run_sysbench_uses_private_lua_workload(tmp_path: Path) -> None:
    fake_sysbench = tmp_path / "sysbench"
    fake_sysbench.write_text(
        '#!/bin/sh\nprintf "LUA_PATH=%s\\n" "$LUA_PATH"\n'
        'printf "ARG=%s\\n" "$@"\n',
        encoding="utf-8",
    )
    fake_sysbench.chmod(0o755)
    taskset_calls = tmp_path / "taskset-calls.log"
    _write_fake_taskset(tmp_path, taskset_calls)
    lua_directory = tmp_path / "src" / "lua"
    results = tmp_path / "results"
    environment = os.environ | {
        "PATH": f"{tmp_path}:{os.environ['PATH']}",
        "TASKSET_CALLS": str(taskset_calls),
        "TEST_SCRIPT": str(COMMON),
        "TEST_BIN": str(fake_sysbench),
        "TEST_LUA_DIR": str(lua_directory),
        "TEST_RESULTS_DIR": str(results),
        "TEST_SYSBENCH_CPUSET": "296-303",
    }
    completed = subprocess.run(
        [
            "bash", "-c",
            'source "$TEST_SCRIPT"; SYSBENCH_BIN="$TEST_BIN"; '
            'SYSBENCH_LUA_DIR="$TEST_LUA_DIR"; RESULTS_DIR="$TEST_RESULTS_DIR"; '
            'SYSBENCH_CPUSET="$TEST_SYSBENCH_CPUSET"; '
            'mkdir -p "$RESULTS_DIR/sysbench-runs"; '
            'run_sysbench read_write 2 0 prepare',
        ],
        env=environment,
        capture_output=True,
        text=True,
        check=True,
    )
    assert taskset_calls.read_text(encoding="utf-8").startswith("-c 296-303 ")
    assert f"LUA_PATH={lua_directory}/?.lua;;" in completed.stdout
    assert f"ARG={lua_directory}/oltp_read_write.lua" in completed.stdout
    assert "ARG=prepare" in completed.stdout
    assert "ARG=--table_size=10000000" in completed.stdout
    assert "ARG=--tables=64" in completed.stdout
    assert "cpus=296-303" in completed.stdout


def test_run_sysbench_rejects_fatal_worker_error_even_when_exit_is_zero(tmp_path: Path) -> None:
    fake_sysbench = tmp_path / "sysbench"
    fake_sysbench.write_text('#!/bin/sh\nprintf "FATAL: error 1040: Too many connections\\n"\n', encoding="utf-8")
    fake_sysbench.chmod(0o755)
    _write_fake_taskset(tmp_path, tmp_path / "taskset-calls.log")
    completed = subprocess.run(
        ["bash", "-c", f'source "{COMMON}"; SYSBENCH_BIN="{fake_sysbench}"; '
         f'SYSBENCH_LUA_DIR="{tmp_path}"; RESULTS_DIR="{tmp_path}"; '
         'SYSBENCH_CPUSET=296-303; '
         'mkdir -p "$RESULTS_DIR/sysbench-runs"; run_sysbench read_write 256 0 prepare'],
        env=os.environ | {"PATH": f"{tmp_path}:{os.environ['PATH']}"},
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
    environment = os.environ | {
        "PERF_WORK_DIR": str(tmp_path),
        "PERF_RUN_ID": "unit-test",
        "RESULTS_DIR": str(tmp_path / "results"),
        "EXPECTED_ARCH": os.uname().machine,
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
        ["bash", "-c", f'source "{COMMON}"; select_mysql_cpu_plan() {{ printf "288-295 296-303 3 0 0\\n"; }}; initialize_runtime; require_mysql_container'],
        env=environment, capture_output=True, text=True, check=False,
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    calls = (tmp_path / "docker-calls.log").read_text(encoding="utf-8")
    assert "--cpus=8" in calls
    assert "--memory=32g" in calls
    assert "--ulimit nofile=65535:65535" in calls
    assert "--cpuset-cpus=288-295" in calls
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
def test_mysql_launch_applies_container_tuning_and_verifies_it(
    tmp_path: Path, mode: str,
) -> None:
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
    fake_mysql.write_text('#!/bin/sh\nprintf "%b\\n" "$TEST_CONFIG"\n', encoding="utf-8")
    fake_mysql.chmod(0o755)
    fake_mysqladmin = tmp_path / "mysqladmin"
    fake_mysqladmin.write_text("#!/bin/sh\nexit 0\n", encoding="utf-8")
    fake_mysqladmin.chmod(0o755)

    log_bin, flush_at_commit, native_aio = (
        ("0", "0", "0") if mode == "prepare" else ("1", "1", "1")
    )
    config = "\t".join([
        "1048576", "2000", "65535", "21474836480", "8", "4294967296", "O_DIRECT",
        "10000", "20000", "8", "30000", "10000", "0", "DISABLED",
        "STRICT_TRANS_TABLES,STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION,NO_AUTO_VALUE_ON_ZERO",
        log_bin, flush_at_commit, native_aio,
    ])
    environment = os.environ | {
        "PATH": f"{tmp_path}:{os.environ['PATH']}",
        "TEST_SCRIPT": str(COMMON),
        "TEST_MYSQLD": str(fake_mysqld),
        "TEST_MYSQL": str(fake_mysql),
        "TEST_MYSQLADMIN": str(fake_mysqladmin),
        "TEST_MODE": mode,
        "TEST_CONFIG": config,
        "TEST_ROOT": str(tmp_path),
    }
    command = (
        'source "$TEST_SCRIPT"; MYSQLD_BIN="$TEST_MYSQLD"; MYSQL_BIN="$TEST_MYSQL"; '
        'MYSQLADMIN_BIN="$TEST_MYSQLADMIN"; MYSQL_BASE_DIR="$TEST_ROOT"; '
        'DATADIR="$TEST_ROOT/data"; MYSQL_TMP_DIR="$TEST_ROOT/tmp"; '
        'SOCKET_PATH="$TEST_ROOT/mysql.sock"; PID_FILE="$TEST_ROOT/mysql.pid"; '
        'ERR_LOG="$TEST_ROOT/mysql.err"; MYSQL_HOST=127.0.0.1; MYSQL_PORT=3307; '
        'MYSQL_DB_USER=root; MYSQL_PASSWORD=test-password; '
        'MYSQL_CONTAINER_NAME=test-mysql; '
        'launch_mysql_server "$TEST_MODE"'
    )

    def launch(env: dict[str, str]) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            ["bash", "-c", command], env=env, capture_output=True, text=True
        )

    completed = launch(environment)
    assert completed.returncode == 0, completed.stdout + completed.stderr
    for expected in (
        "ARG=--max-connections=2000",
        "ARG=--back-log=4000",
        "ARG=--max-prepared-stmt-count=1048576",
        "ARG=--performance-schema=OFF",
        "ARG=--ssl=0",
        "ARG=--innodb-buffer-pool-size=20G",
        "ARG=--innodb-buffer-pool-instances=8",
        "ARG=--innodb-redo-log-capacity=4G",
        "ARG=--innodb-log-buffer-size=256M",
        "ARG=--innodb-flush-method=O_DIRECT",
        "ARG=--innodb-io-capacity=10000",
        "ARG=--innodb-io-capacity-max=20000",
        "ARG=--innodb-page-cleaners=8",
        "ARG=--table-open-cache=30000",
        "ARG=--table-open-cache-instances=16",
        "ARG=--sql-mode=STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION,NO_AUTO_VALUE_ON_ZERO,STRICT_ALL_TABLES",
    ):
        assert expected in completed.stdout
    if mode == "prepare":
        assert "ARG=--skip-log-bin" in completed.stdout
        assert "ARG=--innodb-flush-log-at-trx-commit=0" in completed.stdout
        assert "ARG=--innodb-use-native-aio=OFF" in completed.stdout
    else:
        assert "ARG=--innodb-flush-log-at-trx-commit=1" in completed.stdout
        assert "ARG=--innodb-use-native-aio=ON" in completed.stdout
    assert "mysqld is ready" in completed.stdout
    assert "verified MySQL limits: max_connections=2000, open_files_limit=65535" in completed.stdout
    assert "verified tuned MySQL configuration" in completed.stdout

    environment["TEST_CONFIG"] = config.replace("1048576", "16382", 1)
    completed = launch(environment)
    assert completed.returncode != 0
    assert "max_prepared_stmt_count is 16382, expected 1048576" in completed.stdout

    environment["TEST_CONFIG"] = config.replace("21474836480", "2147483648", 1)
    completed = launch(environment)
    assert completed.returncode != 0
    assert "innodb_buffer_pool_size is 2147483648, expected 21474836480" in completed.stdout

    environment["TEST_CONFIG"] = config.replace("\t2000\t", "\t214\t", 1)
    completed = launch(environment)
    assert completed.returncode != 0
    assert "max_connections is 214, expected at least 2000" in completed.stdout


def test_cpu_plan_is_shared_between_start_and_test_stages(tmp_path: Path) -> None:
    plan_file = tmp_path / "cpu-plan.json"
    plan_file.write_text(
        json.dumps({
            "mysqld_cpus": "288-295",
            "sysbench_cpus": "296-303",
            "numa_node": 3,
            "sysbench_shares_mysqld": False,
            "sysbench_shortfall": False,
        }),
        encoding="utf-8",
    )
    completed = subprocess.run(
        ["bash", "-c",
         f'source "{COMMON}"; MYSQL_CPUSET_FILE="{plan_file}"; '
         'resolve_cpu_plan; printf "%s|%s|%s|%s|%s\n" "$MYSQL_CPUSET" '
         '"$SYSBENCH_CPUSET" "$MYSQL_NUMA_NODE" "$MYSQL_SYSBENCH_SHARES_MYSQL" '
         '"$MYSQL_SYSBENCH_SHORTFALL"'],
        capture_output=True, text=True, check=False,
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    assert completed.stdout.splitlines()[-1] == "288-295|296-303|3|0|0"
    assert "CPU plan: mysqld=288-295, sysbench=296-303, NUMA node 3" in completed.stdout


def test_container_cpuset_must_match_the_task_plan(tmp_path: Path) -> None:
    fake_docker = tmp_path / "docker"
    fake_docker.write_text(
        '#!/bin/sh\nprintf "288-383\\n"\n', encoding="utf-8"
    )
    fake_docker.chmod(0o755)
    completed = subprocess.run(
        ["bash", "-c",
         f'source "{COMMON}"; MYSQL_CONTAINER_NAME=test-mysql; '
         'MYSQL_CPUSET=288-295; verify_mysql_container_cpuset'],
        env=os.environ | {"PATH": f"{tmp_path}:{os.environ['PATH']}"},
        capture_output=True, text=True, check=False,
    )
    assert completed.returncode == 40
    assert "container CPUs 288-383 differ from the task CPU plan 288-295" in completed.stdout


def test_cpu_sets_match_accepts_ranges_and_comma_lists(tmp_path: Path) -> None:
    script = f'source "{COMMON}"; cpu_sets_match "$1" "$2"'
    assert subprocess.run(["bash", "-c", script, "bash", "288,289,290", "288-290"],
                          capture_output=True).returncode == 0
    assert subprocess.run(["bash", "-c", script, "bash", "288-290", "288-291"],
                          capture_output=True).returncode == 1


def test_benchmark_accounts_use_native_password_for_unencrypted_tcp(tmp_path: Path) -> None:
    """ssl=0 forbids caching_sha2_password, so the accounts must be native."""
    captured = tmp_path / "account.sql"
    fake_mysql = tmp_path / "mysql"
    fake_mysql.write_text(
        f'#!/bin/sh\ncat > "{captured}"\n', encoding="utf-8"
    )
    fake_mysql.chmod(0o755)
    completed = subprocess.run(
        ["bash", "-c",
         f'source "{COMMON}"; MYSQL_BIN="{fake_mysql}"; SOCKET_PATH=/tmp/x.sock; '
         'MYSQL_PASSWORD=test-password; MYSQL_DB_USER=root; '
         'configure_benchmark_account'],
        capture_output=True, text=True, check=False,
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    sql = captured.read_text(encoding="utf-8")
    assert sql.count("IDENTIFIED WITH mysql_native_password") == 3
    assert "IDENTIFIED BY" not in sql
