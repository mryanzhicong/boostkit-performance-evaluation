#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
build_velox() {
    configure_runtime_paths || return $?
    # The variant owns the whole build: on x86_64 the optimized variant records
    # that it reuses the byte-identical base bundle instead of pretending it
    # built something.
    case "$PERF_VARIANT" in
        base) source "$SCRIPT_DIR/scripts/builders/base.sh"; build_velox_base || return $? ;;
        optimized) source "$SCRIPT_DIR/scripts/builders/optimized.sh"; build_velox_optimized || return $? ;;
        *) return 30 ;;
    esac
    # One writer for the stage output: the builders only record build facts
    # (build_provenance.json), dispatch turns them into the build_variant.json
    # the framework reads.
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
    bundle = recorded.get("bundle") or {}
    parameters["bundle_sha256"] = bundle.get("sha256")
    if recorded.get("note"):
        parameters["note"] = recorded["note"]
pathlib.Path(target).write_text(json.dumps({"variant": variant, "parameters": parameters},
                                           indent=2, sort_keys=True) + "\n")
PY
}
