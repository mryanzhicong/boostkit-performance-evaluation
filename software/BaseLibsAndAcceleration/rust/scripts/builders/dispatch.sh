#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_rust() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${SCRIPT_DIR}/scripts/builders/base.sh"
            build_rust_base || return $?
            ;;
        optimized)
            source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
            build_rust_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    # The optimized builder records its own provenance (the compiled LLVM
    # source and archive checksums, the benchmark flags); keep it. Only the
    # base variant, which has no provenance to record, is described here.
    if [[ ! -s "${RESULTS_DIR}/build_variant.json" ]]; then
        printf '{"variant":"%s","parameters":{"variant":"%s"}}\n' \
            "${PERF_VARIANT}" "${PERF_VARIANT}" > "${RESULTS_DIR}/build_variant.json"
    fi
}
