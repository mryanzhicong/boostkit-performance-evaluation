#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

run_flink_benchmark() {
    local -a native_options=()
    initialize_runtime || return $?
    load_java || return $?
    export_omnistream_environment || return $?
    [[ -s "${NEXMARK_HOME}/conf/nexmark.yaml" ]] || { log_message 'ERROR: Nexmark is not deployed'; return 40; }
    if [[ "${PERF_VARIANT}" == optimized ]]; then
        native_options+=(
            --native-log-dir "${FLINK_HOME}/log"
            --native-evidence "${RESULTS_DIR}/native_evidence.json"
        )
    fi
    log_message 'running Nexmark V1 OA: 500K warmup, then 10M events x 23 queries'
    python3 "${CASE_DIR}/scripts/run_nexmark.py" \
        --nexmark-home "${NEXMARK_HOME}" \
        --flink-home "${FLINK_HOME}" \
        --rest-port "${FLINK_REST_PORT}" \
        --results-dir "${RESULTS_DIR}" \
        "${native_options[@]+"${native_options[@]}"}" || {
        log_message 'ERROR: Nexmark benchmark failed'
        return 50
    }
    python3 "${CASE_DIR}/scripts/results/parse_benchmark.py" \
        --results-dir "${RESULTS_DIR}" || {
        log_message 'ERROR: Nexmark result parsing failed'
        return 50
    }
    # 调优版的指标只有在 native 真正接管时才有意义：名单外整条回退时这里必须失败，
    # 而不是把基础版性能标成 optimized；q10/q12 是已知能力缺口，按名单放行。
    if flink_optimized_native_enabled; then
        python3 "${CASE_DIR}/scripts/results/verify_native.py" \
            --flink-log-dir "${FLINK_HOME}/log" \
            --results-dir "${RESULTS_DIR}" \
            --evidence "${RESULTS_DIR}/native_evidence.json" \
            --require-native \
            --require-all-queries-native \
            --allow-fallback-queries "${OMNI_KNOWN_FALLBACK_QUERIES}" || {
            log_message 'ERROR: OmniStream did not run natively; refusing to report stock results as optimized'
            return 50
        }
    fi
}
