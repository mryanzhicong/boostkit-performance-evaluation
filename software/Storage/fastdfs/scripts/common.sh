#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-6.15.4}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
PERF_PROXY="${PERF_PROXY:-}"
PERF_GITHUB_DOWNLOAD_PROXY="${PERF_GITHUB_DOWNLOAD_PROXY:-}"

# Upstream INSTALL pins these exact tags for FastDFS 6.15.4.
LIBFASTCOMMON_VERSION="${LIBFASTCOMMON_VERSION:-1.0.84}"
LIBSERVERFRAME_VERSION="${LIBSERVERFRAME_VERSION:-1.2.12}"
LIBFASTCOMMON_TAG="V${LIBFASTCOMMON_VERSION}"
LIBSERVERFRAME_TAG="V${LIBSERVERFRAME_VERSION}"
FASTDFS_TAG="V${SOFTWARE_VERSION}"
LIBFASTCOMMON_URL="https://github.com/happyfish100/libfastcommon/archive/refs/tags/${LIBFASTCOMMON_TAG}.tar.gz"
LIBFASTCOMMON_SHA256="1007b529dd45daef3e7c2bd1fef6e565b5df0a87e0d9606a55ee2ffac162de56"
LIBSERVERFRAME_URL="https://github.com/happyfish100/libserverframe/archive/refs/tags/${LIBSERVERFRAME_TAG}.tar.gz"
LIBSERVERFRAME_SHA256="b4ce0ec5542a91173e6c7eae2f28300cbefdb60ac8a640a6ff43b03de6801b67"
FASTDFS_URL="https://github.com/happyfish100/fastdfs/archive/refs/tags/${FASTDFS_TAG}.tar.gz"
FASTDFS_SHA256="e707fb23c9c636dbcf031b958ddeddafc18baaa12f35c311c767705e88273a7b"

FASTDFS_OFFLINE_DIR="${FASTDFS_OFFLINE_DIR:-/home/runner/software/fastdfs}"
FASTDFS_IMAGE_ARCHIVE_DIR="${FASTDFS_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
FASTDFS_CA_ANCHORS_DIR="${FASTDFS_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
FASTDFS_PRELOADED_IMAGE="${FASTDFS_PRELOADED_IMAGE:-}"
FASTDFS_BENCH_TIMEOUT_SECONDS="${FASTDFS_BENCH_TIMEOUT_SECONDS:-10800}"
FASTDFS_SUITE_PROCESSES="${FASTDFS_SUITE_PROCESSES:-10}"

BUILD_ROOT=""
FASTDFS_SRC=""
BENCHMARK_DIR=""
RUNTIME_DIR=""
CONF_DIR=""
TRACKER_BASE=""
STORAGE_BASE=""
STORAGE_DATA=""
TRACKER_PORT=""
STORAGE_PORT=""
FASTDFS_CONTAINER_IMAGE=""
FASTDFS_CONTAINER_NAME=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

log_message() { printf '[fastdfs] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"; }

normalize_architecture() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

validate_variant() {
    case "${PERF_VARIANT}" in
        base|optimized) ;;
        *) log_message "ERROR: invalid build variant: ${PERF_VARIANT}"; return 10 ;;
    esac
}

select_fastdfs_ports() {
    local hash
    hash="$(printf '%s' "${PERF_RUN_ID}" | cksum | awk '{print $1}')"
    printf '%s %s\n' "$(( 20000 + (hash % 3000) * 10 ))" "$(( 20000 + (hash % 3000) * 10 + 1 ))"
}

configure_runtime_paths() {
    validate_variant || return $?
    if [[ "${SOFTWARE_VERSION}" != 6.15.4 ]]; then
        log_message "ERROR: only FastDFS 6.15.4 is adapted"; return 10
    fi
    PERF_RUN_ID="${PERF_RUN_ID:-local-$(date -u '+%Y%m%dT%H%M%SZ')-$$}"
    [[ "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]] || {
        log_message "ERROR: PERF_RUN_ID contains unsafe characters"; return 10
    }
    EXPECTED_ARCH="$(normalize_architecture "${EXPECTED_ARCH}")"
    case "${EXPECTED_ARCH}" in
        x86_64|aarch64) ;;
        *) log_message "ERROR: unsupported expected architecture: ${EXPECTED_ARCH}"; return 20 ;;
    esac
    if [[ -z "${RESULTS_DIR}" ]]; then
        RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/${PERF_RUN_ID}"
    elif [[ "${RESULTS_DIR}" != /* ]]; then
        RESULTS_DIR="$(pwd -P)/${RESULTS_DIR}"
    fi
    if [[ -z "${PERF_WORK_DIR}" ]]; then
        PERF_WORK_DIR="/home/runner/boostkit-perf/fastdfs/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    elif [[ "${PERF_WORK_DIR}" != /* ]]; then
        log_message "ERROR: PERF_WORK_DIR must be absolute"; return 10
    fi
    [[ "${PERF_WORK_DIR}" != / && "${PERF_WORK_DIR}" != /home/runner && \
       "${PERF_WORK_DIR}" != /home/runner/boostkit-perf ]] || {
        log_message "ERROR: PERF_WORK_DIR is too broad: ${PERF_WORK_DIR}"; return 10
    }
    TMPDIR="${PERF_WORK_DIR}/tmp"
    PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-${RESULTS_DIR}/actual-version.txt}"
    BUILD_ROOT="${PERF_WORK_DIR}/build"
    FASTDFS_SRC="${BUILD_ROOT}/fastdfs-${SOFTWARE_VERSION}"
    BENCHMARK_DIR="${FASTDFS_SRC}/benchmarks"
    RUNTIME_DIR="${PERF_WORK_DIR}/runtime"
    CONF_DIR="${RUNTIME_DIR}/conf"
    TRACKER_BASE="${RUNTIME_DIR}/tracker"
    STORAGE_BASE="${RUNTIME_DIR}/storage-base"
    STORAGE_DATA="${RUNTIME_DIR}/storage"
    read -r TRACKER_PORT STORAGE_PORT <<< "$(select_fastdfs_ports)"
    FASTDFS_CONTAINER_NAME="boostkit-fastdfs-${EXPECTED_ARCH}-${PERF_RUN_ID}"

    export SOFTWARE_VERSION PERF_VARIANT EXPECTED_ARCH PERF_RUN_ID PERF_WORK_DIR RESULTS_DIR
    export TMPDIR PERF_ACTUAL_VERSION_FILE BUILD_ROOT FASTDFS_SRC BENCHMARK_DIR
    export RUNTIME_DIR CONF_DIR TRACKER_BASE STORAGE_BASE STORAGE_DATA TRACKER_PORT STORAGE_PORT
    export FASTDFS_CONTAINER_NAME LIBFASTCOMMON_TAG LIBSERVERFRAME_TAG FASTDFS_TAG
    export FASTDFS_SUITE_PROCESSES FASTDFS_BENCH_TIMEOUT_SECONDS
    export LIBFASTCOMMON_VERSION LIBSERVERFRAME_VERSION
}

initialize_runtime() {
    configure_runtime_paths || return $?
    mkdir -p "${PERF_WORK_DIR}" "${RESULTS_DIR}" "${TMPDIR}" "${PERF_WORK_DIR}/home"
}

with_network_proxy() {
    if [[ -n "${PERF_PROXY}" ]]; then
        http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" "$@"
    else
        "$@"
    fi
}

require_docker() {
    command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1 || {
        log_message "ERROR: an accessible Docker daemon is required for the FastDFS container"
        return 30
    }
}

prepare_fastdfs_image() {
    local name="openEuler-docker.${EXPECTED_ARCH}.tar.xz" archive checksum expected actual
    local loaded image_arch release
    local url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${name}"

    require_docker || return $?
    if [[ -n "${FASTDFS_PRELOADED_IMAGE}" ]]; then
        docker image inspect "${FASTDFS_PRELOADED_IMAGE}" >/dev/null 2>&1 || {
            log_message "ERROR: FASTDFS_PRELOADED_IMAGE is not available: ${FASTDFS_PRELOADED_IMAGE}"
            return 30
        }
        FASTDFS_CONTAINER_IMAGE="${FASTDFS_PRELOADED_IMAGE}"
    else
        if [[ -s "${FASTDFS_IMAGE_ARCHIVE_DIR}/${name}" ]]; then
            archive="${FASTDFS_IMAGE_ARCHIVE_DIR}/${name}"
        else
            archive="${PERF_WORK_DIR}/${name}"
            with_network_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${archive}" "${url}" || return 30
        fi
        if [[ -s "${FASTDFS_IMAGE_ARCHIVE_DIR}/${name}.sha256sum" ]]; then
            checksum="${FASTDFS_IMAGE_ARCHIVE_DIR}/${name}.sha256sum"
        else
            checksum="${PERF_WORK_DIR}/${name}.sha256sum"
            with_network_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${url}.sha256sum" || return 30
        fi
        expected="$(awk 'NR == 1 {print $1}' "${checksum}")"
        [[ "${expected}" =~ ^[[:xdigit:]]{64}$ ]] || { log_message "ERROR: invalid image SHA-256"; return 30; }
        actual="$(sha256sum "${archive}")"
        [[ "${actual%% *}" == "${expected,,}" ]] || { log_message "ERROR: image SHA-256 mismatch"; return 30; }
        loaded="$(docker load --input "${archive}")" || return 30
        FASTDFS_CONTAINER_IMAGE="$(printf '%s\n' "${loaded}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
        [[ -n "${FASTDFS_CONTAINER_IMAGE}" ]] || { log_message "ERROR: docker load reported no image"; return 30; }
        image_arch="$(docker image inspect --format '{{.Architecture}}' "${FASTDFS_CONTAINER_IMAGE}")" || return 30
        case "${EXPECTED_ARCH}:${image_arch}" in
            x86_64:amd64|aarch64:arm64) ;;
            *) log_message "ERROR: loaded image architecture is ${image_arch}, expected ${EXPECTED_ARCH}"; return 30 ;;
        esac
    fi
    release="$(docker run --rm --network=none "${FASTDFS_CONTAINER_IMAGE}" cat /etc/os-release)" || return 30
    grep -Eq '^ID="?openEuler"?$' <<< "${release}" && grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}" || {
        log_message "ERROR: image is not openEuler 24.03 LTS SP4"; return 30
    }
    log_message "openEuler image ready: ${FASTDFS_CONTAINER_IMAGE}"
}

require_fastdfs_container() {
    local -a cert_mount=() git_mount=() offline_mount=()
    require_docker || return $?
    docker container inspect "${FASTDFS_CONTAINER_NAME}" >/dev/null 2>&1 && {
        log_message "ERROR: refusing to reuse an existing container: ${FASTDFS_CONTAINER_NAME}"
        return 40
    }
    prepare_fastdfs_image || return $?
    if [[ -n "${PERF_PROXY}" ]]; then
        [[ -d "${FASTDFS_CA_ANCHORS_DIR}" ]] || { log_message "ERROR: proxy CA anchors missing"; return 30; }
        cert_mount+=(--mount "type=bind,source=${FASTDFS_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    if [[ -f /home/runner/.gitconfig ]]; then
        git_mount+=(--mount type=bind,source=/home/runner/.gitconfig,target=/home/runner/.gitconfig,readonly)
    fi
    if [[ -d "${FASTDFS_OFFLINE_DIR}" ]]; then
        offline_mount+=(--mount "type=bind,source=${FASTDFS_OFFLINE_DIR},target=${FASTDFS_OFFLINE_DIR},readonly")
    fi
    mkdir -p "${PERF_WORK_DIR}/home" || return 30
    docker run --detach --name "${FASTDFS_CONTAINER_NAME}" \
        --label "boostkit.fastdfs.run-id=${PERF_RUN_ID}" --network=host \
        --ulimit nofile=65535:65535 \
        --user "$(id -u):$(id -g)" \
        --env "HOME=${PERF_WORK_DIR}/home" \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
        "${cert_mount[@]}" "${git_mount[@]}" "${offline_mount[@]}" \
        "${FASTDFS_CONTAINER_IMAGE}" sleep infinity >/dev/null || return 40
    if [[ -n "${PERF_PROXY}" ]]; then
        container_exec_root update-ca-trust extract || return 30
    fi
    if container_exec_root test -f /etc/yum.repos.d/openEuler.repo; then
        container_exec_root sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || return 30
    fi
    log_message "created task-private FastDFS container: ${FASTDFS_CONTAINER_NAME}"
}

check_fastdfs_container() {
    [[ "$(docker inspect --format '{{.State.Running}}' "${FASTDFS_CONTAINER_NAME}" 2>/dev/null)" == true ]] || {
        log_message "ERROR: managed FastDFS container is not running: ${FASTDFS_CONTAINER_NAME}"
        return 40
    }
}

container_exec() {
    local -a proxy=() git_config=()
    if [[ -n "${PERF_PROXY}" ]]; then
        proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}")
    fi
    if [[ -f /home/runner/.gitconfig ]]; then
        git_config=(-e GIT_CONFIG_GLOBAL=/home/runner/.gitconfig)
    fi
    docker exec "${proxy[@]}" -e "TMPDIR=${TMPDIR}" "${git_config[@]}" \
        "${FASTDFS_CONTAINER_NAME}" "$@"
}

container_exec_root() {
    local -a proxy=()
    if [[ -n "${PERF_PROXY}" ]]; then
        proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}")
    fi
    docker exec --user 0 "${proxy[@]}" "${FASTDFS_CONTAINER_NAME}" "$@"
}

remove_fastdfs_container() {
    command -v docker >/dev/null 2>&1 || return 0
    docker container inspect "${FASTDFS_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    [[ "$(docker inspect --format '{{index .Config.Labels "boostkit.fastdfs.run-id"}}' "${FASTDFS_CONTAINER_NAME}" 2>/dev/null)" == "${PERF_RUN_ID}" ]] || {
        log_message "ERROR: refusing to remove container without this run label: ${FASTDFS_CONTAINER_NAME}"
        return 70
    }
    docker stop --time 30 "${FASTDFS_CONTAINER_NAME}" >/dev/null || return 70
    docker rm "${FASTDFS_CONTAINER_NAME}" >/dev/null || return 70
    log_message "removed task-private FastDFS container: ${FASTDFS_CONTAINER_NAME}"
}

fastdfs_tracker_addr() { printf '127.0.0.1:%s\n' "${TRACKER_PORT}"; }
