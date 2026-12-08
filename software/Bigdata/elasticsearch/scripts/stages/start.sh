#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

record_runtime_context() {
    local max_map_count cpu_count
    max_map_count="$(container_exec cat /proc/sys/vm/max_map_count 2>/dev/null || printf 'unknown')"
    cpu_count="$(container_exec nproc 2>/dev/null || printf '0')"
    python3 - "${RESULTS_DIR}/runtime-context.json" \
        "${EXPECTED_ARCH}" "${cpu_count}" "${max_map_count}" \
        "${ES_CONTAINER_CPUS}" "${ES_CONTAINER_MEMORY}" \
        "${ES_NOFILE}" "${ES_NPROC}" "${ES_HTTP_PORT}" "${ES_TRANSPORT_PORT}" <<'PY'
import json
import sys
from pathlib import Path

(
    output_path,
    arch,
    cpu_count,
    max_map_count,
    container_cpus,
    container_memory,
    nofile,
    nproc,
    http_port,
    transport_port,
) = sys.argv[1:]

payload = {
    "architecture": arch,
    "host_cpu_count": int(cpu_count) if cpu_count.isdigit() else cpu_count,
    "vm_max_map_count": int(max_map_count) if max_map_count.isdigit() else max_map_count,
    "container_cpus": container_cpus,
    "container_memory": container_memory,
    "ulimit_nofile": int(nofile),
    "ulimit_nproc": int(nproc),
    "http_port": int(http_port),
    "transport_port": int(transport_port),
    "network_host": "127.0.0.1",
}
Path(output_path).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
PY
    if [[ "${max_map_count}" =~ ^[0-9]+$ ]] && (( max_map_count < 262144 )); then
        log_message "WARNING: vm.max_map_count=${max_map_count} is below 262144; running single-node on loopback 127.0.0.1 without modifying host kernel parameters"
    else
        log_message "verified vm.max_map_count=${max_map_count} (read-only)"
    fi
}

write_node_configuration() {
    local config_dir="${ES_NODE_DIR}/config"
    mkdir -p "${ES_NODE_DIR}/data" "${ES_NODE_DIR}/logs" || return 40
    cp -R "${ES_HOME}/config" "${config_dir}" || {
        log_message "ERROR: failed to copy Elasticsearch default configuration to ${config_dir}"
        return 40
    }
    mkdir -p "${config_dir}/jvm.options.d" || return 40

    cat > "${config_dir}/elasticsearch.yml" <<YML || return 40
cluster.name: ${ES_CLUSTER_NAME}
node.name: ${ES_NODE_NAME}
path.data: ${ES_NODE_DIR}/data
path.logs: ${ES_NODE_DIR}/logs
network.host: 127.0.0.1
http.port: ${ES_HTTP_PORT}
transport.port: ${ES_TRANSPORT_PORT}
discovery.type: single-node
bootstrap.memory_lock: false
xpack.security.enabled: false
xpack.ml.enabled: false
http.cors.enabled: false
YML

    printf -- '-Xms%s\n-Xmx%s\n' "${ES_HEAP_SIZE}" "${ES_HEAP_SIZE}" \
        > "${config_dir}/jvm.options.d/heap.options" || return 40

    if [[ "$(id -u)" -eq 0 ]]; then
        container_exec_root chown -R elastic:elastic "${ES_RUNTIME_DIR}" || return 40
    fi
}

start_elasticsearch_node() {
    if [[ "$(id -u)" -eq 0 ]]; then
        container_exec_root su -s /bin/bash elastic -c \
            "ES_PATH_CONF='${ES_NODE_DIR}/config' ES_JAVA_HOME='${ES_HOME}/jdk' TMPDIR='${TMPDIR}' '${ES_HOME}/bin/elasticsearch' -d -p '${ES_NODE_DIR}/es.pid'" || {
            log_message "ERROR: failed to start Elasticsearch ${ES_NODE_NAME} on 127.0.0.1:${ES_HTTP_PORT}"
            return 40
        }
    else
        container_exec env \
            "ES_PATH_CONF=${ES_NODE_DIR}/config" \
            "ES_JAVA_HOME=${ES_HOME}/jdk" \
            "${ES_HOME}/bin/elasticsearch" -d -p "${ES_NODE_DIR}/es.pid" || {
            log_message "ERROR: failed to start Elasticsearch ${ES_NODE_NAME} on 127.0.0.1:${ES_HTTP_PORT}"
            return 40
        }
    fi
}

wait_for_cluster_green() {
    local deadline=$((SECONDS + ES_CLUSTER_TIMEOUT_SECONDS))
    local base_url body
    base_url="$(es_http_url)"
    while (( SECONDS < deadline )); do
        body="$(curl --noproxy '*' --silent --max-time 5 "${base_url}/_cluster/health" 2>/dev/null || true)"
        if [[ "${body}" == *'"status":"green"'* && "${body}" == *'"number_of_nodes":1'* ]]; then
            printf '%s\n' "${body}" > "${RESULTS_DIR}/cluster_health_start.json" || return 40
            curl --noproxy '*' --silent --show-error --fail --max-time 10 "${base_url}/" \
                > "${RESULTS_DIR}/es_node_info.json" || return 40
            curl --noproxy '*' --silent --show-error --fail --max-time 10 "${base_url}/_cat/nodes?v" \
                > "${RESULTS_DIR}/es_cat_nodes_start.txt" || return 40
            return 0
        fi
        sleep 3
    done
    log_message "ERROR: Elasticsearch single-node cluster did not become green within ${ES_CLUSTER_TIMEOUT_SECONDS}s"
    if [[ -n "${body}" ]]; then
        printf '%s\n' "${body}" | head -c 400
    fi
    return 40
}

start_elasticsearch_runtime() {
    initialize_runtime || return $?
    check_elasticsearch_container || return $?
    [[ -x "${ES_HOME}/bin/elasticsearch" ]] || {
        log_message "ERROR: Elasticsearch build artifacts are unavailable at ${ES_HOME}"
        return 40
    }
    [[ -x "${ES_RALLY_VENV}/bin/esrally" ]] || {
        log_message "ERROR: ESRally executable is unavailable at ${ES_RALLY_VENV}/bin/esrally"
        return 40
    }
    [[ ! -e "${ES_RUNTIME_DIR}" ]] || {
        log_message "ERROR: Elasticsearch runtime directory is not clean: ${ES_RUNTIME_DIR}"
        return 20
    }
    record_runtime_context || return $?
    write_node_configuration || return $?
    start_elasticsearch_node || return $?
    wait_for_cluster_green || return $?
    log_message "Elasticsearch single-node cluster is green on 127.0.0.1:${ES_HTTP_PORT} (heap=${ES_HEAP_SIZE})"
}
