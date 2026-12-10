#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/build-common.sh"

build_diskann_optimized() {
    diskann_build_variant optimized "${DISKANN_OPTIMIZED_PATCH}" "${DISKANN_OPTIMIZED_PATCH_SHA256}"
}
