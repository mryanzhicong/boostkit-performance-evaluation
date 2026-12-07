#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_elasticsearch() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${SCRIPT_DIR}/scripts/builders/base.sh"
            build_elasticsearch_base || return $?
            ;;
        optimized)
            source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
            build_elasticsearch_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    printf '{"variant":"%s","parameters":{"variant":"%s","source":"%s","sha512":"%s","instances":%s,"heap":"%s","index_shards":%s,"index_replicas":%s,"write_docs":%s,"doc_bytes":%s,"write_threads":%s,"query_ops":%s,"query_types":"%s"}}\n' \
        "${PERF_VARIANT}" "${PERF_VARIANT}" "${ES_DOWNLOAD_URL}" "${ES_SHA512}" \
        "${ES_INSTANCES}" "${ES_HEAP_SIZE}" "${ES_INDEX_SHARDS}" "${ES_INDEX_REPLICAS}" \
        "${ES_WRITE_DOCS}" "${ES_DOC_BYTES}" "${ES_WRITE_THREADS}" "${ES_QUERY_OPS}" \
        "${ES_QUERY_TYPES}" > "${RESULTS_DIR}/build_variant.json"
}
