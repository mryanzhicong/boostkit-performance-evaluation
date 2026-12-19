#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_hive_runtime() {
    initialize_runtime || return $?
    check_hive_container || return $?
    [[ -f "${PERF_WORK_DIR}/runtime.json" ]] || {
        log_error "Hive build state is missing: ${PERF_WORK_DIR}/runtime.json"
        return 40
    }
    run_in_container start || return 40
    log_message "Hive ${SOFTWARE_VERSION} runtime started and verified in ${HIVE_CONTAINER_NAME}"
}
