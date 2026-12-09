#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_postgresql_base() {
    local archive actual_version ver_out ldd_out status=0
    local -a dnf_options=()

    initialize_runtime || return $?
    if [[ "$(normalize_architecture "$(uname -m)")" != "${EXPECTED_ARCH}" ]]; then
        log_message "ERROR: expected architecture ${EXPECTED_ARCH}, runner is $(normalize_architecture "$(uname -m)")"
        return 20
    fi
    if [[ -e "${PG_BASE_DIR}/bin/postgres" ]]; then
        log_message "ERROR: build output is not clean under ${PERF_WORK_DIR}"
        return 20
    fi

    require_postgresql_container || return $?
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    log_message 'installing PostgreSQL 18.7 build and runtime dependencies inside the private 8U32G container'
    container_exec_root dnf "${dnf_options[@]}" install -y \
        gcc make bison flex tar bzip2 xz findutils which perl curl diffutils \
        glibc-langpack-en glibc-devel kernel-headers || {
        log_message 'ERROR: container PostgreSQL build dependencies installation failed'
        return 30
    }
    container_exec sh -c 'gcc --version && make --version && tar --version && bzip2 --version' \
        > "${RESULTS_DIR}/toolchain-versions.txt" 2>&1 || {
        log_message 'ERROR: required PostgreSQL build toolchain commands are unavailable inside container'
        return 30
    }

    acquire_postgresql_source_archive || return $?
    archive="${PERF_WORK_DIR}/${PG_SOURCE_ARCHIVE}"
    printf 'archive=%s\nsha256=%s\n' "${PG_SOURCE_ARCHIVE}" "${PG_SOURCE_SHA256}" \
        > "${RESULTS_DIR}/source-checksum.txt"
    [[ ! -e "${PG_SOURCE_DIR}" ]] || {
        log_message "ERROR: refusing to extract into existing source directory: ${PG_SOURCE_DIR}"
        return 30
    }
    log_message "extracting ${PG_SOURCE_ARCHIVE} inside the private container"
    container_exec mkdir -p "${PG_SOURCE_DIR}" || return 30
    container_exec tar -xjf "${archive}" -C "${PG_SOURCE_DIR}" --strip-components=1 || return 30
    [[ -f "${PG_SOURCE_DIR}/configure" ]] || {
        log_message "ERROR: extracted PostgreSQL source tree is missing configure: ${PG_SOURCE_DIR}"
        return 30
    }

    log_message 'configuring PostgreSQL 18.7 inside the private container'
    # The measurement needs neither TLS nor readline/zlib/ICU/LLVM support, and
    # keeping those optional dependencies out of the container avoids pulling
    # development packages that are irrelevant to the OLTP workload.
    set +e
    container_exec sh -c 'cd "$1" && ./configure --prefix="$2" \
        --without-readline --without-zlib --without-icu --without-llvm \
        --without-lz4 --without-zstd --without-openssl --without-gssapi \
        --without-ldap --without-pam --without-systemd --without-selinux' \
        sh "${PG_SOURCE_DIR}" "${PG_BASE_DIR}" 2>&1 | tee "${RESULTS_DIR}/configure.log"
    status="${PIPESTATUS[0]}"
    set -e
    [[ "${status}" -eq 0 ]] || { log_message "ERROR: PostgreSQL configure failed (rc=${status})"; return 40; }

    log_message 'building and installing PostgreSQL 18.7 inside the private container'
    set +e
    container_exec sh -c 'cd "$1" && make -j 8' sh "${PG_SOURCE_DIR}" \
        2>&1 | tee -a "${RESULTS_DIR}/make-build.log"
    status="${PIPESTATUS[0]}"
    set -e
    [[ "${status}" -eq 0 ]] || { log_message "ERROR: PostgreSQL make failed (rc=${status})"; return 40; }
    set +e
    container_exec sh -c 'cd "$1" && make install' sh "${PG_SOURCE_DIR}" \
        2>&1 | tee -a "${RESULTS_DIR}/make-build.log"
    status="${PIPESTATUS[0]}"
    set -e
    [[ "${status}" -eq 0 ]] || { log_message "ERROR: PostgreSQL make install failed (rc=${status})"; return 40; }

    for bin in "${POSTGRES_BIN}" "${PG_CTL_BIN}" "${INITDB_BIN}" "${PSQL_BIN}" "${PG_ISREADY_BIN}" "${PGBENCH_CONTAINER_BIN}"; do
        [[ -x "${bin}" ]] || {
            log_message "ERROR: installed PostgreSQL executable is missing: ${bin}"
            return 40
        }
    done
    ldd_out="$(container_exec ldd "${POSTGRES_BIN}")" || {
        log_message 'ERROR: ldd failed on postgres inside the container'
        return 40
    }
    if grep -q 'not found' <<< "${ldd_out}"; then
        log_message "ERROR: missing shared libraries for postgres: ${ldd_out}"
        return 40
    fi

    ver_out="$(container_exec "${POSTGRES_BIN}" --version 2>&1)" || {
        log_message 'ERROR: postgres --version failed inside the container'
        return 40
    }
    printf '%s\n' "${ver_out}" > "${RESULTS_DIR}/binary-version.txt"
    actual_version="$(printf '%s\n' "${ver_out}" | sed -nE 's/^postgres \(PostgreSQL\) ([0-9]+\.[0-9]+).*/\1/p' | head -n 1)"
    if [[ "${actual_version}" != "${SOFTWARE_VERSION}" ]]; then
        log_message "ERROR: built postgres reported '${actual_version}', expected '${SOFTWARE_VERSION}'"
        return 40
    fi
    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf '%s\n' "${actual_version}" > "${PERF_ACTUAL_VERSION_FILE}"
    log_message "PostgreSQL ${actual_version} built and verified inside container ${PG_CONTAINER_NAME}"
}
