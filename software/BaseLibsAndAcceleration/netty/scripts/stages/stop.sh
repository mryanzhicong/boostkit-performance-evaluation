#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_netty_runtime() {
    local active status=0
    netty_paths || return $?
    [[ -f "${NETTY_CIDFILE}" ]] || return 0
    active="$(docker container ls -a --filter "name=^/${NETTY_CONTAINER}$" --format '{{.ID}}')" || return 70
    if [[ -z "${active}" ]]; then
        rm -- "${NETTY_CIDFILE}"
        return $?
    fi
    netty_check_owner || return 70
    mkdir -p -- "${RESULTS_DIR}/netty-logs" || return 70
    log_message "stop Netty container ${NETTY_CID}" || status=70
    if [[ -f "${PERF_WORK_DIR}/server.log" ]]; then
        cp -- "${PERF_WORK_DIR}/server.log" "${RESULTS_DIR}/netty-logs/server.log" || status=70
    fi
    docker logs "${NETTY_CID}" > "${RESULTS_DIR}/netty-logs/container.log" 2>&1 || status=70
    if [[ "$(docker container inspect --format '{{.State.Running}}' "${NETTY_CID}")" == true ]]; then
        if [[ -f "${PERF_WORK_DIR}/netty.pid" ]]; then
            netty_exec sh -c '
                read -r pid < "$1" || exit 1
                case "$pid" in ""|*[!0-9]*) exit 1 ;; esac
                [ "$pid" -gt 1 ] || exit 1
                kill -0 "$pid" 2>/dev/null || exit 0
                tr "\000" "\n" < "/proc/$pid/cmdline" | grep -Fxq NettyHttpServer || exit 1
                kill -TERM "$pid" || exit 1
                for attempt in $(seq 1 15); do
                    kill -0 "$pid" 2>/dev/null || exit 0
                    sleep 1
                done
                exit 1
            ' netty "${PERF_WORK_DIR}/netty.pid" > "${RESULTS_DIR}/netty-logs/shutdown.log" 2>&1 || {
                netty_error 'Netty JVM did not stop cleanly'
                status=70
            }
        fi
        docker stop --time 10 "${NETTY_CID}" >/dev/null || return 70
    fi
    if [[ -f "${PERF_WORK_DIR}/server.log" ]]; then
        cp -- "${PERF_WORK_DIR}/server.log" "${RESULTS_DIR}/netty-logs/server.log" || status=70
    fi
    docker rm "${NETTY_CID}" >/dev/null || return 70
    rm -f -- "${NETTY_CIDFILE}" "${PERF_WORK_DIR}/netty.pid" || return 70
    log_message "removed Netty container ${NETTY_CID}" || status=70
    return "${status}"
}
