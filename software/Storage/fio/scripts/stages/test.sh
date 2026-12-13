#!/usr/bin/env bash
# Test-stage entry point: six timed fio runs per workload profile (qd1, qd128)
# inside the reference VM.
set -o pipefail

FIO_CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck disable=SC1091
source "${FIO_CASE_DIR}/scripts/common.sh"

run_fio_rep() {
    local rep="$1" log_file="$2"
    vm_exec_shell "cd '${FIO_GUEST_DIR}' && taskset -c 0 fio '${FIO_GUEST_JOB}'" > "${log_file}"
}

run_profile_reps() {
    local profile="$1" reps="$2" runs_root="$3"
    local rep runs_dir raw_log log_file rc
    fio_apply_profile "${profile}" || return $?
    export FIO_NUMJOBS FIO_IODEPTH FIO_BLOCK_SIZE FIO_RUNTIME FIO_RAMP_TIME FIO_RW
    runs_dir="${runs_root}/${profile}"
    mkdir -p "${runs_dir}"
    raw_log="${RESULTS_DIR}/benchmark_fio_${profile}_raw.log"
    : > "${raw_log}"
    for rep in $(seq 1 "${reps}"); do
        log_file="${runs_dir}/rep${rep}.log"
        log "running fio profile ${profile} rep ${rep}/${reps} inside the reference VM: taskset -c 0 fio ${FIO_GUEST_JOB}"
        rc=0
        run_fio_rep "${rep}" "${log_file}" || rc=$?
        {
            printf '===== profile %s rep %s/%s rc=%s =====\n' "${profile}" "${rep}" "${reps}" "${rc}"
            cat "${log_file}"
            printf '\n'
        } >> "${raw_log}"
        if ((rc != 0)); then
            log "ERROR: fio profile ${profile} rep ${rep} failed with exit code ${rc}"
            return 50
        fi
        if grep -q 'err= [1-9]' "${log_file}"; then
            log "ERROR: fio profile ${profile} rep ${rep} reported a non-zero error count"
            return 50
        fi
    done
    return 0
}

run_fio_benchmarks() {
    local reps profile runs_root
    local -a profile_specs=()
    configure_runtime_paths
    check_fio_vm || return $?
    reps="${PERF_REPS:-6}"
    [[ "${reps}" =~ ^[0-9]+$ ]] || {
        log "ERROR: PERF_REPS='${reps}' is not a number"
        return 30
    }
    ((reps >= 6)) || {
        log "ERROR: the sampling contract needs 1 warm-up + 5 measured runs, got PERF_REPS=${reps}"
        return 30
    }
    capture_fio_format_info || return $?
    vm_exec_shell "rm -rf '${FIO_GUEST_DIR}/logs' && mkdir -p '${FIO_GUEST_DIR}/logs'" || {
        log 'ERROR: cannot prepare the guest log directory'
        return 40
    }
    runs_root="${RESULTS_DIR}/runs"
    mkdir -p "${runs_root}"
    for profile in "${FIO_PROFILES[@]}"; do
        run_profile_reps "${profile}" "${reps}" "${runs_root}" || return $?
        fio_apply_profile "${profile}" || return $?
        profile_specs+=("${profile}:${FIO_NUMJOBS}:${FIO_IODEPTH}:${FIO_PROFILE_LV_COUNT}")
    done
    fio_apply_profile "${FIO_PROFILES[0]}" || return $?
    python3 "${FIO_CASE_DIR}/scripts/results/parse_benchmark.py" \
        --runs-root "${runs_root}" \
        --reps "${reps}" \
        --profiles "${profile_specs[@]}" \
        --output "${RESULTS_DIR}/benchmark_fio.json" \
        --raw-root "${RESULTS_DIR}" || return $?
    log "normalized ${reps} fio repetitions for ${#FIO_PROFILES[@]} workload profile(s)"
}
