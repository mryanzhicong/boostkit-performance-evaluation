#!/usr/bin/env bash
# Optimized build: the official LZ4 1.9.4 tree with the case-owned BoostKit
# Kunpeng AArch64 patch applied.  The patch is the LZ4 1.9.4 source of the
# optimizations that openEuler's LZ4 PR 51 ports to 1.11.0
# (https://atomgit.com/src-openeuler/lz4/pull/51): NEON-accelerated copies,
# decoder prefetching, five-byte hashing for 16-bit index tables and match
# skipping tuned to the input size.  The patch is AArch64-only, so a non-aarch64
# target builds the upstream stock source through the base builder and records
# that the tuned paths are not in effect instead of reporting stock code as tuned.
source "$(dirname "${BASH_SOURCE[0]}")/base.sh"

LZ4_PATCH_FILE="${LZ4_PATCH_FILE:-${SCRIPT_DIR}/fixtures/kunpeng_lz4_v1.0.patch}"
LZ4_PATCH_SHA256="3ed18233f1595f40814ea87d35af61959b8fd9488fe9883be8d1a1ec9e4fa170"
LZ4_PATCH_BYTES="31360"
LZ4_PATCHED_LZ4_C_SHA256="71d46bc63e2fc6287ffdde121cb58774081747c5be3d0f4c4876102717436dc9"
LZ4_PATCHED_MAKEFILE_SHA256="b8fb33a7c2aa120d0cd0fd0cb5d8f8fbe2c9f5576f0c6a7f783666516ca14302"

verify_lz4_patch() {
    local bytes sha
    [[ -f "${LZ4_PATCH_FILE}" ]] || {
        log "ERROR: optimized LZ4 patch is missing: ${LZ4_PATCH_FILE}"
        return 30
    }
    bytes="$(wc -c < "${LZ4_PATCH_FILE}" | tr -d '[:space:]')"
    [[ "${bytes}" == "${LZ4_PATCH_BYTES}" ]] || {
        log "ERROR: LZ4 patch is ${bytes} bytes, expected ${LZ4_PATCH_BYTES}"
        return 30
    }
    read -r sha _ < <(sha256sum "${LZ4_PATCH_FILE}")
    [[ "${sha}" == "${LZ4_PATCH_SHA256}" ]] || {
        log "ERROR: LZ4 patch checksum ${sha} differs from ${LZ4_PATCH_SHA256}"
        return 30
    }
}

verify_patched_sources() {
    local lz4_c_sha makefile_sha
    read -r lz4_c_sha _ < <(sha256sum "${SOURCE_DIR}/lib/lz4.c")
    read -r makefile_sha _ < <(sha256sum "${SOURCE_DIR}/lib/Makefile")
    [[ "${lz4_c_sha}" == "${LZ4_PATCHED_LZ4_C_SHA256}" ]] || {
        log "ERROR: patched lib/lz4.c checksum ${lz4_c_sha} is unexpected"
        return 40
    }
    [[ "${makefile_sha}" == "${LZ4_PATCHED_MAKEFILE_SHA256}" ]] || {
        log "ERROR: patched lib/Makefile checksum ${makefile_sha} is unexpected"
        return 40
    }
}

lz4_optimized_is_aarch64() {
    [[ "$(normalize_arch "$(uname -m)")" == "aarch64" &&
       "$(normalize_arch "${EXPECTED_ARCH}")" == "aarch64" ]]
}

# Record an explicit stock provenance for the non-aarch64 leg.  The variant name
# alone ("optimized") must never imply that the Kunpeng patch is in the binary.
lz4_optimized_write_stock_variant() {
    mkdir -p "${RESULTS_DIR}" || return 30
    python3 - "${RESULTS_DIR}/build_variant.json" "${EXPECTED_ARCH}" \
        "${SOFTWARE_VERSION}" "${PERF_RUN_ID}" <<'PY'
import json
import sys
from pathlib import Path

output, architecture, version, run_id = sys.argv[1:5]
payload = {
    "variant": "optimized",
    "software": "lz4",
    "version": version,
    "architecture": architecture,
    "run_id": run_id,
    "source": {"mode": "upstream-stock"},
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": (
            "the BoostKit Kunpeng LZ4 patch includes <arm_neon.h> unconditionally; "
            "x86_64 builds the upstream stock source"
        ),
    },
    "parameters": {"variant": "optimized", "patched": False, "source_mode": "upstream-stock"},
}
Path(output).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
PY
    log "recorded build variant: optimized (upstream stock source, tuned paths not in effect)"
}

build_lz4_optimized() {
    local tag actual_version arch registry
    [[ "${SOFTWARE_VERSION}" == "1.9.4" ]] || {
        log "ERROR: this lzbench case supports only LZ4 1.9.4"
        return 10
    }
    check_architecture || return $?
    if ! lz4_optimized_is_aarch64; then
        log "NOTICE: the BoostKit Kunpeng LZ4 patch is AArch64-only" \
            "(EXPECTED_ARCH=${EXPECTED_ARCH}, host=$(uname -m));" \
            "building the upstream stock source for this run"
        build_lz4_base || return $?
        lz4_optimized_write_stock_variant || return $?
        return 0
    fi
    require_commands patch || return $?
    verify_lz4_patch || return $?
    initialize_runtime || return $?
    [[ ! -e "${SOURCE_DIR}" && ! -e "${LZBENCH_DIR}" ]] || {
        log "ERROR: build directories are not clean under ${PERF_WORK_DIR}"
        return 20
    }

    export GIT_TERMINAL_PROMPT=0
    tag="${SOFTWARE_VERSION}"
    [[ "${tag}" == v* ]] || tag="v${tag}"
    log "cloning LZ4 ${tag} from ${LZ4_SOURCE_URL}"
    git clone --branch "${tag}" --depth 1 "${LZ4_SOURCE_URL}" "${SOURCE_DIR}" || {
        log "ERROR: failed to clone LZ4 ${tag}"
        return 30
    }
    log "applying ${LZ4_PATCH_FILE##*/} (${LZ4_PATCH_BYTES} bytes, sha256 ${LZ4_PATCH_SHA256})"
    patch -d "${SOURCE_DIR}" -p1 --forward --no-backup-if-mismatch \
        < "${LZ4_PATCH_FILE}" || {
        log "ERROR: failed to apply the BoostKit Kunpeng LZ4 patch"
        return 40
    }
    verify_patched_sources || return $?

    log "building the patched LZ4 ${SOFTWARE_VERSION} shared library"
    make -C "${SOURCE_DIR}/lib" -j4 || {
        log "ERROR: failed to build the patched LZ4 shared library"
        return 40
    }
    [[ -f "${SOURCE_DIR}/lib/liblz4.so.1.9.4" ]] || {
        log "ERROR: LZ4 1.9.4 shared library was not created"
        return 40
    }

    actual_version="$(read_header_version "${SOURCE_DIR}/lib/lz4.h")" || {
        log "ERROR: cannot read the built LZ4 version"
        return 40
    }
    [[ "${actual_version}" == "${SOFTWARE_VERSION}" ]] || {
        log "ERROR: source LZ4 version ${actual_version} differs from ${SOFTWARE_VERSION}"
        return 40
    }
    log "cloning lzbench ${LZBENCH_VERSION} from ${LZBENCH_SOURCE_URL}"
    git clone --branch "${LZBENCH_VERSION}" --depth 1 \
        "${LZBENCH_SOURCE_URL}" "${LZBENCH_DIR}" || {
        log "ERROR: failed to clone lzbench ${LZBENCH_VERSION}"
        return 30
    }
    registry="${LZBENCH_DIR}/bench/lzbench.h"
    grep -Fq '"lz4 1.10.0"' "${registry}" || {
        log "ERROR: expected lzbench LZ4 display label was not found"
        return 40
    }
    sed -i '/{ "lz4",/s/"lz4 1.10.0"/"lz4 1.9.4"/' "${registry}"
    grep -Fq '"lz4 1.9.4"' "${registry}" || {
        log "ERROR: failed to label the linked LZ4 1.9.4 library"
        return 40
    }
    log "building lzbench against this run's patched LZ4 1.9.4 shared library"
    make -C "${LZBENCH_DIR}" -j4 BUILD_STATIC=0 DONT_BUILD_DENSITY=1 \
        LZ4_FILES= \
        USER_LDFLAGS="-L${SOURCE_DIR}/lib -Wl,-rpath,${SOURCE_DIR}/lib -llz4" || {
        log "ERROR: failed to build lzbench against the patched LZ4 1.9.4"
        return 40
    }
    [[ -x "${BENCHMARK_BIN}" ]] || {
        log "ERROR: lzbench executable was not created"
        return 40
    }
    ldd "${BENCHMARK_BIN}" | grep -Fq "=> ${SOURCE_DIR}/lib/liblz4.so.1 " || {
        log "ERROR: lzbench is not linked to this run's patched LZ4 shared library"
        return 40
    }
    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf '%s\n' "${actual_version}" > "${PERF_ACTUAL_VERSION_FILE}" || return 40
}
