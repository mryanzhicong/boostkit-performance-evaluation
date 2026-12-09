#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

run_milvus_benchmarks() {
    local raw_log="${RESULTS_DIR}/milvus_benchmark_raw.log"
    local actual_version bench_status=0 index_configs=""

    initialize_runtime || return $?
    check_milvus_container || return $?
    if [[ ! -f "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        log "ERROR: actual version file is missing"
        return 50
    fi
    actual_version="$(sed -n '1p' "${PERF_ACTUAL_VERSION_FILE}")" || return 50
    rm -f "${raw_log}" "${RESULTS_DIR}/benchmark_milvus.json"

    index_configs="$(milvus_index_configs_json)" || return $?
    log "running ann-benchmarks ${MILVUS_DATASET_NAME} baseline with indexes ${MILVUS_INDEX_TYPES} (parallelism ${MILVUS_THREADS})"
    "${MILVUS_VENV_PYTHON}" "${SCRIPT_DIR}/scripts/results/run_benchmark.py" \
        --data "${MILVUS_DATA_ROOT}/${MILVUS_DATASET_NAME}" \
        --results "${RESULTS_DIR}" \
        --index-configs "${index_configs}" \
        --parallelism "${MILVUS_THREADS}" \
        --reps "${MILVUS_MEASURED_ROUNDS}" \
        --warmup "${MILVUS_WARMUP_ROUNDS}" \
        --min-queries "${MILVUS_MIN_QUERIES}" \
        --max-base "${MILVUS_MAX_BASE}" \
        --version "${actual_version}" \
        --architecture "${EXPECTED_ARCH}" \
        --collection "${MILVUS_COLLECTION_NAME}" \
        --host 127.0.0.1 \
        --port "${MILVUS_SERVICE_PORT}" \
        > "${raw_log}" 2>&1
    bench_status=$?
    if [[ "${bench_status}" -ne 0 ]]; then
        log "ERROR: Milvus benchmark failed (exit ${bench_status}); see ${raw_log}"
        tail -40 "${raw_log}" || true
        return "${bench_status}"
    fi
    if [[ ! -s "${RESULTS_DIR}/benchmark_milvus.json" ]]; then
        log "ERROR: benchmark result was not produced"
        return 50
    fi
    if ! python3 "${SCRIPT_DIR}/scripts/results/parse_benchmark.py" \
        --input "${RESULTS_DIR}/benchmark_milvus.json" \
        --expected-threads "${MILVUS_THREADS}" \
        --expected-indexes "${MILVUS_INDEX_TYPES}" \
        --expected-reps "${MILVUS_MEASURED_ROUNDS}" \
        --recall-target 0.95 \
        --summary "${RESULTS_DIR}/milvus_metrics_summary.txt" \
        >> "${raw_log}" 2>&1; then
        log "ERROR: benchmark result validation failed; see ${raw_log}"
        tail -20 "${raw_log}" || true
        return 60
    fi
    log "benchmark result written to benchmark_milvus.json"
}
