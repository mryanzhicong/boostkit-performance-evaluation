#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_elasticsearch() {
    validate_variant || return $?
    case "${PERF_VARIANT}" in
        base)
            source "${SCRIPT_DIR}/scripts/builders/base.sh"
            build_elasticsearch_base || return $?
            ;;
        optimized)
            source "${SCRIPT_DIR}/scripts/builders/optimized.sh"
            build_elasticsearch_optimized || return $?
            ;;
    esac
    initialize_runtime || return $?
    python3 - "${RESULTS_DIR}/build_variant.json" \
        "${PERF_VARIANT}" "${SOFTWARE_VERSION}" "${ESRALLY_VERSION}" \
        "${ES_DOWNLOAD_URL}" "${ES_SHA512}" "${ES_HEAP_SIZE}" \
        "${ES_RALLY_TRACK}" "${ES_RALLY_CHALLENGE}" "${ES_RALLY_TRACK_BRANCH}" \
        "${ES_RALLY_SHARDS}" "${ES_RALLY_REPLICAS}" \
        "${ES_RALLY_BULK_CLIENTS}" "${ES_RALLY_BULK_SIZE}" "${ES_ROUNDS}" <<'PY'
import json
import sys
from pathlib import Path

(
    output_path,
    variant,
    es_version,
    rally_version,
    source_url,
    sha512,
    heap_size,
    track,
    challenge,
    track_branch,
    shards,
    replicas,
    bulk_clients,
    bulk_size,
    rounds,
) = sys.argv[1:]

payload = {
    "variant": variant,
    "parameters": {
        "variant": variant,
        "elasticsearch_version": es_version,
        "esrally_version": rally_version,
        "source": source_url,
        "sha512": sha512,
        "nodes": 1,
        "heap": heap_size,
        "track": track,
        "challenge": challenge,
        "track_branch": track_branch,
        "number_of_shards": int(shards),
        "number_of_replicas": int(replicas),
        "bulk_indexing_clients": int(bulk_clients),
        "bulk_size": int(bulk_size),
        "rounds": int(rounds),
    },
}
Path(output_path).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
PY
}
