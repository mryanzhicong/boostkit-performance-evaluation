#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_NAME="mysql"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-8.0.43}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
# Sysbench dataset sized to the runner disk: aarch64 (2.5TB) keeps 10M rows/table;
# x86_64 (622GB shared /home) uses 1M rows/table so prepare+snapshot fit.
if [ "${EXPECTED_ARCH}" = "x86_64" ]; then
    SYSBENCH_TABLE_SIZE=1000000
else
    SYSBENCH_TABLE_SIZE=10000000
fi
PERF_VARIANT="${PERF_VARIANT:-base}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

# Connection settings for the throwaway server and for the benchmark client.
MYSQL_HOST="${MYSQL_HOST:-127.0.0.1}"
MYSQL_PORT="${MYSQL_PORT:-}"
MYSQL_BASE_PORT="${MYSQL_PORT}"
MYSQL_INSTANCE_COUNT=1
MYSQL_INSTANCE_ID=1
MYSQL_DB_USER="${MYSQL_DB_USER:-root}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-}"
MYSQL_DATA_ROOT="${MYSQL_DATA_ROOT:-}"
MYSQL_PREPARED_STMT_LIMIT=1048576
MYSQL_IMAGE_ARCHIVE_DIR="${MYSQL_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
MYSQL_CA_ANCHORS_DIR="${MYSQL_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
# Shared, read-only input directory on the runner.  Dependencies that were
# prefetched by scripts/prefetch.sh are read from here instead of being
# downloaded while the pipeline is measuring; anything missing still falls back
# to the normal download path so a run never depends on the prefetch step.
MYSQL_OFFLINE_DIR="${MYSQL_OFFLINE_DIR:-/home/runner/software/mysql}"
export MYSQL_OFFLINE_DIR
# Container runtime packages prefetched for the private openEuler image.  The
# image does not carry libaio/libnuma, and installing them from the network at
# start time would make the measured pipeline depend on a mirror.
MYSQL_OFFLINE_RPM_DIR="${MYSQL_OFFLINE_RPM_DIR:-${MYSQL_OFFLINE_DIR}/rpm}"
export MYSQL_OFFLINE_RPM_DIR
# The tuning every variant starts from; copied into the task directory so the
# server reads it through --defaults-file instead of an implicit /etc/my.cnf.
MYSQL_CONFIG_TEMPLATE="${SCRIPT_DIR}/scripts/config/mysql-8.0.cnf"
# Values the server must report after reading that template; the start and test
# stages fail instead of measuring a server that silently ignored the config.
MYSQL_EXPECTED_BUFFER_POOL_SIZE=8589934592
MYSQL_EXPECTED_IO_CAPACITY=20000
MYSQL_EXPECTED_FLUSH_METHOD="O_DIRECT"
MYSQL_CONTAINER_IMAGE=""
MYSQL_CONTAINER_NAME=""

# Identity of the optimized (variant=optimized) build.
#
# The earlier approach measured a vendor-published BoostDB RPM whose source patch
# can no longer be enabled.  The aarch64 optimized leg now builds Percona Server
# 8.0.43-34 from source with the Kunpeng A-FOT AutoCFGO feedback-compilation
# flow instead: the raw build runs the real Sysbench OLTP workload exactly like
# the benchmark, the collected GCC profiles drive a CFGO-PGO build and a
# context-sensitive CFGO build, and LLVM-BOLT rewrites the final binary layout.
# The reproducibility anchors are the pinned Percona tag, the recorded A-FOT
# commit, and the compiler/Boost archives whose sha256 is written into the
# source record at build time.  The record is asserted again before start, so a
# swapped or rebuilt install fails loudly instead of being measured silently.
MYSQL_OPTIMIZED_VERSION="8.0.43"
MYSQL_OPTIMIZED_RELEASE="8.0.43-34"
MYSQL_OPTIMIZED_ARCH="aarch64"
MYSQL_OPTIMIZED_SOURCE_TAG="Percona-Server-${MYSQL_OPTIMIZED_RELEASE}"
MYSQL_OPTIMIZED_SOURCE_REPO="https://github.com/percona/percona-server"
MYSQL_OPTIMIZED_SOURCE_ARCHIVE="percona-server-${MYSQL_OPTIMIZED_SOURCE_TAG}.tar.gz"
MYSQL_OPTIMIZED_SOURCE_URL="${MYSQL_OPTIMIZED_SOURCE_REPO}/archive/refs/tags/${MYSQL_OPTIMIZED_SOURCE_TAG}.tar.gz"
MYSQL_OPTIMIZED_SOURCE_FALLBACK_URL="https://downloads.percona.com/downloads/Percona-Server-8.0/Percona-Server-${MYSQL_OPTIMIZED_RELEASE}/source/tarball/percona-server-${MYSQL_OPTIMIZED_RELEASE}.tar.gz"
MYSQL_OPTIMIZED_AFOT_REPO="https://gitcode.com/openeuler/A-FOT.git"
MYSQL_AFOT_PROCESS_NAME="mysqld-afot"
MYSQL_OPTIMIZED_AFOT_BRANCH="master"
MYSQL_OPTIMIZED_COMPILER_ARCHIVE="gcc-12.3.1-2025.06-aarch64-linux.tar.gz"
MYSQL_OPTIMIZED_COMPILER_URL="https://mirrors.huaweicloud.com/kunpeng/archive/compiler/kunpeng_gcc/${MYSQL_OPTIMIZED_COMPILER_ARCHIVE}"
MYSQL_OPTIMIZED_BOOST_ARCHIVE="boost_1_77_0.tar.gz"
MYSQL_OPTIMIZED_BOOST_URL="https://archives.boost.io/release/1.77.0/source/${MYSQL_OPTIMIZED_BOOST_ARCHIVE}"
MYSQL_OPTIMIZED_BOOST_FALLBACK_URL="https://sourceforge.net/projects/boost/files/boost/1.77.0/${MYSQL_OPTIMIZED_BOOST_ARCHIVE}/download"
MYSQL_OPTIMIZED_ARTIFACT="percona-server-${MYSQL_OPTIMIZED_RELEASE}.${MYSQL_OPTIMIZED_ARCH}"

# Windows held by the A-FOT profiling server on the runner host.  The build stage
# starts it to collect profiles; stop.sh kills it if a build is cancelled so no
# host process outlives the task.
MYSQL_PROFILING_PID_FILE=""

# Artifact provenance (written by the optimized builder, read by every stage).
MYSQL_SOURCE_RECORD=""
MYSQL_EXPECTED_ARTIFACT=""
MYSQL_EXPECTED_SHA256=""
MYSQL_EXPECTED_RELEASE_NUMBER=""
MYSQL_INSTALLED_BANNER=""
MYSQL_INSTALLED_SHA256=""

# Lifecycle paths (assigned in configure_runtime_paths).
MYSQL_BASE_DIR=""
MYSQLD_BIN=""
MYSQL_BIN=""
MYSQLADMIN_BIN=""
MYSQL_INSTANCES_DIR=""
SERVICE_DIR=""
DATADIR=""
SOCKET_PATH=""
PID_FILE=""
ERR_LOG=""
MYSQL_TMP_DIR=""
MYSQL_SNAPSHOT_DIR=""
MYSQL_SNAPSHOT_FALLBACK_ROOT="${MYSQL_SNAPSHOT_FALLBACK_ROOT:-/dev/shm}"
MYSQL_SNAPSHOT_FALLBACK_DIR=""
SYSBENCH_BIN=""
SYSBENCH_LUA_DIR=""

log_message() {
    printf '[mysql] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"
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

configure_mysql_instance() {
    local instance_id="$1"
    if [[ ! "${instance_id}" =~ ^[1-9][0-9]*$ ]] || (( instance_id > MYSQL_INSTANCE_COUNT )); then
        log_message "ERROR: MySQL instance ${instance_id} is not enabled"
        return 10
    fi
    MYSQL_INSTANCE_ID="${instance_id}"
    SERVICE_DIR="${MYSQL_INSTANCES_DIR}/${instance_id}"
    DATADIR="${SERVICE_DIR}/data"
    SOCKET_PATH="${SERVICE_DIR}/mysql.sock"
    PID_FILE="${SERVICE_DIR}/mysql.pid"
    ERR_LOG="${SERVICE_DIR}/mysql.err"
    MYSQL_TMP_DIR="${SERVICE_DIR}/tmp"
    MYSQL_SNAPSHOT_DIR="${SERVICE_DIR}/snapshot"
    MYSQL_SNAPSHOT_FALLBACK_DIR="${MYSQL_SNAPSHOT_FALLBACK_ROOT}/boostkit-mysql-snapshot-${PERF_RUN_ID}-${instance_id}"
    MYSQL_CONTAINER_NAME="boostkit-mysql-${EXPECTED_ARCH}-${PERF_RUN_ID}-${instance_id}"
    MYSQL_CONFIG_FILE="${SERVICE_DIR}/my.cnf"
    MYSQL_PORT="$((MYSQL_BASE_PORT + instance_id - 1))"
    TMPDIR="${MYSQL_TMP_DIR}"
    export TMPDIR
}

mysql_snapshot_available_bytes() {
    local directory="$1"
    df -B1 --output=avail "${directory}" | tail -n 1 | tr -d ' '
}

# The private data snapshot doubles the on-disk footprint of the prepared
# 64-table dataset.  Keep it in the task directory when that filesystem has
# room, but fall back to /dev/shm (where the runner has far more space) when a
# shared runner's home filesystem is too full.  The prepared data directory
# itself always stays on the runner disk.
select_mysql_snapshot_dir() {
    local snapshot_bytes="$1" available_bytes
    available_bytes="$(mysql_snapshot_available_bytes "${PERF_WORK_DIR}")" || {
        log_message "ERROR: cannot inspect free space on ${PERF_WORK_DIR}"
        return 1
    }
    if (( available_bytes >= snapshot_bytes + 10737418240 )); then
        return 0
    fi
    log_message "NOTICE: ${PERF_WORK_DIR} cannot hold the private MySQL snapshot (${available_bytes} available, ${snapshot_bytes} needed plus 10 GiB margin); trying ${MYSQL_SNAPSHOT_FALLBACK_ROOT}"
    mkdir -p "${MYSQL_SNAPSHOT_FALLBACK_ROOT}" || {
        log_message "ERROR: cannot create the MySQL snapshot fallback root ${MYSQL_SNAPSHOT_FALLBACK_ROOT}"
        return 1
    }
    available_bytes="$(mysql_snapshot_available_bytes "${MYSQL_SNAPSHOT_FALLBACK_ROOT}")" || {
        log_message "ERROR: cannot inspect free space on ${MYSQL_SNAPSHOT_FALLBACK_ROOT}"
        return 1
    }
    if (( available_bytes < snapshot_bytes + 10737418240 )); then
        log_message "ERROR: insufficient disk space for the private MySQL data snapshot on ${PERF_WORK_DIR} and ${MYSQL_SNAPSHOT_FALLBACK_ROOT}"
        return 1
    fi
    MYSQL_SNAPSHOT_DIR="${MYSQL_SNAPSHOT_FALLBACK_DIR}"
    log_message "NOTICE: using ${MYSQL_SNAPSHOT_DIR} for the private MySQL snapshot"
    return 0
}

configure_runtime_paths() {
    validate_variant || return $?
    if [[ -z "${PERF_RUN_ID}" ]]; then
        PERF_RUN_ID="local-$(date -u '+%Y%m%dT%H%M%SZ')-$$"
    fi
    if [[ ! "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]]; then
        log_message "ERROR: PERF_RUN_ID contains unsafe characters: ${PERF_RUN_ID}"
        return 10
    fi
    case "${EXPECTED_ARCH,,}" in
        x86_64|amd64)
            EXPECTED_ARCH="x86_64"
            ;;
        aarch64|arm64)
            EXPECTED_ARCH="aarch64"
            ;;
        *)
            log_message "ERROR: unsupported expected architecture: ${EXPECTED_ARCH}"
            return 20
            ;;
    esac
    local runner_architecture
    runner_architecture="$(normalize_architecture "$(uname -m)")"
    if [[ "${runner_architecture}" != "${EXPECTED_ARCH}" ]]; then
        log_message "ERROR: expected architecture ${EXPECTED_ARCH}, runner is ${runner_architecture}"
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
        PERF_WORK_DIR="/home/runner/boostkit-perf/mysql/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    fi
    if [[ -z "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        PERF_ACTUAL_VERSION_FILE="${RESULTS_DIR}/actual-version.txt"
    fi
    if [[ -n "${MYSQL_DATA_ROOT}" && "${MYSQL_DATA_ROOT}" != "${PERF_WORK_DIR}/instances" ]]; then
        log_message "ERROR: MYSQL_DATA_ROOT must be this task's instance directory: ${PERF_WORK_DIR}/instances"
        return 10
    fi
    MYSQL_DATA_ROOT="${PERF_WORK_DIR}/instances"
    MYSQL_BASE_DIR="${PERF_WORK_DIR}/mysql"
    MYSQLD_BIN="${MYSQL_BASE_DIR}/bin/mysqld"
    MYSQL_BIN="${MYSQL_BASE_DIR}/bin/mysql"
    MYSQLADMIN_BIN="${MYSQL_BASE_DIR}/bin/mysqladmin"
    MYSQL_SOURCE_RECORD="${PERF_WORK_DIR}/mysql-source.txt"
    MYSQL_AFOT_WORK_DIR="${PERF_WORK_DIR}/afot"
    MYSQL_AFOT_SOURCE_DIR="${MYSQL_AFOT_WORK_DIR}/percona-server"
    MYSQL_AFOT_COMPILER_DIR="${MYSQL_AFOT_WORK_DIR}/gcc-12.3.1-2025.06-aarch64-linux"
    MYSQL_AFOT_BOOST_DIR="${MYSQL_AFOT_WORK_DIR}/boost_1_77_0"
    MYSQL_AFOT_REPO_DIR="${MYSQL_AFOT_WORK_DIR}/A-FOT"
    MYSQL_AFOT_BUILD_SCRIPT="${MYSQL_AFOT_WORK_DIR}/build-percona.sh"
    MYSQL_AFOT_RUN_SCRIPT="${MYSQL_AFOT_WORK_DIR}/run-percona.sh"
    MYSQL_AFOT_CONFIG="${MYSQL_AFOT_WORK_DIR}/percona-cfgo.ini"
    MYSQL_AFOT_DATASET_DIR="${MYSQL_AFOT_WORK_DIR}/sysbench-baseline"
    MYSQL_INSTANCES_DIR="${MYSQL_DATA_ROOT}"
    if [[ -z "${MYSQL_BASE_PORT}" ]]; then
        local checksum
        checksum="$(printf '%s' "${PERF_RUN_ID}" | cksum)"
        MYSQL_BASE_PORT="$((20000 + ${checksum%% *} % 20000))"
    fi
    if [[ ! "${MYSQL_BASE_PORT}" =~ ^[1-9][0-9]{0,4}$ ]] || \
       (( MYSQL_BASE_PORT < 1024 || MYSQL_BASE_PORT + MYSQL_INSTANCE_COUNT - 1 > 65535 )); then
        log_message "ERROR: MYSQL_PORT must leave valid ports for all MySQL instances: ${MYSQL_BASE_PORT}"
        return 10
    fi
    configure_mysql_instance 1 || return $?
    SYSBENCH_BIN="${PERF_WORK_DIR}/sysbench-tools/sysbench-1.0.20/src/sysbench"
    SYSBENCH_LUA_DIR="${PERF_WORK_DIR}/sysbench-tools/sysbench-1.0.20/src/lua"
    MYSQL_PROFILING_PID_FILE="${MYSQL_AFOT_WORK_DIR}/profiling/run/mysqld.pid"
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR PERF_WORK_DIR
    export PERF_ACTUAL_VERSION_FILE TMPDIR MYSQL_SOURCE_RECORD
    export MYSQL_AFOT_WORK_DIR MYSQL_AFOT_SOURCE_DIR MYSQL_AFOT_COMPILER_DIR
    export MYSQL_AFOT_BOOST_DIR MYSQL_AFOT_REPO_DIR MYSQL_AFOT_BUILD_SCRIPT
    export MYSQL_AFOT_RUN_SCRIPT MYSQL_AFOT_CONFIG MYSQL_AFOT_DATASET_DIR MYSQL_AFOT_PROCESS_NAME
    export MYSQL_PROFILING_PID_FILE MYSQL_CONFIG_FILE MYSQL_CONFIG_TEMPLATE
    export MYSQL_CONTAINER_CPUS MYSQL_SYSBENCH_CPUS MYSQL_NUMA_NODE
}

initialize_runtime() {
    configure_runtime_paths || return $?
    if [[ -z "${MYSQL_PASSWORD}" ]]; then
        MYSQL_PASSWORD="boostkit-perf-${PERF_RUN_ID}"
    fi
    if [[ ! "${MYSQL_PASSWORD}" =~ ^[A-Za-z0-9._-]+$ ]]; then
        log_message "ERROR: MYSQL_PASSWORD must use only letters, numbers, dots, underscores, or hyphens"
        return 10
    fi
    mkdir -p "${RESULTS_DIR}" "${PERF_WORK_DIR}" "${SERVICE_DIR}" "${MYSQL_TMP_DIR}"
}

mysql_source_record_value() {
    local key="$1"
    local record="$2"

    [[ -f "${record}" ]] || return 1
    awk -F= -v key="${key}" '$1 == key { sub(/^[^=]*=/, ""); print; exit }' "${record}"
}

mysql_sha256_of() {
    local actual
    actual="$(sha256sum "$1" 2>/dev/null)" || return 1
    printf '%s\n' "${actual%% *}"
}

# Resolve the identity of the software the measured server must come from.
# base keeps the official tarball pinned in scripts/builders/base.sh; optimized
# reads the record the A-FOT build wrote and rejects anything that does not name
# the pinned Percona tag, the feedback-compilation flow and the deployed binary.
mysql_load_expected_artifact() {
    if [[ -n "${MYSQL_EXPECTED_ARTIFACT}" ]]; then
        return 0
    fi
    case "${PERF_VARIANT}" in
        base)
            MYSQL_EXPECTED_ARTIFACT="mysql-${SOFTWARE_VERSION}-linux-glibc2.28-${EXPECTED_ARCH}.tar.xz"
            MYSQL_EXPECTED_SHA256=""
            MYSQL_EXPECTED_RELEASE_NUMBER=""
            ;;
        optimized)
            local recorded_source recorded_tag recorded_artifact recorded_sha256
            local recorded_arch recorded_release
            if [[ "${EXPECTED_ARCH}" != "${MYSQL_OPTIMIZED_ARCH}" ]]; then
                # x86_64 optimized leg: the A-FOT flow is aarch64-only, so the
                # builder deployed the official upstream tarball instead.
                MYSQL_EXPECTED_ARTIFACT="mysql-${SOFTWARE_VERSION}-linux-glibc2.28-${EXPECTED_ARCH}.tar.xz"
                MYSQL_EXPECTED_SHA256=""
                MYSQL_EXPECTED_RELEASE_NUMBER=""
                log_message "NOTICE: optimized MySQL uses the upstream stock tarball on ${EXPECTED_ARCH}"
                export MYSQL_EXPECTED_ARTIFACT MYSQL_EXPECTED_SHA256 MYSQL_EXPECTED_RELEASE_NUMBER
                return 0
            fi
            if [[ ! -s "${MYSQL_SOURCE_RECORD}" ]]; then
                log_message "ERROR: the A-FOT build did not record its artifact: ${MYSQL_SOURCE_RECORD}"
                log_message "ERROR: build variant=optimized before starting the server"
                return 30
            fi
            if [[ "$(mysql_source_record_value variant "${MYSQL_SOURCE_RECORD}")" != optimized ]]; then
                log_message "ERROR: ${MYSQL_SOURCE_RECORD} was not written by the optimized build"
                return 30
            fi
            recorded_source="$(mysql_source_record_value source "${MYSQL_SOURCE_RECORD}")"
            recorded_tag="$(mysql_source_record_value percona_tag "${MYSQL_SOURCE_RECORD}")"
            recorded_artifact="$(mysql_source_record_value artifact "${MYSQL_SOURCE_RECORD}")"
            recorded_sha256="$(mysql_source_record_value artifact_sha256 "${MYSQL_SOURCE_RECORD}")"
            recorded_arch="$(mysql_source_record_value architecture "${MYSQL_SOURCE_RECORD}")"
            recorded_release="$(mysql_source_record_value release "${MYSQL_SOURCE_RECORD}")"
            if [[ "${recorded_source}" != "a-fot-autocfgo" || \
                  "${recorded_tag}" != "${MYSQL_OPTIMIZED_SOURCE_TAG}" || \
                  -z "${recorded_artifact}" || -z "${recorded_sha256}" || \
                  "${recorded_arch}" != "${MYSQL_OPTIMIZED_ARCH}" || \
                  "${recorded_release}" != "${MYSQL_OPTIMIZED_RELEASE}" ]]; then
                log_message "ERROR: ${MYSQL_SOURCE_RECORD} does not describe the A-FOT AutoCFGO build of ${MYSQL_OPTIMIZED_SOURCE_TAG}"
                log_message "ERROR: recorded source=${recorded_source:-unknown} tag=${recorded_tag:-unknown} arch=${recorded_arch:-unknown} release=${recorded_release:-unknown}"
                return 30
            fi
            MYSQL_EXPECTED_ARTIFACT="${recorded_artifact}"
            MYSQL_EXPECTED_SHA256="${recorded_sha256}"
            MYSQL_EXPECTED_RELEASE_NUMBER="${MYSQL_OPTIMIZED_RELEASE}"
            ;;
        *)
            log_message "ERROR: invalid build variant: ${PERF_VARIANT}"
            return 10
            ;;
    esac
    export MYSQL_EXPECTED_ARTIFACT MYSQL_EXPECTED_SHA256 MYSQL_EXPECTED_RELEASE_NUMBER
}

# Confirm that the deployed tree is the artifact the build recorded.  The base
# variant is pinned by the official tarball the build fetched, so it only has to
# report the expected server version; every optimized run that wrote a source
# record additionally has to match the mysqld hash recorded by the build.
mysql_verify_installed_artifact() {
    local actual_version recorded_sha256

    mysql_load_expected_artifact || return $?
    if [[ ! -x "${MYSQLD_BIN}" || ! -x "${MYSQL_BIN}" ]]; then
        log_message "ERROR: MySQL is not deployed (run build first)"
        return 40
    fi
    MYSQL_INSTALLED_SHA256="$(mysql_sha256_of "${MYSQLD_BIN}")" || {
        log_message "ERROR: cannot hash the deployed mysqld binary"
        return 40
    }
    if [[ "${PERF_VARIANT}" == optimized && -s "${MYSQL_SOURCE_RECORD}" ]]; then
        recorded_sha256="$(mysql_source_record_value mysqld_sha256 "${MYSQL_SOURCE_RECORD}")"
        if [[ -z "${recorded_sha256}" ]]; then
            log_message "ERROR: ${MYSQL_SOURCE_RECORD} does not record the deployed mysqld hash"
            return 30
        fi
        if [[ "${recorded_sha256}" != "${MYSQL_INSTALLED_SHA256}" ]]; then
            log_message "ERROR: the deployed mysqld does not match the binary built by ${MYSQL_EXPECTED_ARTIFACT}"
            return 30
        fi
    fi
    MYSQL_INSTALLED_BANNER="$("${MYSQLD_BIN}" --version 2>/dev/null)" || {
        log_message "ERROR: the deployed mysqld cannot report its version"
        return 40
    }
    actual_version="$(sed -nE 's/.*Ver ([0-9]+\.[0-9]+\.[0-9]+).*/\1/p' <<< "${MYSQL_INSTALLED_BANNER}")"
    if [[ "${actual_version}" != "${SOFTWARE_VERSION}" ]]; then
        log_message "ERROR: the deployed mysqld is ${actual_version:-unknown}, expected ${SOFTWARE_VERSION}"
        return 40
    fi
    export MYSQL_INSTALLED_BANNER MYSQL_INSTALLED_SHA256
}

# Install the runtime packages that were prefetched into
# ${MYSQL_OFFLINE_DIR}/rpm.  The directory is bind-mounted read-only at
# /opt/mysql-offline in the private container.  Returns 1 when no prefetched
# RPMs are present so the caller can fall back to the network path; any other
# non-zero value is a real installation failure.
install_mysql_container_offline_rpms() {
    local container="$1"

    if ! docker exec "${container}" sh -c 'ls /opt/mysql-offline/rpm/*.rpm >/dev/null 2>&1'; then
        return 1
    fi
    log_message "installing MySQL runtime libraries from prefetched RPMs in the container"
    docker exec --user 0 "${container}" sh -c \
        "dnf --disablerepo='*' --setopt=install_weak_deps=False --setopt=tsflags=noscripts install -y /opt/mysql-offline/rpm/*.rpm" || {
        log_message "ERROR: failed to install MySQL runtime libraries from the prefetched RPMs"
        return 30
    }
    docker exec --user 0 "${container}" ldconfig || {
        log_message "ERROR: failed to refresh the container linker cache"
        return 30
    }
    return 0
}

# The optimized package links more runtime libraries than the official tarball.
# Read what the deployed binary is missing inside the private container and let
# dnf resolve those capabilities, so the package set follows the artifact
# instead of a hand-maintained list.  Scriptlets are skipped because the
# container mounts /etc/passwd and /etc/group read-only; ldconfig is run
# explicitly afterwards instead.
install_mysql_optimized_container_libraries() {
    local ldd_report="${PERF_WORK_DIR}/mysql-ldd.txt"
    local soname
    local -a capability_specs=()
    local -a dnf_options=(--setopt=install_weak_deps=False --setopt=tsflags=noscripts)

    docker exec "${MYSQL_CONTAINER_NAME}" ldd "${MYSQLD_BIN}" > "${ldd_report}" 2>&1 || true
    while IFS= read -r soname; do
        [[ -n "${soname}" ]] || continue
        capability_specs+=("${soname}()(64bit)")
    done < <(awk '/=> not found/ { print $1 }' "${ldd_report}")
    if [[ "${#capability_specs[@]}" -eq 0 ]]; then
        log_message "ERROR: the optimized mysqld cannot run in ${MYSQL_CONTAINER_IMAGE} and ldd reports no missing soname; check the libraries it does link against"
        tail -n 20 "${ldd_report}" || true
        return 40
    fi
    log_message "installing MySQL runtime libraries missing from the private container: ${capability_specs[*]}"
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    docker exec --user 0 "${MYSQL_CONTAINER_NAME}" \
        dnf "${dnf_options[@]}" install -y "${capability_specs[@]}" || {
        log_message "ERROR: failed to install the MySQL runtime libraries missing from the container"
        return 30
    }
    docker exec --user 0 "${MYSQL_CONTAINER_NAME}" ldconfig || {
        log_message "ERROR: failed to refresh the container linker cache"
        return 30
    }
}

# Pin the server and the Sysbench client to two disjoint CPU sets on NUMA
# node 3, the way the vendor's reference run does (mysqld on one group, the
# client on the next).  Both stages derive the same split from the topology.
select_cpu_sets() {
    python3 - <<'PY'
import os
from pathlib import Path

def node_of(cpu):
    paths = sorted(Path(f"/sys/devices/system/cpu/cpu{cpu}").glob("node[0-9]*"))
    return paths[0].name if paths else None

affinity = sorted(os.sched_getaffinity(0))
node3 = [cpu for cpu in affinity if node_of(cpu) == "node3"]
if len(node3) < 8:
    raise SystemExit("NUMA node 3 has fewer than eight available CPUs")
server = node3[:8]
rest = node3[8:]
if len(rest) >= 8:
    sysbench = rest[:8]
else:
    others = [cpu for cpu in affinity if node_of(cpu) != "node3"]
    if len(others) < 8:
        raise SystemExit("not enough CPUs outside the server set to pin Sysbench")
    sysbench = others[:8]
print(",".join(map(str, server)), ",".join(map(str, sysbench)), "3")
PY
}

select_container_cpu_set() {
    local server_cpus sysbench_cpus numa_node
    read -r server_cpus sysbench_cpus numa_node < <(select_cpu_sets) || return 1
    printf '%s %s\n' "${server_cpus}" "${numa_node}"
}

select_sysbench_cpu_set() {
    local server_cpus sysbench_cpus numa_node
    read -r server_cpus sysbench_cpus numa_node < <(select_cpu_sets) || return 1
    printf '%s\n' "${sysbench_cpus}"
}

# Write the task-private my.cnf every variant starts from.
write_mysql_config() {
    if [[ ! -s "${MYSQL_CONFIG_TEMPLATE}" ]]; then
        log_message "ERROR: the MySQL tuning template is missing: ${MYSQL_CONFIG_TEMPLATE}"
        return 40
    fi
    mkdir -p "$(dirname "${MYSQL_CONFIG_FILE}")" || return 40
    cp -f "${MYSQL_CONFIG_TEMPLATE}" "${MYSQL_CONFIG_FILE}" || return 40
    chmod 0640 "${MYSQL_CONFIG_FILE}" || return 40
    log_message "MySQL tuning config: ${MYSQL_CONFIG_FILE}"
    return 0
}

verify_mysql_image_release() {
    local release
    release="$(docker run --rm --network=none "${MYSQL_CONTAINER_IMAGE}" cat /etc/os-release)" || {
        log_message "ERROR: cannot read the loaded openEuler image release"
        return 30
    }
    if ! grep -Eq '^ID="?openEuler"?$' <<< "${release}" || \
       ! grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}"; then
        log_message "ERROR: loaded MySQL image is not openEuler 24.03 LTS SP4"
        return 30
    fi
}

prepare_mysql_container_image() {
    local archive_name="openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    local archive checksum expected actual load_output image_architecture
    local image_url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${archive_name}"

    if [[ -s "${MYSQL_IMAGE_ARCHIVE_DIR}/${archive_name}" ]]; then
        archive="${MYSQL_IMAGE_ARCHIVE_DIR}/${archive_name}"
        log_message "using local openEuler container image archive: ${archive}"
    else
        archive="${PERF_WORK_DIR}/${archive_name}"
        log_message "downloading openEuler container image archive: ${image_url}"
        curl -fSL --retry 3 --connect-timeout 30 -o "${archive}" "${image_url}" || return 30
    fi

    if [[ -s "${MYSQL_IMAGE_ARCHIVE_DIR}/${archive_name}.sha256sum" ]]; then
        checksum="${MYSQL_IMAGE_ARCHIVE_DIR}/${archive_name}.sha256sum"
    else
        checksum="${PERF_WORK_DIR}/${archive_name}.sha256sum"
        log_message "downloading official image checksum: ${image_url}.sha256sum"
        curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${image_url}.sha256sum" || return 30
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
    MYSQL_CONTAINER_IMAGE="$(printf '%s\n' "${load_output}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
    if [[ -z "${MYSQL_CONTAINER_IMAGE}" ]] || ! docker image inspect "${MYSQL_CONTAINER_IMAGE}" >/dev/null 2>&1; then
        log_message "ERROR: docker load did not report an inspectable image: ${load_output}"
        return 30
    fi
    image_architecture="$(docker image inspect --format '{{.Architecture}}' "${MYSQL_CONTAINER_IMAGE}")"
    case "${EXPECTED_ARCH}:${image_architecture}" in
        x86_64:amd64|aarch64:arm64) ;;
        *) log_message "ERROR: loaded image architecture is ${image_architecture}, expected ${EXPECTED_ARCH}"; return 30 ;;
    esac
    verify_mysql_image_release || return $?
    log_message "openEuler container image is ready: ${MYSQL_CONTAINER_IMAGE} (${image_architecture})"
}

require_mysql_container() {
    local cpu_set numa_node offline_rpm_status=0
    local -a dnf_options=()
    local -a cert_mount=()
    local -a offline_mount=()

    if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
        log_message "ERROR: an accessible Docker daemon is required for the MySQL 8U32G container"
        return 30
    fi
    if docker container inspect "${MYSQL_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "ERROR: refusing to reuse an existing container: ${MYSQL_CONTAINER_NAME}"
        return 40
    fi
    if [[ -z "${MYSQL_CONTAINER_IMAGE}" ]]; then
        prepare_mysql_container_image || return $?
    fi
    read -r cpu_set numa_node < <(select_container_cpu_set) || {
        log_message "ERROR: cannot select available CPUs on NUMA node 3"
        return 40
    }
    [[ -n "${cpu_set}" && -n "${numa_node}" ]] || {
        log_message "ERROR: cannot select available CPUs on NUMA node 3"
        return 40
    }
    if [[ -n "${PERF_PROXY:-}" ]]; then
        if [[ ! -d "${MYSQL_CA_ANCHORS_DIR}" ]]; then
            log_message "ERROR: proxy CA certificate directory is missing: ${MYSQL_CA_ANCHORS_DIR}"
            return 30
        fi
        cert_mount+=(--mount "type=bind,source=${MYSQL_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    if [[ -d "${MYSQL_OFFLINE_DIR}" ]]; then
        offline_mount=(--mount "type=bind,source=${MYSQL_OFFLINE_DIR},target=/opt/mysql-offline,readonly")
    fi
    log_message "starting 8U32G MySQL container ${MYSQL_CONTAINER_NAME}: CPUs ${cpu_set}, NUMA ${numa_node}"
    docker run --detach --name "${MYSQL_CONTAINER_NAME}" \
        --label "boostkit.mysql.run-id=${PERF_RUN_ID}" \
        --cpus=8 --cpuset-cpus="${cpu_set}" --cpuset-mems="${numa_node}" \
        --memory=32g --ulimit nofile=65535:65535 \
        --network=host --user "$(id -u):$(id -g)" \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
        "${offline_mount[@]}" \
        "${cert_mount[@]}" \
        "${MYSQL_CONTAINER_IMAGE}" sleep infinity >/dev/null || return 40
    if [[ -n "${PERF_PROXY:-}" ]]; then
        log_message "updating CA trust in the private MySQL container"
        docker exec --user 0 "${MYSQL_CONTAINER_NAME}" update-ca-trust extract || {
            log_message "ERROR: failed to update CA trust in the MySQL container"
            return 30
        }
    fi
    log_message "switching private MySQL container repositories to the Huawei openEuler mirror"
    docker exec --user 0 "${MYSQL_CONTAINER_NAME}" sed -i \
        -e '/^meta/ s/^\(.*\)$/#\1/g' \
        -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
        /etc/yum.repos.d/openEuler.repo || {
        log_message "ERROR: failed to update openEuler repositories in the MySQL container"
        return 30
    }
    if ! docker exec "${MYSQL_CONTAINER_NAME}" "${MYSQLD_BIN}" --version >/dev/null 2>&1; then
        install_mysql_container_offline_rpms "${MYSQL_CONTAINER_NAME}" || offline_rpm_status=$?
        if [[ "${offline_rpm_status}" -eq 1 ]]; then
            if [[ "${PERF_VARIANT}" == optimized ]]; then
                install_mysql_optimized_container_libraries || return $?
            else
                log_message "installing missing MySQL runtime libraries in the private container"
                [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
                docker exec --user 0 "${MYSQL_CONTAINER_NAME}" \
                    dnf "${dnf_options[@]}" install -y libaio numactl-libs || return 30
            fi
        elif [[ "${offline_rpm_status}" -ne 0 ]]; then
            return "${offline_rpm_status}"
        fi
        docker exec "${MYSQL_CONTAINER_NAME}" "${MYSQLD_BIN}" --version >/dev/null 2>&1 || {
            log_message "ERROR: MySQL binary cannot run in ${MYSQL_CONTAINER_IMAGE}"
            return 40
        }
    fi
}

check_mysql_container() {
    [[ "$(docker inspect --format '{{.State.Running}}' "${MYSQL_CONTAINER_NAME}" 2>/dev/null)" == true ]] || {
        log_message "ERROR: managed MySQL container is not running: ${MYSQL_CONTAINER_NAME}"
        return 40
    }
}

remove_mysql_container() {
    if ! docker container inspect "${MYSQL_CONTAINER_NAME}" >/dev/null 2>&1; then
        return 0
    fi
    if [[ "$(docker inspect --format '{{index .Config.Labels "boostkit.mysql.run-id"}}' "${MYSQL_CONTAINER_NAME}" 2>/dev/null)" != "${PERF_RUN_ID}" ]]; then
        log_message "ERROR: refusing to remove container without this task's ownership label: ${MYSQL_CONTAINER_NAME}"
        return 50
    fi
    docker stop --time 30 "${MYSQL_CONTAINER_NAME}" >/dev/null || return 50
    docker rm "${MYSQL_CONTAINER_NAME}" >/dev/null || return 50
    log_message "removed managed MySQL container ${MYSQL_CONTAINER_NAME}"
}

configure_benchmark_account() {
    if [[ "${MYSQL_DB_USER}" == "root" ]]; then
        timeout 300 "${MYSQL_BIN}" --socket="${SOCKET_PATH}" -u root <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_PASSWORD}';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
ALTER USER 'root'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
CREATE DATABASE IF NOT EXISTS sbtest;
FLUSH PRIVILEGES;
SQL
        return $?
    fi

    timeout 300 "${MYSQL_BIN}" --socket="${SOCKET_PATH}" -u root <<SQL
CREATE USER IF NOT EXISTS '${MYSQL_DB_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO '${MYSQL_DB_USER}'@'%' WITH GRANT OPTION;
CREATE DATABASE IF NOT EXISTS sbtest;
FLUSH PRIVILEGES;
SQL
}

launch_mysql_server() {
    local mode="$1"
    local attempt actual_limit actual_connections actual_open_files server_limits
    local -a mode_options user_options=()

    if [[ "$(id -u)" -eq 0 ]]; then
        user_options=(--user=root)
    fi

    case "${mode}" in
        prepare)
            mode_options=(
                --innodb-flush-log-at-trx-commit=0
                --innodb-use-native-aio=OFF
                --skip-log-bin
            )
            ;;
        benchmark)
            mode_options=(
                --innodb-flush-log-at-trx-commit=1
                --innodb-use-native-aio=ON
                --log-bin="${DATADIR}/mysql-bin"
            )
            ;;
        *)
            log_message "ERROR: unsupported MySQL service mode: ${mode}"
            return 40
            ;;
    esac

    check_mysql_container || return 40
    if [[ ! -s "${MYSQL_CONFIG_FILE}" ]]; then
        log_message "ERROR: the task MySQL config is missing: ${MYSQL_CONFIG_FILE}"
        return 40
    fi
    docker exec "${MYSQL_CONTAINER_NAME}" "${MYSQLD_BIN}" \
        "--defaults-file=${MYSQL_CONFIG_FILE}" --daemonize \
        "${user_options[@]}" \
        --basedir="${MYSQL_BASE_DIR}" \
        --datadir="${DATADIR}" \
        --tmpdir="${MYSQL_TMP_DIR}" \
        --socket="${SOCKET_PATH}" \
        --pid-file="${PID_FILE}" \
        --port="${MYSQL_PORT}" \
        --bind-address="${MYSQL_HOST}" \
        --max-connections=2048 \
        --max-prepared-stmt-count="${MYSQL_PREPARED_STMT_LIMIT}" \
        --log-error="${ERR_LOG}" \
        "${mode_options[@]}" || {
        log_message "ERROR: failed to launch mysqld (see ${ERR_LOG})"
        return 40
    }

    for attempt in {1..60}; do
        if "${MYSQLADMIN_BIN}" --socket="${SOCKET_PATH}" -u root ping >/dev/null 2>&1; then
            local tuning_query='SELECT @@GLOBAL.max_prepared_stmt_count, @@GLOBAL.max_connections, @@GLOBAL.open_files_limit, @@GLOBAL.innodb_buffer_pool_size, @@GLOBAL.innodb_io_capacity, @@GLOBAL.innodb_flush_method'
            if [[ "${mode}" == prepare ]]; then
                server_limits="$("${MYSQL_BIN}" --socket="${SOCKET_PATH}" -u root -N \
                    -e "${tuning_query}")" || {
                    log_message "ERROR: cannot verify MySQL server limits"
                    return 40
                }
            else
                server_limits="$(MYSQL_PWD="${MYSQL_PASSWORD}" "${MYSQL_BIN}" \
                    "-h${MYSQL_HOST}" "-P${MYSQL_PORT}" "-u${MYSQL_DB_USER}" -N \
                    -e "${tuning_query}")" || {
                    log_message "ERROR: cannot verify MySQL server limits"
                    return 40
                }
            fi
            read -r actual_limit actual_connections actual_open_files \
                actual_buffer_pool actual_io_capacity actual_flush_method <<< "${server_limits}"
            if [[ "${actual_buffer_pool:-}" != "${MYSQL_EXPECTED_BUFFER_POOL_SIZE}" || \
                  "${actual_io_capacity:-}" != "${MYSQL_EXPECTED_IO_CAPACITY}" || \
                  "${actual_flush_method:-}" != "${MYSQL_EXPECTED_FLUSH_METHOD}" ]]; then
                log_message "ERROR: MySQL did not apply ${MYSQL_CONFIG_FILE}: buffer_pool=${actual_buffer_pool:-?} io_capacity=${actual_io_capacity:-?} flush_method=${actual_flush_method:-?}"
                return 40
            fi
            if [[ "${actual_limit}" != "${MYSQL_PREPARED_STMT_LIMIT}" ]]; then
                log_message "ERROR: MySQL max_prepared_stmt_count is ${actual_limit}, expected ${MYSQL_PREPARED_STMT_LIMIT}"
                return 40
            fi
            if [[ ! "${actual_connections}" =~ ^[0-9]+$ ]] || (( actual_connections < 2048 )); then
                log_message "ERROR: MySQL max_connections is ${actual_connections:-unavailable}, expected at least 2048 (open_files_limit=${actual_open_files:-unavailable})"
                return 40
            fi
            log_message "mysqld is ready on port ${MYSQL_PORT} (socket ${SOCKET_PATH})"
            log_message "verified MySQL limits: max_connections=${actual_connections}, open_files_limit=${actual_open_files}"
            log_message "verified tuning: buffer_pool=${actual_buffer_pool} io_capacity=${actual_io_capacity} flush_method=${actual_flush_method}"
            return 0
        fi
        sleep 1
    done
    log_message "ERROR: mysqld did not become ready (see ${ERR_LOG})"
    return 40
}

shutdown_mysql_server() {
    local attempt

    if [[ ! -S "${SOCKET_PATH}" ]]; then
        return 0
    fi
    if ! MYSQL_PWD="${MYSQL_PASSWORD}" "${MYSQLADMIN_BIN}" \
        --socket="${SOCKET_PATH}" -u root shutdown; then
        log_message "ERROR: failed to shut down managed MySQL instance"
        return 50
    fi
    for attempt in {1..40}; do
        if [[ ! -S "${SOCKET_PATH}" ]]; then
            return 0
        fi
        sleep 0.5
    done
    log_message "ERROR: managed MySQL socket is still present after shutdown"
    return 50
}

# A-FOT profiles the server on the runner host, outside the measurement
# container (the build stage may be cancelled between two substages).  stop.sh
# reclaims that process from its pid file, but only when the command line is the
# mysqld this task installed.
stop_mysql_profiling_server() {
    local pid cmdline
    [[ -s "${MYSQL_PROFILING_PID_FILE}" ]] || return 0
    pid="$(cat "${MYSQL_PROFILING_PID_FILE}" 2>/dev/null || true)"
    if [[ -z "${pid}" ]] || ! kill -0 "${pid}" 2>/dev/null; then
        rm -f -- "${MYSQL_PROFILING_PID_FILE}"
        return 0
    fi
    cmdline="$(tr '\0' ' ' < "/proc/${pid}/cmdline" 2>/dev/null || true)"
    if [[ "${cmdline}" != *"${MYSQLD_BIN}"* ]]; then
        log_message "NOTICE: pid ${pid} from ${MYSQL_PROFILING_PID_FILE} is not this task's mysqld; leaving it alone"
        rm -f -- "${MYSQL_PROFILING_PID_FILE}"
        return 0
    fi
    log_message "stopping the A-FOT profiling mysqld (pid ${pid})"
    kill -TERM "${pid}" 2>/dev/null || true
    local waited=0
    while kill -0 "${pid}" 2>/dev/null; do
        sleep 1
        waited=$((waited + 1))
        if (( waited >= 120 )); then
            log_message "NOTICE: profiling mysqld did not stop; sending SIGKILL"
            kill -KILL "${pid}" 2>/dev/null || true
            break
        fi
    done
    rm -f -- "${MYSQL_PROFILING_PID_FILE}"
}

run_sysbench() {
    local workload="$1" threads="$2" duration="$3" label="$4"
    local workload_script="${SYSBENCH_LUA_DIR}/oltp_${workload}.lua"
    local raw_output="${RESULTS_DIR}/sysbench_raw.log"
    local run_output="${RESULTS_DIR}/sysbench-runs/${label}.log"
    local action=run
    # The private Sysbench embeds the client library directory of the deployed
    # server as an rpath; exporting it as well keeps a pre-built client usable
    # when the server tree is moved between runs.
    local -a command_environment=(LUA_PATH="${SYSBENCH_LUA_DIR}/?.lua;;")
    local -a launch=()
    if [[ -n "${MYSQL_SYSBENCH_CPUS:-}" ]]; then
        launch=(taskset -c "${MYSQL_SYSBENCH_CPUS}")
    fi
    if [[ -n "${MYSQL_BASE_DIR:-}" && -d "${MYSQL_BASE_DIR}/lib" ]]; then
        command_environment+=("LD_LIBRARY_PATH=${MYSQL_BASE_DIR}/lib${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}")
    fi
    local -a command=(
        "${SYSBENCH_BIN}" --db-driver=mysql
        "--mysql-host=${MYSQL_HOST}" "--mysql-port=${MYSQL_PORT}"
        "--mysql-user=${MYSQL_DB_USER}" "--mysql-password=${MYSQL_PASSWORD}"
        --mysql-db=sbtest --table_size=${SYSBENCH_TABLE_SIZE} --tables=64
        "--threads=${threads}" "--percentile=95" --report-interval=1
    )

    if [[ "${duration}" -gt 0 ]]; then
        command+=("--time=${duration}")
    fi
    if [[ "${label}" == prepare ]]; then
        action=prepare
    fi
    command+=("${workload_script}" "${action}")
    printf '# %s: oltp_%s %s, threads=%s, time=%s\n' \
        "${label}" "${workload}" "${action}" "${threads}" "${duration}" | tee -a "${raw_output}" "${run_output}"
    launch+=("${command[@]}")
    if ! env "${command_environment[@]}" "${launch[@]}" 2>&1 \
        | tee -a "${raw_output}" "${run_output}"; then
        log_message "ERROR: Sysbench ${label} failed"
        return 50
    fi
    # Some Sysbench prepare worker failures are printed as FATAL while the
    # parent process still exits successfully. Never snapshot partial data.
    if grep -q 'FATAL:' "${run_output}"; then
        log_message "ERROR: Sysbench ${label} reported FATAL errors despite exit code 0"
        return 50
    fi
}

require_mysql_tools() {
    local command_name package
    local packages=()

    # The MySQL binary archive needs the first group.  The remaining tools and
    # development headers are required later when this case builds the
    # pinned upstream Sysbench client from its original source.
    for command_name in md5sum tar ldd sed tee curl git make gcc autoreconf automake libtoolize pkg-config python3 sudo; do
        if command -v "${command_name}" >/dev/null 2>&1; then
            continue
        fi
        case "${command_name}" in
            md5sum|tee) package="coreutils" ;;
            tar) package="tar" ;;
            ldd) package="glibc-common" ;;
            sed) package="sed" ;;
            curl) package="curl" ;;
            git) package="git" ;;
            make) package="make" ;;
            gcc) package="gcc" ;;
            autoreconf) package="autoconf" ;;
            automake) package="automake" ;;
            libtoolize) package="libtool" ;;
            pkg-config) package="pkgconf-pkg-config" ;;
            python3) package="python3" ;;
            sudo) package="sudo" ;;
        esac
        log_message "missing required MySQL test command: ${command_name}"
        packages+=("${package}")
    done

    for package in libaio-devel openssl-devel; do
        if ! rpm -q "${package}" >/dev/null 2>&1; then
            log_message "missing required MySQL test package: ${package}"
            packages+=("${package}")
        fi
    done

    if [[ "${#packages[@]}" -eq 0 ]]; then
        return 0
    fi
    if ! command -v dnf >/dev/null 2>&1; then
        log_message "ERROR: dnf is required to install MySQL test prerequisites"
        return 30
    fi

    local dnf_options=()
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    log_message "installing missing MySQL test packages: ${packages[*]}"
    if [[ "$(id -u)" -eq 0 ]]; then
        dnf "${dnf_options[@]}" install -y "${packages[@]}" || return 30
    elif ! command -v sudo >/dev/null 2>&1; then
        log_message "ERROR: sudo is required to install MySQL test prerequisites"
        return 30
    elif ! sudo -n dnf "${dnf_options[@]}" install -y "${packages[@]}"; then
        log_message "ERROR: failed to install MySQL test prerequisites"
        return 30
    fi

    for command_name in md5sum tar ldd sed tee curl git make gcc autoreconf automake libtoolize pkg-config python3 sudo; do
        if ! command -v "${command_name}" >/dev/null 2>&1; then
            log_message "ERROR: required MySQL test command remains unavailable: ${command_name}"
            return 30
        fi
    done
    for package in libaio-devel openssl-devel; do
        if ! rpm -q "${package}" >/dev/null 2>&1; then
            log_message "ERROR: required MySQL test package remains unavailable: ${package}"
            return 30
        fi
    done
}
