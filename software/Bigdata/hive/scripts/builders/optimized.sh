#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_hive_optimized() {
    log_error "the optimized Hive build variant is not implemented (OmniOperator/AppCDS excluded from base)"
    log_message "only the base (upstream out-of-the-box) variant is adapted for Hive ${SOFTWARE_VERSION}"
    return 10
}
