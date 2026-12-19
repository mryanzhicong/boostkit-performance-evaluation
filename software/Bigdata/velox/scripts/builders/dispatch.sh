#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
build_velox() {
    configure_runtime_paths || return $?
    source "$SCRIPT_DIR/scripts/builders/base.sh"
    build_velox_base || return $?
    printf '{"variant":"base","parameters":{"variant":"base","velox_version":"1.3.0"}}\n' > "$RESULTS_DIR/build_variant.json"
}
