#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_NAME="postgresql"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-18.7}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_VARIANT="${PERF_VARIANT:-base}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

# Connection and workload settings.  The server runs inside the private
# container, the measured pgbench client runs on the host over 127.0.0.1, which
# mirrors the MySQL/MariaDB topology exception of this repository.
PG_HOST="${PG_HOST:-127.0.0.1}"
PG_PORT="${PG_PORT:-}"
PG_BASE_PORT="${PG_PORT}"
PG_INSTANCE_COUNT=1
PG_INSTANCE_ID=1
PG_SUPERUSER="${PG_SUPERUSER:-postgres}"
PG_DATABASE="${PG_DATABASE:-pgbench}"
PG_SCALE="${PG_SCALE:-100}"
PG_MAX_CONNECTIONS="${PG_MAX_CONNECTIONS:-2048}"
PG_SHARED_BUFFERS="${PG_SHARED_BUFFERS:-8GB}"
PG_EFFECTIVE_CACHE_SIZE="${PG_EFFECTIVE_CACHE_SIZE:-24GB}"
PG_WORK_MEM="${PG_WORK_MEM:-64MB}"
PG_MAINTENANCE_WORK_MEM="${PG_MAINTENANCE_WORK_MEM:-1GB}"
PG_MAX_WAL_SIZE="${PG_MAX_WAL_SIZE:-8GB}"
PG_WARMUP_CLIENTS=64
PG_WARMUP_SECONDS=60
PG_MEASURE_SECONDS=60
PG_CLIENTS=(256 128 32 1)

PG_IMAGE_ARCHIVE_DIR="${PG_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
PG_CA_ANCHORS_DIR="${PG_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
PG_OFFLINE_DIR="${PG_OFFLINE_DIR:-/home/runner/software/postgresql}"
PG_SOURCE_ARCHIVE="postgresql-18.7.tar.bz2"
# The evaluation runner reaches the Aliyun mirror much faster than
# ftp.postgresql.org; both serve the identical upstream tarball whose SHA-256 is
# published by PostgreSQL (postgresql-18.7.tar.bz2.sha256), so the archive is
# verified independently of the mirror that delivered it.
PG_SOURCE_URL="${PG_SOURCE_URL:-https://mirrors.aliyun.com/postgresql/source/v18.7/postgresql-18.7.tar.bz2}"
PG_SOURCE_FALLBACK_URL="${PG_SOURCE_FALLBACK_URL:-https://ftp.postgresql.org/pub/source/v18.7/postgresql-18.7.tar.bz2}"
PG_SOURCE_SHA256="${PG_SOURCE_SHA256:-441dfae4280cae3e0425e5f876f80559fb0731c140f1aae22b3e5a54d0411bfd}"
PG_CONTAINER_IMAGE=""
PG_CONTAINER_NAME=""
PG_CONTAINER_LABEL="boostkit.postgresql.run-id"

# Lifecycle paths (assigned in configure_runtime_paths).
PG_HOME_DIR=""
PG_SOURCE_DIR=""
PG_BASE_DIR=""
PG_CLIENT_SOURCE_DIR=""
PG_CLIENT_PREFIX=""
PG_CLIENT_LIB_DIR=""
POSTGRES_BIN=""
PG_CTL_BIN=""
INITDB_BIN=""
PSQL_BIN=""
PG_ISREADY_BIN=""
PGBENCH_CONTAINER_BIN=""
PGBENCH_HOST_BIN=""
PG_INSTANCES_DIR=""
SERVICE_DIR=""
PGDATA=""
PG_LOG=""
PG_ISREADY_LOG=""
PG_TMP_DIR=""
PG_SNAPSHOT_DIR=""
PG_IMAGE_STATE_FILE=""
PG_CONFIG_FILE=""

log_message() {
    printf '[postgresql] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"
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
        *) log_message "ERROR: invalid build variant: ${PERF_VARIANT}"; return 10 ;;
    esac
}

configure_pg_instance() {
    local instance_id="$1"
    if [[ ! "${instance_id}" =~ ^[1-9][0-9]*$ ]] || (( instance_id > PG_INSTANCE_COUNT )); then
        log_message "ERROR: PostgreSQL instance ${instance_id} is not enabled"
        return 10
    fi
    PG_INSTANCE_ID="${instance_id}"
    SERVICE_DIR="${PG_INSTANCES_DIR}/${instance_id}"
    PGDATA="${SERVICE_DIR}/data"
    PG_LOG="${SERVICE_DIR}/postgresql.log"
    PG_TMP_DIR="${SERVICE_DIR}/tmp"
    PG_SNAPSHOT_DIR="${SERVICE_DIR}/snapshot"
    PG_CONFIG_FILE="${SERVICE_DIR}/postgresql.auto.conf"
    PG_CONTAINER_NAME="boostkit-postgresql-${EXPECTED_ARCH}-${PERF_RUN_ID}-${instance_id}"
    PG_PORT="$((PG_BASE_PORT + instance_id - 1))"
    TMPDIR="${PG_TMP_DIR}"
    export TMPDIR
}

configure_runtime_paths() {
    [[ "${SOFTWARE_VERSION}" == "18.7" ]] || {
        log_message "ERROR: only PostgreSQL 18.7 is supported (got ${SOFTWARE_VERSION})"
        return 10
    }
    validate_variant || return $?
    if [[ -z "${PERF_RUN_ID}" ]]; then
        PERF_RUN_ID="local-$(date -u '+%Y%m%dT%H%M%SZ')-$$"
    fi
    if [[ ! "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]]; then
        log_message "ERROR: PERF_RUN_ID contains unsafe characters: ${PERF_RUN_ID}"
        return 10
    fi
    EXPECTED_ARCH="$(normalize_architecture "${EXPECTED_ARCH}")"
    case "${EXPECTED_ARCH}" in
        x86_64|aarch64) ;;
        *) log_message "ERROR: unsupported expected architecture: ${EXPECTED_ARCH}"; return 20 ;;
    esac
    if [[ -z "${RESULTS_DIR}" ]]; then
        if [[ "${PERF_VARIANT}" == optimized ]]; then
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/optimized/${PERF_RUN_ID}"
        else
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/${PERF_RUN_ID}"
        fi
    elif [[ "${RESULTS_DIR}" != /* ]]; then
        RESULTS_DIR="$(pwd -P)/${RESULTS_DIR}"
    fi
    if [[ -z "${PERF_WORK_DIR}" ]]; then
        PERF_WORK_DIR="/home/runner/boostkit-perf/postgresql/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    elif [[ "${PERF_WORK_DIR}" != /* ]]; then
        log_message "ERROR: PERF_WORK_DIR must be absolute: ${PERF_WORK_DIR}"
        return 10
    fi
    case "${PERF_WORK_DIR}" in
        /|/tmp|/home|/home/runner|/home/runner/boostkit-perf)
            log_message "ERROR: PERF_WORK_DIR is too broad: ${PERF_WORK_DIR}"
            return 10
            ;;
    esac
    if [[ -z "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        PERF_ACTUAL_VERSION_FILE="${RESULTS_DIR}/actual-version.txt"
    fi
    PG_INSTANCES_DIR="${PERF_WORK_DIR}/instances"
    PG_HOME_DIR="${PERF_WORK_DIR}/home"
    PG_SOURCE_DIR="${PERF_WORK_DIR}/postgresql-${SOFTWARE_VERSION}"
    PG_BASE_DIR="${PERF_WORK_DIR}/postgresql"
    PG_CLIENT_SOURCE_DIR="${PERF_WORK_DIR}/pgbench-client-src"
    PG_CLIENT_PREFIX="${PERF_WORK_DIR}/pgbench-client"
    PG_CLIENT_LIB_DIR="${PG_CLIENT_PREFIX}/lib"
    POSTGRES_BIN="${PG_BASE_DIR}/bin/postgres"
    PG_CTL_BIN="${PG_BASE_DIR}/bin/pg_ctl"
    INITDB_BIN="${PG_BASE_DIR}/bin/initdb"
    PSQL_BIN="${PG_BASE_DIR}/bin/psql"
    PG_ISREADY_BIN="${PG_BASE_DIR}/bin/pg_isready"
    PGBENCH_CONTAINER_BIN="${PG_BASE_DIR}/bin/pgbench"
    PGBENCH_HOST_BIN="${PG_CLIENT_PREFIX}/bin/pgbench"
    PG_IMAGE_STATE_FILE="${PERF_WORK_DIR}/container-image.txt"
    if [[ -z "${PG_BASE_PORT}" ]]; then
        local checksum
        checksum="$(printf '%s' "${PERF_RUN_ID}" | cksum)"
        PG_BASE_PORT="$((20000 + ${checksum%% *} % 20000))"
    fi
    if [[ ! "${PG_BASE_PORT}" =~ ^[1-9][0-9]{0,4}$ ]] || \
       (( PG_BASE_PORT < 1024 || PG_BASE_PORT + PG_INSTANCE_COUNT - 1 > 65535 )); then
        log_message "ERROR: PG_PORT must leave valid ports for all PostgreSQL instances: ${PG_BASE_PORT}"
        return 10
    fi
    configure_pg_instance 1 || return $?
    export SOFTWARE_NAME SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID
    export RESULTS_DIR PERF_WORK_DIR PERF_ACTUAL_VERSION_FILE TMPDIR
    export PG_HOME_DIR PG_SOURCE_DIR PG_BASE_DIR PG_CLIENT_SOURCE_DIR PG_CLIENT_PREFIX
    export PG_CONTAINER_NAME PG_IMAGE_STATE_FILE PG_SOURCE_ARCHIVE PG_SOURCE_SHA256 PG_SOURCE_URL PG_SOURCE_FALLBACK_URL
}

pgbench_workload() {
    case "$1" in
        read_only) printf 'select-only\n' ;;
        read_write) printf 'tpcb-like\n' ;;
        write_only) printf 'simple-update\n' ;;
        *)
            log_message "ERROR: unsupported PostgreSQL scenario: $1"
            return 10
            ;;
    esac
}

initialize_runtime() {
    configure_runtime_paths || return $?
    mkdir -p "${RESULTS_DIR}" "${PERF_WORK_DIR}" "${PG_HOME_DIR}" "${SERVICE_DIR}" "${PG_TMP_DIR}"
}

with_network_proxy() {
    if [[ -n "${PERF_PROXY:-}" ]]; then
        http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" "$@"
    else
        "$@"
    fi
}

# >>> container-runtime:begin
# NOTE: this case keeps a hand-written implementation of the private-container
# runtime (same call contract as software/Database/mysql,
# software/Database/mariadb and software/Others/unixbench); the markers only let
# adaptation/scripts/verify-container-block.ps1 locate the region.  Do not run
# add-container-block.py over this file without porting the block to the
# canonical template first: the template API (postgresql_configure_container,
# require_container, ...) is not the API used below.
select_container_cpu_set() {
    python3 - <<'PY'
import os
from pathlib import Path

cpus = sorted(os.sched_getaffinity(0))
per_node = {}
for cpu in cpus:
    paths = sorted(Path(f"/sys/devices/system/cpu/cpu{cpu}").glob("node[0-9]*"))
    if not paths:
        continue
    node = paths[0].name
    per_node.setdefault(node, []).append(cpu)

# Prefer NUMA node 3 (the topology used by the sibling database cases); fall
# back to the node with the most available CPUs so that single-node hosts can
# still run the same workload matrix.
preferred = per_node.get("node3", [])
if len(preferred) >= 8:
    print(",".join(map(str, preferred)), "3")
else:
    if not per_node:
        raise SystemExit("no NUMA topology is visible for the available CPUs")
    node, node_cpus = max(per_node.items(), key=lambda item: len(item[1]))
    if len(node_cpus) < 8:
        raise SystemExit("no NUMA node exposes at least eight available CPUs")
    print(",".join(map(str, node_cpus)), node.removeprefix("node"))
PY
}

prepare_postgresql_container_image() {
    local archive_name="openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    local archive checksum expected actual load_output image_architecture release
    local image_url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${archive_name}"

    if [[ -s "${PG_IMAGE_ARCHIVE_DIR}/${archive_name}" ]]; then
        archive="${PG_IMAGE_ARCHIVE_DIR}/${archive_name}"
        log_message "using local openEuler container image archive: ${archive}"
    else
        archive="${PERF_WORK_DIR}/${archive_name}"
        rm -f -- "${archive}.part"
        log_message "downloading openEuler container image archive: ${image_url}"
        with_network_proxy curl -fSL --retry 3 --connect-timeout 30 \
            -o "${archive}.part" "${image_url}" || { rm -f -- "${archive}.part"; return 30; }
        mv -- "${archive}.part" "${archive}" || return 30
    fi

    if [[ -s "${PG_IMAGE_ARCHIVE_DIR}/${archive_name}.sha256sum" ]]; then
        checksum="${PG_IMAGE_ARCHIVE_DIR}/${archive_name}.sha256sum"
    else
        checksum="${PERF_WORK_DIR}/${archive_name}.sha256sum"
        rm -f -- "${checksum}.part"
        log_message "downloading official image checksum: ${image_url}.sha256sum"
        with_network_proxy curl -fSL --retry 3 --connect-timeout 30 \
            -o "${checksum}.part" "${image_url}.sha256sum" || { rm -f -- "${checksum}.part"; return 30; }
        mv -- "${checksum}.part" "${checksum}" || return 30
    fi
    expected="$(awk 'NR == 1 {print $1}' "${checksum}")"
    if [[ ! "${expected}" =~ ^[[:xdigit:]]{64}$ ]]; then
        log_message "ERROR: invalid official image checksum: ${checksum}"
        return 30
    fi
    actual="$(sha256sum "${archive}")"
    if [[ "${actual%% *}" != "${expected,,}" ]]; then
        log_message "ERROR: openEuler container image checksum mismatch: ${archive}"
        return 30
    fi

    log_message "loading verified openEuler container image: ${archive}"
    load_output="$(docker load --input "${archive}")" || return 30
    PG_CONTAINER_IMAGE="$(printf '%s\n' "${load_output}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
    if [[ -z "${PG_CONTAINER_IMAGE}" ]] || ! docker image inspect "${PG_CONTAINER_IMAGE}" >/dev/null 2>&1; then
        log_message "ERROR: docker load did not report an inspectable image: ${load_output}"
        return 30
    fi
    image_architecture="$(docker image inspect --format '{{.Architecture}}' "${PG_CONTAINER_IMAGE}")"
    case "${EXPECTED_ARCH}:${image_architecture}" in
        x86_64:amd64|aarch64:arm64) ;;
        *) log_message "ERROR: loaded image architecture is ${image_architecture}, expected ${EXPECTED_ARCH}"; return 30 ;;
    esac
    release="$(docker run --rm --network=none "${PG_CONTAINER_IMAGE}" cat /etc/os-release)" || return 30
    if ! grep -Eq '^ID="?openEuler"?$' <<< "${release}" || \
       ! grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}"; then
        log_message "ERROR: loaded PostgreSQL image is not openEuler 24.03 LTS SP4"
        return 30
    fi
    printf '%s\n' "${PG_CONTAINER_IMAGE}" > "${PG_IMAGE_STATE_FILE}"
    log_message "openEuler container image is ready: ${PG_CONTAINER_IMAGE} (${image_architecture})"
}

require_postgresql_container() {
    local cpu_set numa_node
    local -a cert_mount=() git_mount=() offline_mount=()

    if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
        log_message "ERROR: an accessible Docker daemon is required for the PostgreSQL 8U32G container"
        return 30
    fi
    if docker container inspect "${PG_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "ERROR: refusing to reuse or overwrite an existing container: ${PG_CONTAINER_NAME}"
        return 40
    fi
    prepare_postgresql_container_image || return $?
    read -r cpu_set numa_node < <(select_container_cpu_set) || {
        log_message "ERROR: cannot select available CPUs for the private PostgreSQL container"
        return 40
    }
    [[ -n "${cpu_set}" && -n "${numa_node}" ]] || {
        log_message "ERROR: cannot select available CPUs for the private PostgreSQL container"
        return 40
    }
    if [[ -n "${PERF_PROXY:-}" ]]; then
        if [[ ! -d "${PG_CA_ANCHORS_DIR}" ]]; then
            log_message "ERROR: proxy CA certificate directory is missing: ${PG_CA_ANCHORS_DIR}"
            return 30
        fi
        cert_mount+=(--mount "type=bind,source=${PG_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    if [[ -f /home/runner/.gitconfig ]]; then
        git_mount+=(--mount type=bind,source=/home/runner/.gitconfig,target=/home/runner/.gitconfig,readonly)
    fi
    if [[ -d "${PG_OFFLINE_DIR}" ]]; then
        offline_mount+=(--mount "type=bind,source=${PG_OFFLINE_DIR},target=${PG_OFFLINE_DIR},readonly")
    fi
    log_message "starting private container ${PG_CONTAINER_NAME} (8 CPU / 32 GiB, NUMA node ${numa_node}, CPUs ${cpu_set})"
    docker run --detach --name "${PG_CONTAINER_NAME}" \
        --label "${PG_CONTAINER_LABEL}=${PERF_RUN_ID}" \
        --cpus=8 --cpuset-cpus="${cpu_set}" --cpuset-mems="${numa_node}" \
        --memory=32g --ulimit nofile=65535:65535 \
        --network=host --user "$(id -u):$(id -g)" \
        -e "HOME=${PG_HOME_DIR}" \
        -e "XDG_CACHE_HOME=${PG_HOME_DIR}/.cache" \
        -e "TMPDIR=${PG_TMP_DIR}" \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
        "${cert_mount[@]}" "${git_mount[@]}" "${offline_mount[@]}" \
        "${PG_CONTAINER_IMAGE}" sleep infinity >/dev/null || return 40
    if [[ -n "${PERF_PROXY:-}" ]]; then
        log_message "updating CA trust in the private PostgreSQL container"
        docker exec --user 0 "${PG_CONTAINER_NAME}" update-ca-trust extract || return 30
    fi
    if docker exec --user 0 "${PG_CONTAINER_NAME}" test -f /etc/yum.repos.d/openEuler.repo; then
        log_message "switching private PostgreSQL container repositories to the Huawei openEuler mirror"
        docker exec --user 0 "${PG_CONTAINER_NAME}" sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || return 30
    fi
}

check_postgresql_container() {
    local running label
    running="$(docker inspect --format '{{.State.Running}}' "${PG_CONTAINER_NAME}" 2>/dev/null || true)"
    [[ "${running}" == true ]] || {
        log_message "ERROR: managed PostgreSQL container is not running: ${PG_CONTAINER_NAME}"
        return 40
    }
    label="$(docker inspect --format "{{index .Config.Labels \"${PG_CONTAINER_LABEL}\"}}" "${PG_CONTAINER_NAME}" 2>/dev/null || true)"
    [[ "${label}" == "${PERF_RUN_ID}" ]] || {
        log_message "ERROR: container label mismatch on ${PG_CONTAINER_NAME}"
        return 40
    }
}

container_exec() {
    local -a proxy=()
    if [[ -n "${PERF_PROXY:-}" ]]; then
        proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}")
    fi
    docker exec "${proxy[@]}" \
        -e "HOME=${PG_HOME_DIR}" \
        -e "XDG_CACHE_HOME=${PG_HOME_DIR}/.cache" \
        -e "TMPDIR=${PG_TMP_DIR}" \
        "${PG_CONTAINER_NAME}" "$@"
}

container_exec_root() {
    local -a proxy=()
    [[ -z "${PERF_PROXY:-}" ]] || proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}")
    docker exec --user 0 "${proxy[@]}" "${PG_CONTAINER_NAME}" "$@"
}

postgresql_client_exec() {
    docker exec -i \
        -e "HOME=${PG_HOME_DIR}" \
        -e "TMPDIR=${PG_TMP_DIR}" \
        -e "PGTZ=UTC" \
        "${PG_CONTAINER_NAME}" "$@"
}

remove_postgresql_container() {
    local label
    if ! docker container inspect "${PG_CONTAINER_NAME}" >/dev/null 2>&1; then
        return 0
    fi
    label="$(docker inspect --format "{{index .Config.Labels \"${PG_CONTAINER_LABEL}\"}}" "${PG_CONTAINER_NAME}" 2>/dev/null || true)"
    if [[ "${label}" != "${PERF_RUN_ID}" ]]; then
        log_message "ERROR: refusing to remove container without matching run label: ${PG_CONTAINER_NAME}"
        return 70
    fi
    if [[ -n "${RESULTS_DIR:-}" && -d "${RESULTS_DIR}" ]]; then
        mkdir -p "${RESULTS_DIR}/service-logs"
        docker logs "${PG_CONTAINER_NAME}" > "${RESULTS_DIR}/service-logs/container.log" 2>&1 || true
    fi
    docker stop --time 30 "${PG_CONTAINER_NAME}" >/dev/null || return 70
    docker rm "${PG_CONTAINER_NAME}" >/dev/null || return 70
    log_message "removed managed container ${PG_CONTAINER_NAME}"
}

# >>> container-runtime:end

verify_postgresql_source_archive() {
    local path="$1" expected actual
    expected="${PG_SOURCE_SHA256,,}"
    [[ "${expected}" =~ ^[[:xdigit:]]{64}$ ]] || {
        log_message "ERROR: invalid expected PostgreSQL SHA-256: ${PG_SOURCE_SHA256}"
        return 30
    }
    [[ -s "${path}" ]] || return 1
    actual="$(sha256sum "${path}")"
    [[ "${actual%% *}" == "${expected}" ]] || return 1
    return 0
}

acquire_postgresql_source_archive() {
    local local_archive="${PG_OFFLINE_DIR}/${PG_SOURCE_ARCHIVE}"
    local archive="${PERF_WORK_DIR}/${PG_SOURCE_ARCHIVE}"
    local temp_archive="${archive}.part"
    if [[ -e "${archive}" ]]; then
        if verify_postgresql_source_archive "${archive}"; then
            log_message "using verified private PostgreSQL source archive: ${archive}"
            return 0
        fi
        log_message "WARNING: removing invalid private PostgreSQL archive: ${archive}"
        rm -f -- "${archive}"
    fi
    rm -f -- "${temp_archive}"
    if [[ -s "${local_archive}" ]]; then
        log_message "checking offline PostgreSQL source archive: ${local_archive}"
        if verify_postgresql_source_archive "${local_archive}"; then
            cp -- "${local_archive}" "${temp_archive}" || { rm -f -- "${temp_archive}"; return 30; }
            verify_postgresql_source_archive "${temp_archive}" || { rm -f -- "${temp_archive}"; return 30; }
            mv -- "${temp_archive}" "${archive}" || { rm -f -- "${temp_archive}"; return 30; }
            log_message "prepared verified PostgreSQL source archive from offline directory: ${archive}"
            return 0
        fi
        log_message "WARNING: offline PostgreSQL archive failed SHA-256 verification, falling back to upstream download"
    fi
    local url
    for url in "${PG_SOURCE_URL}" "${PG_SOURCE_FALLBACK_URL:-}"; do
        [[ -n "${url}" ]] || continue
        log_message "downloading ${PG_SOURCE_ARCHIVE} from ${url}"
        rm -f -- "${temp_archive}"
        if with_network_proxy curl -fSL --retry 2 --connect-timeout 30 \
            -o "${temp_archive}" "${url}"; then
            if verify_postgresql_source_archive "${temp_archive}"; then
                mv -- "${temp_archive}" "${archive}" || { rm -f -- "${temp_archive}"; return 30; }
                log_message "downloaded and verified PostgreSQL source archive: ${archive}"
                return 0
            fi
            log_message "WARNING: ${url} delivered an archive that failed SHA-256 verification"
        else
            log_message "WARNING: download from ${url} failed"
        fi
    done
    rm -f -- "${temp_archive}"
    log_message "ERROR: failed to obtain ${PG_SOURCE_ARCHIVE} (expected SHA-256 ${PG_SOURCE_SHA256})"
    return 30
}

write_server_config() {
    # The benchmark settings are generated next to the data directory so the
    # exact configuration of every run is preserved as an artifact.
    cat > "${PG_CONFIG_FILE}" <<CONF
# generated by the boostkit PostgreSQL performance case
listen_addresses = '${PG_HOST}'
port = ${PG_PORT}
max_connections = ${PG_MAX_CONNECTIONS}
shared_buffers = ${PG_SHARED_BUFFERS}
effective_cache_size = ${PG_EFFECTIVE_CACHE_SIZE}
work_mem = ${PG_WORK_MEM}
maintenance_work_mem = ${PG_MAINTENANCE_WORK_MEM}
max_wal_size = ${PG_MAX_WAL_SIZE}
wal_level = replica
synchronous_commit = on
fsync = on
full_page_writes = on
checkpoint_timeout = 15min
logging_collector = off
log_min_duration_statement = -1
autovacuum = on
CONF
}

# PostgreSQL refuses to run as uid 0.  The Blue runner executes the case as the
# unprivileged runner user; local x86_64 verification runs inside a root WSL
# shell, where the server has to drop to a dedicated identity inside the
# container so that both environments execute the same scripts.
PG_SERVER_UID=""
PG_SERVER_GID=""

prepare_server_identity() {
    local uid gid
    uid="$(id -u)"
    gid="$(id -g)"
    PG_SERVER_UID="${uid}"
    PG_SERVER_GID="${gid}"
    export PG_SERVER_UID PG_SERVER_GID
    if [[ "${uid}" -ne 0 ]]; then
        return 0
    fi
    PG_SERVER_UID="1000"
    PG_SERVER_GID="1000"
    export PG_SERVER_UID PG_SERVER_GID
    if ! docker container inspect "${PG_CONTAINER_NAME}" >/dev/null 2>&1; then
        # Nothing to prepare when the container is already gone (for example the
        # cleanup path after a failed build); the identity is only used to talk
        # to a live container.
        return 0
    fi
    container_exec_root sh -c \
        "getent group ${PG_SERVER_GID} >/dev/null 2>&1 || groupadd -g ${PG_SERVER_GID} pgrunner; \
         getent passwd ${PG_SERVER_UID} >/dev/null 2>&1 || useradd -u ${PG_SERVER_UID} -g ${PG_SERVER_GID} -M -d ${PG_HOME_DIR} -s /bin/bash pgrunner" || {
        log_message 'ERROR: cannot create the unprivileged PostgreSQL identity inside the container'
        return 40
    }
    mkdir -p "${PGDATA}" "${PG_TMP_DIR}" || return 40
    chown -R "${PG_SERVER_UID}:${PG_SERVER_GID}" "${SERVICE_DIR}" || return 40
    log_message "container runs as root, so the PostgreSQL server runs as uid ${PG_SERVER_UID} inside the container"
}

server_exec() {
    local -a identity=()
    if [[ -n "${PG_SERVER_UID}" ]]; then
        identity=(--user "${PG_SERVER_UID}:${PG_SERVER_GID}")
    fi
    docker exec -i "${identity[@]}" \
        -e "HOME=${PG_HOME_DIR}" \
        -e "TMPDIR=${PG_TMP_DIR}" \
        "${PG_CONTAINER_NAME}" "$@"
}

start_postgresql_server_process() {
    local mode="$1"
    local -a mode_options=()

    case "${mode}" in
        prepare) mode_options=(-c fsync=off -c synchronous_commit=off -c full_page_writes=off) ;;
        benchmark) mode_options=(-c fsync=on -c synchronous_commit=on -c full_page_writes=on) ;;
        *) log_message "ERROR: unsupported PostgreSQL service mode: ${mode}"; return 40 ;;
    esac
    check_postgresql_container || return 40
    write_server_config || return 40
    docker exec -d \
        --user "${PG_SERVER_UID}:${PG_SERVER_GID}" \
        -e "HOME=${PG_HOME_DIR}" \
        -e "TMPDIR=${PG_TMP_DIR}" \
        "${PG_CONTAINER_NAME}" \
        "${POSTGRES_BIN}" -D "${PGDATA}" -c config_file="${PG_CONFIG_FILE}" "${mode_options[@]}" || {
        log_message "ERROR: failed to launch postgres (see ${PG_LOG})"
        return 40
    }
}

wait_for_postgresql() {
    local attempt settings
    for attempt in {1..90}; do
        if server_exec "${PG_ISREADY_BIN}" -h "${PG_HOST}" -p "${PG_PORT}" -q >/dev/null 2>&1; then
            settings="$(server_exec "${PSQL_BIN}" -h "${PG_HOST}" -p "${PG_PORT}" \
                -U "${PG_SUPERUSER}" -d postgres -At -c \
                "SELECT current_setting('max_connections'), current_setting('shared_buffers'), current_setting('fsync'), current_setting('synchronous_commit')" 2>&1)" || {
                log_message 'ERROR: cannot verify PostgreSQL server settings'
                return 40
            }
            IFS='|' read -r actual_connections actual_buffers actual_fsync actual_sync <<< "${settings}"
            if [[ ! "${actual_connections}" =~ ^[0-9]+$ ]] || (( actual_connections < PG_MAX_CONNECTIONS )); then
                log_message "ERROR: PostgreSQL max_connections is ${actual_connections:-unavailable}, expected at least ${PG_MAX_CONNECTIONS}"
                return 40
            fi
            printf 'max_connections=%s shared_buffers=%s fsync=%s synchronous_commit=%s\n' \
                "${actual_connections}" "${actual_buffers}" "${actual_fsync}" "${actual_sync}" \
                | tee -a "${RESULTS_DIR}/postgresql-settings.log"
            log_message "postgresql is ready on port ${PG_PORT}"
            log_message "verified PostgreSQL settings: max_connections=${actual_connections}, shared_buffers=${actual_buffers}, fsync=${actual_fsync}, synchronous_commit=${actual_sync}"
            return 0
        fi
        sleep 1
    done
    log_message "ERROR: postgres did not become ready within 90s (see ${PG_LOG})"
    return 40
}

launch_postgresql_server() {
    local mode="$1"
    start_postgresql_server_process "${mode}" || return $?
    wait_for_postgresql || return $?
}

shutdown_postgresql_server() {
    local attempt
    if [[ ! -f "${PGDATA}/postmaster.pid" ]]; then
        return 0
    fi
    if ! server_exec "${PG_CTL_BIN}" -D "${PGDATA}" -m fast -w stop >/dev/null 2>&1; then
        log_message "ERROR: failed to stop the managed PostgreSQL instance"
        return 50
    fi
    for attempt in {1..40}; do
        if [[ ! -f "${PGDATA}/postmaster.pid" ]]; then
            return 0
        fi
        sleep 0.5
    done
    log_message "ERROR: managed PostgreSQL postmaster.pid is still present after shutdown"
    return 50
}

run_pgbench_host() {
    local workload="$1" clients="$2" duration="$3" label="$4"
    local raw_output="${RESULTS_DIR}/pgbench_raw.log"
    local run_output="${RESULTS_DIR}/pgbench-runs/${label}.log"
    local status=0
    local -a command=(
        "${PGBENCH_HOST_BIN}" -n
        -h "${PG_HOST}" -p "${PG_PORT}" -U "${PG_SUPERUSER}"
        -b "${workload}" -c "${clients}" -j "${clients}"
        --no-vacuum
        "${PG_DATABASE}"
    )

    if [[ "${duration}" -gt 0 ]]; then
        command+=(-T "${duration}")
    fi
    printf '# %s: pgbench -b %s, clients=%s, jobs=%s, time=%s, database=%s\n' \
        "${label}" "${workload}" "${clients}" "${clients}" "${duration}" "${PG_DATABASE}" \
        | tee -a "${raw_output}" "${run_output}"
    set +e
    LD_LIBRARY_PATH="${PG_CLIENT_LIB_DIR}:${LD_LIBRARY_PATH:-}" \
        "${command[@]}" 2>&1 | tee -a "${raw_output}" "${run_output}"
    status="${PIPESTATUS[0]}"
    set -e
    if [[ "${status}" -ne 0 ]]; then
        log_message "ERROR: pgbench ${label} failed (rc=${status})"
        return 50
    fi
    if grep -qE 'pgbench: (error|fatal)|FATAL:|connection to server .* failed' "${run_output}"; then
        log_message "ERROR: pgbench ${label} reported errors despite exit code 0"
        return 50
    fi
}

require_host_pgbench_tools() {
    local command_name package
    local packages=()
    local -a dnf_options=()

    for command_name in tar sed tee curl make gcc python3 bzip2 bison flex; do
        if command -v "${command_name}" >/dev/null 2>&1; then
            continue
        fi
        case "${command_name}" in
            tee) package="coreutils" ;;
            tar) package="tar" ;;
            sed) package="sed" ;;
            curl) package="curl" ;;
            make) package="make" ;;
            gcc) package="gcc" ;;
            python3) package="python3" ;;
            bzip2) package="bzip2" ;;
            bison) package="bison" ;;
            flex) package="flex" ;;
        esac
        log_message "missing required host pgbench build command: ${command_name}"
        packages+=("${package}")
    done

    if [[ "${#packages[@]}" -eq 0 ]]; then
        return 0
    fi
    if ! command -v dnf >/dev/null 2>&1; then
        log_message "ERROR: dnf is required to install host pgbench prerequisites"
        return 30
    fi
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    log_message "installing missing host pgbench build packages: ${packages[*]}"
    if [[ "$(id -u)" -eq 0 ]]; then
        dnf "${dnf_options[@]}" install -y "${packages[@]}" || return 30
    elif ! command -v sudo >/dev/null 2>&1; then
        log_message "ERROR: sudo is required to install host pgbench prerequisites"
        return 30
    elif ! sudo -n dnf "${dnf_options[@]}" install -y "${packages[@]}"; then
        log_message "ERROR: failed to install host pgbench prerequisites"
        return 30
    fi
}
