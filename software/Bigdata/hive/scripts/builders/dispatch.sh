#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_hive() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${SCRIPT_DIR}/scripts/builders/base.sh"
            build_hive_base || return $?
            ;;
        optimized)
            source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
            build_hive_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    printf '{"variant":"%s","parameters":{"variant":"%s","scale":%s,"replication":%s,"tez_container_mb":%s,"database":"%s","hadoop":"%s","tez":"%s","zookeeper":"%s","jdk":"%s"}}\n' \
        "${PERF_VARIANT}" "${PERF_VARIANT}" "${HIVE_SCALE}" "${HIVE_REPLICATION}" \
        "${HIVE_TEZ_CONTAINER_MB}" "${HIVE_DB_NAME}" "${HADOOP_VERSION}" "${TEZ_VERSION}" \
        "${ZOOKEEPER_VERSION}" "${JDK_VERSION}" > "${RESULTS_DIR}/build_variant.json"
}
