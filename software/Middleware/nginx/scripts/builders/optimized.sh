#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# The optimized variant is not part of the adapted contract yet.  It must fail
# loudly instead of silently falling back to the base build or producing a
# misleading build_variant.json.
build_nginx_optimized() {
    log_message "ERROR: the optimized nginx build variant is not implemented"
    log_message "only the base (upstream out-of-the-box) variant is adapted for nginx ${SOFTWARE_VERSION}"
    return 30
}
