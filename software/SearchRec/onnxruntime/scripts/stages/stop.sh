#!/usr/bin/env bash
# ==============================================================================
# onnxruntime stop stage -- remove the private container, idempotently.
# ==============================================================================
# The container removal helper refuses to delete a container whose
# `boostkit.onnxruntime.run-id` label does not match this run, so a stale
# container from another run is never destroyed by accident.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_onnxruntime_runtime() {
    configure_runtime_paths || return $?
    if ! command -v docker >/dev/null 2>&1; then
        log_message "docker is unavailable on this host; nothing to stop"
        return 0
    fi
    remove_onnxruntime_container || return 60
    if docker ps --format '{{.Names}}' 2>/dev/null | grep -qx "${ONNXRUNTIME_CONTAINER_NAME}"; then
        log_message "ERROR: managed container is still running: ${ONNXRUNTIME_CONTAINER_NAME}"
        return 60
    fi
    log_message "stop stage finished"
}
