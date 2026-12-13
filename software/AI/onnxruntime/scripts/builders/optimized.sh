#!/usr/bin/env bash
# ==============================================================================
# onnxruntime optimized builder -- intentionally unimplemented.
# ==============================================================================
# The kit documents no tuned ORT variant, and this case must not silently fall
# back to the base build: selecting `--variant optimized` fails here with 30 and
# the framework records the stage as failed.
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_onnxruntime_optimized() {
    log_message "ERROR: the optimized variant is not implemented for onnxruntime ${SOFTWARE_VERSION}"
    log_message "ERROR: re-run with --variant base; the base build is never reused as a stand-in"
    return 30
}
