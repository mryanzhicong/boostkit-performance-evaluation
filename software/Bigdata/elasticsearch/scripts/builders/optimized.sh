#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# The optimized variant is not adapted yet; fail explicitly without falling back to base.
build_elasticsearch_optimized() {
    log_message "ERROR: the optimized Elasticsearch build variant is not implemented"
    log_message "only the base (upstream out-of-the-box) variant is adapted for Elasticsearch ${SOFTWARE_VERSION}"
    return 30
}
