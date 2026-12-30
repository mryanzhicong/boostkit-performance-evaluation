#!/usr/bin/env bash
set -euo pipefail

NETTY_CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-4.2.21.Final}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
NETTY_IMAGE_DIR="${NETTY_IMAGE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
NETTY_PACKAGE_DIR="${NETTY_PACKAGE_DIR:-/home/runner/software/netty}"
NETTY_CA_DIR="${NETTY_CA_DIR:-/home/runner/software/anchors}"
NETTY_URL=http://127.0.0.1:8080/benchmark/payload

log_message() {
    local message
    printf -v message '[netty] [%s] %s' "$(TZ=UTC-8 date '+%F %T')" "$*"
    if [[ -n "${NETTY_LOG_FILE:-}" && -d "${RESULTS_DIR}" ]]; then
        printf '%s\n' "${message}" | tee -a "${NETTY_LOG_FILE}"
    else
        printf '%s\n' "${message}"
    fi
}

netty_error() { log_message "ERROR: $*" >&2; }

netty_paths() {
    [[ "${SOFTWARE_VERSION}" == 4.2.21.Final ]] || { netty_error "unsupported version: ${SOFTWARE_VERSION}"; return 10; }
    case "${PERF_VARIANT}" in base|optimized) ;; *) netty_error "invalid variant: ${PERF_VARIANT}"; return 10 ;; esac
    case "${EXPECTED_ARCH}" in x86_64|aarch64) ;; *) netty_error "unsupported architecture: ${EXPECTED_ARCH}"; return 10 ;; esac
    [[ "${PERF_RUN_ID:-}" =~ ^[a-zA-Z0-9][a-zA-Z0-9_.-]*$ ]] || { netty_error 'missing or invalid PERF_RUN_ID'; return 10; }
    [[ "${PERF_WORK_DIR:-}" == /* && "${RESULTS_DIR:-}" == /* ]] || { netty_error 'absolute work and result paths required'; return 10; }
    PERF_WORK_DIR="$(realpath -m -- "${PERF_WORK_DIR}")" || return $?
    RESULTS_DIR="$(realpath -m -- "${RESULTS_DIR}")" || return $?
    [[ "${PERF_WORK_DIR}" != / && "${RESULTS_DIR}" != / &&
        "${PERF_WORK_DIR}/" != "${RESULTS_DIR}/"* && "${RESULTS_DIR}/" != "${PERF_WORK_DIR}/"* ]] || {
        netty_error 'work and result directories must be disjoint'; return 10;
    }
    NETTY_LOG_FILE="${RESULTS_DIR}/netty.log"
    NETTY_CONTAINER="boostkit-netty-${EXPECTED_ARCH}-${PERF_RUN_ID}"
    NETTY_CIDFILE="${PERF_WORK_DIR}/netty.cid"
    PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-${RESULTS_DIR}/actual-version.txt}"
}

netty_check_owner() {
    local info
    [[ -f "${NETTY_CIDFILE}" ]] || { netty_error 'missing task container ID'; return 40; }
    NETTY_CID="$(cat -- "${NETTY_CIDFILE}")" || return 40
    [[ "${NETTY_CID}" =~ ^[a-f0-9]{64}$ ]] || { netty_error 'invalid task container ID'; return 40; }
    info="$(docker container inspect --format '{{.Name}} {{index .Config.Labels "boostkit.netty.run-id"}}' "${NETTY_CID}")" || return 40
    [[ "${info}" == "/${NETTY_CONTAINER} ${PERF_RUN_ID}" ]] || { netty_error 'container ownership mismatch'; return 40; }
}

netty_check_running() {
    netty_check_owner || return $?
    [[ "$(docker container inspect --format '{{.State.Running}}' "${NETTY_CID}")" == true ]] || {
        netty_error 'task container is stopped'; return 40;
    }
}

netty_exec() {
    docker exec "${NETTY_CID}" "$@"
}

netty_probe() {
    local code
    code="$(netty_exec curl --http1.1 --noproxy '*' --silent --fail --max-time 2 -o "${PERF_WORK_DIR}/probe.bin" \
        -w '%{http_version} %{http_code}' "${NETTY_URL}")" || return 1
    [[ "${code}" == "1.1 200" ]] && cmp -s "${PERF_WORK_DIR}/probe.bin" "${PERF_WORK_DIR}/payload.bin"
}
