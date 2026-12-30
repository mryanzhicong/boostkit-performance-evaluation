#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# Run one upstream bench/core command with the timing wrapper.  The wrapper is
# executed inside the container (docker exec overhead stays out of the timed
# window) and records wall time plus the child's peak RSS.
run_timed() {
    local scenario="$1" label="$2" command_line
    local directory="${RUNS_DIR}/${scenario}"
    mkdir -p "${directory}"
    command_line="$(scenario_command "${scenario}")" || return 1
    or_container_exec_at "${PERF_WORK_DIR}" \
        python3 "${SCRIPT_DIR}/scripts/run_timed.py" \
        --json "${directory}/${label}.json" \
        --log "${directory}/${label}.log" \
        --timeout "${OR_TIMEOUT_SECONDS}" \
        -- java -Xmx4g -jar "${OR_UBER_JAR}" ${command_line} >/dev/null 2>&1
}

write_raw_output() {
    local scenario label scenario_dir
    {
        printf '# apache/orc bench/core raw output\n'
        printf '# generated: %s\n' "$(TZ=UTC-8 date '+%F %T')"
        printf '# reps: %s, warmup: %s\n' "${OR_REPS}" "${OR_WARMUP_REPS}"
        for scenario in "${OR_SCENARIOS[@]}"; do
            scenario_dir="${RUNS_DIR}/${scenario}"
            for label in $(for value in $(seq 1 "${OR_WARMUP_REPS}"); do printf 'warmup%s ' "${value}"; done) \
                $(for value in $(seq 1 "${OR_REPS}"); do printf 'rep%s ' "${value}"; done); do
                [[ -f "${scenario_dir}/${label}.log" ]] || continue
                printf '===== %s / %s =====\n' "${scenario}" "${label}"
                cat -- "${scenario_dir}/${label}.log"
            done
        done
    } > "${RESULTS_DIR}/raw-output.log"
}

verify_samples() {
    local scenario label directory
    for scenario in "${OR_SCENARIOS[@]}"; do
        directory="${RUNS_DIR}/${scenario}"
        for label in $(for value in $(seq 1 "${OR_WARMUP_REPS}"); do printf 'warmup%s ' "${value}"; done); do
            [[ -f "${directory}/${label}.json" ]] || {
                log_message "ERROR: missing warmup sample ${scenario}/${label}.json"
                return 50
            }
        done
        for label in $(for value in $(seq 1 "${OR_REPS}"); do printf 'rep%s ' "${value}"; done); do
            [[ -f "${directory}/${label}.json" ]] || {
                log_message "ERROR: missing measured sample ${scenario}/${label}.json"
                return 50
            }
        done
    done
    return 0
}

run_orc_benchmarks() {
    local scenario rep
    initialize_runtime || return $?
    check_or_container || return 50
    or_container_exec test -f "${OR_UBER_JAR}" || {
        log_message "ERROR: the bench/core uber jar is unavailable in the container: ${OR_UBER_JAR}"
        return 50
    }
    rm -rf -- "${RUNS_DIR}"
    mkdir -p "${RUNS_DIR}"

    for scenario in "${OR_SCENARIOS[@]}"; do
        log_message "scenario ${scenario}: warmup (${OR_WARMUP_REPS} run(s))"
        for rep in $(seq 1 "${OR_WARMUP_REPS}"); do
            run_timed "${scenario}" "warmup${rep}" || return 50
        done
        log_message "scenario ${scenario}: ${OR_REPS} measured repetition(s)"
        for rep in $(seq 1 "${OR_REPS}"); do
            run_timed "${scenario}" "rep${rep}" || return 50
        done
    done

    write_raw_output
    verify_samples || return 50

    log_message "aggregating ${OR_REPS} repetition(s) per scenario"
    python3 "${SCRIPT_DIR}/scripts/results/parse_benchmark.py" \
        --runs "${RUNS_DIR}" \
        --output "${RESULTS_DIR}/benchmark_orc.json" \
        --reps "${OR_REPS}" \
        --warmup-reps "${OR_WARMUP_REPS}" \
        --rows "${OR_DATA_ROWS}" || {
        log_message "ERROR: orc result parser failed; the measurement set is incomplete or invalid"
        return 50
    }
    log_message "orc benchmark results written to ${RESULTS_DIR}/benchmark_orc.json"
}
