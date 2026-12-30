#!/usr/bin/env bash
#
# Tuned variant of the gcc case.  It has two paths, selected by the requested
# version:
#
#   * 12.3.1 — the openEuler community compiler (https://gitcode.com/openeuler/gcc,
#     branch master, BASE-VER 12.3.1, i.e. upstream 12.3.0 plus openEuler
#     patches).  The source tree is fetched at a pinned commit so the build can be
#     reproduced.  On aarch64 the compiler is built with no target default at
#     all: the tuned leg is produced by the SPEC config, which compiles every
#     benchmark with `-mcpu=hip12` (a core name only the community tree knows).
#     The runner must therefore be that core, part 0xd06, and a different part
#     fails the build instead of emitting instructions it cannot run.  On x86_64
#     the host flag set selects the `x86-64-vN` baseline plus the host-resolved
#     `-mtune` through configure.
#   * 14.4.0 / 12.5.0 — the official upstream release tarball that `base` uses,
#     configured with the same options plus the Kunpeng 920 target defaults
#     `--with-arch=armv8.2-a --with-tune=tsv110` (aarch64 only).
#
# Both paths keep the benchmark command, data set, copy count, iteration count,
# metric parsing and output contract identical to `base`.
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
GCC_COMMUNITY_PROBE_NAME="optimized-community-probe.txt"
GCC_CPUINFO_FILE="${GCC_CPUINFO_FILE:-/proc/cpuinfo}"

# Path 2: upstream release tarball with Kunpeng 920 target defaults.
GCC_TARGET_ARCH="armv8.2-a"
GCC_TARGET_TUNE="tsv110"
GCC_TARGET_PROBE_NAME="optimized-target-probe.txt"

# Target flags chosen by gcc_optimized_detect_target: configure flags for the
# x86_64/upstream legs and SPEC config flags for the community aarch64 leg.
GCC_ARCH_TUNE_FLAGS=()
GCC_SPEC_CFG_FLAGS=()
GCC_TUNED_MARKER=""
GCC_CPU_IDENTITY="unknown"

gcc_optimized_cpu_field() {
    local wanted="$1"

    awk -F: -v key="${wanted}" \
        '$1 ~ "^[[:space:]]*" key "[[:space:]]*$" {gsub(/^[[:space:]]+|[[:space:]]+$/, "", $2); print tolower($2); exit}' \
        "${GCC_CPUINFO_FILE}" 2>/dev/null
}

gcc_optimized_cpu_model_name() {
    awk -F: '/^model name[[:space:]]*:/ {sub(/^[[:space:]]+/, "", $2); print $2; exit}' \
        "${GCC_CPUINFO_FILE}" 2>/dev/null
}

# Requires the aarch64 runner to be the Kunpeng 950 core.  The community tree
# knows its name but nothing here builds the compiler with it: the tuned SPEC
# config compiles every benchmark with -mcpu=hip12, so a different part would get
# instructions it cannot run.
gcc_optimized_detect_aarch64_target() {
    local implementer part

    if [[ ! -r "${GCC_CPUINFO_FILE}" ]]; then
        log_message "ERROR: cannot read ${GCC_CPUINFO_FILE} to identify the CPU"
        return 30
    fi
    implementer="$(gcc_optimized_cpu_field 'CPU implementer')"
    part="$(gcc_optimized_cpu_field 'CPU part')"
    if [[ "${part}" != "${GCC_AARCH64_TUNED_PART}" ]]; then
        log_message "ERROR: the optimized 12.3.1 leg compiles SPEC CPU2017 with -mcpu=${GCC_AARCH64_TUNED_CORE}"
        log_message "ERROR: that core requires CPU part ${GCC_AARCH64_TUNED_PART} (Kunpeng 950); this machine reports implementer '${implementer:-unknown}' part '${part:-unknown}'"
        return 30
    fi
    GCC_CPU_IDENTITY="implementer=${implementer:-unknown} part=${part} core=${GCC_AARCH64_TUNED_CORE}"
    GCC_ARCH_TUNE_FLAGS=()
    GCC_SPEC_CFG_FLAGS=("-mcpu=${GCC_AARCH64_TUNED_CORE}")
    GCC_TUNED_MARKER="${GCC_AARCH64_TUNED_CORE}"
    log_message "detected aarch64 CPU ${GCC_CPU_IDENTITY}; SPEC CPU2017 will be compiled with ${GCC_SPEC_CFG_FLAGS[0]}"
}

# Derives the x86_64 baseline from the host flag set and the tuning from the
# host compiler's own native resolution.  The host compiler is the same 12.3.1
# baseline, so the resolved tune name is a value the built compiler understands.
gcc_optimized_detect_x86_target() {
    local flags level="" tune="generic" host_gcc_version="unknown"

    if [[ ! -r "${GCC_CPUINFO_FILE}" ]]; then
        log_message "ERROR: cannot read ${GCC_CPUINFO_FILE} to identify the CPU"
        return 30
    fi
    flags="$(awk '/^flags[[:space:]]*:/ {print " " $0 " "; exit}' "${GCC_CPUINFO_FILE}")"
    if [[ "${flags}" == *" avx512f "* ]]; then
        level="x86-64-v4"
    elif [[ "${flags}" == *" avx2 "* ]]; then
        level="x86-64-v3"
    elif [[ "${flags}" == *" sse4_2 "* ]]; then
        level="x86-64-v2"
    else
        level="x86-64"
    fi
    if command -v gcc >/dev/null 2>&1; then
        host_gcc_version="$(gcc -dumpversion 2>/dev/null || printf 'unknown')"
        tune="$(gcc -mtune=native -Q --help=target 2>/dev/null | \
            awk '$1 == "-mtune=" {print $NF; exit}')"
        if [[ -z "${tune}" || "${tune}" == "-mtune=" ]]; then
            tune="generic"
        fi
    fi
    GCC_CPU_IDENTITY="model=$(gcc_optimized_cpu_model_name | tr -d '\n') baseline=${level} host_gcc=${host_gcc_version}"
    GCC_ARCH_TUNE_FLAGS=("--with-arch=${level}" "--with-tune=${tune}")
    GCC_SPEC_CFG_FLAGS=()
    GCC_TUNED_MARKER="${level}/${tune}"
    log_message "detected x86_64 target ${GCC_CPU_IDENTITY} tune=${tune}"
}

gcc_optimized_detect_target() {
    GCC_CPU_IDENTITY="unknown"
    GCC_ARCH_TUNE_FLAGS=()
    GCC_SPEC_CFG_FLAGS=()
    GCC_TUNED_MARKER=""
    case "${EXPECTED_ARCH}" in
        aarch64) gcc_optimized_detect_aarch64_target ;;
        x86_64) gcc_optimized_detect_x86_target ;;
        *)
            log_message "ERROR: unsupported architecture for the gcc optimized variant: ${EXPECTED_ARCH}"
            return 30
            ;;
    esac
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

gcc_optimized_configure_and_build() {
    local configure_flags=("$@")
    local configure_options_text
    local -a configure_command=(
        "${SRC_DIR}/configure"
        "--prefix=${INSTALL_DIR}"
    )

    configure_command+=("${GCC_OPTIMIZED_CONFIGURE_OPTIONS[@]}")
    if [[ "${#configure_flags[@]}" -gt 0 ]]; then
        configure_command+=("${configure_flags[@]}")
    fi
    configure_options_text="$(printf '%s ' "${GCC_OPTIMIZED_CONFIGURE_OPTIONS[@]}")"
    if [[ "${#configure_flags[@]}" -gt 0 ]]; then
        log_message "configuring GCC ${SOFTWARE_VERSION} with ${configure_flags[*]}"
    else
        log_message "configuring GCC ${SOFTWARE_VERSION} without target defaults (tuning happens in the SPEC config)"
    fi
    mkdir -p "${BUILD_DIR}"
    if ! (
        cd "${BUILD_DIR}"
        "${configure_command[@]}"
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
    GCC_OPTIMIZATION_CONFIGURE_FLAGS=""
    if [[ "${#configure_flags[@]}" -gt 0 ]]; then
        GCC_OPTIMIZATION_CONFIGURE_FLAGS="$(printf '%s ' "${configure_flags[@]}")"
    fi
    GCC_OPTIMIZATION_SPEC_CFG_FLAGS=""
    if [[ "${#GCC_SPEC_CFG_FLAGS[@]}" -gt 0 ]]; then
        GCC_OPTIMIZATION_SPEC_CFG_FLAGS="$(printf '%s ' "${GCC_SPEC_CFG_FLAGS[@]}")"
    fi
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

# Reads the target defaults back out of the compiler that was just installed and
# requires the configure flags that were passed to appear in its own `-v` line.
# The community aarch64 leg passes none: its tuning lives in the SPEC config, so
# the probe instead rejects a compiler that was built with a baked-in target
# default.  A build that keeps a default nobody asked for is not what we measured.
gcc_optimized_verify_target_flags() {
    local probe_file="$1" configure_line flag target_help march_value="" mcpu_value="" mtune_value=""

    if ! "${GCC_BIN}" -Q --help=target > "${probe_file}" 2>&1; then
        log_message "ERROR: the built compiler cannot report its target defaults"
        return 40
    fi
    # `gcc -v` prints the flags on its "Configured with:" line; the last line is
    # the version banner, so match the configure line explicitly.
    configure_line="$("${GCC_BIN}" -v 2>&1 | grep -F 'Configured with:' | head -n 1)"
    if [[ -z "${configure_line}" ]]; then
        log_message "ERROR: the built compiler does not report a Configured-with line"
        return 40
    fi
    if [[ "${#GCC_ARCH_TUNE_FLAGS[@]}" -gt 0 ]]; then
        for flag in "${GCC_ARCH_TUNE_FLAGS[@]}"; do
            if [[ "${configure_line}" != *"${flag}"* ]]; then
                log_message "ERROR: the built compiler was not configured with ${flag}"
                return 40
            fi
        done
    elif [[ "${configure_line}" == *"--with-cpu="* ]]; then
        log_message "ERROR: the tuned compiler must be built without --with-cpu: ${configure_line}"
        return 40
    fi
    # GCC prints an empty value for these rows when the default comes from the
    # generic target, so an empty field means "unset", not "unparsed".
    march_value="$(awk '$1 == "-march=" {print $NF}' "${probe_file}")"
    mcpu_value="$(awk '$1 == "-mcpu=" {print $NF}' "${probe_file}")"
    mtune_value="$(awk '$1 == "-mtune=" {print $NF}' "${probe_file}")"
    [[ "${march_value}" == "-march=" ]] && march_value=""
    [[ "${mcpu_value}" == "-mcpu=" ]] && mcpu_value=""
    [[ "${mtune_value}" == "-mtune=" ]] && mtune_value=""
    target_help="-march=${march_value:-unset} -mcpu=${mcpu_value:-unset} -mtune=${mtune_value:-unset}"
    if [[ "${#GCC_ARCH_TUNE_FLAGS[@]}" -gt 0 && "${target_help}" == "-march=unset -mcpu=unset -mtune=unset" ]]; then
        # Not fatal: the configure line above is the authoritative evidence.  GCC
        # 12.3 leaves these rows empty for defaults that come from --with-cpu.
        log_message "note: the help output shows no explicit -march/-mcpu/-mtune default; relying on the configure line"
    fi
    if [[ "${#GCC_SPEC_CFG_FLAGS[@]}" -gt 0 ]]; then
        GCC_PROBE_RESULT="configured without target defaults; ${target_help}; SPEC CPU2017 compiles with ${GCC_SPEC_CFG_FLAGS[*]}"
    elif [[ "${#GCC_ARCH_TUNE_FLAGS[@]}" -gt 0 ]]; then
        GCC_PROBE_RESULT="configured with ${GCC_ARCH_TUNE_FLAGS[*]}; ${target_help}"
    else
        GCC_PROBE_RESULT="configured without target defaults; ${target_help}"
    fi
    log_message "verified target defaults: ${GCC_PROBE_RESULT}"
}

gcc_optimized_verify_community_flag() {
    local probe_file="$1" probe_source="${PERF_WORK_DIR}/community-probe.c"
    local probe_object="${PERF_WORK_DIR}/community-probe.o"
    local probe_flag="${GCC_SPEC_CFG_FLAGS[0]:-}"

    # The tuned core only exists in the community tree, so a successful compile
    # proves the openEuler AArch64 patches really landed in the binary and that
    # the exact flag the SPEC config passes is accepted.
    if [[ "${EXPECTED_ARCH}" != "aarch64" ]]; then
        return 0
    fi
    if [[ -z "${probe_flag}" ]]; then
        log_message "ERROR: the optimized aarch64 leg has no SPEC compile flag to verify"
        return 40
    fi
    printf 'int main(void) { return 0; }\n' > "${probe_source}"
    if ! "${GCC_BIN}" -O2 "${probe_flag}" -c \
        "${probe_source}" -o "${probe_object}" 2>> "${probe_file}"; then
        log_message "ERROR: the installed compiler does not accept ${probe_flag}"
        log_message "ERROR: the build does not contain the openEuler AArch64 patches"
        return 40
    fi
    printf '%s accepted by %s\n' "${probe_flag}" "${GCC_BIN}" >> "${probe_file}"
    rm -f "${probe_source}" "${probe_object}"
    log_message "verified the community compiler accepts ${probe_flag}, the flag the SPEC config will pass"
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
    "cpu": env("GCC_CPU_IDENTITY"),
    "compiler": {
        "description": env("GCC_OPTIMIZATION_DESCRIPTION"),
        "version_string": env("GCC_VERSION_STRING"),
        "install_dir": env("INSTALL_DIR"),
        "configure_options": words("GCC_OPTIMIZED_CONFIGURE_OPTIONS_TEXT"),
    },
    "optimization": {
        "kind": kind,
        "configure_flags": words("GCC_OPTIMIZATION_CONFIGURE_FLAGS"),
        "spec_cfg_flags": words("GCC_OPTIMIZATION_SPEC_CFG_FLAGS"),
        "tuned_marker": env("GCC_TUNED_MARKER"),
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
    }
else:
    document["compiler"]["source"] = {
        "base": env("GCC_SOURCE_BASE"),
        "archive": "gcc-{0}.tar.xz".format(env("SOFTWARE_VERSION")),
        "sha256": env("GCC_SOURCE_SHA256"),
    }

with open(sys.argv[1], "w", encoding="utf-8") as handle:
    json.dump(document, handle, ensure_ascii=False, indent=2, sort_keys=False)
    handle.write("\n")
PY
    [[ -s "${output}" ]]
}

gcc_optimized_record() {
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR INSTALL_DIR
    export GCC_VERSION_STRING GCC_OPTIMIZED_CONFIGURE_OPTIONS_TEXT
    export GCC_OPTIMIZATION_KIND GCC_OPTIMIZATION_DESCRIPTION
    export GCC_OPTIMIZATION_CONFIGURE_FLAGS GCC_OPTIMIZATION_SPEC_CFG_FLAGS
    export GCC_PROBE_FILENAME GCC_PROBE_RESULT
    export GCC_CPU_IDENTITY GCC_TUNED_MARKER
    export GCC_SOURCE_BASE GCC_SOURCE_SHA256
    export GCC_COMMUNITY_REPOSITORY GCC_COMMUNITY_REF GCC_COMMUNITY_VERSION
    export GCC_COMMUNITY_SOURCE_COMMIT GCC_COMMUNITY_SOURCE_TREE
    gcc_optimized_write_build_variant "${RESULTS_DIR}/build_variant.json" || {
        log_message "ERROR: failed to record the optimized build provenance"
        return 40
    }
}

build_gcc_optimized_community() {
    local probe_file="${RESULTS_DIR}/${GCC_COMMUNITY_PROBE_NAME}"

    gcc_optimized_detect_target || return $?
    gcc_optimized_install_community_dependencies || return $?
    gcc_optimized_fetch_community_source || return $?
    gcc_optimized_configure_and_build "${GCC_ARCH_TUNE_FLAGS[@]}" || return $?
    gcc_optimized_verify_installation || return $?
    gcc_optimized_verify_target_flags "${probe_file}" || return $?
    gcc_optimized_verify_community_flag "${probe_file}" || return $?

    GCC_OPTIMIZATION_KIND="community-source"
    if [[ "${#GCC_SPEC_CFG_FLAGS[@]}" -gt 0 ]]; then
        GCC_OPTIMIZATION_DESCRIPTION="openEuler community gcc ${GCC_COMMUNITY_VERSION} (upstream 12.3.0 plus openEuler patches) from a pinned commit; the aarch64 SPEC run compiles every benchmark with ${GCC_SPEC_CFG_FLAGS[0]}"
    else
        GCC_OPTIMIZATION_DESCRIPTION="openEuler community gcc ${GCC_COMMUNITY_VERSION} (upstream 12.3.0 plus openEuler patches) from a pinned commit, tuned through the compiler's default target flags"
    fi
    GCC_PROBE_FILENAME="${GCC_COMMUNITY_PROBE_NAME}"
    gcc_optimized_record || return $?
    log_message "GCC ${SOFTWARE_VERSION} openEuler community compiler is ready at ${GCC_BIN}"
}

build_gcc_optimized_target_defaults() {
    local probe_file="${RESULTS_DIR}/${GCC_TARGET_PROBE_NAME}"

    if [[ "${EXPECTED_ARCH}" != "aarch64" ]]; then
        log_message "ERROR: the ${SOFTWARE_VERSION} target-defaults build only supports aarch64"
        return 30
    fi
    GCC_ARCH_TUNE_FLAGS=(
        "--with-arch=${GCC_TARGET_ARCH}"
        "--with-tune=${GCC_TARGET_TUNE}"
    )
    GCC_SPEC_CFG_FLAGS=()
    GCC_TUNED_MARKER="${GCC_TARGET_TUNE}"
    GCC_CPU_IDENTITY="model=$(gcc_optimized_cpu_model_name | tr -d '\n')"
    prepare_gcc_source || return $?
    gcc_optimized_configure_and_build "${GCC_ARCH_TUNE_FLAGS[@]}" || return $?
    gcc_optimized_verify_installation || return $?
    gcc_optimized_verify_target_flags "${probe_file}" || return $?

    GCC_OPTIMIZATION_KIND="aarch64-target-defaults"
    GCC_OPTIMIZATION_DESCRIPTION="same official GCC release tarball and configure options as the base variant, plus the Kunpeng 920 AArch64 target defaults"
    GCC_PROBE_FILENAME="${GCC_TARGET_PROBE_NAME}"
    gcc_optimized_record || return $?
    log_message "GCC ${SOFTWARE_VERSION} Kunpeng-tuned compiler is ready at ${GCC_BIN}"
}

build_gcc_optimized() {
    initialize_runtime || return $?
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
            log_message "ERROR: optimized supports ${GCC_COMMUNITY_VERSION} (community, aarch64 and x86_64) and 14.4.0/12.5.0 (Kunpeng target defaults, aarch64)"
            return 30
            ;;
    esac
}
