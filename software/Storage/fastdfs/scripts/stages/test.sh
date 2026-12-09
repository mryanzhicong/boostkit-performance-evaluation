#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"


run_upstream_suite() {
    local tracker_addr combined raw
    tracker_addr="$(fastdfs_tracker_addr)"
    combined="${RESULTS_DIR}/benchmark_fastdfs_combined.json"
    raw="${RESULTS_DIR}/benchmark_fastdfs_raw.log"
    : > "${raw}" || return 40
    rm -f "${combined}"

    log_message "running the suite as ${FASTDFS_SUITE_PROCESSES} single-threaded processes per benchmark"
    local -a reset_args=()
    if [[ "${FASTDFS_RESET_BETWEEN_BENCHMARKS:-0}" == "1" ]]; then
        reset_args+=(--reset-command "bash '${SCRIPT_DIR}/scripts/results/reset_storage.sh' '${FASTDFS_CONTAINER_NAME}' '${CONF_DIR}' '${STORAGE_DATA}'")
    fi
    local -a quick_args=()
    if [[ "${FASTDFS_SUITE_QUICK:-0}" == "1" ]]; then
        quick_args+=(--quick)
        log_message "WARNING: FASTDFS_SUITE_QUICK=1 runs the smoke workload, not the formal matrix"
    fi
    python3 "${SCRIPT_DIR}/scripts/results/run_parallel_suite.py" \
        --exec-prefix "docker exec ${FASTDFS_CONTAINER_NAME}" \
        --binary-dir "${BENCHMARK_DIR}" \
        --tracker "${tracker_addr}" \
        --processes "${FASTDFS_SUITE_PROCESSES}" \
        "${reset_args[@]}" \
        "${quick_args[@]}" \
        --output "${combined}" 2>&1 | tee -a "${raw}"
    local status="${PIPESTATUS[0]}"
    if [[ "${status}" -ne 0 ]]; then
        log_message "ERROR: the benchmark suite failed with exit code ${status}"
        return 40
    fi
    [[ -s "${combined}" ]] || {
        log_message "ERROR: the suite did not produce ${combined}"
        return 40
    }
    log_message "benchmark suite finished; combined result at ${combined}"
}

collect_suite_artifacts() {
    local raw_dir="${RESULTS_DIR}/raw"
    if [[ -d "${BENCHMARK_DIR}/results" ]]; then
        mkdir -p "${raw_dir}" || return 40
        cp -a "${BENCHMARK_DIR}/results/." "${raw_dir}/" || {
            log_message "ERROR: failed to copy the per-benchmark JSON results"
            return 40
        }
    fi
    if ! python3 "${SCRIPT_DIR}/scripts/results/check_suite.py" "${RESULTS_DIR}/benchmark_fastdfs_combined.json"; then
        log_message "ERROR: the combined result does not contain all six benchmarks"
        return 40
    fi
    python3 "${BENCHMARK_DIR}/scripts/generate_report.py" \
        --input "${RESULTS_DIR}/benchmark_fastdfs_combined.json" \
        --output "${RESULTS_DIR}/fastdfs_report.html" || {
        log_message "ERROR: failed to generate the HTML report"
        return 40
    }
}

run_fastdfs_benchmarks() {
    initialize_runtime || return $?
    check_fastdfs_container || return $?
    [[ -x "${BENCHMARK_DIR}/benchmark_upload" ]] || {
        log_message "ERROR: benchmark binaries are missing in ${BENCHMARK_DIR}"
        return 40
    }
    run_upstream_suite || return $?
    collect_suite_artifacts || return $?
    python3 "${SCRIPT_DIR}/scripts/results/parse_fastdfs.py" \
        --input "${RESULTS_DIR}/benchmark_fastdfs_combined.json" \
        --output "${RESULTS_DIR}/benchmark_fastdfs.json" || {
        log_message "ERROR: failed to parse the combined benchmark result"
        return 40
    }
    log_message "FastDFS benchmark finished; metrics written to ${RESULTS_DIR}/benchmark_fastdfs.json"
}
