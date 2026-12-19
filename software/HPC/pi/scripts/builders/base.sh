#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

check_architecture() {
    local actual expected
    actual="$(normalize_architecture "$(uname -m)")"
    expected="$(normalize_architecture "${EXPECTED_ARCH}")"
    [[ "${actual}" == "${expected}" ]] || {
        log_message "ERROR: expected architecture ${expected}, runner is ${actual}"
        return 20
    }
}

# The host keeps only Docker and the framework; git, gcc and the build itself
# live in the private container.
prepare_pi_build_container() {
    require_pi_docker || return 30
    start_pi_container || return $?
    if ! pi_container_exec_root dnf --setopt=install_weak_deps=False install -y \
        gcc make git tar gzip diffutils findutils coreutils \
        sed gawk grep util-linux file binutils glibc-devel python3 \
        >"${LOG_DIR}/container-packages.log" 2>&1; then
        log_message "ERROR: failed to install the container build packages"
        tail -n 40 -- "${LOG_DIR}/container-packages.log" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    fi
    log_message "container build packages are installed"
}

acquire_upstream_source() {
    local local_repo=""
    if [[ -d "${PI_OFFLINE_DIR}/SuperPI.git" ]]; then
        local_repo="${PI_OFFLINE_DIR}/SuperPI.git"
    elif [[ -d "${PI_OFFLINE_DIR}/SuperPI/.git" ]]; then
        local_repo="${PI_OFFLINE_DIR}/SuperPI"
    fi
    if [[ -e "${PI_SOURCE_DIR}" ]]; then
        log_message "ERROR: refusing to clone into non-empty source directory: ${PI_SOURCE_DIR}"
        return 30
    fi
    if [[ -n "${local_repo}" ]]; then
        log_message "cloning SuperPI from offline mirror: ${local_repo}"
        if ! pi_container_exec git clone --no-checkout "${local_repo}" "${PI_SOURCE_DIR}"; then
            rm -rf -- "${PI_SOURCE_DIR}"
            log_message 'WARNING: offline git mirror clone failed, falling back to upstream GitHub'
        elif ! pi_container_exec git -C "${PI_SOURCE_DIR}" checkout --detach "${SOFTWARE_VERSION}"; then
            rm -rf -- "${PI_SOURCE_DIR}"
            log_message "WARNING: offline git mirror missing commit ${SOFTWARE_VERSION}, falling back to upstream GitHub"
        else
            return 0
        fi
    fi
    log_message "cloning unmodified upstream SuperPI (${SOFTWARE_VERSION}) inside the private container"
    pi_container_exec git clone --no-checkout "${PI_REPO_URL}" "${PI_SOURCE_DIR}" || return 30
    pi_container_exec git -C "${PI_SOURCE_DIR}" checkout --detach "${SOFTWARE_VERSION}" || return 30
}

verify_pi_build() {
    local full_commit
    [[ -x "${PI_BIN}" ]] || {
        log_message "ERROR: pi_css5 was not built: ${PI_BIN}"
        return 30
    }
    full_commit="$(pi_container_exec git -C "${PI_SOURCE_DIR}" rev-parse HEAD)" || return 30
    full_commit="${full_commit,,}"
    [[ "${full_commit}" == "${SOFTWARE_VERSION}"* ]] || {
        log_message "ERROR: checked out commit ${full_commit} does not match ${SOFTWARE_VERSION}"
        return 30
    }
    pi_container_exec git -C "${PI_SOURCE_DIR}" diff --quiet || {
        log_message 'ERROR: upstream SuperPI source tree is dirty'
        return 30
    }
    PI_VERSION_STRING="${full_commit}"
    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf '%s\n' "${full_commit}" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    printf '%s\n' "${full_commit}" > "${RESULTS_DIR}/source-commit.txt"
    log_message "SuperPI ${full_commit} build verified (source ${PI_SOURCE_DIR})"
}

build_pi_base() {
    local started
    initialize_runtime || return $?
    check_architecture || return $?
    prepare_pi_build_container || return $?

    acquire_upstream_source || return $?

    # Upstream build command from the SuperPI README ("build on linux"):
    #   gcc -O -funroll-loops -fomit-frame-pointer pi_fftcs.c fftsg_h.c -lm -o pi_css5
    # The upstream Makefile additionally passes -malign-double, which gcc rejects
    # on aarch64, so the README invocation is the portable upstream form and is
    # used verbatim on both architectures.
    log_message "compiling pi_css5 with the upstream README command (log: logs/build.log)"
    started=$(date +%s)
    if ! pi_container_exec_at "${PI_SOURCE_DIR}" \
        gcc -O -funroll-loops -fomit-frame-pointer pi_fftcs.c fftsg_h.c -lm -o pi_css5 \
        >"${LOG_DIR}/build.log" 2>&1; then
        log_message "ERROR: pi_css5 compilation failed after $(( $(date +%s) - started ))s"
        log_message "---- tail of logs/build.log ----"
        tail -n 40 -- "${LOG_DIR}/build.log" | while IFS= read -r line; do log_message "  ${line}"; done
        log_message "---- end of logs/build.log ----"
        return 30
    fi

    verify_pi_build || return $?
}
