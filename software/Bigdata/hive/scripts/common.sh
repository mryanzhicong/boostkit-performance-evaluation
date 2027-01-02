#!/usr/bin/env bash
set -euo pipefail

CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_NAME="hive"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-3.1.0}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
PERF_PROXY="${PERF_PROXY:-}"

HIVE_OFFLINE_DIR="${HIVE_OFFLINE_DIR:-/home/runner/software/hive}"
HIVE_IMAGE_ARCHIVE_DIR="${HIVE_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
HIVE_CA_ANCHORS_DIR="${HIVE_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
HIVE_PRELOADED_IMAGE="${HIVE_PRELOADED_IMAGE:-}"

HIVE_CONTAINER_CPUS="${HIVE_CONTAINER_CPUS:-64}"
HIVE_CONTAINER_MEMORY="${HIVE_CONTAINER_MEMORY:-256g}"
HIVE_CONTAINER_MEMORY_SWAP="${HIVE_CONTAINER_MEMORY_SWAP:-${HIVE_CONTAINER_MEMORY}}"
HIVE_CPUSET="${HIVE_CPUSET:-}"
HIVE_MEMSET="${HIVE_MEMSET:-}"
HIVE_NUMA_NODES="${HIVE_NUMA_NODES:-}"
HIVE_NOFILE="${HIVE_NOFILE:-655350}"
HIVE_NPROC="${HIVE_NPROC:-65535}"

# Dataset scale adapts to the runner: aarch64 (2.5TB) keeps SF100;
# x86_64 (622GB shared /home) uses SF30 (matches assets.py/runtime.py).
if [ -z "${HIVE_SCALE:-}" ]; then
    if [ "${EXPECTED_ARCH:-}" = "x86_64" ]; then HIVE_SCALE=30; else HIVE_SCALE=100; fi
fi
HIVE_DB_NAME="${HIVE_DB_NAME:-tpcds_bin_partitioned_decimal_orc_${HIVE_SCALE}}"
HIVE_REPLICATION="${HIVE_REPLICATION:-1}"
HIVE_YARN_MEMORY_MB="${HIVE_YARN_MEMORY_MB:-230000}"
HIVE_YARN_VCORES="${HIVE_YARN_VCORES:-${HIVE_CONTAINER_CPUS}}"
HIVE_TEZ_CONTAINER_MB="${HIVE_TEZ_CONTAINER_MB:-7168}"
HIVE_REDUCERS_MAX="${HIVE_REDUCERS_MAX:-200}"
HIVE_QUERY_TIMEOUT_SECONDS="${HIVE_QUERY_TIMEOUT_SECONDS:-1800}"
HIVE_QUERY_RETRIES="${HIVE_QUERY_RETRIES:-1}"
HIVE_DAG_INIT_STALL_SECONDS="${HIVE_DAG_INIT_STALL_SECONDS:-600}"
HIVE_DAG_FLAT_STALL_SECONDS="${HIVE_DAG_FLAT_STALL_SECONDS:-1800}"
HIVE_DATA_GEN_TIMEOUT_SECONDS="${HIVE_DATA_GEN_TIMEOUT_SECONDS:-28800}"
HIVE_START_TIMEOUT_SECONDS="${HIVE_START_TIMEOUT_SECONDS:-600}"

HADOOP_VERSION="${HADOOP_VERSION:-3.2.0}"
TEZ_VERSION="${TEZ_VERSION:-0.10.0}"
ZOOKEEPER_VERSION="${ZOOKEEPER_VERSION:-3.6.2}"
JDK_VERSION="${JDK_VERSION:-8u252}"

HIVE_IMAGE=""
HIVE_CONTAINER_NAME=""
HIVE_IMAGE_FILE=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"

log_message() { printf '[hive] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"; }
log_error() { printf '[hive] [%s] ERROR: %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*" >&2; }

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
        *) log_error "invalid build variant: ${PERF_VARIANT}"; return 10 ;;
    esac
}

validate_positive_int() {
    local name="$1" value="$2" min_val="${3:-1}"
    if [[ ! "${value}" =~ ^[0-9]+$ ]] || (( value < min_val )); then
        log_error "${name} must be an integer >= ${min_val}, got: ${value}"
        return 10
    fi
}

configure_runtime_paths() {
    validate_variant || return $?
    if [[ "${SOFTWARE_VERSION}" != "3.1.0" ]]; then
        log_error "only Hive 3.1.0 is adapted, got: ${SOFTWARE_VERSION}"
        return 10
    fi
    validate_positive_int "HIVE_SCALE" "${HIVE_SCALE}" 2 || return $?
    validate_positive_int "HIVE_REPLICATION" "${HIVE_REPLICATION}" 1 || return $?
    validate_positive_int "HIVE_CONTAINER_CPUS" "${HIVE_CONTAINER_CPUS}" 1 || return $?
    validate_positive_int "HIVE_YARN_MEMORY_MB" "${HIVE_YARN_MEMORY_MB}" 1024 || return $?
    validate_positive_int "HIVE_TEZ_CONTAINER_MB" "${HIVE_TEZ_CONTAINER_MB}" 512 || return $?
    validate_positive_int "HIVE_REDUCERS_MAX" "${HIVE_REDUCERS_MAX}" 1 || return $?

    PERF_RUN_ID="${PERF_RUN_ID:-local-$(date -u '+%Y%m%dT%H%M%SZ')-$$}"
    [[ "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]] || {
        log_error "PERF_RUN_ID contains unsafe characters: ${PERF_RUN_ID}"
        return 10
    }
    EXPECTED_ARCH="$(normalize_architecture "${EXPECTED_ARCH}")"
    case "${EXPECTED_ARCH}" in
        x86_64|aarch64) ;;
        *) log_error "unsupported expected architecture: ${EXPECTED_ARCH}"; return 20 ;;
    esac
    if [[ -z "${HIVE_NUMA_NODES}" ]]; then
        if [[ "${EXPECTED_ARCH}" == "aarch64" ]]; then
            HIVE_NUMA_NODES=1
        else
            HIVE_NUMA_NODES=2
        fi
    fi
    validate_positive_int "HIVE_NUMA_NODES" "${HIVE_NUMA_NODES}" 1 || return $?

    if [[ -z "${RESULTS_DIR}" ]]; then
        RESULTS_DIR="${CASE_DIR}/results/${SOFTWARE_VERSION}/${PERF_RUN_ID}"
    elif [[ "${RESULTS_DIR}" != /* ]]; then
        RESULTS_DIR="$(pwd -P)/${RESULTS_DIR}"
    fi
    if [[ -z "${PERF_WORK_DIR}" ]]; then
        PERF_WORK_DIR="/home/runner/boostkit-perf/hive/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    elif [[ "${PERF_WORK_DIR}" != /* ]]; then
        log_error "PERF_WORK_DIR must be absolute: ${PERF_WORK_DIR}"
        return 10
    fi

    PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-${RESULTS_DIR}/actual-version.txt}"
    HIVE_CONTAINER_NAME="boostkit-hive-${EXPECTED_ARCH}-${PERF_RUN_ID}"
    HIVE_IMAGE_FILE="${PERF_WORK_DIR}/container-image.txt"
    HIVE_DB_NAME="${HIVE_DB_NAME:-tpcds_bin_partitioned_decimal_orc_${HIVE_SCALE}}"

    export CASE_DIR SOFTWARE_NAME SOFTWARE_VERSION PERF_VARIANT EXPECTED_ARCH
    export PERF_RUN_ID PERF_WORK_DIR RESULTS_DIR PERF_ACTUAL_VERSION_FILE PERF_PROXY
    export HIVE_OFFLINE_DIR HIVE_IMAGE_ARCHIVE_DIR HIVE_CA_ANCHORS_DIR HIVE_PRELOADED_IMAGE
    export HIVE_CONTAINER_CPUS HIVE_CONTAINER_MEMORY HIVE_CONTAINER_MEMORY_SWAP
    export HIVE_CPUSET HIVE_MEMSET HIVE_NUMA_NODES HIVE_NOFILE HIVE_NPROC
    export HIVE_SCALE HIVE_DB_NAME HIVE_REPLICATION HIVE_YARN_MEMORY_MB HIVE_YARN_VCORES
    export HIVE_TEZ_CONTAINER_MB HIVE_REDUCERS_MAX
    export HIVE_QUERY_TIMEOUT_SECONDS HIVE_QUERY_RETRIES HIVE_DAG_INIT_STALL_SECONDS HIVE_DAG_FLAT_STALL_SECONDS
    export HIVE_DATA_GEN_TIMEOUT_SECONDS HIVE_START_TIMEOUT_SECONDS
    export HADOOP_VERSION TEZ_VERSION ZOOKEEPER_VERSION JDK_VERSION
    export HIVE_CONTAINER_NAME HIVE_IMAGE_FILE
    export BENCH_UID="$(id -u)"
    export BENCH_GID="$(id -g)"
}

initialize_runtime() {
    configure_runtime_paths || return $?
    mkdir -p "${PERF_WORK_DIR}" "${RESULTS_DIR}" "${PERF_WORK_DIR}/tmp" "${PERF_WORK_DIR}/home"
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
        log_error "an accessible Docker daemon is required for the Hive container"
        return 30
    }
}

prepare_hive_image() {
    local name="openEuler-docker.${EXPECTED_ARCH}.tar.xz" archive checksum expected actual
    local loaded image_arch release
    local url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${name}"

    require_docker || return $?
    if [[ -n "${HIVE_PRELOADED_IMAGE}" ]]; then
        docker image inspect "${HIVE_PRELOADED_IMAGE}" >/dev/null 2>&1 || {
            log_error "HIVE_PRELOADED_IMAGE is not available: ${HIVE_PRELOADED_IMAGE}"
            return 30
        }
        HIVE_IMAGE="${HIVE_PRELOADED_IMAGE}"
    else
        if [[ -s "${HIVE_IMAGE_ARCHIVE_DIR}/${name}" ]]; then
            archive="${HIVE_IMAGE_ARCHIVE_DIR}/${name}"
        else
            archive="${PERF_WORK_DIR}/${name}"
            with_network_proxy curl -fSL --retry 3 --connect-timeout 30 --max-time 900 -o "${archive}" "${url}" || return 30
        fi
        if [[ -s "${HIVE_IMAGE_ARCHIVE_DIR}/${name}.sha256sum" ]]; then
            checksum="${HIVE_IMAGE_ARCHIVE_DIR}/${name}.sha256sum"
        else
            checksum="${PERF_WORK_DIR}/${name}.sha256sum"
            with_network_proxy curl -fSL --retry 3 --connect-timeout 30 --max-time 120 -o "${checksum}" "${url}.sha256sum" || return 30
        fi
        expected="$(awk 'NR == 1 {print $1}' "${checksum}")"
        [[ "${expected}" =~ ^[[:xdigit:]]{64}$ ]] || { log_error "invalid image SHA-256"; return 30; }
        actual="$(sha256sum "${archive}")"
        [[ "${actual%% *}" == "${expected,,}" ]] || { log_error "image SHA-256 mismatch"; return 30; }
        loaded="$(docker load --input "${archive}")" || return 30
        HIVE_IMAGE="$(printf '%s\n' "${loaded}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
        [[ -n "${HIVE_IMAGE}" ]] || { log_error "docker load reported no image"; return 30; }
    fi

    image_arch="$(docker image inspect --format '{{.Architecture}}' "${HIVE_IMAGE}")" || return 30
    case "${EXPECTED_ARCH}:${image_arch}" in
        x86_64:amd64|aarch64:arm64) ;;
        *) log_error "loaded image architecture is ${image_arch}, expected ${EXPECTED_ARCH}"; return 30 ;;
    esac
    release="$(docker run --rm --network=none "${HIVE_IMAGE}" cat /etc/os-release)" || return 30
    grep -Eq '^ID="?openEuler"?$' <<< "${release}" && grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}" || {
        log_error "image is not openEuler 24.03 LTS SP4"
        return 30
    }
    printf '%s\n' "${HIVE_IMAGE}" > "${HIVE_IMAGE_FILE}" || return 30
    docker image inspect --format '{{json .}}' "${HIVE_IMAGE}" > "${RESULTS_DIR}/container-image.json" || return 30
    log_message "openEuler image ready: ${HIVE_IMAGE}"
}

create_hive_container() {
    local -a cert_mount=() proxy_env=() pin_args=()
    local resolved_cpuset resolved_memset
    require_docker || return $?
    docker container inspect "${HIVE_CONTAINER_NAME}" >/dev/null 2>&1 && {
        log_error "refusing to reuse an existing container: ${HIVE_CONTAINER_NAME}"
        return 40
    }
    prepare_hive_image || return $?

    # Resolve NUMA-aligned CPU/memory pinning from host topology (or explicit overrides).
    read -r resolved_cpuset resolved_memset < <(
        python3 "${CASE_DIR}/scripts/assets.py" resolve-numa
    ) || {
        log_error "failed to resolve NUMA pinning for ${HIVE_CONTAINER_CPUS} CPUs across ${HIVE_NUMA_NODES} node(s)"
        return 30
    }
    HIVE_CPUSET="${resolved_cpuset}"
    HIVE_MEMSET="${resolved_memset}"
    export HIVE_CPUSET HIVE_MEMSET
    if [[ -n "${HIVE_CPUSET}" && "${HIVE_CPUSET}" != "none" ]]; then
        pin_args+=(--cpuset-cpus="${HIVE_CPUSET}")
    fi
    if [[ -n "${HIVE_MEMSET}" && "${HIVE_MEMSET}" != "none" ]]; then
        pin_args+=(--cpuset-mems="${HIVE_MEMSET}")
    fi

    if [[ -n "${PERF_PROXY}" ]]; then
        [[ -d "${HIVE_CA_ANCHORS_DIR}" ]] || { log_error "proxy CA anchors missing: ${HIVE_CA_ANCHORS_DIR}"; return 30; }
        cert_mount+=(--mount "type=bind,source=${HIVE_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
        proxy_env+=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}" -e "NO_PROXY=localhost,127.0.0.1,server1" -e "no_proxy=localhost,127.0.0.1,server1")
    fi

    docker run --detach --name "${HIVE_CONTAINER_NAME}" \
        --hostname server1 \
        --network bridge \
        --label "boostkit.hive.run-id=${PERF_RUN_ID}" \
        --cpus="${HIVE_CONTAINER_CPUS}" \
        --memory="${HIVE_CONTAINER_MEMORY}" \
        --memory-swap="${HIVE_CONTAINER_MEMORY_SWAP}" \
        "${pin_args[@]}" \
        --ulimit "nofile=${HIVE_NOFILE}:${HIVE_NOFILE}" \
        --ulimit "nproc=${HIVE_NPROC}:${HIVE_NPROC}" \
        --ulimit "memlock=-1:-1" \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount "type=bind,source=${CASE_DIR},target=${CASE_DIR},readonly" \
        "${cert_mount[@]}" "${proxy_env[@]}" \
        "${HIVE_IMAGE}" sleep infinity >/dev/null || return 40

    if [[ -n "${PERF_PROXY}" ]]; then
        docker exec "${HIVE_CONTAINER_NAME}" update-ca-trust extract || return 30
    fi
    if docker exec "${HIVE_CONTAINER_NAME}" test -f /etc/yum.repos.d/openEuler.repo; then
        docker exec "${HIVE_CONTAINER_NAME}" sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's,repo.openeuler.org,repo.huaweicloud.com/openeuler,g' \
            /etc/yum.repos.d/openEuler.repo || return 30
    fi
    log_message "created task-private Hive container: ${HIVE_CONTAINER_NAME} (cpus=${HIVE_CONTAINER_CPUS}, cpuset=${HIVE_CPUSET}, mems=${HIVE_MEMSET}, mem=${HIVE_CONTAINER_MEMORY})"
}

check_hive_container() {
    require_docker || return $?
    [[ "$(docker inspect --format '{{.State.Running}}' "${HIVE_CONTAINER_NAME}" 2>/dev/null)" == "true" ]] || {
        log_error "managed Hive container is not running: ${HIVE_CONTAINER_NAME}"
        return 40
    }
    [[ "$(docker inspect --format '{{index .Config.Labels "boostkit.hive.run-id"}}' "${HIVE_CONTAINER_NAME}" 2>/dev/null)" == "${PERF_RUN_ID}" ]] || {
        log_error "container run-id label mismatch: ${HIVE_CONTAINER_NAME}"
        return 40
    }
}

run_in_container() {
    local action="$1"
    docker exec \
        -e "PERF_WORK_DIR=${PERF_WORK_DIR}" \
        -e "RESULTS_DIR=${RESULTS_DIR}" \
        -e "PERF_RUN_ID=${PERF_RUN_ID}" \
        -e "PERF_ACTUAL_VERSION_FILE=${PERF_ACTUAL_VERSION_FILE}" \
        -e "EXPECTED_ARCH=${EXPECTED_ARCH}" \
        -e "SOFTWARE_VERSION=${SOFTWARE_VERSION}" \
        -e "BENCH_UID=${BENCH_UID}" \
        -e "BENCH_GID=${BENCH_GID}" \
        -e "HIVE_SCALE=${HIVE_SCALE}" \
        -e "HIVE_DB_NAME=${HIVE_DB_NAME}" \
        -e "HIVE_REPLICATION=${HIVE_REPLICATION}" \
        -e "HIVE_CONTAINER_CPUS=${HIVE_CONTAINER_CPUS}" \
        -e "HIVE_CONTAINER_MEMORY=${HIVE_CONTAINER_MEMORY}" \
        -e "HIVE_CPUSET=${HIVE_CPUSET}" \
        -e "HIVE_MEMSET=${HIVE_MEMSET}" \
        -e "HIVE_NUMA_NODES=${HIVE_NUMA_NODES}" \
        -e "HIVE_YARN_MEMORY_MB=${HIVE_YARN_MEMORY_MB}" \
        -e "HIVE_YARN_VCORES=${HIVE_YARN_VCORES}" \
        -e "HIVE_TEZ_CONTAINER_MB=${HIVE_TEZ_CONTAINER_MB}" \
        -e "HIVE_REDUCERS_MAX=${HIVE_REDUCERS_MAX}" \
        -e "HIVE_QUERY_TIMEOUT_SECONDS=${HIVE_QUERY_TIMEOUT_SECONDS}" \
        -e "HIVE_QUERY_RETRIES=${HIVE_QUERY_RETRIES}" \
        -e "HIVE_DAG_INIT_STALL_SECONDS=${HIVE_DAG_INIT_STALL_SECONDS}" \
        -e "HIVE_DAG_FLAT_STALL_SECONDS=${HIVE_DAG_FLAT_STALL_SECONDS}" \
        -e "HIVE_DATA_GEN_TIMEOUT_SECONDS=${HIVE_DATA_GEN_TIMEOUT_SECONDS}" \
        -e "HIVE_START_TIMEOUT_SECONDS=${HIVE_START_TIMEOUT_SECONDS}" \
        -e "HADOOP_VERSION=${HADOOP_VERSION}" \
        -e "TEZ_VERSION=${TEZ_VERSION}" \
        -e "ZOOKEEPER_VERSION=${ZOOKEEPER_VERSION}" \
        -e "JDK_VERSION=${JDK_VERSION}" \
        "${HIVE_CONTAINER_NAME}" \
        python3 "${CASE_DIR}/scripts/runtime.py" "${action}"
}

remove_hive_container() {
    command -v docker >/dev/null 2>&1 || return 0
    docker container inspect "${HIVE_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    [[ "$(docker inspect --format '{{index .Config.Labels "boostkit.hive.run-id"}}' "${HIVE_CONTAINER_NAME}" 2>/dev/null)" == "${PERF_RUN_ID}" ]] || {
        log_error "refusing to remove container without matching run label: ${HIVE_CONTAINER_NAME}"
        return 70
    }
    docker stop --time 120 "${HIVE_CONTAINER_NAME}" >/dev/null || return 70
    docker rm "${HIVE_CONTAINER_NAME}" >/dev/null || return 70
    log_message "removed task-private Hive container: ${HIVE_CONTAINER_NAME}"
}
