#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_lz4() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${SCRIPT_DIR}/scripts/builders/base.sh"
            build_lz4_base || return $?
            ;;
        optimized)
            source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
            build_lz4_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    if [[ "${PERF_VARIANT}" == "optimized" ]]; then
        # The non-aarch64 fallback writes an upstream-stock document itself;
        # never overwrite it with the patched-aarch64 provenance.
        if [[ -s "${RESULTS_DIR}/build_variant.json" ]]; then
            return 0
        fi
        printf '{"variant":"optimized","parameters":{"variant":"optimized"},"optimization":{"reference":"https://atomgit.com/src-openeuler/lz4/pull/51","patch_file":"%s","patch_sha256":"%s","patch_bytes":%s,"applied":true}}\n' \
            "${LZ4_PATCH_FILE##*/}" "${LZ4_PATCH_SHA256}" "${LZ4_PATCH_BYTES}" \
            > "${RESULTS_DIR}/build_variant.json"
    else
        printf '{"variant":"%s","parameters":{"variant":"%s"}}\n' \
            "${PERF_VARIANT}" "${PERF_VARIANT}" > "${RESULTS_DIR}/build_variant.json"
    fi
}
