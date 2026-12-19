#!/usr/bin/env bash
# ==============================================================================
# onnxruntime 1.26.0 -- standalone entry point.
# ==============================================================================
# Runs the same four shell functions the framework executes (build, start, test,
# stop) without the framework, so the case can be exercised on a laptop or on a
# runner by hand.  Results are written to --results-dir; nothing is published.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/scripts/builders/dispatch.sh"
source "${SCRIPT_DIR}/scripts/stages/start.sh"
source "${SCRIPT_DIR}/scripts/stages/test.sh"
source "${SCRIPT_DIR}/scripts/stages/stop.sh"

usage() {
    cat <<EOF2
Usage: $(basename "$0") [--version 1.26.0] [--variant base] [--results-dir DIR]
                        [--work-dir DIR] [--reps N] [--keep-workdir] [--no-cleanup]
Install ONNX Runtime 1.26.0 in a private openEuler container and measure the
bst_mmoe/wd_dcn models at batch sizes 32/64/128 (1000 inferences per sample).
EOF2
}

cleanup_workdir() {
    if [[ "${STANDALONE_KEEP_WORK_DIR}" -eq 1 || "${STANDALONE_OWNS_WORK_DIR}" -ne 1 ]]; then
        log_message "keeping work directory: ${PERF_WORK_DIR}"
        return 0
    fi
    case "${PERF_WORK_DIR}" in
        /home/runner/boostkit-perf/onnxruntime/local-*) ;;
        *) log_message "ERROR: refusing to clean unexpected work directory: ${PERF_WORK_DIR}"; return 70 ;;
    esac
    rm -rf -- "${PERF_WORK_DIR}"
}

emergency_cleanup() {
    set +e
    if [[ "${STANDALONE_STOP_DONE}" -ne 1 ]]; then
        stop_onnxruntime_runtime
    fi
    if [[ "${STANDALONE_CLEANUP_DONE}" -ne 1 ]]; then
        cleanup_workdir
    fi
}

run_standalone() {
    local stage_status=0 failed_stage="" cleanup_status=passed
    configure_runtime_paths || return $?
    STANDALONE_STOP_DONE=0
    STANDALONE_CLEANUP_DONE=0
    trap emergency_cleanup EXIT
    initialize_runtime || return $?

    if build_onnxruntime; then :; else stage_status=$?; failed_stage=build; fi
    if [[ "${stage_status}" -eq 0 ]]; then
        if start_onnxruntime_runtime; then :; else stage_status=$?; failed_stage=start; fi
    fi
    if [[ "${stage_status}" -eq 0 ]]; then
        if run_onnxruntime_benchmarks; then :; else stage_status=$?; failed_stage=test; fi
    fi

    stop_onnxruntime_runtime || cleanup_status=failed
    STANDALONE_STOP_DONE=1
    cleanup_workdir || cleanup_status=failed
    STANDALONE_CLEANUP_DONE=1
    trap - EXIT

    log_message "stage status: ${stage_status} (failed stage: ${failed_stage:-none}), cleanup: ${cleanup_status}"
    [[ "${stage_status}" -eq 0 ]] || return "${stage_status}"
    [[ "${cleanup_status}" == passed ]] || return 70
    return 0
}

main() {
    while [[ "$#" -gt 0 ]]; do
        case "$1" in
            --version) [[ "$#" -ge 2 ]] || return 10; SOFTWARE_VERSION="$2"; shift 2 ;;
            --variant) [[ "$#" -ge 2 ]] || return 10; PERF_VARIANT="$2"; shift 2 ;;
            --results-dir) [[ "$#" -ge 2 ]] || return 10; RESULTS_DIR="$2"; shift 2 ;;
            --work-dir) [[ "$#" -ge 2 ]] || return 10; PERF_WORK_DIR="$2"; shift 2 ;;
            --reps) [[ "$#" -ge 2 ]] || return 10; PERF_REPS="$2"; shift 2 ;;
            --keep-workdir) STANDALONE_KEEP_WORK_DIR=1; shift ;;
            -h|--help) usage; return 0 ;;
            *) log_message "ERROR: unsupported option: $1"; usage; return 10 ;;
        esac
    done
    configure_runtime_paths || return $?
    mkdir -p "${RESULTS_DIR}"
    : > "${RESULTS_DIR}/results.log"
    local status=0
    run_standalone 2>&1 | tee -a "${RESULTS_DIR}/results.log" || status="${PIPESTATUS[0]}"
    log_message "standalone results: ${RESULTS_DIR}"
    return "${status}"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
