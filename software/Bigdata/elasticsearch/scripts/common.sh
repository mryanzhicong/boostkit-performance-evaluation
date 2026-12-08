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

# Upstream Elasticsearch 7.10.2 binary tarballs and official SHA-512 checksums.
ES_ARCHIVE_BASE="elasticsearch-${SOFTWARE_VERSION}-linux"
ES_PACKAGE_ARCH=""
ES_DOWNLOAD_URL=""
ES_SHA512_AARCH64="50e618298c53d80fc5d49dcce7d4cdd06a0989992329b63d2c7b9e08eb98f3f203d7f091800bdbde3e001d3fff0bd1e53203b4488c8e891206696653d966a403"
ES_SHA512_X86_64="d1956a9945b86099b1c89b246ec74ada294eab40f342a1af590f7dde7f69a3dce835f7f555dfeb1bc02726febc3facb3d92f52c8421b5d96cf803df16c1d4240"
ES_SHA512=""

# Upstream ESRally 2.x, rally-tracks / rally-teams (branch 7 for ES 7.x), and geonames corpus.
ESRALLY_VERSION="${ESRALLY_VERSION:-2.13.0}"
ES_PYPI_INDEX_URL="${ES_PYPI_INDEX_URL:-https://repo.huaweicloud.com/repository/pypi/simple}"
ES_RALLY_TRACKS_URL="${ES_RALLY_TRACKS_URL:-https://github.com/elastic/rally-tracks}"
ES_RALLY_TEAMS_URL="${ES_RALLY_TEAMS_URL:-https://github.com/elastic/rally-teams}"
ES_RALLY_TRACK_BRANCH="${ES_RALLY_TRACK_BRANCH:-7}"
ES_GEONAMES_CORPUS_URL="${ES_GEONAMES_CORPUS_URL:-https://rally-tracks.elastic.co/geonames/documents-2.json.bz2}"
ES_GEONAMES_CORPUS_1K_URL="${ES_GEONAMES_CORPUS_1K_URL:-https://rally-tracks.elastic.co/geonames/documents-2-1k.json.bz2}"
ES_GEONAMES_CORPUS_BYTES=265208777
ES_GEONAMES_CORPUS_UNCOMPRESSED_BYTES=3547613828
ES_GEONAMES_DOCUMENT_COUNT=11396503
ES_GEONAMES_CORPUS_1K_BYTES=20985

# Offline-first preset directories on the runner.
ES_OFFLINE_DIR="${ES_OFFLINE_DIR:-/home/runner/software/elasticsearch}"
ES_IMAGE_ARCHIVE_DIR="${ES_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
ES_CA_ANCHORS_DIR="${ES_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
ES_PRELOADED_IMAGE="${ES_PRELOADED_IMAGE:-}"

# Single-node container deployment and ESRally workload contract (identical across architectures).
ES_CONTAINER_CPUS="${ES_CONTAINER_CPUS:-64}"
ES_CONTAINER_MEMORY="${ES_CONTAINER_MEMORY:-256g}"
ES_HEAP_SIZE="${ES_HEAP_SIZE:-31g}"
ES_NOFILE="${ES_NOFILE:-655350}"
ES_NPROC="${ES_NPROC:-65535}"
ES_CLUSTER_NAME="${ES_CLUSTER_NAME:-es-perf}"
ES_NODE_NAME="${ES_NODE_NAME:-node-1}"
ES_CLUSTER_TIMEOUT_SECONDS="${ES_CLUSTER_TIMEOUT_SECONDS:-300}"

ES_RALLY_TRACK="${ES_RALLY_TRACK:-geonames}"
ES_RALLY_CHALLENGE="${ES_RALLY_CHALLENGE:-append-no-conflicts}"
ES_RALLY_BULK_CLIENTS="${ES_RALLY_BULK_CLIENTS:-8}"
ES_RALLY_BULK_SIZE="${ES_RALLY_BULK_SIZE:-5000}"
ES_RALLY_SHARDS="${ES_RALLY_SHARDS:-5}"
ES_RALLY_REPLICAS="${ES_RALLY_REPLICAS:-0}"
ES_RALLY_CLIENT_TIMEOUT="${ES_RALLY_CLIENT_TIMEOUT:-60}"
ES_ROUNDS="${ES_ROUNDS:-1}"
ES_RALLY_TEST_MODE="${ES_RALLY_TEST_MODE:-0}"

ES_ARCHIVE=""
ES_HOME=""
ES_RALLY_VENV=""
ES_RALLY_HOME=""
ES_RALLY_TRACK_PATH=""
ES_RUNTIME_DIR=""
ES_NODE_DIR=""
ES_HTTP_PORT=""
ES_TRANSPORT_PORT=""
ES_CONTAINER_IMAGE=""
ES_CONTAINER_NAME=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

log_message() {
    printf '[elasticsearch] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"
}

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
        *)
            log_message "ERROR: invalid build variant: ${PERF_VARIANT}"
            return 10
            ;;
    esac
}

validate_positive_int() {
    local name="$1" value="$2"
    if ! [[ "${value}" =~ ^[1-9][0-9]*$ ]]; then
        log_message "ERROR: ${name} must be a positive integer, got: ${value}"
        return 10
    fi
}

validate_non_negative_int() {
    local name="$1" value="$2"
    if ! [[ "${value}" =~ ^[0-9]+$ ]]; then
        log_message "ERROR: ${name} must be a non-negative integer, got: ${value}"
        return 10
    fi
}

sanitize_identifier() {
    printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9_.-]+/-/g; s/^-+//; s/-+$//'
}

github_download_url() {
    local url="$1"
    if [[ -n "${PERF_GITHUB_DOWNLOAD_PROXY}" && "${url}" == https://github.com/* ]]; then
        printf '%s/%s\n' "${PERF_GITHUB_DOWNLOAD_PROXY%/}" "${url}"
    else
        printf '%s\n' "${url}"
    fi
}

# Deterministic unprivileged port pair per run: HTTP + transport.
select_es_port_base() {
    local hash
    hash="$(printf '%s' "${PERF_RUN_ID}" | cksum | awk '{print $1}')"
    printf '%s\n' "$(( 20000 + (hash % 3000) * 10 ))"
}

configure_runtime_paths() {
    validate_variant || return $?
    if [[ "${SOFTWARE_VERSION}" != "7.10.2" ]]; then
        log_message "ERROR: only Elasticsearch 7.10.2 is adapted (requested: ${SOFTWARE_VERSION})"
        return 10
    fi
    if [[ "${ES_RALLY_TRACK}/${ES_RALLY_CHALLENGE}" != geonames/append-no-conflicts ]]; then
        log_message "ERROR: unsupported Rally workload ${ES_RALLY_TRACK}/${ES_RALLY_CHALLENGE}; expected geonames/append-no-conflicts"
        return 10
    fi
    validate_positive_int "ES_ROUNDS" "${ES_ROUNDS}" || return $?
    validate_positive_int "ES_RALLY_BULK_CLIENTS" "${ES_RALLY_BULK_CLIENTS}" || return $?
    validate_positive_int "ES_RALLY_BULK_SIZE" "${ES_RALLY_BULK_SIZE}" || return $?
    validate_positive_int "ES_RALLY_SHARDS" "${ES_RALLY_SHARDS}" || return $?
    validate_non_negative_int "ES_RALLY_REPLICAS" "${ES_RALLY_REPLICAS}" || return $?
    validate_positive_int "ES_RALLY_CLIENT_TIMEOUT" "${ES_RALLY_CLIENT_TIMEOUT}" || return $?
    case "${ES_RALLY_TEST_MODE}" in
        0|1) ;;
        *)
            log_message "ERROR: ES_RALLY_TEST_MODE must be 0 or 1, got: ${ES_RALLY_TEST_MODE}"
            return 10
            ;;
    esac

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
        *)
            log_message "ERROR: unsupported architecture: ${EXPECTED_ARCH}"
            return 10
            ;;
    esac

    ES_DOWNLOAD_URL="https://artifacts.elastic.co/downloads/elasticsearch/${ES_ARCHIVE_BASE}-${ES_PACKAGE_ARCH}.tar.gz"

    PERF_RUN_ID="${PERF_RUN_ID:-local-$(date -u '+%Y%m%dT%H%M%SZ')-$$}"
    if [[ -z "${PERF_WORK_DIR}" ]]; then
        PERF_WORK_DIR="/home/runner/boostkit-perf/elasticsearch/${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    fi
    if [[ -z "${RESULTS_DIR}" ]]; then
        if [[ "${PERF_VARIANT}" == "optimized" ]]; then
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/optimized/${PERF_RUN_ID}"
        else
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/${PERF_RUN_ID}"
        fi
    fi
    if [[ -z "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        PERF_ACTUAL_VERSION_FILE="${PERF_WORK_DIR}/actual_version.txt"
    fi

    ES_ARCHIVE="${PERF_WORK_DIR}/downloads/${ES_ARCHIVE_BASE}-${ES_PACKAGE_ARCH}.tar.gz"
    ES_HOME="${PERF_WORK_DIR}/elasticsearch-${SOFTWARE_VERSION}"
    ES_RALLY_VENV="${PERF_WORK_DIR}/esrally-venv"
    ES_RALLY_HOME="${PERF_WORK_DIR}/home/.rally"
    ES_RALLY_TRACK_PATH="${ES_RALLY_HOME}/benchmarks/tracks/default/${ES_RALLY_TRACK}"
    ES_RUNTIME_DIR="${PERF_WORK_DIR}/runtime"
    ES_NODE_DIR="${ES_RUNTIME_DIR}/${ES_NODE_NAME}"

    local port_base
    port_base="$(select_es_port_base)"
    ES_HTTP_PORT="${port_base}"
    ES_TRANSPORT_PORT="$(( port_base + 1 ))"

    local safe_run_id
    safe_run_id="$(sanitize_identifier "${PERF_RUN_ID}")"
    ES_CONTAINER_NAME="boostkit-elasticsearch-${EXPECTED_ARCH}-${safe_run_id}"
    TMPDIR="${PERF_WORK_DIR}/tmp"
    export TMPDIR
}

initialize_runtime() {
    configure_runtime_paths || return $?
    mkdir -p "${PERF_WORK_DIR}/tmp" "${PERF_WORK_DIR}/home" "${RESULTS_DIR}" || return 20
}

require_docker() {
    command -v docker >/dev/null 2>&1 || {
        log_message "ERROR: docker CLI is not installed on the runner"
        return 30
    }
    docker info >/dev/null 2>&1 || {
        log_message "ERROR: docker daemon is not accessible"
        return 30
    }
}

openeuler_image_url() {
    printf 'https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/%s/openEuler-docker.%s.tar.xz\n' \
        "${EXPECTED_ARCH}" "${EXPECTED_ARCH}"
}

prepare_elasticsearch_image() {
    local archive_name="openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    local sha_name="${archive_name}.sha256sum"
    local archive_path="" sha_path="" load_output="" loaded_image="" image_arch="" release=""

    if [[ -n "${ES_PRELOADED_IMAGE}" ]]; then
        ES_CONTAINER_IMAGE="${ES_PRELOADED_IMAGE}"
    else
        if [[ -f "${ES_IMAGE_ARCHIVE_DIR}/${archive_name}" && -f "${ES_IMAGE_ARCHIVE_DIR}/${sha_name}" ]]; then
            archive_path="${ES_IMAGE_ARCHIVE_DIR}/${archive_name}"
            sha_path="${ES_IMAGE_ARCHIVE_DIR}/${sha_name}"
            log_message "using offline openEuler image archive: ${archive_path}"
        else
            mkdir -p "${PERF_WORK_DIR}/image" || return 30
            archive_path="${PERF_WORK_DIR}/image/${archive_name}"
            sha_path="${PERF_WORK_DIR}/image/${sha_name}"
            local url
            url="$(openeuler_image_url)"
            log_message "downloading openEuler 24.03 LTS SP4 image archive: ${url}"
            local -a curl_proxy=()
            if [[ -n "${PERF_PROXY}" ]]; then
                curl_proxy=(--proxy "${PERF_PROXY}")
            fi
            curl "${curl_proxy[@]}" -fsSL --retry 3 --retry-all-errors --connect-timeout 30 \
                -o "${archive_path}" "${url}" || return 30
            curl "${curl_proxy[@]}" -fsSL --retry 3 --retry-all-errors --connect-timeout 30 \
                -o "${sha_path}" "${url}.sha256sum" || return 30
        fi

        local expected_sha actual_sha
        expected_sha="$(awk '{print $1; exit}' "${sha_path}")"
        actual_sha="$(sha256sum "${archive_path}" | awk '{print $1}')"
        if [[ -z "${expected_sha}" || "${expected_sha}" != "${actual_sha}" ]]; then
            log_message "ERROR: SHA-256 mismatch for ${archive_path}"
            return 30
        fi

        load_output="$(docker load --input "${archive_path}")" || return 30
        loaded_image="$(sed -nE 's/^Loaded image: (.+)$/\1/p' <<< "${load_output}" | tail -n 1)"
        if [[ -z "${loaded_image}" ]]; then
            loaded_image="$(sed -nE 's/^Loaded image ID: (.+)$/\1/p' <<< "${load_output}" | tail -n 1)"
        fi
        [[ -n "${loaded_image}" ]] || {
            log_message "ERROR: cannot determine loaded image name from docker load output: ${load_output}"
            return 30
        }
        ES_CONTAINER_IMAGE="${loaded_image}"
    fi

    image_arch="$(docker image inspect --format '{{.Architecture}}' "${ES_CONTAINER_IMAGE}")" || return 30
    case "${EXPECTED_ARCH}:${image_arch}" in
        x86_64:amd64|aarch64:arm64) ;;
        *)
            log_message "ERROR: loaded image architecture is ${image_arch}, expected ${EXPECTED_ARCH}"
            return 30
            ;;
    esac

    release="$(docker run --rm --network=none "${ES_CONTAINER_IMAGE}" cat /etc/os-release)" || return 30
    if ! (grep -Eq '^ID="?openEuler"?$' <<< "${release}" && grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}"); then
        log_message "ERROR: container image is not openEuler 24.03 LTS SP4"
        return 30
    fi
    log_message "openEuler image ready: ${ES_CONTAINER_IMAGE}"
}

require_elasticsearch_container() {
    local -a cert_mount=() git_mount=() offline_mount=()
    require_docker || return $?
    if docker container inspect "${ES_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "ERROR: refusing to reuse an existing container: ${ES_CONTAINER_NAME}"
        return 40
    fi
    prepare_elasticsearch_image || return $?
    if [[ -n "${PERF_PROXY}" ]]; then
        [[ -d "${ES_CA_ANCHORS_DIR}" ]] || {
            log_message "ERROR: proxy CA anchors directory missing: ${ES_CA_ANCHORS_DIR}"
            return 30
        }
        cert_mount+=(--mount "type=bind,source=${ES_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    if [[ -f /home/runner/.gitconfig ]]; then
        git_mount+=(--mount "type=bind,source=/home/runner/.gitconfig,target=/home/runner/.gitconfig,readonly")
    fi
    if [[ -d "${ES_OFFLINE_DIR}" ]]; then
        offline_mount+=(--mount "type=bind,source=${ES_OFFLINE_DIR},target=${ES_OFFLINE_DIR},readonly")
    fi

    mkdir -p "${PERF_WORK_DIR}/home" "${PERF_WORK_DIR}/tmp" || return 30
    docker run --detach --name "${ES_CONTAINER_NAME}" \
        --label "boostkit.elasticsearch.run-id=${PERF_RUN_ID}" \
        --network=host \
        --ulimit "nofile=${ES_NOFILE}:${ES_NOFILE}" \
        --ulimit "nproc=${ES_NPROC}:${ES_NPROC}" \
        --cpus="${ES_CONTAINER_CPUS}" \
        --memory="${ES_CONTAINER_MEMORY}" \
        --user "$(id -u):$(id -g)" \
        --env "HOME=${PERF_WORK_DIR}/home" \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount "type=bind,source=/etc/passwd,target=/etc/passwd,readonly" \
        --mount "type=bind,source=/etc/group,target=/etc/group,readonly" \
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
    local running label
    running="$(docker inspect --format '{{.State.Running}}' "${ES_CONTAINER_NAME}" 2>/dev/null || true)"
    label="$(docker inspect --format '{{index .Config.Labels "boostkit.elasticsearch.run-id"}}' "${ES_CONTAINER_NAME}" 2>/dev/null || true)"
    if [[ "${running}" != "true" || "${label}" != "${PERF_RUN_ID}" ]]; then
        log_message "ERROR: managed Elasticsearch container is unavailable or mismatched: ${ES_CONTAINER_NAME}"
        return 40
    fi
}

container_exec() {
    local -a proxy=() git_config=()
    if [[ -n "${PERF_PROXY}" ]]; then
        proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}" -e "HTTP_PROXY=${PERF_PROXY}" -e "HTTPS_PROXY=${PERF_PROXY}" -e "no_proxy=127.0.0.1,localhost" -e "NO_PROXY=127.0.0.1,localhost")
    fi
    if [[ -f /home/runner/.gitconfig ]]; then
        git_config=(-e "GIT_CONFIG_GLOBAL=/home/runner/.gitconfig")
    fi
    docker exec "${proxy[@]}" \
        -e "HOME=${PERF_WORK_DIR}/home" \
        -e "TMPDIR=${TMPDIR}" \
        "${git_config[@]}" \
        "${ES_CONTAINER_NAME}" "$@"
}

container_exec_root() {
    local -a proxy=()
    if [[ -n "${PERF_PROXY}" ]]; then
        proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}" -e "HTTP_PROXY=${PERF_PROXY}" -e "HTTPS_PROXY=${PERF_PROXY}" -e "no_proxy=127.0.0.1,localhost" -e "NO_PROXY=127.0.0.1,localhost")
    fi
    docker exec --user 0 "${proxy[@]}" "${ES_CONTAINER_NAME}" "$@"
}

remove_elasticsearch_container() {
    command -v docker >/dev/null 2>&1 || return 0
    docker container inspect "${ES_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    if [[ "$(docker inspect --format '{{index .Config.Labels "boostkit.elasticsearch.run-id"}}' "${ES_CONTAINER_NAME}" 2>/dev/null)" != "${PERF_RUN_ID}" ]]; then
        log_message "ERROR: refusing to remove container without matching run label: ${ES_CONTAINER_NAME}"
        return 70
    fi
    docker stop --time 60 "${ES_CONTAINER_NAME}" >/dev/null || return 70
    docker rm "${ES_CONTAINER_NAME}" >/dev/null || return 70
    log_message "removed task-private Elasticsearch container: ${ES_CONTAINER_NAME}"
}

es_http_url() {
    printf 'http://127.0.0.1:%s\n' "${ES_HTTP_PORT}"
}

es_rally_track_params() {
    printf 'number_of_shards:%s,number_of_replicas:%s,bulk_indexing_clients:%s,bulk_size:%s\n' \
        "${ES_RALLY_SHARDS}" "${ES_RALLY_REPLICAS}" "${ES_RALLY_BULK_CLIENTS}" "${ES_RALLY_BULK_SIZE}"
}
