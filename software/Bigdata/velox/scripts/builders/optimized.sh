#!/usr/bin/env bash
# Optimized (tuned) Gluten/Velox build for the aarch64 runner.
#
# x86_64 has no tuned build: the vendor only ships the centos_7 x86_64 bundle and
# the tuning fork targets the openEuler aarch64 path, so the optimized variant is
# the byte-identical base bundle there.  That equivalence is recorded in
# build_variant.json / build_provenance.json instead of being silently dropped,
# because the performance report compares optimized aarch64 against optimized
# x86_64.
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "$(dirname "${BASH_SOURCE[0]}")/container.sh"

# The tuning fork: Velox carries the aarch64 fixes, Gluten carries the backend and
# the Arrow patch set that has to match it.  Commits are pinned so a renamed or
# force-pushed branch fails the build instead of silently benchmarking other code.
VELOX_SRC_URL="${VELOX_SRC_URL:-https://gitcode.com/boostkit/velox}"
VELOX_SRC_REF="${VELOX_SRC_REF:-gluten_1.3.0_velox_1230}"
VELOX_SRC_COMMIT="${VELOX_SRC_COMMIT:-7061cd347f47b6b735d08f025dfc6347699a832b}"
GLUTEN_SRC_URL="${GLUTEN_SRC_URL:-https://gitcode.com/openeuler/Gluten}"
GLUTEN_SRC_REF="${GLUTEN_SRC_REF:-gluten_1.3.0_velox_930}"
GLUTEN_SRC_COMMIT="${GLUTEN_SRC_COMMIT:-dbf01f3c4d88f318dd29282df0ce2b8f08d68492}"
export VELOX_SRC_URL VELOX_SRC_REF VELOX_SRC_COMMIT GLUTEN_SRC_URL GLUTEN_SRC_REF GLUTEN_SRC_COMMIT
# Pre-staged inputs that replace the two remaining runtime downloads: a local
# RPM repository for the build container (offline dnf) and git bundles for the
# two pinned sources (no gitcode clone).  Both are optional; a host that does
# not carry them keeps the network path.
export VELOX_STAGED_RPMS="${VELOX_STAGED_RPMS:-/home/runner/software/velox/rpms}"
export VELOX_STAGED_SRC="${VELOX_STAGED_SRC:-/home/runner/software/velox/sources}"

VELOX_OPTIMIZED_ROOT() { printf '%s/optimized' "$PERF_WORK_DIR"; }

# sha256 of every file a build recipe consumes, checked on the host before the
# container starts: a corrupt or truncated archive must fail the build stage, not
# surface as a compiler error 40 minutes later.
verify_optimized_sources() {
    python3 - "$PERF_WORK_DIR" <<'PY'
import hashlib
import json
import pathlib
import sys

work = pathlib.Path(sys.argv[1])
manifest = json.loads((work / "sources.json").read_text())
failures = []
for name in ("velox_3rdparty",):
    entry = manifest.get(name)
    path = pathlib.Path(entry["path"]) if entry else None
    if path is None or not path.is_file():
        failures.append(f"{name}: archive is missing")
        continue
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(8 * 1024**2), b""):
            digest.update(chunk)
    if digest.hexdigest() != entry["sha256"]:
        failures.append(f"{name}: sha256 mismatch")
    bundle = manifest.get("velox_bundle") or {}
    if not bundle.get("path") or not pathlib.Path(bundle["path"]).is_file():
        failures.append("velox_bundle: base bundle jar is missing")
if failures:
    print("[velox] " + "; ".join(failures), file=sys.stderr)
    sys.exit(30)
print("[velox] optimized build inputs verified", file=sys.stderr)
PY
}

# Records that x86_64 optimized *is* the base bundle.  Written as provenance so
# the dispatch writer and the results archive carry it, instead of a claim that
# the tuned build ran on an architecture the vendor never published.
write_equivalence_provenance() {
    python3 - "$RESULTS_DIR/build_provenance.json" "$PERF_WORK_DIR/sources.json" <<'PY'
import hashlib
import json
import pathlib
import sys

target, sources = sys.argv[1:3]
bundle = json.loads(pathlib.Path(sources).read_text())["velox_bundle"]
sha = hashlib.sha256()
with open(bundle["path"], "rb") as handle:
    for chunk in iter(lambda: handle.read(8 * 1024**2), b""):
        sha.update(chunk)
pathlib.Path(target).write_text(json.dumps({
    "variant": "optimized",
    "architecture": "x86_64",
    "build": "x86_64-base-equivalent",
    "note": "the vendor publishes no tuned x86_64 build; the optimized variant runs the base bundle",
    "bundle": {"path": bundle["path"], "sha256": sha.hexdigest()},
}, indent=2, sort_keys=True) + "\n")
PY
}

# Packages the freshly built bundle with the Arrow Java JNI libraries Gluten's
# Arrow backend loads at runtime.  The static Velox build resolves Arrow through
# its tarball profile, so the JNI side of that Arrow build is available under
# _build/release; when it is not (the dependency was resolved as an installed
# Arrow), the libraries are copied from the base bundle, which is the exact Arrow
# build the base variant runs with.
finalize_optimized_bundle() {
    local bundle="$1" base_bundle="$2" arch="$3"
    docker exec -i -e BUNDLE="$bundle" -e BASE_BUNDLE="$base_bundle" -e ARCH="$arch" -e VELOX_BUILD="$4" \
        "$VELOX_CONTAINER" python3 - <<'PY'
import os
import pathlib
import shutil
import zipfile

bundle = pathlib.Path(os.environ["BUNDLE"])
base = pathlib.Path(os.environ["BASE_BUNDLE"])
arch = os.environ["ARCH"]
velox_build = pathlib.Path(os.environ["VELOX_BUILD"])
names = ("libarrow_cdata_jni.so", "libarrow_dataset_jni.so")

with zipfile.ZipFile(bundle) as archive:
    prefix = None
    for entry in archive.namelist():
        if entry.endswith("/libgluten.so"):
            prefix = entry[: -len("libgluten.so")]
            break
    if prefix is None:
        raise SystemExit("[velox] built bundle carries no libgluten.so")
    package_dir = prefix.rstrip("/")

found = {}
for candidate in velox_build.rglob("libarrow_*_jni.so"):
    if candidate.name in names:
        found[candidate.name] = candidate
if not found:
    with zipfile.ZipFile(base) as source:
        for entry in source.namelist():
            name = pathlib.Path(entry).name
            if name in names:
                tmp = pathlib.Path("/tmp") / name
                tmp.write_bytes(source.read(entry))
                found[name] = tmp
missing = [name for name in names if name not in found]
if missing:
    raise SystemExit(f"[velox] arrow JNI libraries not available: {missing}")

with zipfile.ZipFile(bundle) as archive:
    existing = set(archive.namelist())
with zipfile.ZipFile(bundle, "a", zipfile.ZIP_DEFLATED) as archive:
    for name, path in found.items():
        for entry in (f"{package_dir}/{name}", f"{arch}/{name}"):
            # The maven bundle already carries its own copy when the dependency
            # was built with Java support; never add a second entry for the same
            # path, the JVM would keep whichever comes first.
            if entry not in existing:
                archive.writestr(entry, path.read_bytes())
print(f"[velox] injected {sorted(found)} into {package_dir}/")
PY
}

build_velox_optimized() {
    initialize_runtime || return $?
    [[ "$(uname -m)" == "$EXPECTED_ARCH" ]] || return 20
    require_velox_docker || return 30
    python3 "$SCRIPT_DIR/scripts/assets.py" preflight --variant optimized || return 30
    if [[ "$EXPECTED_ARCH" == "x86_64" ]]; then
        log_message "x86_64 optimized is the base bundle (no tuned build for this architecture)"
        source "$SCRIPT_DIR/scripts/builders/base.sh"
        build_velox_base || return $?
        # The equivalence note has to exist before the gate reads it, and the gate
        # still has to run so the results carry its verdict like the tuned build.
        write_equivalence_provenance || return 30
        container_exec verify_optimized || return 30
        return 0
    fi
    python3 "$SCRIPT_DIR/scripts/assets.py" download --variant optimized || return 30
    verify_optimized_sources || return 30
    provision_velox_build_container optimized || return 30

    # Paths are shared between host and container (both directories are mounted at
    # their host path), so the container writes straight into the work tree.
    local opt_root bundle_root bundle base_bundle
    opt_root="$(VELOX_OPTIMIZED_ROOT)"
    bundle_root="$opt_root/dist"
    base_bundle="$(python3 -c 'import json,os,sys; print(json.load(open(os.environ["PERF_WORK_DIR"]+"/sources.json"))["velox_bundle"]["path"])')"
    local -a proxy=() staged_env=()
    [[ -z "${PERF_PROXY:-}" ]] || proxy=(-e "http_proxy=$PERF_PROXY" -e "https_proxy=$PERF_PROXY")
    [[ ! -d "${VELOX_STAGED_SRC:-}" ]] || staged_env=(-e "VELOX_STAGED_SRC=/staged-sources")
    log_message "building the tuned Velox/Gluten bundle inside $VELOX_CONTAINER"
    if ! docker exec "${proxy[@]}" "${staged_env[@]}" \
        -e "PERF_WORK_DIR=$PERF_WORK_DIR" -e "RESULTS_DIR=$RESULTS_DIR" -e "JOBS=$(nproc)" \
        -e "VELOX_SRC_URL=$VELOX_SRC_URL" -e "VELOX_SRC_REF=$VELOX_SRC_REF" -e "VELOX_SRC_COMMIT=$VELOX_SRC_COMMIT" \
        -e "GLUTEN_SRC_URL=$GLUTEN_SRC_URL" -e "GLUTEN_SRC_REF=$GLUTEN_SRC_REF" -e "GLUTEN_SRC_COMMIT=$GLUTEN_SRC_COMMIT" \
        -e "BASE_BUNDLE=$base_bundle" \
        "$VELOX_CONTAINER" bash "$SCRIPT_DIR/scripts/builders/optimized-build.sh"; then
        return 30
    fi
    bundle="$(ls -1 "$bundle_root"/gluten-velox-bundle-*.jar 2>/dev/null | head -n 1)"
    [[ -n "$bundle" && -f "$bundle" ]] || { log_message "ERROR: the build produced no bundle jar"; return 30; }
    finalize_optimized_bundle "$bundle" "$base_bundle" "$EXPECTED_ARCH" "$opt_root/src/velox/_build/release" || return 30

    python3 - "$RESULTS_DIR/build_provenance.json" "$bundle" "$base_bundle" <<'PY'
import hashlib
import json
import os
import pathlib
import sys

target, built, base = sys.argv[1:4]

def digest(path):
    sha = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(8 * 1024**2), b""):
            sha.update(chunk)
    return sha.hexdigest()

velocity_commit = os.environ.get("VELOX_SRC_COMMIT", "")
gluten_commit = os.environ.get("GLUTEN_SRC_COMMIT", "")
pathlib.Path(target).write_text(json.dumps({
    "variant": "optimized",
    "architecture": os.environ.get("EXPECTED_ARCH", ""),
    "velox_source": {"url": os.environ.get("VELOX_SRC_URL", ""),
                     "ref": os.environ.get("VELOX_SRC_REF", ""),
                     "commit": velox_commit},
    "gluten_source": {"url": os.environ.get("GLUTEN_SRC_URL", ""),
                      "ref": os.environ.get("GLUTEN_SRC_REF", ""),
                      "commit": gluten_commit},
    "bundle": {"path": str(built), "sha256": digest(built)},
    "base_bundle": {"path": str(base), "sha256": digest(base)},
    "build": "aarch64-tuned-build",
    "built_at": os.environ.get("PERF_RUN_ID", ""),
}, indent=2, sort_keys=True) + "\n")
PY

    export VELOX_OPTIMIZED_BUNDLE="$bundle"
    container_exec install || return 30
    container_exec verify_optimized || return 30
    # The source trees and the static archives are 40 GiB of build leftovers; the
    # bundle, the provenance and the build logs are all that later stages need.
    rm -rf "$opt_root/src" "$opt_root/thirdparty" "$opt_root/arrow-patched" || true
}
