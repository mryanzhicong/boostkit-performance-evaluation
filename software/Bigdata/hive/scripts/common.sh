#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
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
HIVE_NOFILE="${HIVE_NOFILE:-655350}"
HIVE_NPROC="${HIVE_NPROC:-65535}"
HIVE_SCALE="${HIVE_SCALE:-100}"
HIVE_DB_NAME="${HIVE_DB_NAME:-tpcds_bin_partitioned_varchar_orc_${HIVE_SCALE}}"
HIVE_REPLICATION="${HIVE_REPLICATION:-3}"
HIVE_TEZ_CONTAINER_MB="${HIVE_TEZ_CONTAINER_MB:-7168}"
HIVE_START_TIMEOUT_SECONDS="${HIVE_START_TIMEOUT_SECONDS:-1800}"

HADOOP_VERSION="${HADOOP_VERSION:-3.2.0}"
TEZ_VERSION="${TEZ_VERSION:-0.10.0}"
ZOOKEEPER_VERSION="${ZOOKEEPER_VERSION:-3.6.2}"
JDK_VERSION="${JDK_VERSION:-8u252}"

HADOOP_URL="https://archive.apache.org/dist/hadoop/common/hadoop-${HADOOP_VERSION}/hadoop-${HADOOP_VERSION}.tar.gz"
TEZ_ARM_URL="https://mirrors.huaweicloud.com/kunpeng/archive/kunpeng_solution/bigdata/Compatibility/openeuler_lts_sp1/tez-${TEZ_VERSION}.tar.gz"
TEZ_X86_URL="https://repo.huaweicloud.com/apache/tez/${TEZ_VERSION}/apache-tez-${TEZ_VERSION}-bin.tar.gz"
HIVE_URL="https://archive.apache.org/dist/hive/hive-${SOFTWARE_VERSION}/apache-hive-${SOFTWARE_VERSION}-bin.tar.gz"
ZK_URL="https://archive.apache.org/dist/zookeeper/zookeeper-${ZOOKEEPER_VERSION}/apache-zookeeper-${ZOOKEEPER_VERSION}-bin.tar.gz"
JDK_ARM_URL="https://github.com/AdoptOpenJDK/openjdk8-binaries/releases/download/jdk${JDK_VERSION}-b09/OpenJDK8U-jdk_aarch64_linux_hotspot_${JDK_VERSION}b09.tar.gz"
JDK_X86_URL="https://github.com/AdoptOpenJDK/openjdk8-binaries/releases/download/jdk${JDK_VERSION}-b09/OpenJDK8U-jdk_x64_linux_hotspot_${JDK_VERSION}b09.tar.gz"
SNAPPY_ARM_URL="https://repo.huaweicloud.com/kunpeng/maven/org/xerial/snappy/snappy-java/1.0.5/snappy-java-1.0.5.jar"
LEVELDB_ARM_URL="https://mirror.iscas.ac.cn/kunpeng/maven/org/fusesource/leveldbjni/leveldbjni-all/1.8/leveldbjni-all-1.8.jar"
CONNECTOR_URL="https://repo1.maven.org/maven2/mysql/mysql-connector-java/5.1.49/mysql-connector-java-5.1.49.jar"

HIVE_IMAGE=""
HIVE_CONTAINER_NAME=""
HIVE_PORTS_BASE=""
HADOOP_HOME=""
HIVE_PKG_HOME=""
TEZ_HOME=""
ZK_HOME=""
JAVA_HOME=""
HIVE_RUNTIME_DIR=""
HIVE_TESTBENCH_DIR=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"

log_message() { printf '[hive] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"; }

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

# One unprivileged block of service ports per run.
select_hive_port_base() {
    local hash
    hash="$(printf '%s' "${PERF_RUN_ID}" | cksum | awk '{print $1}')"
    printf '%s\n' "$(( 20000 + (hash % 3000) * 10 ))"
}
hn_port() { printf '%s\n' "$(( HIVE_PORTS_BASE + $1 ))"; }
hdfs_port() { hn_port 0; }
nn_http_port() { hn_port 1; }
yarn_port() { hn_port 2; }
zk_port() { hn_port 3; }
metastore_port() { hn_port 4; }
hiveserver2_port() { hn_port 5; }

configure_runtime_paths() {
    validate_variant || return $?
    if [[ "${SOFTWARE_VERSION}" != 3.1.0 ]]; then
        log_message "ERROR: only Hive 3.1.0 is adapted"; return 10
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
        PERF_WORK_DIR="/home/runner/boostkit-perf/hive/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    elif [[ "${PERF_WORK_DIR}" != /* ]]; then
        log_message "ERROR: PERF_WORK_DIR must be absolute"; return 10
    fi
    TMPDIR="${PERF_WORK_DIR}/tmp"
    PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-${RESULTS_DIR}/actual-version.txt}"
    HADOOP_HOME="${PERF_WORK_DIR}/hadoop-${HADOOP_VERSION}"
    HIVE_PKG_HOME="${PERF_WORK_DIR}/apache-hive-${SOFTWARE_VERSION}-bin"
    TEZ_HOME="${PERF_WORK_DIR}/apache-tez-${TEZ_VERSION}-bin"
    ZK_HOME="${PERF_WORK_DIR}/apache-zookeeper-${ZOOKEEPER_VERSION}-bin"
    JAVA_HOME="${PERF_WORK_DIR}/jdk${JDK_VERSION}"
    HIVE_RUNTIME_DIR="${PERF_WORK_DIR}/runtime"
    HIVE_TESTBENCH_DIR="${PERF_WORK_DIR}/hive-testbench"
    HIVE_CONTAINER_NAME="boostkit-hive-${EXPECTED_ARCH}-${PERF_RUN_ID}"
    HIVE_PORTS_BASE="$(select_hive_port_base)"

    export SOFTWARE_VERSION PERF_VARIANT EXPECTED_ARCH PERF_RUN_ID PERF_WORK_DIR RESULTS_DIR
    export TMPDIR PERF_ACTUAL_VERSION_FILE HADOOP_HOME HIVE_PKG_HOME TEZ_HOME ZK_HOME JAVA_HOME
    export HIVE_RUNTIME_DIR HIVE_TESTBENCH_DIR HIVE_CONTAINER_NAME HIVE_PORTS_BASE
    export HIVE_SCALE HIVE_DB_NAME HIVE_REPLICATION HIVE_TEZ_CONTAINER_MB HIVE_START_TIMEOUT_SECONDS
    export HIVE_CONTAINER_CPUS HIVE_CONTAINER_MEMORY HIVE_NOFILE HIVE_NPROC
    export HADOOP_VERSION TEZ_VERSION ZOOKEEPER_VERSION JDK_VERSION
    export HADOOP_URL TEZ_ARM_URL TEZ_X86_URL HIVE_URL ZK_URL JDK_ARM_URL JDK_X86_URL
    export SNAPPY_ARM_URL LEVELDB_ARM_URL CONNECTOR_URL HIVE_OFFLINE_DIR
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
        log_message "ERROR: an accessible Docker daemon is required for the Hive container"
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
            log_message "ERROR: HIVE_PRELOADED_IMAGE is not available: ${HIVE_PRELOADED_IMAGE}"
            return 30
        }
        HIVE_IMAGE="${HIVE_PRELOADED_IMAGE}"
    else
        if [[ -s "${HIVE_IMAGE_ARCHIVE_DIR}/${name}" ]]; then
            archive="${HIVE_IMAGE_ARCHIVE_DIR}/${name}"
        else
            archive="${PERF_WORK_DIR}/${name}"
            with_network_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${archive}" "${url}" || return 30
        fi
        if [[ -s "${HIVE_IMAGE_ARCHIVE_DIR}/${name}.sha256sum" ]]; then
            checksum="${HIVE_IMAGE_ARCHIVE_DIR}/${name}.sha256sum"
        else
            checksum="${PERF_WORK_DIR}/${name}.sha256sum"
            with_network_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${url}.sha256sum" || return 30
        fi
        expected="$(awk 'NR == 1 {print $1}' "${checksum}")"
        [[ "${expected}" =~ ^[[:xdigit:]]{64}$ ]] || { log_message "ERROR: invalid image SHA-256"; return 30; }
        actual="$(sha256sum "${archive}")"
        [[ "${actual%% *}" == "${expected,,}" ]] || { log_message "ERROR: image SHA-256 mismatch"; return 30; }
        loaded="$(docker load --input "${archive}")" || return 30
        HIVE_IMAGE="$(printf '%s\n' "${loaded}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
        [[ -n "${HIVE_IMAGE}" ]] || { log_message "ERROR: docker load reported no image"; return 30; }
        image_arch="$(docker image inspect --format '{{.Architecture}}' "${HIVE_IMAGE}")" || return 30
        case "${EXPECTED_ARCH}:${image_arch}" in
            x86_64:amd64|aarch64:arm64) ;;
            *) log_message "ERROR: loaded image architecture is ${image_arch}, expected ${EXPECTED_ARCH}"; return 30 ;;
        esac
    fi
    release="$(docker run --rm --network=none "${HIVE_IMAGE}" cat /etc/os-release)" || return 30
    grep -Eq '^ID="?openEuler"?$' <<< "${release}" && grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}" || {
        log_message "ERROR: image is not openEuler 24.03 LTS SP4"; return 30
    }
    log_message "openEuler image ready: ${HIVE_IMAGE}"
}

require_hive_container() {
    local -a cert_mount=() offline_mount=()
    require_docker || return $?
    docker container inspect "${HIVE_CONTAINER_NAME}" >/dev/null 2>&1 && {
        log_message "ERROR: refusing to reuse an existing container: ${HIVE_CONTAINER_NAME}"
        return 40
    }
    prepare_hive_image || return $?
    if [[ -n "${PERF_PROXY}" ]]; then
        [[ -d "${HIVE_CA_ANCHORS_DIR}" ]] || { log_message "ERROR: proxy CA anchors missing"; return 30; }
        cert_mount+=(--mount "type=bind,source=${HIVE_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    [[ -d "${HIVE_OFFLINE_DIR}" ]] && offline_mount+=(--mount "type=bind,source=${HIVE_OFFLINE_DIR},target=${HIVE_OFFLINE_DIR},readonly")
    mkdir -p "${PERF_WORK_DIR}/home" || return 30
    # No --privileged and no host sysctl besides the two allowed parameters.
    docker run --detach --name "${HIVE_CONTAINER_NAME}" \
        --label "boostkit.hive.run-id=${PERF_RUN_ID}" --network=host \
        --ulimit "nofile=${HIVE_NOFILE}:${HIVE_NOFILE}" \
        --ulimit "nproc=${HIVE_NPROC}:${HIVE_NPROC}" \
        --cpus="${HIVE_CONTAINER_CPUS}" --memory="${HIVE_CONTAINER_MEMORY}" \
        --user "$(id -u):$(id -g)" \
        --env "HOME=${PERF_WORK_DIR}/home" \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
        "${cert_mount[@]}" "${offline_mount[@]}" \
        "${HIVE_IMAGE}" sleep infinity >/dev/null || return 40
    if [[ -n "${PERF_PROXY}" ]]; then
        container_exec_root update-ca-trust extract || return 30
    fi
    if container_exec_root test -f /etc/yum.repos.d/openEuler.repo; then
        container_exec_root sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || return 30
    fi
    log_message "created task-private Hive container: ${HIVE_CONTAINER_NAME}"
}

check_hive_container() {
    [[ "$(docker inspect --format '{{.State.Running}}' "${HIVE_CONTAINER_NAME}" 2>/dev/null)" == true ]] || {
        log_message "ERROR: managed Hive container is not running: ${HIVE_CONTAINER_NAME}"
        return 40
    }
}

container_exec() {
    local -a proxy=()
    if [[ -n "${PERF_PROXY}" ]]; then
        proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}")
    fi
    docker exec "${proxy[@]}" -e "TMPDIR=${TMPDIR}" "${HIVE_CONTAINER_NAME}" "$@"
}

container_exec_root() {
    local -a proxy=()
    if [[ -n "${PERF_PROXY}" ]]; then
        proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}")
    fi
    docker exec --user 0 "${proxy[@]}" "${HIVE_CONTAINER_NAME}" "$@"
}

remove_hive_container() {
    command -v docker >/dev/null 2>&1 || return 0
    docker container inspect "${HIVE_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    [[ "$(docker inspect --format '{{index .Config.Labels "boostkit.hive.run-id"}}' "${HIVE_CONTAINER_NAME}" 2>/dev/null)" == "${PERF_RUN_ID}" ]] || {
        log_message "ERROR: refusing to remove container without this run label: ${HIVE_CONTAINER_NAME}"
        return 70
    }
    docker stop --time 120 "${HIVE_CONTAINER_NAME}" >/dev/null || return 70
    docker rm "${HIVE_CONTAINER_NAME}" >/dev/null || return 70
    log_message "removed task-private Hive container: ${HIVE_CONTAINER_NAME}"
}
