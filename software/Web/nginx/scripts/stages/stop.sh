#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

save_runtime_diagnostics() {
    local diagnostics="${RESULTS_DIR}/diagnostics"
    mkdir -p "${diagnostics}" || return 40
    # A 30s run at tens of thousands of requests per second produces a very
    # large access log; keep the error log in full and only the tail of the
    # access log so diagnostics stay small.
    if [[ -f "${RUNTIME_DIR}/error.log" ]]; then
        cp "${RUNTIME_DIR}/error.log" "${diagnostics}/nginx-error.log" || return 40
    fi
    if [[ -f "${RUNTIME_DIR}/access.log" ]]; then
        tail -n 200 "${RUNTIME_DIR}/access.log" > "${diagnostics}/nginx-access-tail.log" || return 40
    fi
    if docker container inspect "${NGINX_CONTAINER_NAME}" >/dev/null 2>&1; then
        container_exec env "RUNTIME=${RUNTIME_DIR}" "NGINX_BIN=${NGINX_BIN}" bash -c '
            set -u
            [[ ! -f "${RUNTIME}/nginx.pid" ]] || { printf "pid=%s\n" "$(<"${RUNTIME}/nginx.pid")"; }
            [[ ! -x "${NGINX_BIN}" ]] || "${NGINX_BIN}" -v 2>&1 || true
        ' > "${diagnostics}/container-runtime.txt" 2>&1 || true
    fi
}

stop_nginx_process() {
    local attempts=30
    docker container inspect "${NGINX_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    container_exec env "RUNTIME=${RUNTIME_DIR}" bash -c '
        set -u
        pid_file="${RUNTIME}/nginx.pid"
        if [[ -s "${pid_file}" ]]; then
            kill -QUIT "$(<"${pid_file}")" 2>/dev/null || true
        fi
    ' >/dev/null 2>&1 || true
    while (( attempts > 0 )); do
        if ! container_exec env "RUNTIME=${RUNTIME_DIR}" bash -c '
            set -u
            pid_file="${RUNTIME}/nginx.pid"
            [[ ! -s "${pid_file}" ]] && exit 0
            pid="$(<"${pid_file}")"
            [[ -d "/proc/${pid}" ]] && exit 1
            exit 0
        ' >/dev/null 2>&1; then
            sleep 1
            ((attempts--))
            continue
        fi
        return 0
    done
    log_message "WARNING: nginx master process did not exit within 30s; the container will be stopped"
}

stop_nginx_runtime() {
    initialize_runtime || return $?
    if ! docker container inspect "${NGINX_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "no nginx container to clean up for run ${PERF_RUN_ID}"
        return 0
    fi
    save_runtime_diagnostics || log_message "WARNING: failed to copy nginx diagnostics before cleanup"
    stop_nginx_process || return $?
    remove_nginx_container || return $?
    log_message "nginx runtime stopped and the task-private container was removed"
}
