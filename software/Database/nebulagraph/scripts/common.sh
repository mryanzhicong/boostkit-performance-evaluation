#!/usr/bin/env bash
set -euo pipefail

CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-3.8.0}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
NEBULA_PACKAGE_DIR="${NEBULA_PACKAGE_DIR:-/home/runner/software/nebulagraph}"
NEBULA_LDBC_DIR="${NEBULA_LDBC_DIR:-/home/runner/software/neo4j}"
NEBULA_DATASET_DIR="${NEBULA_DATASET_DIR:-${NEBULA_LDBC_DIR}/sf10}"
NEBULA_IMAGE_DIR="${NEBULA_IMAGE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
NEBULA_CA_DIR="${NEBULA_CA_DIR:-/home/runner/software/anchors}"
DRIVER_COMMIT=4cd13735f964406ad34f34ccd5bef4d6e6c284d0
IMPLS_COMMIT=663aa8dee51905a8774b432815d67249a8f7dffc

log_message() {
    local line
    printf -v line '[nebulagraph] [%s] %s' "$(TZ=UTC-8 date '+%F %T')" "$*"
    if [[ -n "${RESULTS_DIR:-}" && -d "${RESULTS_DIR}" ]]; then
        printf '%s\n' "${line}" | tee -a "${RESULTS_DIR}/nebulagraph.log"
    else
        printf '%s\n' "${line}"
    fi
}

nebulagraph_error() { log_message "ERROR: $*" >&2; }

nebulagraph_paths() {
    [[ "${SOFTWARE_VERSION}" == 3.8.0 ]] || { nebulagraph_error 'only NebulaGraph 3.8.0 is supported'; return 10; }
    case "${EXPECTED_ARCH}" in x86_64|aarch64) ;; *) nebulagraph_error 'unsupported architecture'; return 10 ;; esac
    case "${PERF_VARIANT}" in base|optimized) ;; *) nebulagraph_error 'invalid variant'; return 10 ;; esac
    [[ "${PERF_RUN_ID:-}" =~ ^[A-Za-z0-9][A-Za-z0-9_.-]*$ && "${PERF_WORK_DIR:-}" == /* && "${RESULTS_DIR:-}" == /* ]] || return 10
    PERF_WORK_DIR="$(realpath -m -- "${PERF_WORK_DIR}")" || return $?
    RESULTS_DIR="$(realpath -m -- "${RESULTS_DIR}")" || return $?
    [[ "${PERF_WORK_DIR}" != / && "${RESULTS_DIR}" != / &&
       "${PERF_WORK_DIR}/" != "${RESULTS_DIR}/"* && "${RESULTS_DIR}/" != "${PERF_WORK_DIR}/"* &&
       "${PERF_WORK_DIR}" != *[[:space:]]* && "${RESULTS_DIR}" != *[[:space:]]* ]] || {
        nebulagraph_error 'work and result paths must be separate and contain no whitespace'; return 10;
    }
    NEBULA_TASK="boostkit-nebulagraph-${EXPECTED_ARCH}-${PERF_RUN_ID}"
    NEBULA_NETWORK="${NEBULA_TASK}-network"
    NEBULA_DB="${NEBULA_TASK}-db"
    NEBULA_DRIVER="${NEBULA_TASK}-driver"
    NEBULA_LIVE="${PERF_WORK_DIR}/db-data"
    NEBULA_BASELINE="${PERF_WORK_DIR}/baseline"
    NEBULA_JDK="${PERF_WORK_DIR}/bisheng-jdk1.8.0_482"
    CONNECTOR="${PERF_WORK_DIR}/impls/nebula"
    PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-${RESULTS_DIR}/actual-version.txt}"
}

nebulagraph_container_id() {
    local role="$1" id info
    [[ -s "${PERF_WORK_DIR}/${role}.cid" ]] || return 40
    id="$(cat "${PERF_WORK_DIR}/${role}.cid")" || return 40
    [[ "${id}" =~ ^[0-9a-f]{64}$ ]] || return 40
    info="$(docker container inspect --format '{{.Name}} {{index .Config.Labels "boostkit.nebulagraph.run-id"}}' "${id}")" || return 40
    [[ "${info}" == "/${NEBULA_TASK}-${role} ${PERF_RUN_ID}" ]] || {
        nebulagraph_error "container ownership mismatch: ${role}"; return 40;
    }
    printf '%s\n' "${id}"
}

nebulagraph_running() {
    NEBULA_DB_ID="$(nebulagraph_container_id db)" && NEBULA_DRIVER_ID="$(nebulagraph_container_id driver)" || return $?
    local id
    for id in "${NEBULA_DB_ID}" "${NEBULA_DRIVER_ID}"; do
        [[ "$(docker container inspect --format '{{.State.Running}}' "${id}")" == true ]] || return 40
    done
}

db_exec() { docker exec "${NEBULA_DB_ID}" "$@"; }
driver_exec() { docker exec "${NEBULA_DRIVER_ID}" "$@"; }

nebulagraph_query() {
    docker exec "${NEBULA_DRIVER_ID}" sh -c '
        password=$(cat "$1") || exit 1
        shift
        exec "$1" -addr nebula-db -port 9669 -u root -p "$password" -e "$2"
    ' nebula "${PERF_WORK_DIR}/private/password" "${PERF_WORK_DIR}/bin/nebula-console" "$1"
}
