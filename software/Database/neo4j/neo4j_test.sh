#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/scripts/builders/dispatch.sh"
source "${SCRIPT_DIR}/scripts/stages/start.sh"
source "${SCRIPT_DIR}/scripts/stages/test.sh"
source "${SCRIPT_DIR}/scripts/stages/stop.sh"

finish_neo4j() {
    local status="$1" cleanup=0
    trap - EXIT
    stop_neo4j_runtime || cleanup=$?
    if [[ "${cleanup}" == 0 && "${owns_work}" == 1 && "${keep_work}" == 0 ]]; then
        rm -rf -- "${PERF_WORK_DIR}" || cleanup=70
    fi
    python3 "${SCRIPT_DIR}/scripts/results/standalone_runtime.py" "${RESULTS_DIR}" "${SOFTWARE_VERSION}" \
        "${EXPECTED_ARCH}" "${PERF_RUN_ID}" "${status}" "${cleanup}" "${failed_stage}" || { [[ "${status}" != 0 ]] || status=60; }
    [[ "${status}" == 0 ]] || exit "${status}"
    exit "${cleanup}"
}

main() {
    owns_work=0
    keep_work=0
    failed_stage=build
    while (($#)); do
        case "$1" in
            --version) [[ $# -ge 2 ]] || return 10; SOFTWARE_VERSION="$2"; shift 2 ;;
            --variant) [[ $# -ge 2 ]] || return 10; PERF_VARIANT="$2"; shift 2 ;;
            --results-dir) [[ $# -ge 2 ]] || return 10; RESULTS_DIR="$2"; shift 2 ;;
            --keep-workdir) keep_work=1; shift ;;
            --help|-h)
                printf 'Usage: %s [--version 4.4.24] [--variant base|optimized] --results-dir DIR [--keep-workdir]\n' "$0"
                return 0 ;;
            *) neo4j_error "invalid option: $1"; return 10 ;;
        esac
    done
    if [[ "${PERF_VARIANT}" == optimized ]]; then
        source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
        build_neo4j_optimized
        return $?
    fi
    PERF_RUN_ID="${PERF_RUN_ID:-local-$(date -u '+%Y%m%dT%H%M%SZ')-$$}"
    RESULTS_DIR="$(realpath -m -- "${RESULTS_DIR:?--results-dir is required}")" || return 10
    if [[ -d "${RESULTS_DIR}" && -n "$(find "${RESULTS_DIR}" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
        neo4j_error 'result directory must be empty'; return 10
    fi
    if [[ -z "${PERF_WORK_DIR:-}" ]]; then
        PERF_WORK_DIR="$(mktemp -d /tmp/boostkit-neo4j.XXXXXXXX)" || return 10
        owns_work=1
    elif [[ -e "${PERF_WORK_DIR}" && -n "$(find "${PERF_WORK_DIR}" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
        neo4j_error 'work directory must be empty'; return 10
    fi
    if ! neo4j_paths; then
        [[ "${owns_work}" != 1 ]] || rmdir -- "${PERF_WORK_DIR}"
        return 10
    fi
    trap 'finish_neo4j "$?"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    mkdir -p -- "${RESULTS_DIR}" || return 10
    build_neo4j || return $?
    failed_stage=start
    start_neo4j_runtime || return $?
    failed_stage=test
    run_neo4j_benchmarks || return $?
    failed_stage=""
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then main "$@"; fi
