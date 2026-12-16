#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_mysql_service() {
    local cleanup_status=0 instance_id
    initialize_runtime || return $?
    # The optimized build profiles mysqld on the runner host; a cancelled build
    # can leave that process behind, so reclaim it before tearing down the
    # measurement container.
    stop_mysql_profiling_server || cleanup_status=50
    for ((instance_id = MYSQL_INSTANCE_COUNT; instance_id >= 1; instance_id--)); do
        configure_mysql_instance "${instance_id}" || return 50
        shutdown_mysql_server || cleanup_status=50
        if ! remove_mysql_container; then
            cleanup_status=50
            continue
        fi
        if [[ "${SERVICE_DIR}" != "${MYSQL_INSTANCES_DIR}/${instance_id}" ]]; then
            log_message "ERROR: refusing to remove unexpected MySQL instance directory: ${SERVICE_DIR}"
            cleanup_status=50
            continue
        fi
        rm -rf -- "${SERVICE_DIR}" || cleanup_status=50
        log_message "MySQL instance ${instance_id} data removed from ${SERVICE_DIR}"
        if [[ -n "${MYSQL_SNAPSHOT_FALLBACK_DIR}" && -e "${MYSQL_SNAPSHOT_FALLBACK_DIR}" ]]; then
            rm -rf -- "${MYSQL_SNAPSHOT_FALLBACK_DIR}" || cleanup_status=50
            log_message "MySQL fallback snapshot removed from ${MYSQL_SNAPSHOT_FALLBACK_DIR}"
        fi
    done
    return "${cleanup_status}"
}
