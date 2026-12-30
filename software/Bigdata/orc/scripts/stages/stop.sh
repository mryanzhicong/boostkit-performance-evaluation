#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_orc_runtime() {
    remove_or_container || return $?
    log_message "orc benchmark has no background service to stop"
}
