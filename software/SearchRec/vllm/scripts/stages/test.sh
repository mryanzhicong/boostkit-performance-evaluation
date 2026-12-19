#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# Run one harness invocation with the timing wrapper.  The wrapper is executed
# inside the container (docker exec overhead stays out of the timed window);
# the harness records tokens and rate in its own JSON file.
run_timed() {
    local scenario="$1" label="$2"
    local directory="${RUNS_DIR}/${scenario}"
    mkdir -p "${directory}"
    vl_container_exec_at "${PERF_WORK_DIR}" \
        env HF_HOME="${PERF_WORK_DIR}/hf-cache" \
        VLLM_CPU_KVCACHE_SPACE="${VL_CPU_KVCACHE_SPACE}" \
        python3 "${SCRIPT_DIR}/scripts/run_timed.py" \
        --json "${directory}/${label}.json" \
        --log "${directory}/${label}.log" \
        --timeout "${VL_TIMEOUT_SECONDS}" \
        -- "${VL_PY_BIN}" "${SCRIPT_DIR}/scripts/bench_vllm.py" \
            --scenario "${scenario}" \
            --model "${VL_MODEL_REPO}" \
            --revision "${VL_MODEL_REVISION}" \
            --json "${directory}/${label}.harness.json" \
        >/dev/null 2>&1
}

write_raw_output() {
    local scenario label scenario_dir
    {
        printf '# vllm offline generation raw output\n'
        printf '# generated: %s\n' "$(TZ=UTC-8 date '+%F %T')"
        printf '# reps: %s, warmup: %s\n' "${VL_REPS}" "${VL_WARMUP_REPS}"
        for scenario in "${VL_SCENARIOS[@]}"; do
            scenario_dir="${RUNS_DIR}/${scenario}"
            for label in $(for value in $(seq 1 "${VL_WARMUP_REPS}"); do printf 'warmup%s ' "${value}"; done) \
                $(for value in $(seq 1 "${VL_REPS}"); do printf 'rep%s ' "${value}"; done); do
                [[ -f "${scenario_dir}/${label}.log" ]] || continue
                printf '===== %s / %s =====\n' "${scenario}" "${label}"
                cat -- "${scenario_dir}/${label}.log"
            done
        done
    } > "${RESULTS_DIR}/raw-output.log"
}

verify_samples() {
    local scenario label directory
    for scenario in "${VL_SCENARIOS[@]}"; do
        directory="${RUNS_DIR}/${scenario}"
        for label in $(for value in $(seq 1 "${VL_WARMUP_REPS}"); do printf 'warmup%s ' "${value}"; done); do
            [[ -f "${directory}/${label}.json" ]] || {
                log_message "ERROR: missing warmup sample ${scenario}/${label}.json"
                return 50
            }
        done
        for label in $(for value in $(seq 1 "${VL_REPS}"); do printf 'rep%s ' "${value}"; done); do
            [[ -f "${directory}/${label}.json" ]] || {
                log_message "ERROR: missing measured sample ${scenario}/${label}.json"
                return 50
            }
        done
    done
    return 0
}

run_vllm_benchmarks() {
    local scenario rep
    initialize_runtime || return $?
    check_vl_container || return 50
    vl_container_exec test -d "${PERF_WORK_DIR}/hf-cache" || {
        log_message "ERROR: the model cache directory is missing: ${PERF_WORK_DIR}/hf-cache"
        return 50
    }
    rm -rf -- "${RUNS_DIR}"
    mkdir -p "${RUNS_DIR}"

    for scenario in "${VL_SCENARIOS[@]}"; do
        log_message "scenario ${scenario}: warmup (${VL_WARMUP_REPS} run(s))"
        for rep in $(seq 1 "${VL_WARMUP_REPS}"); do
            run_timed "${scenario}" "warmup${rep}" || return 50
        done
        log_message "scenario ${scenario}: ${VL_REPS} measured repetition(s)"
        for rep in $(seq 1 "${VL_REPS}"); do
            run_timed "${scenario}" "rep${rep}" || return 50
        done
    done

    write_raw_output
    verify_samples || return 50

    log_message "aggregating ${VL_REPS} repetition(s) per scenario"
    python3 "${SCRIPT_DIR}/scripts/results/parse_benchmark.py" \
        --runs "${RUNS_DIR}" \
        --output "${RESULTS_DIR}/benchmark_vllm.json" \
        --reps "${VL_REPS}" \
        --warmup-reps "${VL_WARMUP_REPS}" \
        --model "${VL_MODEL_REPO}" \
        --revision "${VL_MODEL_REVISION}" || {
        log_message "ERROR: vllm result parser failed; the measurement set is incomplete or invalid"
        return 50
    }
    log_message "vllm benchmark results written to ${RESULTS_DIR}/benchmark_vllm.json"
}
