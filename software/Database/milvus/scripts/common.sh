#!/usr/bin/env bash
set -euo pipefail

if [[ "${MILVUS_COMMON_LOADED:-0}" == 1 ]]; then
    return 0
fi
MILVUS_COMMON_LOADED=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CASE_NAME="${CASE_NAME:-milvus}"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-2.5.4}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"

# One run measures both indexes on the same collection: the base vectors
# are inserted once, then each index is built, loaded and measured in turn.
MILVUS_INDEX_TYPES="${MILVUS_INDEX_TYPES:-HNSW,SCANN}"
MILVUS_HNSW_INDEX_PARAMS="${MILVUS_HNSW_INDEX_PARAMS:-{\"M\":16,\"efConstruction\":200}}"
MILVUS_HNSW_SEARCH_PARAMS="${MILVUS_HNSW_SEARCH_PARAMS:-{\"ef\":128}}"
MILVUS_SCANN_INDEX_PARAMS="${MILVUS_SCANN_INDEX_PARAMS:-{\"nlist\":1024,\"with_raw_data\":true}}"
MILVUS_SCANN_SEARCH_PARAMS="${MILVUS_SCANN_SEARCH_PARAMS:-{\"nprobe\":64,\"reorder_k\":200}}"
MILVUS_COLLECTION_NAME="${MILVUS_COLLECTION_NAME:-ann_benchmarks}"
MILVUS_DATASET_NAME="${MILVUS_DATASET_NAME:-sift-128-euclidean.hdf5}"
MILVUS_THREADS="${MILVUS_THREADS:-1,16,64,128}"
MILVUS_WARMUP_ROUNDS="${MILVUS_WARMUP_ROUNDS:-1}"
MILVUS_MEASURED_ROUNDS="${MILVUS_MEASURED_ROUNDS:-5}"
MILVUS_ROUND_SECONDS="${MILVUS_ROUND_SECONDS:-3}"
MILVUS_MIN_QUERIES="${MILVUS_MIN_QUERIES:-1000}"
MILVUS_MAX_BASE="${MILVUS_MAX_BASE:-0}"

MILVUS_CPU_COUNT="${MILVUS_CPU_COUNT:-16}"
MILVUS_MEMORY_LIMIT="${MILVUS_MEMORY_LIMIT:-64g}"
MILVUS_SERVICE_PORT="${MILVUS_SERVICE_PORT:-}"
MILVUS_PYPI_INDEX="${MILVUS_PYPI_INDEX:-https://mirrors.aliyun.com/pypi/simple/}"
MILVUS_PYTHON_PACKAGES="${MILVUS_PYTHON_PACKAGES:-numpy==1.26.4 pymilvus==2.5.4 h5py==3.12.1 setuptools==75.8.0}"
MILVUS_ASSET_DIR="${MILVUS_ASSET_DIR:-/home/runner/software/milvus}"
MILVUS_DATA_ROOT="${MILVUS_DATA_ROOT:-${MILVUS_ASSET_DIR}/data}"
MILVUS_BASE_IMAGE_DIR="${MILVUS_BASE_IMAGE_DIR:-/home/runner/software/openEuler-22.03-LTS-SP4}"
MILVUS_BASE_IMAGE_RELEASE="openEuler 22.03 LTS SP4"
MILVUS_BASE_IMAGE_URL_BASE="https://repo.openeuler.org/openEuler-22.03-LTS-SP4/docker_img"
MILVUS_MIRROR_URL_BASE="https://mirrors.tools.huawei.com/openeuler/openEuler-22.03-LTS-SP4/docker_img"

MILVUS_BASE_IMAGE=""
MILVUS_IMAGE_TAG=""
MILVUS_CONTAINER_NAME=""
MILVUS_CONTAINER_WORK_DIR=""
MILVUS_BASE_IMAGE_REF_FILE=""
MILVUS_CONTAINER_IMAGE_FILE=""

STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

TIMESTAMP_FORMAT='+%F %T'

log() {
    printf '[%s] [%s] %s\n' "${CASE_NAME:-milvus}" "$(TZ=UTC-8 date "${TIMESTAMP_FORMAT}")" "$*"
}

# Each framework stage runs in its own shell, so the container name must be
# derived from the run identity instead of relying on a previous stage's
# environment.
resolve_milvus_container_name() {
    if [[ -z "${MILVUS_CONTAINER_NAME:-}" ]]; then
        MILVUS_CONTAINER_NAME="boostkit-${CASE_NAME}-${EXPECTED_ARCH}-${PERF_RUN_ID,,}"
    fi
}

normalize_architecture() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

docker_image_architecture() {
    case "$1" in
        x86_64) printf 'amd64\n' ;;
        aarch64) printf 'arm64\n' ;;
        *) printf '%s\n' "$1" ;;
    esac
}

validate_variant() {
    case "${PERF_VARIANT}" in
        base|optimized) ;;
        *) log "ERROR: invalid build variant: ${PERF_VARIANT}"; return 10 ;;
    esac
}

configure_runtime_paths() {
    validate_variant || return $?
    local checksum

    if [[ -z "${PERF_RUN_ID}" ]]; then
        PERF_RUN_ID="local-$(date -u '+%Y%m%dT%H%M%SZ')-$$"
    fi
    if [[ ! "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]]; then
        log "ERROR: PERF_RUN_ID contains unsafe characters: ${PERF_RUN_ID}"
        return 10
    fi
    EXPECTED_ARCH="$(normalize_architecture "${EXPECTED_ARCH}")"
    case "${EXPECTED_ARCH}" in
        x86_64|aarch64) ;;
        *) log "ERROR: unsupported expected architecture: ${EXPECTED_ARCH}"; return 20 ;;
    esac
    checksum="$(normalize_architecture "$(uname -m)")"
    if [[ "${checksum}" != "${EXPECTED_ARCH}" ]]; then
        log "ERROR: expected architecture ${EXPECTED_ARCH}, runner is ${checksum}"
        return 20
    fi
    if [[ -z "${RESULTS_DIR}" ]]; then
        if [[ "${PERF_VARIANT}" == optimized ]]; then
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/optimized/${PERF_RUN_ID}"
        else
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/${PERF_RUN_ID}"
        fi
    fi
    if [[ -z "${PERF_WORK_DIR}" ]]; then
        PERF_WORK_DIR="/home/runner/boostkit-perf/${CASE_NAME}/${SOFTWARE_VERSION}/${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    fi
    TMPDIR="${PERF_WORK_DIR}/tmp"
    if [[ -z "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        PERF_ACTUAL_VERSION_FILE="${RESULTS_DIR}/actual-version.txt"
    fi
    MILVUS_CONTAINER_WORK_DIR="${PERF_WORK_DIR}/container"
    MILVUS_BASE_IMAGE_REF_FILE="${PERF_WORK_DIR}/${CASE_NAME}-base-image.txt"
    MILVUS_CONTAINER_IMAGE_FILE="${RESULTS_DIR}/container-image.txt"
    MILVUS_VENV_DIR="${PERF_WORK_DIR}/benchmark-venv"
    MILVUS_VENV_PYTHON="${MILVUS_VENV_DIR}/bin/python"
    if [[ -z "${MILVUS_SERVICE_PORT}" ]]; then
        checksum="$(printf '%s' "${PERF_RUN_ID}" | cksum)"
        MILVUS_SERVICE_PORT="$((20000 + ${checksum%% *} % 20000))"
    fi
    if [[ ! "${MILVUS_SERVICE_PORT}" =~ ^[1-9][0-9]{0,4}$ ]] || \
       (( MILVUS_SERVICE_PORT < 1024 || MILVUS_SERVICE_PORT > 65535 )); then
        log "ERROR: MILVUS_SERVICE_PORT is not a valid port: ${MILVUS_SERVICE_PORT}"
        return 10
    fi

    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR PERF_WORK_DIR
    export PERF_ACTUAL_VERSION_FILE CASE_NAME MILVUS_DATA_ROOT MILVUS_ASSET_DIR
    export MILVUS_INDEX_TYPES MILVUS_HNSW_INDEX_PARAMS MILVUS_HNSW_SEARCH_PARAMS
    export MILVUS_SCANN_INDEX_PARAMS MILVUS_SCANN_SEARCH_PARAMS
    export MILVUS_THREADS MILVUS_WARMUP_ROUNDS MILVUS_MEASURED_ROUNDS
    export MILVUS_ROUND_SECONDS MILVUS_MIN_QUERIES MILVUS_MAX_BASE MILVUS_SERVICE_PORT
    export MILVUS_VENV_DIR MILVUS_VENV_PYTHON MILVUS_PYPI_INDEX MILVUS_PYTHON_PACKAGES
}

# Render the configured indexes as the JSON list run_benchmark.py expects.
milvus_index_configs_json() {
    local index_type upper params_var search_var configs="" sep=""
    local -a types
    IFS=',' read -ra types <<< "${MILVUS_INDEX_TYPES}"
    for index_type in "${types[@]}"; do
        index_type="${index_type// /}"
        [[ -n "${index_type}" ]] || continue
        upper="${index_type^^}"
        params_var="MILVUS_${upper}_INDEX_PARAMS"
        search_var="MILVUS_${upper}_SEARCH_PARAMS"
        if [[ -z "${!params_var:-}" || -z "${!search_var:-}" ]]; then
            log "ERROR: no parameters configure the ${index_type} index"
            return 10
        fi
        configs+="${sep}{\"index_type\":\"${index_type}\""
        configs+=",\"index_params\":${!params_var}"
        configs+=",\"search_params\":${!search_var}}"
        sep=","
    done
    if [[ -z "${configs}" ]]; then
        log "ERROR: MILVUS_INDEX_TYPES is empty"
        return 10
    fi
    printf '[%s]\n' "${configs}"
}

initialize_runtime() {
    configure_runtime_paths || return $?
    mkdir -p "${RESULTS_DIR}" "${PERF_WORK_DIR}" "${TMPDIR}" "${MILVUS_DATA_ROOT}" \
        "${MILVUS_CONTAINER_WORK_DIR}" || return $?
}

require_docker() {
    if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
        log "ERROR: an accessible Docker daemon is required for Milvus containers"
        return 30
    fi
}

verify_base_image_release() {
    local release
    release="$(docker run --rm --network=none "${MILVUS_BASE_IMAGE}" cat /etc/os-release)" || {
        log "ERROR: cannot read the loaded openEuler image release"
        return 30
    }
    if ! grep -Eq '^ID="?openEuler"?$' <<< "${release}" || \
       ! grep -Eq '^VERSION=.*22\.03.*LTS-SP4' <<< "${release}"; then
        log "ERROR: loaded base image is not ${MILVUS_BASE_IMAGE_RELEASE}"
        return 30
    fi
}

prepare_base_image() {
    local archive_name="openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    local archive checksum expected actual load_output image_architecture
    local image_url="${MILVUS_BASE_IMAGE_URL_BASE}/${EXPECTED_ARCH}/${archive_name}"

    require_docker || return $?
    if [[ -s "${MILVUS_BASE_IMAGE_REF_FILE}" ]]; then
        MILVUS_BASE_IMAGE="$(<"${MILVUS_BASE_IMAGE_REF_FILE}")"
        if docker image inspect "${MILVUS_BASE_IMAGE}" >/dev/null 2>&1; then
            verify_base_image_release || return $?
            log "reusing verified base image: ${MILVUS_BASE_IMAGE}"
            return 0
        fi
        log "ERROR: previously loaded base image is no longer available: ${MILVUS_BASE_IMAGE}"
        return 30
    fi
    if [[ -s "${MILVUS_BASE_IMAGE_DIR}/${archive_name}" ]]; then
        archive="${MILVUS_BASE_IMAGE_DIR}/${archive_name}"
        log "using local base image archive: ${archive}"
    else
        archive="${PERF_WORK_DIR}/${archive_name}"
        log "downloading base image archive: ${MIRROR:-${image_url}}"
        curl -fSL --retry 3 --connect-timeout 30 -o "${archive}" "${image_url}" || return 30
    fi
    if [[ -s "${MILVUS_BASE_IMAGE_DIR}/${archive_name}.sha256sum" ]]; then
        checksum="${MILVUS_BASE_IMAGE_DIR}/${archive_name}.sha256sum"
    else
        checksum="${PERF_WORK_DIR}/${archive_name}.sha256sum"
        log "downloading official image checksum"
        curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${image_url}.sha256sum" || return 30
    fi
    expected="$(awk 'NR == 1 {print $1}' "${checksum}")"
    if [[ ! "${expected}" =~ ^[[:xdigit:]]{64}$ ]]; then
        log "ERROR: invalid official image checksum: ${checksum}"
        return 30
    fi
    log "verifying base image archive checksum"
    actual="$(sha256sum "${archive}" | awk '{print $1}')"
    if [[ "${actual,,}" != "${expected,,}" ]]; then
        log "ERROR: base image checksum mismatch: ${archive}"
        return 30
    fi
    load_output="$(xz -dc "${archive}" | docker load)" || return 30
    MILVUS_BASE_IMAGE="$(printf '%s\n' "${load_output}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
    if [[ -z "${MILVUS_BASE_IMAGE}" ]] || ! docker image inspect "${MILVUS_BASE_IMAGE}" >/dev/null 2>&1; then
        log "ERROR: docker load did not report an inspectable image: ${load_output}"
        return 30
    fi
    image_architecture="$(docker image inspect --format '{{.Architecture}}' "${MILVUS_BASE_IMAGE}")"
    if [[ "${image_architecture}" != "$(docker_image_architecture "${EXPECTED_ARCH}")" ]]; then
        log "ERROR: loaded image architecture is ${image_architecture}, expected ${EXPECTED_ARCH}"
        return 30
    fi
    verify_base_image_release || return $?
    printf '%s\n' "${MILVUS_BASE_IMAGE}" > "${MILVUS_BASE_IMAGE_REF_FILE}"
    log "base image ready: ${MILVUS_BASE_IMAGE} (${image_architecture})"
}

milvus_runtime_archive() {
    local suffix
    suffix="$(docker_image_architecture "${EXPECTED_ARCH}")"
    printf '%s/milvus-%s-%s-runtime.tar.gz\n' "${MILVUS_ASSET_DIR}" "${SOFTWARE_VERSION}" "${suffix}"
}

verify_milvus_assets() {
    local runtime_archive dataset
    runtime_archive="$(milvus_runtime_archive)"
    dataset="${MILVUS_DATA_ROOT}/${MILVUS_DATASET_NAME}"
    if [[ ! -s "${runtime_archive}" ]]; then
        log "ERROR: Milvus runtime archive is missing: ${runtime_archive}"
        return 40
    fi
    if [[ ! -s "${dataset}" ]]; then
        log "ERROR: ann-benchmarks dataset is missing: ${dataset}"
        return 40
    fi
    log "milvus runtime archive sha256: $(sha256sum "${runtime_archive}" | awk '{print $1}')"
    log "dataset sha256: $(sha256sum "${dataset}" | awk '{print $1}')"
}

build_milvus_image() {
    local runtime_archive context_dir image_arch
    local base_image="${MILVUS_BASE_IMAGE}"

    prepare_base_image || return $?
    verify_milvus_assets || return $?
    runtime_archive="$(milvus_runtime_archive)"
    image_arch="$(docker_image_architecture "${EXPECTED_ARCH}")"
    MILVUS_IMAGE_TAG="boostkit-${CASE_NAME}-${SOFTWARE_VERSION}-${image_arch}-${PERF_RUN_ID,,}"
    context_dir="${PERF_WORK_DIR}/image-context"
    rm -rf "${context_dir}"
    mkdir -p "${context_dir}"
    cp "${SCRIPT_DIR}/scripts/container/Dockerfile" "${context_dir}/Dockerfile"
    cp "${SCRIPT_DIR}/scripts/container/start-milvus.sh" "${context_dir}/start-milvus.sh"
    ln "${runtime_archive}" "${context_dir}/milvus-runtime.tar.gz" 2>/dev/null || \
        cp "${runtime_archive}" "${context_dir}/milvus-runtime.tar.gz"
    log "building Milvus case image ${MILVUS_IMAGE_TAG} from ${base_image}"
    if ! docker build --rm --network=host \
        --build-arg "BASE_IMAGE=${base_image}" \
        -t "${MILVUS_IMAGE_TAG}" "${context_dir}"; then
        log "ERROR: failed to build the Milvus case image"
        return 40
    fi
    printf '%s\n' "${MILVUS_IMAGE_TAG}" > "${MILVUS_CONTAINER_IMAGE_FILE}"
    log "Milvus case image is ready: ${MILVUS_IMAGE_TAG}"
}

start_milvus_container() {
    resolve_milvus_container_name
    MILVUS_IMAGE_TAG="$(<"${MILVUS_CONTAINER_IMAGE_FILE}")"
    if docker container inspect "${MILVUS_CONTAINER_NAME}" >/dev/null 2>&1; then
        log "ERROR: Milvus container already exists: ${MILVUS_CONTAINER_NAME}"
        return 40
    fi
    log "starting Milvus container ${MILVUS_CONTAINER_NAME} (${MILVUS_CPU_COUNT} CPU, ${MILVUS_MEMORY_LIMIT} memory, port ${MILVUS_SERVICE_PORT})"
    docker run --detach \
        --name "${MILVUS_CONTAINER_NAME}" \
        --label "boostkit.milvus.run-id=${PERF_RUN_ID}" \
        --label "boostkit.milvus.case=${CASE_NAME}" \
        --cpus "${MILVUS_CPU_COUNT}" \
        --memory "${MILVUS_MEMORY_LIMIT}" \
        --memory-swap "${MILVUS_MEMORY_LIMIT}" \
        --shm-size 8g \
        --ulimit nofile=1048576:1048576 \
        --publish "127.0.0.1:${MILVUS_SERVICE_PORT}:19530" \
        "${MILVUS_IMAGE_TAG}" >/dev/null || {
        log "ERROR: failed to start the Milvus container"
        return 40
    }
}

wait_for_milvus_health() {
    local attempt health
    for attempt in $(seq 1 120); do
        if [[ "$(docker inspect --format '{{.State.Running}}' "${MILVUS_CONTAINER_NAME}" 2>/dev/null)" != true ]]; then
            log "ERROR: Milvus container exited during start-up"
            docker logs --tail 60 "${MILVUS_CONTAINER_NAME}" 2>&1 || true
            return 40
        fi
        health="$(docker exec "${MILVUS_CONTAINER_NAME}" \
            curl -s -m 2 http://127.0.0.1:9091/healthz 2>/dev/null || true)"
        if [[ "${health}" == "OK" ]]; then
            log "Milvus health endpoint reports OK after ${attempt} attempts"
            return 0
        fi
        sleep 5
    done
    log "ERROR: Milvus did not become healthy in time"
    docker logs --tail 80 "${MILVUS_CONTAINER_NAME}" 2>&1 || true
    return 40
}

check_milvus_container() {
    resolve_milvus_container_name
    [[ "$(docker inspect --format '{{.State.Running}}' "${MILVUS_CONTAINER_NAME}" 2>/dev/null)" == true ]] || {
        log "ERROR: managed Milvus container is not running: ${MILVUS_CONTAINER_NAME}"
        return 40
    }
}

remove_milvus_container() {
    resolve_milvus_container_name
    [[ -n "${MILVUS_CONTAINER_NAME}" ]] || return 0
    if ! docker container inspect "${MILVUS_CONTAINER_NAME}" >/dev/null 2>&1; then
        return 0
    fi
    if [[ "$(docker inspect --format '{{index .Config.Labels "boostkit.milvus.run-id"}}' "${MILVUS_CONTAINER_NAME}" 2>/dev/null)" != "${PERF_RUN_ID}" ]]; then
        log "ERROR: refusing to remove container without this task's ownership label: ${MILVUS_CONTAINER_NAME}"
        return 50
    fi
    docker stop --time 60 "${MILVUS_CONTAINER_NAME}" >/dev/null || return 50
    docker rm "${MILVUS_CONTAINER_NAME}" >/dev/null || return 50
    log "removed managed Milvus container ${MILVUS_CONTAINER_NAME}"
}

remove_milvus_image() {
    [[ -n "${MILVUS_IMAGE_TAG}" ]] || return 0
    if docker image inspect "${MILVUS_IMAGE_TAG}" >/dev/null 2>&1; then
        docker image rm "${MILVUS_IMAGE_TAG}" >/dev/null 2>&1 || \
            log "WARNING: could not remove case image ${MILVUS_IMAGE_TAG}"
    fi
}
