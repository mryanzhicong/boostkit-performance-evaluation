#!/usr/bin/env bash
#
# Tuned variant of the gcc case.
#
# The measured compiler is the same GCC release (${SOFTWARE_VERSION}), built
# from the same official release tarball and with the same configure options as
# `base`.  The only difference is that the AArch64 target defaults are pinned to
# the Kunpeng 920 micro-architecture:
#
#     --with-arch=armv8.2-a --with-tune=tsv110
#
# `tsv110` is the Kunpeng 920 core in GCC's own aarch64-cores.def:
#
#     AARCH64_CORE("tsv110", tsv110, tsv110, V8_2A, (CRYPTO, F16), tsv110, 0x48, 0xd01, -1)
#
# so every SPEC CPU2017 benchmark this private compiler builds at -O3 is
# scheduled for that core instead of the generic tuning `base` uses.  The
# benchmark command, data set, copy count, iteration count, metric parsing and
# output contract are untouched, which keeps the two variants comparable.
#
# The tuned build is aarch64-only: --with-tune=tsv110 is an AArch64-only
# configure option, so an x86_64 run fails explicitly instead of silently
# producing an unmodified compiler.
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${SCRIPT_DIR}/scripts/builders/base.sh"

GCC_OPTIMIZED_CONFIGURE_OPTIONS=(
    --enable-languages=c,c++,fortran
    --disable-bootstrap
    --disable-multilib
    --disable-nls
)
GCC_TARGET_ARCH="armv8.2-a"
GCC_TARGET_TUNE="tsv110"
GCC_TARGET_PROBE_NAME="optimized-target-probe.txt"

gcc_optimized_require_aarch64() {
    if [[ "${EXPECTED_ARCH}" != "aarch64" ]]; then
        log_message "ERROR: the optimized gcc variant pins the Kunpeng 920 AArch64 target defaults"
        log_message "ERROR: (--with-arch=${GCC_TARGET_ARCH} --with-tune=${GCC_TARGET_TUNE}) and cannot build on ${EXPECTED_ARCH}"
        return 30
    fi
}

# Reads the target defaults back out of the compiler that was just installed.
# A build that only compiles successfully but keeps the generic defaults is not
# a tuned build, so this check fails the stage instead of reporting one.
gcc_optimized_verify_target_defaults() {
    local probe_file="$1" key value march_value="" mtune_value=""

    if ! "${GCC_BIN}" -Q --help=target > "${probe_file}" 2>&1; then
        log_message "ERROR: the built compiler cannot report its target defaults"
        return 40
    fi
    while read -r key value; do
        case "${key}" in
            -march=) march_value="${value}" ;;
            -mtune=) mtune_value="${value}" ;;
        esac
    done < <(awk '$1 == "-march=" || $1 == "-mtune=" {print $1, $NF}' "${probe_file}")
    if [[ "${march_value}" != "${GCC_TARGET_ARCH}" || "${mtune_value}" != "${GCC_TARGET_TUNE}" ]]; then
        log_message "ERROR: the built compiler does not default to the tuned AArch64 target"
        log_message "ERROR: expected -march=${GCC_TARGET_ARCH} -mtune=${GCC_TARGET_TUNE}, got -march=${march_value:-unknown} -mtune=${mtune_value:-unknown}"
        return 40
    fi
    GCC_PROBE_MARCH="${march_value}"
    GCC_PROBE_MTUNE="${mtune_value}"
    log_message "verified target defaults: -march=${GCC_PROBE_MARCH} -mtune=${GCC_PROBE_MTUNE}"
}

gcc_optimized_write_build_variant() {
    local output="$1"

    python3 - "${output}" <<'PY'
import json
import os
import sys


def env(name: str) -> str:
    return os.environ.get(name, "").strip()


def words(name: str) -> list[str]:
    return env(name).split()


document = {
    "variant": "optimized",
    "parameters": {"variant": "optimized"},
    "software_version": env("SOFTWARE_VERSION"),
    "architecture": env("EXPECTED_ARCH"),
    "run_id": env("PERF_RUN_ID"),
    "compiler": {
        "description": (
            "same official GCC release tarball and configure options as the base "
            "variant, plus the Kunpeng 920 AArch64 target defaults"
        ),
        "source_base": env("GCC_SOURCE_BASE"),
        "source_archive": "gcc-{0}.tar.xz".format(env("SOFTWARE_VERSION")),
        "source_sha256": env("GCC_SOURCE_SHA256"),
        "version_string": env("GCC_VERSION_STRING"),
        "install_dir": env("INSTALL_DIR"),
        "configure_options": words("GCC_OPTIMIZED_CONFIGURE_OPTIONS_TEXT"),
    },
    "optimization": {
        "kind": "aarch64-target-defaults",
        "target_arch": env("GCC_TARGET_ARCH"),
        "target_tune": env("GCC_TARGET_TUNE"),
        "configure_flags": [
            "--with-arch={0}".format(env("GCC_TARGET_ARCH")),
            "--with-tune={0}".format(env("GCC_TARGET_TUNE")),
        ],
        "verification": {
            "probe_file": env("GCC_TARGET_PROBE_NAME"),
            "default_march": env("GCC_PROBE_MARCH"),
            "default_mtune": env("GCC_PROBE_MTUNE"),
        },
    },
}
with open(sys.argv[1], "w", encoding="utf-8") as handle:
    json.dump(document, handle, ensure_ascii=False, indent=2, sort_keys=False)
    handle.write("\n")
PY
    [[ -s "${output}" ]]
}

build_gcc_optimized() {
    local version_output actual_version probe_file configure_options_text

    initialize_runtime || return $?
    gcc_optimized_require_aarch64 || return $?
    install_dependencies || return $?
    if [[ -e "${SRC_DIR}" || -e "${BUILD_DIR}" || -e "${INSTALL_DIR}" ]]; then
        log_message "ERROR: build directories are not clean under ${PERF_WORK_DIR}"
        return 20
    fi
    prepare_gcc_source || return $?

    configure_options_text="$(printf '%s ' "${GCC_OPTIMIZED_CONFIGURE_OPTIONS[@]}")"
    log_message "configuring GCC ${SOFTWARE_VERSION} for Kunpeng 920 (--with-arch=${GCC_TARGET_ARCH} --with-tune=${GCC_TARGET_TUNE})"
    mkdir -p "${BUILD_DIR}"
    if ! (
        cd "${BUILD_DIR}"
        "${SRC_DIR}/configure" \
            --prefix="${INSTALL_DIR}" \
            "${GCC_OPTIMIZED_CONFIGURE_OPTIONS[@]}" \
            --with-arch="${GCC_TARGET_ARCH}" \
            --with-tune="${GCC_TARGET_TUNE}"
    ); then
        log_message "ERROR: GCC configure failed"
        return 40
    fi
    log_message "building GCC ${SOFTWARE_VERSION} with make -j$(nproc)"
    if ! (
        cd "${BUILD_DIR}"
        make -j"$(nproc)"
    ); then
        log_message "ERROR: GCC build failed"
        return 40
    fi
    log_message "installing GCC ${SOFTWARE_VERSION} into ${INSTALL_DIR}"
    if ! (
        cd "${BUILD_DIR}"
        make install
    ); then
        log_message "ERROR: GCC private installation failed"
        return 40
    fi
    if [[ ! -x "${GCC_BIN}" || ! -x "${GXX_BIN}" || ! -x "${GFORTRAN_BIN}" ]]; then
        log_message "ERROR: private GCC C, C++, or Fortran compiler is missing"
        return 40
    fi
    if ! version_output="$("${GCC_BIN}" --version 2>/dev/null | head -n 1)"; then
        log_message "ERROR: built GCC cannot report its version"
        return 40
    fi
    actual_version="$(printf '%s\n' "${version_output}" | awk '{print $NF}')"
    if [[ "${actual_version}" != "${SOFTWARE_VERSION}" ]]; then
        log_message "ERROR: built GCC reports ${actual_version}, requested ${SOFTWARE_VERSION}"
        return 40
    fi
    GCC_VERSION_STRING="${version_output}"
    probe_file="${RESULTS_DIR}/${GCC_TARGET_PROBE_NAME}"
    gcc_optimized_verify_target_defaults "${probe_file}" || return $?

    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR INSTALL_DIR
    export GCC_SOURCE_BASE GCC_SOURCE_SHA256 GCC_VERSION_STRING
    export GCC_OPTIMIZED_CONFIGURE_OPTIONS_TEXT="${configure_options_text% }"
    export GCC_TARGET_ARCH GCC_TARGET_TUNE GCC_TARGET_PROBE_NAME
    export GCC_PROBE_MARCH GCC_PROBE_MTUNE
    gcc_optimized_write_build_variant "${RESULTS_DIR}/build_variant.json" || {
        log_message "ERROR: failed to record the optimized build provenance"
        return 40
    }

    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf '%s\n' "${actual_version}" > "${PERF_ACTUAL_VERSION_FILE}"
    log_message "GCC ${SOFTWARE_VERSION} Kunpeng-tuned compiler is ready at ${GCC_BIN}"
}
