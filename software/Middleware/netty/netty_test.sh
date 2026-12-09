#!/usr/bin/env bash
set -euo pipefail

CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${CASE_DIR}/scripts/builders/dispatch.sh"
source "${CASE_DIR}/scripts/stages/start.sh"
source "${CASE_DIR}/scripts/stages/test.sh"
source "${CASE_DIR}/scripts/stages/stop.sh"

usage() {
    printf 'Usage: %s [--version 4.2.21.Final] [--variant base|optimized] [--results-dir DIR] [--keep-workdir] [--smoke]\n' "$(basename "$0")"
}

finish_netty() {
    local status="$1" cleanup_status=0 report_status=0 actual_version=""
    trap - EXIT
    stop_netty_runtime || cleanup_status=$?
    if [[ -f "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        actual_version="$(cat -- "${PERF_ACTUAL_VERSION_FILE}")" || report_status=$?
    fi
    if [[ "${cleanup_status}" == 0 && "${OWNS_WORK_DIR}" == 1 && "${KEEP_WORK_DIR}" == 0 ]]; then
        rm -rf -- "${PERF_WORK_DIR}" || cleanup_status=70
    fi
    python3 "${CASE_DIR}/scripts/results/standalone_runtime.py" "${RESULTS_DIR}" \
        "${SOFTWARE_VERSION}" "${actual_version}" "${EXPECTED_ARCH}" "${PERF_RUN_ID}" \
        "${status}" "${cleanup_status}" "${FAILED_STAGE}" || report_status=$?
    if [[ "${status}" != 0 ]]; then
        exit "${status}"
    fi
    if [[ "${cleanup_status}" != 0 ]]; then
        exit "${cleanup_status}"
    fi
    exit "${report_status}"
}

main() {
    local profile=formal
    KEEP_WORK_DIR=0
    OWNS_WORK_DIR=0
    while (($#)); do
        case "$1" in
            --version) [[ $# -ge 2 ]] || return 10; SOFTWARE_VERSION="$2"; shift 2 ;;
            --variant) [[ $# -ge 2 ]] || return 10; PERF_VARIANT="$2"; shift 2 ;;
            --results-dir) [[ $# -ge 2 ]] || return 10; RESULTS_DIR="$2"; shift 2 ;;
            --keep-workdir) KEEP_WORK_DIR=1; shift ;;
            --smoke) profile=smoke; shift ;;
            -h|--help) usage; return 0 ;;
            *) usage >&2; return 10 ;;
        esac
    done
    case "${PERF_VARIANT}" in
        base) ;;
        optimized) source "${CASE_DIR}/scripts/builders/optimized.sh"; build_netty_optimized; return $? ;;
        *) netty_error "invalid variant: ${PERF_VARIANT}"; return 10 ;;
    esac
    PERF_RUN_ID="${PERF_RUN_ID:-local-$(date -u '+%Y%m%dT%H%M%SZ')-$$}"
    RESULTS_DIR="${RESULTS_DIR:-${CASE_DIR}/results/${SOFTWARE_VERSION}/${PERF_RUN_ID}}"
    RESULTS_DIR="$(realpath -m -- "${RESULTS_DIR}")" || return $?
    if [[ -n "$(find "${RESULTS_DIR}" -mindepth 1 -maxdepth 1 -print -quit 2>/dev/null)" ]]; then
        netty_error "result directory is not empty: ${RESULTS_DIR}"; return 10
    fi
    if [[ -z "${PERF_WORK_DIR:-}" ]]; then
        PERF_WORK_DIR="$(mktemp -d /tmp/boostkit-netty.XXXXXXXX)" || return $?
        OWNS_WORK_DIR=1
    elif [[ -e "${PERF_WORK_DIR}/netty.cid" ]]; then
        netty_error 'work directory already has a container ID'; return 40
    fi
    if ! netty_paths; then
        if [[ "${OWNS_WORK_DIR}" == 1 ]]; then rmdir -- "${PERF_WORK_DIR}"; fi
        return 10
    fi
    mkdir -p -- "${RESULTS_DIR}" || return 20
    trap 'finish_netty "$?"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    FAILED_STAGE=build
    build_netty || return $?
    FAILED_STAGE=start
    start_netty_runtime || return $?
    FAILED_STAGE=test
    run_netty_benchmarks "${profile}" || return $?
    FAILED_STAGE=""
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
