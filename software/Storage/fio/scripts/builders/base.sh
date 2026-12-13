#!/usr/bin/env bash
# Base build for the combined fio case (qd1 + qd128 profiles).
set -o pipefail

build_fio_optimized() {
    log 'ERROR: the optimized fio build is not implemented'
    return 40
}

write_fio_build_variant() {
    local target="${RESULTS_DIR}/build_variant.json"
    local profile first=1
    {
        printf '{\n'
        printf '  "variant": "%s",\n' "${PERF_VARIANT}"
        printf '  "parameters": {\n'
        printf '    "block_size": "%s",\n' "${FIO_BLOCK_SIZE}"
        printf '    "rw": "%s",\n' "${FIO_RW}"
        printf '    "rwmixwrite": %s,\n' "${FIO_RWMIXWRITE}"
        printf '    "rwmixread": %s,\n' "${FIO_RWMIXREAD}"
        printf '    "ramp_time_seconds": %s,\n' "${FIO_RAMP_TIME}"
        printf '    "runtime_seconds": %s,\n' "${FIO_RUNTIME}"
        printf '    "logical_volumes": %s,\n' "${FIO_LV_COUNT}"
        printf '    "logical_volume_size_gib": %s,\n' "${FIO_LV_SIZE_GIB}"
        printf '    "vm_vcpus": %s,\n' "${FIO_VM_VCPUS}"
        printf '    "vm_memory_mib": %s\n' "${FIO_VM_MEM_MIB}"
        printf '  },\n'
        printf '  "profiles": {\n'
        for profile in "${FIO_PROFILES[@]}"; do
            fio_apply_profile "${profile}" || return $?
            ((first)) || printf ',\n'
            first=0
            printf '    "%s": {"numjobs": %s, "iodepth": %s, "logical_volumes": %s}' \
                "${profile}" "${FIO_NUMJOBS}" "${FIO_IODEPTH}" "${FIO_PROFILE_LV_COUNT}"
        done
        printf '\n  }\n}\n'
    } > "${target}" || return 40
    fio_apply_profile "${FIO_PROFILES[0]}" || return $?
}

build_fio_base() {
    local profile gcc_version placeholders
    resolve_accel || return $?
    require_fio_vm_host || return $?
    ensure_fio_storage || return $?
    start_fio_vm || return $?
    install_fio_guest_packages || return $?
    verify_fio_version || return $?
    verify_guest_block_devices || return $?

    for profile in "${FIO_PROFILES[@]}"; do
        fio_apply_profile "${profile}" || return $?
        render_fio_job_file >/dev/null || {
            log "ERROR: failed to render the fio job file for profile ${profile}"
            return 40
        }
        push_fio_job_to_guest || return $?
    done
    fio_apply_profile "${FIO_PROFILES[0]}" || return $?
    capture_fio_format_info || return $?
    record_fio_vm_environment || return $?
    write_fio_build_variant || return $?

    placeholders="$(vm_exec_shell "nproc" 2>/dev/null | tr -d '\r')"
    {
        printf '# collected_at: %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
        printf '# fio_version: %s\n' "${FIO_ACTUAL_VERSION:-unknown}"
        printf '# fio_package: fio-%s-%s\n' "${SOFTWARE_VERSION}" "${FIO_TOOLCHAIN_SOURCE:-dnf}"
        printf '# toolchain_source: %s\n' "${FIO_TOOLCHAIN_SOURCE:-dnf}"
        printf '# toolchain_install_attempt: %s\n' "${FIO_TOOLCHAIN_ATTEMPT:-1}"
        printf '# workload: %s bs=%s rwmixwrite=%s delay=%ss runtime=%ss\n' \
            "${FIO_RW}" "${FIO_BLOCK_SIZE}" "${FIO_RWMIXWRITE}" "${FIO_RAMP_TIME}" "${FIO_RUNTIME}"
        printf '# storage_volume_group: %s\n' "${FIO_VG_NAME}"
        printf '# storage_logical_volumes: %s\n' "${FIO_LV_COUNT}"
        printf '# storage_logical_volume_size_gib: %s\n' "${FIO_LV_SIZE_GIB}"
        printf '# guest_devices: %s\n' "$(fio_block_devices | tr '\n' ' ')"
        printf '# guest_vcpus: %s\n' "${placeholders:-unknown}"
        printf '# accelerator: %s\n' "${FIO_VM_ACCEL_USED}"
        for profile in "${FIO_PROFILES[@]}"; do
            fio_apply_profile "${profile}" || return $?
            printf '# profile %s: job_file=%s/%s numjobs=%s iodepth=%s luns=%s sha256=%s\n' \
                "${profile}" "${FIO_GUEST_DIR}" "${FIO_GUEST_JOB}" "${FIO_NUMJOBS}" \
                "${FIO_IODEPTH}" "${FIO_PROFILE_LV_COUNT}" \
                "$(sha256sum "${RESULTS_DIR}/${FIO_GUEST_JOB}" | awk '{print $1}')"
        done
        fio_apply_profile "${FIO_PROFILES[0]}" || return $?
    } > "${RESULTS_DIR}/build-info.txt"
    printf '%s\n' "${FIO_ACTUAL_VERSION}" > "${PERF_ACTUAL_VERSION_FILE}"
    gcc_version="$(vm_exec_shell 'command -v taskset >/dev/null && echo util-linux-ok' 2>/dev/null | tr -d '\r')"
    log "fio ${FIO_ACTUAL_VERSION} ready inside the reference VM (${FIO_LV_COUNT} LUN(s), ${#FIO_PROFILES[@]} workload profile(s), ${gcc_version:-taskset unavailable})"
}
