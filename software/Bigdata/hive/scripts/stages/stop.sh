#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_hive_runtime() {
    initialize_runtime || return $?
    if ! command -v docker >/dev/null 2>&1; then
        log_message "docker unavailable; nothing to clean up"
        return 0
    fi
    if ! docker container inspect "${HIVE_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "no Hive container to clean up for run ${PERF_RUN_ID}"
        return 0
    fi
    if [[ "$(docker inspect --format '{{.State.Running}}' "${HIVE_CONTAINER_NAME}" 2>/dev/null)" == "true" ]]; then
        run_in_container collect || log_message "WARNING: failed to collect Hive diagnostics before removal"
    fi
    remove_hive_container || return $?
    log_message "Hive runtime stopped and task-private container removed"
}
