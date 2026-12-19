#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
build_iceberg() {
    configure_runtime_paths || return $?
    source "$SCRIPT_DIR/scripts/builders/base.sh"
    build_iceberg_base || return $?
    printf '{"variant":"base","parameters":{"variant":"base","iceberg_version":"1.5.0"}}\n' > "$RESULTS_DIR/build_variant.json"
}
