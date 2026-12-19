#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_pytorch_runtime() {
    remove_pt_container || return $?
    log_message "pytorch benchmark has no background service to stop"
}
