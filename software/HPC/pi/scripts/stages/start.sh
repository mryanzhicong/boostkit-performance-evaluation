#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_pi_runtime() {
    local output
    initialize_runtime || return $?
    check_pi_container || return $?
    pi_container_exec test -x "${PI_BIN}" || {
        log_message "ERROR: pi_css5 is unavailable in the container: ${PI_BIN}"
        return 40
    }
    # Smoke run: one fast upstream invocation (16k digits) to prove the binary
    # computes pi and prints its timing line before the measured runs start.
    rm -rf -- "${PERF_WORK_DIR}/smoke"
    mkdir -p "${PERF_WORK_DIR}/smoke"
    output="$( pi_container_exec_at "${PERF_WORK_DIR}/smoke" \
        "${PI_BIN}" "${PI_SMOKE_DIGITS}" 2>&1 )" || {
        log_message "ERROR: pi_css5 smoke run failed"
        printf '%s\n' "${output}" | while IFS= read -r line; do log_message "  ${line}"; done
        return 40
    }
    printf '%s\n' "${output}" | while IFS= read -r line; do log_message "  ${line}"; done
    printf '%s\n' "${output}" | grep -Eq '^[0-9]+\.[0-9]{2} sec\. \(real time\)' || {
        log_message "ERROR: pi_css5 smoke run did not print its 'sec. (real time)' line"
        return 40
    }
    rm -rf -- "${PERF_WORK_DIR}/smoke"
    log_message "SuperPI pi_css5 benchmark runtime is ready"
}
