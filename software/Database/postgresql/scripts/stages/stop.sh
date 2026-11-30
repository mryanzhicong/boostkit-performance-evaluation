#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_postgresql_service() {
    local instance_id
    local stop_status=0

    configure_runtime_paths || return $?
    prepare_server_identity || true
    for ((instance_id = 1; instance_id <= PG_INSTANCE_COUNT; instance_id++)); do
        configure_pg_instance "${instance_id}" || { stop_status=70; continue; }
        if [[ -n "${RESULTS_DIR:-}" && -d "${RESULTS_DIR}" && -f "${PG_LOG}" ]]; then
            mkdir -p "${RESULTS_DIR}/service-logs"
            cp -- "${PG_LOG}" "${RESULTS_DIR}/service-logs/postgresql-${instance_id}.log" 2>/dev/null || true
        fi
        if ! shutdown_postgresql_server; then
            stop_status=70
        fi
        if command -v docker >/dev/null 2>&1; then
            if ! remove_postgresql_container; then
                stop_status=70
            fi
        fi
    done
    if [[ -n "${PG_INSTANCES_DIR:-}" && "${PG_INSTANCES_DIR}" == "${PERF_WORK_DIR}/instances" && -d "${PG_INSTANCES_DIR}" ]]; then
        rm -rf -- "${PG_INSTANCES_DIR}" || stop_status=70
    fi
    return "${stop_status}"
}
