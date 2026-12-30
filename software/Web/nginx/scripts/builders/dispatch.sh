#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_nginx() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${SCRIPT_DIR}/scripts/builders/base.sh"
            build_nginx_base || return $?
            ;;
        optimized)
            source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
            build_nginx_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    printf '{"variant":"%s","parameters":{"variant":"%s","source":"%s","source_sha256":"%s","configure":"default (./configure --prefix=<work>/nginx-install)","benchmark_tool":"wrk %s","threads":%s,"connections":%s,"duration_seconds":%s,"warmup_seconds":%s}}\n' \
        "${PERF_VARIANT}" "${PERF_VARIANT}" "${NGINX_SOURCE_URL}" "${NGINX_SOURCE_SHA256}" \
        "${WRK_VERSION}" \
        "${WRK_THREADS}" "${WRK_CONNECTIONS}" "${WRK_DURATION_SECONDS}" "${WRK_WARMUP_SECONDS}" \
        > "${RESULTS_DIR}/build_variant.json"
}
