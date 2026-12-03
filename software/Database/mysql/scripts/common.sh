#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_NAME="mysql"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-8.0.43}"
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

# Connection settings for the throwaway server and for the benchmark client.
MYSQL_HOST="${MYSQL_HOST:-127.0.0.1}"
MYSQL_PORT="${MYSQL_PORT:-}"
MYSQL_BASE_PORT="${MYSQL_PORT}"
MYSQL_INSTANCE_COUNT=1
MYSQL_INSTANCE_ID=1
MYSQL_DB_USER="${MYSQL_DB_USER:-root}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-}"
MYSQL_DATA_ROOT="${MYSQL_DATA_ROOT:-}"
# Connection and buffer tuning.  The values below are the Kunpeng BoostKit
# "数据库参数调优" (kunpengdbstune_05_0017) profile scaled to the private
# 8 vCPU / 32 GiB container: the reference file assumes a whole server
# (230G buffer pool, 64 pool instances, a 64G redo log and 30000 IOPS), so the
# allocations are reduced by the container's memory and CPU share while the
# ratios and knobs stay the same.  README.md carries the per-parameter mapping.
MYSQL_SERVER_PROFILE="kunpeng-container-8u32g"
MYSQL_MAX_CONNECTIONS=2000
# The Kunpeng reference file uses 128000, but this case prepares 64 tables from
# 256 threads and each thread prepares its statements per table, so read_write
# at 256 threads already exceeds 128000 and fails with error 1461.  Keep the
# case's proven headroom instead; README documents the deviation.
MYSQL_PREPARED_STMT_LIMIT=1048576
MYSQL_BUFFER_POOL_SIZE="20G"
MYSQL_BUFFER_POOL_BYTES=21474836480
MYSQL_BUFFER_POOL_INSTANCES=8
MYSQL_REDO_LOG_CAPACITY="4G"
MYSQL_REDO_LOG_BYTES=4294967296
MYSQL_LOG_BUFFER_SIZE="256M"
MYSQL_IO_CAPACITY=10000
MYSQL_IO_CAPACITY_MAX=20000
MYSQL_LRU_SCAN_DEPTH=2000
MYSQL_PAGE_CLEANERS=8
MYSQL_IO_THREADS=8
MYSQL_PURGE_THREADS=8
MYSQL_TABLE_OPEN_CACHE=30000
MYSQL_TABLE_OPEN_CACHE_INSTANCES=16
MYSQL_INNODB_OPEN_FILES=10000
MYSQL_THREAD_CACHE_SIZE=2000
MYSQL_BACK_LOG=4000
MYSQL_SPIN_WAIT_DELAY=20
MYSQL_SYNC_SPIN_LOOPS=25
MYSQL_SPIN_WAIT_PAUSE_MULTIPLIER=5
MYSQL_SQL_MODE="STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION,NO_AUTO_VALUE_ON_ZERO,STRICT_ALL_TABLES"
# CPU plan shared by the mysqld container and the host-side Sysbench client.
MYSQL_CPU_COUNT=8
SYSBENCH_CPU_COUNT=8
MYSQL_CPUSET=""
SYSBENCH_CPUSET=""
MYSQL_NUMA_NODE=""
MYSQL_CPUSET_FILE=""
MYSQL_SYSBENCH_SHARES_MYSQL=0
MYSQL_SYSBENCH_SHORTFALL=0
MYSQL_IMAGE_ARCHIVE_DIR="${MYSQL_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
MYSQL_CA_ANCHORS_DIR="${MYSQL_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
MYSQL_CONTAINER_IMAGE=""
MYSQL_CONTAINER_NAME=""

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
SYSBENCH_BIN=""
SYSBENCH_LUA_DIR=""

log_message() {
    printf '[mysql] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"
}

# Kunpeng BoostKit "数据库参数调优" profile scaled to the private 8 vCPU /
# 32 GiB container.  innodb_redo_log_capacity is the MySQL 8.0.30+ replacement
# for the deprecated innodb_log_file_size plus innodb_log_files_in_group pair.
MYSQL_TUNING_OPTIONS=(
    --server-id=1
    --max-connections="${MYSQL_MAX_CONNECTIONS}"
    --back-log="${MYSQL_BACK_LOG}"
    --max-prepared-stmt-count="${MYSQL_PREPARED_STMT_LIMIT}"
    --performance-schema=OFF
    --ssl=0
    --default-authentication-plugin=mysql_native_password
    --innodb-file-per-table=ON
    --innodb-buffer-pool-size="${MYSQL_BUFFER_POOL_SIZE}"
    --innodb-buffer-pool-instances="${MYSQL_BUFFER_POOL_INSTANCES}"
    --innodb-redo-log-capacity="${MYSQL_REDO_LOG_CAPACITY}"
    --innodb-log-buffer-size="${MYSQL_LOG_BUFFER_SIZE}"
    --innodb-open-files="${MYSQL_INNODB_OPEN_FILES}"
    --innodb-flush-method=O_DIRECT
    --innodb-io-capacity="${MYSQL_IO_CAPACITY}"
    --innodb-io-capacity-max="${MYSQL_IO_CAPACITY_MAX}"
    --innodb-lru-scan-depth="${MYSQL_LRU_SCAN_DEPTH}"
    --innodb-page-cleaners="${MYSQL_PAGE_CLEANERS}"
    --innodb-read-io-threads="${MYSQL_IO_THREADS}"
    --innodb-write-io-threads="${MYSQL_IO_THREADS}"
    --innodb-purge-threads="${MYSQL_PURGE_THREADS}"
    --innodb-spin-wait-delay="${MYSQL_SPIN_WAIT_DELAY}"
    --innodb-sync-spin-loops="${MYSQL_SYNC_SPIN_LOOPS}"
    --innodb-spin-wait-pause-multiplier="${MYSQL_SPIN_WAIT_PAUSE_MULTIPLIER}"
    --innodb-flush-neighbors=0
    --innodb-adaptive-hash-index=0
    --table-open-cache="${MYSQL_TABLE_OPEN_CACHE}"
    --table-open-cache-instances="${MYSQL_TABLE_OPEN_CACHE_INSTANCES}"
    --thread-cache-size="${MYSQL_THREAD_CACHE_SIZE}"
    --sync-binlog=1
    --default-time-zone=+8:00
    "--sql-mode=${MYSQL_SQL_MODE}"
)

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
    MYSQL_CONTAINER_NAME="boostkit-mysql-${EXPECTED_ARCH}-${PERF_RUN_ID}-${instance_id}"
    MYSQL_PORT="$((MYSQL_BASE_PORT + instance_id - 1))"
    TMPDIR="${MYSQL_TMP_DIR}"
    export TMPDIR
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
    MYSQL_CPUSET_FILE="${PERF_WORK_DIR}/cpu-plan.json"
    MYSQLD_BIN="${MYSQL_BASE_DIR}/bin/mysqld"
    MYSQL_BIN="${MYSQL_BASE_DIR}/bin/mysql"
    MYSQLADMIN_BIN="${MYSQL_BASE_DIR}/bin/mysqladmin"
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
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR PERF_WORK_DIR
    export PERF_ACTUAL_VERSION_FILE TMPDIR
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

# Partition the available NUMA node 3 CPUs: the first eight are the mysqld
# container's cpuset, the next eight are reserved for the host-side Sysbench
# client so the two sides never timeshare a core.  When node 3 exposes too few
# CPUs the plan degrades explicitly instead of silently spreading across NUMA
# nodes: Sysbench takes the remaining CPUs, or shares the mysqld set when there
# is nothing left.
select_mysql_cpu_plan() {
    python3 - "${MYSQL_CPU_COUNT}" "${SYSBENCH_CPU_COUNT}" <<'PY'
import os
import sys
from pathlib import Path

mysql_count = int(sys.argv[1])
sysbench_count = int(sys.argv[2])

node_cpus = []
for cpu in sorted(os.sched_getaffinity(0)):
    node_paths = sorted(Path(f"/sys/devices/system/cpu/cpu{cpu}").glob("node[0-9]*"))
    if node_paths and node_paths[0].name == "node3":
        node_cpus.append(cpu)

if len(node_cpus) < mysql_count:
    raise SystemExit(
        f"NUMA node 3 has {len(node_cpus)} available CPUs, fewer than the {mysql_count} required"
    )

mysqld_cpus = node_cpus[:mysql_count]
remaining = node_cpus[mysql_count:]
shares_mysqld = 0
shortfall = 0
if len(remaining) >= sysbench_count:
    sysbench_cpus = remaining[:sysbench_count]
elif remaining:
    sysbench_cpus = remaining
    shortfall = 1
else:
    sysbench_cpus = mysqld_cpus
    shares_mysqld = 1
    shortfall = 1

print(
    ",".join(map(str, mysqld_cpus)),
    ",".join(map(str, sysbench_cpus)),
    3,
    shares_mysqld,
    shortfall,
)
PY
}

write_cpu_plan() {
    mkdir -p "$(dirname "${MYSQL_CPUSET_FILE}")"
    python3 - "${MYSQL_CPUSET_FILE}" "${MYSQL_CPUSET}" "${SYSBENCH_CPUSET}" \
        "${MYSQL_NUMA_NODE}" "${MYSQL_SYSBENCH_SHARES_MYSQL}" "${MYSQL_SYSBENCH_SHORTFALL}" <<'PY'
import json
import sys

path, mysqld_cpus, sysbench_cpus, numa_node, shares, shortfall = sys.argv[1:]
with open(path, "w", encoding="utf-8") as handle:
    json.dump({
        "mysqld_cpus": mysqld_cpus,
        "sysbench_cpus": sysbench_cpus,
        "numa_node": int(numa_node),
        "sysbench_shares_mysqld": bool(int(shares)),
        "sysbench_shortfall": bool(int(shortfall)),
    }, handle, indent=2)
    handle.write("\n")
PY
}

# The plan is created while the container is started and reused by the test
# stage, so both stages pin to exactly the same cores.  Each framework stage is
# a new shell, hence the JSON hand-off under PERF_WORK_DIR.
resolve_cpu_plan() {
    local plan mysqld_cpus sysbench_cpus numa_node shares shortfall

    if [[ -n "${MYSQL_CPUSET}" && -n "${SYSBENCH_CPUSET}" ]]; then
        return 0
    fi
    if [[ -z "${MYSQL_CPUSET_FILE}" ]]; then
        MYSQL_CPUSET_FILE="${PERF_WORK_DIR}/cpu-plan.json"
    fi
    if [[ -s "${MYSQL_CPUSET_FILE}" ]]; then
        plan="$(
            python3 - "${MYSQL_CPUSET_FILE}" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    plan = json.load(handle)
print(
    plan["mysqld_cpus"],
    plan["sysbench_cpus"],
    plan["numa_node"],
    int(bool(plan["sysbench_shares_mysqld"])),
    int(bool(plan["sysbench_shortfall"])),
)
PY
        )" || {
            log_message "ERROR: cannot read the task CPU plan: ${MYSQL_CPUSET_FILE}"
            return 40
        }
    else
        plan="$(select_mysql_cpu_plan)" || {
            log_message "ERROR: cannot select available CPUs on NUMA node 3 (need at least ${MYSQL_CPU_COUNT} CPUs)"
            return 40
        }
    fi

    read -r mysqld_cpus sysbench_cpus numa_node shares shortfall <<< "${plan}"
    if [[ -z "${mysqld_cpus}" || -z "${sysbench_cpus}" || -z "${numa_node}" ]]; then
        log_message "ERROR: invalid CPU plan for the MySQL container: ${plan}"
        return 40
    fi
    MYSQL_CPUSET="${mysqld_cpus}"
    SYSBENCH_CPUSET="${sysbench_cpus}"
    MYSQL_NUMA_NODE="${numa_node}"
    MYSQL_SYSBENCH_SHARES_MYSQL="${shares}"
    MYSQL_SYSBENCH_SHORTFALL="${shortfall}"
    if [[ ! -s "${MYSQL_CPUSET_FILE}" ]]; then
        write_cpu_plan || return 40
    fi
    if [[ "${shares}" == 1 ]]; then
        log_message "WARNING: NUMA node ${numa_node} leaves no CPU for Sysbench; it shares the mysqld cores ${MYSQL_CPUSET}"
    elif [[ "${shortfall}" == 1 ]]; then
        log_message "WARNING: NUMA node ${numa_node} leaves fewer than ${SYSBENCH_CPU_COUNT} CPUs for Sysbench; it is pinned to ${SYSBENCH_CPUSET}"
    fi
    log_message "CPU plan: mysqld=${MYSQL_CPUSET}, sysbench=${SYSBENCH_CPUSET}, NUMA node ${MYSQL_NUMA_NODE}"
}

# Compare two CPU lists ("0,1,2" or "0-2") as sets, so docker's own rendering of
# the cpuset does not decide whether the task CPU plan was applied.
cpu_sets_match() {
    python3 - "$1" "$2" <<'PY'
import sys


def expand(text: str) -> set[int]:
    cpus: set[int] = set()
    for part in text.split(","):
        part = part.strip()
        if not part:
            continue
        if "-" in part:
            first, last = part.split("-", 1)
            cpus.update(range(int(first), int(last) + 1))
        else:
            cpus.add(int(part))
    return cpus


raise SystemExit(0 if expand(sys.argv[1]) == expand(sys.argv[2]) else 1)
PY
}

verify_mysql_container_cpuset() {
    local actual_cpus

    actual_cpus="$(docker inspect --format '{{.HostConfig.CpusetCpus}}' "${MYSQL_CONTAINER_NAME}" 2>/dev/null)" || {
        log_message "ERROR: cannot read the container CPU set: ${MYSQL_CONTAINER_NAME}"
        return 40
    }
    if ! cpu_sets_match "${actual_cpus}" "${MYSQL_CPUSET}"; then
        log_message "ERROR: container CPUs ${actual_cpus} differ from the task CPU plan ${MYSQL_CPUSET}"
        return 40
    fi
    log_message "verified MySQL container CPU set: ${actual_cpus}"
}

verify_sysbench_cpu_binding() {
    local allowed

    if ! command -v taskset >/dev/null 2>&1; then
        log_message "ERROR: taskset is required to pin the Sysbench client"
        return 50
    fi
    allowed="$(taskset -c "${SYSBENCH_CPUSET}" bash -c 'awk "/^Cpus_allowed_list:/ {print \$2}" /proc/self/status')" || {
        log_message "ERROR: cannot apply the Sysbench CPU binding ${SYSBENCH_CPUSET}"
        return 50
    }
    if ! cpu_sets_match "${SYSBENCH_CPUSET}" "${allowed}"; then
        log_message "ERROR: Sysbench CPU affinity ${allowed:-unavailable} does not match the plan ${SYSBENCH_CPUSET}"
        return 50
    fi
    log_message "verified Sysbench CPU binding: ${allowed}"
}

write_cpu_plan_record() {
    local record="${RESULTS_DIR}/cpu-binding.json"

    python3 - "${record}" "${PERF_RUN_ID}" "${MYSQL_CPUSET}" "${SYSBENCH_CPUSET}" \
        "${MYSQL_NUMA_NODE}" "${MYSQL_SYSBENCH_SHARES_MYSQL}" "${MYSQL_SYSBENCH_SHORTFALL}" <<'PY'
import json
import sys

path, run_id, mysqld_cpus, sysbench_cpus, numa_node, shares, shortfall = sys.argv[1:]
with open(path, "w", encoding="utf-8") as handle:
    json.dump({
        "run_id": run_id,
        "mysqld_cpus": mysqld_cpus,
        "sysbench_cpus": sysbench_cpus,
        "numa_node": int(numa_node),
        "sysbench_shares_mysqld": bool(int(shares)),
        "sysbench_shortfall": bool(int(shortfall)),
    }, handle, indent=2)
    handle.write("\n")
PY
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
    local -a dnf_options=()
    local -a cert_mount=()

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
    resolve_cpu_plan || return $?
    if [[ -n "${PERF_PROXY:-}" ]]; then
        if [[ ! -d "${MYSQL_CA_ANCHORS_DIR}" ]]; then
            log_message "ERROR: proxy CA certificate directory is missing: ${MYSQL_CA_ANCHORS_DIR}"
            return 30
        fi
        cert_mount+=(--mount "type=bind,source=${MYSQL_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    log_message "starting 8U32G MySQL container ${MYSQL_CONTAINER_NAME}: CPUs ${MYSQL_CPUSET}, NUMA ${MYSQL_NUMA_NODE}"
    docker run --detach --name "${MYSQL_CONTAINER_NAME}" \
        --label "boostkit.mysql.run-id=${PERF_RUN_ID}" \
        --cpus=8 --cpuset-cpus="${MYSQL_CPUSET}" --cpuset-mems="${MYSQL_NUMA_NODE}" \
        --memory=32g --ulimit nofile=65535:65535 \
        --network=host --user "$(id -u):$(id -g)" \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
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
        log_message "installing missing MySQL runtime libraries in the private container"
        [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
        docker exec --user 0 "${MYSQL_CONTAINER_NAME}" \
            dnf "${dnf_options[@]}" install -y libaio numactl-libs || return 30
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
        # The tuned profile runs with ssl=0, so every account Sysbench can
        # reach must use mysql_native_password: caching_sha2_password refuses
        # to authenticate over an unencrypted TCP connection, and the account
        # created by --initialize-insecure would keep caching_sha2_password.
        "${MYSQL_BIN}" --socket="${SOCKET_PATH}" -u root <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '${MYSQL_PASSWORD}';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED WITH mysql_native_password BY '${MYSQL_PASSWORD}';
ALTER USER 'root'@'%' IDENTIFIED WITH mysql_native_password BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
CREATE DATABASE IF NOT EXISTS sbtest;
FLUSH PRIVILEGES;
SQL
        return $?
    fi

    "${MYSQL_BIN}" --socket="${SOCKET_PATH}" -u root <<SQL
CREATE USER IF NOT EXISTS '${MYSQL_DB_USER}'@'%' IDENTIFIED WITH mysql_native_password BY '${MYSQL_PASSWORD}';
ALTER USER '${MYSQL_DB_USER}'@'%' IDENTIFIED WITH mysql_native_password BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO '${MYSQL_DB_USER}'@'%' WITH GRANT OPTION;
CREATE DATABASE IF NOT EXISTS sbtest;
FLUSH PRIVILEGES;
SQL
}

# Values that mysqld reports back once the tuned configuration is applied.
MYSQL_EFFECTIVE_CONFIG_FIELDS="max_prepared_stmt_count max_connections open_files_limit innodb_buffer_pool_size innodb_buffer_pool_instances innodb_redo_log_capacity innodb_flush_method innodb_io_capacity innodb_io_capacity_max innodb_page_cleaners table_open_cache innodb_open_files performance_schema have_ssl sql_mode log_bin innodb_flush_log_at_trx_commit innodb_use_native_aio"
MYSQL_EFFECTIVE_CONFIG_QUERY='SELECT @@GLOBAL.max_prepared_stmt_count, @@GLOBAL.max_connections, @@GLOBAL.open_files_limit, @@GLOBAL.innodb_buffer_pool_size, @@GLOBAL.innodb_buffer_pool_instances, @@GLOBAL.innodb_redo_log_capacity, @@GLOBAL.innodb_flush_method, @@GLOBAL.innodb_io_capacity, @@GLOBAL.innodb_io_capacity_max, @@GLOBAL.innodb_page_cleaners, @@GLOBAL.table_open_cache, @@GLOBAL.innodb_open_files, @@GLOBAL.performance_schema, @@GLOBAL.have_ssl, @@GLOBAL.sql_mode, @@GLOBAL.log_bin, @@GLOBAL.innodb_flush_log_at_trx_commit, @@GLOBAL.innodb_use_native_aio'

read_mysql_effective_config() {
    local mode="$1"

    if [[ "${mode}" == prepare ]]; then
        "${MYSQL_BIN}" --socket="${SOCKET_PATH}" -u root -N -B \
            -e "${MYSQL_EFFECTIVE_CONFIG_QUERY}"
        return $?
    fi
    MYSQL_PWD="${MYSQL_PASSWORD}" "${MYSQL_BIN}" \
        "-h${MYSQL_HOST}" "-P${MYSQL_PORT}" "-u${MYSQL_DB_USER}" -N -B \
        -e "${MYSQL_EFFECTIVE_CONFIG_QUERY}"
}

render_mysql_config_snapshot() {
    local values

    values="$(read_mysql_effective_config benchmark)" || {
        log_message "ERROR: cannot read the benchmark MySQL configuration"
        return 50
    }
    python3 - "${MYSQL_EFFECTIVE_CONFIG_FIELDS}" "${values}" "${MYSQL_SERVER_PROFILE}" \
        "${MYSQL_CPUSET}" "${SYSBENCH_CPUSET}" "${MYSQL_NUMA_NODE}" <<'PY'
import sys

fields = sys.argv[1].split()
values = sys.argv[2].split("\t")
if len(values) != len(fields):
    raise SystemExit(f"expected {len(fields)} configuration values, got {len(values)}")
profile, mysqld_cpus, sysbench_cpus, numa_node = sys.argv[3:]
print(f"# benchmark configuration profile: {profile}")
print(f"# mysqld cpus: {mysqld_cpus}")
print(f"# sysbench cpus: {sysbench_cpus}")
print(f"# numa node: {numa_node}")
for name, value in zip(fields, values):
    print(f"# {name}={value}")
PY
}

expect_effective_value() {
    local name="$1"
    local actual="$2"
    local expected="$3"

    if [[ "${actual}" != "${expected}" ]]; then
        log_message "ERROR: MySQL ${name} is ${actual:-unavailable}, expected ${expected}"
        return 40
    fi
}

launch_mysql_server() {
    local mode="$1"
    local attempt
    local prepared connections open_files pool_bytes pool_instances redo_bytes flush_method
    local io_capacity io_capacity_max page_cleaners table_cache innodb_open_files
    local perf_schema have_ssl sql_mode log_bin flush_at_commit native_aio
    local expected_mode server_config
    local -a sql_modes=()
    local -a mode_options user_options=()

    if [[ "$(id -u)" -eq 0 ]]; then
        user_options=(--user=root)
    fi

    case "${mode}" in
        prepare)
            # Bulk-loading 64 x 10,000,000 rows is not measured; the benchmark
            # mode restores the documented durability settings.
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
    docker exec "${MYSQL_CONTAINER_NAME}" "${MYSQLD_BIN}" --no-defaults --daemonize \
        "${user_options[@]}" \
        --basedir="${MYSQL_BASE_DIR}" \
        --datadir="${DATADIR}" \
        --tmpdir="${MYSQL_TMP_DIR}" \
        --socket="${SOCKET_PATH}" \
        --pid-file="${PID_FILE}" \
        --port="${MYSQL_PORT}" \
        --bind-address="${MYSQL_HOST}" \
        --log-error="${ERR_LOG}" \
        "${MYSQL_TUNING_OPTIONS[@]}" \
        "${mode_options[@]}" || {
        log_message "ERROR: failed to launch mysqld (see ${ERR_LOG})"
        return 40
    }

    for attempt in {1..60}; do
        if "${MYSQLADMIN_BIN}" --socket="${SOCKET_PATH}" -u root ping >/dev/null 2>&1; then
            server_config="$(read_mysql_effective_config "${mode}")" || {
                log_message "ERROR: cannot verify the MySQL server configuration"
                return 40
            }
            read -r prepared connections open_files pool_bytes pool_instances redo_bytes \
                flush_method io_capacity io_capacity_max page_cleaners table_cache \
                innodb_open_files perf_schema have_ssl sql_mode log_bin flush_at_commit \
                native_aio <<< "${server_config}"
            expect_effective_value max_prepared_stmt_count "${prepared}" \
                "${MYSQL_PREPARED_STMT_LIMIT}" || return 40
            if [[ ! "${connections}" =~ ^[0-9]+$ ]] || (( connections < MYSQL_MAX_CONNECTIONS )); then
                log_message "ERROR: MySQL max_connections is ${connections:-unavailable}, expected at least ${MYSQL_MAX_CONNECTIONS} (open_files_limit=${open_files:-unavailable})"
                return 40
            fi
            expect_effective_value innodb_buffer_pool_size "${pool_bytes}" \
                "${MYSQL_BUFFER_POOL_BYTES}" || return 40
            expect_effective_value innodb_buffer_pool_instances "${pool_instances}" \
                "${MYSQL_BUFFER_POOL_INSTANCES}" || return 40
            expect_effective_value innodb_redo_log_capacity "${redo_bytes}" \
                "${MYSQL_REDO_LOG_BYTES}" || return 40
            expect_effective_value innodb_flush_method "${flush_method}" "O_DIRECT" || return 40
            expect_effective_value innodb_io_capacity "${io_capacity}" \
                "${MYSQL_IO_CAPACITY}" || return 40
            expect_effective_value innodb_io_capacity_max "${io_capacity_max}" \
                "${MYSQL_IO_CAPACITY_MAX}" || return 40
            expect_effective_value innodb_page_cleaners "${page_cleaners}" \
                "${MYSQL_PAGE_CLEANERS}" || return 40
            expect_effective_value table_open_cache "${table_cache}" \
                "${MYSQL_TABLE_OPEN_CACHE}" || return 40
            expect_effective_value performance_schema "${perf_schema}" "0" || return 40
            expect_effective_value have_ssl "${have_ssl}" "DISABLED" || return 40
            IFS=',' read -r -a sql_modes <<< "${sql_mode}"
            for expected_mode in STRICT_TRANS_TABLES STRICT_ALL_TABLES NO_ENGINE_SUBSTITUTION NO_AUTO_VALUE_ON_ZERO; do
                if [[ " ${sql_modes[*]} " != *" ${expected_mode} "* ]]; then
                    log_message "ERROR: MySQL sql_mode ${sql_mode:-unavailable} lacks ${expected_mode}"
                    return 40
                fi
            done
            if [[ "${mode}" == prepare ]]; then
                expect_effective_value log_bin "${log_bin}" "0" || return 40
                expect_effective_value innodb_flush_log_at_trx_commit "${flush_at_commit}" "0" || return 40
                expect_effective_value innodb_use_native_aio "${native_aio}" "0" || return 40
            else
                expect_effective_value log_bin "${log_bin}" "1" || return 40
                expect_effective_value innodb_flush_log_at_trx_commit "${flush_at_commit}" "1" || return 40
                expect_effective_value innodb_use_native_aio "${native_aio}" "1" || return 40
            fi
            log_message "mysqld is ready on port ${MYSQL_PORT} (socket ${SOCKET_PATH})"
            log_message "verified MySQL limits: max_connections=${connections}, open_files_limit=${open_files}"
            log_message "verified tuned MySQL configuration: buffer_pool=${pool_bytes} instances=${pool_instances} redo=${redo_bytes} io_capacity=${io_capacity}/${io_capacity_max} page_cleaners=${page_cleaners} table_open_cache=${table_cache} ssl=${have_ssl} performance_schema=${perf_schema}"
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

run_sysbench() {
    local workload="$1" threads="$2" duration="$3" label="$4"
    local workload_script="${SYSBENCH_LUA_DIR}/oltp_${workload}.lua"
    local raw_output="${RESULTS_DIR}/sysbench_raw.log"
    local run_output="${RESULTS_DIR}/sysbench-runs/${label}.log"
    local action=run
    if [[ -z "${SYSBENCH_CPUSET}" ]]; then
        log_message "ERROR: the Sysbench CPU set is not resolved"
        return 50
    fi
    local -a command=(
        taskset -c "${SYSBENCH_CPUSET}"
        "${SYSBENCH_BIN}" --db-driver=mysql
        "--mysql-host=${MYSQL_HOST}" "--mysql-port=${MYSQL_PORT}"
        "--mysql-user=${MYSQL_DB_USER}" "--mysql-password=${MYSQL_PASSWORD}"
        --mysql-db=sbtest --table_size=10000000 --tables=64
        "--threads=${threads}" "--percentile=95" --report-interval=1
    )

    if [[ "${duration}" -gt 0 ]]; then
        command+=("--time=${duration}")
    fi
    if [[ "${label}" == prepare ]]; then
        action=prepare
    fi
    command+=("${workload_script}" "${action}")
    printf '# %s: oltp_%s %s, threads=%s, time=%s, cpus=%s\n' \
        "${label}" "${workload}" "${action}" "${threads}" "${duration}" "${SYSBENCH_CPUSET}" \
        | tee -a "${raw_output}" "${run_output}"
    if ! LUA_PATH="${SYSBENCH_LUA_DIR}/?.lua;;" "${command[@]}" 2>&1 \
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
    for command_name in md5sum tar ldd sed tee curl git make gcc autoreconf automake libtoolize pkg-config python3 sudo taskset; do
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
            taskset) package="util-linux" ;;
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

    for command_name in md5sum tar ldd sed tee curl git make gcc autoreconf automake libtoolize pkg-config python3 sudo taskset; do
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
