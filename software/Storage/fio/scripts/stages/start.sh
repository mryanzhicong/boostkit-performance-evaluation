#!/usr/bin/env bash
# Start-stage entry point: the reference VM must already be serving this run.
set -o pipefail

FIO_CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck disable=SC1091
source "${FIO_CASE_DIR}/scripts/common.sh"

start_fio_runtime() {
    local profile first=1
    configure_runtime_paths
    check_fio_vm || return $?
    verify_fio_version || return $?
    verify_guest_block_devices || return $?
    for profile in "${FIO_PROFILES[@]}"; do
        fio_apply_profile "${profile}" || return $?
        vm_exec_shell "test -s '${FIO_GUEST_DIR}/${FIO_GUEST_JOB}'" || {
            log "ERROR: the fio job file ${FIO_GUEST_JOB} is missing inside the reference VM"
            return 40
        }
    done
    fio_apply_profile "${FIO_PROFILES[0]}" || return $?
    vm_exec_shell "command -v fio >/dev/null && command -v taskset >/dev/null" || {
        log 'ERROR: fio or taskset is unavailable inside the reference VM'
        return 40
    }
    {
        printf '{\n'
        printf '  "service": "fio-reference-vm",\n'
        printf '  "vm_name": "%s",\n' "${FIO_VM_NAME}"
        printf '  "vm_ip": "%s",\n' "${FIO_VM_IP}"
        printf '  "accelerator": "%s",\n' "${FIO_VM_ACCEL_USED}"
        printf '  "fio_version": "%s",\n' "${FIO_ACTUAL_VERSION}"
        printf '  "logical_volumes": %s,\n' "${FIO_LV_COUNT}"
        printf '  "profiles": ['
        for profile in "${FIO_PROFILES[@]}"; do
            fio_apply_profile "${profile}" || return $?
            ((first)) || printf ', '
            first=0
            printf '"%s"' "${profile}"
        done
        printf '],\n'
        printf '  "status": "ready"\n}\n'
    } > "${RESULTS_DIR}/service-state.json" || return 40
    fio_apply_profile "${FIO_PROFILES[0]}" || return $?
    log "fio runtime is ready inside the reference VM (profiles: ${FIO_PROFILES[*]}, ${FIO_LV_COUNT} LUN(s))"
}
