#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# Run one CLI invocation with the timing wrapper.  The wrapper is executed
# inside the container (docker exec overhead stays out of the timed window) and
# records wall time plus the child's peak RSS in a per-sample JSON file.
run_timed() {
    local scenario="$1" label="$2" args
    local directory="${RUNS_DIR}/${scenario}"
    mkdir -p "${directory}"
    args="$(scenario_args "${scenario}")" || return 1
    oc_container_exec_at "${PERF_WORK_DIR}" \
        python3 "${SCRIPT_DIR}/scripts/run_timed.py" \
        --json "${directory}/${label}.json" \
        --log "${directory}/${label}.log" \
        --timeout "${OC_TIMEOUT_SECONDS}" \
        -- "${OC_BIN}" ${args} >/dev/null 2>&1
}

write_raw_output() {
    local scenario label scenario_dir
    {
        printf '# opencode CLI raw output\n'
        printf '# generated: %s\n' "$(TZ=UTC-8 date '+%F %T')"
        printf '# reps: %s, warmup: %s\n' "${OC_REPS}" "${OC_WARMUP_REPS}"
        for scenario in "${OC_SCENARIOS[@]}"; do
            scenario_dir="${RUNS_DIR}/${scenario}"
            for label in $(for value in $(seq 1 "${OC_WARMUP_REPS}"); do printf 'warmup%s ' "${value}"; done) \
                $(for value in $(seq 1 "${OC_REPS}"); do printf 'rep%s ' "${value}"; done); do
                [[ -f "${scenario_dir}/${label}.log" ]] || continue
                printf '===== %s / %s =====\n' "${scenario}" "${label}"
                cat -- "${scenario_dir}/${label}.log"
            done
        done
    } > "${RESULTS_DIR}/raw-output.log"
}

verify_samples() {
    local scenario label directory
    for scenario in "${OC_SCENARIOS[@]}"; do
        directory="${RUNS_DIR}/${scenario}"
        for label in $(for value in $(seq 1 "${OC_WARMUP_REPS}"); do printf 'warmup%s ' "${value}"; done); do
            [[ -f "${directory}/${label}.json" ]] || {
                log_message "ERROR: missing warmup sample ${scenario}/${label}.json"
                return 50
            }
        done
        for label in $(for value in $(seq 1 "${OC_REPS}"); do printf 'rep%s ' "${value}"; done); do
            [[ -f "${directory}/${label}.json" ]] || {
                log_message "ERROR: missing measured sample ${scenario}/${label}.json"
                return 50
            }
        done
    done
    return 0
}

run_opencode_benchmarks() {
    local scenario rep
    initialize_runtime || return $?
    check_oc_container || return 50
    oc_container_exec test -x "${OC_BIN}" || {
        log_message "ERROR: opencode binary is unavailable in the container: ${OC_BIN}"
        return 50
    }
    rm -rf -- "${RUNS_DIR}"
    mkdir -p "${RUNS_DIR}"

    for scenario in "${OC_SCENARIOS[@]}"; do
        log_message "scenario ${scenario}: warmup (${OC_WARMUP_REPS} run(s))"
        for rep in $(seq 1 "${OC_WARMUP_REPS}"); do
            run_timed "${scenario}" "warmup${rep}" || return 50
        done
        log_message "scenario ${scenario}: ${OC_REPS} measured repetition(s)"
        for rep in $(seq 1 "${OC_REPS}"); do
            run_timed "${scenario}" "rep${rep}" || return 50
        done
    done

    write_raw_output
    verify_samples || return 50

    log_message "aggregating ${OC_REPS} repetition(s) per scenario"
    python3 "${SCRIPT_DIR}/scripts/results/parse_benchmark.py" \
        --runs "${RUNS_DIR}" \
        --output "${RESULTS_DIR}/benchmark_opencode.json" \
        --reps "${OC_REPS}" \
        --warmup-reps "${OC_WARMUP_REPS}" \
        --version "${SOFTWARE_VERSION}" || {
        log_message "ERROR: opencode result parser failed; the measurement set is incomplete or invalid"
        return 50
    }
    log_message "opencode benchmark results written to ${RESULTS_DIR}/benchmark_opencode.json"
}
