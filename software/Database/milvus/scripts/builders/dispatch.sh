#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_milvus() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${SCRIPT_DIR}/scripts/builders/base.sh"
            build_milvus_base || return $?
            ;;
        optimized)
            source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
            build_milvus_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    printf '{"variant":"%s","parameters":{"variant":"%s","index_types":"%s"}}\n' \
        "${PERF_VARIANT}" "${PERF_VARIANT}" "${MILVUS_INDEX_TYPES}" \
        > "${RESULTS_DIR}/build_variant.json"
    log "build variant recorded: ${PERF_VARIANT}"
}
