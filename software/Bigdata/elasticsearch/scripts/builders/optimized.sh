#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# The optimized variant is not part of the adapted contract yet; the guide's
# tuning chapter belongs to a separate optimized task.
build_elasticsearch_optimized() {
    log_message "ERROR: the optimized Elasticsearch build variant is not implemented"
    log_message "only the base (upstream out-of-the-box) variant is adapted for Elasticsearch ${SOFTWARE_VERSION}"
    return 30
}
