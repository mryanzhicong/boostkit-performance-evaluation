#!/usr/bin/env bash
set -euo pipefail

CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-4.4.24}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
NEO4J_PACKAGE_DIR="${NEO4J_PACKAGE_DIR:-/home/runner/software/neo4j}"
NEO4J_DATASET_DIR="${NEO4J_DATASET_DIR:-${NEO4J_PACKAGE_DIR}/sf10}"
NEO4J_IMAGE_DIR="${NEO4J_IMAGE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
NEO4J_CA_DIR="${NEO4J_CA_DIR:-/home/runner/software/anchors}"
DRIVER_COMMIT=4cd13735f964406ad34f34ccd5bef4d6e6c284d0
IMPLS_COMMIT=faee974fd8f2648abafb3e471fd8be779ca947d5

log_message() {
    local line
    printf -v line '[neo4j] [%s] %s' "$(TZ=UTC-8 date '+%F %T')" "$*"
    if [[ -n "${RESULTS_DIR:-}" && -d "${RESULTS_DIR}" ]]; then
        printf '%s\n' "${line}" | tee -a "${RESULTS_DIR}/neo4j.log"
    else
        printf '%s\n' "${line}"
    fi
}

neo4j_error() { log_message "ERROR: $*" >&2; }

neo4j_paths() {
    [[ "${SOFTWARE_VERSION}" == 4.4.24 ]] || { neo4j_error 'only Neo4j 4.4.24 is supported'; return 10; }
    case "${EXPECTED_ARCH}" in x86_64|aarch64) ;; *) neo4j_error 'unsupported architecture'; return 10 ;; esac
    case "${PERF_VARIANT}" in base|optimized) ;; *) neo4j_error 'invalid variant'; return 10 ;; esac
    [[ "${PERF_RUN_ID:-}" =~ ^[A-Za-z0-9][A-Za-z0-9_.-]*$ && "${PERF_WORK_DIR:-}" == /* && "${RESULTS_DIR:-}" == /* ]] || return 10
    PERF_WORK_DIR="$(realpath -m -- "${PERF_WORK_DIR}")" || return $?
    RESULTS_DIR="$(realpath -m -- "${RESULTS_DIR}")" || return $?
    [[ "${PERF_WORK_DIR}" != / && "${RESULTS_DIR}" != / &&
       "${PERF_WORK_DIR}/" != "${RESULTS_DIR}/"* && "${RESULTS_DIR}/" != "${PERF_WORK_DIR}/"* &&
       "${PERF_WORK_DIR}" != *[[:space:]]* && "${RESULTS_DIR}" != *[[:space:]]* ]] || {
        neo4j_error 'work and result paths must be separate and contain no whitespace'; return 10;
    }
    NEO4J_TASK="boostkit-neo4j-${EXPECTED_ARCH}-${PERF_RUN_ID}"
    NEO4J_NETWORK="${NEO4J_TASK}-network"
    NEO4J_DB="${NEO4J_TASK}-db"
    NEO4J_DRIVER="${NEO4J_TASK}-driver"
    NEO4J_LIVE="${PERF_WORK_DIR}/db-data"
    NEO4J_BASELINE="${PERF_WORK_DIR}/baseline"
    NEO4J_CONF="${PERF_WORK_DIR}/conf"
    NEO4J_JDK="${PERF_WORK_DIR}/bisheng-jdk1.8.0_482"
    CYPHER="${PERF_WORK_DIR}/impls/cypher"
    PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-${RESULTS_DIR}/actual-version.txt}"
}

neo4j_container_id() {
    local role="$1" id info
    [[ -s "${PERF_WORK_DIR}/${role}.cid" ]] || return 40
    id="$(cat "${PERF_WORK_DIR}/${role}.cid")" || return 40
    [[ "${id}" =~ ^[0-9a-f]{64}$ ]] || return 40
    info="$(docker container inspect --format '{{.Name}} {{index .Config.Labels "boostkit.neo4j.run-id"}}' "${id}")" || return 40
    [[ "${info}" == "/${NEO4J_TASK}-${role} ${PERF_RUN_ID}" ]] || {
        neo4j_error "container ownership mismatch: ${role}"; return 40;
    }
    printf '%s\n' "${id}"
}

neo4j_running() {
    NEO4J_DB_ID="$(neo4j_container_id db)" && NEO4J_DRIVER_ID="$(neo4j_container_id driver)" || return $?
    local id
    for id in "${NEO4J_DB_ID}" "${NEO4J_DRIVER_ID}"; do
        [[ "$(docker container inspect --format '{{.State.Running}}' "${id}")" == true ]] || return 40
    done
}

db_exec() { docker exec "${NEO4J_DB_ID}" "$@"; }
driver_exec() { docker exec "${NEO4J_DRIVER_ID}" "$@"; }

neo4j_cypher() {
    docker exec -i "${NEO4J_DB_ID}" sh -c '
        NEO4J_PASSWORD=$(cat "$1") || exit 1
        export NEO4J_PASSWORD
        shift
        exec cypher-shell -a bolt://127.0.0.1:39687 -u neo4j --format plain "$@"
    ' neo4j "${PERF_WORK_DIR}/private/password" "$@"
}
