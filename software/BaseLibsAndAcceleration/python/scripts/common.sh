#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-3.14.3}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_VARIANT="${PERF_VARIANT:-base}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
CPYTHON_SOURCE_URL="${CPYTHON_SOURCE_URL:-https://github.com/python/cpython.git}"
PYPI_INDEX_URL="https://mirrors.huaweicloud.com/repository/pypi/simple"
PYPI_TRUSTED_HOST="mirrors.huaweicloud.com"
PYPERFORMANCE_VERSION="1.13.0"
PYPERFORMANCE_WARMUP="3"
CONFIGURE_OPTIONS="--enable-optimizations --with-lto"

# Optimized variant source point: the CinderX branch tip is resolved and pinned
# to an explicit commit during the build, then recorded for later stages.
CINDERX_REPOSITORY="${CINDERX_REPOSITORY:-https://gitcode.com/openeuler/cinderx.git}"
CINDERX_REF="${CINDERX_REF:-master}"
CINDERX_BUILD_TYPE="${CINDERX_BUILD_TYPE:-Release}"
CINDERX_BUILD_JOBS="${CINDERX_BUILD_JOBS:-}"
CINDERX_LOCAL_DEPS="${CINDERX_LOCAL_DEPS:-}"
CINDERX_ENABLE_PGO="${CINDERX_ENABLE_PGO:-0}"
CINDERX_ENABLE_LTO="${CINDERX_ENABLE_LTO:-0}"
CINDERX_PLUGIN_ENV="${CINDERX_PLUGIN_ENV:-1}"
CINDERX_PYTHONJITAUTO="${CINDERX_PYTHONJITAUTO:-auto:2}"

# Local (pre-staged) dependency inputs.  The runner preloads these paths once
# and every stage reads them read-only; the network is used only when an entry
# is missing or fails verification.  See "本地依赖（离线预置）" in README.md.
PYTHON_SOURCE_ARCHIVE_DIR="${PYTHON_SOURCE_ARCHIVE_DIR:-/home/runner/software/python}"
PYTHON_SOURCE_TARBALL="${PYTHON_SOURCE_TARBALL:-Python-${SOFTWARE_VERSION}.tgz}"
PYTHON_SOURCE_SHA256="${PYTHON_SOURCE_SHA256:-}"
CINDERX_SOURCE_ARCHIVE_DIR="${CINDERX_SOURCE_ARCHIVE_DIR:-${PYTHON_SOURCE_ARCHIVE_DIR}}"
# Full commit 4da05d2a9c8df1662539794b7d6d4c7493da8374 is the CinderX
# 2026.11.26.0 source point recorded by the aarch64 optimized run; the short
# form names the pre-staged archive.
CINDERX_SOURCE_SHA12="${CINDERX_SOURCE_SHA12:-4da05d2a9c8d}"
CINDERX_SOURCE_SHA256="${CINDERX_SOURCE_SHA256:-}"
PYTHON_WHEELHOUSE_DIR="${PYTHON_WHEELHOUSE_DIR:-${PYTHON_SOURCE_ARCHIVE_DIR}/wheels}"

SOURCE_DIR=""
INSTALL_DIR=""
BENCH_WORK_DIR=""
PYTHON_BIN=""
GCC_VERSION_STRING=""
CINDERX_SOURCE_DIR="${CINDERX_SOURCE_DIR:-}"
CINDERX_SOURCE_RECORD="${CINDERX_SOURCE_RECORD:-}"
CINDERX_CC="${CINDERX_CC:-}"
CINDERX_CXX="${CINDERX_CXX:-}"
CINDERX_GCOV=""
CINDERX_GCC_LIBDIR=""
CINDERX_VERSION=""
PYTHON_EXPECTED_COMMIT=""
PYTHON_EXPECTED_BRANCH=""
PYTHON_EXPECTED_TREE=""
PYTHON_EXPECTED_PARENT=""
PYTHON_EXPECTED_PARENT_TREE=""
PYTHON_EXPECTED_RANGE=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

log_message() {
    printf '[python] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"
}

normalize_architecture() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

# Architecture-specific optional dnf RPM set.  When the runner preloads a
# complete closure here, the build installs from it instead of the network
# repositories; an incomplete closure simply falls back to dnf.
python_local_rpm_dir() {
    local arch
    arch="$(normalize_architecture "${EXPECTED_ARCH}" 2>/dev/null || true)"
    [[ -n "${arch}" ]] || arch="${EXPECTED_ARCH}"
    printf '%s\n' "${PYTHON_RPM_DIR:-${PYTHON_SOURCE_ARCHIVE_DIR}/rpms/${arch}}"
}

python_file_sha256() {
    local file="$1"
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "${file}" | cut -d' ' -f1
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "${file}" | cut -d' ' -f1
    else
        return 1
    fi
}

# Verify one pre-staged archive before it is consumed.  Returns 0 when the file
# may be used and 30 when it is present but does not match the expected digest,
# so a corrupt preload fails loudly instead of silently redownloading.  The
# digest comes from "${VAR}_SHA256" or from a "<archive>.sha256"/".sha256sum"
# sidecar; without any digest the file is used and the gap is logged.
python_verify_local_archive() {
    local file="$1" expected="${2:-}" label="$3" sidecar actual
    if [[ -z "${expected}" ]]; then
        for sidecar in "${file}.sha256" "${file}.sha256sum"; do
            if [[ -s "${sidecar}" ]]; then
                expected="$(awk 'NR == 1 {print $1}' "${sidecar}")"
                break
            fi
        done
    fi
    if [[ -z "${expected}" ]]; then
        log_message "[deps] WARNING: no sha256 recorded for ${file}; relying on the extracted-tree checks"
        return 0
    fi
    if ! actual="$(python_file_sha256 "${file}")"; then
        log_message "[deps] WARNING: sha256sum/shasum unavailable; cannot verify ${file}"
        return 0
    fi
    expected="$(printf '%s' "${expected}" | tr '[:upper:]' '[:lower:]')"
    [[ "${actual}" == "${expected}" ]] || {
        log_message "ERROR: [deps] ${label} archive does not match the expected sha256: ${file} (actual ${actual}, expected ${expected})"
        return 30
    }
    log_message "[deps] verified ${label} archive: ${file} (sha256 ${actual})"
    return 0
}

# Absolute path of the pre-staged CPython source archive, empty when absent.
python_local_cpython_archive() {
    local archive="${PYTHON_SOURCE_ARCHIVE_DIR}/${PYTHON_SOURCE_TARBALL}"
    [[ -s "${archive}" ]] || return 1
    printf '%s\n' "${archive}"
}

# Absolute path of the pre-staged CinderX source (git bundle preferred, then a
# tarball of a full clone), empty when absent.
python_local_cinderx_source() {
    local base="${CINDERX_SOURCE_ARCHIVE_DIR}/cinderx-${CINDERX_SOURCE_SHA12}" candidate
    for candidate in "${base}.bundle" "${base}.tar.gz"; do
        if [[ -s "${candidate}" ]]; then
            printf '%s\n' "${candidate}"
            return 0
        fi
    done
    return 1
}

# Returns 0 when the wheelhouse may be used, 1 when it is absent and 30 when
# its optional SHA256SUMS manifest does not match the wheels on disk.
python_verify_wheelhouse() {
    local dir="$1" manifest
    [[ -d "${dir}" ]] || return 1
    for manifest in "${dir}/SHA256SUMS" "${dir}/sha256sums"; do
        if [[ -s "${manifest}" ]]; then
            if (cd "${dir}" && sha256sum -c "$(basename "${manifest}")" >/dev/null 2>&1); then
                log_message "[deps] verified the local wheelhouse against ${manifest}"
                return 0
            fi
            log_message "ERROR: [deps] local wheelhouse checksum mismatch: ${manifest} (regenerate with: cd ${dir} && sha256sum *.whl > SHA256SUMS)"
            return 30
        fi
    done
    log_message "[deps] WARNING: local wheelhouse has no SHA256SUMS manifest: ${dir}"
    return 0
}

# Install the missing dnf packages.  A pre-staged and complete RPM closure in
# python_local_rpm_dir() is installed first and needs no repository access;
# anything less falls back to the configured repositories.
python_install_dnf_packages() {
    local label="$1"
    shift
    local -a packages=("$@")
    local -a rpm_files=()
    local -a missing=()
    local -a dnf_options=()
    local rpm_dir candidate package

    rpm_dir="$(python_local_rpm_dir)"
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")

    if [[ -d "${rpm_dir}" ]]; then
        for package in "${packages[@]}"; do
            candidate="$(compgen -G "${rpm_dir}/${package}-[0-9]*.rpm" | head -n 1 || true)"
            if [[ -z "${candidate}" ]]; then
                missing+=("${package}")
                continue
            fi
            rpm_files+=("${candidate}")
        done
        if [[ "${#missing[@]}" -eq 0 && "${#rpm_files[@]}" -gt 0 ]]; then
            log_message "[deps] installing ${#rpm_files[@]} missing package(s) from the pre-staged RPM set ${rpm_dir}"
            if [[ "$(id -u)" -eq 0 ]]; then
                dnf ${dnf_options[@]+"${dnf_options[@]}"} install -y --disablerepo='*' "${rpm_files[@]}" && return 0
            elif command -v sudo >/dev/null 2>&1; then
                sudo -n dnf ${dnf_options[@]+"${dnf_options[@]}"} install -y --disablerepo='*' "${rpm_files[@]}" && return 0
            fi
            log_message "[deps] WARNING: the pre-staged RPM set ${rpm_dir} cannot satisfy ${packages[*]} offline; falling back to the configured repositories"
        else
            log_message "[deps] pre-staged RPM set ${rpm_dir} is incomplete (missing: ${missing[*]:-none}); falling back to the configured repositories"
        fi
    else
        log_message "[deps] no pre-staged RPM set at ${rpm_dir}; installing from the configured repositories"
    fi

    log_message "installing missing ${label} packages: ${packages[*]}"
    if [[ "$(id -u)" -eq 0 ]]; then
        dnf ${dnf_options[@]+"${dnf_options[@]}"} install -y "${packages[@]}" || return 30
    elif ! command -v sudo >/dev/null 2>&1; then
        log_message "ERROR: sudo is required to install Python test prerequisites"
        return 30
    elif ! sudo -n dnf ${dnf_options[@]+"${dnf_options[@]}"} install -y "${packages[@]}"; then
        log_message "ERROR: failed to install Python test prerequisites"
        return 30
    fi
    return 0
}

validate_variant() {
    case "${PERF_VARIANT}" in
        base|optimized) ;;
        *) log_message "ERROR: invalid build variant: ${PERF_VARIANT}"; return 10 ;;
    esac
}

configure_runtime_paths() {
    validate_variant || return $?
    if [[ -z "${PERF_RUN_ID}" ]]; then
        PERF_RUN_ID="local-$(date -u '+%Y%m%dT%H%M%SZ')-$$"
    fi
    [[ "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]] || {
        log_message "ERROR: PERF_RUN_ID contains unsafe characters: ${PERF_RUN_ID}"
        return 10
    }
    if [[ -z "${RESULTS_DIR}" ]]; then
        if [[ "${PERF_VARIANT}" == optimized ]]; then
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/optimized/${PERF_RUN_ID}"
        else
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/${PERF_RUN_ID}"
        fi
    elif [[ "${RESULTS_DIR}" != /* ]]; then
        RESULTS_DIR="$(pwd -P)/${RESULTS_DIR}"
    fi
    if [[ -z "${PERF_WORK_DIR}" ]]; then
        PERF_WORK_DIR="/home/runner/boostkit-perf/python/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    fi
    TMPDIR="${PERF_WORK_DIR}/tmp"
    if [[ -z "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        PERF_ACTUAL_VERSION_FILE="${RESULTS_DIR}/actual-version.txt"
    fi
    SOURCE_DIR="${PERF_WORK_DIR}/cpython-source"
    INSTALL_DIR="${PERF_WORK_DIR}/cpython-install"
    BENCH_WORK_DIR="${PERF_WORK_DIR}/pyperformance-work"
    PYTHON_BIN="${INSTALL_DIR}/bin/python3"
    CINDERX_SOURCE_DIR="${CINDERX_SOURCE_DIR:-${PERF_WORK_DIR}/cinderx-source}"
    CINDERX_SOURCE_RECORD="${CINDERX_SOURCE_RECORD:-${RESULTS_DIR}/cinderx-source.txt}"
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR PERF_WORK_DIR
    export PERF_ACTUAL_VERSION_FILE TMPDIR CINDERX_SOURCE_DIR CINDERX_SOURCE_RECORD
    export CINDERX_REPOSITORY CINDERX_REF CONFIGURE_OPTIONS
    export PYTHON_SOURCE_ARCHIVE_DIR PYTHON_SOURCE_TARBALL PYTHON_SOURCE_SHA256
    export CINDERX_SOURCE_ARCHIVE_DIR CINDERX_SOURCE_SHA12 CINDERX_SOURCE_SHA256
    export PYTHON_WHEELHOUSE_DIR
}

initialize_runtime() {
    configure_runtime_paths
    mkdir -p "${RESULTS_DIR}" "${PERF_WORK_DIR}" "${TMPDIR}"
}

# Read one key from the optimized source record written during the build.
# The key set is closed so the value can never become a sed expression.
python_source_record_value() {
    local key="$1"
    local record="${2:-${CINDERX_SOURCE_RECORD}}"
    case "${key}" in
        ref|branch|head|head_tree|parent|parent_tree|range) ;;
        *)
            log_message "ERROR: unsupported source record key: ${key}"
            return 1
            ;;
    esac
    [[ -f "${record}" ]] || return 1
    sed -n "s/^${key}=//p" "${record}" | head -n 1
}

# The tuned CinderX JIT emits AArch64 code through asmjit::a64, so it cannot be
# built for x86_64.  On other architectures the optimized variant builds the
# upstream stock CPython instead and records tuned_paths_effective=false; the
# later stages read that record and skip the CinderX activation probes.
# Returns 0 when the tuning is in effect (the default, including aarch64), 1
# when this run built the stock interpreter.
python_tuned_paths_effective() {
    local record="${RESULTS_DIR}/build_variant.json"
    [[ -f "${record}" ]] || return 0
    python3 - "${record}" <<'PYREC'
import json
import sys

try:
    with open(sys.argv[1], encoding="utf-8") as handle:
        payload = json.load(handle)
except Exception:
    raise SystemExit(0)

optimization = payload.get("optimization") or {}
raise SystemExit(1 if optimization.get("tuned_paths_effective") is False else 0)
PYREC
}

# Load the pinned optimized source point for start/test/parse. This is
# idempotent: every call re-reads the same record and re-exports the same
# EXPECTED_* values. A missing record or a ref/branch mismatch is fatal so a
# run can never silently fall back to the native interpreter.
python_load_expected_source() {
    [[ "${PERF_VARIANT}" == optimized ]] || return 0
    # A stock fallback has no CinderX revision to pin.
    python_tuned_paths_effective || return 0

    [[ -f "${CINDERX_SOURCE_RECORD}" ]] || {
        log_message "ERROR: optimized source record is missing: ${CINDERX_SOURCE_RECORD}"
        return 30
    }

    local head tree branch ref parent parent_tree range
    head="$(python_source_record_value head || true)"
    tree="$(python_source_record_value head_tree || true)"
    branch="$(python_source_record_value branch || true)"
    ref="$(python_source_record_value ref || true)"
    parent="$(python_source_record_value parent || true)"
    parent_tree="$(python_source_record_value parent_tree || true)"
    range="$(python_source_record_value range || true)"

    [[ "${head}" =~ ^[0-9a-f]{40}$ ]] || {
        log_message "ERROR: source record has no valid commit: ${head}"
        return 30
    }
    [[ "${tree}" =~ ^[0-9a-f]{40}$ ]] || {
        log_message "ERROR: source record has no valid commit tree: ${tree}"
        return 30
    }
    [[ -n "${branch}" ]] || {
        log_message "ERROR: source record has no branch"
        return 30
    }
    [[ "${ref}" == "${CINDERX_REF}" ]] || {
        log_message "ERROR: source record ref ${ref} does not match requested ${CINDERX_REF}"
        return 30
    }
    [[ "${branch}" == detached || "${branch}" == "${CINDERX_REF}" ]] || {
        log_message "ERROR: source record branch ${branch} does not match requested ${CINDERX_REF}"
        return 30
    }
    [[ "${parent}" =~ ^[0-9a-f]{40}$ ]] || {
        log_message "ERROR: source record has no valid parent commit: ${parent}"
        return 30
    }
    [[ "${parent_tree}" =~ ^[0-9a-f]{40}$ ]] || {
        log_message "ERROR: source record has no valid parent tree: ${parent_tree}"
        return 30
    }

    local expected_range="${parent}..${head}"
    [[ -z "${range}" || "${range}" == "${expected_range}" ]] || {
        log_message "ERROR: source record range ${range} does not match ${expected_range}"
        return 30
    }

    PYTHON_EXPECTED_COMMIT="${head}"
    PYTHON_EXPECTED_BRANCH="${branch}"
    PYTHON_EXPECTED_TREE="${tree}"
    PYTHON_EXPECTED_PARENT="${parent}"
    PYTHON_EXPECTED_PARENT_TREE="${parent_tree}"
    PYTHON_EXPECTED_RANGE="${expected_range}"
    export PYTHON_EXPECTED_COMMIT PYTHON_EXPECTED_BRANCH PYTHON_EXPECTED_TREE
    export PYTHON_EXPECTED_PARENT PYTHON_EXPECTED_PARENT_TREE PYTHON_EXPECTED_RANGE
}

# Switch the measurement environment to the optimized variant. Base keeps the
# original environment so its command and results stay byte-identical.
python_apply_measurement_environment() {
    [[ "${PERF_VARIANT}" == optimized ]] || return 0
    export CINDERX_PLUGIN_ENABLE="${CINDERX_PLUGIN_ENV}"
    export PYTHONJITAUTO="${CINDERX_PYTHONJITAUTO}"
    log_message "CinderX measurement environment: CINDERX_PLUGIN_ENABLE=${CINDERX_PLUGIN_ENABLE} PYTHONJITAUTO=${PYTHONJITAUTO}"
}

# Comma-separated variable list handed to pyperformance --inherit-environ.
# The network variables are needed while the benchmark venv installs its
# requirements; the CinderX variables are needed by every benchmark worker.
python_measurement_inherit_environ() {
    local value="PIP_INDEX_URL,PIP_TRUSTED_HOST,http_proxy,https_proxy,no_proxy,all_proxy,HTTP_PROXY,HTTPS_PROXY,NO_PROXY,ALL_PROXY"
    if [[ "${PERF_VARIANT}" == optimized ]]; then
        value="${value},CINDERX_PLUGIN_ENABLE,PYTHONJITAUTO,LD_LIBRARY_PATH"
    fi
    printf '%s\n' "${value}"
}
