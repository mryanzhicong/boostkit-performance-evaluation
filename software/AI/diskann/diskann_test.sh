#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/scripts/builders/dispatch.sh"
source "${SCRIPT_DIR}/scripts/stages/start.sh"
source "${SCRIPT_DIR}/scripts/stages/test.sh"
source "${SCRIPT_DIR}/scripts/stages/stop.sh"

standalone_runtime() {
    python3 "${SCRIPT_DIR}/scripts/results/standalone_runtime.py" "$@"
}

cleanup_standalone_workdir() {
    if [[ "${STANDALONE_KEEP_WORK_DIR}" -eq 1 ]]; then
        log_message "keeping standalone work directory: ${PERF_WORK_DIR}"
        return 0
    fi
    if [[ "${STANDALONE_OWNS_WORK_DIR}" -ne 1 ]]; then
        log_message "external work directory was not removed: ${PERF_WORK_DIR}"
        return 0
    fi
    case "${PERF_WORK_DIR}" in
        */.perf-work/diskann/*) ;;
        *)
            log_message "ERROR: refusing to clean unexpected work directory: ${PERF_WORK_DIR}"
            return 70
            ;;
    esac
    if [[ -d "${PERF_WORK_DIR}" ]]; then
        rm -rf -- "${PERF_WORK_DIR}" || return 70
    fi
    log_message "cleaned standalone work directory: ${PERF_WORK_DIR}"
}

emergency_cleanup() {
    set +e
    if [[ "${STANDALONE_STOP_DONE}" -ne 1 ]]; then
        stop_diskann_runtime
    fi
    if [[ "${STANDALONE_CLEANUP_DONE}" -ne 1 ]]; then
        cleanup_standalone_workdir
    fi
}

run_standalone() {
    local stage_status=0 failed_stage="" cleanup_status="passed" finalize_status=0
    diskann_configure_paths || return $?
    mkdir -p "${RESULTS_DIR}" || return $?
    : > "${RESULTS_DIR}/results.log"
    STANDALONE_STOP_DONE=0
    STANDALONE_CLEANUP_DONE=0
    trap emergency_cleanup EXIT
    diskann_initialize_runtime || return $?

    if ! standalone_runtime system "${RESULTS_DIR}/system_info.json"; then
        stage_status=$?; failed_stage="prepare"
    fi
    if [[ "${stage_status}" -eq 0 ]] && ! standalone_runtime runtime "${RESULTS_DIR}/runtime_before.json"; then
        stage_status=$?; failed_stage="prepare"
    fi
    if [[ "${stage_status}" -eq 0 ]] && ! build_diskann; then
        stage_status=$?; failed_stage="build"
    fi
    if [[ "${stage_status}" -eq 0 ]] && ! standalone_runtime build-info \
        "${RESULTS_DIR}/build_info.json" "${SOFTWARE_VERSION}" \
        "${PERF_ACTUAL_VERSION_FILE}" "$(diskann_arch "${EXPECTED_ARCH}")" "${PERF_RUN_ID}"; then
        stage_status=$?; failed_stage="build"
    fi
    if [[ "${stage_status}" -eq 0 ]] && ! start_diskann_runtime; then
        stage_status=$?; failed_stage="start"
    fi
    if [[ "${stage_status}" -eq 0 ]] && ! run_diskann_benchmarks; then
        stage_status=$?; failed_stage="test"
    fi

    if ! stop_diskann_runtime; then
        cleanup_status="failed"
    fi
    STANDALONE_STOP_DONE=1
    if ! standalone_runtime runtime "${RESULTS_DIR}/runtime_after.json"; then
        cleanup_status="failed"
    fi
    if ! cleanup_standalone_workdir; then
        cleanup_status="failed"
    fi
    STANDALONE_CLEANUP_DONE=1
    trap - EXIT

    if ! standalone_runtime finalize \
        "${RESULTS_DIR}" "${SOFTWARE_VERSION}" "$(diskann_arch "${EXPECTED_ARCH}")" \
        "${PERF_RUN_ID}" "$([[ ${stage_status} -eq 0 ]] && echo passed || echo failed)" \
        "${cleanup_status}" "${failed_stage}"; then
        finalize_status=$?
    fi
    [[ "${stage_status}" -eq 0 ]] || return "${stage_status}"
    [[ "${cleanup_status}" == "passed" ]] || return 70
    return "${finalize_status}"
}

usage() {
    cat <<USAGE
Usage: $(basename "$0") [OPTIONS]

Build DiskANN 0.7.0 with the pinned Kunpeng patch, build the SIFT1M disk index,
run five measured search repetitions, and write the framework-compatible
results.

Options:
  --version VERSION       DiskANN version (default: ${SOFTWARE_VERSION})
  --variant VARIANT       base or optimized (default: base)
  --results-dir DIR       Persistent result directory
  --keep-workdir          Keep the isolated work directory for debugging
  -h, --help              Show this help

Environment overrides: SOFTWARE_VERSION,
PERF_VARIANT, PERF_WORK_DIR, RESULTS_DIR, PERF_REPS, DISKANN_OFFLINE_DIR,
DISKANN_DATA_ROOT, PERF_PROXY.
USAGE
}

main() {
    while [[ "$#" -gt 0 ]]; do
        case "$1" in
            --version) SOFTWARE_VERSION="$2"; shift 2 ;;
            --variant) PERF_VARIANT="$2"; shift 2 ;;
            --results-dir) RESULTS_DIR="$2"; shift 2 ;;
            --keep-workdir) STANDALONE_KEEP_WORK_DIR=1; shift ;;
            -h|--help) usage; return 0 ;;
            *) log_message "ERROR: unsupported option: $1"; usage; return 10 ;;
        esac
    done
    diskann_configure_paths || return $?
    mkdir -p "${RESULTS_DIR}" || return $?
    local pipeline_status=0
    set +e
    run_standalone 2>&1 | tee -a "${RESULTS_DIR}/results.log"
    pipeline_status="${PIPESTATUS[0]}"
    set -e
    log_message "standalone results: ${RESULTS_DIR}"
    return "${pipeline_status}"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
