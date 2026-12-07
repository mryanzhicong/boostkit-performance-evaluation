#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${SCRIPT_DIR}/scripts/host_tuning.sh"

save_runtime_diagnostics() {
    local diagnostics="${RESULTS_DIR}/diagnostics" index http_port
    mkdir -p "${diagnostics}" || return 40
    http_port="$(es_http_port 1)"
    curl --silent --max-time 10 "http://127.0.0.1:${http_port}/_cluster/health" \
        > "${diagnostics}/cluster_health.json" 2>&1 || true
    curl --silent --max-time 10 "http://127.0.0.1:${http_port}/_cat/indices?v&h=index,pri,rep,docs.count,store.size,health" \
        > "${diagnostics}/indices.txt" 2>&1 || true
    for index in $(seq 1 "${ES_INSTANCES}"); do
        if [[ -d "$(es_instance_dir "${index}")/logs" ]]; then
            cp -a "$(es_instance_dir "${index}")/logs/." "${diagnostics}/" || return 40
        fi
    done
}

stop_instances() {
    local index dir pid
    for index in $(seq 1 "${ES_INSTANCES}"); do
        dir="$(es_instance_dir "${index}")"
        if [[ -s "${dir}/es.pid" ]]; then
            pid="$(cat "${dir}/es.pid")"
            container_exec kill -TERM "${pid}" >/dev/null 2>&1 || true
        fi
    done
    local attempts=30
    while (( attempts > 0 )); do
        if ! container_exec pgrep -x java >/dev/null 2>&1; then
            return 0
        fi
        sleep 2
        ((attempts--))
    done
    container_exec pkill -x java >/dev/null 2>&1 || true
}

stop_elasticsearch_runtime() {
    initialize_runtime || return $?
    if ! docker container inspect "${ES_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "no Elasticsearch container to clean up for run ${PERF_RUN_ID}"
        host_tuning_restore || log_message "WARNING: host tuning restore reported an error"
        return 0
    fi
    save_runtime_diagnostics || log_message "WARNING: failed to copy Elasticsearch diagnostics before cleanup"
    stop_instances
    host_tuning_restore || log_message "WARNING: host tuning restore reported an error"
    remove_elasticsearch_container || return $?
    log_message "Elasticsearch runtime stopped and the task-private container was removed"
}
