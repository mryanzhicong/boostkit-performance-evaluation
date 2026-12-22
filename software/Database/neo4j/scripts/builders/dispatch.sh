#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_neo4j() {
    neo4j_paths || return $?
    source "${CASE_DIR}/scripts/builders/${PERF_VARIANT}.sh"
    "build_neo4j_${PERF_VARIANT}" || return $?
    printf '{"variant":"%s","parameters":{"variant":"%s"}}\n' \
        "${PERF_VARIANT}" "${PERF_VARIANT}" > "${RESULTS_DIR}/build_variant.json"
}
