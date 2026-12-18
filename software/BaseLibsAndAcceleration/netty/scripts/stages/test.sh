#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

netty_run_round() {
    local concurrency="$1" requests="$2" output="$3"
    log_message "run ${output##*/}: concurrency=${concurrency}, requests=${requests}" || return 50
    netty_exec env LC_ALL=C timeout 120s "${PERF_WORK_DIR}/bombardier" --http1 \
        -p result -o json -l -m GET -t 10s -n "${requests}" -c "${concurrency}" "${NETTY_URL}" \
        > "${output}.json" 2> "${output}.stderr.log" || {
        netty_error "Bombardier failed in ${output##*/}; see ${output}.stderr.log"
        cat -- "${output}.stderr.log" >&2
        return 50
    }
    log_message "complete ${output##*/}" || return 50
}

run_netty_benchmarks() {
    local concurrency warmup=2000 requests=20000 profile="${1:-formal}" logs
    netty_paths && netty_check_running || return $?
    netty_probe || { netty_error 'Netty HTTP/1.1 health check failed'; return 50; }
    if [[ "${profile}" == smoke ]]; then
        warmup=64
        requests=128
    fi
    logs="${RESULTS_DIR}/bombardier"
    mkdir -p -- "${logs}" || return 50
    log_message "test ${profile} workload in container ${NETTY_CID}" || return 50
    for concurrency in 1 32; do
        netty_run_round "${concurrency}" "${warmup}" "${logs}/warmup-c${concurrency}" || return $?
        netty_run_round "${concurrency}" "${requests}" "${logs}/formal-c${concurrency}" || return $?
    done
    log_message 'validate Bombardier results' || return 50
    python3 "${NETTY_CASE_DIR}/scripts/results/parse_benchmark.py" "${RESULTS_DIR}" "${profile}" "${warmup}" "${requests}" 2> "${logs}/parser.stderr.log" || {
        netty_error "benchmark result validation failed; see ${logs}/parser.stderr.log"
        cat -- "${logs}/parser.stderr.log" >&2
        return 50
    }
}
