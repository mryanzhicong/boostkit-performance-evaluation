#!/usr/bin/env bash
# Optimized (tuned) Gluten/Velox build entry point.
#
# On x86_64 the tuning fork only targets the openEuler aarch64 path and the
# vendor publishes no tuned x86_64 bundle, so the optimized variant there is the
# byte-identical base bundle.  The equivalence is recorded in
# build_provenance.json / build_variant.json instead of being silently dropped,
# and the install gate proves the installed bundle really is that base bundle.
# The aarch64 tuned build is not implemented in this branch and fails with exit
# code 10 instead of falling back to the base variant.
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

build_velox_optimized() {
    initialize_runtime || return $?
    [[ "$(uname -m)" == "$EXPECTED_ARCH" ]] || return 20
    if [[ "$EXPECTED_ARCH" != "x86_64" ]]; then
        echo 'Velox optimized variant is not implemented for this architecture' >&2
        return 10
    fi
    log_message "x86_64 optimized reuses the base bundle (no tuned build for this architecture)"
    source "$SCRIPT_DIR/scripts/builders/base.sh"
    build_velox_base || return $?
    # The equivalence note has to exist before the gate reads it, and the gate
    # still runs so the results carry its verdict.
    write_equivalence_provenance || return 30
    container_exec verify_optimized || return 30
}

# Records that x86_64 optimized *is* the base bundle. Written as provenance so
# dispatch and the results archive carry the fact instead of a claim that the
# tuned build ran on an architecture the vendor never published.
write_equivalence_provenance() {
    python3 - "$RESULTS_DIR/build_provenance.json" "$PERF_WORK_DIR/sources.json" "$EXPECTED_ARCH" <<'PY'
import hashlib
import json
import pathlib
import sys

target, sources, arch = sys.argv[1:4]
bundle = json.loads(pathlib.Path(sources).read_text())["velox_bundle"]
sha = hashlib.sha256()
with open(bundle["path"], "rb") as handle:
    for chunk in iter(lambda: handle.read(8 * 1024**2), b""):
        sha.update(chunk)
if sha.hexdigest() != bundle.get("sha256"):
    raise SystemExit("[velox] base bundle digest does not match sources.json")
pathlib.Path(target).write_text(json.dumps({
    "variant": "optimized",
    "architecture": arch,
    "build": "x86_64-base-equivalent",
    "note": "the vendor publishes no tuned x86_64 build; the optimized variant runs the base bundle",
    "bundle": {"path": bundle["path"], "sha256": sha.hexdigest()},
}, indent=2, sort_keys=True) + "\n")
print("[velox] x86_64 optimized provenance records the base-equivalent bundle", file=sys.stderr)
PY
}
