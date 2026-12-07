#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-7.10.2}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
PERF_PROXY="${PERF_PROXY:-}"
PERF_GITHUB_DOWNLOAD_PROXY="${PERF_GITHUB_DOWNLOAD_PROXY:-}"

ES_ARCHIVE_BASE="elasticsearch-${SOFTWARE_VERSION}-linux"
ES_PACKAGE_ARCH=""
ES_DOWNLOAD_URL=""
# Official SHA-512 values from artifacts.elastic.co; the architecture-specific
# one is selected after EXPECTED_ARCH is normalised.
ES_SHA512_AARCH64="50e618298c53d80fc5d49dcce7d4cdd06a0989992329b63d2c7b9e08eb98f3f203d7f091800bdbde3e001d3fff0bd1e53203b4488c8e891206696653d966a403"
ES_SHA512_X86_64="d1956a9945b86099b1c89b246ec74ada294eab40f342a1af590f7dde7f69a3dce835f7f555dfeb1bc02726febc3facb3d92f52c8421b5d96cf803df16c1d4240"
ES_SHA512=""

# Preset directory on the runner: ES tarball and the es-perf tool.
ES_OFFLINE_DIR="${ES_OFFLINE_DIR:-/home/runner/software/elasticsearch}"
ES_IMAGE_ARCHIVE_DIR="${ES_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
ES_CA_ANCHORS_DIR="${ES_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
ES_PRELOADED_IMAGE="${ES_PRELOADED_IMAGE:-}"

# Deployment matches the guide: one container, four instances, 64U/256G.
ES_INSTANCES="${ES_INSTANCES:-4}"
ES_CONTAINER_CPUS="${ES_CONTAINER_CPUS:-64}"
ES_CONTAINER_MEMORY="${ES_CONTAINER_MEMORY:-256g}"
ES_HEAP_SIZE="${ES_HEAP_SIZE:-31g}"
ES_NOFILE="${ES_NOFILE:-655350}"
ES_NPROC="${ES_NPROC:-65535}"

ES_CLUSTER_NAME="${ES_CLUSTER_NAME:-my-application}"
ES_INDEX_NAME="${ES_INDEX_NAME:-index0}"
ES_INDEX_SHARDS="${ES_INDEX_SHARDS:-8}"
ES_INDEX_REPLICAS="${ES_INDEX_REPLICAS:-1}"
ES_WRITE_DOCS="${ES_WRITE_DOCS:-100000000}"
ES_DOC_BYTES="${ES_DOC_BYTES:-1000}"
ES_WRITE_THREADS="${ES_WRITE_THREADS:-100}"
ES_QUERY_OPS="${ES_QUERY_OPS:-100000}"
ES_QUERY_TYPES="${ES_QUERY_TYPES:-a1 a3 m1 m3 m5 s1 s3 default}"
ES_CLUSTER_TIMEOUT_SECONDS="${ES_CLUSTER_TIMEOUT_SECONDS:-900}"

ES_ARCHIVE=""
ES_HOME=""
ES_TOOL_DIR=""
ES_RUNTIME_DIR=""
ES_HTTP_BASE=""
ES_CONTAINER_IMAGE=""
ES_CONTAINER_NAME=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

log_message() { printf '[elasticsearch] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"; }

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

# One unprivileged port block per run: four HTTP and four transport ports.
select_es_port_base() {
    local hash
    hash="$(printf '%s' "${PERF_RUN_ID}" | cksum | awk '{print $1}')"
    printf '%s\n' "$(( 20000 + (hash % 3000) * 10 ))"
}

es_http_port() { printf '%s\n' "$(( ES_HTTP_BASE + $1 ))"; }
es_transport_port() { printf '%s\n' "$(( ES_HTTP_BASE + 4 + $1 ))"; }

configure_runtime_paths() {
    validate_variant || return $?
    if [[ "${SOFTWARE_VERSION}" != 7.10.2 ]]; then
        log_message "ERROR: only Elasticsearch 7.10.2 is adapted"; return 10
    fi
    PERF_RUN_ID="${PERF_RUN_ID:-local-$(date -u '+%Y%m%dT%H%M%SZ')-$$}"
    [[ "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]] || {
        log_message "ERROR: PERF_RUN_ID contains unsafe characters"; return 10
    }
    EXPECTED_ARCH="$(normalize_architecture "${EXPECTED_ARCH}")"
    case "${EXPECTED_ARCH}" in
        aarch64)
            ES_PACKAGE_ARCH="aarch64"
            ES_SHA512="${ES_SHA512_AARCH64}"
            ;;
        x86_64)
            ES_PACKAGE_ARCH="x86_64"
            ES_SHA512="${ES_SHA512_X86_64}"
            ;;
        *) log_message "ERROR: unsupported expected architecture: ${EXPECTED_ARCH}"; return 20 ;;
    esac
    ES_DOWNLOAD_URL="https://artifacts.elastic.co/downloads/elasticsearch/${ES_ARCHIVE_BASE}-${ES_PACKAGE_ARCH}.tar.gz"
    ES_ARCHIVE="${PERF_WORK_DIR}/${ES_ARCHIVE_BASE}-${ES_PACKAGE_ARCH}.tar.gz"
    if [[ -z "${RESULTS_DIR}" ]]; then
        RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/${PERF_RUN_ID}"
    elif [[ "${RESULTS_DIR}" != /* ]]; then
        RESULTS_DIR="$(pwd -P)/${RESULTS_DIR}"
    fi
    if [[ -z "${PERF_WORK_DIR}" ]]; then
        PERF_WORK_DIR="/home/runner/boostkit-perf/elasticsearch/local-${PERF_RUN_ID}"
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
    ES_HOME="${PERF_WORK_DIR}/elasticsearch-${SOFTWARE_VERSION}"
    ES_TOOL_DIR="${PERF_WORK_DIR}/es-perf"
    ES_RUNTIME_DIR="${PERF_WORK_DIR}/runtime"
    ES_HTTP_BASE="$(select_es_port_base)"
    ES_CONTAINER_NAME="boostkit-elasticsearch-${EXPECTED_ARCH}-${PERF_RUN_ID}"

    export SOFTWARE_VERSION PERF_VARIANT EXPECTED_ARCH PERF_RUN_ID PERF_WORK_DIR RESULTS_DIR
    export TMPDIR PERF_ACTUAL_VERSION_FILE ES_ARCHIVE ES_HOME ES_TOOL_DIR ES_RUNTIME_DIR
    export ES_HTTP_BASE ES_CONTAINER_NAME ES_INSTANCES ES_HEAP_SIZE ES_CLUSTER_NAME
    export ES_NOFILE ES_NPROC
    export ES_INDEX_NAME ES_INDEX_SHARDS ES_INDEX_REPLICAS ES_WRITE_DOCS ES_DOC_BYTES
    export ES_WRITE_THREADS ES_QUERY_OPS ES_QUERY_TYPES ES_CLUSTER_TIMEOUT_SECONDS
    export ES_PACKAGE_ARCH ES_DOWNLOAD_URL ES_SHA512 ES_ARCHIVE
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
        log_message "ERROR: an accessible Docker daemon is required for the Elasticsearch container"
        return 30
    }
}

prepare_elasticsearch_image() {
    local name="openEuler-docker.${EXPECTED_ARCH}.tar.xz" archive checksum expected actual
    local loaded image_arch release
    local url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${name}"

    require_docker || return $?
    if [[ -n "${ES_PRELOADED_IMAGE}" ]]; then
        docker image inspect "${ES_PRELOADED_IMAGE}" >/dev/null 2>&1 || {
            log_message "ERROR: ES_PRELOADED_IMAGE is not available: ${ES_PRELOADED_IMAGE}"
            return 30
        }
        ES_CONTAINER_IMAGE="${ES_PRELOADED_IMAGE}"
    else
        if [[ -s "${ES_IMAGE_ARCHIVE_DIR}/${name}" ]]; then
            archive="${ES_IMAGE_ARCHIVE_DIR}/${name}"
        else
            archive="${PERF_WORK_DIR}/${name}"
            with_network_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${archive}" "${url}" || return 30
        fi
        if [[ -s "${ES_IMAGE_ARCHIVE_DIR}/${name}.sha256sum" ]]; then
            checksum="${ES_IMAGE_ARCHIVE_DIR}/${name}.sha256sum"
        else
            checksum="${PERF_WORK_DIR}/${name}.sha256sum"
            with_network_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${url}.sha256sum" || return 30
        fi
        expected="$(awk 'NR == 1 {print $1}' "${checksum}")"
        [[ "${expected}" =~ ^[[:xdigit:]]{64}$ ]] || { log_message "ERROR: invalid image SHA-256"; return 30; }
        actual="$(sha256sum "${archive}")"
        [[ "${actual%% *}" == "${expected,,}" ]] || { log_message "ERROR: image SHA-256 mismatch"; return 30; }
        loaded="$(docker load --input "${archive}")" || return 30
        ES_CONTAINER_IMAGE="$(printf '%s\n' "${loaded}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
        [[ -n "${ES_CONTAINER_IMAGE}" ]] || { log_message "ERROR: docker load reported no image"; return 30; }
        image_arch="$(docker image inspect --format '{{.Architecture}}' "${ES_CONTAINER_IMAGE}")" || return 30
        case "${EXPECTED_ARCH}:${image_arch}" in
            x86_64:amd64|aarch64:arm64) ;;
            *) log_message "ERROR: loaded image architecture is ${image_arch}, expected ${EXPECTED_ARCH}"; return 30 ;;
        esac
    fi
    release="$(docker run --rm --network=none "${ES_CONTAINER_IMAGE}" cat /etc/os-release)" || return 30
    grep -Eq '^ID="?openEuler"?$' <<< "${release}" && grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}" || {
        log_message "ERROR: image is not openEuler 24.03 LTS SP4"; return 30
    }
    log_message "openEuler image ready: ${ES_CONTAINER_IMAGE}"
}

require_elasticsearch_container() {
    local -a cert_mount=() git_mount=() offline_mount=()
    require_docker || return $?
    docker container inspect "${ES_CONTAINER_NAME}" >/dev/null 2>&1 && {
        log_message "ERROR: refusing to reuse an existing container: ${ES_CONTAINER_NAME}"
        return 40
    }
    prepare_elasticsearch_image || return $?
    if [[ -n "${PERF_PROXY}" ]]; then
        [[ -d "${ES_CA_ANCHORS_DIR}" ]] || { log_message "ERROR: proxy CA anchors missing"; return 30; }
        cert_mount+=(--mount "type=bind,source=${ES_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    if [[ -f /home/runner/.gitconfig ]]; then
        git_mount+=(--mount type=bind,source=/home/runner/.gitconfig,target=/home/runner/.gitconfig,readonly)
    fi
    if [[ -d "${ES_OFFLINE_DIR}" ]]; then
        offline_mount+=(--mount "type=bind,source=${ES_OFFLINE_DIR},target=${ES_OFFLINE_DIR},readonly")
    fi
    mkdir -p "${PERF_WORK_DIR}/home" || return 30
    # No --privileged and no host sysctl changes: the runner is expected to
    # provide vm.max_map_count >= 262144 and swap disabled already.
    docker run --detach --name "${ES_CONTAINER_NAME}" \
        --label "boostkit.elasticsearch.run-id=${PERF_RUN_ID}" --network=host \
        --ulimit "nofile=${ES_NOFILE}:${ES_NOFILE}" \
        --ulimit "nproc=${ES_NPROC}:${ES_NPROC}" \
        --cpus="${ES_CONTAINER_CPUS}" --memory="${ES_CONTAINER_MEMORY}" \
        --user "$(id -u):$(id -g)" \
        --env "HOME=${PERF_WORK_DIR}/home" \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
        "${cert_mount[@]}" "${git_mount[@]}" "${offline_mount[@]}" \
        "${ES_CONTAINER_IMAGE}" sleep infinity >/dev/null || return 40
    if [[ -n "${PERF_PROXY}" ]]; then
        container_exec_root update-ca-trust extract || return 30
    fi
    if container_exec_root test -f /etc/yum.repos.d/openEuler.repo; then
        container_exec_root sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || return 30
    fi
    log_message "created task-private Elasticsearch container: ${ES_CONTAINER_NAME}"
}

check_elasticsearch_container() {
    [[ "$(docker inspect --format '{{.State.Running}}' "${ES_CONTAINER_NAME}" 2>/dev/null)" == true ]] || {
        log_message "ERROR: managed Elasticsearch container is not running: ${ES_CONTAINER_NAME}"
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
        "${ES_CONTAINER_NAME}" "$@"
}

container_exec_root() {
    local -a proxy=()
    if [[ -n "${PERF_PROXY}" ]]; then
        proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}")
    fi
    docker exec --user 0 "${proxy[@]}" "${ES_CONTAINER_NAME}" "$@"
}

remove_elasticsearch_container() {
    command -v docker >/dev/null 2>&1 || return 0
    docker container inspect "${ES_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    [[ "$(docker inspect --format '{{index .Config.Labels "boostkit.elasticsearch.run-id"}}' "${ES_CONTAINER_NAME}" 2>/dev/null)" == "${PERF_RUN_ID}" ]] || {
        log_message "ERROR: refusing to remove container without this run label: ${ES_CONTAINER_NAME}"
        return 70
    }
    docker stop --time 60 "${ES_CONTAINER_NAME}" >/dev/null || return 70
    docker rm "${ES_CONTAINER_NAME}" >/dev/null || return 70
    log_message "removed task-private Elasticsearch container: ${ES_CONTAINER_NAME}"
}

es_java() { printf '%s\n' "${ES_HOME}/jdk/bin/java"; }
es_instance_dir() { printf '%s\n' "${ES_RUNTIME_DIR}/node-0$1"; }
