#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/build-common.sh"

build_diskann_base() {
    diskann_build_variant base "${DISKANN_BASE_PATCH}" "${DISKANN_BASE_PATCH_SHA256}"
}
