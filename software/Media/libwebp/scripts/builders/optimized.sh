#!/usr/bin/env bash
# ==============================================================================
# aarch64 lossless optimization build for libwebp 1.2.1.
# ==============================================================================
# The optimized variant is the pinned upstream 1.2.1 release plus exactly one
# patch (patches/libwebp-1.2.1-aarch64-lossless.patch, vendored from the tasks
# repository Test/libwebp @ e2eed0e6).  The patch adds the 64-bit lossless bit
# writer accumulator on aarch64, NEON predictor/subtract-green, palette and
# colour-run kernels, NEON PackRGB/HasAlpha helpers and a fast PNG decode path
# with NEON ARGB conversion.  It is bit exact: the encoded WebP bytes must stay
# identical, so the gain can only come from the code that produces them.
#
# Everything else is identical to the base variant on purpose:
#   * same source archive (same digest), same extraction directory,
#   * same CMake configuration and compiler flags,
#   * same cwebp/dwebp measurement driver, scenarios and sampling contract,
# so a base/optimized comparison differs only by the applied patch.  The patch
# only compiles into NEON code on aarch64; on any other architecture the variant
# builds the upstream stock source through the base builder and records that the
# tuned paths did not take effect, instead of reporting stock code as tuned.
#
# The builder proves the optimization is actually in the artifact before it
# reports success:
#   1. the vendored patch file matches its pinned size and sha256 digest,
#   2. the freshly extracted tree does not already contain the patch markers,
#   3. `patch -p1 --forward --fuzz=0` applies cleanly and leaves no .rej files,
#   4. the patched sources contain every expected marker,
#   5. the installed libwebp.so/cwebp carry the patch-only symbols,
#   6. those symbols really contain NEON instructions,
#   7. a probe encode is written and its input/output digests are recorded, so
#      the encoded bytes can be compared with the stock run's evidence.json.
set -euo pipefail

# Architecture values for the gate and the fallback.  Same mapping as
# normalize_architecture in common.sh, but written without `${1,,}`: the
# non-aarch64 leg runs on the host, and hosts that still ship bash 3.2 (macOS
# /bin/bash) abort on that expansion.  The aarch64-only logic downstream of the
# gate is unchanged and keeps using the shared normalizer.
libwebp_optimized_arch() {
    local value
    value="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
    case "${value}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${value}" ;;
    esac
}

# The tuned leg is aarch64-only: the whole patch sits under
# `#if defined(__AARCH64EL__) && defined(__ARM_NEON)`, so on any other
# architecture the bytes it changes would be dead code.  `is_aarch64` selects
# the tuned leg only when both the requested and the running architecture are
# aarch64; every other combination takes `libwebp_optimized_stock_fallback`,
# which builds the upstream source and records that the tuning is not in effect.
libwebp_optimized_is_aarch64() {
    local host expected
    host="$(libwebp_optimized_arch "$(uname -m)")"
    expected="$(libwebp_optimized_arch "${EXPECTED_ARCH}")"
    if [[ "${expected}" == "aarch64" && "${host}" == "aarch64" ]]; then
        return 0
    fi
    return 1
}

libwebp_optimized_sha256() {
    local path="$1"
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "${path}" | awk '{print $1}'
    else
        shasum -a 256 "${path}" | awk '{print $1}'
    fi
}

# Verify the vendored patch before it is handed to the container.  The case
# directory is mounted read-only, so a drifted patch cannot be repaired at
# runtime -- it has to fail loudly instead.
libwebp_optimized_verify_patch() {
    local path="${LIBWEBP_OPT_PATCH_DIR}/${LIBWEBP_OPT_PATCH_FILE}"
    local bytes actual
    if [[ ! -f "${path}" ]]; then
        log_message "ERROR: the pinned optimization patch is missing: ${path}"
        return 30
    fi
    bytes="$(wc -c <"${path}" | tr -d '[:space:]')"
    if [[ "${bytes}" != "${LIBWEBP_OPT_PATCH_BYTES}" ]]; then
        log_message "ERROR: optimization patch size mismatch: ${path} (${bytes} bytes, expected ${LIBWEBP_OPT_PATCH_BYTES})"
        return 30
    fi
    actual="$(libwebp_optimized_sha256 "${path}")" || return 30
    if [[ "${actual}" != "${LIBWEBP_OPT_PATCH_SHA256}" ]]; then
        log_message "ERROR: optimization patch checksum mismatch: ${path} (${actual}, expected ${LIBWEBP_OPT_PATCH_SHA256})"
        return 30
    fi
    if grep -q $'\r' "${path}"; then
        log_message "ERROR: the optimization patch contains CR characters and cannot be applied as committed: ${path}"
        return 30
    fi
    log_message "verified optimization patch: ${LIBWEBP_OPT_PATCH_FILE} (sha256 ${LIBWEBP_OPT_PATCH_SHA256})"
}

libwebp_optimized_require_container_tools() {
    local missing
    missing="$(libwebp_container_exec bash -c '
        for tool in patch nm objdump cmake cc; do
            command -v "${tool}" >/dev/null 2>&1 || printf "%s " "${tool}"
        done')" || return 30
    if [[ -n "${missing}" ]]; then
        log_message "ERROR: container is missing tools required by the optimized build: ${missing}"
        return 30
    fi
}

# The extracted release must not already contain the patch: that would mean the
# archive is not the pinned 1.2.1 tarball, or a stale patched tree was reused.
libwebp_optimized_assert_pristine() {
    local spec file marker
    for spec in \
        "imageio/pngdec.c:ReadPNGFast" \
        "src/dsp/lossless_enc_neon.c:VectorMismatch_NEON" \
        "src/dsp/alpha_processing_neon.c:PackRGB_NEON" \
        "src/dsp/lossless_common.h:VP8LColorRunLength"; do
        file="${spec%%:*}"
        marker="${spec##*:}"
        if libwebp_container_exec_at "${LIBWEBP_SRC_DIR}" grep -q "${marker}" "${file}"; then
            log_message "ERROR: extracted sources are not pristine: ${file} already defines ${marker}"
            return 40
        fi
    done
    log_message "extracted sources are pristine libwebp ${SOFTWARE_VERSION}"
}

libwebp_optimized_apply_patch() {
    local path="${LIBWEBP_OPT_PATCH_DIR}/${LIBWEBP_OPT_PATCH_FILE}" rejected
    libwebp_container_exec_at "${LIBWEBP_SRC_DIR}" \
        bash -c "sed 's/\\r\$//' '${path}' | patch -p1 --forward --fuzz=0" || {
        log_message "ERROR: failed to apply ${LIBWEBP_OPT_PATCH_FILE} to the extracted sources"
        return 40
    }
    # The task container ships no findutils, so the reject scan uses bash globstar
    # (bash is already required by the patch pipeline above).
    rejected="$(libwebp_container_exec_at "${LIBWEBP_SRC_DIR}" \
        bash -c 'shopt -s globstar nullglob; for f in **/*.rej **/*.orig; do printf "%s\n" "${f}"; done')" || return 40
    if [[ -n "${rejected}" ]]; then
        log_message "ERROR: rejected hunks after applying ${LIBWEBP_OPT_PATCH_FILE}: ${rejected}"
        return 40
    fi
}

# Text-level marker check on the patched tree: proves the hunk content, not just
# the exit status of `patch`.
libwebp_optimized_verify_sources() {
    local spec file marker
    for spec in \
        "imageio/pngdec.c:ReadPNGFast" \
        "imageio/pngdec.c:PNGRowToARGB" \
        "imageio/pngdec.c:PNGUnfilterRows" \
        "src/dsp/alpha_processing_neon.c:PackRGB_NEON" \
        "src/dsp/alpha_processing_neon.c:HasAlpha8b_NEON" \
        "src/dsp/lossless_common.h:VP8LColorRunLength" \
        "src/dsp/lossless_enc_neon.c:VectorMismatch_NEON" \
        "src/dsp/lossless_enc_neon.c:PredictorSub11_NEON" \
        "src/enc/vp8l_enc.c:CopyAndSubtractGreen" \
        "src/enc/vp8l_enc.c:FillPaletteRun" \
        "src/utils/bit_writer_utils.h:defined(__aarch64__)"; do
        file="${spec%%:*}"
        marker="${spec#*:}"
        if ! libwebp_container_exec_at "${LIBWEBP_SRC_DIR}" grep -qF "${marker}" "${file}"; then
            log_message "ERROR: patched source marker is missing: ${file} does not contain '${marker}'"
            return 40
        fi
    done
    log_message "verified optimized source markers in the patched tree"
}

libwebp_optimized_configure_and_build() {
    log_message "configuring and building optimized libwebp ${SOFTWARE_VERSION} (aarch64 lossless patch)"
    # Identical configuration to scripts/builders/base.sh: the base/optimized
    # comparison must not depend on a flag difference.
    libwebp_container_exec cmake -S "${LIBWEBP_SRC_DIR}" -B "${LIBWEBP_BUILD_DIR}" \
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
        -DCMAKE_INSTALL_PREFIX="${LIBWEBP_INSTALL_DIR}" \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_SHARED_LIBS=ON \
        -DCMAKE_C_FLAGS_RELEASE="-O3 -DNDEBUG -ffp-contract=off" \
        -DWEBP_ENABLE_SIMD=ON \
        -DWEBP_USE_THREAD=ON \
        -DWEBP_BUILD_CWEBP=ON \
        -DWEBP_BUILD_DWEBP=ON \
        -DWEBP_BUILD_ANIM_UTILS=OFF \
        -DWEBP_BUILD_GIF2WEBP=OFF \
        -DWEBP_BUILD_IMG2WEBP=OFF \
        -DWEBP_BUILD_VWEBP=OFF \
        -DWEBP_BUILD_WEBPINFO=OFF \
        -DWEBP_BUILD_WEBPMUX=OFF \
        -DWEBP_BUILD_EXTRAS=OFF || return 40
    libwebp_container_exec cmake --build "${LIBWEBP_BUILD_DIR}" \
        --parallel "${LIBWEBP_BUILD_JOBS}" || return 40
    libwebp_container_exec cmake --install "${LIBWEBP_BUILD_DIR}" || return 40
}

# The patch-only symbols are address-taken function pointers assigned in
# VP8LEncDspInitNEON/WebPInitAlphaProcessingNEON and the libpng row callback, so
# they survive -O3 and exist only in the patched build.
# gcc renames and splits static kernels at -O3 (`name.constprop.0`,
# `name.part.0`), so every symbol beginning with the fragment is collected and
# the richest body decides; a cold wrapper alone must not look like a scalar
# fallback.
libwebp_optimized_symbol_candidates() {
    local dump="$1" name="$2"
    grep -oE "[[:space:]]${name}([.][^[:space:]]*)?\$" <<<"${dump}" |
        tr -d '[:space:]' | sort -u
}

# Count vector-register operands instead of NEON mnemonics: AArch64 objdump
# prints them as `v0.16b`, and plain loads/stores spell the same register as
# `q0`/`d0`, so all three forms count (`ld1`, `st1`, `tbl`, `ldr q0`, ...).
libwebp_optimized_vector_ops() {
    grep -cE '\b(v[0-9]+\.[0-9]+[bhsd]|q[0-9]+|d[0-9]+)\b' <<<"$1" || true
}

# Disassemble the whole binary and cut bodies out by label instead of using
# `objdump --disassemble=<sym>`, which prints nothing when the symbol has no size
# entry and once made a compiled NEON path look like a scalar stub.
libwebp_optimized_dump_disassembly() {
    libwebp_container_exec objdump -d "$1" >"$2" || return 1
    [[ -s "$2" ]]
}

libwebp_optimized_symbol_body() {
    awk -v label="<$2>:" 'index($0, label) > 0 { inside = 1 } inside && /^$/ { exit } inside' "$1"
}

libwebp_optimized_require_vector_work() {
    local disassembly="$1" dump="$2" name="$3" minimum="$4"
    local candidate body ops best=0 found=0
    while IFS= read -r candidate; do
        [[ -n "${candidate}" ]] || continue
        found=1
        body="$(libwebp_optimized_symbol_body "${disassembly}" "${candidate}")"
        [[ -n "${body}" ]] || continue
        ops="$(libwebp_optimized_vector_ops "${body}")"
        if [[ "${ops}" -gt "${best}" ]]; then
            best="${ops}"
        fi
    done <<<"$(libwebp_optimized_symbol_candidates "${dump}" "${name}")"
    if [[ "${found}" -eq 0 ]]; then
        log_message "ERROR: ${name} is missing from the optimized artifact"
        return 40
    fi
    if [[ "${best}" -lt "${minimum}" ]]; then
        log_message "ERROR: ${name} uses only ${best} vector operands (minimum ${minimum}); the NEON path did not compile"
        return 40
    fi
    log_message "verified ${name}: ${best} vector operands"
}

libwebp_optimized_verify_generated_code() {
    local library="${LIBWEBP_INSTALL_DIR}/lib/libwebp.so"
    local cwebp="${LIBWEBP_INSTALL_DIR}/bin/cwebp"
    local library_symbols cwebp_symbols symbol
    local library_dis="${PERF_WORK_DIR}/libwebp-disassembly.txt"
    local cwebp_dis="${PERF_WORK_DIR}/cwebp-disassembly.txt"
    local -a required=(
        PackRGB_NEON
        HasAlpha8b_NEON
        VectorMismatch_NEON
        PredictorSub0_NEON
        PredictorSub1_NEON
        PredictorSub2_NEON
        PredictorSub11_NEON
    )
    library_symbols="$(libwebp_container_exec nm -a --defined-only "${library}")" || {
        log_message "ERROR: cannot read symbols from ${library}"
        return 40
    }
    for symbol in "${required[@]}"; do
        if [[ -z "$(libwebp_optimized_symbol_candidates "${library_symbols}" "${symbol}")" ]]; then
            log_message "ERROR: the optimized artifact is missing the patch symbol ${symbol} in ${library}"
            return 40
        fi
    done
    # The PNG fast-decode helpers are static and get inlined into ReadPNG at -O3;
    # what must survive is the address-taken row callback, and it must still carry
    # the NEON channel swap (vqtbl1q -> `tbl` against a vector register).
    cwebp_symbols="$(libwebp_container_exec nm -a --defined-only "${cwebp}")" || {
        log_message "ERROR: cannot read symbols from ${cwebp}"
        return 40
    }
    if [[ -z "$(libwebp_optimized_symbol_candidates "${cwebp_symbols}" "PNGRowToARGB")" ]]; then
        log_message "ERROR: ${cwebp} does not carry the patched PNG row callback (PNGRowToARGB)"
        return 40
    fi
    libwebp_optimized_dump_disassembly "${library}" "${library_dis}" || {
        log_message "ERROR: cannot disassemble ${library}"
        return 40
    }
    libwebp_optimized_dump_disassembly "${cwebp}" "${cwebp_dis}" || {
        log_message "ERROR: cannot disassemble ${cwebp}"
        return 40
    }
    for symbol in PackRGB_NEON VectorMismatch_NEON PredictorSub11_NEON; do
        libwebp_optimized_require_vector_work "${library_dis}" "${library_symbols}" "${symbol}" 4 || return $?
    done
    libwebp_optimized_require_vector_work "${cwebp_dis}" "${cwebp_symbols}" "PNGRowToARGB" 2 || return $?
    log_message "verified optimized artifact: patch symbols, NEON ARGB row callback and NEON kernels"
}

libwebp_optimized_stamp_variant() {
    # `docker exec` attaches no stdin by default, so the marker is written with a
    # shell redirection (a pipe into `tee` would silently create an empty file
    # and the harness would report the stock source mode).
    libwebp_container_exec sh -c \
        "printf '%s\n' '${LIBWEBP_OPT_SOURCE_MODE}' > '${LIBWEBP_INSTALL_DIR}/${LIBWEBP_OPT_VARIANT_MARKER}'" || {
        log_message "ERROR: cannot stamp the variant marker into ${LIBWEBP_INSTALL_DIR}"
        return 40
    }
    local stamped
    stamped="$(libwebp_container_exec cat "${LIBWEBP_INSTALL_DIR}/${LIBWEBP_OPT_VARIANT_MARKER}" | tr -d '\n')" || {
        log_message "ERROR: cannot read back the variant marker from ${LIBWEBP_INSTALL_DIR}"
        return 40
    }
    if [[ "${stamped}" != "${LIBWEBP_OPT_SOURCE_MODE}" ]]; then
        log_message "ERROR: the variant marker holds '${stamped}' instead of '${LIBWEBP_OPT_SOURCE_MODE}'"
        return 40
    fi
}

# Probe encode on the deterministic dashboard PNG.  The recorded digests are the
# audit trail for "the encoded bytes are identical to the stock build": the
# input digest is shared with the measured scenarios, and the output digest can
# be compared with the stock run's evidence.json output_sha256.
libwebp_optimized_probe() {
    local png="${LIBWEBP_BENCH_DIR}/dashboard.png"
    local webp="${LIBWEBP_BENCH_DIR}/probe-optimized.webp"
    local input_digest output_digest bytes
    libwebp_container_exec mkdir -p "${LIBWEBP_BENCH_DIR}" || return 40
    libwebp_container_exec env PYTHONDONTWRITEBYTECODE=1 \
        python3 "${SCRIPT_DIR}/scripts/harness/generate_inputs.py" "${LIBWEBP_BENCH_DIR}" >/dev/null || {
        log_message "ERROR: cannot generate the probe input PNGs in ${LIBWEBP_BENCH_DIR}"
        return 40
    }
    libwebp_container_exec env LD_LIBRARY_PATH="${LIBWEBP_INSTALL_DIR}/lib" \
        "${LIBWEBP_INSTALL_DIR}/bin/cwebp" -quiet -lossless -z 0 -exact -mt \
        "${png}" -o "${webp}" || {
        log_message "ERROR: the probe encode failed with the optimized cwebp"
        return 40
    }
    input_digest="$(libwebp_container_exec sha256sum "${png}" | awk '{print $1}')" || return 40
    output_digest="$(libwebp_container_exec sha256sum "${webp}" | awk '{print $1}')" || return 40
    bytes="$(libwebp_container_exec stat -c %s "${webp}")" || return 40
    if [[ ! "${input_digest}" =~ ^[0-9a-f]{64}$ || ! "${output_digest}" =~ ^[0-9a-f]{64}$ ]]; then
        log_message "ERROR: the probe encode did not produce usable digests (${input_digest} / ${output_digest})"
        return 40
    fi
    LIBWEBP_OPT_PROBE_INPUT_SHA256="${input_digest}"
    LIBWEBP_OPT_PROBE_OUTPUT_SHA256="${output_digest}"
    LIBWEBP_OPT_PROBE_OUTPUT_BYTES="${bytes}"
    export LIBWEBP_OPT_PROBE_INPUT_SHA256 LIBWEBP_OPT_PROBE_OUTPUT_SHA256 LIBWEBP_OPT_PROBE_OUTPUT_BYTES
    log_message "probe encode: ${webp} (${bytes} bytes, sha256 ${output_digest})"
}

# build_variant.json of the optimized variant additionally records the patch
# provenance and the probe digests, so a run can be audited without the log.
# The "parameters" block is part of the framework contract: the permanent
# history step reads parameters.build_variant.variant and refuses an optimized
# run whose declaration is missing or different.
libwebp_optimized_write_build_variant() {
    local payload
    payload="$(printf '{"variant":"%s","software":"%s","version":"%s","architecture":"%s","source_archive":"%s","source_sha256":"%s","container_image":"%s","source_mode":"%s","optimization":{"kind":"aarch64-lossless-neon","patch":"%s","patch_sha256":"%s","patch_bytes":"%s","provenance":"tasks Test/libwebp @ e2eed0e6 (2026-11-30)","configure":"identical to the base variant"},"parameters":{"variant":"%s","patched":true,"source_mode":"%s","patch":"%s","patch_sha256":"%s","warmups":%s,"samples":%s,"statistic":"%s","scenarios":2,"encoder_options":["-lossless","-z","0","-exact","-mt"]},"probe":{"input_sha256":"%s","output_sha256":"%s","output_bytes":"%s"}}\n' \
        "${PERF_VARIANT}" "${SOFTWARE_NAME}" "${SOFTWARE_VERSION}" \
        "$(normalize_architecture "${EXPECTED_ARCH}")" \
        "${LIBWEBP_ARCHIVE_NAME}" "${LIBWEBP_ARCHIVE_SHA256}" "${LIBWEBP_CONTAINER_IMAGE:-unknown}" \
        "${LIBWEBP_OPT_SOURCE_MODE}" \
        "${LIBWEBP_OPT_PATCH_FILE}" "${LIBWEBP_OPT_PATCH_SHA256}" "${LIBWEBP_OPT_PATCH_BYTES}" \
        "${PERF_VARIANT}" "${LIBWEBP_OPT_SOURCE_MODE}" "${LIBWEBP_OPT_PATCH_FILE}" \
        "${LIBWEBP_OPT_PATCH_SHA256}" "${LIBWEBP_WARMUPS}" "${LIBWEBP_SAMPLES}" \
        "${LIBWEBP_STATISTIC}" \
        "${LIBWEBP_OPT_PROBE_INPUT_SHA256}" "${LIBWEBP_OPT_PROBE_OUTPUT_SHA256}" \
        "${LIBWEBP_OPT_PROBE_OUTPUT_BYTES}")"
    printf '%s' "${payload}" >"${RESULTS_DIR}/build_variant.json" || return 30
    log_message "recorded build variant: ${PERF_VARIANT} (${LIBWEBP_OPT_SOURCE_MODE})"
}

# Non-aarch64 fallback: build the same pinned upstream 1.2.1 sources with the
# base builder, then declare the provenance explicitly.  The tuned result and the
# fallback result must stay distinguishable, because the variant name alone
# ("optimized") no longer implies that the patch is in the artifact.
libwebp_optimized_stock_fallback() {
    local host expected
    host="$(libwebp_optimized_arch "$(uname -m)")"
    expected="$(libwebp_optimized_arch "${EXPECTED_ARCH}")"
    log_message "NOTICE: the libwebp lossless NEON patch is aarch64-only" \
        "(EXPECTED_ARCH=${expected}, host=${host}); building the upstream stock source for this run"

    # dispatch.sh sources base.sh before optimized.sh, so build_libwebp_base is
    # already defined here; sourcing it again would only re-run the helpers.
    if ! command -v python3 >/dev/null 2>&1; then
        log_message "ERROR: the non-aarch64 fallback records build_variant.json with python3, which is missing on this host"
        return 30
    fi

    build_libwebp_base || return $?

    # build_libwebp_base ends with write_build_variant(), which drops a plain
    # base-shaped document under the "optimized" variant name.  Rewrite it after
    # the build so a fallback run can never be read as a tuned one.
    # argv: <target> <architecture> <version> <run_id> <archive> <archive_sha256> <image>
    python3 - "${RESULTS_DIR}/build_variant.json" \
        "${expected}" \
        "${SOFTWARE_VERSION}" "${PERF_RUN_ID}" \
        "${LIBWEBP_ARCHIVE_NAME}" "${LIBWEBP_ARCHIVE_SHA256}" \
        "${LIBWEBP_CONTAINER_IMAGE:-unknown}" <<'PY' || return 30
import json
import os
import sys

target, architecture, version, run_id, archive, archive_sha256, image = sys.argv[1:8]

document = {
    "variant": "optimized",
    "software": "libwebp",
    "version": version,
    "architecture": architecture,
    "run_id": run_id,
    "source_archive": archive,
    "source_sha256": archive_sha256,
    "container_image": image,
    "source": {"mode": "upstream-stock"},
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": (
            "the libwebp lossless NEON patch is guarded by __AARCH64EL__/__ARM_NEON; "
            "x86_64 builds the upstream stock source"
        ),
    },
    "parameters": {"variant": "optimized", "patched": False},
}

# Rewrite in place atomically: a reader must never see half a document while the
# base builder's version is being replaced.
with open(target + ".tmp", "w", encoding="utf-8") as handle:
    json.dump(document, handle, ensure_ascii=False, sort_keys=True, indent=2)
    handle.write("\n")
os.replace(target + ".tmp", target)
PY

    log_message "recorded build variant: optimized (upstream stock source, tuned paths not in effect)"
}

build_libwebp_optimized() {
    if ! libwebp_optimized_is_aarch64; then
        libwebp_optimized_stock_fallback || return $?
        return 0
    fi
    initialize_runtime || return $?
    check_architecture || return $?
    libwebp_require_host_tools || return $?
    libwebp_optimized_verify_patch || return $?

    log_message "fetching the pinned libwebp ${SOFTWARE_VERSION} source archive"
    libwebp_fetch_archive || return $?

    start_libwebp_container || return $?

    log_message "installing build dependencies inside the container"
    # patch/binutils are needed to apply the optimization and to inspect the
    # artifact; they are not part of the stock build's dependency set.
    libwebp_container_exec_root dnf -y --setopt=install_weak_deps=False \
        --setopt=tsflags=noscripts install "${LIBWEBP_CONTAINER_DEPS[@]}" \
        patch binutils || return 30
    libwebp_optimized_require_container_tools || return $?

    log_message "extracting ${LIBWEBP_ARCHIVE_NAME} inside the container"
    libwebp_container_exec mkdir -p "${LIBWEBP_SRC_DIR}" || return 40
    libwebp_container_exec tar -xzf "${LIBWEBP_ARCHIVE_PATH}" \
        --strip-components=1 -C "${LIBWEBP_SRC_DIR}" || return 40

    libwebp_optimized_assert_pristine || return $?
    log_message "applying ${LIBWEBP_OPT_PATCH_FILE} inside the container"
    libwebp_optimized_apply_patch || return $?
    libwebp_optimized_verify_sources || return $?

    libwebp_optimized_configure_and_build || return $?

    libwebp_verify_runtime_payload || return $?
    libwebp_optimized_verify_generated_code || return $?
    libwebp_optimized_stamp_variant || return $?
    libwebp_optimized_probe || return $?

    write_actual_version || return $?
    libwebp_optimized_write_build_variant || return $?
    log_message "optimized libwebp ${SOFTWARE_VERSION} (aarch64 lossless) build completed"
}
