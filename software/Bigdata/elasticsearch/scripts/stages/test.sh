#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

check_cluster_healthy() {
    local base_url body
    base_url="$(es_http_url)"
    body="$(curl --noproxy '*' --silent --show-error --fail --max-time 15 "${base_url}/_cluster/health")" || {
        log_message "ERROR: Elasticsearch health endpoint is unreachable at ${base_url}"
        return 40
    }
    if [[ "${body}" != *'"status":"green"'* ]]; then
        log_message "ERROR: Elasticsearch cluster is not green before benchmark: ${body}"
        return 40
    fi
}

prepare_round_cluster_state() {
    local round="$1" base_url
    if (( round <= 1 )); then
        return 0
    fi
    base_url="$(es_http_url)"
    log_message "clearing Elasticsearch caches and refreshing before round ${round}"
    curl --noproxy '*' --silent --show-error --fail --max-time 60 -XPOST "${base_url}/_cache/clear" >/dev/null || return 40
    curl --noproxy '*' --silent --show-error --fail --max-time 60 -XPOST "${base_url}/_refresh" >/dev/null || return 40
    check_cluster_healthy || return $?
}

run_single_rally_round() {
    local round="$1"
    local race_id="boostkit-$(sanitize_identifier "${PERF_RUN_ID}")-r${round}"
    local round_log="${RESULTS_DIR}/esrally_race_round_${round}.log"
    local detail_log="${RESULTS_DIR}/rally_detail_round_${round}.log"
    local rally_log="${ES_RALLY_HOME}/logs/rally.log"
    local round_csv="${RESULTS_DIR}/esrally_report_round_${round}.csv"
    local round_race_json="${RESULTS_DIR}/race_round_${round}.json"
    local src_race_json="${ES_RALLY_HOME}/benchmarks/races/${race_id}/race.json"
    local track_params
    track_params="$(es_rally_track_params)"
    local -a rally_cmd=(
        "${ES_RALLY_VENV}/bin/esrally" race
        "--track-path=${ES_RALLY_TRACK_PATH}"
        "--challenge=${ES_RALLY_CHALLENGE}"
        "--pipeline=benchmark-only"
        "--target-hosts=127.0.0.1:${ES_HTTP_PORT}"
        "--client-options=timeout:${ES_RALLY_CLIENT_TIMEOUT},use_ssl:false"
        "--track-params=${track_params}"
        "--user-tag=env:boostkit,es:${SOFTWARE_VERSION},arch:${EXPECTED_ARCH},round:${round}"
        "--race-id=${race_id}"
        "--on-error=abort"
        "--report-format=csv"
        "--report-file=${round_csv}"
        "--offline"
    )
    if [[ "${ES_RALLY_TEST_MODE}" == "1" ]]; then
        rally_cmd+=("--test-mode")
    fi

    local log_size progress_pid round_pid="${BASHPID}"
    log_size="$(wc -c < "${rally_log}")" || return 40
    log_message "starting ESRally round ${round}/${ES_ROUNDS}: track=${ES_RALLY_TRACK}, challenge=${ES_RALLY_CHALLENGE}, race_id=${race_id}"
    tail --bytes="+$((log_size + 1))" --follow --pid="${round_pid}" "${rally_log}" > >(
        awk '/esrally\.driver\.driver INFO (Worker\[[0-9]+\] (executing tasks:|finished executing tasks)|All workers completed their tasks until join point)/ {
            print
            fflush()
        }'
    ) &
    progress_pid=$!
    local -a status
    container_exec env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
        "${rally_cmd[@]}" 2>&1 | tee "${round_log}" || status=("${PIPESTATUS[@]}")
    kill "${progress_pid}" 2>/dev/null || true
    wait "${progress_pid}" 2>/dev/null || true
    tail --bytes="+$((log_size + 1))" "${rally_log}" > "${detail_log}" || return 40
    if (( ${status[0]:-0} != 0 )); then
        log_message "ERROR: ESRally round ${round} exited with code ${status[0]}; see ${detail_log}"
        return 40
    fi
    if (( ${status[1]:-0} != 0 )); then
        log_message "ERROR: failed to save ESRally round ${round} console output to ${round_log}"
        return 40
    fi
    if [[ ! -s "${src_race_json}" ]]; then
        log_message "ERROR: expected ESRally race.json not found at ${src_race_json}"
        return 40
    fi
    cp "${src_race_json}" "${round_race_json}" || return 40

    local base_url
    base_url="$(es_http_url)"
    curl --noproxy '*' --silent --show-error --fail --max-time 60 -XPOST \
        "${base_url}/${ES_RALLY_TRACK}/_refresh" >/dev/null || return 40
    curl --noproxy '*' --silent --show-error --fail --max-time 60 \
        "${base_url}/${ES_RALLY_TRACK}/_count" > "${RESULTS_DIR}/index_count_round_${round}.json" || return 40
    curl --noproxy '*' --silent --show-error --fail --max-time 60 \
        "${base_url}/_cat/indices?v&bytes=b&h=index,pri,rep,docs.count,store.size,health" \
        > "${RESULTS_DIR}/indices_round_${round}.txt" || return 40
    curl --noproxy '*' --silent --show-error --fail --max-time 60 \
        "${base_url}/_cluster/health" > "${RESULTS_DIR}/cluster_health_round_${round}.json" || return 40
}

run_elasticsearch_benchmarks() {
    initialize_runtime || return $?
    check_elasticsearch_container || return $?
    check_cluster_healthy || return $?

    local -a race_args=() count_args=() rally_log_args=()
    local round
    : > "${RESULTS_DIR}/esrally_race.log" || return 40

    for round in $(seq 1 "${ES_ROUNDS}"); do
        prepare_round_cluster_state "${round}" || return $?
        run_single_rally_round "${round}" || return $?
        {
            printf '===== ESRally Round %s/%s =====\n' "${round}" "${ES_ROUNDS}"
            cat "${RESULTS_DIR}/esrally_race_round_${round}.log"
        } >> "${RESULTS_DIR}/esrally_race.log" || return 40
        race_args+=(--race "${RESULTS_DIR}/race_round_${round}.json")
        count_args+=(--count "${RESULTS_DIR}/index_count_round_${round}.json")
        rally_log_args+=(--rally-log "${RESULTS_DIR}/rally_detail_round_${round}.log")
    done

    cp "${RESULTS_DIR}/race_round_${ES_ROUNDS}.json" "${RESULTS_DIR}/race.json" || return 40

    local -a parser_flags=()
    if [[ "${ES_RALLY_TEST_MODE}" == "1" ]]; then
        parser_flags+=(--test-mode)
    fi

    python3 "${SCRIPT_DIR}/scripts/results/parse_esrally.py" \
        "${race_args[@]}" \
        "${count_args[@]}" \
        "${rally_log_args[@]}" \
        --track "${ES_RALLY_TRACK}" \
        --challenge "${ES_RALLY_CHALLENGE}" \
        --es-version "${SOFTWARE_VERSION}" \
        --rally-version "${ESRALLY_VERSION}" \
        --heap "${ES_HEAP_SIZE}" \
        --shards "${ES_RALLY_SHARDS}" \
        --replicas "${ES_RALLY_REPLICAS}" \
        --bulk-clients "${ES_RALLY_BULK_CLIENTS}" \
        --bulk-size "${ES_RALLY_BULK_SIZE}" \
        --rounds "${ES_ROUNDS}" \
        --expected-docs "${ES_GEONAMES_DOCUMENT_COUNT}" \
        --uncompressed-bytes "${ES_GEONAMES_CORPUS_UNCOMPRESSED_BYTES}" \
        "${parser_flags[@]}" \
        --output "${RESULTS_DIR}/benchmark_elasticsearch.json" || {
        log_message "ERROR: failed to parse ESRally race results"
        return 40
    }
    log_message "Elasticsearch ESRally benchmark finished; metrics written to ${RESULTS_DIR}/benchmark_elasticsearch.json"
}
