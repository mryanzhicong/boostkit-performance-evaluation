#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_orc_runtime() {
    local output
    initialize_runtime || return $?
    check_or_container || return $?
    [[ -n "${OR_UBER_JAR}" ]] || {
        log_message "ERROR: the bench/core uber jar path is not recorded for this run"
        return 40
    }
    or_container_exec test -f "${OR_UBER_JAR}" || {
        log_message "ERROR: the bench/core uber jar is unavailable in the container: ${OR_UBER_JAR}"
        return 40
    }
    output="$( or_container_exec java -jar "${OR_UBER_JAR}" --help 2>&1 )" || true
    printf '%s\n' "${output}" | while IFS= read -r line; do log_message "  ${line}"; done
    printf '%s\n' "${output}" | grep -Eq 'Commands:' || {
        log_message "ERROR: the uber jar did not print its Commands: usage block"
        return 40
    }
    log_message "orc bench/core uber jar runtime is ready"
}
