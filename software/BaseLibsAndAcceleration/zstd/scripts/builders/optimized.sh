#!/usr/bin/env bash
# Optimized build: upstream Zstd 1.5.7 with the BoostKit Kunpeng patch that
# src-openeuler/zstd ships as Patch9999 (atomgit PR #101).  The patch is
# vendored under fixtures/ and pinned by size and SHA-256; a missing or
# mismatching patch fails this build instead of falling back to the base tree.
#
# The patch is AArch64-only: its two assembly kernels are guarded by
# __aarch64__ && __ELF__ and the C fast paths by __aarch64__.  On any other
# architecture the tuning cannot take effect, so this builder builds the
# upstream stock source through the base builder and records in
# build_variant.json that the tuned paths were not effective.
source "$(dirname "${BASH_SOURCE[0]}")/base.sh"

# lzbench lists its Zstd translation units explicitly instead of using
# lib/libzstd.mk, so the patched sources have to be added to its Makefile.
KUNPENG_ZSTD_C_SOURCES=(
    lz/zstd/lib/compress/zstd_double_fast_l3.c
)
KUNPENG_ZSTD_ASM_SOURCES=(
    lz/zstd/lib/compress/WRC_small_block_HcUpdateWindow.S
    lz/zstd/lib/compress/predict_min_match.S
)
# Both assembly entry points sit behind .hidden, so they only stay observable
# while lzbench is linked without -s; the probe below is the runtime check.
KUNPENG_ZSTD_SYMBOLS=(
    WRC_small_block_HcUpdateWindow
    predict_min_match
    ZSTD_compressBlock_doubleFast_l3
)

zstd_require_kunpeng_tools() {
    local command package
    local packages=() dnf_options=()
    for command in patch nm; do
        command -v "${command}" >/dev/null 2>&1 && continue
        case "${command}" in
            nm) package="binutils" ;;
            *) package="${command}" ;;
        esac
        packages+=("${package}")
    done
    if ((${#packages[@]})); then
        command -v dnf >/dev/null 2>&1 || {
            log "ERROR: dnf is required to install optimized build packages: ${packages[*]}"
            return 30
        }
        [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
        log "installing missing optimized build packages: ${packages[*]}"
        if [[ "$(id -u)" -eq 0 ]]; then
            dnf "${dnf_options[@]}" install -y "${packages[@]}" || return 30
        else
            command -v sudo >/dev/null 2>&1 || return 30
            sudo -n dnf "${dnf_options[@]}" install -y "${packages[@]}" || return 30
        fi
    fi
    for command in patch nm; do
        command -v "${command}" >/dev/null 2>&1 || {
            log "ERROR: required command remains unavailable: ${command}"
            return 30
        }
    done
}

zstd_verify_kunpeng_patch() {
    local patch="${SCRIPT_DIR}/fixtures/${ZSTD_KUNPENG_PATCH_FILE}" size actual
    if [[ ! -s "${patch}" ]]; then
        log "ERROR: the BoostKit Kunpeng patch is missing: ${patch}"
        log "ERROR: refusing to fall back to the unpatched base tree"
        return 30
    fi
    size="$(stat -c '%s' "${patch}")"
    if [[ "${size}" != "${ZSTD_KUNPENG_PATCH_BYTES}" ]]; then
        log "ERROR: ${ZSTD_KUNPENG_PATCH_FILE} is ${size} bytes, expected ${ZSTD_KUNPENG_PATCH_BYTES}"
        log "ERROR: refusing to build the optimized variant from an unverified patch"
        return 30
    fi
    actual="$(sha256sum "${patch}")"
    actual="${actual%% *}"
    if [[ "${actual}" != "${ZSTD_KUNPENG_PATCH_SHA256}" ]]; then
        log "ERROR: sha256 mismatch for ${ZSTD_KUNPENG_PATCH_FILE}: expected ${ZSTD_KUNPENG_PATCH_SHA256}, got ${actual}"
        log "ERROR: refusing to build the optimized variant from an unverified patch"
        return 30
    fi
    log "verified ${ZSTD_KUNPENG_PATCH_FILE} (${size} bytes, sha256 ${actual}, ${ZSTD_KUNPENG_PATCH_PROVENANCE})"
}

zstd_apply_kunpeng_patch() {
    local patch="${SCRIPT_DIR}/fixtures/${ZSTD_KUNPENG_PATCH_FILE}"
    local required=(
        lib/compress/WRC_small_block_HcUpdateWindow.S
        lib/compress/predict_min_match.S
        lib/compress/zstd_double_fast_l3.c
        lib/compress/matchfinders/zstd_custom_matchfinder.h
    )
    local file rejected
    log "applying the BoostKit Kunpeng patch to the pristine Zstd ${SOFTWARE_VERSION} tree"
    if ! patch -p1 -d "${SOURCE_DIR}" --batch -i "${patch}"; then
        log "ERROR: the BoostKit Kunpeng patch does not apply to Zstd ${SOFTWARE_VERSION}"
        return 30
    fi
    rejected="$(find "${SOURCE_DIR}" -name '*.rej' -print -quit)"
    if [[ -n "${rejected}" ]]; then
        log "ERROR: the patched tree contains rejected hunks: ${rejected}"
        return 30
    fi
    for file in "${required[@]}"; do
        [[ -s "${SOURCE_DIR}/${file}" ]] || {
            log "ERROR: the patched tree is missing ${file}"
            return 30
        }
    done
    # These two markers show that the patch really wired its fast paths into the
    # compression entry point, not just added the new files.
    grep -q 'define COMPRESS_WRC' "${SOURCE_DIR}/lib/compress/zstd_compress.c" || {
        log "ERROR: the patched tree has no AArch64 WRC dispatch (COMPRESS_WRC)"
        return 40
    }
    grep -q 'params.useWrc = params.compressionLevel == 5' \
        "${SOURCE_DIR}/lib/compress/zstd_compress.c" || {
        log "ERROR: the patched tree does not gate the WRC kernel on compression level 5"
        return 40
    }
    log "BoostKit Kunpeng sources are in place (${#required[@]} required files, level-5 WRC dispatch present)"
}

zstd_append_kunpeng_makefile_rules() {
    local makefile="${LZBENCH_DIR}/Makefile" tab c_objects asm_objects
    [[ -s "${makefile}" ]] || {
        log "ERROR: lzbench Makefile is missing: ${makefile}"
        return 30
    }
    if grep -q 'KUNPENG_ZSTD_ASM_OBJECTS' "${makefile}"; then
        log "ERROR: lzbench Makefile already lists the Kunpeng objects"
        return 30
    fi
    c_objects="$(printf '%s\n' "${KUNPENG_ZSTD_C_SOURCES[@]}" | sed 's/\.c$/.o/' | paste -sd ' ' -)"
    asm_objects="$(printf '%s\n' "${KUNPENG_ZSTD_ASM_SOURCES[@]}" | sed 's/\.S$/.o/' | paste -sd ' ' -)"
    tab="$(printf '\t')"
    {
        printf '\n'
        printf '%s\n' '# --- BoostKit Kunpeng Zstd (optimized variant) -------------------------'
        printf '%s\n' '# lzbench keeps an explicit Zstd file list instead of using lib/libzstd.mk,'
        printf '%s\n' '# so the two AArch64 assembly kernels and the level-3 double-fast'
        printf '%s\n' '# specialization added by the Kunpeng patch are listed here.  They cannot'
        printf '%s\n' '# be added to $(MISC_FILES): an explicit rule expands its prerequisites'
        printf '%s\n' '# when it is read, so a later append would never reach the link line.'
        printf '%s\n' '# A second prerequisite-only lzbench rule does reach it through $^.'
        printf '%s\n' "KUNPENG_ZSTD_C_OBJECTS = ${c_objects}"
        printf '%s\n' "KUNPENG_ZSTD_ASM_OBJECTS = ${asm_objects}"
        printf '%s\n' 'lzbench: $(KUNPENG_ZSTD_C_OBJECTS) $(KUNPENG_ZSTD_ASM_OBJECTS)'
        printf '\n'
        printf '%s\n' '$(KUNPENG_ZSTD_C_OBJECTS): %.o: %.c'
        printf '%s%s\n' "${tab}" '@$(MKDIR) $(dir $@)'
        printf '%s%s\n' "${tab}" '$(CC) $(CFLAGS) $(ZSTD_FLAGS) $< -c -o $@'
        printf '\n'
        printf '%s\n' '$(KUNPENG_ZSTD_ASM_OBJECTS): %.o: %.S'
        printf '%s%s\n' "${tab}" '@$(MKDIR) $(dir $@)'
        printf '%s%s\n' "${tab}" '$(CC) $(CFLAGS) $(ZSTD_FLAGS) $< -c -o $@'
        printf '%s\n' '# --- end BoostKit Kunpeng Zstd ----------------------------------------'
    } >> "${makefile}" || {
        log "ERROR: failed to extend the lzbench Makefile"
        return 40
    }
    grep -q 'KUNPENG_ZSTD_ASM_OBJECTS' "${makefile}" || {
        log "ERROR: the lzbench Makefile does not list the Kunpeng objects"
        return 40
    }
    log "lzbench Makefile now compiles ${#KUNPENG_ZSTD_C_SOURCES[@]} C and ${#KUNPENG_ZSTD_ASM_SOURCES[@]} assembly Kunpeng sources"
}

zstd_integrate_kunpeng_lib() {
    local vendored="${LZBENCH_DIR}/lz/zstd/lib"
    log "replacing lzbench's vendored Zstd library with the patched ${SOFTWARE_VERSION} sources"
    rm -rf "${vendored}" || {
        log "ERROR: failed to clear lzbench's vendored Zstd library"
        return 40
    }
    cp -a "${SOURCE_DIR}/lib" "${vendored}" || {
        log "ERROR: failed to copy the patched Zstd library into lzbench"
        return 40
    }
    diff -qr "${SOURCE_DIR}/lib" "${vendored}" >/dev/null || {
        log "ERROR: the library copied into lzbench differs from the patched Zstd tree"
        return 40
    }
    zstd_append_kunpeng_makefile_rules || return $?
}

zstd_verify_kunpeng_binary() {
    local symbols symbol
    local missing=()
    symbols="$(nm "${BENCHMARK_BIN}" 2>/dev/null)" || {
        log "ERROR: cannot read the symbol table of ${BENCHMARK_BIN}"
        return 40
    }
    for symbol in "${KUNPENG_ZSTD_SYMBOLS[@]}"; do
        grep -qE "[Tt] ${symbol}\$" <<<"${symbols}" || missing+=("${symbol}")
    done
    if ((${#missing[@]})); then
        log "ERROR: lzbench is missing Kunpeng symbols: ${missing[*]}"
        return 40
    fi
    log "verified Kunpeng symbols in lzbench: ${KUNPENG_ZSTD_SYMBOLS[*]}"
}

# The pipeline test stage already runs the documented level-5 command, so this
# probe only has to prove that the patched code compiles, links and survives one
# small-block compress/decompress round trip on the runner CPU.
zstd_run_kunpeng_probe() {
    local probe="${PERF_WORK_DIR}/kunpeng-probe.txt" probe_log="${PERF_WORK_DIR}/kunpeng-probe.log"
    python3 - "${probe}" <<'PY'
import sys

pattern = b"the quick brown fox jumps over the lazy dog\n"
size = 4 * 1024 * 1024
with open(sys.argv[1], "wb") as handle:
    handle.write((pattern * (size // len(pattern) + 1))[:size])
PY
    [[ -s "${probe}" ]] || {
        log "ERROR: failed to create the optimized build probe input"
        return 40
    }
    if ! "${BENCHMARK_BIN}" -ezstd,5 -b4 -t1u1 "${probe}" >"${probe_log}" 2>&1; then
        log "ERROR: the optimized Zstd level-5 build probe failed"
        tail -n 20 "${probe_log}" >&2 || true
        return 40
    fi
    if grep -qi 'error' "${probe_log}"; then
        log "ERROR: the optimized Zstd level-5 build probe reported an error"
        tail -n 20 "${probe_log}" >&2 || true
        return 40
    fi
    if ! grep -qE '^zstd[[:space:]]+1\.5\.7[[:space:]]+-5[[:space:]]' "${probe_log}"; then
        log "ERROR: the optimized build probe produced no Zstd 1.5.7 level-5 result"
        tail -n 20 "${probe_log}" >&2 || true
        return 40
    fi
    log "build probe: $(grep -E '^zstd[[:space:]]+1\.5\.7[[:space:]]+-5[[:space:]]' "${probe_log}" | head -n 1)"
}

zstd_write_build_variant() {
    local arch="${1}" commit="${2}" lzbench_commit="${3}" cc_version="${4}"
    local output="${RESULTS_DIR}/build_variant.json" extra
    extra="$(printf '%s\n' "${KUNPENG_ZSTD_C_SOURCES[@]}" "${KUNPENG_ZSTD_ASM_SOURCES[@]}" | paste -sd ',' -)"
    python3 - "${output}" "${PERF_VARIANT}" "${SOFTWARE_VERSION}" "${arch}" \
        "${PERF_RUN_ID}" "${commit}" "${lzbench_commit}" "${cc_version}" "${extra}" <<'PY'
import json
import os
import sys

output, variant, version, arch, run_id, commit, lzbench_commit, cc_version, extra = sys.argv[1:10]
payload = {
    "variant": variant,
    "version": version,
    "architecture": arch,
    "run_id": run_id,
    "benchmark": {
        "tool": "lzbench",
        "version": "2.2",
        "command": "lzbench -ezstd,5 -b4 -t20u20 silesia.tar",
        "compression_level": 5,
        "block_size_kib": 4,
    },
    "source": {
        "upstream": "facebook/zstd",
        "tag": f"v{version}",
        "commit": commit,
        "benchmark_driver": "inikep/lzbench",
        "benchmark_driver_tag": "v2.2",
        "benchmark_driver_commit": lzbench_commit,
    },
    "optimization": {
        "name": "BoostKit Kunpeng Zstd fast paths",
        "provenance": os.environ["ZSTD_KUNPENG_PATCH_PROVENANCE"],
        "imported_from": os.environ["ZSTD_KUNPENG_PATCH_UPSTREAM"],
        "patch": {
            "file": os.environ["ZSTD_KUNPENG_PATCH_FILE"],
            "sha256": os.environ["ZSTD_KUNPENG_PATCH_SHA256"],
            "bytes": int(os.environ["ZSTD_KUNPENG_PATCH_BYTES"]),
        },
        "applied_to": "lzbench lz/zstd/lib, replaced before the build",
        "compiled_extra_sources": extra.split(",") if extra else [],
        "architecture_guard": "aarch64 only (__aarch64__ C paths, __aarch64__ && __ELF__ assembly)",
        "level_5_path": "ZSTD_compressBlock_WRC_no_dict with WRC_small_block_HcUpdateWindow",
        "level_3_path": "ZSTD_compressBlock_doubleFast_l3 for large dfast inputs",
    },
    "toolchain": {
        "cc": cc_version,
        "make_flags": "-j4 BUILD_STATIC=0 DONT_BUILD_DENSITY=1",
    },
    "parameters": {
        "variant": variant,
        "patch_sha256": os.environ["ZSTD_KUNPENG_PATCH_SHA256"],
        "patched_zstd_library": True,
    },
}
with open(output, "w", encoding="utf-8") as handle:
    json.dump(payload, handle, ensure_ascii=False, indent=2, sort_keys=True)
    handle.write("\n")
PY
    [[ -s "${output}" ]] || {
        log "ERROR: failed to write ${output}"
        return 40
    }
    log "wrote ${output}"
}

# The tuned variant only exists on aarch64.  Everywhere else the BoostKit
# Kunpeng patch would compile no tuned code at all, so build the same upstream
# stock source as the base variant and publish provenance that says so.  The
# base builder is reused verbatim so the build stays byte-for-byte the base
# path; only the label and the reason are different.
zstd_optimized_stock_fallback() {
    local arch output="${RESULTS_DIR}/build_variant.json"
    arch="$(normalize_arch "${EXPECTED_ARCH}")"
    log "NOTICE: the BoostKit Kunpeng patch ships AArch64 assembly only; building the upstream ${SOFTWARE_VERSION} stock source for ${arch}"
    source "${SCRIPT_DIR}/scripts/builders/base.sh"
    build_zstd_base || return $?
    mkdir -p "${RESULTS_DIR}" || return 40
    python3 - "${output}" "${PERF_VARIANT}" "${SOFTWARE_VERSION}" "${arch}" \
        "${PERF_RUN_ID}" <<'PY'
import json
import sys

output, variant, version, arch, run_id = sys.argv[1:6]
payload = {
    "variant": variant,
    "software": "zstd",
    "version": version,
    "architecture": arch,
    "run_id": run_id,
    "source": {
        "mode": "upstream-stock",
    },
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": (
            "the BoostKit Kunpeng patch ships AArch64 assembly only; "
            f"{arch} builds the upstream stock source"
        ),
    },
    "parameters": {
        "variant": variant,
        "patched_zstd_library": False,
    },
}
with open(output, "w", encoding="utf-8") as handle:
    json.dump(payload, handle, ensure_ascii=False, indent=2, sort_keys=True)
    handle.write("\n")
PY
    [[ -s "${output}" ]] || {
        log "ERROR: failed to write ${output}"
        return 40
    }
    log "wrote ${output} (upstream stock source, tuned paths not effective on ${arch})"
}

build_zstd_optimized() {
    local arch tag actual_version commit lzbench_commit cc_version
    initialize_runtime || return $?
    [[ "${SOFTWARE_VERSION}" == "1.5.7" ]] || {
        log "ERROR: this lzbench case supports only Zstd 1.5.7"
        return 10
    }
    check_architecture || return $?
    arch="$(normalize_arch "${EXPECTED_ARCH}")"
    if [[ "${arch}" != aarch64 ]]; then
        zstd_optimized_stock_fallback || return $?
        return 0
    fi
    require_commands || return $?
    zstd_require_kunpeng_tools || return $?
    [[ ! -e "${SOURCE_DIR}" && ! -e "${LZBENCH_DIR}" ]] || {
        log "ERROR: build directories are not clean under ${PERF_WORK_DIR}"
        return 20
    }
    zstd_verify_kunpeng_patch || return $?

    export GIT_TERMINAL_PROMPT=0
    tag="${SOFTWARE_VERSION}"
    [[ "${tag}" == v* ]] || tag="v${tag}"
    log "cloning Zstd ${tag} from ${ZSTD_SOURCE_URL}"
    git clone --branch "${tag}" --depth 1 "${ZSTD_SOURCE_URL}" "${SOURCE_DIR}" || {
        log "ERROR: failed to clone Zstd ${tag}"
        return 30
    }

    actual_version="$(read_header_version "${SOURCE_DIR}/lib/zstd.h")"
    [[ "${actual_version}" == "${SOFTWARE_VERSION}" ]] || {
        log "ERROR: source Zstd version ${actual_version} differs from ${SOFTWARE_VERSION}"
        return 40
    }
    commit="$(git -C "${SOURCE_DIR}" rev-parse HEAD)"

    log "cloning lzbench ${LZBENCH_VERSION} from ${LZBENCH_SOURCE_URL}"
    git clone --branch "${LZBENCH_VERSION}" --depth 1 \
        "${LZBENCH_SOURCE_URL}" "${LZBENCH_DIR}" || {
        log "ERROR: failed to clone lzbench ${LZBENCH_VERSION}"
        return 30
    }
    lzbench_commit="$(git -C "${LZBENCH_DIR}" rev-parse HEAD)"
    # Check the vendored driver against the pristine tree first: the patched copy
    # must differ from it only through the pinned patch.
    diff -qr "${SOURCE_DIR}/lib" "${LZBENCH_DIR}/lz/zstd/lib" || {
        log "ERROR: lzbench's Zstd sources differ from official ${SOFTWARE_VERSION} before patching"
        return 40
    }

    zstd_apply_kunpeng_patch || return $?
    zstd_integrate_kunpeng_lib || return $?

    log "building lzbench with the patched BoostKit Kunpeng Zstd ${SOFTWARE_VERSION}"
    make -C "${LZBENCH_DIR}" -j4 BUILD_STATIC=0 DONT_BUILD_DENSITY=1 || {
        log "ERROR: failed to build lzbench with the patched Zstd sources"
        return 40
    }
    [[ -x "${BENCHMARK_BIN}" ]] || {
        log "ERROR: lzbench executable was not created"
        return 40
    }
    zstd_verify_kunpeng_binary || return $?
    zstd_run_kunpeng_probe || return $?

    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf '%s\n' "${actual_version}" >"${PERF_ACTUAL_VERSION_FILE}" || return 40
    cc_version="$(cc --version | head -n 1)"
    zstd_write_build_variant "${arch}" "${commit}" "${lzbench_commit}" "${cc_version}" || return $?
    log "optimized build finished: Zstd ${actual_version} @ ${commit} with ${ZSTD_KUNPENG_PATCH_FILE}"
}
