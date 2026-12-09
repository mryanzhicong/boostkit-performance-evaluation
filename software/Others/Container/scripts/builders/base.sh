#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_unixbench_base() {
    local archive local_archive actual_version
    initialize_runtime || return $?
    [[ "${SOFTWARE_VERSION}" == 6.0.1 ]] || { log 'ERROR: only UnixBench 6.0.1 is supported'; return 10; }
    [[ "$(normalize_arch "$(uname -m)")" == "$(normalize_arch "${EXPECTED_ARCH}")" ]] || {
        log 'ERROR: runner architecture differs from requested architecture'; return 20;
    }
    start_unixbench_container || return $?
    verify_unixbench_container_os || return $?
    install_unixbench_container_packages || return $?
    capture_unixbench_container_environment || return $?
    archive="${PERF_WORK_DIR}/v6.0.1.tar.gz"
    local_archive="${UNIXBENCH_ARCHIVE_DIR}/v6.0.1.tar.gz"
    if [[ -f "${local_archive}" ]]; then
        log "using local archive ${local_archive}"
        cp -- "${local_archive}" "${archive}" || return 30
    else
        log "downloading official archive ${UNIXBENCH_ARCHIVE_URL}"
        with_network_proxy curl -fL --retry 3 --connect-timeout 30 -o "${archive}.part" "${UNIXBENCH_ARCHIVE_URL}" || return 30
        mv -- "${archive}.part" "${archive}" || return 30
    fi
    printf '%s  %s\n' "${UNIXBENCH_ARCHIVE_SHA256}" "${archive}" | sha256sum -c - || {
        log 'ERROR: official archive checksum mismatch'; return 30;
    }
    tar -tzf "${archive}" | python3 "${SCRIPT_DIR}/scripts/results/verify_archive.py" || return 30
    container_exec tar -xzf "${archive}" -C "${PERF_WORK_DIR}" || return 40
    container_exec test -f "${CONTAINER_RUN_DIR}/Run" || { log 'ERROR: UnixBench/Run is missing inside the reference container'; return 40; }
    actual_version="$(sed -n 's/^my \$version = "\([^"]*\)";.*/\1/p' "${CONTAINER_RUN_DIR}/Run")"
    [[ "${actual_version}" == "${SOFTWARE_VERSION}" ]] || {
        log "ERROR: requested ${SOFTWARE_VERSION}, source reports ${actual_version}"; return 40;
    }
    log 'building upstream UnixBench inside the reference container without source patches'
    container_exec make -C "${CONTAINER_RUN_DIR}" -j "${UNIXBENCH_VCPUS}" || return 40
    container_exec test -x "${CONTAINER_RUN_DIR}/pgms/dhry2reg" || {
        log 'ERROR: UnixBench build is incomplete'; return 40;
    }
    printf '%s\n' "${actual_version}" > "${PERF_ACTUAL_VERSION_FILE}"
    container_chown_host_paths
}
