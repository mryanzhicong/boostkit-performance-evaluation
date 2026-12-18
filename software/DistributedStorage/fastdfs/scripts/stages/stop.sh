#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

save_runtime_diagnostics() {
    local diagnostics="${RESULTS_DIR}/diagnostics"
    local dir
    mkdir -p "${diagnostics}" || return 40
    for dir in "${TRACKER_BASE}/logs" "${STORAGE_BASE}/logs"; do
        if [[ -d "${dir}" ]]; then
            cp -a "${dir}/." "${diagnostics}/" || return 40
        fi
    done
    container_exec sh -c 'fdfs_monitor "$1" 2>&1 | tail -n 40' sh "${CONF_DIR}/client.conf" \
        > "${diagnostics}/fdfs_monitor.txt" 2>&1 || true
}

stop_fastdfs_daemons() {
    container_exec fdfs_storaged "${CONF_DIR}/storage.conf" stop >/dev/null 2>&1 || \
        log_message "WARNING: fdfs_storaged did not stop cleanly"
    container_exec fdfs_trackerd "${CONF_DIR}/tracker.conf" stop >/dev/null 2>&1 || \
        log_message "WARNING: fdfs_trackerd did not stop cleanly"
}

stop_fastdfs_runtime() {
    initialize_runtime || return $?
    if ! docker container inspect "${FASTDFS_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "no FastDFS container to clean up for run ${PERF_RUN_ID}"
        return 0
    fi
    save_runtime_diagnostics || log_message "WARNING: failed to copy FastDFS diagnostics before cleanup"
    stop_fastdfs_daemons
    remove_fastdfs_container || return $?
    log_message "FastDFS runtime stopped and the task-private container was removed"
}
