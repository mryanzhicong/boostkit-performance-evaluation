#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# The optimized variant is not implemented for this case; fail explicitly so
# the framework never reports numbers for an unmeasured build.
build_milvus_optimized() {
    log "ERROR: the optimized variant is not implemented for ${CASE_NAME}"
    return 30
}
