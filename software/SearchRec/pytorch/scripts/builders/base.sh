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

prepare_pytorch_build_container() {
    require_pt_docker || return 30
    start_pt_container || return $?
    if ! pt_container_exec_root dnf --setopt=install_weak_deps=False install -y \
        python3.11 python3.11-pip python3.11-devel tar gzip diffutils findutils coreutils \
        sed gawk grep util-linux file python3 \
        >"${LOG_DIR}/container-packages.log" 2>&1; then
        log_message "ERROR: failed to install the container build packages"
        tail -n 40 -- "${LOG_DIR}/container-packages.log" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    fi
    log_message "container build packages are installed"
}

verify_pytorch_build() {
    local version_output
    [[ -x "${PT_PY_BIN}" ]] || {
        log_message "ERROR: venv python is missing: ${PT_PY_BIN}"
        return 30
    }
    version_output="$( pt_container_exec "${PT_PY_BIN}" -c 'import torch; print(torch.__version__)' 2>&1 )" || {
        log_message "ERROR: cannot import torch inside the container"
        printf '%s\n' "${version_output}" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    }
    printf '%s\n' "${version_output}" | grep -Eq "^2\.16\.0" || {
        log_message "ERROR: torch reports ${version_output}, expected 2.16.0+cpu"
        return 30
    }
    log_message "torch ${version_output} installed (${PT_VENV})"
    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf '%s\n' "${version_output}" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
}

build_pytorch_base() {
    initialize_runtime || return $?
    check_architecture || return $?
    prepare_pytorch_build_container || return $?

    local wheel_path="${PERF_WORK_DIR}/${PT_WHEEL_NAME}"
    log_message "obtaining the pinned CPU wheel"
    if [[ -d "${PT_WHEEL_DIR}" && -f "${PT_WHEEL_DIR}/${PT_WHEEL_NAME}" ]]; then
        cp -f -- "${PT_WHEEL_DIR}/${PT_WHEEL_NAME}" "${wheel_path}"
    else
        pt_with_proxy curl -fSL --retry 3 --retry-delay 3 --connect-timeout 30 \
            --max-time 1800 -o "${wheel_path}.part" "${PT_WHEEL_URL}" || {
            log_message "ERROR: cannot download ${PT_WHEEL_NAME}"
            return 30
        }
        mv -f -- "${wheel_path}.part" "${wheel_path}"
    fi
    log_message "verifying wheel SHA-256"
    pt_container_exec sha256sum -- "${wheel_path}" | grep -Eq "^[0-9a-f]{64}" || {
        log_message "ERROR: cannot hash the wheel"
        return 30
    }
    if ! pt_container_exec bash -c "printf '%s  %s\n' \"${PT_WHEEL_SHA256}\" \"${wheel_path}\" | sha256sum -c -"; then
        log_message "ERROR: wheel SHA-256 mismatch"
        return 30
    fi

    log_message "creating the case virtualenv with python${PT_PY_VERSION}"
    pt_container_exec python${PT_PY_VERSION} -m venv "${PT_VENV}" || {
        log_message "ERROR: venv creation failed"
        return 30
    }
    log_message "installing the pinned CPU wheel into the venv"
    if ! pt_container_exec "${PT_PY_BIN}" -m pip install --no-input --no-cache-dir \
        "file://${wheel_path}" >"${LOG_DIR}/pip-install.log" 2>&1; then
        log_message "ERROR: pip install failed"
        tail -n 40 -- "${LOG_DIR}/pip-install.log" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    fi

    verify_pytorch_build || return $?
}
