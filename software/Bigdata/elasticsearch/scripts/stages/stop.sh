#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

save_runtime_diagnostics() {
    local diagnostics="${RESULTS_DIR}/diagnostics" base_url
    mkdir -p "${diagnostics}" || return 40
    base_url="$(es_http_url)"
    curl --noproxy '*' --silent --max-time 10 "${base_url}/_cluster/health" \
        > "${diagnostics}/cluster_health.json" 2>&1 || true
    curl --noproxy '*' --silent --max-time 10 "${base_url}/_cat/nodes?v&h=name,ip,heap.percent,ram.percent,cpu,load_1m,disk.avail" \
        > "${diagnostics}/nodes.txt" 2>&1 || true
    curl --noproxy '*' --silent --max-time 10 "${base_url}/_cat/indices?v&h=index,pri,rep,docs.count,store.size,health" \
        > "${diagnostics}/indices.txt" 2>&1 || true
    curl --noproxy '*' --silent --max-time 10 "${base_url}/_cat/thread_pool/write?v&h=node_name,active,queue,rejected" \
        > "${diagnostics}/thread_pool_write.txt" 2>&1 || true
    if [[ -d "${ES_NODE_DIR}/logs" ]]; then
        cp -a "${ES_NODE_DIR}/logs/." "${diagnostics}/" || return 40
    fi
    if [[ -d "${ES_RALLY_HOME}/logs" ]]; then
        mkdir -p "${diagnostics}/rally-logs" || return 40
        cp -a "${ES_RALLY_HOME}/logs/." "${diagnostics}/rally-logs/" || return 40
    fi
}

stop_elasticsearch_node() {
    local pid=""
    if [[ -s "${ES_NODE_DIR}/es.pid" ]]; then
        pid="$(cat "${ES_NODE_DIR}/es.pid")"
        if [[ "$(id -u)" -eq 0 ]]; then
            container_exec_root kill -TERM "${pid}" >/dev/null 2>&1 || true
        else
            container_exec kill -TERM "${pid}" >/dev/null 2>&1 || true
        fi
    fi
    local attempts=30
    while (( attempts > 0 )); do
        if [[ -z "${pid}" ]] || ! container_exec_root kill -0 "${pid}" >/dev/null 2>&1; then
            return 0
        fi
        sleep 2
        ((attempts--))
    done
    if [[ -n "${pid}" ]]; then
        container_exec_root kill -KILL "${pid}" >/dev/null 2>&1 || true
    fi
}

stop_elasticsearch_runtime() {
    local status=0
    configure_runtime_paths || return $?
    if [[ -n "${RESULTS_DIR}" ]]; then
        mkdir -p "${RESULTS_DIR}" || status=70
    fi
    if docker container inspect "${ES_CONTAINER_NAME}" >/dev/null 2>&1; then
        if [[ "$(docker inspect --format '{{.State.Running}}' "${ES_CONTAINER_NAME}" 2>/dev/null)" == "true" ]]; then
            save_runtime_diagnostics || status=70
            stop_elasticsearch_node || status=70
            if [[ "$(id -u)" -eq 0 && -d "${ES_RUNTIME_DIR}" ]]; then
                container_exec_root chown -R 0:0 "${ES_RUNTIME_DIR}" >/dev/null 2>&1 || status=70
            fi
        fi
        remove_elasticsearch_container || status=70
    else
        log_message "managed Elasticsearch container already absent: ${ES_CONTAINER_NAME}"
    fi
    return "${status}"
}
