#!/usr/bin/env bash
# ==============================================================================
# mysql 8.0.43 optimized builder -- A-FOT AutoCFGO feedback compilation.
# ==============================================================================
# The aarch64 optimized variant builds Percona Server 8.0.43-34 from source and
# lets A-FOT drive the feedback-compilation flow described in the Kunpeng
# "Percona Server 8.0.43 A-FOT" guide:
#
#   01 plain build -> 02 run the real Sysbench workload
#   -> 03 CFGO-PGO instrumented build -> 04 sample
#   -> 05 context-sensitive CFGO build -> 06 sample
#   -> 07 BOLT-instrumented build -> 08 sample -> 09 BOLT final layout
#
# The previous prebuilt BoostDB package is gone: its source patch can no longer
# be enabled, so the only way to measure the tuning is to reproduce the feedback
# compilation here.  Unlike the vendor package, a source build can pin real
# provenance, so the build records the Percona tag, the A-FOT commit, the
# compiler/Boost archive sha256, the profiled workload, the completed substages
# and the deployed mysqld hash.  Every later stage re-reads that record.
#
# This builder changes user space only: it never writes OS or BIOS knobs (no
# sysctl, /proc/sys, /sys, CPU governor, THP, hugepage, tuned or BIOS/MSR
# changes).  It builds on the runner host, in this task's private directory, and
# only the measurement itself runs in the 8U32G container - the same boundary
# the base variant already uses for its official tarball.
#
# It therefore:
#   1. refuses architectures other than aarch64, where the A-FOT flow does not
#      apply, and falls back to the upstream tarball there (stock, recorded as
#      such)
#   2. installs the host tools and development packages the Percona build needs,
#      including the A-FOT compiler and llvm-bolt
#   3. fetches the pinned Percona source, GCC 12.3.1, Boost 1.77 and A-FOT,
#      verifying what can be verified and recording the rest
#   4. performs the plain build itself (A-FOT substage 01) so the profiling
#      dataset can be prepared before sampling starts
#   5. builds the pinned Sysbench client and prepares 20 x 1,000,000-row tables
#   6. runs A-FOT from substage 02 to substage 09 against the measured server
#      configuration
#   7. verifies the final mysqld, records its provenance and only then writes
#      build_variant.json
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${SCRIPT_DIR}/scripts/builders/base.sh"

set -euo pipefail

MYSQL_AFOT_DATASET_TABLES=20
MYSQL_AFOT_DATASET_ROWS=1000000

# Resolved archive paths.  Each fetch function prefers the prefetched copy in
# MYSQL_OFFLINE_DIR and otherwise downloads into the task work directory; these
# globals keep the path that was actually used so provenance hashes the file
# that was built from.
MYSQL_AFOT_SOURCE_ARCHIVE_PATH=""
MYSQL_AFOT_COMPILER_ARCHIVE_PATH=""
MYSQL_AFOT_BOOST_ARCHIVE_PATH=""

mysql_optimized_is_aarch64() {
    [[ "${EXPECTED_ARCH}" == "${MYSQL_OPTIMIZED_ARCH}" ]]
}

mysql_optimized_require_platform() {
    if ! mysql_optimized_is_aarch64; then
        log_message "ERROR: the A-FOT AutoCFGO build supports ${MYSQL_OPTIMIZED_ARCH} only; there is no optimized MySQL build for ${EXPECTED_ARCH}"
        return 30
    fi
    if [[ "${SOFTWARE_VERSION}" != "${MYSQL_OPTIMIZED_VERSION}" ]]; then
        log_message "ERROR: the A-FOT build produces Percona Server ${MYSQL_OPTIMIZED_SOURCE_TAG}, this case builds ${SOFTWARE_VERSION}"
        return 30
    fi
}

# Host tools and development packages the Percona build and A-FOT need.  The
# packages are installed only when a command or header is missing, so an
# already-provisioned runner is left untouched.  --skip-unavailable keeps a
# package that this openEuler minor release does not carry from blocking the
# others; the command checks below are the real contract.
mysql_afot_require_tools() {
    local command_name
    local -a missing_commands=()
    local -a packages=(
        git cmake make gcc gcc-c++ bison ncurses-devel openssl-devel
        libtirpc-devel rpcgen perl python3 tar gzip xz llvm-bolt perf
        gmp gmp-devel mpfr mpfr-devel libmpc libmpc-devel libcurl-devel
        readline-devel zlib-devel openldap-devel libatomic automake libtool
        autoconf pkgconf-pkg-config libaio-devel numactl util-linux patch
        gawk findutils sed grep coreutils
    )
    local -a commands=(
        cmake make gcc g++ bison perl python3 git curl tar xz patch
        llvm-bolt perf taskset timeout nproc sha256sum awk sed grep find
    )

    for command_name in "${commands[@]}"; do
        if ! command -v "${command_name}" >/dev/null 2>&1; then
            missing_commands+=("${command_name}")
        fi
    done
    if [[ "${#missing_commands[@]}" -eq 0 ]]; then
        log_message "A-FOT build toolchain is already present"
        return 0
    fi
    if ! command -v dnf >/dev/null 2>&1; then
        log_message "ERROR: dnf is required to install the A-FOT build toolchain (missing: ${missing_commands[*]})"
        return 30
    fi
    log_message "installing the A-FOT build toolchain (missing: ${missing_commands[*]})"
    mysql_afot_install_packages "${packages[@]}" || return $?
    for command_name in "${commands[@]}"; do
        if ! command -v "${command_name}" >/dev/null 2>&1; then
            log_message "ERROR: required A-FOT build command remains unavailable: ${command_name}"
            return 30
        fi
    done
    log_message "A-FOT build toolchain is ready"
}

# Install packages one by one.  openEuler's dnf rejects one unknown name in the
# transaction, and this case only cares that the commands below become
# available, so a package this release does not carry must not block the rest.
# Every caller verifies the commands afterwards.
mysql_afot_install_packages() {
    local package output
    local -a dnf_command=(dnf --setopt=install_weak_deps=False)
    local -a runner=()

    [[ -z "${PERF_PROXY:-}" ]] || dnf_command+=("--setopt=proxy=${PERF_PROXY}")
    if [[ "$(id -u)" -ne 0 ]]; then
        if ! command -v sudo >/dev/null 2>&1; then
            log_message "ERROR: sudo is required to install the A-FOT build toolchain"
            return 30
        fi
        runner=(sudo -n)
    fi
    for package in "$@"; do
        if rpm -q "${package}" >/dev/null 2>&1; then
            continue
        fi
        if output="$("${runner[@]}" "${dnf_command[@]}" install -y "${package}" 2>&1)"; then
            log_message "installed ${package}"
        else
            log_message "NOTICE: dnf could not install ${package}: $(tail -n 3 <<< "${output}" | tr '\n' ' ')"
        fi
    done
    return 0
}

# Download URL -> path, with optional fallback URLs.  PERF_PROXY is honoured
# because the non-blue workflow reaches the internet through the task proxy.
# GitHub codeload in particular stalls or drops large transfers, so every
# attempt resumes the previous partial file and aborts a stalled transfer
# instead of waiting forever.
mysql_afot_download() {
    local destination="$1"
    shift
    local -a urls=("$@")
    local -a base_options=(
        -fSL --http1.1 --connect-timeout 30
        --retry 10 --retry-delay 10 --retry-all-errors
        --speed-limit 10240 --speed-time 180
    )
    local candidate part index=0

    if [[ -s "${destination}" ]]; then
        log_message "reusing cached archive ${destination}"
        return 0
    fi
    [[ -z "${PERF_PROXY:-}" ]] || base_options+=(--proxy "${PERF_PROXY}")
    for candidate in "${urls[@]}"; do
        [[ -n "${candidate}" ]] || continue
        index=$((index + 1))
        part="${destination}.part.${index}"
        log_message "downloading ${candidate}"
        if [[ -s "${part}" ]]; then
            log_message "resuming ${part} ($(du -h "${part}" | cut -f1) already received)"
            if curl "${base_options[@]}" -C - -o "${part}" "${candidate}"; then
                mv -f "${part}" "${destination}"
                log_message "downloaded $(basename "${destination}")"
                return 0
            fi
        fi
        if curl "${base_options[@]}" -o "${part}" "${candidate}"; then
            mv -f "${part}" "${destination}"
            log_message "downloaded $(basename "${destination}")"
            return 0
        fi
        log_message "download failed: ${candidate}"
    done
    log_message "ERROR: cannot download $(basename "${destination}")"
    return 30
}

# Resolve an archive to the path the build should use: the prefetched copy in
# MYSQL_OFFLINE_DIR when present, otherwise a download into `destination`.
# Only the chosen path goes to stdout; all diagnostics go to stderr so callers
# can capture the result with $(...).
mysql_afot_archive_path() {
    local name="$1" destination="$2"
    shift 2
    local offline="${MYSQL_OFFLINE_DIR}/${name}"

    if [[ -s "${offline}" ]]; then
        log_message "using prefetched archive ${offline}" >&2
        printf '%s\n' "${offline}"
        return 0
    fi
    mysql_afot_download "${destination}" "$@" >&2 || return $?
    printf '%s\n' "${destination}"
}

mysql_afot_extract_percona_archive() {
    local archive="$1" extracted
    log_message "extracting $(basename "${archive}")"
    if ! tar -xzf "${archive}" -C "${MYSQL_AFOT_WORK_DIR}"; then
        if [[ "${archive}" != "${MYSQL_OFFLINE_DIR}/"* ]]; then
            rm -f -- "${archive}"
            log_message "ERROR: $(basename "${archive}") is not a usable archive; dropping it"
        else
            log_message "ERROR: $(basename "${archive}") is not a usable archive; keeping the prefetched copy"
        fi
        return 30
    fi
    extracted="$(find "${MYSQL_AFOT_WORK_DIR}" -maxdepth 1 -type d -name 'percona-server*' | head -n 1)"
    if [[ -z "${extracted}" ]]; then
        log_message "ERROR: ${archive} did not unpack a percona-server tree"
        return 30
    fi
    rm -rf -- "${MYSQL_AFOT_SOURCE_DIR}"
    mv -- "${extracted}" "${MYSQL_AFOT_SOURCE_DIR}" || return 30
}

mysql_afot_clone_percona() {
    log_message "cloning ${MYSQL_OPTIMIZED_SOURCE_REPO} at ${MYSQL_OPTIMIZED_SOURCE_TAG}"
    rm -rf -- "${MYSQL_AFOT_SOURCE_DIR}"
    git clone --quiet --depth 1 --branch "${MYSQL_OPTIMIZED_SOURCE_TAG}" \
        "${MYSQL_OPTIMIZED_SOURCE_REPO}" "${MYSQL_AFOT_SOURCE_DIR}" || {
        rm -rf -- "${MYSQL_AFOT_SOURCE_DIR}"
        return 30
    }
}

mysql_afot_fetch_percona() {
    local archive

    if [[ -d "${MYSQL_AFOT_SOURCE_DIR}/.git" || -f "${MYSQL_AFOT_SOURCE_DIR}/MYSQL_VERSION" ]]; then
        log_message "reusing the Percona source tree at ${MYSQL_AFOT_SOURCE_DIR}"
        if [[ -s "${MYSQL_OFFLINE_DIR}/${MYSQL_OPTIMIZED_SOURCE_ARCHIVE}" ]]; then
            MYSQL_AFOT_SOURCE_ARCHIVE_PATH="${MYSQL_OFFLINE_DIR}/${MYSQL_OPTIMIZED_SOURCE_ARCHIVE}"
        else
            MYSQL_AFOT_SOURCE_ARCHIVE_PATH="${MYSQL_AFOT_WORK_DIR}/${MYSQL_OPTIMIZED_SOURCE_ARCHIVE}"
        fi
    else
        archive="$(mysql_afot_archive_path \
            "${MYSQL_OPTIMIZED_SOURCE_ARCHIVE}" \
            "${MYSQL_AFOT_WORK_DIR}/${MYSQL_OPTIMIZED_SOURCE_ARCHIVE}" \
            "${MYSQL_OPTIMIZED_SOURCE_URL}" "${MYSQL_OPTIMIZED_SOURCE_FALLBACK_URL}")" || return $?
        MYSQL_AFOT_SOURCE_ARCHIVE_PATH="${archive}"
        if mysql_afot_extract_percona_archive "${archive}"; then
            log_message "Percona source unpacked from $(basename "${archive}")"
        else
            log_message "NOTICE: the Percona archive is unavailable; falling back to a shallow git clone"
            mysql_afot_clone_percona || {
                log_message "ERROR: cannot obtain the Percona source for ${MYSQL_OPTIMIZED_SOURCE_TAG}"
                return 30
            }
        fi
    fi

    # MySQL 8.0 carries its version in MYSQL_VERSION (not VERSION), and Percona
    # keeps its release number in MYSQL_VERSION_EXTRA.
    if [[ ! -f "${MYSQL_AFOT_SOURCE_DIR}/MYSQL_VERSION" ]] || \
       ! grep -qx 'MYSQL_VERSION_MAJOR=8' "${MYSQL_AFOT_SOURCE_DIR}/MYSQL_VERSION" || \
       ! grep -qx 'MYSQL_VERSION_MINOR=0' "${MYSQL_AFOT_SOURCE_DIR}/MYSQL_VERSION" || \
       ! grep -qx 'MYSQL_VERSION_PATCH=43' "${MYSQL_AFOT_SOURCE_DIR}/MYSQL_VERSION" || \
       ! grep -qx 'MYSQL_VERSION_EXTRA=-34' "${MYSQL_AFOT_SOURCE_DIR}/MYSQL_VERSION"; then
        log_message "ERROR: ${MYSQL_AFOT_SOURCE_DIR}/MYSQL_VERSION is not Percona Server 8.0.43-34:"
        head -n 10 "${MYSQL_AFOT_SOURCE_DIR}/MYSQL_VERSION" 2>/dev/null || true
        return 30
    fi
    log_message "Percona source is ready: ${MYSQL_OPTIMIZED_SOURCE_TAG}"
}

mysql_afot_fetch_compiler() {
    local archive
    local gcc_version

    if [[ -x "${MYSQL_AFOT_COMPILER_DIR}/bin/gcc" ]]; then
        log_message "reusing the A-FOT compiler at ${MYSQL_AFOT_COMPILER_DIR}"
        if [[ -s "${MYSQL_OFFLINE_DIR}/${MYSQL_OPTIMIZED_COMPILER_ARCHIVE}" ]]; then
            MYSQL_AFOT_COMPILER_ARCHIVE_PATH="${MYSQL_OFFLINE_DIR}/${MYSQL_OPTIMIZED_COMPILER_ARCHIVE}"
        else
            MYSQL_AFOT_COMPILER_ARCHIVE_PATH="${MYSQL_AFOT_WORK_DIR}/${MYSQL_OPTIMIZED_COMPILER_ARCHIVE}"
        fi
    else
        archive="$(mysql_afot_archive_path \
            "${MYSQL_OPTIMIZED_COMPILER_ARCHIVE}" \
            "${MYSQL_AFOT_WORK_DIR}/${MYSQL_OPTIMIZED_COMPILER_ARCHIVE}" \
            "${MYSQL_OPTIMIZED_COMPILER_URL}")" || return $?
        MYSQL_AFOT_COMPILER_ARCHIVE_PATH="${archive}"
        log_message "extracting $(basename "${archive}")"
        tar -xzf "${archive}" -C "${MYSQL_AFOT_WORK_DIR}" || return 30
        if [[ ! -x "${MYSQL_AFOT_COMPILER_DIR}/bin/gcc" ]]; then
            log_message "ERROR: ${MYSQL_OPTIMIZED_COMPILER_ARCHIVE} did not unpack ${MYSQL_AFOT_COMPILER_DIR}/bin/gcc"
            return 30
        fi
    fi
    gcc_version="$("${MYSQL_AFOT_COMPILER_DIR}/bin/gcc" --version 2>/dev/null | head -n 1)"
    if [[ "${gcc_version}" != *12.3.1* ]]; then
        log_message "ERROR: the A-FOT compiler is '${gcc_version}', expected GCC 12.3.1"
        return 30
    fi
    log_message "A-FOT compiler: ${gcc_version}"
}

mysql_afot_fetch_boost() {
    local archive

    if [[ -f "${MYSQL_AFOT_BOOST_DIR}/boost/version.hpp" ]]; then
        log_message "reusing Boost at ${MYSQL_AFOT_BOOST_DIR}"
        if [[ -s "${MYSQL_OFFLINE_DIR}/${MYSQL_OPTIMIZED_BOOST_ARCHIVE}" ]]; then
            MYSQL_AFOT_BOOST_ARCHIVE_PATH="${MYSQL_OFFLINE_DIR}/${MYSQL_OPTIMIZED_BOOST_ARCHIVE}"
        else
            MYSQL_AFOT_BOOST_ARCHIVE_PATH="${MYSQL_AFOT_WORK_DIR}/${MYSQL_OPTIMIZED_BOOST_ARCHIVE}"
        fi
        return 0
    fi
    archive="$(mysql_afot_archive_path \
        "${MYSQL_OPTIMIZED_BOOST_ARCHIVE}" \
        "${MYSQL_AFOT_WORK_DIR}/${MYSQL_OPTIMIZED_BOOST_ARCHIVE}" \
        "${MYSQL_OPTIMIZED_BOOST_URL}" "${MYSQL_OPTIMIZED_BOOST_FALLBACK_URL}")" || return $?
    MYSQL_AFOT_BOOST_ARCHIVE_PATH="${archive}"
    log_message "extracting $(basename "${archive}")"
    tar -xzf "${archive}" -C "${MYSQL_AFOT_WORK_DIR}" || return 30
    if [[ ! -f "${MYSQL_AFOT_BOOST_DIR}/boost/version.hpp" ]]; then
        log_message "ERROR: ${MYSQL_OPTIMIZED_BOOST_ARCHIVE} did not unpack a Boost tree at ${MYSQL_AFOT_BOOST_DIR}"
        return 30
    fi
    log_message "Boost is ready at ${MYSQL_AFOT_BOOST_DIR}"
}

mysql_afot_fetch_tool() {
    local bundle="${MYSQL_OFFLINE_DIR}/A-FOT.bundle"
    local offline_checkout="${MYSQL_OFFLINE_DIR}/A-FOT"

    if [[ -d "${MYSQL_AFOT_REPO_DIR}/.git" ]]; then
        log_message "reusing the A-FOT checkout at ${MYSQL_AFOT_REPO_DIR}"
    elif [[ -d "${offline_checkout}/.git" ]]; then
        log_message "copying the prefetched A-FOT checkout ${offline_checkout}"
        rm -rf -- "${MYSQL_AFOT_REPO_DIR}"
        cp -a -- "${offline_checkout}" "${MYSQL_AFOT_REPO_DIR}" || return 30
    elif [[ -s "${bundle}" ]]; then
        log_message "cloning A-FOT from the prefetched bundle ${bundle}"
        rm -rf -- "${MYSQL_AFOT_REPO_DIR}"
        git clone --quiet "${bundle}" "${MYSQL_AFOT_REPO_DIR}" || return 30
    else
        log_message "cloning ${MYSQL_OPTIMIZED_AFOT_REPO} (${MYSQL_OPTIMIZED_AFOT_BRANCH})"
        rm -rf -- "${MYSQL_AFOT_REPO_DIR}"
        git clone --quiet --depth 1 --branch "${MYSQL_OPTIMIZED_AFOT_BRANCH}" \
            "${MYSQL_OPTIMIZED_AFOT_REPO}" "${MYSQL_AFOT_REPO_DIR}" || return 30
    fi
    if [[ ! -x "${MYSQL_AFOT_REPO_DIR}/a-fot" ]]; then
        if [[ -f "${MYSQL_AFOT_REPO_DIR}/a-fot" ]]; then
            chmod 0750 "${MYSQL_AFOT_REPO_DIR}/a-fot" || return 30
        else
            log_message "ERROR: ${MYSQL_AFOT_REPO_DIR}/a-fot is missing"
            return 30
        fi
    fi
    MYSQL_AFOT_COMMIT="$(git -C "${MYSQL_AFOT_REPO_DIR}" rev-parse HEAD)" || return 30
    log_message "A-FOT is at commit ${MYSQL_AFOT_COMMIT}"
    # a-fot has no --help/--version: it treats any unknown option as an error.
    # Verify the entry point and the AutoCFGO implementation statically instead.
    if [[ ! -s "${MYSQL_AFOT_REPO_DIR}/a-fot" || ! -s "${MYSQL_AFOT_REPO_DIR}/auto_cfgo.sh" ]]; then
        log_message "ERROR: ${MYSQL_AFOT_REPO_DIR} does not contain a-fot and auto_cfgo.sh"
        return 30
    fi
    log_message "A-FOT AutoCFGO entry point is present"
}

# Join the directories of the A-FOT compiler that carry its runtime libraries.
# The installed mysqld embeds them as RPATH, so the same absolute path works on
# the runner host and inside the measurement container.
mysql_afot_compiler_library_path() {
    local -a directories=()
    local candidate
    for candidate in lib64 lib; do
        if [[ -d "${MYSQL_AFOT_COMPILER_DIR}/${candidate}" ]]; then
            directories+=("${MYSQL_AFOT_COMPILER_DIR}/${candidate}")
        fi
    done
    directories+=("${MYSQL_BASE_DIR}/lib/private")
    local joined=""
    for candidate in "${directories[@]}"; do
        joined="${joined:+${joined}:}${candidate}"
    done
    printf '%s\n' "${joined}"
}

mysql_afot_write_env() {
    local env_file="${MYSQL_AFOT_WORK_DIR}/afot-env.sh"
    local cpu_set cpu_node build_jobs
    mkdir -p "${MYSQL_AFOT_WORK_DIR}" || return 30
    # LTO compiles are memory hungry and the runner can expose several hundred
    # CPUs; keep the default bounded so a wide `make -j` cannot exhaust RAM.
    build_jobs="${MYSQL_AFOT_BUILD_JOBS:-$(nproc)}"
    if [[ ! "${build_jobs}" =~ ^[1-9][0-9]*$ ]]; then
        build_jobs=64
    fi
    if (( build_jobs > 64 )); then
        build_jobs=64
    fi
    read -r cpu_set cpu_node < <(select_container_cpu_set) || {
        log_message "ERROR: cannot select the measurement CPUs on NUMA node 3"
        return 40
    }
    [[ -n "${cpu_set}" ]] || {
        log_message "ERROR: cannot select the measurement CPUs on NUMA node 3"
        return 40
    }
    local sysbench_cpus
    sysbench_cpus="$(select_sysbench_cpu_set)" || {
        log_message "ERROR: cannot select a Sysbench CPU set outside the server CPUs"
        return 40
    }
    : > "${env_file}" || return 30
    {
        printf '# generated by scripts/builders/optimized.sh for task %s\n' "${PERF_RUN_ID}"
        printf "MYSQL_SOURCE_PATH='%s'\n" "${MYSQL_AFOT_SOURCE_DIR}"
        printf "MYSQL_INSTALL_PATH='%s'\n" "${MYSQL_BASE_DIR}"
        printf "BOOST_PATH='%s'\n" "${MYSQL_AFOT_BOOST_DIR}"
        printf "MYSQL_COMPILER_LIB_DIR='%s'\n" "$(mysql_afot_compiler_library_path)"
        printf "MYSQL_BUILD_JOBS='%s'\n" "${build_jobs}"
        printf 'MYSQL_WITH_LTO=1\n'
        printf "MYSQL_HOST='%s'\n" "${MYSQL_HOST}"
        printf "MYSQL_PORT='%s'\n" "${MYSQL_PORT}"
        printf "MYSQL_PASSWORD='%s'\n" "${MYSQL_PASSWORD}"
        printf 'MYSQL_READY_TIMEOUT=300\n'
        printf "SYSBENCH_BIN='%s'\n" "${SYSBENCH_BIN}"
        printf "SYSBENCH_LUA_DIR='%s'\n" "${SYSBENCH_LUA_DIR}"
        printf "SYSBENCH_TABLES='%s'\n" "${MYSQL_AFOT_DATASET_TABLES}"
        printf "SYSBENCH_TABLE_SIZE='%s'\n" "${MYSQL_AFOT_DATASET_ROWS}"
        printf 'SYSBENCH_TIME_READ_ONLY_1=300\n'
        printf 'SYSBENCH_TIME_READ_ONLY_2=180\n'
        printf 'SYSBENCH_TIME_READ_WRITE=180\n'
        printf 'SYSBENCH_TIME_WRITE_ONLY=180\n'
        printf 'SYSBENCH_THREADS_READ_ONLY_1=64\n'
        printf 'SYSBENCH_THREADS_READ_ONLY_2=64\n'
        printf 'SYSBENCH_THREADS_READ_WRITE=256\n'
        printf 'SYSBENCH_THREADS_WRITE_ONLY=512\n'
        printf "MEASURE_CPUS='%s'\n" "${cpu_set}"
        printf "SYSBENCH_CPUS='%s'\n" "${sysbench_cpus}"
        printf "MEASURE_NUMA_NODE='%s'\n" "${cpu_node}"
        printf "MYSQL_CONFIG_FILE='%s'\n" "${MYSQL_AFOT_WORK_DIR}/my.cnf"
        printf "AFOT_PROFILING_ROOT='%s'\n" "${MYSQL_AFOT_WORK_DIR}/profiling"
        printf "AFOT_DATASET_DIR='%s'\n" "${MYSQL_AFOT_DATASET_DIR}"
    } >> "${env_file}" || return 30
    chmod 0640 "${env_file}" || return 30
    log_message "profiling pins mysqld to CPUs ${cpu_set} and Sysbench to ${sysbench_cpus} (NUMA ${cpu_node})"
}

mysql_afot_install_scripts() {
    local directory
    directory="$(dirname "${MYSQL_AFOT_BUILD_SCRIPT}")"
    mkdir -p "${directory}" || return 30
    for file in build-percona.sh run-percona.sh; do
        cp "${SCRIPT_DIR}/scripts/afot/${file}" "${directory}/${file}" || return 30
        chmod 0750 "${directory}/${file}" || return 30
    done
    if [[ ! -s "${MYSQL_CONFIG_TEMPLATE}" ]]; then
        log_message "ERROR: the MySQL tuning template is missing: ${MYSQL_CONFIG_TEMPLATE}"
        return 30
    fi
    cp "${MYSQL_CONFIG_TEMPLATE}" "${MYSQL_AFOT_WORK_DIR}/my.cnf" || return 30
    chmod 0640 "${MYSQL_AFOT_WORK_DIR}/my.cnf" || return 30
    MYSQL_AFOT_BUILD_SCRIPT="${directory}/build-percona.sh"
    MYSQL_AFOT_RUN_SCRIPT="${directory}/run-percona.sh"
    export MYSQL_AFOT_BUILD_SCRIPT MYSQL_AFOT_RUN_SCRIPT
}

mysql_afot_write_config() {
    local config="${MYSQL_AFOT_CONFIG}"
    local key value
    : > "${config}" || return 30
    {
        printf '# A-FOT AutoCFGO configuration for this task (%s)\n' "${PERF_RUN_ID}"
        printf 'opt_mode=AutoCFGO\n'
        printf 'work_path=%s\n' "${MYSQL_AFOT_WORK_DIR}/work"
        printf 'run_script=%s\n' "${MYSQL_AFOT_RUN_SCRIPT}"
        printf 'compiler=gcc\n'
        printf 'compiler_path=%s\n' "${MYSQL_AFOT_COMPILER_DIR}"
        printf 'application_name=mysqld\n'
        printf 'bin_file=%s\n' "${MYSQLD_BIN}"
        printf 'stable_root=%s/\n' "${PERF_WORK_DIR}"
        printf 'cleanup_backup_dirs=\n'
        printf '# A-FOT runs the complete flow; the builder only pre-builds a\n'
        printf '# throwaway server so the profiling dataset exists before stage 02.\n'
        printf 'start_substage=01-build-raw\n'
        printf 'build_script=%s\n' "${MYSQL_AFOT_BUILD_SCRIPT}"
        printf 'max_waiting_time=2400\n'
        printf 'perf_time=0\n'
        printf 'check_success=1\n'
        printf 'build_mode=Wrapper\n'
    } >> "${config}" || return 30
    chmod 0640 "${config}" || return 30
    while IFS='=' read -r key value; do
        [[ -z "${key}" || "${key}" == \#* ]] && continue
        log_message "a-fot.ini ${key}=${value}"
    done < "${config}"
}

# A-FOT cannot be started at substage 02 without a previous A-FOT run directory
# to resume from, so the flow always owns stage 01.  The profiling dataset still
# has to exist before stage 02 samples anything, therefore build a throwaway
# server without LTO first, use it only to load the data, and delete it again.
mysql_afot_bootstrap_dir() {
    printf '%s\n' "${MYSQL_AFOT_WORK_DIR}/bootstrap-mysql"
}

mysql_afot_write_bootstrap_env() {
    local env_file="${MYSQL_AFOT_WORK_DIR}/bootstrap-env.sh"
    cp "${MYSQL_AFOT_WORK_DIR}/afot-env.sh" "${env_file}" || return 30
    {
        printf "MYSQL_INSTALL_PATH='%s'\n" "$(mysql_afot_bootstrap_dir)"
        printf 'MYSQL_WITH_LTO=0\n'
    } >> "${env_file}" || return 30
    chmod 0640 "${env_file}" || return 30
}

mysql_afot_bootstrap_build() {
    local log="${RESULTS_DIR}/build/bootstrap-build.log"
    local status=0
    log_message "building a bootstrap server (LTO off) to load the profiling dataset"
    set +e
    (
        cd "${MYSQL_AFOT_WORK_DIR}" &&
        AFOT_ENV_FILE="${MYSQL_AFOT_WORK_DIR}/bootstrap-env.sh" \
        CC="${MYSQL_AFOT_COMPILER_DIR}/bin/gcc" \
        CXX="${MYSQL_AFOT_COMPILER_DIR}/bin/g++" \
        PATH="${MYSQL_AFOT_COMPILER_DIR}/bin:${PATH}" \
        bash "${MYSQL_AFOT_BUILD_SCRIPT}"
    ) 2>&1 | tee "${log}"
    status="${PIPESTATUS[0]}"
    set -e
    if [[ "${status}" -ne 0 ]]; then
        log_message "ERROR: the bootstrap Percona build failed with exit code ${status} (see ${log})"
        return 30
    fi
    if [[ ! -x "$(mysql_afot_bootstrap_dir)/bin/mysqld" ]]; then
        log_message "ERROR: the bootstrap build did not install a mysqld"
        return 40
    fi
    log_message "bootstrap server: $("$(mysql_afot_bootstrap_dir)/bin/mysqld" --version 2>/dev/null)"
}

mysql_afot_mysqld_pids() {
    ps -eo pid=,stat=,comm= | awk '$3 == "mysqld" && $2 !~ /^Z/ {print $1}'
}

mysql_afot_signal_mysqld() {
    local signal="$1"
    shift
    local -a runner=()
    if [[ "$(id -u)" -ne 0 ]] && command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
        runner=(sudo -n)
    fi
    "${runner[@]}" kill "-${signal}" "$@" 2>/dev/null || true
}

mysql_afot_stop_mysqld_services() {
    local service
    local -a runner=()
    if [[ "$(id -u)" -ne 0 ]] && command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
        runner=(sudo -n)
    fi
    command -v systemctl >/dev/null 2>&1 || return 0
    for service in mysqld mysql mariadb; do
        if "${runner[@]}" systemctl is-active --quiet "${service}" 2>/dev/null; then
            log_message "stopping the host ${service} service"
            "${runner[@]}" systemctl stop "${service}" 2>/dev/null || true
        fi
    done
}

mysql_afot_clear_stray_servers() {
    local pids waited=0
    mysql_afot_stop_mysqld_services
    while :; do
        pids="$(mysql_afot_mysqld_pids | tr '\n' ' ')"
        if [[ -z "${pids// /}" ]]; then
            return 0
        fi
        if (( waited == 0 )); then
            log_message "warning: stray mysqld still running after dataset preparation: ${pids}"
            ps -eo pid=,ppid=,lstart=,args= | awk '/[m]ysqld/ {print}' | tee -a "${RESULTS_DIR}/build/profile-dataset.log" >&2 || true
        fi
        mysql_afot_signal_mysqld TERM ${pids}
        sleep 2
        waited=$((waited + 2))
        if (( waited == 10 )); then
            mysql_afot_signal_mysqld KILL ${pids}
        fi
        if (( waited >= 120 )); then
            log_message "ERROR: cannot stop the leftover mysqld processes: ${pids}"
            return 40
        fi
    done
}

mysql_afot_prepare_dataset() {
    local bootstrap_dir log="${RESULTS_DIR}/build/profile-dataset.log"
    bootstrap_dir="$(mysql_afot_bootstrap_dir)"
    log_message "building the pinned Sysbench client for profiling"
    if ! bash "${SCRIPT_DIR}/scripts/prepare_sysbench.sh" \
        "${PERF_WORK_DIR}/sysbench-tools" "${bootstrap_dir}/bin/mysql_config" \
        > "${log}" 2>&1; then
        log_message "ERROR: failed to build the Sysbench client used for profiling (see ${log})"
        return 40
    fi
    log_message "preparing the profiling dataset (${MYSQL_AFOT_DATASET_TABLES} tables x ${MYSQL_AFOT_DATASET_ROWS} rows)"
    if ! AFOT_ENV_FILE="${MYSQL_AFOT_WORK_DIR}/bootstrap-env.sh" \
        bash "${MYSQL_AFOT_RUN_SCRIPT}" --prepare 2>&1 | tee -a "${log}"; then
        log_message "ERROR: failed to prepare the profiling dataset (see ${log})"
        return 40
    fi
    mysql_afot_clear_stray_servers || return 40
    if [[ -n "$(mysql_afot_mysqld_pids)" ]]; then
        log_message "ERROR: a mysqld is still running after dataset preparation; A-FOT refuses to start with one present"
        ps -eo pid=,ppid=,lstart=,args= | awk '/[m]ysqld/ {print}' | tee -a "${log}" >&2
        return 40
    fi
    rm -rf -- "${bootstrap_dir}" || return 30
    log_message "profiling dataset is ready; bootstrap server removed"
}

mysql_afot_run() {
    local log="${RESULTS_DIR}/build/afot.log"
    local status=0
    log_message "running A-FOT AutoCFGO substages 02-09 (this compiles Percona four more times)"
    set +e
    (
        cd "${MYSQL_AFOT_REPO_DIR}" &&
        ./a-fot --config_file "${MYSQL_AFOT_CONFIG}"
    ) 2>&1 | tee "${log}"
    status="${PIPESTATUS[0]}"
    set -e
    if [[ "${status}" -ne 0 ]]; then
        log_message "ERROR: A-FOT failed with exit code ${status} (see ${log})"
        return 30
    fi
    log_message "A-FOT finished; see ${log}"
}

mysql_afot_collect_evidence() {
    local work="${MYSQL_AFOT_WORK_DIR}/work"
    local evidence="${RESULTS_DIR}/build/afot-evidence.txt"
    local -a names=(opt.log run-summary.txt)
    local name path
    local profile_count bolt_count

    : > "${evidence}" || return 30
    for name in "${names[@]}"; do
        path="$(find "${work}" -maxdepth 5 -name "${name}" 2>/dev/null | head -n 1)"
        if [[ -n "${path}" ]]; then
            cp "${path}" "${RESULTS_DIR}/build/${name}" || return 30
            log_message "A-FOT evidence: ${path}"
        fi
    done
    if [[ ! -f "${RESULTS_DIR}/build/opt.log" ]]; then
        log_message "ERROR: A-FOT did not write opt.log under ${work}; the run cannot be verified"
        return 40
    fi
    grep -aE '0[1-9]-[a-z-]+|BOLT|PGO|CFGO' "${RESULTS_DIR}/build/opt.log"         | tail -n 60 >> "${evidence}" || true
    profile_count="$(find "${work}" -name '*.gcda' -o -name '*.profraw' -o -name '*.profdata' -o -name '*.fdata' 2>/dev/null | wc -l)"
    bolt_count="$(find "${work}" -iname '*bolt*' -type f 2>/dev/null | wc -l)"
    printf 'profile_files=%s\nbolt_artifacts=%s\n' "${profile_count}" "${bolt_count}" >> "${evidence}"
    log_message "A-FOT evidence: ${profile_count} profile files, ${bolt_count} BOLT artifacts"
    if (( profile_count == 0 )); then
        log_message "ERROR: A-FOT produced no profile data under ${work}"
        return 40
    fi
    if (( bolt_count == 0 )) && ! grep -aq '09-bolt-optimize' "${RESULTS_DIR}/build/opt.log"; then
        log_message "ERROR: A-FOT never reached the BOLT optimisation substage"
        return 40
    fi
}

# The measurement stage creates a much larger dataset than the profiling one;
# reclaim the build tree and the profiling data so the two do not compete for
# the runner's disk.  The installed server, the compiler runtime it embeds as
# RPATH, the source record and the build logs are kept.
mysql_afot_cleanup_workspace() {
    local -a removable=(
        "${MYSQL_AFOT_SOURCE_DIR}/gcc_build"
        "${MYSQL_AFOT_DATASET_DIR}"
        "${MYSQL_AFOT_WORK_DIR}/profiling/data"
        "${MYSQL_AFOT_WORK_DIR}/perf.data"
    )
    local path size
    for path in "${removable[@]}"; do
        [[ -e "${path}" ]] || continue
        size="$(du -sh "${path}" 2>/dev/null | cut -f1 || true)"
        if rm -rf -- "${path}"; then
            log_message "reclaimed ${size:-unknown} from ${path}"
        else
            log_message "NOTICE: could not reclaim ${path}; the measurement stage may run short of disk"
        fi
    done
    return 0
}

mysql_afot_verify_install() {
    local actual_version banner
    banner="$("${MYSQLD_BIN}" --version 2>/dev/null)" || {
        log_message "ERROR: the A-FOT-built mysqld cannot report its version"
        return 40
    }
    actual_version="$(sed -nE 's/.*Ver ([0-9]+\.[0-9]+\.[0-9]+).*/\1/p' <<< "${banner}")"
    if [[ "${actual_version}" != "${SOFTWARE_VERSION}" ]]; then
        log_message "ERROR: the A-FOT-built mysqld is ${actual_version:-unknown}, expected ${SOFTWARE_VERSION}"
        return 40
    fi
    if ldd "${MYSQLD_BIN}" 2>&1 | grep -q 'not found'; then
        log_message "ERROR: the A-FOT-built mysqld has unresolved shared libraries on this runner"
        ldd "${MYSQLD_BIN}" 2>&1 | grep 'not found' || true
        return 40
    fi
    MYSQL_AFOT_BANNER="${banner}"
    MYSQL_AFOT_INSTALLED_SHA256="$(sha256sum "${MYSQLD_BIN}" | awk '{print $1}')" || return 40
    log_message "built server: ${banner}"
}

mysql_optimized_write_actual_version() {
    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf '%s\n' "$1" > "${PERF_ACTUAL_VERSION_FILE}"
}

# The source record is the only provenance the later stages trust: it names the
# Percona tag, the A-FOT commit, the compiler/Boost archives, the profiled
# workload and the exact mysqld binary the build installed.
mysql_optimized_write_source_record() {
    local percona_archive_sha="$1" compiler_sha="$2" boost_sha="$3" banner="$4" mysqld_sha="$5"
    local record_tmp="${MYSQL_SOURCE_RECORD}.tmp"

    mkdir -p "$(dirname "${MYSQL_SOURCE_RECORD}")" || return 30
    {
        printf 'variant=optimized\n'
        printf 'source=a-fot-autocfgo\n'
        printf 'artifact=%s\n' "${MYSQL_OPTIMIZED_ARTIFACT}"
        printf 'artifact_sha256=%s\n' "${percona_archive_sha}"
        printf 'architecture=%s\n' "${MYSQL_OPTIMIZED_ARCH}"
        printf 'release=%s\n' "${MYSQL_OPTIMIZED_RELEASE}"
        printf 'percona_tag=%s\n' "${MYSQL_OPTIMIZED_SOURCE_TAG}"
        printf 'percona_source_url=%s\n' "${MYSQL_OPTIMIZED_SOURCE_URL}"
        printf 'afot_repo=%s\n' "${MYSQL_OPTIMIZED_AFOT_REPO}"
        printf 'afot_commit=%s\n' "${MYSQL_AFOT_COMMIT}"
        printf 'compiler=%s\n' "${MYSQL_OPTIMIZED_COMPILER_ARCHIVE}"
        printf 'compiler_sha256=%s\n' "${compiler_sha}"
        printf 'compiler_url=%s\n' "${MYSQL_OPTIMIZED_COMPILER_URL}"
        printf 'boost=%s\n' "${MYSQL_OPTIMIZED_BOOST_ARCHIVE}"
        printf 'boost_sha256=%s\n' "${boost_sha}"
        printf 'profile_workload=sysbench oltp read_only/read_write/write_only, %s tables x %s rows\n' \
            "${MYSQL_AFOT_DATASET_TABLES}" "${MYSQL_AFOT_DATASET_ROWS}"
        printf 'profile_cpus=%s\n' "$(sed -n 's/^MEASURE_CPUS=//p' "${MYSQL_AFOT_WORK_DIR}/afot-env.sh" | tr -d "'\"")"
        printf 'profile_sysbench_cpus=%s\n' "$(sed -n 's/^SYSBENCH_CPUS=//p' "${MYSQL_AFOT_WORK_DIR}/afot-env.sh" | tr -d "'\"")"
        printf 'server_config_sha256=%s\n' "$(sha256sum "${MYSQL_AFOT_WORK_DIR}/my.cnf" | awk '{print $1}')"
        printf 'mysqld_sha256=%s\n' "${mysqld_sha}"
        printf 'mysqld_banner=%s\n' "${banner}"
        printf 'run_id=%s\n' "${PERF_RUN_ID}"
        printf 'recorded_at=%s\n' "$(TZ=UTC date '+%Y-%m-%dT%H:%M:%SZ')"
    } > "${record_tmp}" || return 30
    mv -f "${record_tmp}" "${MYSQL_SOURCE_RECORD}" || return 30
}

mysql_optimized_write_build_variant() {
    local percona_sha="$1" compiler_sha="$2" boost_sha="$3"
    local banner="$4" mysqld_sha="$5" afot_commit="$6"

    python3 - "${RESULTS_DIR}/build_variant.json" "${PERF_VARIANT}" "${EXPECTED_ARCH}" \
        "${PERF_RUN_ID}" "${SOFTWARE_VERSION}" "${MYSQL_OPTIMIZED_RELEASE}" \
        "${MYSQL_OPTIMIZED_SOURCE_TAG}" "${MYSQL_OPTIMIZED_SOURCE_URL}" \
        "${MYSQL_OPTIMIZED_ARTIFACT}" "${percona_sha}" "${afot_commit}" \
        "${MYSQL_OPTIMIZED_COMPILER_ARCHIVE}" "${compiler_sha}" \
        "${MYSQL_OPTIMIZED_BOOST_ARCHIVE}" "${boost_sha}" \
        "${banner}" "${mysqld_sha}" <<'PY'
import json
import sys
from pathlib import Path

if len(sys.argv) != 18:
    raise SystemExit(f"expected 17 arguments, got {len(sys.argv) - 1}")

(
    output,
    variant,
    architecture,
    run_id,
    software_version,
    release,
    percona_tag,
    source_url,
    artifact,
    percona_sha256,
    afot_commit,
    compiler,
    compiler_sha256,
    boost,
    boost_sha256,
    banner,
    mysqld_sha256,
) = sys.argv[1:]

payload = {
    "software": "mysql",
    "version": software_version,
    "variant": variant,
    "architecture": architecture,
    "run_id": run_id,
    "release": release,
    "artifact": {
        "kind": "source-build",
        "name": artifact,
        "sha256": percona_sha256,
        "source_url": source_url,
        "percona_tag": percona_tag,
        "install": "a-fot-autocfgo",
    },
    "source": {
        "repository": "percona/percona-server",
        "tag": percona_tag,
        "compiler": compiler,
        "compiler_sha256": compiler_sha256,
        "boost": boost,
        "boost_sha256": boost_sha256,
        "a_fot": {"repository": "openeuler/A-FOT", "commit": afot_commit},
    },
    "optimization": {
        "kind": "a-fot-autocfgo",
        "stages": [
            "01-build-raw",
            "02-run-raw",
            "03-build-cfgo-pgo",
            "04-run-cfgo-pgo",
            "05-build-cfgo-cspgo",
            "06-run-cfgo-cspgo",
            "07-bolt-instrument",
            "08-run-bolt",
            "09-bolt-optimize",
        ],
        "tuned_paths_effective": True,
        "profiled_workload": "sysbench oltp read_only/read_write/write_only",
    },
    "mysqld": {"sha256": mysqld_sha256, "banner": banner},
    "parameters": {
        "variant": variant,
        "artifact_kind": "source-build",
        "feedback_compilation": "a-fot-autocfgo",
        "percona_tag": percona_tag,
        "a_fot_commit": afot_commit,
        "compiler": compiler,
    },
}
Path(output).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
PY
}

# The A-FOT flow is aarch64-only.  On x86_64 the optimized leg deploys the same
# official MySQL 8.0.43 tarball the base variant uses and records that no
# feedback-compiled binary is in effect, instead of pretending the aarch64 build
# can run on this host.
mysql_optimized_write_stock_variant() {
    local banner="$1" mysqld_sha="$2"
    mkdir -p "${RESULTS_DIR}" || return 30
    python3 - "${RESULTS_DIR}/build_variant.json" "${EXPECTED_ARCH}" \
        "${SOFTWARE_VERSION}" "${PERF_RUN_ID}" "${banner}" "${mysqld_sha}" <<'PY'
import json
import sys
from pathlib import Path

output, architecture, version, run_id, banner, mysqld_sha = sys.argv[1:7]
payload = {
    "software": "mysql",
    "version": version,
    "variant": "optimized",
    "architecture": architecture,
    "run_id": run_id,
    "artifact": {
        "kind": "tarball",
        "name": f"mysql-{version}-linux-glibc2.28-{architecture}.tar.xz",
        "source_url": "https://dev.mysql.com/downloads/mysql/",
        "install": "upstream-official-tarball",
    },
    "mysqld": {"sha256": mysqld_sha, "banner": banner},
    "source": {"mode": "upstream-stock"},
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": (
            "the A-FOT AutoCFGO build targets aarch64 only; "
            "x86_64 deploys the official upstream tarball"
        ),
    },
    "parameters": {"variant": "optimized", "artifact_kind": "tarball", "vendor_package": False},
}
Path(output).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
PY
    log_message "recorded build variant: optimized (upstream stock tarball, feedback compilation not in effect)"
}

# A-FOT also requires the GCC itself to implement the CFGO options; check that
# before the download of the remaining archives and the multi-hour compile.
mysql_afot_check_compiler() {
    local log="${RESULTS_DIR}/build/gcc-cfgo-check.log"
    if ! "${MYSQL_AFOT_COMPILER_DIR}/bin/gcc" -fcfgo-profile-generate -E -x c /dev/null \
        > "${log}" 2>&1; then
        log_message "ERROR: the A-FOT GCC does not support -fcfgo-profile-generate (see ${log})"
        return 30
    fi
    log_message "A-FOT GCC supports -fcfgo-profile-generate"
}

# A-FOT looks for llvm-bolt inside ${compiler_path}/bin and requires the -Om
# option, while the RPM only installs /usr/bin/llvm-bolt.  Place it where A-FOT
# expects it and reject an unsupported build before the multi-hour compile.
mysql_afot_prepare_bolt() {
    local bolt_source log="${RESULTS_DIR}/build/llvm-bolt-check.log"
    bolt_source="$(command -v llvm-bolt || true)"
    if [[ -z "${bolt_source}" || ! -x "${bolt_source}" ]]; then
        log_message "ERROR: the llvm-bolt command is not available on this runner"
        return 30
    fi
    mkdir -p "${MYSQL_AFOT_COMPILER_DIR}/bin" || return 30
    if [[ ! -x "${MYSQL_AFOT_COMPILER_DIR}/bin/llvm-bolt" ]]; then
        cp -f "${bolt_source}" "${MYSQL_AFOT_COMPILER_DIR}/bin/llvm-bolt" || return 30
        chmod 0755 "${MYSQL_AFOT_COMPILER_DIR}/bin/llvm-bolt" || return 30
    fi
    if ! "${MYSQL_AFOT_COMPILER_DIR}/bin/llvm-bolt" --help > "${log}" 2>&1; then
        log_message "ERROR: ${MYSQL_AFOT_COMPILER_DIR}/bin/llvm-bolt --help failed (see ${log})"
        return 30
    fi
    if ! grep -q -- '-Om' "${log}"; then
        log_message "ERROR: ${MYSQL_AFOT_COMPILER_DIR}/bin/llvm-bolt does not support -Om, which A-FOT BOLT needs"
        log_message "ERROR: upgrade llvm-bolt to the openEuler build that A-FOT documents"
        return 30
    fi
    log_message "llvm-bolt with -Om support is available at ${MYSQL_AFOT_COMPILER_DIR}/bin/llvm-bolt"
}

mysql_afot_build() {
    local percona_archive compiler_archive boost_archive

    # The preflight and download logs live here, so create it before any check.
    mkdir -p "${MYSQL_AFOT_WORK_DIR}" "${RESULTS_DIR}/build" || return 30
    mysql_afot_require_tools || return $?
    stop_mysql_profiling_server || return $?
    if [[ -e "${MYSQL_BASE_DIR}/bin/mysqld" ]]; then
        log_message "ERROR: build output is not clean under ${PERF_WORK_DIR}"
        return 20
    fi

    mysql_afot_install_scripts || return $?
    mysql_afot_fetch_percona || return $?
    mysql_afot_fetch_compiler || return $?
    mysql_afot_check_compiler || return $?
    mysql_afot_prepare_bolt || return $?
    mysql_afot_fetch_boost || return $?
    mysql_afot_fetch_tool || return $?
    # The environment records the compiler runtime directory as RPATH, so it is
    # written only after the toolchain has been unpacked.
    mysql_afot_write_env || return $?
    mysql_afot_write_bootstrap_env || return $?
    mysql_afot_write_config || return $?

    mysql_afot_bootstrap_build || return $?
    mysql_afot_prepare_dataset || return $?
    if ! mysql_afot_run; then
        stop_mysql_profiling_server || true
        return 30
    fi
    stop_mysql_profiling_server || true
    mysql_afot_collect_evidence || return $?
    mysql_afot_verify_install || return $?

    percona_archive="${MYSQL_AFOT_SOURCE_ARCHIVE_PATH:-${MYSQL_AFOT_WORK_DIR}/${MYSQL_OPTIMIZED_SOURCE_ARCHIVE}}"
    compiler_archive="${MYSQL_AFOT_COMPILER_ARCHIVE_PATH:-${MYSQL_AFOT_WORK_DIR}/${MYSQL_OPTIMIZED_COMPILER_ARCHIVE}}"
    boost_archive="${MYSQL_AFOT_BOOST_ARCHIVE_PATH:-${MYSQL_AFOT_WORK_DIR}/${MYSQL_OPTIMIZED_BOOST_ARCHIVE}}"
    mysql_optimized_write_actual_version "${SOFTWARE_VERSION}" || return 40
    mysql_optimized_write_source_record \
        "$(sha256sum "${percona_archive}" | awk '{print $1}')" \
        "$(sha256sum "${compiler_archive}" | awk '{print $1}')" \
        "$(sha256sum "${boost_archive}" | awk '{print $1}')" \
        "${MYSQL_AFOT_BANNER}" "${MYSQL_AFOT_INSTALLED_SHA256}" || return 30
    mysql_optimized_write_build_variant \
        "$(sha256sum "${percona_archive}" | awk '{print $1}')" \
        "$(sha256sum "${compiler_archive}" | awk '{print $1}')" \
        "$(sha256sum "${boost_archive}" | awk '{print $1}')" \
        "${MYSQL_AFOT_BANNER}" "${MYSQL_AFOT_INSTALLED_SHA256}" \
        "${MYSQL_AFOT_COMMIT}" || return 30
    mysql_afot_cleanup_workspace || true
    log_message "A-FOT AutoCFGO built mysqld ${SOFTWARE_VERSION} from ${MYSQL_OPTIMIZED_SOURCE_TAG} (mysqld sha256 ${MYSQL_AFOT_INSTALLED_SHA256:0:12}...)"
}

build_mysql_optimized() {
    local banner mysqld_sha

    initialize_runtime || return $?
    if ! mysql_optimized_is_aarch64; then
        log_message "NOTICE: the A-FOT AutoCFGO build targets ${MYSQL_OPTIMIZED_ARCH} only" \
            "(EXPECTED_ARCH=${EXPECTED_ARCH}); deploying the official upstream MySQL ${SOFTWARE_VERSION} tarball for this run"
        build_mysql_base || return $?
        mysqld_sha="$(sha256sum "${MYSQLD_BIN}" | awk '{print $1}')" || return 40
        banner="$("${MYSQLD_BIN}" --version 2>/dev/null)" || return 40
        mysql_optimized_write_stock_variant "${banner}" "${mysqld_sha}" || return $?
        return 0
    fi
    mysql_optimized_require_platform || return $?
    require_mysql_tools || return $?
    mysql_afot_build || return $?
}
