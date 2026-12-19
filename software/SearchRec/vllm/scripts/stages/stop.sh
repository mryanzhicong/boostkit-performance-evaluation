#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_vllm_runtime() {
    remove_vl_container || return $?
    log_message "vllm benchmark has no background service to stop"
}
