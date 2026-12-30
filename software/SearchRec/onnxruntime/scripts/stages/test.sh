#!/usr/bin/env bash
# ==============================================================================
# onnxruntime test stage -- measure 2 models x 3 batch sizes, then parse.
# ==============================================================================
# The timed driver runs inside the container, pinned to the same CPU slice, and
# writes every sample under ${RUNS_DIR}.  The strict parser stays on the host and
# turns the raw JSON into results.json; a missing sample fails the stage instead
# of producing a partial report.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

onnx_require_empty_runs_dir() {
    if [[ -d "${RUNS_DIR}" ]] && [[ -n "$(find "${RUNS_DIR}" -mindepth 1 -print -quit)" ]]; then
        log_message "ERROR: sample directory is not empty: ${RUNS_DIR}"
        return 50
    fi
    if [[ -e "${BENCH_RAW_JSON}" ]]; then
        log_message "ERROR: raw benchmark file already exists: ${BENCH_RAW_JSON}"
        return 50
    fi
}

run_onnxruntime_benchmarks() {
    initialize_runtime || return $?
    check_onnxruntime_container || return $?
    onnx_configure_cpu_set || return $?
    onnx_verify_models || return 40
    onnx_require_empty_runs_dir || return $?

    local -a env_vars=()
    mapfile -t env_vars < <(onnx_measurement_env "${PERF_WORK_DIR}/home")

    local scenarios model_count batch_count
    scenarios="$(onnx_scenarios)"
    model_count="$(grep -c . <<<"${scenarios}")"
    batch_count="${#ONNX_BATCH_SIZES[@]}"
    log_message "measuring ${model_count} scenarios (${#ONNX_MODELS[@]} models x ${batch_count} batch sizes), ${PERF_WARMUPS} warm-up + ${PERF_REPS} samples x ${ONNX_INFERENCES} inferences"

    onnxruntime_container_exec env "${env_vars[@]}" "PYTHONPATH=${ONNX_PYDEPS_DIR}" python3 \
        "${SCRIPT_DIR}/scripts/bench/benchmark.py" \
        --models-dir "${MODELS_DIR}" \
        --runs-dir "${RUNS_DIR}" \
        --raw-json "${BENCH_RAW_JSON}" \
        --models "$(IFS=,; echo "${ONNX_MODELS[*]}")" \
        --batch-sizes "$(IFS=,; echo "${ONNX_BATCH_SIZES[*]}")" \
        --reps "${PERF_REPS}" \
        --warmups "${PERF_WARMUPS}" \
        --inferences "${ONNX_INFERENCES}" \
        --chunk "${ONNX_CHUNK}" \
        --seed "${ONNX_SEED}" \
        --intra-threads "${ONNX_INTRA_THREADS}" \
        --inter-threads "${ONNX_INTER_THREADS}" \
        --architecture "${EXPECTED_ARCH}" \
        --version "${SOFTWARE_VERSION}" \
        --cpu-list "${ONNX_CPU_LIST}" \
        --cores "${ONNX_CORES}" \
        --threads "${ONNX_THREADS}" || {
        log_message "ERROR: the onnxruntime benchmark driver failed"
        return 50
    }

    log_message "parsing ${BENCH_RAW_JSON} on the host"
    python3 "${SCRIPT_DIR}/scripts/results/parse_benchmark.py" \
        "${BENCH_RAW_JSON}" "${BENCH_RESULT_JSON}" \
        --reps "${PERF_REPS}" --version "${SOFTWARE_VERSION}" || {
        log_message "ERROR: result validation failed"
        return 60
    }
    if [[ ! -s "${BENCH_RESULT_JSON}" ]]; then
        log_message "ERROR: results.json was not written"
        return 60
    fi
    log_message "test stage finished: $(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["summary"]["metric_count"], "metrics,", d["summary"]["total_samples"], "samples")' "${BENCH_RESULT_JSON}")"
}
