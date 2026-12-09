#!/usr/bin/env bash
set -euo pipefail

TOMCAT_CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-11.0.29}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
TOMCAT_IMAGE_DIR="${TOMCAT_IMAGE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
TOMCAT_PACKAGE_DIR="${TOMCAT_PACKAGE_DIR:-/home/runner/software/tomcat}"
TOMCAT_CA_DIR="${TOMCAT_CA_DIR:-/home/runner/software/anchors}"
TOMCAT_PACKAGE_SHA512=be277ce58876a584653f980fd695c82e6708029f05fc7ad9fcfbdcede3836ae6ffa4f858eac26de6ff938f130f31158be8a54b5f546393ea1ad5da0cd202873c
TOMCAT_URL=http://127.0.0.1:8080/benchmark/payload

log_message() {
    local message
    printf -v message '[tomcat] [%s] %s' "$(TZ=UTC-8 date '+%F %T')" "$*"
    if [[ -n "${TOMCAT_LOG_FILE:-}" && -d "${RESULTS_DIR}" ]]; then
        printf '%s\n' "${message}" | tee -a "${TOMCAT_LOG_FILE}"
    else
        printf '%s\n' "${message}"
    fi
}

tomcat_error() { log_message "ERROR: $*" >&2; }

tomcat_paths() {
    [[ "${SOFTWARE_VERSION}" == 11.0.29 ]] || { tomcat_error "unsupported version: ${SOFTWARE_VERSION}"; return 10; }
    case "${PERF_VARIANT}" in base|optimized) ;; *) tomcat_error "invalid variant: ${PERF_VARIANT}"; return 10 ;; esac
    case "${EXPECTED_ARCH}" in x86_64|aarch64) ;; *) tomcat_error "unsupported architecture: ${EXPECTED_ARCH}"; return 10 ;; esac
    [[ "${PERF_RUN_ID:-}" =~ ^[a-zA-Z0-9][a-zA-Z0-9_.-]*$ ]] || { tomcat_error 'missing or invalid PERF_RUN_ID'; return 10; }
    [[ "${PERF_WORK_DIR:-}" == /* && "${RESULTS_DIR:-}" == /* ]] || { tomcat_error 'absolute work and result paths required'; return 10; }
    PERF_WORK_DIR="$(realpath -m -- "${PERF_WORK_DIR}")" || return $?
    RESULTS_DIR="$(realpath -m -- "${RESULTS_DIR}")" || return $?
    [[ "${PERF_WORK_DIR}" != / && "${RESULTS_DIR}" != / &&
        "${PERF_WORK_DIR}/" != "${RESULTS_DIR}/"* && "${RESULTS_DIR}/" != "${PERF_WORK_DIR}/"* ]] || {
        tomcat_error 'work and result directories must be disjoint'; return 10;
    }
    TOMCAT_LOG_FILE="${RESULTS_DIR}/tomcat.log"
    TOMCAT_HOME="${PERF_WORK_DIR}/apache-tomcat-${SOFTWARE_VERSION}"
    TOMCAT_CONTAINER="boostkit-tomcat-${EXPECTED_ARCH}-${PERF_RUN_ID}"
    TOMCAT_CIDFILE="${PERF_WORK_DIR}/tomcat.cid"
    PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-${RESULTS_DIR}/actual-version.txt}"
}

tomcat_check_owner() {
    local info
    [[ -f "${TOMCAT_CIDFILE}" ]] || { tomcat_error 'missing task container ID'; return 40; }
    TOMCAT_CID="$(cat -- "${TOMCAT_CIDFILE}")" || return 40
    [[ "${TOMCAT_CID}" =~ ^[a-f0-9]{64}$ ]] || { tomcat_error 'invalid task container ID'; return 40; }
    info="$(docker container inspect --format '{{.Name}} {{index .Config.Labels "boostkit.tomcat.run-id"}}' "${TOMCAT_CID}")" || return 40
    [[ "${info}" == "/${TOMCAT_CONTAINER} ${PERF_RUN_ID}" ]] || { tomcat_error 'container ownership mismatch'; return 40; }
}

tomcat_check_running() {
    tomcat_check_owner || return $?
    [[ "$(docker container inspect --format '{{.State.Running}}' "${TOMCAT_CID}")" == true ]] || {
        tomcat_error 'task container is stopped'; return 40;
    }
}

tomcat_exec() {
    docker exec "${TOMCAT_CID}" "$@"
}

tomcat_probe() {
    local code
    code="$(tomcat_exec curl --noproxy '*' --silent --fail --max-time 2 -o "${PERF_WORK_DIR}/probe.bin" \
        -w '%{http_code}' "${TOMCAT_URL}")" || return 1
    [[ "${code}" == 200 ]] && cmp -s "${PERF_WORK_DIR}/probe.bin" "${PERF_WORK_DIR}/payload.bin"
}
