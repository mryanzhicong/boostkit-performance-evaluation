#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_gcc() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${SCRIPT_DIR}/scripts/builders/base.sh"
            build_gcc_base || return $?
            ;;
        optimized)
            source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
            build_gcc_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    # The tuned builder records its own provenance; only fill in the default
    # document when the selected builder did not write one.
    if [[ ! -s "${RESULTS_DIR}/build_variant.json" ]]; then
        printf '{"variant":"%s","parameters":{"variant":"%s"}}\n' \
            "${PERF_VARIANT}" "${PERF_VARIANT}" > "${RESULTS_DIR}/build_variant.json"
    fi
}
