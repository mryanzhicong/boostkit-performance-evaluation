#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_diskann_runtime() {
    diskann_configure_paths || return $?
    check_diskann_container || return $?
    local file
    for file in \
        "${DISKANN_BUILD_DIR}/apps/build_disk_index" \
        "${DISKANN_BUILD_DIR}/apps/search_disk_index" \
        "${DISKANN_DATA_DIR}/sift_learn.fbin" \
        "${DISKANN_DATA_DIR}/sift_query.fbin" \
        "${DISKANN_DATA_DIR}/sift_query_learn_gt100"; do
        diskann_container_exec test -s "${file}" || {
            log_message "ERROR: required build artifact is missing: ${file}"
            return 40
        }
    done
    diskann_container_exec test -s "${DISKANN_INDEX_DIR}/sift_R64_L100_disk.index" || {
        log_message 'ERROR: disk index is missing; run the build stage first'
        return 40
    }
    diskann_container_exec sync || true
    log_message 'DiskANN build artifacts and SIFT1M disk index are ready'
}
