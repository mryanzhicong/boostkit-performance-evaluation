#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_milvus_runtime() {
    initialize_runtime || return $?
    require_docker || return $?
    if [[ ! -s "${MILVUS_CONTAINER_IMAGE_FILE}" ]]; then
        log "ERROR: the case image is missing; run the build stage first"
        return 40
    fi
    if [[ ! -x "${MILVUS_VENV_PYTHON}" ]]; then
        log "ERROR: the benchmark environment is missing; run the build stage first"
        return 40
    fi
    if ss -ltn 2>/dev/null | awk '{print $4}' | grep -q ":${MILVUS_SERVICE_PORT}\$"; then
        log "ERROR: TCP port ${MILVUS_SERVICE_PORT} is already in use"
        return 40
    fi
    start_milvus_container || return $?
    if ! wait_for_milvus_health; then
        remove_milvus_container || true
        return 40
    fi
    {
        printf 'container_name=%s\n' "${MILVUS_CONTAINER_NAME}"
        printf 'image=%s\n' "$(<"${MILVUS_CONTAINER_IMAGE_FILE}")"
        printf 'cpus=%s\nmemory=%s\n' "${MILVUS_CPU_COUNT}" "${MILVUS_MEMORY_LIMIT}"
        printf 'service_port=%s\n' "${MILVUS_SERVICE_PORT}"
        printf 'index_types=%s\nindex_configs=%s\n' \
            "${MILVUS_INDEX_TYPES}" "$(milvus_index_configs_json)"
        printf 'dataset=%s\nthreads=%s\n' "${MILVUS_DATASET_NAME}" "${MILVUS_THREADS}"
        docker inspect --format 'container_id={{.Id}}' "${MILVUS_CONTAINER_NAME}"
    } > "${RESULTS_DIR}/container-info.txt"
    log "Milvus ${SOFTWARE_VERSION} standalone (indexes ${MILVUS_INDEX_TYPES}) is ready in ${MILVUS_CONTAINER_NAME}"
}
