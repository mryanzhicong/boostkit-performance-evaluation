#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_unixbench_runtime() {
    initialize_runtime || return $?
    check_unixbench_pod || return $?
    pod_exec test -x "${CONTAINER_RUN_DIR}/pgms/dhry2reg" || {
        log 'ERROR: built UnixBench runtime is unavailable in the reference pod'; return 40;
    }
    pod_exec perl -MTime::HiRes -e 1 || {
        log 'ERROR: Time::HiRes is not available inside the reference pod'; return 40;
    }
    log 'UnixBench runtime is ready inside the reference pod'
}
