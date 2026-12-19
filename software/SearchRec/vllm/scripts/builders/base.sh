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

prepare_vllm_build_container() {
    require_vl_docker || return 30
    start_vl_container || return $?
    if ! vl_container_exec_root dnf --setopt=install_weak_deps=False install -y \
        python3.11 python3.11-pip python3.11-devel gcc gcc-c++ make \
        tar gzip diffutils findutils coreutils sed gawk grep util-linux file python3 \
        >"${LOG_DIR}/container-packages.log" 2>&1; then
        log_message "ERROR: failed to install the container build packages"
        tail -n 40 -- "${LOG_DIR}/container-packages.log" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    fi
    log_message "container build packages are installed"
}

verify_vllm_build() {
    local version_output
    [[ -x "${VL_PY_BIN}" ]] || {
        log_message "ERROR: venv python is missing: ${VL_PY_BIN}"
        return 30
    }
    version_output="$( vl_container_exec "${VL_PY_BIN}" -c 'import vllm; print(vllm.__version__)' 2>&1 )" || {
        log_message "ERROR: cannot import vllm inside the container"
        printf '%s\n' "${version_output}" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    }
    printf '%s\n' "${version_output}" | grep -Eq "^0\.35\.0" || {
        log_message "ERROR: vllm reports ${version_output}, expected 0.35.0"
        return 30
    }
    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf '%s\n' "${version_output}" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    log_message "vllm ${version_output} installed (${VL_VENV})"
}

build_vllm_base() {
    initialize_runtime || return $?
    check_architecture || return $?
    prepare_vllm_build_container || return $?

    log_message "creating the case virtualenv with python3.11"
    vl_container_exec python3.11 -m venv "${VL_VENV}" || {
        log_message "ERROR: venv creation failed"
        return 30
    }
    log_message "installing vllm ${VL_PIP_PACKAGE} (torch resolved from the CPU index)"
    if ! vl_container_exec "${VL_PY_BIN}" -m pip install --no-input \
        --index-url "${VL_PIP_INDEX}" \
        --extra-index-url "${VL_PIP_EXTRA_INDEX}" \
        "${VL_PIP_PACKAGE}" >"${LOG_DIR}/pip-install.log" 2>&1; then
        log_message "ERROR: pip install failed"
        tail -n 60 -- "${LOG_DIR}/pip-install.log" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    fi

    verify_vllm_build || return $?
}
