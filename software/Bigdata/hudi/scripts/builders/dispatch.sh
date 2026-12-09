#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
build_hudi() {
    configure_runtime_paths || return $?
    source "$SCRIPT_DIR/scripts/builders/base.sh"
    build_hudi_base || return $?
    printf '{"variant":"base","parameters":{"variant":"base","hudi_version":"0.15.0"}}\n' > "$RESULTS_DIR/build_variant.json"
}
