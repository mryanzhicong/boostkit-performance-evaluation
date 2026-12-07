#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${SCRIPT_DIR}/scripts/host_tuning.sh"

write_instance_configuration() {
    local index="$1" http_port transport_port dir node
    dir="$(es_instance_dir "${index}")"
    node="$(printf 'node-%02d' "${index}")"
    mkdir -p "${dir}/config" "${dir}/data" "${dir}/logs" || return 40

    cat > "${dir}/config/elasticsearch.yml" <<YML
cluster.name: ${ES_CLUSTER_NAME}
node.name: ${node}
node.roles: [ master, data ]
node.processors: 16
path.data: ${dir}/data
path.logs: ${dir}/logs
network.host: 0.0.0.0
http.port: ${http_port}
transport.port: ${transport_port}
discovery.seed_hosts: [$(for i in $(seq 1 "${ES_INSTANCES}"); do printf '"127.0.0.1:%s"' "$(es_transport_port "$i")"; [[ "${i}" -lt "${ES_INSTANCES}" ]] && printf ', '; done)]
cluster.initial_master_nodes: [$(for i in $(seq 1 "${ES_INSTANCES}"); do printf '"node-%02d"' "${i}"; [[ "${i}" -lt "${ES_INSTANCES}" ]] && printf ', '; done)]
bootstrap.memory_lock: false
xpack.security.enabled: false
xpack.ml.enabled: false
http.cors.enabled: false
YML

    mkdir -p "${dir}/config/jvm.options.d" || return 40
    printf -- '-Xms%s\n-Xmx%s\n' "${ES_HEAP_SIZE}" "${ES_HEAP_SIZE}" \
        > "${dir}/config/jvm.options.d/heap.options" || return 40
}

start_instances() {
    local index dir http_port
    for index in $(seq 1 "${ES_INSTANCES}"); do
        dir="$(es_instance_dir "${index}")"
        http_port="$(es_http_port "${index}")"
        container_exec env "ES_PATH_CONF=${dir}/config" "ES_JAVA_HOME=${ES_HOME}/jdk" \
            "${ES_HOME}/bin/elasticsearch" -d -p "${dir}/es.pid" || {
            log_message "ERROR: failed to start Elasticsearch node-0${index} on port ${http_port}"
            return 40
        }
    done
}

wait_for_cluster() {
    local deadline=$((SECONDS + ES_CLUSTER_TIMEOUT_SECONDS))
    local http_port body
    http_port="$(es_http_port 1)"
    while (( SECONDS < deadline )); do
        body="$(curl --silent --max-time 5 "http://127.0.0.1:${http_port}/_cluster/health" 2>/dev/null || true)"
        if [[ "${body}" == *'"status":"green"'* ]]; then
            return 0
        fi
        sleep 5
    done
    log_message "ERROR: cluster did not become green within ${ES_CLUSTER_TIMEOUT_SECONDS}s"
    printf '%s\n' "${body}" | head -c 400
    return 40
}

start_elasticsearch_runtime() {
    initialize_runtime || return $?
    check_elasticsearch_container || return $?
    [[ -x "${ES_HOME}/bin/elasticsearch" ]] || {
        log_message "ERROR: Elasticsearch build artifacts are unavailable"
        return 40
    }
    [[ -f "${ES_TOOL_DIR}/conf/espara.properties" ]] || {
        log_message "ERROR: es-perf tool is not staged at ${ES_TOOL_DIR}"
        return 40
    }
    [[ ! -e "${ES_RUNTIME_DIR}" ]] || {
        log_message "ERROR: Elasticsearch runtime directory is not clean: ${ES_RUNTIME_DIR}"
        return 20
    }
    host_tuning_apply || return $?
    local index
    for index in $(seq 1 "${ES_INSTANCES}"); do
        write_instance_configuration "${index}" "$(es_http_port "${index}")" "$(es_transport_port "${index}")" || return $?
    done
    start_instances || return $?
    wait_for_cluster || return $?
    log_message "Elasticsearch cluster is green with ${ES_INSTANCES} instances on ports $(es_http_port 1)-$(es_http_port "${ES_INSTANCES}")"
}
