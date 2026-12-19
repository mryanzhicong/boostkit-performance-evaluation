#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_hive() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${CASE_DIR}/scripts/builders/base.sh"
            build_hive_base || return $?
            ;;
        optimized)
            source "${CASE_DIR}/scripts/builders/optimized.sh"
            build_hive_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    cat > "${RESULTS_DIR}/build_variant.json" <<JSON
{
  "variant": "${PERF_VARIANT}",
  "parameters": {
    "variant": "${PERF_VARIANT}",
    "scale_factor": ${HIVE_SCALE},
    "replication": ${HIVE_REPLICATION},
    "container_cpus": ${HIVE_CONTAINER_CPUS},
    "container_memory": "${HIVE_CONTAINER_MEMORY}",
    "yarn_memory_mb": ${HIVE_YARN_MEMORY_MB},
    "tez_container_mb": ${HIVE_TEZ_CONTAINER_MB},
    "reducers_max": ${HIVE_REDUCERS_MAX},
    "database": "${HIVE_DB_NAME}",
    "hadoop": "${HADOOP_VERSION}",
    "tez": "${TEZ_VERSION}",
    "zookeeper": "${ZOOKEEPER_VERSION}",
    "jdk": "${JDK_VERSION}"
  }
}
JSON
}
