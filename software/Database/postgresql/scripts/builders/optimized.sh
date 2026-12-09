#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_postgresql_optimized() {
    # The optimized variant is intentionally not implemented yet: the base
    # variant is the reproducible upstream build.  Failing loudly here keeps the
    # pipeline from silently reporting base numbers under the optimized label.
    log_message 'ERROR: the optimized PostgreSQL build variant is not implemented'
    return 30
}
