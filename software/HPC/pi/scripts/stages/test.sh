#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# Run one upstream invocation with the timing wrapper.  The wrapper is executed
# inside the container (so docker exec overhead stays out of the timed window)
# and records wall time plus the child's peak RSS in a per-sample JSON file.
run_timed() {
    local scenario="$1" label="$2"
    local directory="${RUNS_DIR}/${scenario}" digits
    mkdir -p "${directory}/${label}.d"
    digits="$(scenario_digits "${scenario}")" || return 1
    pi_container_exec_at "${directory}/${label}.d" \
        python3 "${SCRIPT_DIR}/scripts/run_timed.py" \
        --json "${directory}/${label}.json" \
        --log "${directory}/${label}.log" \
        --timeout "${PI_TIMEOUT_SECONDS}" \
        -- "${PI_BIN}" "${digits}" >/dev/null 2>&1
}

write_raw_output() {
    local scenario label scenario_dir
    {
        printf '# SuperPI pi_css5 raw output\n'
        printf '# generated: %s\n' "$(TZ=UTC-8 date '+%F %T')"
        printf '# reps: %s, warmup: %s\n' "${PI_REPS}" "${PI_WARMUP_REPS}"
        for scenario in "${PI_SCENARIOS[@]}"; do
            scenario_dir="${RUNS_DIR}/${scenario}"
            for label in $(for value in $(seq 1 "${PI_WARMUP_REPS}"); do printf 'warmup%s ' "${value}"; done) \
                $(for value in $(seq 1 "${PI_REPS}"); do printf 'rep%s ' "${value}"; done); do
                [[ -f "${scenario_dir}/${label}.log" ]] || continue
                printf '===== %s / %s =====\n' "${scenario}" "${label}"
                cat -- "${scenario_dir}/${label}.log"
            done
        done
    } > "${RESULTS_DIR}/raw-output.log"
}

verify_samples() {
    local scenario label directory
    for scenario in "${PI_SCENARIOS[@]}"; do
        directory="${RUNS_DIR}/${scenario}"
        for label in $(for value in $(seq 1 "${PI_WARMUP_REPS}"); do printf 'warmup%s ' "${value}"; done); do
            [[ -f "${directory}/${label}.json" ]] || {
                log_message "ERROR: missing warmup sample ${scenario}/${label}.json"
                return 50
            }
        done
        for label in $(for value in $(seq 1 "${PI_REPS}"); do printf 'rep%s ' "${value}"; done); do
            [[ -f "${directory}/${label}.json" ]] || {
                log_message "ERROR: missing measured sample ${scenario}/${label}.json"
                return 50
            }
        done
    done
    return 0
}

run_pi_benchmarks() {
    local scenario rep
    initialize_runtime || return $?
    check_pi_container || return 50
    pi_container_exec test -x "${PI_BIN}" || {
        log_message "ERROR: pi_css5 is unavailable in the container: ${PI_BIN}"
        return 50
    }
    rm -rf -- "${RUNS_DIR}"
    mkdir -p "${RUNS_DIR}"

    for scenario in "${PI_SCENARIOS[@]}"; do
        log_message "scenario ${scenario}: warmup (${PI_WARMUP_REPS} run(s))"
        for rep in $(seq 1 "${PI_WARMUP_REPS}"); do
            run_timed "${scenario}" "warmup${rep}" || return 50
        done
        log_message "scenario ${scenario}: ${PI_REPS} measured repetition(s)"
        for rep in $(seq 1 "${PI_REPS}"); do
            run_timed "${scenario}" "rep${rep}" || return 50
        done
    done

    write_raw_output
    verify_samples || return 50

    log_message "aggregating ${PI_REPS} repetition(s) per scenario"
    python3 "${SCRIPT_DIR}/scripts/results/parse_benchmark.py" \
        --runs "${RUNS_DIR}" \
        --output "${RESULTS_DIR}/benchmark_pi.json" \
        --reps "${PI_REPS}" \
        --warmup-reps "${PI_WARMUP_REPS}" || {
        log_message "ERROR: SuperPI result parser failed; the measurement set is incomplete or invalid"
        return 50
    }
    log_message "SuperPI benchmark results written to ${RESULTS_DIR}/benchmark_pi.json"
}
