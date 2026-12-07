#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

save_hive_diagnostics() {
    local diagnostics="${RESULTS_DIR}/diagnostics"
    mkdir -p "${diagnostics}" || return 40
    cp -a "${HIVE_RUNTIME_DIR}/logs/." "${diagnostics}/" 2>/dev/null || true
    container_exec bash -c "ss -lnt" > "${diagnostics}/listening-ports.txt" 2>&1 || true
    container_exec bash -c "ps -ef | grep -E 'hive|hadoop|yarn|zookeeper|mariadb' | grep -v grep" \
        > "${diagnostics}/processes.txt" 2>&1 || true
}

stop_hive_services() {
    local conf="${HADOOP_HOME}/etc/hadoop"
    container_exec pkill -f 'HiveServer2|hiveserver2' >/dev/null 2>&1 || true
    container_exec pkill -f 'HiveMetaStore|metastore' >/dev/null 2>&1 || true
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
        "${HADOOP_HOME}/bin/yarn" --daemon stop nodemanager >/dev/null 2>&1 || true
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
        "${HADOOP_HOME}/bin/yarn" --daemon stop resourcemanager >/dev/null 2>&1 || true
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
        "${HADOOP_HOME}/bin/hdfs" --daemon stop datanode >/dev/null 2>&1 || true
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
        "${HADOOP_HOME}/bin/hdfs" --daemon stop namenode >/dev/null 2>&1 || true
    container_exec env "JAVA_HOME=${JAVA_HOME}" "ZOO_LOG_DIR=${HIVE_RUNTIME_DIR}/logs" \
        "${ZK_HOME}/bin/zkServer.sh" stop >/dev/null 2>&1 || true
    container_exec mysqladmin --socket="${HIVE_RUNTIME_DIR}/mariadb.sock" shutdown >/dev/null 2>&1 || true
    container_exec pkill -f 'mariadbd' >/dev/null 2>&1 || true
    container_exec pkill -f 'java' >/dev/null 2>&1 || true
}

stop_hive_runtime() {
    initialize_runtime || return $?
    if ! docker container inspect "${HIVE_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "no Hive container to clean up for run ${PERF_RUN_ID}"
        return 0
    fi
    save_hive_diagnostics || log_message "WARNING: failed to collect Hive diagnostics before cleanup"
    stop_hive_services
    remove_hive_container || return $?
    log_message "Hive runtime stopped and the task-private container was removed"
}
