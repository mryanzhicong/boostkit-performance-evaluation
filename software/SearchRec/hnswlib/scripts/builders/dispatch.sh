#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_hnswlib() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${SCRIPT_DIR}/scripts/builders/base.sh"
            build_hnswlib_base || return $?
            ;;
        optimized)
            source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
            build_hnswlib_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    # The optimized build writes its own provenance-rich build_variant.json; only
    # variants that did not write one get the identity stub (the base build keeps
    # its historical output byte for byte).
    if [[ ! -s "${RESULTS_DIR}/build_variant.json" ]]; then
        printf '{"variant":"%s","parameters":{"variant":"%s"}}\n' \
            "${PERF_VARIANT}" "${PERF_VARIANT}" > "${RESULTS_DIR}/build_variant.json"
    fi
}
