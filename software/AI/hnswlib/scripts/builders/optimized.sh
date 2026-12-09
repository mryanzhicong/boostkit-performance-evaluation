#!/usr/bin/env bash
# =============================================================================
# hnswlib 0.8.0 optimized (Kunpeng / aarch64) builder -- on the aarch64 runner it
# applies the NEON patch; on any other architecture it builds the upstream stock
# source through the base build path and marks the tuning as not in effect.
# Either way it works in the same task-private work directory as the base build.
# =============================================================================
# Measured software: nmslib/hnswlib v0.8.0 -- the *same* upstream tag the base
# variant measures -- with the in-repo aarch64 NEON distance-kernel patch
# `patches/hnswlib-0.8.0-neon.patch` applied to the task-private source copy and
# compiled with EXTRA_DEFINES="-DUSE_NEON" by the same pinned sra_test
# benchmark.
#
# Why this is the tuning: upstream hnswlib 0.8.0 implements its distance kernels
# only for SSE/AVX/AVX-512 (`hnswlib/space_l2.h`, `hnswlib/space_ip.h`).  On
# aarch64 no `USE_SSE`/`USE_AVX*` path is compiled, so `L2Space` and
# `InnerProductSpace` both select the scalar reference loop and the whole
# benchmark (and every HNSW search) runs unvectorised.  The patch adds NEON
# kernels with the *same contract* as the SSE ones (16-wide, 4-wide and the two
# residual wrappers) and selects them in the space constructors only when
# `USE_NEON` is defined, therefore:
#   * the base variant keeps unpatched headers and no `-DUSE_NEON`, so its
#     behaviour is unchanged;
#   * a patched tree built without `-DUSE_NEON` still selects the scalar loop,
#     so the macro -- not the patch alone -- is what activates the kernels.
# No benchmark parameter changes: M/ef/k/threads still come from
# `sra_test/configs/hnswlib/*.config`, and recall/QPS stay the metrics.
#
# The builder verifies the tuning actually took effect before returning: the
# patch is checksum-verified and applied to the pinned tag, the compile log must
# carry `-DUSE_NEON`, and a functional probe compiled against the patched tree
# must report the NEON kernel for the benchmark dimension classes (128 -> 16
# wide, 100 -> 4 wide).  Provenance is written to build_variant.json.
# =============================================================================
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
# The base builder is reused on architectures where the NEON tuning cannot take
# effect (see hnswlib_opt_stock_fallback).  It is never combined with the NEON
# build: either the patched aarch64 path runs, or the stock base build runs.
source "${SCRIPT_DIR}/scripts/builders/base.sh"

HNSWLIB_OPT_PATCH="${SCRIPT_DIR}/patches/hnswlib-0.8.0-neon.patch"
HNSWLIB_OPT_PATCH_SHA256="c72bab4a001db8793b07bd8df9b1190b20480c26002eb29bceb05a2203fefb92"
HNSWLIB_OPT_DEFINES="-DUSE_NEON"

hnswlib_opt_log_dir() {
    mkdir -p "${RESULTS_DIR}/build"
    printf '%s\n' "${RESULTS_DIR}/build"
}

hnswlib_opt_is_aarch64() {
    local arch
    arch="$(printf '%s' "${EXPECTED_ARCH}" | tr '[:upper:]' '[:lower:]')"
    [[ "${arch}" == "aarch64" || "${arch}" == "arm64" ]]
}

# Non-aarch64 runs cannot apply the tuning: the NEON distance kernels are
# aarch64-only and -DUSE_NEON does not compile elsewhere.  Rather than failing
# the build with status 30, build the *upstream stock* source through the base
# build path and record in build_variant.json that the tuning did not take
# effect.  Measurements from such a run must never be read as tuning gains.
hnswlib_opt_stock_fallback() {
    log "NOTICE: the hnswlib NEON distance-kernel patch is aarch64-only; building the upstream stock hnswlib source for ${EXPECTED_ARCH}"
    if ! declare -F build_hnswlib_base >/dev/null 2>&1; then
        source "${SCRIPT_DIR}/scripts/builders/base.sh"
    fi
    build_hnswlib_base || return $?
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_RUN_ID HNSWLIB_SOURCE_URL
    python3 - "${RESULTS_DIR}/build_variant.json" <<'PY' || return 40
import json
import os
import sys

version = os.environ["SOFTWARE_VERSION"]
tag = version if version.startswith("v") else "v" + version
payload = {
    "variant": "optimized",
    "software": "hnswlib",
    "version": version,
    "architecture": os.environ["EXPECTED_ARCH"],
    "run_id": os.environ["PERF_RUN_ID"],
    "source": {
        "mode": "upstream-stock",
        "repository": os.environ["HNSWLIB_SOURCE_URL"],
        "tag": tag,
        "patch_applied": False,
    },
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": "the hnswlib NEON kernel patch is aarch64-only; x86_64 builds the upstream stock source",
    },
    "parameters": {"variant": "optimized"},
}
with open(sys.argv[1], "w", encoding="utf-8") as handle:
    json.dump(payload, handle, ensure_ascii=True, indent=2, sort_keys=True)
PY
    [[ -s "${RESULTS_DIR}/build_variant.json" ]] || {
        log "ERROR: failed to write build_variant.json"
        return 40
    }
    log "hnswlib ${SOFTWARE_VERSION} upstream stock benchmark is ready (tuning not in effect on ${EXPECTED_ARCH})"
}

hnswlib_opt_require_patch() {
    local actual
    if [[ ! -f "${HNSWLIB_OPT_PATCH}" ]]; then
        log "ERROR: the aarch64 NEON patch is missing: ${HNSWLIB_OPT_PATCH}"
        return 30
    fi
    actual="$(sha256sum "${HNSWLIB_OPT_PATCH}" | awk '{print $1}')" || {
        log "ERROR: cannot checksum ${HNSWLIB_OPT_PATCH}"
        return 30
    }
    if [[ "${actual}" != "${HNSWLIB_OPT_PATCH_SHA256}" ]]; then
        log "ERROR: NEON patch checksum mismatch: ${actual}"
        return 30
    fi
    HNSWLIB_OPT_PATCH_ACTUAL_SHA256="${actual}"
    export HNSWLIB_OPT_PATCH_ACTUAL_SHA256
}

hnswlib_opt_require_objdump() {
    command -v objdump >/dev/null 2>&1 && return 0
    if ! command -v dnf >/dev/null 2>&1; then
        log "ERROR: objdump is required to inspect the benchmark binary"
        return 30
    fi
    local dnf_options=()
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    log "installing binutils for objdump"
    if [[ "$(id -u)" -eq 0 ]]; then
        dnf "${dnf_options[@]}" install -y binutils || return 30
    elif ! sudo -n dnf "${dnf_options[@]}" install -y binutils; then
        return 30
    fi
    command -v objdump >/dev/null 2>&1 || {
        log "ERROR: objdump remains unavailable"
        return 30
    }
}

hnswlib_opt_clone_source() {
    local source_tag actual_tag
    source_tag="${SOFTWARE_VERSION}"
    if [[ "${source_tag}" != v* ]]; then
        source_tag="v${source_tag}"
    fi
    export GIT_TERMINAL_PROMPT=0
    log "cloning hnswlib ${source_tag} from ${HNSWLIB_SOURCE_URL}"
    if ! git clone --branch "${source_tag}" --depth 1 \
        "${HNSWLIB_SOURCE_URL}" "${SOURCE_DIR}"; then
        log "ERROR: failed to clone hnswlib ${source_tag}"
        return 30
    fi
    actual_tag="$(git -C "${SOURCE_DIR}" describe --tags --exact-match HEAD)" || {
        log "ERROR: cloned source is not at an exact version tag"
        return 30
    }
    if [[ "${actual_tag}" != "${source_tag}" ]]; then
        log "ERROR: cloned source tag ${actual_tag}, expected ${source_tag}"
        return 30
    fi
    if [[ ! -f "${SOURCE_DIR}/hnswlib/hnswlib.h" ]]; then
        log "ERROR: hnswlib C++ header is unavailable"
        return 40
    fi
    HNSWLIB_OPT_COMMIT="$(git -C "${SOURCE_DIR}" rev-parse HEAD)" || return 30
    HNSWLIB_OPT_TAG="${source_tag}"
    export HNSWLIB_OPT_COMMIT HNSWLIB_OPT_TAG
}

hnswlib_opt_apply_patch() {
    local applied
    log "applying aarch64 NEON patch to the task-private hnswlib source"
    if ! git -C "${SOURCE_DIR}" apply --check "${HNSWLIB_OPT_PATCH}"; then
        log "ERROR: the NEON patch does not apply to the pinned hnswlib tree"
        return 40
    fi
    if ! git -C "${SOURCE_DIR}" apply "${HNSWLIB_OPT_PATCH}"; then
        log "ERROR: applying the NEON patch failed"
        return 40
    fi
    if ! git -C "${SOURCE_DIR}" apply --check --reverse "${HNSWLIB_OPT_PATCH}"; then
        log "ERROR: the NEON patch is not present after applying it"
        return 40
    fi
    applied="$(grep -c "L2SqrSIMD16ExtNEON" "${SOURCE_DIR}/hnswlib/space_l2.h" || true)"
    if [[ "${applied}" -lt 1 ]]; then
        log "ERROR: the patched L2 header does not contain the NEON kernel"
        return 40
    fi
    applied="$(grep -c "InnerProductSIMD16ExtNEON" "${SOURCE_DIR}/hnswlib/space_ip.h" || true)"
    if [[ "${applied}" -lt 1 ]]; then
        log "ERROR: the patched inner-product header does not contain the NEON kernel"
        return 40
    fi
    log "NEON patch applied (sha256 ${HNSWLIB_OPT_PATCH_ACTUAL_SHA256})"
}

hnswlib_opt_fetch_sra() {
    log "fetching sra_test at ${SRA_REVISION}"
    if ! git init -q "${SRA_DIR}" || \
       ! git -C "${SRA_DIR}" remote add origin "${SRA_SOURCE_URL}" || \
       ! git -C "${SRA_DIR}" fetch --depth 1 --filter=blob:none origin "${SRA_REVISION}" || \
       ! git -C "${SRA_DIR}" sparse-checkout set scripts configs include src || \
       ! git -C "${SRA_DIR}" checkout --detach FETCH_HEAD; then
        log "ERROR: failed to fetch pinned sra_test source"
        return 30
    fi
    if [[ "$(git -C "${SRA_DIR}" rev-parse HEAD)" != "${SRA_REVISION}" ]]; then
        log "ERROR: sra_test revision mismatch"
        return 40
    fi
}

hnswlib_opt_build_benchmark() {
    local config_file log_file
    mkdir -p "${SRA_DIR}/build"
    config_file="${SRA_DIR}/build/config_hnswlib.sh"
    # HNSWLIB_INC points at the patched task-private tree; EXTRA_DEFINES is the
    # only compile knob sra_test exposes (scripts/build.sh appends it to the
    # g++ command line), and it is what activates the NEON kernels.
    printf 'export HNSWLIB_INC=%q\nexport EXTRA_DEFINES=%q\n' \
        "${SOURCE_DIR}/hnswlib" "${HNSWLIB_OPT_DEFINES}" > "${config_file}"
    if ! grep -q -- "${HNSWLIB_OPT_DEFINES}" "${config_file}"; then
        log "ERROR: the sra_test config does not carry ${HNSWLIB_OPT_DEFINES}"
        return 40
    fi
    log_file="$(hnswlib_opt_log_dir)/sra-hnswlib-build.log"
    log "building sra_test hnswlib_test with ${HNSWLIB_OPT_DEFINES}"
    if ! (cd "${SRA_DIR}" && printf '\n' | make hnswlib_test) > "${log_file}" 2>&1; then
        log "ERROR: sra_test hnswlib_test build failed, see ${log_file}"
        tail -20 "${log_file}" || true
        return 40
    fi
    if ! grep -q -- "-DUSE_NEON" "${log_file}"; then
        log "ERROR: the compile line did not carry -DUSE_NEON, see ${log_file}"
        return 40
    fi
    if [[ ! -x "${SRA_DIR}/hnswlib_test" ]]; then
        log "ERROR: built hnswlib_test is unavailable"
        return 40
    fi
    log "hnswlib_test built with the NEON kernels enabled"
}

hnswlib_opt_probe_kernels() {
    local probe_dir probe_src probe_bin probe_log
    probe_dir="${PERF_WORK_DIR}/neon-probe"
    probe_src="${probe_dir}/probe.cpp"
    probe_bin="${probe_dir}/probe"
    probe_log="$(hnswlib_opt_log_dir)/neon-probe.log"
    mkdir -p "${probe_dir}" || return 30
    cat > "${probe_src}" <<'CPP'
#include "hnswlib/hnswlib.h"
#include <cstdio>
#include <cstring>
using namespace hnswlib;

static const char *l2_name(DISTFUNC<float> f) {
    if (f == L2Sqr) return "scalar";
    if (f == L2SqrSIMD16ExtNEON) return "neon16";
    if (f == L2SqrSIMD4ExtNEON) return "neon4";
    if (f == L2SqrSIMD16ExtResidualsNEON) return "neon16r";
    if (f == L2SqrSIMD4ExtResidualsNEON) return "neon4r";
    return "unknown";
}

static const char *ip_name(DISTFUNC<float> f) {
    if (f == InnerProductDistance) return "scalar";
    if (f == InnerProductDistanceSIMD16ExtNEON) return "neon16";
    if (f == InnerProductDistanceSIMD4ExtNEON) return "neon4";
    if (f == InnerProductDistanceSIMD16ExtResidualsNEON) return "neon16r";
    if (f == InnerProductDistanceSIMD4ExtResidualsNEON) return "neon4r";
    return "unknown";
}

int main() {
    const size_t dims[] = {128, 100, 96, 784, 960};
    for (size_t dim : dims) {
        L2Space l2(dim);
        InnerProductSpace ip(dim);
        std::printf("dim=%zu l2=%s ip=%s\n", dim,
                    l2_name(l2.get_dist_func()), ip_name(ip.get_dist_func()));
    }
    return 0;
}
CPP
    local cxx="${CXX:-g++}"
    if ! "${cxx}" -std=c++17 -O2 -fopenmp "${HNSWLIB_OPT_DEFINES}" \
        -I"${SOURCE_DIR}" "${probe_src}" -o "${probe_bin}" > "${probe_log}" 2>&1; then
        log "ERROR: the NEON kernel probe did not compile, see ${probe_log}"
        tail -10 "${probe_log}" || true
        return 40
    fi
    if ! "${probe_bin}" >> "${probe_log}" 2>&1; then
        log "ERROR: the NEON kernel probe did not run, see ${probe_log}"
        return 40
    fi
    HNSWLIB_OPT_PROBE_OUTPUT="$(grep '^dim=' "${probe_log}" | tr '\n' ';')"
    export HNSWLIB_OPT_PROBE_OUTPUT
    if ! grep -Eq '^dim=128 l2=neon16 ip=neon16$' "${probe_log}"; then
        log "ERROR: 128-dim vectors did not select the 16-wide NEON kernel"
        return 40
    fi
    if ! grep -Eq '^dim=100 l2=neon4 ip=neon4$' "${probe_log}"; then
        log "ERROR: 100-dim vectors did not select the 4-wide NEON kernel"
        return 40
    fi
    log "NEON kernel selection probe passed: ${HNSWLIB_OPT_PROBE_OUTPUT}"
}

hnswlib_opt_verify_binary() {
    local neon_hits scalar_hits log_file
    log_file="$(hnswlib_opt_log_dir)/objdump-neon.log"
    if ! objdump -d "${SRA_DIR}/hnswlib_test" > "${log_file}" 2>&1; then
        log "ERROR: objdump could not read the benchmark binary"
        return 40
    fi
    neon_hits="$(grep -cE '\bfmla\b' "${log_file}" || true)"
    if [[ "${neon_hits}" -lt 1 ]]; then
        log "ERROR: the benchmark binary carries no NEON fused multiply-add"
        return 40
    fi
    log "benchmark binary carries ${neon_hits} NEON fused multiply-add instructions"
}

hnswlib_opt_write_build_variant() {
    python3 - "${RESULTS_DIR}/build_variant.json" <<PY || return 40
import json
import sys

payload = {
    "variant": "optimized",
    "architecture": "${EXPECTED_ARCH}",
    "run_id": "${PERF_RUN_ID}",
    "actual_version": "${SOFTWARE_VERSION}",
    "parameters": {
        "variant": "optimized",
        "defines": "${HNSWLIB_OPT_DEFINES}",
        "kernel_selection": "aarch64 NEON L2/InnerProduct",
    },
    "source": {
        "repository": "${HNSWLIB_SOURCE_URL}",
        "tag": "${HNSWLIB_OPT_TAG}",
        "commit": "${HNSWLIB_OPT_COMMIT}",
        "patch": "patches/hnswlib-0.8.0-neon.patch",
        "patch_sha256": "${HNSWLIB_OPT_PATCH_ACTUAL_SHA256}",
        "upstream_has_arm_kernels": False,
    },
    "benchmark": {
        "tool": "sra_test",
        "repository": "${SRA_SOURCE_URL}",
        "revision": "${SRA_REVISION}",
    },
    "probes": {
        "kernel_selection": "passed",
        "select_output": "${HNSWLIB_OPT_PROBE_OUTPUT}",
        "binary_neon_instructions": True,
        "compile_defines_logged": True,
    },
}
with open(sys.argv[1], "w", encoding="utf-8") as handle:
    json.dump(payload, handle, ensure_ascii=True, indent=2, sort_keys=True)
PY
    [[ -s "${RESULTS_DIR}/build_variant.json" ]] || {
        log "ERROR: failed to write build_variant.json"
        return 40
    }
    log "wrote ${RESULTS_DIR}/build_variant.json"
}

build_hnswlib_optimized() {
    if ! hnswlib_opt_is_aarch64; then
        hnswlib_opt_stock_fallback || return $?
        return 0
    fi
    initialize_runtime || return $?
    require_hnswlib_tools || return $?
    hnswlib_opt_require_objdump || return $?
    hnswlib_opt_require_patch || return $?
    if [[ -e "${SOURCE_DIR}" || -e "${SRA_DIR}" ]]; then
        log "ERROR: build directory is not clean under ${PERF_WORK_DIR}"
        return 20
    fi
    hnswlib_opt_clone_source || return $?
    hnswlib_opt_apply_patch || return $?
    hnswlib_opt_fetch_sra || return $?
    hnswlib_opt_build_benchmark || return $?
    hnswlib_opt_verify_binary || return $?
    hnswlib_opt_probe_kernels || return $?
    if ! printf '%s\n' "${SOFTWARE_VERSION}" > "${PERF_ACTUAL_VERSION_FILE}"; then
        log "ERROR: failed to record built hnswlib version"
        return 40
    fi
    hnswlib_opt_write_build_variant || return $?
    log "hnswlib ${SOFTWARE_VERSION} NEON benchmark is ready"
}
