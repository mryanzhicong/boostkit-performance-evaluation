#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# The optimized variant is not part of the adapted contract yet.  It must fail
# loudly instead of falling back to the base build or writing a misleading
# build_variant.json.
build_fastdfs_optimized() {
    log_message "ERROR: the optimized FastDFS build variant is not implemented"
    log_message "only the base (upstream out-of-the-box) variant is adapted for FastDFS ${SOFTWARE_VERSION}"
    return 30
}
