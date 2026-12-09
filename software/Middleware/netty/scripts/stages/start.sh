#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_netty_runtime() {
    local attempt
    netty_paths && netty_check_running || return $?
    log_message "start Netty server in container ${NETTY_CID}" || return 40
    [[ ! -e "${PERF_WORK_DIR}/netty.pid" ]] || { netty_error 'service PID file already exists'; return 40; }
    docker exec -d "${NETTY_CID}" sh -c '
        printf "%s\n" "$$" > "$1/netty.pid" &&
        exec java -cp "$1/classes:$1/lib/*" NettyHttpServer > "$1/server.log" 2>&1
    ' netty "${PERF_WORK_DIR}" || return 40
    for ((attempt = 0; attempt < 60; attempt++)); do
        if netty_probe 2>/dev/null; then
            log_message "Netty is ready at ${NETTY_URL}"
            return $?
        fi
        if [[ -s "${PERF_WORK_DIR}/netty.pid" ]] && ! netty_exec sh -c '
            read -r pid < "$1" || exit 1
            case "$pid" in ""|*[!0-9]*) exit 1 ;; esac
            [ "$pid" -gt 1 ] && kill -0 "$pid"
        ' netty "${PERF_WORK_DIR}/netty.pid" 2>/dev/null; then
            netty_error 'Netty JVM exited before the HTTP endpoint was ready'
            if [[ -f "${PERF_WORK_DIR}/server.log" ]]; then
                tail -n 40 -- "${PERF_WORK_DIR}/server.log" >&2
            fi
            return 40
        fi
        sleep 1
    done
    netty_error "Netty did not return the expected HTTP 200 response and payload; see ${PERF_WORK_DIR}/server.log"
    return 40
}
