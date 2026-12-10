#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

diskann_run_search() {
    local log="$1" result_dir="$2"
    diskann_container_exec bash -c '
        set -e
        build_dir="$1"; data_dir="$2"; index_dir="$3"; log="$4"; result_dir="$5"
        threads="$6"; beamwidth="$7"; k="$8"; l_values="$9"
        rm -rf "${result_dir}"
        mkdir -p "${result_dir}"
        export OMP_NUM_THREADS="${threads}"
        "${build_dir}/apps/search_disk_index" \
            --data_type float --dist_fn l2 \
            --index_path_prefix "${index_dir}/sift_R64_L100" \
            --query_file "${data_dir}/sift_query.fbin" \
            --gt_file "${data_dir}/sift_query_learn_gt100" \
            -K "${k}" -L ${l_values} \
            --result_path "${result_dir}/" \
            -T "${threads}" -W "${beamwidth}" > "${log}" 2>&1
    ' _ "${DISKANN_BUILD_DIR}" "${DISKANN_DATA_DIR}" "${DISKANN_INDEX_DIR}" "${log}" \
        "${result_dir}" "${DISKANN_SEARCH_THREADS}" "${DISKANN_BEAMWIDTH}" "${DISKANN_K}" \
        "${DISKANN_L_VALUES}" || return 50
}

run_diskann_benchmarks() {
    diskann_configure_paths || return $?
    check_diskann_container || return $?
    local runs="${RESULTS_DIR}/runs/search"
    mkdir -p "${runs}" || return 40
    rm -f "${runs}"/warmup.log "${runs}"/rep*.log || true
    : > "${RESULTS_DIR}/raw-output.log"

    local warmup
    for ((warmup = 1; warmup <= DISKANN_WARMUPS; warmup++)); do
        log_message "warmup ${warmup}/${DISKANN_WARMUPS}"
        diskann_run_search "${runs}/warmup.log" "${runs}/warmup-result" || {
            log_message 'ERROR: warmup search failed'
            return 50
        }
    done

    local rep
    for ((rep = 1; rep <= PERF_REPS; rep++)); do
        log_message "measured repetition ${rep}/${PERF_REPS}"
        diskann_run_search "${runs}/rep${rep}.log" "${runs}/rep${rep}-result" || {
            log_message "ERROR: measured repetition ${rep} failed"
            return 50
        }
    done

    python3 "${SCRIPT_DIR}/scripts/results/parse_benchmark.py" \
        --runs-dir "${runs}" \
        --output "${RESULTS_DIR}/benchmark_result.json" \
        --raw-output "${RESULTS_DIR}/raw-output.log" \
        --version "${SOFTWARE_VERSION}" \
        --architecture "$(diskann_arch "${EXPECTED_ARCH}")" \
        --run-id "${PERF_RUN_ID}" \
        --variant "${PERF_VARIANT}" \
        --reps "${PERF_REPS}" \
        --warmups "${DISKANN_WARMUPS}" \
        --l-values "${DISKANN_L_VALUES}" \
        --k "${DISKANN_K}" || {
        log_message 'ERROR: strict result parsing failed'
        return 50
    }
    log_message 'all measured repetitions parsed successfully'
}
