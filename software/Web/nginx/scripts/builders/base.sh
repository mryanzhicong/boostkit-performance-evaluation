#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

NGINX_BUILD_DEPENDENCIES=(
    gcc gcc-c++ make perl tar gzip unzip xz
    pcre-devel zlib-devel glibc-devel binutils
    findutils which procps-ng curl coreutils
)

install_build_dependencies() {
    local -a dnf_options=()
    if [[ -n "${PERF_PROXY}" ]]; then
        dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    fi
    log_message "installing nginx/wrk build dependencies inside the private container"
    container_exec_root dnf "${dnf_options[@]}" install -y "${NGINX_BUILD_DEPENDENCIES[@]}" || {
        log_message "ERROR: failed to install build dependencies in the nginx container"
        return 30
    }
    container_exec bash -c '
        set -euo pipefail
        for tool in gcc make perl unzip tar curl sha256sum; do
            command -v "${tool}" >/dev/null || { echo "missing build tool: ${tool}" >&2; exit 1; }
        done
    ' || {
        log_message "ERROR: the nginx container is missing a required build tool"
        return 30
    }
}

fetch_verified_source() {
    local name="$1" url="$2" sha256="$3" target="$4" proxy="$5"
    container_exec env \
        "SOURCE_NAME=${name}" \
        "SOURCE_URL=${url}" \
        "SOURCE_SHA256=${sha256}" \
        "SOURCE_TARGET=${target}" \
        "SOURCE_OFFLINE_DIR=${NGINX_OFFLINE_DIR}" \
        "SOURCE_PROXY=${proxy}" \
        bash -c '
            set -euo pipefail
            mkdir -p "$(dirname "${SOURCE_TARGET}")"
            if [[ -s "${SOURCE_OFFLINE_DIR}/${SOURCE_NAME}" ]]; then
                echo "[build] using local preset ${SOURCE_OFFLINE_DIR}/${SOURCE_NAME}"
                cp "${SOURCE_OFFLINE_DIR}/${SOURCE_NAME}" "${SOURCE_TARGET}"
            else
                download_url="${SOURCE_URL}"
                if [[ -n "${SOURCE_PROXY}" ]]; then
                    download_url="${SOURCE_PROXY%/}/${SOURCE_URL}"
                fi
                echo "[build] downloading ${download_url}"
                curl -fsSL --retry 3 --connect-timeout 30 -o "${SOURCE_TARGET}" "${download_url}"
            fi
            printf "%s  %s\n" "${SOURCE_SHA256}" "${SOURCE_TARGET}" | sha256sum -c -
        ' || {
        log_message "ERROR: failed to fetch or verify ${name}"
        return 30
    }
}

build_nginx_from_source() {
    container_exec env \
        "BUILD_DIR=${NGINX_BUILD_DIR}" \
        "INSTALL_DIR=${NGINX_INSTALL_DIR}" \
        "SOURCE_VERSION=${SOFTWARE_VERSION}" \
        bash -c '
            set -euo pipefail
            cd "${BUILD_DIR}/nginx-${SOURCE_VERSION}"
            ./configure --prefix="${INSTALL_DIR}" > "${BUILD_DIR}/configure.log" 2>&1
            make -j"$(nproc)" > "${BUILD_DIR}/make.log" 2>&1
            make install > "${BUILD_DIR}/make-install.log" 2>&1
            test -x "${INSTALL_DIR}/sbin/nginx"
        ' || {
        log_message "ERROR: nginx source build failed; see ${NGINX_BUILD_DIR}/*.log inside the work dir"
        return 40
    }
    log_message "built nginx ${SOFTWARE_VERSION} from the upstream tarball inside the container"
}

build_wrk_from_source() {
    mkdir -p "$(dirname "${WRK_BIN}")" || return 30
    container_exec env \
        "BUILD_DIR=${NGINX_BUILD_DIR}" \
        "WRK_SOURCE_VERSION=${WRK_VERSION}" \
        "WRK_BIN=${WRK_BIN}" \
        bash -c '
            set -euo pipefail
            cd "${BUILD_DIR}/wrk-${WRK_SOURCE_VERSION}"
            make -j"$(nproc)" > make.log 2>&1
            install -m 0755 wrk "${WRK_BIN}"
            test -x "${WRK_BIN}"
        ' || {
        log_message "ERROR: wrk ${WRK_VERSION} build failed"
        return 40
    }
    log_message "built wrk ${WRK_VERSION} inside the container"
}

verify_build_artifacts() {
    local actual_version wrk_output wrk_banner
    actual_version="$(container_exec "${NGINX_BIN}" -v 2>&1 || true)"
    if [[ "${actual_version}" != *"nginx/${SOFTWARE_VERSION}"* ]]; then
        log_message "ERROR: built nginx version does not match ${SOFTWARE_VERSION}: ${actual_version:-unknown}"
        return 40
    fi
    # wrk prints its banner and then the usage text when no URL is given, so the
    # exit code is not usable as a check; the banner proves the binary runs.
    wrk_output="$(container_exec "${WRK_BIN}" -v 2>&1 || true)"
    wrk_banner="${wrk_output%%$'\n'*}"
    if [[ "${wrk_banner}" != wrk* ]]; then
        log_message "ERROR: built wrk binary cannot be executed: ${wrk_output:-no output}"
        return 40
    fi
    printf '%s\n' "${SOFTWARE_VERSION}" > "${PERF_ACTUAL_VERSION_FILE}" || return 40
    log_message "verified nginx build: ${actual_version}"
    log_message "verified wrk build: ${wrk_banner}"
}

build_nginx_base() {
    initialize_runtime || return $?
    [[ ! -e "${NGINX_BUILD_DIR}" && ! -e "${NGINX_INSTALL_DIR}" ]] || {
        log_message "ERROR: nginx build paths are not clean under ${PERF_WORK_DIR}"
        return 20
    }
    require_nginx_container || return $?
    install_build_dependencies || return $?

    fetch_verified_source \
        "nginx-${SOFTWARE_VERSION}.tar.gz" \
        "${NGINX_SOURCE_URL}" \
        "${NGINX_SOURCE_SHA256}" \
        "${NGINX_BUILD_DIR}/nginx-${SOFTWARE_VERSION}.tar.gz" \
        "" || return $?

    fetch_verified_source \
        "wrk-${WRK_VERSION}.tar.gz" \
        "${WRK_SOURCE_URL}" \
        "${WRK_SOURCE_SHA256}" \
        "${NGINX_BUILD_DIR}/wrk-${WRK_VERSION}.tar.gz" \
        "${PERF_GITHUB_DOWNLOAD_PROXY}" || return $?

    container_exec env "BUILD_DIR=${NGINX_BUILD_DIR}" "SOURCE_VERSION=${SOFTWARE_VERSION}" \
        "WRK_SOURCE_VERSION=${WRK_VERSION}" bash -c '
        set -euo pipefail
        tar -xzf "${BUILD_DIR}/nginx-${SOURCE_VERSION}.tar.gz" -C "${BUILD_DIR}"
        tar -xzf "${BUILD_DIR}/wrk-${WRK_SOURCE_VERSION}.tar.gz" -C "${BUILD_DIR}"
    ' || {
        log_message "ERROR: failed to extract the nginx or wrk source archive"
        return 30
    }

    build_nginx_from_source || return $?
    build_wrk_from_source || return $?
    verify_build_artifacts || return $?
    log_message "nginx ${SOFTWARE_VERSION} base build finished in ${NGINX_CONTAINER_NAME}"
}
