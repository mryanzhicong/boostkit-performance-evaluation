#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_tomcat() {
    tomcat_paths || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${TOMCAT_CASE_DIR}/scripts/builders/base.sh"
            build_tomcat_base || return $?
            ;;
        optimized)
            source "${TOMCAT_CASE_DIR}/scripts/builders/optimized.sh"
            build_tomcat_optimized || return $?
            ;;
    esac
    printf '{"variant":"%s","parameters":{"variant":"%s"}}\n' \
        "${PERF_VARIANT}" "${PERF_VARIANT}" > "${RESULTS_DIR}/build_variant.json"
}
