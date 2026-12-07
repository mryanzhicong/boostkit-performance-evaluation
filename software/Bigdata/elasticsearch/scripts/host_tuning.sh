#!/usr/bin/env bash
# Host tuning required by the Elasticsearch guide, limited on purpose to the
# two kernel parameters the project allows us to touch:
#
#   vm.max_map_count  (Elasticsearch bootstrap requirement)
#   vm.swappiness     (guide section 3.1)
#
# Everything else the guide proposes (swapoff, SELinux, firewalld,
# /etc/security/limits.conf) is NOT applied: file-descriptor and process limits
# are passed to the container as --ulimit parameters instead.  Both parameters
# are recorded before the change and restored by the stop stage.

HOST_STATE_FILE() { printf '%s/host_tuning.state\n' "${RESULTS_DIR}"; }

host_tuning_enabled() { [[ "${ES_HOST_TUNING:-1}" == "1" ]]; }

host_root() {
    if [[ "${EUID}" -eq 0 ]]; then
        "$@"
        return
    fi
    if ! command -v sudo >/dev/null 2>&1 || ! sudo -n true >/dev/null 2>&1; then
        log_message "ERROR: host tuning needs root; runner has no passwordless sudo"
        return 30
    fi
    sudo -n "$@"
}

host_value() { sysctl -n "$1" 2>/dev/null || true; }

host_tuning_apply() {
    host_tuning_enabled || { log_message "host tuning disabled by ES_HOST_TUNING=0"; return 0; }
    local state max_map swappiness
    state="$(HOST_STATE_FILE)"
    mkdir -p "$(dirname "${state}")" || return 40

    max_map="$(host_value vm.max_map_count)"
    swappiness="$(host_value vm.swappiness)"
    printf 'MAX_MAP_COUNT=%s\nSWAPPINESS=%s\n' "${max_map:-unknown}" "${swappiness:-unknown}" \
        > "${state}" || return 40

    host_root sysctl -w vm.max_map_count=262144 || return 30
    host_root sysctl -w vm.swappiness=0 || return 30
    log_message "host tuning applied (max_map_count=${max_map:-unknown}->262144, swappiness=${swappiness:-unknown}->0)"
}

host_tuning_restore() {
    host_tuning_enabled || return 0
    local state
    state="$(HOST_STATE_FILE)"
    [[ -f "${state}" ]] || { log_message "no host tuning state to restore"; return 0; }
    # shellcheck disable=SC1090
    . "${state}"

    if [[ "${MAX_MAP_COUNT}" =~ ^[0-9]+$ ]]; then
        host_root sysctl -w "vm.max_map_count=${MAX_MAP_COUNT}" >/dev/null 2>&1 || \
            log_message "WARNING: failed to restore vm.max_map_count"
    fi
    if [[ "${SWAPPINESS}" =~ ^[0-9]+$ ]]; then
        host_root sysctl -w "vm.swappiness=${SWAPPINESS}" >/dev/null 2>&1 || \
            log_message "WARNING: failed to restore vm.swappiness"
    fi
    log_message "host tuning restored (max_map_count=${MAX_MAP_COUNT}, swappiness=${SWAPPINESS})"
}
