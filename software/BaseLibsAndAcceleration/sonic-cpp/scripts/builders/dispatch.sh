#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_sonic_cpp() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${SCRIPT_DIR}/scripts/builders/base.sh"
            build_sonic_cpp_base || return $?
            ;;
        optimized)
            source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
            build_sonic_cpp_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    # 调优构建已把补丁与源码树 provenance 写进 build_variant.json；只有尚未写入时
    # （基础版）才补一份最小标识，避免覆盖调优构建的溯源信息。
    if [[ ! -s "${RESULTS_DIR}/build_variant.json" ]]; then
        printf '{"variant":"%s","parameters":{"variant":"%s"}}\n' \
            "${PERF_VARIANT}" "${PERF_VARIANT}" > "${RESULTS_DIR}/build_variant.json"
    fi
}
