#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

prepare_pgbench_data() {
    local raw_output="${RESULTS_DIR}/pgbench_raw.log"
    log_message "preparing pgbench data scale=${PG_SCALE} inside the private container"
    postgresql_client_exec "${PGBENCH_CONTAINER_BIN}" \
        -i -s "${PG_SCALE}" \
        -h "${PG_HOST}" -p "${PG_PORT}" -U "${PG_SUPERUSER}" \
        "${PG_DATABASE}" >> "${raw_output}" 2>&1 || {
        log_message 'ERROR: container pgbench --initialize failed'
        return 50
    }
    server_exec "${PSQL_BIN}" -h "${PG_HOST}" -p "${PG_PORT}" -U "${PG_SUPERUSER}" -d "${PG_DATABASE}" \
        -v ON_ERROR_STOP=1 -c 'VACUUM (ANALYZE)' >> "${raw_output}" 2>&1 || {
        log_message 'ERROR: VACUUM ANALYZE after pgbench initialization failed'
        return 50
    }
}

validate_prepared_pgbench_data() {
    local accounts branches tellers expected_accounts expected_branches expected_tellers
    expected_accounts="$((PG_SCALE * 100000))"
    expected_branches="${PG_SCALE}"
    expected_tellers="$((PG_SCALE * 10))"
    accounts="$(server_exec "${PSQL_BIN}" -h "${PG_HOST}" -p "${PG_PORT}" -U "${PG_SUPERUSER}" \
        -d "${PG_DATABASE}" -At -c 'SELECT count(*) FROM pgbench_accounts')" || {
        log_message 'ERROR: failed to count pgbench_accounts'
        return 50
    }
    branches="$(server_exec "${PSQL_BIN}" -h "${PG_HOST}" -p "${PG_PORT}" -U "${PG_SUPERUSER}" \
        -d "${PG_DATABASE}" -At -c 'SELECT count(*) FROM pgbench_branches')" || {
        log_message 'ERROR: failed to count pgbench_branches'
        return 50
    }
    tellers="$(server_exec "${PSQL_BIN}" -h "${PG_HOST}" -p "${PG_PORT}" -U "${PG_SUPERUSER}" \
        -d "${PG_DATABASE}" -At -c 'SELECT count(*) FROM pgbench_tellers')" || {
        log_message 'ERROR: failed to count pgbench_tellers'
        return 50
    }
    if [[ "${accounts}" != "${expected_accounts}" || "${branches}" != "${expected_branches}" || \
          "${tellers}" != "${expected_tellers}" ]]; then
        log_message "ERROR: prepared pgbench data is incomplete (accounts=${accounts}/${expected_accounts}, branches=${branches}/${expected_branches}, tellers=${tellers}/${expected_tellers})"
        return 50
    fi
    log_message "verified prepared pgbench data: ${accounts} accounts, ${branches} branches, ${tellers} tellers"
}

restore_pgbench_snapshot() {
    shutdown_postgresql_server || return 50
    rm -rf -- "${PGDATA}"
    cp -a --reflink=never "${PG_SNAPSHOT_DIR}" "${PGDATA}" || {
        log_message 'ERROR: cannot restore the prepared PostgreSQL data snapshot'
        return 50
    }
    chown -R "${PG_SERVER_UID}:${PG_SERVER_GID}" "${PGDATA}" || return 50
    launch_postgresql_server benchmark || return 50
}

run_postgresql_benchmarks() {
    local scenario workload clients snapshot_bytes available_bytes
    local raw_output="${RESULTS_DIR}/pgbench_raw.log"
    local runs_dir="${RESULTS_DIR}/pgbench-runs"

    initialize_runtime || return $?
    if (( PG_INSTANCE_COUNT != 1 )); then
        log_message 'ERROR: multi-instance pgbench testing is not enabled'
        return 50
    fi
    check_postgresql_container || return 50
    prepare_server_identity || return 40
    require_host_pgbench_tools || return $?
    if ! server_exec "${PG_ISREADY_BIN}" -h "${PG_HOST}" -p "${PG_PORT}" -q >/dev/null 2>&1; then
        log_message "ERROR: PostgreSQL is not reachable on ${PG_HOST}:${PG_PORT}"
        return 50
    fi
    if ! bash "${SCRIPT_DIR}/scripts/prepare_pgbench.sh" \
        "${PG_CLIENT_SOURCE_DIR}" "${PG_CLIENT_PREFIX}" \
        "${PERF_WORK_DIR}/${PG_SOURCE_ARCHIVE}"; then
        log_message 'ERROR: failed to build the pinned pgbench client on host'
        return 50
    fi
    mkdir -p "${runs_dir}"
    : > "${raw_output}"

    prepare_pgbench_data || return 50
    validate_prepared_pgbench_data || return 50

    if [[ -e "${PG_SNAPSHOT_DIR}" ]]; then
        log_message "ERROR: data snapshot already exists: ${PG_SNAPSHOT_DIR}"
        return 50
    fi
    shutdown_postgresql_server || return 50
    snapshot_bytes="$(du -sb "${PGDATA}" | awk '{print $1}')"
    available_bytes="$(df -B1 --output=avail "${PERF_WORK_DIR}" | tail -n 1 | tr -d ' ')"
    if (( available_bytes < snapshot_bytes + 5368709120 )); then
        log_message 'ERROR: insufficient disk space for the private PostgreSQL data snapshot'
        return 50
    fi
    log_message "copying prepared data to ${PG_SNAPSHOT_DIR} (${snapshot_bytes} bytes)"
    cp -a --reflink=never "${PGDATA}" "${PG_SNAPSHOT_DIR}" || return 50
    launch_postgresql_server benchmark || return 50
    server_exec "${PSQL_BIN}" -h "${PG_HOST}" -p "${PG_PORT}" -U "${PG_SUPERUSER}" -d "${PG_DATABASE}" \
        -At -c "SELECT current_setting('max_connections'), current_setting('shared_buffers'), current_setting('work_mem'), current_setting('effective_cache_size'), current_setting('fsync'), current_setting('synchronous_commit'), current_setting('wal_level')" \
        | tee -a "${raw_output}" "${RESULTS_DIR}/postgresql-benchmark-config.log" || return 50

    for scenario in read_only read_write write_only; do
        workload="$(pgbench_workload "${scenario}")" || return 50
        case "${scenario}" in
            read_only)
                sleep 10
                ;;
            read_write|write_only)
                log_message "restoring the prepared data snapshot before ${scenario}"
                restore_pgbench_snapshot || return 50
                sleep 10
                ;;
        esac
        log_message "warming up ${scenario} (pgbench -b ${workload}): ${PG_WARMUP_CLIENTS} clients for ${PG_WARMUP_SECONDS} seconds"
        run_pgbench_host "${workload}" "${PG_WARMUP_CLIENTS}" "${PG_WARMUP_SECONDS}" "warmup-${scenario}" || return 50
        for clients in "${PG_CLIENTS[@]}"; do
            log_message "testing ${scenario} (pgbench -b ${workload}): ${clients} clients, ${PG_MEASURE_SECONDS} seconds"
            run_pgbench_host "${workload}" "${clients}" "${PG_MEASURE_SECONDS}" "run-${scenario}-clients${clients}" || return 50
        done
    done
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT
    python3 "${SCRIPT_DIR}/scripts/results/collect_pgbench.py" \
        "${runs_dir}" "${RESULTS_DIR}/results.json" || return 50
    log_message 'single-instance PostgreSQL pgbench suite completed'
}
