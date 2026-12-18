#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-1.30.8}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
PERF_PROXY="${PERF_PROXY:-}"
PERF_GITHUB_DOWNLOAD_PROXY="${PERF_GITHUB_DOWNLOAD_PROXY:-}"

NGINX_SOURCE_URL="${NGINX_SOURCE_URL:-https://nginx.org/download/nginx-${SOFTWARE_VERSION}.tar.gz}"
NGINX_SOURCE_SHA256="${NGINX_SOURCE_SHA256:-f867314ada32e717b949930859656c48a72dc6657aec598db58af2f98a40e1c1}"
WRK_VERSION="${WRK_VERSION:-4.2.0}"
WRK_SOURCE_URL="${WRK_SOURCE_URL:-https://github.com/wg/wrk/archive/refs/tags/${WRK_VERSION}.tar.gz}"
WRK_SOURCE_SHA256="${WRK_SOURCE_SHA256:-e255f696bff6e329f5d19091da6b06164b8d59d62cb9e673625bdcd27fe7bdad}"
WRK_THREADS="${WRK_THREADS:-4}"
WRK_CONNECTIONS="${WRK_CONNECTIONS:-100}"
WRK_DURATION_SECONDS="${WRK_DURATION_SECONDS:-30}"
WRK_WARMUP_SECONDS="${WRK_WARMUP_SECONDS:-5}"
NGINX_SMALL_FILE_BYTES="${NGINX_SMALL_FILE_BYTES:-1024}"
NGINX_LARGE_FILE_BYTES="${NGINX_LARGE_FILE_BYTES:-65536}"

NGINX_OFFLINE_DIR="${NGINX_OFFLINE_DIR:-/home/runner/software/nginx}"
NGINX_IMAGE_ARCHIVE_DIR="${NGINX_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
NGINX_CA_ANCHORS_DIR="${NGINX_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
# Local smoke runs may point this at an already loaded openEuler image instead
# of transferring the official archive; formal runs leave it empty.
NGINX_PRELOADED_IMAGE="${NGINX_PRELOADED_IMAGE:-}"

NGINX_BUILD_DIR=""
NGINX_INSTALL_DIR=""
NGINX_BIN=""
WRK_BIN=""
RUNTIME_DIR=""
DOCROOT_DIR=""
NGINX_CONF=""
NGINX_PORT=""
NGINX_CONTAINER_IMAGE=""
NGINX_CONTAINER_NAME=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

log_message() { printf '[nginx] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"; }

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

# Per-run port so parallel tasks on one runner never collide; cksum spreads
# sequential run IDs across the unprivileged range.
select_nginx_port() {
    local hash
    hash="$(printf '%s' "${PERF_RUN_ID}" | cksum | awk '{print $1}')"
    printf '%s\n' "$(( 20000 + (hash % 3000) * 10 ))"
}

configure_runtime_paths() {
    validate_variant || return $?
    if [[ "${SOFTWARE_VERSION}" != 1.30.8 ]]; then
        log_message "ERROR: only nginx 1.30.8 is adapted"; return 10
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
        PERF_WORK_DIR="/home/runner/boostkit-perf/nginx/local-${PERF_RUN_ID}"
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
    NGINX_BUILD_DIR="${PERF_WORK_DIR}/build"
    NGINX_INSTALL_DIR="${PERF_WORK_DIR}/nginx-install"
    NGINX_BIN="${NGINX_INSTALL_DIR}/sbin/nginx"
    WRK_BIN="${PERF_WORK_DIR}/tools/wrk"
    RUNTIME_DIR="${PERF_WORK_DIR}/runtime"
    DOCROOT_DIR="${RUNTIME_DIR}/html"
    NGINX_CONF="${RUNTIME_DIR}/nginx.conf"
    NGINX_PORT="$(select_nginx_port)"
    NGINX_CONTAINER_NAME="boostkit-nginx-${EXPECTED_ARCH}-${PERF_RUN_ID}"

    export SOFTWARE_VERSION PERF_VARIANT EXPECTED_ARCH PERF_RUN_ID PERF_WORK_DIR RESULTS_DIR
    export TMPDIR PERF_ACTUAL_VERSION_FILE NGINX_BUILD_DIR NGINX_INSTALL_DIR NGINX_BIN
    export WRK_BIN RUNTIME_DIR DOCROOT_DIR NGINX_CONF NGINX_PORT NGINX_CONTAINER_NAME
    export WRK_VERSION WRK_THREADS WRK_CONNECTIONS WRK_DURATION_SECONDS WRK_WARMUP_SECONDS
    export NGINX_SMALL_FILE_BYTES NGINX_LARGE_FILE_BYTES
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
        log_message "ERROR: an accessible Docker daemon is required for the nginx container"
        return 30
    }
}

prepare_nginx_image() {
    local name="openEuler-docker.${EXPECTED_ARCH}.tar.xz" archive checksum expected actual
    local loaded image_arch release
    local url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${name}"

    require_docker || return $?
    if [[ -n "${NGINX_PRELOADED_IMAGE}" ]]; then
        docker image inspect "${NGINX_PRELOADED_IMAGE}" >/dev/null 2>&1 || {
            log_message "ERROR: NGINX_PRELOADED_IMAGE is not available: ${NGINX_PRELOADED_IMAGE}"
            return 30
        }
        NGINX_CONTAINER_IMAGE="${NGINX_PRELOADED_IMAGE}"
    else
        if [[ -s "${NGINX_IMAGE_ARCHIVE_DIR}/${name}" ]]; then
            archive="${NGINX_IMAGE_ARCHIVE_DIR}/${name}"
        else
            archive="${PERF_WORK_DIR}/${name}"
            with_network_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${archive}" "${url}" || return 30
        fi
        if [[ -s "${NGINX_IMAGE_ARCHIVE_DIR}/${name}.sha256sum" ]]; then
            checksum="${NGINX_IMAGE_ARCHIVE_DIR}/${name}.sha256sum"
        else
            checksum="${PERF_WORK_DIR}/${name}.sha256sum"
            with_network_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${url}.sha256sum" || return 30
        fi
        expected="$(awk 'NR == 1 {print $1}' "${checksum}")"
        [[ "${expected}" =~ ^[[:xdigit:]]{64}$ ]] || { log_message "ERROR: invalid image SHA-256"; return 30; }
        actual="$(sha256sum "${archive}")"
        [[ "${actual%% *}" == "${expected,,}" ]] || { log_message "ERROR: image SHA-256 mismatch"; return 30; }
        loaded="$(docker load --input "${archive}")" || return 30
        NGINX_CONTAINER_IMAGE="$(printf '%s\n' "${loaded}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
        [[ -n "${NGINX_CONTAINER_IMAGE}" ]] || { log_message "ERROR: docker load reported no image"; return 30; }
        image_arch="$(docker image inspect --format '{{.Architecture}}' "${NGINX_CONTAINER_IMAGE}")" || return 30
        case "${EXPECTED_ARCH}:${image_arch}" in
            x86_64:amd64|aarch64:arm64) ;;
            *) log_message "ERROR: loaded image architecture is ${image_arch}, expected ${EXPECTED_ARCH}"; return 30 ;;
        esac
    fi
    release="$(docker run --rm --network=none "${NGINX_CONTAINER_IMAGE}" cat /etc/os-release)" || return 30
    grep -Eq '^ID="?openEuler"?$' <<< "${release}" && grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}" || {
        log_message "ERROR: image is not openEuler 24.03 LTS SP4"; return 30
    }
    log_message "openEuler image ready: ${NGINX_CONTAINER_IMAGE}"
}

require_nginx_container() {
    local -a cert_mount=() git_mount=() offline_mount=()
    require_docker || return $?
    docker container inspect "${NGINX_CONTAINER_NAME}" >/dev/null 2>&1 && {
        log_message "ERROR: refusing to reuse an existing container: ${NGINX_CONTAINER_NAME}"
        return 40
    }
    prepare_nginx_image || return $?
    if [[ -n "${PERF_PROXY}" ]]; then
        [[ -d "${NGINX_CA_ANCHORS_DIR}" ]] || { log_message "ERROR: proxy CA anchors missing"; return 30; }
        cert_mount+=(--mount "type=bind,source=${NGINX_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    if [[ -f /home/runner/.gitconfig ]]; then
        git_mount+=(--mount type=bind,source=/home/runner/.gitconfig,target=/home/runner/.gitconfig,readonly)
    fi
    if [[ -d "${NGINX_OFFLINE_DIR}" ]]; then
        offline_mount+=(--mount "type=bind,source=${NGINX_OFFLINE_DIR},target=${NGINX_OFFLINE_DIR},readonly")
    fi
    mkdir -p "${PERF_WORK_DIR}/home" || return 30
    docker run --detach --name "${NGINX_CONTAINER_NAME}" \
        --label "boostkit.nginx.run-id=${PERF_RUN_ID}" --network=host \
        --ulimit nofile=65535:65535 \
        --user "$(id -u):$(id -g)" \
        --env "HOME=${PERF_WORK_DIR}/home" \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
        "${cert_mount[@]}" "${git_mount[@]}" "${offline_mount[@]}" \
        "${NGINX_CONTAINER_IMAGE}" sleep infinity >/dev/null || return 40
    if [[ -n "${PERF_PROXY}" ]]; then
        container_exec_root update-ca-trust extract || return 30
    fi
    if container_exec_root test -f /etc/yum.repos.d/openEuler.repo; then
        container_exec_root sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || return 30
    fi
    log_message "created task-private nginx container: ${NGINX_CONTAINER_NAME}"
}

check_nginx_container() {
    [[ "$(docker inspect --format '{{.State.Running}}' "${NGINX_CONTAINER_NAME}" 2>/dev/null)" == true ]] || {
        log_message "ERROR: managed nginx container is not running: ${NGINX_CONTAINER_NAME}"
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
        "${NGINX_CONTAINER_NAME}" "$@"
}

container_exec_root() {
    local -a proxy=()
    if [[ -n "${PERF_PROXY}" ]]; then
        proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}")
    fi
    docker exec --user 0 "${proxy[@]}" "${NGINX_CONTAINER_NAME}" "$@"
}

remove_nginx_container() {
    command -v docker >/dev/null 2>&1 || return 0
    docker container inspect "${NGINX_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    [[ "$(docker inspect --format '{{index .Config.Labels "boostkit.nginx.run-id"}}' "${NGINX_CONTAINER_NAME}" 2>/dev/null)" == "${PERF_RUN_ID}" ]] || {
        log_message "ERROR: refusing to remove container without this run label: ${NGINX_CONTAINER_NAME}"
        return 70
    }
    docker stop --time 30 "${NGINX_CONTAINER_NAME}" >/dev/null || return 70
    docker rm "${NGINX_CONTAINER_NAME}" >/dev/null || return 70
    log_message "removed task-private nginx container: ${NGINX_CONTAINER_NAME}"
}

nginx_url() { printf 'http://127.0.0.1:%s/%s\n' "${NGINX_PORT}" "$1"; }

nginx_scenario_file() {
    case "$1" in
        bench_1k) printf 'bench_1k.html\n' ;;
        bench_64k) printf 'bench_64k.html\n' ;;
        *) return 10 ;;
    esac
}

nginx_scenario_bytes() {
    case "$1" in
        bench_1k) printf '%s\n' "${NGINX_SMALL_FILE_BYTES}" ;;
        bench_64k) printf '%s\n' "${NGINX_LARGE_FILE_BYTES}" ;;
        *) return 10 ;;
    esac
}
