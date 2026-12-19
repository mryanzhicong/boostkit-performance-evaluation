#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_rabbitmq_runtime() {
    initialize_runtime || return 0
    if rq_container_exec test -x "${RQ_SERVER_HOME}/sbin/rabbitmqctl" 2>/dev/null; then
        rq_container_exec env HOME="${RQ_CONTAINER_HOME}" \
            RABBITMQ_PID_FILE="${PERF_WORK_DIR}/rabbitmq.pid" \
            "${RQ_SERVER_HOME}/sbin/rabbitmqctl" stop >/dev/null 2>&1 || true
        log_message "rabbitmq-server stop command issued"
    fi
    remove_rq_container || return $?
    log_message "rabbitmq benchmark cleanup completed"
}
