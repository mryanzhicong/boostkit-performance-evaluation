#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

run_hive_benchmarks() {
    initialize_runtime || return $?
    check_hive_container || return $?
    [[ -f "${PERF_WORK_DIR}/runtime.json" ]] || {
        log_error "Hive build state is missing: ${PERF_WORK_DIR}/runtime.json"
        return 40
    }
    run_in_container test || return 40
    python3 "${CASE_DIR}/scripts/results/parse_hive.py" \
        --summary "${RESULTS_DIR}/summary.csv" \
        --sql-log-dir "${RESULTS_DIR}/sql-logs" \
        --output "${RESULTS_DIR}/benchmark_hive.json" \
        --scale "${HIVE_SCALE}" \
        --database "${HIVE_DB_NAME}" \
        --replication "${HIVE_REPLICATION}" \
        --container-cpus "${HIVE_CONTAINER_CPUS}" \
        --container-memory "${HIVE_CONTAINER_MEMORY}" \
        --yarn-memory-mb "${HIVE_YARN_MEMORY_MB}" \
        --tez-container-mb "${HIVE_TEZ_CONTAINER_MB}" \
        --reducers-max "${HIVE_REDUCERS_MAX}" || {
        log_error "Hive benchmark validation/parsing failed"
        return 40
    }
    log_message "Hive benchmark finished; metrics written to ${RESULTS_DIR}/benchmark_hive.json"
}
