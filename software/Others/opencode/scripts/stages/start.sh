#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_opencode_runtime() {
    local output
    initialize_runtime || return $?
    check_oc_container || return $?
    oc_container_exec test -x "${OC_BIN}" || {
        log_message "ERROR: opencode binary is unavailable in the container: ${OC_BIN}"
        return 40
    }
    output="$( oc_container_exec "${OC_BIN}" --version 2>&1 )" || {
        log_message "ERROR: opencode --version smoke run failed"
        printf '%s\n' "${output}" | while IFS= read -r line; do log_message "  ${line}"; done
        return 40
    }
    printf '%s\n' "${output}" | while IFS= read -r line; do log_message "  ${line}"; done
    printf '%s\n' "${output}" | grep -Eq "${SOFTWARE_VERSION}" || {
        log_message "ERROR: opencode smoke run did not report version ${SOFTWARE_VERSION}"
        return 40
    }
    log_message "opencode CLI runtime is ready"
}
