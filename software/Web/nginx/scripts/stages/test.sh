#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

RAW_LOG=""
WARMUP_LOG=""

run_wrk() {
    local duration="$1" latency_flag="$2" url="$3" output="$4"
    local -a args=(-t"${WRK_THREADS}" -c"${WRK_CONNECTIONS}" -d"${duration}")
    [[ -z "${latency_flag}" ]] || args+=("${latency_flag}")
    container_exec "${WRK_BIN}" "${args[@]}" "${url}" >> "${output}" 2>&1
}

verify_served_payloads() {
    local scenario file expected actual
    for scenario in bench_1k bench_64k; do
        file="$(nginx_scenario_file "${scenario}")" || return 10
        expected="$(nginx_scenario_bytes "${scenario}")" || return 10
        actual="$(curl --silent --show-error --max-time 5 --output /dev/null \
            --write-out '%{http_code} %{size_download}' "$(nginx_url "${file}")")" || {
            log_message "ERROR: cannot reach nginx for ${scenario}"
            return 40
        }
        if [[ "${actual}" != "200 ${expected}" ]]; then
            log_message "ERROR: ${scenario} returned '${actual}', expected '200 ${expected}'"
            return 40
        fi
    done
    log_message "verified both static payloads are served with the expected content length"
}

run_nginx_benchmarks() {
    local scenario file bytes duration marker
    initialize_runtime || return $?
    check_nginx_container || return $?
    [[ -x "${WRK_BIN}" ]] || {
        log_message "ERROR: wrk build artifact is unavailable: ${WRK_BIN}"
        return 40
    }
    verify_served_payloads || return $?

    RAW_LOG="${RESULTS_DIR}/benchmark_nginx_raw.log"
    WARMUP_LOG="${RESULTS_DIR}/benchmark_nginx_warmup.log"
    : > "${RAW_LOG}" || return 40
    : > "${WARMUP_LOG}" || return 40

    for scenario in bench_1k bench_64k; do
        file="$(nginx_scenario_file "${scenario}")" || return 10
        bytes="$(nginx_scenario_bytes "${scenario}")" || return 10
        duration="${WRK_DURATION_SECONDS}s"

        log_message "warmup: wrk ${WRK_WARMUP_SECONDS}s ${scenario} (discarded)"
        if ! run_wrk "${WRK_WARMUP_SECONDS}s" "" "$(nginx_url "${file}")" "${WARMUP_LOG}"; then
            log_message "ERROR: warmup benchmark failed for ${scenario}"
            return 40
        fi

        marker="===== scenario ${scenario} file=${file} bytes=${bytes} threads=${WRK_THREADS} connections=${WRK_CONNECTIONS} duration=${duration} ====="
        printf '%s\n' "${marker}" >> "${RAW_LOG}"
        log_message "formal: wrk -t${WRK_THREADS} -c${WRK_CONNECTIONS} -d${duration} --latency ${scenario}"
        if ! run_wrk "${duration}" "--latency" "$(nginx_url "${file}")" "${RAW_LOG}.part"; then
            log_message "ERROR: formal benchmark failed for ${scenario}"
            cat "${RAW_LOG}.part" >> "${RAW_LOG}" 2>/dev/null || true
            return 40
        fi
        cat "${RAW_LOG}.part" >> "${RAW_LOG}" || return 40
        rm -f "${RAW_LOG}.part"
        printf '===== end %s =====\n' "${scenario}" >> "${RAW_LOG}"
    done

    python3 "${SCRIPT_DIR}/scripts/results/parse_wrk.py" \
        --raw "${RAW_LOG}" \
        --output "${RESULTS_DIR}/benchmark_nginx.json" \
        --scenario "bench_1k=${NGINX_SMALL_FILE_BYTES}" \
        --scenario "bench_64k=${NGINX_LARGE_FILE_BYTES}" || {
        log_message "ERROR: failed to parse wrk output"
        return 40
    }
    log_message "nginx benchmark finished; metrics written to ${RESULTS_DIR}/benchmark_nginx.json"
}
