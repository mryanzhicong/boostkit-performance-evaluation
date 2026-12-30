#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_fastdfs() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${SCRIPT_DIR}/scripts/builders/base.sh"
            build_fastdfs_base || return $?
            ;;
        optimized)
            source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
            build_fastdfs_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    printf '{"variant":"%s","parameters":{"variant":"%s","sources":{"fastdfs":"%s","libfastcommon":"%s","libserverframe":"%s"},"suite":"upstream benchmarks/scripts/run_all_benchmarks.sh"}}\n' \
        "${PERF_VARIANT}" "${PERF_VARIANT}" "${FASTDFS_TAG}" "${LIBFASTCOMMON_TAG}" "${LIBSERVERFRAME_TAG}" \
        > "${RESULTS_DIR}/build_variant.json"
}
