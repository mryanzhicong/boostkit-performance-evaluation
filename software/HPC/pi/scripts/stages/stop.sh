#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_pi_runtime() {
    remove_pi_container || return $?
    log_message "SuperPI benchmark has no background service to stop"
}
