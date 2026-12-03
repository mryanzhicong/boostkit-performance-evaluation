#!/usr/bin/env bash
#
# Tuned variant of the gcc case.  It has two aarch64-only paths, selected by the
# requested version:
#
#   * 12.3.1 — the openEuler community compiler (https://gitcode.com/openeuler/gcc,
#     branch master, BASE-VER 12.3.1, i.e. upstream 12.3.0 plus openEuler
#     patches).  The source tree is fetched at a pinned commit so the build can be
#     reproduced; the tree carries Kunpeng cores (hip09/hip10a/hip10c/hip11/hip12)
#     that upstream 12.3.0 does not know, so the installed compiler is probed for
#     `-mtune=hip12` to prove the community patches really landed in the binary.
#   * 14.4.0 / 12.5.0 — the official upstream release tarball that `base` uses,
#     configured with the same options plus the Kunpeng 920 target defaults
#     `--with-arch=armv8.2-a --with-tune=tsv110`.
#
# Both paths keep the benchmark command, data set, copy count, iteration count,
# metric parsing and output contract identical to `base`; the tuned build is
# aarch64-only, so an x86_64 run fails explicitly instead of silently producing
# an unmodified compiler.
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${SCRIPT_DIR}/scripts/builders/base.sh"

GCC_OPTIMIZED_CONFIGURE_OPTIONS=(
    --enable-languages=c,c++,fortran
    --disable-bootstrap
    --disable-multilib
    --disable-nls
)

# Path 1: openEuler community compiler.
GCC_COMMUNITY_VERSION="12.3.1"
GCC_COMMUNITY_REPOSITORY="https://gitcode.com/openeuler/gcc.git"
GCC_COMMUNITY_REF="master"
GCC_COMMUNITY_COMMIT="3092a9751c69a50b092ade25f4ac861f25b01a6b"
GCC_COMMUNITY_BUNDLE="${GCC_OFFLINE_DIR}/openeuler-gcc-${GCC_COMMUNITY_VERSION}.bundle"
GCC_COMMUNITY_REQUIRED_COMMANDS=(git flex bison gperf makeinfo)
GCC_COMMUNITY_DEPENDENCY_PACKAGES=(
    git flex bison gperf texinfo gettext autoconf automake libtool m4
)
GCC_COMMUNITY_MARKER_TUNE="hip12"
GCC_COMMUNITY_PROBE_NAME="optimized-community-probe.txt"

# Path 2: upstream release tarball with Kunpeng 920 target defaults.
GCC_TARGET_ARCH="armv8.2-a"
GCC_TARGET_TUNE="tsv110"
GCC_TARGET_PROBE_NAME="optimized-target-probe.txt"

gcc_optimized_require_aarch64() {
    if [[ "${EXPECTED_ARCH}" != "aarch64" ]]; then
        log_message "ERROR: the optimized gcc variant targets Kunpeng AArch64 and cannot build on ${EXPECTED_ARCH}"
        return 30
    fi
}

gcc_optimized_install_community_dependencies() {
    local required missing=0
    local package_manager_options=()
    local install_command=(dnf)

    for required in "${GCC_COMMUNITY_REQUIRED_COMMANDS[@]}"; do
        if ! command -v "${required}" >/dev/null 2>&1; then
            missing=1
        fi
    done
    [[ "${missing}" -eq 0 ]] && return 0

    log_message "installing missing dependencies for a GCC git checkout"
    [[ -z "${PERF_PROXY:-}" ]] || package_manager_options+=("--setopt=proxy=${PERF_PROXY}")
    if ! command -v dnf >/dev/null 2>&1; then
        log_message "ERROR: dnf is required to install GCC build dependencies"
        return 30
    fi
    if [[ "${EUID}" -ne 0 ]]; then
        if ! command -v sudo >/dev/null 2>&1; then
            log_message "ERROR: root privileges are required to install GCC build dependencies"
            return 30
        fi
        install_command=(sudo -n dnf)
    fi
    if ! "${install_command[@]}" "${package_manager_options[@]}" install -y \
        "${GCC_COMMUNITY_DEPENDENCY_PACKAGES[@]}"; then
        log_message "ERROR: failed to install the dependencies for a GCC git checkout"
        return 30
    fi
    for required in "${GCC_COMMUNITY_REQUIRED_COMMANDS[@]}"; do
        if ! command -v "${required}" >/dev/null 2>&1; then
            log_message "ERROR: required command is still missing after installation: ${required}"
            return 30
        fi
    done
}

# Fetches the community source at the pinned commit.  A readable offline bundle
# is preferred; otherwise the commit is fetched from the community repository.
# The checkout must report exactly the pinned commit and BASE-VER, and the tree
# hash is recorded for provenance.
gcc_optimized_fetch_community_source() {
    local head tree base_ver

    if [[ -e "${SRC_DIR}" ]]; then
        log_message "ERROR: source directory already exists: ${SRC_DIR}"
        return 30
    fi
    if [[ -f "${GCC_COMMUNITY_BUNDLE}" ]]; then
        log_message "cloning the openEuler gcc bundle ${GCC_COMMUNITY_BUNDLE}"
        if ! git clone --quiet --branch "${GCC_COMMUNITY_REF}" \
            "${GCC_COMMUNITY_BUNDLE}" "${SRC_DIR}"; then
            log_message "ERROR: failed to clone the offline openEuler gcc bundle"
            return 30
        fi
    else
        log_message "fetching openEuler gcc ${GCC_COMMUNITY_COMMIT} from ${GCC_COMMUNITY_REPOSITORY}"
        if ! git init --quiet "${SRC_DIR}" || \
            ! git -C "${SRC_DIR}" remote add origin "${GCC_COMMUNITY_REPOSITORY}"; then
            log_message "ERROR: failed to prepare the community source checkout"
            return 30
        fi
        if ! git -C "${SRC_DIR}" fetch --quiet --depth 1 origin "${GCC_COMMUNITY_COMMIT}"; then
            log_message "the pinned commit is not fetchable directly; trying ${GCC_COMMUNITY_REF}"
            if ! git -C "${SRC_DIR}" fetch --quiet --depth 1 origin \
                "refs/heads/${GCC_COMMUNITY_REF}"; then
                log_message "ERROR: failed to fetch the openEuler gcc source"
                return 30
            fi
        fi
        if ! git -C "${SRC_DIR}" checkout --quiet FETCH_HEAD; then
            log_message "ERROR: failed to check out the openEuler gcc source"
            return 30
        fi
    fi
    head="$(git -C "${SRC_DIR}" rev-parse HEAD 2>/dev/null)" || {
        log_message "ERROR: the community source checkout has no git metadata"
        return 30
    }
    if [[ "${head}" != "${GCC_COMMUNITY_COMMIT}" ]]; then
        log_message "ERROR: openEuler gcc checkout is ${head}, expected ${GCC_COMMUNITY_COMMIT}"
        return 30
    fi
    tree="$(git -C "${SRC_DIR}" rev-parse 'HEAD^{tree}' 2>/dev/null)" || {
        log_message "ERROR: cannot read the community source tree hash"
        return 30
    }
    base_ver="$(<"${SRC_DIR}/gcc/BASE-VER")"
    if [[ "${base_ver}" != "${GCC_COMMUNITY_VERSION}" ]]; then
        log_message "ERROR: community source reports BASE-VER ${base_ver}, expected ${GCC_COMMUNITY_VERSION}"
        return 30
    fi
    if [[ ! -f "${SRC_DIR}/configure" ]]; then
        log_message "ERROR: the community source tree has no top-level configure"
        return 30
    fi
    GCC_COMMUNITY_SOURCE_COMMIT="${head}"
    GCC_COMMUNITY_SOURCE_TREE="${tree}"
    log_message "community source ready: commit ${head}, tree ${tree}, BASE-VER ${base_ver}"
}

gcc_optimized_verify_community_build() {
    local probe_file="$1" probe_source="${PERF_WORK_DIR}/community-probe.c"
    local probe_object="${PERF_WORK_DIR}/community-probe.o"
    local march_value mtune_value

    printf 'int main(void) { return 0; }\n' > "${probe_source}"
    if ! "${GCC_BIN}" -O2 -mtune="${GCC_COMMUNITY_MARKER_TUNE}" -c \
        "${probe_source}" -o "${probe_object}" 2> "${probe_file}"; then
        log_message "ERROR: the installed compiler does not accept -mtune=${GCC_COMMUNITY_MARKER_TUNE}"
        log_message "ERROR: the build does not contain the openEuler AArch64 patches"
        return 40
    fi
    if ! "${GCC_BIN}" -Q --help=target >> "${probe_file}" 2>&1; then
        log_message "ERROR: the built compiler cannot report its target defaults"
        return 40
    fi
    # GCC 12.3 prints an empty value for -march/-mtune when the default comes
    # from the generic target, so an empty field means "unset", not "unparsed".
    march_value="$(awk '$1 == "-march=" {print $NF}' "${probe_file}")"
    mtune_value="$(awk '$1 == "-mtune=" {print $NF}' "${probe_file}")"
    [[ "${march_value}" == "-march=" ]] && march_value=""
    [[ "${mtune_value}" == "-mtune=" ]] && mtune_value=""
    GCC_COMMUNITY_TARGET_DEFAULTS="-march=${march_value:-unset}; -mtune=${mtune_value:-unset}"
    rm -f "${probe_source}" "${probe_object}"
    log_message "verified the community compiler accepts -mtune=${GCC_COMMUNITY_MARKER_TUNE}"
}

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


kind = env("GCC_OPTIMIZATION_KIND")
document = {
    "variant": "optimized",
    "parameters": {"variant": "optimized"},
    "software_version": env("SOFTWARE_VERSION"),
    "architecture": env("EXPECTED_ARCH"),
    "run_id": env("PERF_RUN_ID"),
    "compiler": {
        "description": env("GCC_OPTIMIZATION_DESCRIPTION"),
        "version_string": env("GCC_VERSION_STRING"),
        "install_dir": env("INSTALL_DIR"),
        "configure_options": words("GCC_OPTIMIZED_CONFIGURE_OPTIONS_TEXT"),
    },
    "optimization": {
        "kind": kind,
        "configure_flags": words("GCC_OPTIMIZATION_CONFIGURE_FLAGS"),
        "verification": {
            "probe_file": env("GCC_PROBE_FILENAME"),
            "result": env("GCC_PROBE_RESULT"),
        },
    },
}
if kind == "community-source":
    document["compiler"]["source"] = {
        "repository": env("GCC_COMMUNITY_REPOSITORY"),
        "ref": env("GCC_COMMUNITY_REF"),
        "commit": env("GCC_COMMUNITY_SOURCE_COMMIT"),
        "tree": env("GCC_COMMUNITY_SOURCE_TREE"),
        "base_ver": env("GCC_COMMUNITY_VERSION"),
        "marker_tune": env("GCC_COMMUNITY_MARKER_TUNE"),
    }
else:
    document["compiler"]["source"] = {
        "base": env("GCC_SOURCE_BASE"),
        "archive": "gcc-{0}.tar.xz".format(env("SOFTWARE_VERSION")),
        "sha256": env("GCC_SOURCE_SHA256"),
    }
    document["optimization"]["target_arch"] = env("GCC_TARGET_ARCH")
    document["optimization"]["target_tune"] = env("GCC_TARGET_TUNE")

with open(sys.argv[1], "w", encoding="utf-8") as handle:
    json.dump(document, handle, ensure_ascii=False, indent=2, sort_keys=False)
    handle.write("\n")
PY
    [[ -s "${output}" ]]
}

gcc_optimized_configure_and_build() {
    local configure_flags=("$@")
    local configure_options_text

    configure_options_text="$(printf '%s ' "${GCC_OPTIMIZED_CONFIGURE_OPTIONS[@]}")"
    if [[ "${#configure_flags[@]}" -gt 0 ]]; then
        log_message "configuring GCC ${SOFTWARE_VERSION} with ${configure_flags[*]}"
    else
        log_message "configuring GCC ${SOFTWARE_VERSION}"
    fi
    mkdir -p "${BUILD_DIR}"
    if ! (
        cd "${BUILD_DIR}"
        "${SRC_DIR}/configure" \
            --prefix="${INSTALL_DIR}" \
            "${GCC_OPTIMIZED_CONFIGURE_OPTIONS[@]}" \
            "${configure_flags[@]}"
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
    GCC_OPTIMIZED_CONFIGURE_OPTIONS_TEXT="${configure_options_text% }"
    GCC_OPTIMIZATION_CONFIGURE_FLAGS="$(printf '%s ' "${configure_flags[@]}")"
}

gcc_optimized_verify_installation() {
    local version_output actual_version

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
    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf '%s\n' "${actual_version}" > "${PERF_ACTUAL_VERSION_FILE}"
}

gcc_optimized_record() {
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR INSTALL_DIR
    export GCC_VERSION_STRING GCC_OPTIMIZED_CONFIGURE_OPTIONS_TEXT
    export GCC_OPTIMIZATION_KIND GCC_OPTIMIZATION_DESCRIPTION
    export GCC_OPTIMIZATION_CONFIGURE_FLAGS GCC_PROBE_FILENAME GCC_PROBE_RESULT
    export GCC_SOURCE_BASE GCC_SOURCE_SHA256
    export GCC_COMMUNITY_REPOSITORY GCC_COMMUNITY_REF GCC_COMMUNITY_VERSION
    export GCC_COMMUNITY_SOURCE_COMMIT GCC_COMMUNITY_SOURCE_TREE GCC_COMMUNITY_MARKER_TUNE
    export GCC_TARGET_ARCH GCC_TARGET_TUNE
    gcc_optimized_write_build_variant "${RESULTS_DIR}/build_variant.json" || {
        log_message "ERROR: failed to record the optimized build provenance"
        return 40
    }
}

build_gcc_optimized_community() {
    local probe_file="${RESULTS_DIR}/${GCC_COMMUNITY_PROBE_NAME}"

    gcc_optimized_install_community_dependencies || return $?
    gcc_optimized_fetch_community_source || return $?
    gcc_optimized_configure_and_build || return $?
    gcc_optimized_verify_installation || return $?
    gcc_optimized_verify_community_build "${probe_file}" || return $?

    GCC_OPTIMIZATION_KIND="community-source"
    GCC_OPTIMIZATION_DESCRIPTION="openEuler community gcc ${GCC_COMMUNITY_VERSION} (upstream 12.3.0 plus openEuler AArch64 patches) from a pinned commit"
    GCC_OPTIMIZATION_CONFIGURE_FLAGS=""
    GCC_PROBE_FILENAME="${GCC_COMMUNITY_PROBE_NAME}"
    GCC_PROBE_RESULT="-mtune=${GCC_COMMUNITY_MARKER_TUNE} accepted; ${GCC_COMMUNITY_TARGET_DEFAULTS}"
    gcc_optimized_record || return $?
    log_message "GCC ${SOFTWARE_VERSION} openEuler community compiler is ready at ${GCC_BIN}"
}

build_gcc_optimized_target_defaults() {
    local probe_file="${RESULTS_DIR}/${GCC_TARGET_PROBE_NAME}"

    prepare_gcc_source || return $?
    gcc_optimized_configure_and_build \
        "--with-arch=${GCC_TARGET_ARCH}" \
        "--with-tune=${GCC_TARGET_TUNE}" || return $?
    gcc_optimized_verify_installation || return $?
    gcc_optimized_verify_target_defaults "${probe_file}" || return $?

    GCC_OPTIMIZATION_KIND="aarch64-target-defaults"
    GCC_OPTIMIZATION_DESCRIPTION="same official GCC release tarball and configure options as the base variant, plus the Kunpeng 920 AArch64 target defaults"
    GCC_OPTIMIZATION_CONFIGURE_FLAGS="--with-arch=${GCC_TARGET_ARCH} --with-tune=${GCC_TARGET_TUNE}"
    GCC_PROBE_FILENAME="${GCC_TARGET_PROBE_NAME}"
    GCC_PROBE_RESULT="-march=${GCC_PROBE_MARCH} -mtune=${GCC_PROBE_MTUNE}"
    gcc_optimized_record || return $?
    log_message "GCC ${SOFTWARE_VERSION} Kunpeng-tuned compiler is ready at ${GCC_BIN}"
}

build_gcc_optimized() {
    initialize_runtime || return $?
    gcc_optimized_require_aarch64 || return $?
    install_dependencies || return $?
    if [[ -e "${SRC_DIR}" || -e "${BUILD_DIR}" || -e "${INSTALL_DIR}" ]]; then
        log_message "ERROR: build directories are not clean under ${PERF_WORK_DIR}"
        return 20
    fi
    case "${SOFTWARE_VERSION}" in
        "${GCC_COMMUNITY_VERSION}")
            build_gcc_optimized_community || return $?
            ;;
        14.4.0|12.5.0)
            build_gcc_optimized_target_defaults || return $?
            ;;
        *)
            log_message "ERROR: no optimized gcc build for ${SOFTWARE_VERSION}"
            log_message "ERROR: optimized supports ${GCC_COMMUNITY_VERSION} (openEuler community) and 14.4.0/12.5.0 (Kunpeng target defaults)"
            return 30
            ;;
    esac
}
