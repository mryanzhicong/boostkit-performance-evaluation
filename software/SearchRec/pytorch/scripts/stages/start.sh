#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_pytorch_runtime() {
    local output
    initialize_runtime || return $?
    check_pt_container || return $?
    pt_container_exec test -x "${PT_PY_BIN}" || {
        log_message "ERROR: venv python is unavailable in the container: ${PT_PY_BIN}"
        return 40
    }
    output="$( pt_container_exec "${PT_PY_BIN}" -c 'import torch; print(torch.__version__); print(torch.get_num_threads())' 2>&1 )" || {
        log_message "ERROR: torch smoke import failed"
        printf '%s\n' "${output}" | while IFS= read -r line; do log_message "  ${line}"; done
        return 40
    }
    printf '%s\n' "${output}" | while IFS= read -r line; do log_message "  ${line}"; done
    printf '%s\n' "${output}" | grep -Eq "^2\.16\.0" || {
        log_message "ERROR: torch smoke run did not report version 2.16.0+cpu"
        return 40
    }
    log_message "pytorch benchmark runtime is ready"
}
