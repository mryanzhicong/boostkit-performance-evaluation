#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

HIVE_DEPENDENCIES=(
    python3
    mariadb-server
    mariadb
    procps-ng
    util-linux
    coreutils
    findutils
    tar
    gzip
    unzip
    xz
    which
    hostname
    shadow
    iproute
    make
    gcc
    libaio
    openssl-libs
    zlib
)

install_container_dependencies() {
    local -a dnf_options=()
    [[ -n "${PERF_PROXY}" ]] && dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    log_message "installing Hive stack dependencies inside ${HIVE_CONTAINER_NAME}"
    docker exec "${HIVE_CONTAINER_NAME}" dnf "${dnf_options[@]}" install -y "${HIVE_DEPENDENCIES[@]}" || {
        log_error "failed to install dependencies inside the Hive container"
        return 30
    }
}

build_hive_base() {
    initialize_runtime || return $?
    [[ "$(normalize_architecture "$(uname -m)")" == "${EXPECTED_ARCH}" ]] || {
        log_error "EXPECTED_ARCH (${EXPECTED_ARCH}) differs from host architecture ($(uname -m))"
        return 20
    }
    [[ ! -e "${PERF_WORK_DIR}/packages" && ! -e "${PERF_WORK_DIR}/runtime" ]] || {
        log_error "Hive build paths are not clean under ${PERF_WORK_DIR}"
        return 20
    }
    require_docker || return $?
    python3 "${CASE_DIR}/scripts/assets.py" preflight || return 30
    python3 "${CASE_DIR}/scripts/assets.py" download || return 30
    create_hive_container || return $?
    install_container_dependencies || return $?
    run_in_container install || return 30
    log_message "Hive ${SOFTWARE_VERSION} base build finished in ${HIVE_CONTAINER_NAME}"
}
