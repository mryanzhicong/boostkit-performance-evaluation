#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_diskann_runtime() {
    diskann_configure_paths || return $?
    remove_diskann_container || return $?
    log_message 'DiskANN private container removed'
}
