#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_milvus_runtime() {
    initialize_runtime || return $?
    if [[ -n "${PERF_RUN_ID}" && -z "${MILVUS_CONTAINER_NAME}" ]]; then
        MILVUS_CONTAINER_NAME="boostkit-${CASE_NAME}-${EXPECTED_ARCH}-${PERF_RUN_ID,,}"
    fi
    if [[ -s "${MILVUS_CONTAINER_IMAGE_FILE}" ]]; then
        MILVUS_IMAGE_TAG="$(sed -n '1p' "${MILVUS_CONTAINER_IMAGE_FILE}")"
    fi
    remove_milvus_container || return $?
    remove_milvus_image || return $?
    if [[ -f "${MILVUS_CONTAINER_WORK_DIR}/benchmark_milvus.json" && \
          ! -f "${RESULTS_DIR}/benchmark_milvus.json" ]]; then
        cp "${MILVUS_CONTAINER_WORK_DIR}/benchmark_milvus.json" "${RESULTS_DIR}/benchmark_milvus.json" || return $?
    fi
    log "Milvus runtime stopped"
}
