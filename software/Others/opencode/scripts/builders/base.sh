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

prepare_opencode_build_container() {
    require_oc_docker || return 30
    start_oc_container || return $?
    if ! oc_container_exec_root dnf --setopt=install_weak_deps=False install -y \
        nodejs npm tar gzip diffutils findutils coreutils \
        sed gawk grep util-linux file binutils python3 \
        >"${LOG_DIR}/container-packages.log" 2>&1; then
        log_message "ERROR: failed to install the container build packages"
        tail -n 40 -- "${LOG_DIR}/container-packages.log" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    fi
    log_message "container build packages are installed"
}

verify_opencode_build() {
    local version_output
    [[ -x "${OC_BIN}" ]] || {
        log_message "ERROR: opencode binary is missing: ${OC_BIN}"
        return 30
    }
    version_output="$( oc_container_exec "${OC_BIN}" --version 2>&1 )" || {
        log_message "ERROR: opencode --version failed in the container"
        printf '%s\n' "${version_output}" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    }
    printf '%s\n' "${version_output}" | grep -Eq "${SOFTWARE_VERSION}" || {
        log_message "ERROR: opencode --version (${version_output}) does not report ${SOFTWARE_VERSION}"
        return 30
    }
    OC_VERSION_STRING="${SOFTWARE_VERSION}"
    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf '%s\n' "${SOFTWARE_VERSION}" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    log_message "opencode ${SOFTWARE_VERSION} install verified (${OC_BIN})"
}

build_opencode_base() {
    local started npm_log
    initialize_runtime || return $?
    check_architecture || return $?
    prepare_opencode_build_container || return $?

    log_message "installing ${OC_NPM_PACKAGE}@${SOFTWARE_VERSION} with npm into ${OC_PREFIX}"
    started=$(date +%s)
    npm_log="${LOG_DIR}/npm-install.log"
    if ! oc_container_exec env NPM_CONFIG_REGISTRY="${OC_NPM_REGISTRY}" \
        npm install --global --prefix "${OC_PREFIX}" --no-audit --no-fund \
        "${OC_NPM_PACKAGE}@${SOFTWARE_VERSION}" >"${npm_log}" 2>&1; then
        log_message "ERROR: npm install failed after $(( $(date +%s) - started ))s"
        log_message "---- tail of logs/npm-install.log ----"
        tail -n 40 -- "${npm_log}" | while IFS= read -r line; do log_message "  ${line}"; done
        log_message "---- end of logs/npm-install.log ----"
        return 30
    fi

    verify_opencode_build || return $?
}
