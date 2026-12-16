#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

validate_prepared_sysbench_tables() {
    local table_count
    table_count="$(MYSQL_PWD="${MYSQL_PASSWORD}" timeout 600 "${MYSQL_BIN}" \
        "-h${MYSQL_HOST}" "-P${MYSQL_PORT}" "-u${MYSQL_DB_USER}" -N \
        -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='sbtest' AND table_name REGEXP '^sbtest([1-9]|[1-5][0-9]|6[0-4])$'")" || {
        log_message "ERROR: failed to inspect prepared Sysbench tables"
        return 50
    }
    if [[ "${table_count}" != 64 ]]; then
        log_message "ERROR: prepared Sysbench data has ${table_count} of 64 required tables; refusing to snapshot"
        return 50
    fi
    log_message "verified all 64 prepared Sysbench tables"
}

run_mysql_benchmarks() {
    local scenario threads snapshot_bytes
    local -a threads_for_scenario
    local raw_output="${RESULTS_DIR}/sysbench_raw.log"
    local runs_dir="${RESULTS_DIR}/sysbench-runs"

    initialize_runtime || return $?
    if (( MYSQL_INSTANCE_COUNT != 1 )); then
        log_message "ERROR: multi-instance Sysbench testing is not enabled"
        return 50
    fi
    mysql_verify_installed_artifact || return $?
    check_mysql_container || return 50
    require_mysql_tools || return $?
    if ! MYSQL_PWD="${MYSQL_PASSWORD}" timeout 300 "${MYSQL_BIN}" \
        "-h${MYSQL_HOST}" "-P${MYSQL_PORT}" "-u${MYSQL_DB_USER}" -N -e 'SELECT 1' \
        >/dev/null 2>&1; then
        log_message "ERROR: MySQL is not reachable on ${MYSQL_HOST}:${MYSQL_PORT}"
        return 50
    fi
    if ! bash "${SCRIPT_DIR}/scripts/prepare_sysbench.sh" \
        "${PERF_WORK_DIR}/sysbench-tools" "${MYSQL_BASE_DIR}/bin/mysql_config"; then
        log_message "ERROR: failed to build pinned Sysbench client"
        return 50
    fi
    mkdir -p "${runs_dir}"
    : > "${raw_output}"
    MYSQL_SYSBENCH_CPUS="$(select_sysbench_cpu_set)" || {
        log_message "ERROR: cannot select a Sysbench CPU set outside the server CPUs"
        return 50
    }
    export MYSQL_SYSBENCH_CPUS
    local server_cpus
    server_cpus="$(docker inspect --format '{{.HostConfig.CpusetCpus}}' "${MYSQL_CONTAINER_NAME}" 2>/dev/null || true)"
    log_message "CPU pinning: server=${server_cpus:-unavailable} sysbench=${MYSQL_SYSBENCH_CPUS}"
    printf '# cpu pinning: server=%s sysbench=%s\n' "${server_cpus:-unavailable}" "${MYSQL_SYSBENCH_CPUS}" \
        | tee -a "${raw_output}" "${RESULTS_DIR}/mysql-benchmark-config.log"

    MYSQL_PWD="${MYSQL_PASSWORD}" timeout 300 "${MYSQL_BIN}" \
        "-h${MYSQL_HOST}" "-P${MYSQL_PORT}" "-u${MYSQL_DB_USER}" \
        -e 'CREATE DATABASE IF NOT EXISTS sbtest' || return 50
    log_message 'preparing 64 Sysbench tables with 10,000,000 rows each (256 threads)'
    run_sysbench read_write 256 0 prepare || return 50
    validate_prepared_sysbench_tables || return 50

    if [[ -e "${MYSQL_SNAPSHOT_DIR}" || -e "${MYSQL_SNAPSHOT_FALLBACK_DIR}" ]]; then
        log_message "ERROR: data snapshot already exists: ${MYSQL_SNAPSHOT_DIR} or ${MYSQL_SNAPSHOT_FALLBACK_DIR}"
        return 50
    fi
    shutdown_mysql_server || return 50
    snapshot_bytes="$(du -sb "${DATADIR}" | awk '{print $1}')"
    select_mysql_snapshot_dir "${snapshot_bytes}" || return 50
    log_message "copying prepared data to ${MYSQL_SNAPSHOT_DIR}"
    cp -a --reflink=never "${DATADIR}" "${MYSQL_SNAPSHOT_DIR}" || return 50
    launch_mysql_server benchmark || return 50
    MYSQL_PWD="${MYSQL_PASSWORD}" timeout 300 "${MYSQL_BIN}" \
        "-h${MYSQL_HOST}" "-P${MYSQL_PORT}" "-u${MYSQL_DB_USER}" -N \
        -e 'SELECT @@innodb_flush_log_at_trx_commit, @@innodb_use_native_aio, @@log_bin, @@max_connections, @@max_prepared_stmt_count' \
        | { printf '# benchmark configuration: flush_at_commit native_aio log_bin max_connections max_prepared_stmt_count\n'; cat; } \
        | tee -a "${raw_output}" "${RESULTS_DIR}/mysql-benchmark-config.log" || return 50
    if [[ "${PERF_VARIANT}" == optimized && "${EXPECTED_ARCH}" == "${MYSQL_OPTIMIZED_ARCH}" ]]; then
        local percona_tag afot_commit mysqld_sha
        percona_tag="$(mysql_source_record_value percona_tag "${MYSQL_SOURCE_RECORD}" || true)"
        afot_commit="$(mysql_source_record_value afot_commit "${MYSQL_SOURCE_RECORD}" || true)"
        mysqld_sha="$(mysql_source_record_value mysqld_sha256 "${MYSQL_SOURCE_RECORD}" || true)"
        export MYSQL_ARTIFACT_NAME="${MYSQL_EXPECTED_ARTIFACT}"
        export MYSQL_ARTIFACT_SHA256="${mysqld_sha}"
        export MYSQL_ARTIFACT_RELEASE="${MYSQL_OPTIMIZED_RELEASE}"
        export MYSQL_ARTIFACT_SOURCE="${MYSQL_OPTIMIZED_SOURCE_URL}"
        export MYSQL_ARTIFACT_AFOT_COMMIT="${afot_commit}"
        printf '# measured artifact: %s (A-FOT AutoCFGO, percona tag %s, a-fot %s) mysqld_sha256=%s release=%s\n' \
            "${MYSQL_ARTIFACT_NAME}" "${percona_tag}" "${afot_commit:-unknown}" \
            "${MYSQL_ARTIFACT_SHA256}" "${MYSQL_ARTIFACT_RELEASE}" \
            | tee -a "${raw_output}" "${RESULTS_DIR}/mysql-benchmark-config.log"
    elif [[ "${PERF_VARIANT}" == optimized ]]; then
        export MYSQL_ARTIFACT_NAME="${MYSQL_EXPECTED_ARTIFACT}"
        export MYSQL_ARTIFACT_SHA256=""
        export MYSQL_ARTIFACT_RELEASE="stock"
        export MYSQL_ARTIFACT_SOURCE="https://dev.mysql.com/downloads/mysql/"
        printf '# measured artifact: %s (upstream stock tarball; vendor package unavailable on %s)\n' \
            "${MYSQL_ARTIFACT_NAME}" "${EXPECTED_ARCH}" \
            | tee -a "${raw_output}" "${RESULTS_DIR}/mysql-benchmark-config.log"
    fi

    for scenario in read_only read_write write_only; do
        if [[ "${scenario}" == read_write ]]; then
            shutdown_mysql_server || return 50
            launch_mysql_server benchmark || return 50
        elif [[ "${scenario}" == write_only ]]; then
            shutdown_mysql_server || return 50
            rm -rf -- "${DATADIR}"
            cp -a --reflink=never "${MYSQL_SNAPSHOT_DIR}" "${DATADIR}" || return 50
            if [[ "${MYSQL_SNAPSHOT_DIR}" != "${SERVICE_DIR}/snapshot" ]]; then
                rm -rf -- "${MYSQL_SNAPSHOT_DIR}" || return 50
                log_message "removed private fallback snapshot ${MYSQL_SNAPSHOT_DIR}"
            fi
            launch_mysql_server benchmark || return 50
        fi
        sleep 30
        log_message "warming up ${scenario}: 64 threads for 300 seconds"
        run_sysbench read_only 64 300 "warmup-${scenario}" || return 50
        threads_for_scenario=(256 128 32 1)
        for threads in "${threads_for_scenario[@]}"; do
            log_message "testing ${scenario}: ${threads} threads, 120 seconds"
            run_sysbench "${scenario}" "${threads}" 120 "run-${scenario}-threads${threads}" || return 50
        done
    done
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT
    python3 "${SCRIPT_DIR}/scripts/results/collect_sysbench.py" \
        "${runs_dir}" "${RESULTS_DIR}/results.json" || return 50
    log_message 'single-instance Sysbench suite completed'
}
