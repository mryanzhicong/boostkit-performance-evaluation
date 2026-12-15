#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
build_velox() {
    configure_runtime_paths || return $?
    # The variant owns the whole build: a tuned run must be able to record that it
    # reused the base bundle (x86_64) without pretending it built something.
    case "$PERF_VARIANT" in
        base) source "$SCRIPT_DIR/scripts/builders/base.sh"; build_velox_base || return $? ;;
        optimized) source "$SCRIPT_DIR/scripts/builders/optimized.sh"; build_velox_optimized || return $? ;;
        *) return 30 ;;
    esac
    # One writer for the stage output, as in every other case: the builders only
    # record build facts (build_provenance.json), dispatch turns them into the
    # build_variant.json the framework reads.
    python3 - "$RESULTS_DIR/build_variant.json" "$PERF_VARIANT" "$EXPECTED_ARCH" <<'PY'
import json
import pathlib
import sys

target, variant, arch = sys.argv[1:4]
parameters = {"variant": variant, "velox_version": "1.3.0", "architecture": arch}
provenance = pathlib.Path(target).parent / "build_provenance.json"
if provenance.is_file():
    recorded = json.loads(provenance.read_text())
    parameters["build"] = recorded.get("build", "source-build")
    parameters["velox_source"] = recorded.get("velox_source")
    parameters["gluten_source"] = recorded.get("gluten_source")
    parameters["bundle_sha256"] = (recorded.get("bundle") or {}).get("sha256")
pathlib.Path(target).write_text(json.dumps({"variant": variant, "parameters": parameters},
                                           sort_keys=True) + "\n")
PY
}
