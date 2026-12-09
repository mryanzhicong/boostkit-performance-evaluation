#!/usr/bin/env bash
# Optimized build: libavif 0.9.3 and AOM 3.2.0 with the two AArch64-only patches
# published by the reference material (Test/libavif --arm-opt).  Both patches are
# vendored under patches/ and pinned by size and SHA-256; a missing or mismatching
# patch fails this build instead of publishing the unpatched trees as
# "optimized".
#
#   libavif-0.9.3-aarch64-rgb8-yuv420-png-fast-read.patch
#       apps/shared/avifpng.c  8-bit RGB PNG rows are read as three channels
#                              instead of RGBA for an 8-bit BT.601 YUV420 target.
#       src/reformat.c         NEON RGB8 -> YUV420 kernel; the scalar rows of that
#                              conversion are skipped whenever it applies.
#   aom-3.2.0-aarch64-lifecycle-deblock.patch
#       aom_dsp/aom_dsp_rtcd_defs.pl, aom_dsp/arm/loopfilter_neon.c
#                              NEON *_dual loop filters replace the scalar
#                              fallbacks used by the realtime luma deblocking.
#       aom_mem/aom_mem.{c,h}, aom_scale/generic/yv12config.c,
#       av1/common/alloccommon.c, av1/common/av1_common_int.h
#                              large zeroed buffers come from calloc/mmap and the
#                              redundant mode-info clear is skipped.
#
# Both patches are guarded by __aarch64__ / __ARM_NEON, so on every other
# architecture their hunks compile to nothing and the tuned code paths do not
# exist.  That case does not fail: it builds the upstream stock source through
# the base builder and records the stock provenance in build_variant.json.  An
# "optimized" label on untuned binaries would be a lie, and so would silently
# publishing a base result under the optimized name; the NOTICE plus the
# provenance fields are what keeps the two apart.  See the
# "x86_64（及其他非 aarch64）上的行为" section of README.optimize.md.
source "$(dirname "${BASH_SOURCE[0]}")/base.sh"

libavif_optimized_is_aarch64() {
    # 0 when the tuned path applies, 1 when only the stock source can be built.
    local arch
    arch="$(printf '%s' "${EXPECTED_ARCH}" | tr '[:upper:]' '[:lower:]')"
    case "${arch}" in
        aarch64|arm64) return 0 ;;
    esac
    return 1
}

libavif_optimized_stock_fallback() {
    log_message "NOTICE: both reference patches are aarch64-only (__aarch64__/__ARM_NEON guarded); this ${EXPECTED_ARCH} target builds the upstream stock libavif ${SOFTWARE_VERSION} + AOM ${AOM_VERSION} source, so the arm-opt tuning does not take effect"
    # dispatch.sh sources base.sh as well, so build_libavif_base is defined
    # either way; the source above keeps this file usable on its own.
    build_libavif_base || return $?
    mkdir -p "${RESULTS_DIR}" || return 30
    # build_libavif_base already wrote a base-shaped build_variant.json that
    # reports PERF_VARIANT ("optimized"); replace it with explicit stock
    # provenance so no reader can mistake these binaries for the tuned ones.
    python3 - "${RESULTS_DIR}/build_variant.json" \
        "software=${SOFTWARE_NAME}" \
        "version=${SOFTWARE_VERSION}" \
        "aom_version=${AOM_VERSION}" \
        "architecture=${EXPECTED_ARCH}" \
        "run_id=${PERF_RUN_ID}" \
        "container_image=${LIBAVIF_CONTAINER_IMAGE:-unknown}" \
        "actual_version=$(cat "${PERF_ACTUAL_VERSION_FILE}" 2>/dev/null || true)" \
        "libavif_archive_sha256=${LIBAVIF_ARCHIVE_SHA256}" \
        "aom_archive_sha256=${AOM_ARCHIVE_SHA256}" \
        "libavif_patch_file=${LIBAVIF_OPT_LIBAVIF_PATCH_FILE}" \
        "aom_patch_file=${LIBAVIF_OPT_AOM_PATCH_FILE}" \
        "warmups=${LIBAVIF_WARMUPS}" \
        "samples=${LIBAVIF_SAMPLES}" \
        "statistic=${LIBAVIF_STATISTIC}" <<'PY' || return 30
import json
import sys

path = sys.argv[1]
values = dict(argument.split("=", 1) for argument in sys.argv[2:])


def text(name: str, default: str = "") -> str:
    return values.get(name, default) or default


def number(name: str) -> int:
    try:
        return int(text(name, "0"))
    except ValueError:
        return 0


version = text("version")
aom_version = text("aom_version")
architecture = text("architecture")

document = {
    "variant": "optimized",
    "software": text("software", "libavif"),
    "version": version,
    "codec": "aom",
    "codec_version": aom_version,
    "architecture": architecture,
    "run_id": text("run_id"),
    "container_image": text("container_image", "unknown"),
    "actual_version": text("actual_version"),
    "source": {
        "mode": "upstream-stock",
        "builder": "scripts/builders/base.sh::build_libavif_base",
        "upstream": "libavif-" + version,
        "aom": "aom-" + aom_version,
        "libavif_archive_sha256": text("libavif_archive_sha256"),
        "aom_archive_sha256": text("aom_archive_sha256"),
    },
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": "both libavif/aom patches are aarch64-only; x86_64 builds the upstream stock source",
        "patches": [
            {
                "file": text("libavif_patch_file"),
                "applies_to": "libavif-" + version,
                "architecture_guard": "__aarch64__ && __ARM_NEON",
                "applied": False,
            },
            {
                "file": text("aom_patch_file"),
                "applies_to": "aom-" + aom_version,
                "architecture_guard": "__aarch64__ && __ARM_NEON",
                "applied": False,
            },
        ],
    },
    "toolchain": {
        "aom_c_flags": "-Ofast -ffp-contract=off -fPIC",
        "libavif_c_flags": "-O3 -ffp-contract=off",
        "build_type": "Release",
    },
    "parameters": {
        "variant": "optimized",
        "patched": False,
        "source_mode": "upstream-stock",
        "warmups": number("warmups"),
        "samples": number("samples"),
        "statistic": text("statistic", "mean"),
    },
}

with open(path, "w", encoding="utf-8") as stream:
    json.dump(document, stream, ensure_ascii=False, indent=2, sort_keys=True)
    stream.write("\n")
print(f"recorded build variant: optimized (upstream stock on {architecture})")
PY
    log_message "recorded build variant: optimized (upstream stock sources; arm-opt tuning not applied on ${EXPECTED_ARCH})"
}

libavif_optimized_verify_patch() {
    local file="$1" expected_sha="$2" expected_bytes="$3"
    local path="${LIBAVIF_OPT_PATCH_DIR}/${file}" bytes actual
    if [[ ! -f "${path}" ]]; then
        log_message "ERROR: the vendored optimized patch is missing: ${path}"
        log_message "       the optimized build needs it and never falls back to the base tree"
        return 30
    fi
    bytes="$(wc -c < "${path}" | tr -d '[:space:]')"
    if [[ "${bytes}" != "${expected_bytes}" ]]; then
        log_message "ERROR: ${file} is ${bytes} bytes, the pinned size is ${expected_bytes}"
        return 30
    fi
    actual="$(sha256sum "${path}" | cut -d' ' -f1)"
    if [[ "${actual}" != "${expected_sha}" ]]; then
        log_message "ERROR: ${file} sha256 ${actual} does not match the pinned ${expected_sha}"
        return 30
    fi
    log_message "patch provenance: ${file} (${bytes} bytes, sha256 ${actual})"
}

libavif_optimized_verify_patches() {
    libavif_optimized_verify_patch "${LIBAVIF_OPT_AOM_PATCH_FILE}" \
        "${LIBAVIF_OPT_AOM_PATCH_SHA256}" "${LIBAVIF_OPT_AOM_PATCH_BYTES}" || return $?
    libavif_optimized_verify_patch "${LIBAVIF_OPT_LIBAVIF_PATCH_FILE}" \
        "${LIBAVIF_OPT_LIBAVIF_PATCH_SHA256}" "${LIBAVIF_OPT_LIBAVIF_PATCH_BYTES}" || return $?
}

libavif_optimized_require_container_tools() {
    libavif_container_exec bash -c '
        for tool in patch nm objdump; do
            command -v "${tool}" >/dev/null || { echo "ERROR: ${tool} is unavailable in the container" >&2; exit 1; }
        done
    ' || {
        log_message "ERROR: patch and binutils are required to build and prove the optimized variant"
        return 30
    }
}

libavif_optimized_assert_pristine() {
    # The patches must be applied to the pristine archives, never twice.
    libavif_container_exec bash -c '
        set -e
        if grep -q "avifRGB8ToYUV420NEON" "$1/src/reformat.c"; then
            echo "ERROR: the libavif tree already carries the AArch64 patch" >&2
            exit 1
        fi
        if grep -q "aom_memalign_zeroed" "$2/aom_mem/aom_mem.c"; then
            echo "ERROR: the AOM tree already carries the AArch64 patch" >&2
            exit 1
        fi
    ' _ "${LIBAVIF_SRC_DIR}" "${AOM_SRC_DIR}" || return 40
}

libavif_optimized_apply_patch() {
    local directory="$1" file="$2" label="$3"
    local patch_path="${LIBAVIF_OPT_PATCH_DIR}/${file}"
    log_message "applying ${file} to the pristine ${label} tree"
    # Same application the reference build_install_arm_opt.sh performs: strip CR
    # characters, refuse fuzz and refuse already-applied hunks.
    libavif_container_exec bash -c '
        set -o pipefail
        cd "$1" || exit 90
        sed "s/\r$//" "$2" | patch -p1 --forward --fuzz=0
    ' _ "${directory}" "${patch_path}" || {
        log_message "ERROR: ${file} does not apply cleanly to ${label}"
        return 40
    }
    libavif_container_exec bash -c '
        set -e
        rejected="$(find "$1" -name "*.rej" -print -quit)"
        [ -z "${rejected}" ] || { echo "ERROR: patch left rejected hunks: ${rejected}" >&2; exit 1; }
    ' _ "${directory}" || return 40
}

libavif_optimized_verify_sources() {
    libavif_container_exec bash -c '
        set -e
        grep -q "avifRGB8ToYUV420NEON" "$1/src/reformat.c" || { echo "ERROR: the NEON reformat kernel is missing" >&2; exit 1; }
        grep -q "firstScalarRow" "$1/src/reformat.c" || { echo "ERROR: the scalar fallback hook is missing" >&2; exit 1; }
        grep -q "useRGB" "$1/apps/shared/avifpng.c" || { echo "ERROR: the RGB8 PNG read path is missing" >&2; exit 1; }
        grep -q "DEFINE_LPF_HORIZONTAL_DUAL(aom_lpf_horizontal_4)" "$2/aom_dsp/arm/loopfilter_neon.c" || { echo "ERROR: the NEON horizontal dual loop filters are missing" >&2; exit 1; }
        grep -q "DEFINE_LPF_VERTICAL_DUAL(aom_lpf_vertical_4)" "$2/aom_dsp/arm/loopfilter_neon.c" || { echo "ERROR: the NEON vertical dual loop filters are missing" >&2; exit 1; }
        grep -q "sse2 neon" "$2/aom_dsp/aom_dsp_rtcd_defs.pl" || { echo "ERROR: the RTCD defs do not offer the NEON dual loop filters" >&2; exit 1; }
        grep -q "aom_memalign_zeroed" "$2/aom_mem/aom_mem.c" || { echo "ERROR: the zeroed allocation helper is missing" >&2; exit 1; }
        grep -q "mi_buffers_fresh" "$2/av1/common/alloccommon.c" || { echo "ERROR: the mode-info reuse check is missing" >&2; exit 1; }
    ' _ "${LIBAVIF_SRC_DIR}" "${AOM_SRC_DIR}" || {
        log_message "ERROR: the patched sources are missing expected markers"
        return 40
    }
    log_message "patched sources carry every expected aarch64 marker"
}

libavif_optimized_build_aom() {
    log_message "building patched AOM ${AOM_VERSION}"
    libavif_container_exec cmake -S "${AOM_SRC_DIR}" -B "${AOM_BUILD_DIR}" \
        -DCMAKE_INSTALL_PREFIX="${LIBAVIF_INSTALL_DIR}" \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DBUILD_SHARED_LIBS=ON \
        -DENABLE_TESTS=OFF -DENABLE_EXAMPLES=OFF -DENABLE_DOCS=OFF \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_C_FLAGS="-Ofast -ffp-contract=off -fPIC" \
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5 || return 40
    libavif_container_exec cmake --build "${AOM_BUILD_DIR}" --target aom \
        --parallel "${LIBAVIF_BUILD_JOBS}" || return 40
    libavif_container_exec cmake --build "${AOM_BUILD_DIR}" --target aom_static \
        --parallel "${LIBAVIF_BUILD_JOBS}" || return 40
    libavif_container_exec cmake --build "${AOM_BUILD_DIR}" --target aom_pc \
        --parallel "${LIBAVIF_BUILD_JOBS}" || return 40
    libavif_container_exec cmake --install "${AOM_BUILD_DIR}" || return 40
}

libavif_optimized_build_libavif() {
    log_message "building patched libavif ${SOFTWARE_VERSION}"
    libavif_container_exec env PKG_CONFIG_PATH="${LIBAVIF_INSTALL_DIR}/lib/pkgconfig" \
        cmake -S "${LIBAVIF_SRC_DIR}" -B "${LIBAVIF_BUILD_DIR}" \
        -DCMAKE_INSTALL_PREFIX="${LIBAVIF_INSTALL_DIR}" \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DBUILD_SHARED_LIBS=ON \
        -DAVIF_CODEC_AOM=ON -DAVIF_CODEC_DAV1D=OFF \
        -DAVIF_CODEC_LIBGAV1=OFF -DAVIF_CODEC_RAV1E=OFF -DAVIF_CODEC_SVT=OFF \
        -DAVIF_BUILD_APPS=ON -DAVIF_BUILD_EXAMPLES=OFF \
        -DCMAKE_BUILD_TYPE=Release \
        -DAOM_INCLUDE_DIR="${LIBAVIF_INSTALL_DIR}/include" \
        -DAOM_LIBRARY="${LIBAVIF_INSTALL_DIR}/lib/libaom.so" \
        -DCMAKE_C_FLAGS="-O3 -ffp-contract=off" \
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5 || return 40
    libavif_container_exec cmake --build "${LIBAVIF_BUILD_DIR}" \
        --parallel "${LIBAVIF_BUILD_JOBS}" || return 40
    libavif_container_exec cmake --install "${LIBAVIF_BUILD_DIR}" || return 40
}

libavif_optimized_verify_generated_code() {
    # Source greps alone would not prove that the patched code reached the build.
    libavif_container_exec bash -c '
        set -e
        header="$(find "$1" -name aom_dsp_rtcd.h -print -quit)"
        [ -n "${header}" ] || { echo "ERROR: aom_dsp_rtcd.h was not generated" >&2; exit 1; }
        for direction in horizontal vertical; do
            for taps in 4 6 8 14; do
                grep -q "aom_lpf_${direction}_${taps}_dual_neon" "${header}" \
                    || { echo "ERROR: rtcd does not select aom_lpf_${direction}_${taps}_dual_neon" >&2; exit 1; }
            done
        done
    ' _ "${AOM_BUILD_DIR}" || {
        log_message "ERROR: the generated AOM RTCD header does not select the NEON dual loop filters"
        return 40
    }
    libavif_container_exec bash -c '
        set -e
        archive="$(find "$1" -maxdepth 2 -name libaom.a -print -quit)"
        [ -n "${archive}" ] || { echo "ERROR: libaom.a was not produced" >&2; exit 1; }
        for symbol in aom_lpf_vertical_14_dual_neon aom_lpf_horizontal_4_dual_neon aom_memalign_zeroed; do
            nm "${archive}" | grep -qE "[Tt] ${symbol}$" \
                || { echo "ERROR: ${symbol} is missing from libaom.a" >&2; exit 1; }
        done
    ' _ "${AOM_BUILD_DIR}" || {
        log_message "ERROR: the patched AOM objects are not in libaom.a"
        return 40
    }
    libavif_container_exec bash -c '
        set -e
        object="$(find "$1" -name reformat.c.o -print -quit)"
        [ -n "${object}" ] || { echo "ERROR: reformat.c.o was not produced" >&2; exit 1; }
        objdump -d "${object}" | grep -qE "[[:space:]]ld3[[:space:]]" \
            || { echo "ERROR: the NEON RGB8 loader is absent from reformat.c.o" >&2; exit 1; }
    ' _ "${LIBAVIF_BUILD_DIR}" || {
        log_message "ERROR: the compiled reformat object does not contain the NEON RGB8 loader"
        return 40
    }
    log_message "generated code verified: 8 NEON dual filters, libaom.a symbols, NEON RGB8 loader"
}

libavif_optimized_run_probe() {
    local probe_dir="${PERF_WORK_DIR}/opt-probe"
    local install="${LIBAVIF_INSTALL_DIR}"
    local encoder="${install}/bin/avifenc" decoder="${install}/bin/avifdec"
    local first="" second=""
    mkdir -p "${probe_dir}" || return $?
    log_message "probe: generating a deterministic 1920x1080 8-bit RGB PNG"
    if ! python3 - "${probe_dir}/probe.png" <<'PY'
import struct
import sys
import zlib

width, height = 1920, 1080

ramp = bytearray(width * 3)
for x in range(width):
    level = (x * 255) // (width - 1)
    ramp[x * 3] = level
    ramp[x * 3 + 2] = 255 - level

rows = bytearray()
for y in range(height):
    row = bytearray(ramp)
    row[1::3] = bytes([(y * 255) // (height - 1)]) * width
    rows += b"\x00" + row


def chunk(tag: bytes, payload: bytes) -> bytes:
    return (
        struct.pack(">I", len(payload))
        + tag
        + payload
        + struct.pack(">I", zlib.crc32(tag + payload) & 0xFFFFFFFF)
    )


header = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)  # colour type 2: RGB
document = (
    b"\x89PNG\r\n\x1a\n"
    + chunk(b"IHDR", header)
    + chunk(b"IDAT", zlib.compress(bytes(rows), 6))
    + chunk(b"IEND", b"")
)
with open(sys.argv[1], "wb") as stream:
    stream.write(document)
print(f"probe image: {sys.argv[1]} ({len(document)} bytes)")
PY
    then
        log_message "ERROR: the probe image could not be generated"
        return 40
    fi
    libavif_container_exec env LD_LIBRARY_PATH="${install}/lib" "${encoder}" \
        --codec aom --yuv 420 --speed 8 --jobs 8 --min 32 --max 32 \
        --tilerowslog2 0 --tilecolslog2 2 \
        "${probe_dir}/probe.png" "${probe_dir}/first.avif" > "${probe_dir}/encode-first.log" 2>&1 || {
        log_message "ERROR: the patched avifenc failed on the 1920x1080 RGB probe image"
        return 40
    }
    libavif_container_exec env LD_LIBRARY_PATH="${install}/lib" "${encoder}" \
        --codec aom --yuv 420 --speed 8 --jobs 8 --min 32 --max 32 \
        --tilerowslog2 0 --tilecolslog2 2 \
        "${probe_dir}/probe.png" "${probe_dir}/second.avif" > "${probe_dir}/encode-second.log" 2>&1 || {
        log_message "ERROR: the second probe encode failed"
        return 40
    }
    first="$(libavif_container_exec sha256sum "${probe_dir}/first.avif" | cut -d' ' -f1)"
    second="$(libavif_container_exec sha256sum "${probe_dir}/second.avif" | cut -d' ' -f1)"
    if [[ -z "${first}" || "${first}" != "${second}" ]]; then
        log_message "ERROR: two identical probe encodes produced different bitstreams (${first} vs ${second})"
        return 40
    fi
    libavif_container_exec env LD_LIBRARY_PATH="${install}/lib" "${decoder}" --ignore-icc \
        "${probe_dir}/first.avif" "${probe_dir}/first.y4m" > "${probe_dir}/decode.log" 2>&1 || {
        log_message "ERROR: the patched avifdec could not decode the probe bitstream"
        return 40
    }
    libavif_container_exec bash -c '
        set -e
        [ -s "$1" ] || { echo "ERROR: the probe decode produced an empty y4m" >&2; exit 1; }
        head -c 9 "$1" | grep -q YUV4MPEG2 || { echo "ERROR: the probe decode is not a Y4M stream" >&2; exit 1; }
    ' _ "${probe_dir}/first.y4m" || return 40
    LIBAVIF_OPT_PROBE_SHA256="${first}"
    export LIBAVIF_OPT_PROBE_SHA256
    log_message "probe: patched avifenc encodes the RGB image reproducibly (sha256 ${first}) and avifdec decodes it"
}

libavif_optimized_write_build_variant() {
    local cc_version
    cc_version="$(libavif_container_exec bash -c 'cc --version 2>/dev/null | head -n 1')" || cc_version="unknown"
    LIBAVIF_OPT_CC_VERSION="${cc_version:-unknown}"
    export LIBAVIF_OPT_CC_VERSION
    python3 - "${RESULTS_DIR}/build_variant.json" <<'PY' || return 30
import json
import os
import sys


def env(name: str, default: str = "") -> str:
    return os.environ.get(name, default) or default


actual_version = ""
version_file = env("PERF_ACTUAL_VERSION_FILE")
if version_file:
    try:
        with open(version_file, encoding="utf-8") as stream:
            actual_version = stream.read().strip()
    except OSError:
        actual_version = ""

document = {
    "variant": "optimized",
    "software": env("SOFTWARE_NAME", "libavif"),
    "version": env("SOFTWARE_VERSION"),
    "codec": "aom",
    "codec_version": env("AOM_VERSION"),
    "architecture": env("EXPECTED_ARCH"),
    "run_id": env("PERF_RUN_ID"),
    "container_image": env("LIBAVIF_CONTAINER_IMAGE", "unknown"),
    "actual_version": actual_version,
    "source": {
        "upstream": "libavif-" + env("SOFTWARE_VERSION"),
        "aom": "aom-" + env("AOM_VERSION"),
        "reference": "Test/libavif --arm-opt",
        "libavif_archive_sha256": env("LIBAVIF_ARCHIVE_SHA256"),
        "aom_archive_sha256": env("AOM_ARCHIVE_SHA256"),
    },
    "optimization": {
        "name": "arm-opt",
        "provenance": "reference-material patches applied to the pinned upstream sources",
        "patches": [
            {
                "file": env("LIBAVIF_OPT_LIBAVIF_PATCH_FILE"),
                "applies_to": "libavif-" + env("SOFTWARE_VERSION"),
                "sha256": env("LIBAVIF_OPT_LIBAVIF_PATCH_SHA256"),
                "bytes": int(env("LIBAVIF_OPT_LIBAVIF_PATCH_BYTES", "0")),
            },
            {
                "file": env("LIBAVIF_OPT_AOM_PATCH_FILE"),
                "applies_to": "aom-" + env("AOM_VERSION"),
                "sha256": env("LIBAVIF_OPT_AOM_PATCH_SHA256"),
                "bytes": int(env("LIBAVIF_OPT_AOM_PATCH_BYTES", "0")),
            },
        ],
        "architecture_guard": "tuning is aarch64-only; other architectures build the upstream stock source and record tuned_paths_effective=false",
        "verification": {
            "aom_rtcd_neon_dual_loop_filters": 8,
            "libaom_symbols": [
                "aom_lpf_vertical_14_dual_neon",
                "aom_lpf_horizontal_4_dual_neon",
                "aom_memalign_zeroed",
            ],
            "neon_reformat_object": "objdump shows vld3 loads in reformat.c.o",
            "probe_encoded_sha256": env("LIBAVIF_OPT_PROBE_SHA256"),
        },
    },
    "toolchain": {
        "cc": env("LIBAVIF_OPT_CC_VERSION", "unknown"),
        "aom_c_flags": "-Ofast -ffp-contract=off -fPIC",
        "libavif_c_flags": "-O3 -ffp-contract=off",
        "build_type": "Release",
    },
    "parameters": {
        "variant": "optimized",
        "patched": True,
        "source_mode": "aarch64-patched",
        "warmups": int(env("LIBAVIF_WARMUPS", "1")),
        "samples": int(env("LIBAVIF_SAMPLES", "20")),
        "statistic": env("LIBAVIF_STATISTIC", "mean"),
        "resolution": "1920x1080",
        "encoder_options": [
            "--codec", "aom",
            "--yuv", "420",
            "--speed", "8",
            "--jobs", "8",
            "--tilerowslog2", "0",
            "--tilecolslog2", "2",
        ],
    },
}

with open(sys.argv[1], "w", encoding="utf-8") as stream:
    json.dump(document, stream, ensure_ascii=False, indent=2, sort_keys=True)
    stream.write("\n")
print("recorded build variant: optimized")
PY
    log_message "recorded build variant: optimized (patched aarch64 sources)"
}

build_libavif_optimized() {
    if ! libavif_optimized_is_aarch64; then
        libavif_optimized_stock_fallback || return $?
        return 0
    fi
    log_message "optimized build: libavif ${SOFTWARE_VERSION} + AOM ${AOM_VERSION} + arm-opt patches"
    initialize_runtime || return $?
    check_architecture || return $?
    libavif_resolve_media || return $?
    libavif_require_host_tools || return $?
    libavif_optimized_verify_patches || return $?

    log_message "fetching the pinned libavif ${SOFTWARE_VERSION} and AOM ${AOM_VERSION} archives"
    libavif_fetch_archives || return $?

    libavif_media_mount_args
    start_libavif_container || return $?

    log_message "installing build dependencies inside the container"
    libavif_container_exec_root dnf -y --setopt=install_weak_deps=False \
        --setopt=tsflags=noscripts install "${LIBAVIF_CONTAINER_DEPS[@]}" || return 30
    libavif_optimized_require_container_tools || return $?

    log_message "extracting both source archives inside the container"
    libavif_container_exec mkdir -p "${AOM_SRC_DIR}" "${LIBAVIF_SRC_DIR}" || return 40
    libavif_container_exec tar -xzf "${PERF_WORK_DIR}/downloads/${AOM_ARCHIVE_NAME}" \
        -C "${AOM_SRC_DIR}" || return 40
    libavif_container_exec tar -xzf "${PERF_WORK_DIR}/downloads/${LIBAVIF_ARCHIVE_NAME}" \
        --strip-components=1 -C "${LIBAVIF_SRC_DIR}" || return 40
    libavif_optimized_assert_pristine || return $?

    libavif_optimized_apply_patch "${AOM_SRC_DIR}" "${LIBAVIF_OPT_AOM_PATCH_FILE}" "AOM" || return $?
    libavif_optimized_apply_patch "${LIBAVIF_SRC_DIR}" "${LIBAVIF_OPT_LIBAVIF_PATCH_FILE}" "libavif" || return $?
    libavif_optimized_verify_sources || return $?

    libavif_optimized_build_aom || return $?
    libavif_optimized_build_libavif || return $?

    libavif_verify_runtime_payload || return $?
    libavif_optimized_verify_generated_code || return $?
    libavif_optimized_run_probe || return $?
    write_actual_version || return $?
    libavif_optimized_write_build_variant || return $?
    log_message "optimized libavif ${SOFTWARE_VERSION} + AOM ${AOM_VERSION} build completed"
}
