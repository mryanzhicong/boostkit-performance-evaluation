#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

tomcat_run_round() {
    local concurrency="$1" requests="$2" output="$3"
    log_message "run ${output##*/}: concurrency=${concurrency}, requests=${requests}" || return 50
    tomcat_exec env LC_ALL=C timeout 120s ab -k -s 10 -n "${requests}" -c "${concurrency}" "${TOMCAT_URL}" \
        2>&1 | tee "${output}" || {
        tomcat_error "ApacheBench failed in ${output##*/}; see ${output}"
        return 50
    }
    log_message "complete ${output##*/}" || return 50
}

run_tomcat_benchmarks() {
    local concurrency warmup=2000 requests=20000 profile="${1:-formal}"
    local logs
    tomcat_paths && tomcat_check_running || return $?
    tomcat_probe || { tomcat_error 'Servlet health check failed'; return 50; }
    if [[ "${profile}" == smoke ]]; then
        warmup=64
        requests=128
    fi
    logs="${RESULTS_DIR}/ab"
    mkdir -p -- "${logs}" || return 50
    log_message "test ${profile} workload in container ${TOMCAT_CID}" || return 50
    for concurrency in 1 32; do
        tomcat_run_round "${concurrency}" "${warmup}" "${logs}/warmup-c${concurrency}.log" || return $?
        tomcat_run_round "${concurrency}" "${requests}" "${logs}/formal-c${concurrency}.log" || return $?
    done
    log_message 'validate ApacheBench results' || return 50
    python3 "${TOMCAT_CASE_DIR}/scripts/results/parse_benchmark.py" "${RESULTS_DIR}" "${profile}" "${warmup}" "${requests}" \
        2> "${RESULTS_DIR}/parser.stderr.log" || {
        tomcat_error "benchmark result validation failed; see ${RESULTS_DIR}/parser.stderr.log"
        cat -- "${RESULTS_DIR}/parser.stderr.log" >&2
        return 50
    }
}
