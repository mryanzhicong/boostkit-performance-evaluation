#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# Run one perf-test invocation with the timing wrapper.  The wrapper is executed
# inside the container (docker exec overhead stays out of the timed window).
run_timed() {
    local scenario="$1" label="$2" args
    local directory="${RUNS_DIR}/${scenario}"
    mkdir -p "${directory}"
    args="$(scenario_args "${scenario}")" || return 1
    rq_container_exec_at "${PERF_WORK_DIR}" \
        python3 "${SCRIPT_DIR}/scripts/run_timed.py" \
        --json "${directory}/${label}.json" \
        --log "${directory}/${label}.log" \
        --timeout "${RQ_TIMEOUT_SECONDS}" \
        -- java -jar "${RQ_PERF_JAR}" ${args} \
            --queue "case-${PERF_RUN_ID}-${scenario}-${label}" --auto-delete \
        >/dev/null 2>&1
}

write_raw_output() {
    local scenario label scenario_dir
    {
        printf '# rabbitmq perf-test raw output\n'
        printf '# generated: %s\n' "$(TZ=UTC-8 date '+%F %T')"
        printf '# reps: %s, warmup: %s\n' "${RQ_REPS}" "${RQ_WARMUP_REPS}"
        for scenario in "${RQ_SCENARIOS[@]}"; do
            scenario_dir="${RUNS_DIR}/${scenario}"
            for label in $(for value in $(seq 1 "${RQ_WARMUP_REPS}"); do printf 'warmup%s ' "${value}"; done) \
                $(for value in $(seq 1 "${RQ_REPS}"); do printf 'rep%s ' "${value}"; done); do
                [[ -f "${scenario_dir}/${label}.log" ]] || continue
                printf '===== %s / %s =====\n' "${scenario}" "${label}"
                cat -- "${scenario_dir}/${label}.log"
            done
        done
    } > "${RESULTS_DIR}/raw-output.log"
}

verify_samples() {
    local scenario label directory
    for scenario in "${RQ_SCENARIOS[@]}"; do
        directory="${RUNS_DIR}/${scenario}"
        for label in $(for value in $(seq 1 "${RQ_WARMUP_REPS}"); do printf 'warmup%s ' "${value}"; done); do
            [[ -f "${directory}/${label}.json" ]] || {
                log_message "ERROR: missing warmup sample ${scenario}/${label}.json"
                return 50
            }
        done
        for label in $(for value in $(seq 1 "${RQ_REPS}"); do printf 'rep%s ' "${value}"; done); do
            [[ -f "${directory}/${label}.json" ]] || {
                log_message "ERROR: missing measured sample ${scenario}/${label}.json"
                return 50
            }
        done
    done
    return 0
}

run_rabbitmq_benchmarks() {
    local scenario rep
    initialize_runtime || return $?
    check_rq_container || return 50
    rq_container_exec test -x "${RQ_SERVER_HOME}/sbin/rabbitmqctl" || {
        log_message "ERROR: rabbitmqctl is unavailable in the container"
        return 50
    }
    rq_container_exec env HOME="${RQ_CONTAINER_HOME}" \
        RABBITMQ_PID_FILE="${PERF_WORK_DIR}/rabbitmq.pid" \
        "${RQ_SERVER_HOME}/sbin/rabbitmq-diagnostics" -q ping >/dev/null 2>&1 || {
        log_message "ERROR: rabbitmq-server is not accepting management commands"
        return 50
    }
    rm -rf -- "${RUNS_DIR}"
    mkdir -p "${RUNS_DIR}"

    for scenario in "${RQ_SCENARIOS[@]}"; do
        log_message "scenario ${scenario}: warmup (${RQ_WARMUP_REPS} run(s))"
        for rep in $(seq 1 "${RQ_WARMUP_REPS}"); do
            run_timed "${scenario}" "warmup${rep}" || return 50
        done
        log_message "scenario ${scenario}: ${RQ_REPS} measured repetition(s)"
        for rep in $(seq 1 "${RQ_REPS}"); do
            run_timed "${scenario}" "rep${rep}" || return 50
        done
    done

    write_raw_output
    verify_samples || return 50

    log_message "aggregating ${RQ_REPS} repetition(s) per scenario"
    python3 "${SCRIPT_DIR}/scripts/results/parse_benchmark.py" \
        --runs "${RUNS_DIR}" \
        --output "${RESULTS_DIR}/benchmark_rabbitmq.json" \
        --reps "${RQ_REPS}" \
        --warmup-reps "${RQ_WARMUP_REPS}" || {
        log_message "ERROR: rabbitmq result parser failed; the measurement set is incomplete or invalid"
        return 50
    }
    log_message "rabbitmq benchmark results written to ${RESULTS_DIR}/benchmark_rabbitmq.json"
}
