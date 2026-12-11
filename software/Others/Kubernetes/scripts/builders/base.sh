#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_unixbench_base() {
    local archive local_archive actual_version
    initialize_runtime || return $?
    [[ "${SOFTWARE_VERSION}" == 6.0.1 ]] || { log 'ERROR: only UnixBench 6.0.1 is supported'; return 10; }
    [[ "$(normalize_arch "$(uname -m)")" == "$(normalize_arch "${EXPECTED_ARCH}")" ]] || {
        log 'ERROR: runner architecture differs from requested architecture'; return 20;
    }
    start_unixbench_pod || return $?
    verify_unixbench_pod_os || return $?
    install_unixbench_pod_packages || return $?
    capture_unixbench_pod_environment || return $?
    archive="${PERF_WORK_DIR}/v6.0.1.tar.gz"
    local_archive="${UNIXBENCH_ARCHIVE_DIR}/v6.0.1.tar.gz"
    if [[ -f "${local_archive}" ]]; then
        log "using local archive ${local_archive}"
        cp -- "${local_archive}" "${archive}" || return 30
    else
        log "downloading official archive ${UNIXBENCH_ARCHIVE_URL}"
        local archive_proxy_url="https://gh-proxy.test.osinfra.cn/${UNIXBENCH_ARCHIVE_URL}"
        if ! with_network_proxy curl -fL --retry 1 --connect-timeout 30 --max-time 300 \
            -o "${archive}.part" "${UNIXBENCH_ARCHIVE_URL}"; then
            rm -f -- "${archive}.part"
            with_network_proxy curl -fL --retry 2 --connect-timeout 30 --max-time 600 \
                -o "${archive}.part" "${archive_proxy_url}" || return 30
        fi
        mv -- "${archive}.part" "${archive}" || return 30
    fi
    printf '%s  %s\n' "${UNIXBENCH_ARCHIVE_SHA256}" "${archive}" | sha256sum -c - || {
        log 'ERROR: official archive checksum mismatch'; return 30;
    }
    tar -tzf "${archive}" | python3 "${SCRIPT_DIR}/scripts/results/verify_archive.py" || return 30
    pod_exec tar -xzf "${archive}" -C "${PERF_WORK_DIR}" || return 40
    pod_exec test -f "${CONTAINER_RUN_DIR}/Run" || {
        log 'ERROR: UnixBench/Run is missing inside the reference pod'; return 40;
    }
    actual_version="$(sed -n 's/^my \$version = "\([^"]*\)";.*/\1/p' "${CONTAINER_RUN_DIR}/Run")"
    [[ "${actual_version}" == "${SOFTWARE_VERSION}" ]] || {
        log "ERROR: requested ${SOFTWARE_VERSION}, source reports ${actual_version}"; return 40;
    }
    log 'building upstream UnixBench inside the reference pod without source patches'
    pod_exec timeout 900 make -C "${CONTAINER_RUN_DIR}" -j "${UNIXBENCH_VCPUS}" || return 40
    pod_exec test -x "${CONTAINER_RUN_DIR}/pgms/dhry2reg" || {
        log 'ERROR: UnixBench build is incomplete'; return 40;
    }
    printf '%s\n' "${actual_version}" > "${PERF_ACTUAL_VERSION_FILE}"
    container_chown_host_paths
}
