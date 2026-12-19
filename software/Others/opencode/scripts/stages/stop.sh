#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_opencode_runtime() {
    remove_oc_container || return $?
    log_message "opencode benchmark has no background service to stop"
}
