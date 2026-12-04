#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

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
    for concurrency in 1 32; do
        printf '[tomcat] concurrency=%s warmup=%s requests=%s profile=%s\n' "${concurrency}" "${warmup}" "${requests}" "${profile}"
        tomcat_exec env LC_ALL=C timeout 120s ab -k -s 10 -n "${warmup}" -c "${concurrency}" "${TOMCAT_URL}" \
            2>&1 | tee "${logs}/warmup-c${concurrency}.log" || return 50
        tomcat_exec env LC_ALL=C timeout 120s ab -k -s 10 -n "${requests}" -c "${concurrency}" "${TOMCAT_URL}" \
            2>&1 | tee "${logs}/formal-c${concurrency}.log" || return 50
    done
    python3 "${TOMCAT_CASE_DIR}/scripts/results/parse_benchmark.py" "${RESULTS_DIR}" "${profile}" "${warmup}" "${requests}"
}
