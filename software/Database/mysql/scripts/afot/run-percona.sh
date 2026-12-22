#!/usr/bin/env bash
# ==============================================================================
# A-FOT run_script for the mysql optimized variant.
# ==============================================================================
# A-FOT starts this script to observe the real target process.  It replays the
# same Sysbench OLTP workload family the benchmark measures, from a private
# baseline snapshot of 20 tables x 1,000,000 rows, against the mysqld that the
# build_script just installed.  `--prepare` builds that baseline once, before
# A-FOT starts, so the sampled windows contain benchmark traffic only.
#
# The server keeps the benchmark server options of the measurement stage
# (innodb_flush_log_at_trx_commit=1, native AIO, binlog) and is pinned to the
# same eight CPUs the measurement container receives, so the profiles describe
# the measured configuration rather than a different one.
set -euo pipefail

source "${AFOT_ENV_FILE:-$(dirname "${BASH_SOURCE[0]}")/afot-env.sh}"

: "${MYSQL_INSTALL_PATH:?}" "${AFOT_PROFILING_ROOT:?}" "${AFOT_DATASET_DIR:?}"

# The Sysbench client is built once against the bootstrap server, whose tree is
# deleted afterwards; point the loader at whichever server this run measures.
export LD_LIBRARY_PATH="${MYSQL_INSTALL_PATH}/lib${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"

mode="${1:-benchmark}"
profile_root="${AFOT_PROFILING_ROOT}"
data_dir="${profile_root}/data"
log_dir="${profile_root}/log"
run_dir="${profile_root}/run"
tmp_dir="${profile_root}/tmp"
error_log="${log_dir}/mysqld.err"
pid_file="${run_dir}/mysqld.pid"
socket_path="${run_dir}/mysqld.sock"
mysqld_original="${MYSQL_INSTALL_PATH}/bin/mysqld"
mysqld_bin="${MYSQL_INSTALL_PATH}/bin/${MYSQL_AFOT_PROCESS_NAME:?}"
mysql_bin="${MYSQL_INSTALL_PATH}/bin/mysql"
mysqladmin_bin="${MYSQL_INSTALL_PATH}/bin/mysqladmin"

sysbench_bin="${SYSBENCH_BIN:?}"
sysbench_lua_dir="${SYSBENCH_LUA_DIR:?}"
sysbench_tables="${SYSBENCH_TABLES:-20}"
sysbench_table_size="${SYSBENCH_TABLE_SIZE:-1000000}"
ready_timeout="${MYSQL_READY_TIMEOUT:-300}"

log_info() { printf '[a-fot-run] %s\n' "$*"; }
log_error() { printf '[a-fot-run] ERROR: %s\n' "$*" >&2; }

mysql_server_error_summary() {
    [[ -f "${error_log}" ]] || return 0
    printf '[a-fot-run] last lines of %s\n' "${error_log}" >&2
    tail -n 40 "${error_log}" >&2 || true
}

fail() {
    log_error "$1"
    mysql_server_error_summary
    exit 1
}

prepare_process_binary() {
    [[ -x "${mysqld_original}" ]] || fail "mysqld binary is missing: ${mysqld_original}"
    if [[ "${mysqld_original}" == "${mysqld_bin}" ]]; then
        return
    fi
    if ! ln -f -- "${mysqld_original}" "${mysqld_bin}" 2>/dev/null; then
        cp -f -- "${mysqld_original}" "${mysqld_bin}" || fail "cannot prepare ${mysqld_bin}"
        chmod 0755 "${mysqld_bin}" || fail "cannot make ${mysqld_bin} executable"
    fi
}

mysqld_pids() {
    # The pid file is removed early during a clean shutdown, so also look for
    # the process by the data directory it was started with.
    local pids=""
    if [[ -s "${pid_file}" ]] && kill -0 "$(cat "${pid_file}")" 2>/dev/null; then
        pids="$(cat "${pid_file}")"
    fi
    pids="${pids} $(pgrep -f -- "--datadir=${data_dir}" 2>/dev/null || true)"
    printf '%s\n' "${pids}"
}

server_is_running() {
    local -a pids
    read -r -a pids <<< "$(mysqld_pids)"
    (( ${#pids[@]} > 0 ))
}

wait_for_server() {
    local waited=0
    while true; do
        if timeout 20 "${mysqladmin_bin}" --protocol=socket --socket="${socket_path}" \
            -u root --password="${MYSQL_PASSWORD:-}" ping >/dev/null 2>&1; then
            log_info "mysqld answers mysqladmin ping"
            return 0
        fi
        if ! server_is_running; then
            fail "mysqld exited before becoming ready"
        fi
        sleep 1
        waited=$((waited + 1))
        if (( waited % 15 == 0 )); then
            log_info "waiting for mysqld to become ready (${waited}s)"
        fi
        if (( waited >= ready_timeout )); then
            fail "mysqld did not become ready within ${ready_timeout}s"
        fi
    done
}

stop_server() {
    local waited=0
    if server_is_running; then
        log_info "stopping mysqld"
        timeout 60 "${mysqladmin_bin}" --protocol=socket --socket="${socket_path}" \
            -u root --password="${MYSQL_PASSWORD:-}" shutdown >/dev/null 2>&1 || true
        while server_is_running; do
            sleep 1
            waited=$((waited + 1))
            if (( waited >= 120 )); then
                local pid
                log_error "mysqld did not stop within 120s; sending SIGKILL"
                for pid in $(mysqld_pids); do
                    kill -9 "${pid}" 2>/dev/null || true
                done
                break
            fi
        done
    fi
    rm -f -- "${pid_file}"
    return 0
}

cleanup() {
    local status=$?
    stop_server
    return "${status}"
}
trap cleanup EXIT

start_server() {
    local flush_log_at_trx_commit="$1"
    local log_bin="$2"
    local -a options=(
        "--defaults-file=${MYSQL_CONFIG_FILE:?my.cnf path is required}"
        --daemonize
        "--basedir=${MYSQL_INSTALL_PATH}"
        "--datadir=${data_dir}"
        "--tmpdir=${tmp_dir}"
        "--socket=${socket_path}"
        "--pid-file=${pid_file}"
        "--port=${MYSQL_PORT:?}"
        "--bind-address=${MYSQL_HOST:-127.0.0.1}"
        --max-connections=2048
        --max-prepared-stmt-count=1048576
        "--log-error=${error_log}"
        "--innodb-flush-log-at-trx-commit=${flush_log_at_trx_commit}"
        --innodb-use-native-aio=ON
    )
    if [[ "${log_bin}" == enabled ]]; then
        options+=("--log-bin=${data_dir}/mysql-bin")
    else
        options+=(--skip-log-bin)
    fi
    log_info "starting ${mysqld_bin} on port ${MYSQL_PORT} (taskset ${MEASURE_CPUS:?})"
    taskset -c "${MEASURE_CPUS}" "${mysqld_bin}" "${options[@]}" || {
        fail "mysqld failed to start"
    }
    wait_for_server
}

configure_account() {
    timeout 300 "${mysql_bin}" --protocol=socket --socket="${socket_path}" -u root <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_PASSWORD}';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
ALTER USER 'root'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
CREATE DATABASE IF NOT EXISTS sbtest;
FLUSH PRIVILEGES;
SQL
}

run_case() {
    local workload="$1" seconds="$2" threads="$3"
    local action=run
    local workload_script="${sysbench_lua_dir}/oltp_${workload}.lua"
    local -a options=(
        "${sysbench_bin}" --db-driver=mysql
        "--mysql-host=${MYSQL_HOST:-127.0.0.1}" "--mysql-port=${MYSQL_PORT}"
        --mysql-user=root "--mysql-password=${MYSQL_PASSWORD}"
        --mysql-db=sbtest
        "--table_size=${sysbench_table_size}" "--tables=${sysbench_tables}"
        "--threads=${threads}" --report-interval=10
    )
    if [[ "${seconds}" -gt 0 ]]; then
        options+=("--time=${seconds}")
    else
        action=prepare
    fi
    log_info "sysbench oltp_${workload} ${action} threads=${threads} time=${seconds}s"
    taskset -c "${SYSBENCH_CPUS:?}" env LUA_PATH="${sysbench_lua_dir}/?.lua;;" \
        "${options[@]}" "${workload_script}" "${action}"
}

prepare_baseline() {
    local table_count
    if [[ -d "${AFOT_DATASET_DIR}" ]]; then
        fail "baseline dataset already exists: ${AFOT_DATASET_DIR}"
    fi
    mkdir -p "${log_dir}" "${run_dir}" "${tmp_dir}"
    rm -rf -- "${data_dir}" "${error_log}" "${pid_file}"
    mkdir -p "${data_dir}"

    log_info "initializing the profiling data directory"
    "${mysqld_bin}" "--defaults-file=${MYSQL_CONFIG_FILE:?my.cnf path is required}" --initialize-insecure \
        "--basedir=${MYSQL_INSTALL_PATH}" \
        "--datadir=${data_dir}" \
        "--log-error=${error_log}" || fail "mysqld --initialize-insecure failed"

    start_server 0 disabled
    configure_account || fail "failed to configure the profiling account"
    log_info "preparing ${sysbench_tables} tables x ${sysbench_table_size} rows"
    run_case read_write 0 96 prepare || fail "sysbench prepare failed"

    table_count="$(timeout 300 "${mysql_bin}" --protocol=socket --socket="${socket_path}" \
        -u root "--password=${MYSQL_PASSWORD}" -N \
        -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='sbtest'")" ||
        fail "cannot count the prepared Sysbench tables"
    if [[ "${table_count}" != "${sysbench_tables}" ]]; then
        fail "prepared ${table_count} of ${sysbench_tables} Sysbench tables"
    fi
    stop_server
    log_info "snapshotting the prepared dataset to ${AFOT_DATASET_DIR}"
    cp -a --reflink=never "${data_dir}" "${AFOT_DATASET_DIR}" ||
        fail "cannot snapshot the profiling dataset"
    rm -rf -- "${data_dir}"
    log_info "profiling dataset is ready: ${sysbench_tables} tables x ${sysbench_table_size} rows"
}

run_benchmark() {
    if [[ ! -d "${AFOT_DATASET_DIR}" ]]; then
        fail "baseline dataset is missing; run '$0 --prepare' before A-FOT samples"
    fi
    mkdir -p "${log_dir}" "${run_dir}" "${tmp_dir}"
    rm -rf -- "${data_dir}" "${error_log}" "${pid_file}"
    log_info "restoring the profiling dataset into ${data_dir}"
    cp -a --reflink=never "${AFOT_DATASET_DIR}" "${data_dir}" ||
        fail "cannot restore the profiling dataset"

    start_server 1 enabled
    run_case read_only "${SYSBENCH_TIME_READ_ONLY_1:-300}" "${SYSBENCH_THREADS_READ_ONLY_1:-64}"
    run_case read_only "${SYSBENCH_TIME_READ_ONLY_2:-180}" "${SYSBENCH_THREADS_READ_ONLY_2:-64}"
    run_case read_write "${SYSBENCH_TIME_READ_WRITE:-180}" "${SYSBENCH_THREADS_READ_WRITE:-256}"
    run_case write_only "${SYSBENCH_TIME_WRITE_ONLY:-180}" "${SYSBENCH_THREADS_WRITE_ONLY:-512}"
}

prepare_process_binary

case "${mode}" in
    --prepare)
        prepare_baseline
        ;;
    benchmark)
        run_benchmark
        ;;
    *)
        log_error "unsupported mode: ${mode}"
        exit 10
        ;;
esac
