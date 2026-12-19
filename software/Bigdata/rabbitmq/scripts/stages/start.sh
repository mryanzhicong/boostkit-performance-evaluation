#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# Start the broker inside the private container (detached) and wait for it to
# accept management commands.  All broker state (mnesia, log, pid) lives under
# PERF_WORK_DIR so the next stage shell can re-find it by path.
start_rabbitmq_runtime() {
    initialize_runtime || return $?
    check_rq_container || return $?
    rq_container_exec test -x "${RQ_SERVER_HOME}/sbin/rabbitmq-server" || {
        log_message "ERROR: rabbitmq-server launcher is unavailable in the container: ${RQ_SERVER_HOME}/sbin/rabbitmq-server"
        return 40
    }
    rq_container_exec test -f "${RQ_PERF_JAR}" || {
        log_message "ERROR: perf-test jar is unavailable in the container: ${RQ_PERF_JAR}"
        return 40
    }
    log_message "starting rabbitmq-server inside the private container"
    rq_container_exec env RABBITMQ_LOG_BASE="${PERF_WORK_DIR}/log" \
        RABBITMQ_MNESIA_BASE="${PERF_WORK_DIR}/mnesia" \
        RABBITMQ_PID_FILE="${PERF_WORK_DIR}/rabbitmq.pid" \
        HOME="${RQ_CONTAINER_HOME}" \
        "${RQ_SERVER_HOME}/sbin/rabbitmq-server" -detached || {
        log_message "ERROR: rabbitmq-server failed to start"
        return 40
    }
    local waited=0
    while (( waited < RQ_READY_SECONDS )); do
        if rq_container_exec env HOME="${RQ_CONTAINER_HOME}" \
            RABBITMQ_PID_FILE="${PERF_WORK_DIR}/rabbitmq.pid" \
            "${RQ_SERVER_HOME}/sbin/rabbitmq-diagnostics" -q ping >/dev/null 2>&1; then
            log_message "rabbitmq-server is ready after ${waited}s"
            rq_container_exec env HOME="${RQ_CONTAINER_HOME}" \
                RABBITMQ_PID_FILE="${PERF_WORK_DIR}/rabbitmq.pid" \
                "${RQ_SERVER_HOME}/sbin/rabbitmqctl" status \
                > "${RESULTS_DIR}/server-status.log" 2>&1 || true
            return 0
        fi
        sleep 5
        waited=$(( waited + 5 ))
    done
    log_message "ERROR: rabbitmq-server did not become ready within ${RQ_READY_SECONDS}s"
    rq_container_exec env HOME="${RQ_CONTAINER_HOME}" \
        RABBITMQ_LOG_BASE="${PERF_WORK_DIR}/log" \
        tail -n 40 "${PERF_WORK_DIR}/log/log/rabbitmq@*.log" 2>/dev/null | while IFS= read -r line; do log_message "  ${line}"; done
    return 40
}
