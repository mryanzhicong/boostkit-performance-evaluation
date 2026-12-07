#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

TIMINGS="${RESULTS_DIR}/elasticsearch_timings.tsv"
COUNT_JSON="${RESULTS_DIR}/elasticsearch_count.json"

set_esperf_property() {
    local key="$1" value="$2"
    container_exec env "TOOL_DIR=${ES_TOOL_DIR}" "KEY=${key}" "VALUE=${value}" bash -c '
        set -euo pipefail
        sed -i -E "s|^${KEY}=.*|${KEY}=${VALUE}|" "${TOOL_DIR}/conf/espara.properties"
        grep -q "^${KEY}=${VALUE}$" "${TOOL_DIR}/conf/espara.properties"
    ' || { log_message "ERROR: failed to set es-perf property ${key}"; return 40; }
}

configure_esperf() {
    local http_urls="" index
    for index in $(seq 1 "${ES_INSTANCES}"); do
        http_urls+="127.0.0.1:$(es_http_port "${index}")"
        [[ "${index}" -lt "${ES_INSTANCES}" ]] && http_urls+=","
    done
    container_exec test -f "${ES_TOOL_DIR}/conf/espara.properties" || {
        log_message "ERROR: es-perf config is missing"
        return 40
    }
    set_esperf_property "httpUrl" "${http_urls}" || return $?
    set_esperf_property "index" "${ES_INDEX_NAME}" || return $?
    set_esperf_property "type" "myType" || return $?
    set_esperf_property "isSecurity" "0" || return $?
    set_esperf_property "connectTimeout" "30000" || return $?
    set_esperf_property "socketTimeout" "60000" || return $?
}

create_index() {
    local http_port body
    http_port="$(es_http_port 1)"
    body="$(curl --silent --max-time 10 "http://127.0.0.1:${http_port}/${ES_INDEX_NAME}" 2>/dev/null || true)"
    if [[ "${body}" == *'"error"'* && "${body}" == *'index_not_found_exception'* ]]; then
        curl --silent --show-error --fail --max-time 60 -XPUT \
            -H 'Content-Type: application/json' \
            -d "{\"settings\":{\"number_of_shards\":${ES_INDEX_SHARDS},\"number_of_replicas\":${ES_INDEX_REPLICAS}}}" \
            "http://127.0.0.1:${http_port}/${ES_INDEX_NAME}" >/dev/null || {
            log_message "ERROR: failed to create index ${ES_INDEX_NAME}"
            return 40
        }
        log_message "created index ${ES_INDEX_NAME} with ${ES_INDEX_SHARDS} shards and ${ES_INDEX_REPLICAS} replica"
        return 0
    fi
    local shards replicas
    shards="$(sed -nE 's/.*"number_of_shards":"([0-9]+)".*/\1/p' <<< "${body}" | head -n1)"
    replicas="$(sed -nE 's/.*"number_of_replicas":"([0-9]+)".*/\1/p' <<< "${body}" | head -n1)"
    if [[ "${shards}" != "${ES_INDEX_SHARDS}" || "${replicas}" != "${ES_INDEX_REPLICAS}" ]]; then
        log_message "ERROR: existing index ${ES_INDEX_NAME} has ${shards:-?} shards / ${replicas:-?} replicas"
        return 40
    fi
    log_message "reusing index ${ES_INDEX_NAME} (${shards} shards, ${replicas} replicas)"
}

run_es_perf() {
    local label="$1" log_file="$2"
    container_exec env "TOOL_DIR=${ES_TOOL_DIR}" "ES_JAVA_HOME=${ES_HOME}/jdk" \
        "LOG_FILE=${log_file}" "LABEL=${label}" "TIMINGS=${TIMINGS}" bash -c '
        set -euo pipefail
        cd "${TOOL_DIR}"
        start_ms="$(date +%s%3N)"
        set +e
        "${ES_JAVA_HOME}/bin/java" -cp "conf/*:libs/*" \
            com.huawei.fusioninsight.es.performance.ESPerformanceMain > "${LOG_FILE}" 2>&1
        rc=$?
        set -e
        end_ms="$(date +%s%3N)"
        elapsed=$(( end_ms - start_ms ))
        printf "%s\t%s\n" "${LABEL}" "${elapsed}" >> "${TIMINGS}"
        exit "${rc}"
    ' || {
        log_message "ERROR: es-perf ${label} failed; see ${log_file}"
        return 40
    }
}

write_dataset() {
    log_message "writing ${ES_WRITE_DOCS} documents of ${ES_DOC_BYTES} bytes (about 100 GB)"
    set_esperf_property "isIndex" "0" || return $?
    set_esperf_property "processRecordNum" "${ES_WRITE_DOCS}" || return $?
    set_esperf_property "singleRecordData" "${ES_DOC_BYTES}" || return $?
    set_esperf_property "threadNum" "${ES_WRITE_THREADS}" || return $?
    run_es_perf "write" "${RESULTS_DIR}/write_100g.log" || return $?
}

verify_documents() {
    local http_port body
    http_port="$(es_http_port 1)"
    curl --silent --show-error --fail --max-time 60 -XPOST \
        "http://127.0.0.1:${http_port}/${ES_INDEX_NAME}/_refresh" >/dev/null || return 40
    body="$(curl --silent --show-error --fail --max-time 60 \
        "http://127.0.0.1:${http_port}/${ES_INDEX_NAME}/_count")" || return 40
    printf '%s\n' "${body}" > "${COUNT_JSON}" || return 40
    local count
    count="$(sed -nE 's/.*"count":([0-9]+).*/\1/p' <<< "${body}" | head -n1)"
    [[ -n "${count}" ]] || { log_message "ERROR: cannot read document count"; return 40; }
    if (( count < ES_WRITE_DOCS )); then
        log_message "ERROR: index holds ${count} documents, expected ${ES_WRITE_DOCS}"
        return 40
    fi
    log_message "index ${ES_INDEX_NAME} holds ${count} documents"
}

run_queries() {
    local type log_file
    set_esperf_property "isIndex" "1" || return $?
    set_esperf_property "processRecordNum" "${ES_QUERY_OPS}" || return $?
    for type in ${ES_QUERY_TYPES}; do
        log_message "running ${ES_QUERY_OPS} ${type} queries"
        set_esperf_property "queryType" "${type}" || return $?
        log_file="${RESULTS_DIR}/query_${type}.log"
        run_es_perf "query:${type}" "${log_file}" || return $?
    done
}

run_elasticsearch_benchmarks() {
    initialize_runtime || return $?
    check_elasticsearch_container || return $?
    : > "${TIMINGS}" || return 40
    configure_esperf || return $?
    create_index || return $?
    write_dataset || return $?
    verify_documents || return $?
    run_queries || return $?
    python3 "${SCRIPT_DIR}/scripts/results/parse_es.py" \
        --timings "${TIMINGS}" \
        --count "${COUNT_JSON}" \
        --docs "${ES_WRITE_DOCS}" \
        --doc-bytes "${ES_DOC_BYTES}" \
        --ops "${ES_QUERY_OPS}" \
        --query-types "${ES_QUERY_TYPES}" \
        --output "${RESULTS_DIR}/benchmark_elasticsearch.json" || {
        log_message "ERROR: failed to build the metrics document"
        return 40
    }
    log_message "Elasticsearch benchmark finished; metrics written to ${RESULTS_DIR}/benchmark_elasticsearch.json"
}
