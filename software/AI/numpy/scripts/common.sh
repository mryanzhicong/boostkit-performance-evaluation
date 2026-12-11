#!/usr/bin/env bash
# ==============================================================================
# numpy 2.4.3 open-box performance case -- shared configuration and helpers.
# ==============================================================================
# The case measures the *unmodified* NumPy 2.4.3 baseline that boostkit imports
# at commit 289c872f with the platform aggregate ASV suite that lives on the
# boostkit main branch (commit 95422b2).  Everything -- the pinned CPython
# interpreter, the pinned wheels, the NumPy build, the ASV run and the publish
# step -- executes inside a private openEuler 24.03 LTS SP4 container; the host
# only orchestrates Docker and runs the strict result parser.
#
# Layout inside the per-run work directory (${PERF_WORK_DIR}):
#   src/numpy                       git checkout of the pinned NumPy baseline
#   cpython-source/Python-3.14.10   verified CPython source archive
#   cpython-build                   out-of-tree CPython build tree
#   cpython-install                 installed CPython 3.14.10 runtime
#   numpy-venv                      measurement virtual environment
#   wheelhouse                      downloaded, pinned wheels
#   asv_bench                       vendored ASV suite (asv.conf.json + benchmarks)
#   asv_bench/results|html|env      ASV results, published html, virtualenv dir
#   home                            container HOME (.asv-machine.json)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

SOFTWARE_NAME="numpy"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-2.4.3}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
PERF_REPS="${PERF_REPS:-5}"
PERF_WARMUPS="${PERF_WARMUPS:-1}"

# ------------------------------------------------------------------------------
# Pinned inputs
# ------------------------------------------------------------------------------
# CPython interpreter: official 3.14.10 source archive (the NumPy 2.4.3 release
# notes only guarantee support for the CPython versions that were current at
# release time; the boostkit benchmark guide pins 3.14).
PYTHON_VERSION="3.14.10"
PYTHON_VERSION_SHORT="3.14"
# Environment name the result parser reads: the interpreter minor version the
# measurement must have been produced with.
NUMPY_PYTHON_SHORT="${PYTHON_VERSION_SHORT}"
PYTHON_SHA256="9e4996c19ae5a3df31f10c37723661f71d3455d73bd005f79df7098e5cc13192"
PYTHON_BYTES="31671453"
PYTHON_TARBALL="Python-${PYTHON_VERSION}.tgz"
PYTHON_URLS=(
    "https://mirrors.huaweicloud.com/python/${PYTHON_VERSION}/${PYTHON_TARBALL}"
    "https://mirrors.aliyun.com/python-release/source/${PYTHON_VERSION}/${PYTHON_TARBALL}"
    "https://www.python.org/ftp/python/${PYTHON_VERSION}/${PYTHON_TARBALL}"
)
# --enable-optimizations turns on PGO, matching the profile the upstream
# python.org binaries use; --with-ensurepip keeps the private venv self-hosting.
PYTHON_CONFIGURE_OPTIONS=(--with-ensurepip=install --enable-optimizations)

# NumPy source = the boostkit import of the unmodified 2.4.3 baseline.  The
# commit and its tree hash are pinned; both are verified after the clone so a
# rewritten tag cannot silently change what is measured.
NUMPY_REPOSITORY="https://gitcode.com/boostkit/numpy.git"
NUMPY_BASELINE_COMMIT="289c872fc2cc3a82a63a66b4c1a32e8ef6e80fb6"
NUMPY_BASELINE_TREE="4011714d5de68c10c60cf6f083c3a49c1de0dfc4"
NUMPY_VERSION_FILE="numpy/version.py"
# Optimized variant = the Kunpeng-optimized NumPy published on the `master`
# branch of the same repository.  Its measured commit is the branch tip at
# measurement time, so nothing is pinned here: the build stage resolves HEAD and
# HEAD~1, checks the branch out, and records the commit graph in
# NUMPY_SOURCE_RECORD for the start/test stages and the result parser.
NUMPY_OPTIMIZED_BRANCH="master"
NUMPY_OPTIMIZED_RANGE="HEAD~1..HEAD"
# Every submodule, on every architecture.  The two x86-only ones are *not*
# compiled on aarch64 (numpy gates the meson targets on the host machine), but
# numpy's pyproject.toml lists their LICENSE files in `license-files`, and
# meson-python refuses to build when a license pattern matches no file:
#   "Every pattern in project.license-files must match at least one file:
#    'numpy/_core/src/npysort/x86-simd-sort/LICENSE.md' did not match any"
# `vendored-meson/meson` is mandatory too: pyproject.toml points meson-python at
# `vendored-meson/meson/meson.py`.
NUMPY_SUBMODULES=(
    "numpy/_core/src/common/pythoncapi-compat"
    "numpy/_core/src/highway"
    "numpy/fft/pocketfft"
    "vendored-meson/meson"
    "numpy/_core/src/npysort/x86-simd-sort"
    "numpy/_core/src/umath/svml"
)
# The upstream URLs live on github.com, which some runners cannot reach; the
# build stage probes the direct route first (short timeout) and then rewrites the
# URLs through the first mirror that works.
NUMPY_SUBMODULE_MIRRORS=(
    ""
    "https://gh-proxy.com/https://github.com/"
    "https://ghfast.top/https://github.com/"
)
# A direct github.com attempt without connectivity wastes two ~135 s connect
# timeouts per submodule; the probe caps that at NUMPY_SUBMODULE_PROBE_SECONDS.
NUMPY_SUBMODULE_PROBE_URL="https://github.com/numpy/meson.git"
NUMPY_SUBMODULE_PROBE_SECONDS="25"

# ASV suite = the platform aggregate benchmarks from the boostkit main branch,
# vendored byte-for-byte under <case>/asv_bench.
ASV_SUITE_REPOSITORY="https://gitcode.com/boostkit/numpy.git"
ASV_SUITE_COMMIT="95422b21eb5b43a2453e45b8531a3dd09c9b61ab"
ASV_SUITE_COMMIT_SHORT="95422b2"
ASV_SUITE_BENCH_TREE="b76e6b454f70b2ceb13b7cfe8a22bce57717ac3f"
ASV_VERSION="0.6.4"

# The 1256 aggregate benchmark ids shipped with the case (one exact ASV
# benchmark id per line, verbatim from the boostkit benchmark guide).
ASV_LIST_NAME="1200+juhe_benches.txt"

# Pinned measurement environment.  The wheels are installed with
# --no-deps from the wheelhouse so the interpreter cannot drift between runs.
NUMPY_REQUIREMENTS_LOCK="${SCRIPT_DIR}/requirements.lock"
NUMPY_PIP_INDEXES=(
    "https://mirrors.aliyun.com/pypi/simple/"
    "https://repo.huaweicloud.com/repository/pypi/simple/"
    "https://pypi.tuna.tsinghua.edu.cn/simple"
)

BUILD_JOBS="${PERF_BUILD_JOBS:-$(nproc)}"
NUMPY_REPS="${PERF_REPS}"
NUMPY_WARMUPS="${PERF_WARMUPS}"
NUMPY_STATISTIC="median"

# Environment shared by every timed measurement.  It pins the interpreter hash
# seed, the locale/timezone, every BLAS/OpenMP thread pool and the network
# policy, so the measurement window never depends on runner defaults.
NUMPY_MEASUREMENT_ENV=(
    "OMP_NUM_THREADS=1"
    "OPENBLAS_NUM_THREADS=1"
    "MKL_NUM_THREADS=1"
    "NUMEXPR_NUM_THREADS=1"
    "VECLIB_MAXIMUM_THREADS=1"
    "BLIS_NUM_THREADS=1"
    "OMP_DYNAMIC=false"
    "PYTHONHASHSEED=0"
    "PYTHONDONTWRITEBYTECODE=1"
    "LC_ALL=C"
    "LANG=C"
    "TZ=UTC"
    "DEBUGINFOD_URLS="
    "http_proxy=http://127.0.0.1:9"
    "https_proxy=http://127.0.0.1:9"
    "HTTP_PROXY=http://127.0.0.1:9"
    "HTTPS_PROXY=http://127.0.0.1:9"
    "no_proxy="
    "NO_PROXY="
)

SOURCE_DIR=""
NUMPY_REPO_DIR=""
PY_SRC_DIR=""
PY_BUILD_DIR=""
PY_INSTALL_DIR=""
PYTHON_BIN=""
VENV_DIR=""
VENV_PY=""
ASV_BIN=""
WHEELHOUSE=""
ASV_DIR=""
RUNS_DIR=""
MANIFEST_FILE=""
ASV_CONF=""
ASV_LIST=""
ASV_RESULTS_DIR=""
ASV_HTML_DIR=""
RUNTIME_VERSIONS_JSON=""
NUMPY_SOURCE_RECORD=""
NUMPY_EXPECTED_COMMIT=""
NUMPY_EXPECTED_TREE=""
NUMPY_EXPECTED_BRANCH=""
NUMPY_EXPECTED_PARENT=""
NUMPY_HEAD_BRANCH=""
NUMPY_HEAD_COMMIT=""
NUMPY_HEAD_TREE=""
NUMPY_PARENT_COMMIT=""
NUMPY_PARENT_TREE=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

log_message() {
    printf '[numpy] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"
}

normalize_architecture() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

validate_variant() {
    case "${PERF_VARIANT}" in
        base|optimized) ;;
        *) log_message "ERROR: invalid build variant: ${PERF_VARIANT}"; return 10 ;;
    esac
}

validate_reps() {
    if [[ ! "${NUMPY_REPS}" =~ ^[0-9]+$ ]] || [[ "${NUMPY_REPS}" -lt 1 ]]; then
        log_message "ERROR: PERF_REPS must be a positive integer, got ${NUMPY_REPS}"
        return 20
    fi
    if [[ ! "${NUMPY_WARMUPS}" =~ ^[0-9]+$ ]]; then
        log_message "ERROR: PERF_WARMUPS must be a non-negative integer, got ${NUMPY_WARMUPS}"
        return 20
    fi
    if [[ "${NUMPY_WARMUPS}" -lt 1 ]]; then
        log_message "ERROR: PERF_WARMUPS must be at least 1: the first ASV sample is always discarded as warm-up"
        return 20
    fi
    if [[ "${NUMPY_REPS}" -lt 5 ]]; then
        log_message "WARNING: PERF_REPS=${NUMPY_REPS} is below the 5-sample minimum used for published numbers (local smoke runs only)"
    fi
}

check_architecture() {
    local actual expected
    actual="$(normalize_architecture "$(uname -m)")"
    expected="$(normalize_architecture "${EXPECTED_ARCH}")"
    if [[ "${actual}" != "${expected}" ]]; then
        log_message "ERROR: expected architecture ${expected}, runner is ${actual}"
        return 20
    fi
}

configure_runtime_paths() {
    validate_variant || return $?
    if [[ -z "${PERF_RUN_ID}" ]]; then
        PERF_RUN_ID="local-$(date -u '+%Y%m%dT%H%M%SZ')-$$"
    fi
    if [[ ! "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]]; then
        log_message "ERROR: PERF_RUN_ID contains unsafe characters: ${PERF_RUN_ID}"
        return 10
    fi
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
        PERF_WORK_DIR="/home/runner/boostkit-perf/${SOFTWARE_NAME}/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    fi
    TMPDIR="${PERF_WORK_DIR}/tmp"
    if [[ -z "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        PERF_ACTUAL_VERSION_FILE="${RESULTS_DIR}/actual-version.txt"
    fi

    SOURCE_DIR="${PERF_WORK_DIR}/src"
    NUMPY_REPO_DIR="${SOURCE_DIR}/numpy"
    PY_SRC_DIR="${PERF_WORK_DIR}/cpython-source/Python-${PYTHON_VERSION}"
    PY_BUILD_DIR="${PERF_WORK_DIR}/cpython-build"
    PY_INSTALL_DIR="${PERF_WORK_DIR}/cpython-install"
    PYTHON_BIN="${PY_INSTALL_DIR}/bin/python3"
    VENV_DIR="${PERF_WORK_DIR}/numpy-venv"
    VENV_PY="${VENV_DIR}/bin/python"
    ASV_BIN="${VENV_DIR}/bin/asv"
    WHEELHOUSE="${PERF_WORK_DIR}/wheelhouse"
    ASV_DIR="${PERF_WORK_DIR}/asv_bench"
    RUNS_DIR="${RESULTS_DIR}/runs"
    MANIFEST_FILE="${SCRIPT_DIR}/asv_bench/manifest.sha256"
    ASV_CONF="${ASV_DIR}/asv.conf.json"
    ASV_LIST="${SCRIPT_DIR}/fixtures/${ASV_LIST_NAME}"
    ASV_RESULTS_DIR="${ASV_DIR}/results"
    ASV_HTML_DIR="${ASV_DIR}/html"
    RUNTIME_VERSIONS_JSON="${PERF_WORK_DIR}/runtime-versions.json"
    NUMPY_SOURCE_RECORD="${PERF_WORK_DIR}/numpy-source.txt"

    export SOFTWARE_NAME SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT
    export PERF_RUN_ID RESULTS_DIR PERF_WORK_DIR PERF_ACTUAL_VERSION_FILE TMPDIR
    export PYTHON_VERSION PYTHON_VERSION_SHORT PYTHON_SHA256 PYTHON_BYTES PYTHON_TARBALL
    export PYTHON_BIN VENV_DIR VENV_PY ASV_BIN WHEELHOUSE ASV_DIR RUNS_DIR
    export MANIFEST_FILE ASV_CONF ASV_LIST ASV_RESULTS_DIR ASV_HTML_DIR
    export RUNTIME_VERSIONS_JSON BUILD_JOBS
    export NUMPY_REPS NUMPY_WARMUPS NUMPY_STATISTIC
    export NUMPY_BASELINE_COMMIT ASV_SUITE_COMMIT ASV_VERSION NUMPY_REQUIREMENTS_LOCK
    export NUMPY_PYTHON_SHORT
    export NUMPY_SOURCE_RECORD NUMPY_OPTIMIZED_BRANCH NUMPY_OPTIMIZED_RANGE
    export NUMPY_LOCAL_ROOT NUMPY_SOURCE_ARCHIVE_DIR NUMPY_SUBMODULE_ARCHIVE_DIR
    export NUMPY_HEAD_BRANCH NUMPY_HEAD_COMMIT NUMPY_HEAD_TREE
    export NUMPY_PARENT_COMMIT NUMPY_PARENT_TREE
}

initialize_runtime() {
    configure_runtime_paths || return $?
    mkdir -p "${RESULTS_DIR}" "${PERF_WORK_DIR}" "${TMPDIR}" "${RUNS_DIR}" "${WHEELHOUSE}"
}

# Everything a measured process must inherit.  The exec wrapper only forwards
# HOME/TMPDIR/PERF_RUN_ID, so callers pass this array explicitly via `env`.
numpy_measurement_env() {
    local dir="${1:-${PERF_WORK_DIR}/home}"
    mkdir -p "${dir}" "${TMPDIR}"
    printf '%s\n' \
        "${NUMPY_MEASUREMENT_ENV[@]}" \
        "HOME=${dir}"
}

# The optimized variant lets ASV build the measured commit itself (`python -m
# build` in an isolated environment plus the per-commit benchmark virtualenv), so
# exactly that invocation needs the package mirrors.  The measurement black hole
# is lifted for it and the pinned pip index is handed over explicitly, so ASV's
# environments and its isolated build resolve the same wheels the build stage
# used.  Base measurements keep the black hole.
numpy_pip_index_env() {
    local index host
    local -a hosts=()
    for index in "${NUMPY_PIP_INDEXES[@]}"; do
        host="${index#*://}"
        hosts+=("${host%%/*}")
    done
    printf 'PIP_INDEX_URL=%s\n' "${NUMPY_PIP_INDEXES[0]}"
    printf 'PIP_EXTRA_INDEX_URL=%s\n' "${NUMPY_PIP_INDEXES[*]:1}"
    printf 'PIP_TRUSTED_HOST=%s\n' "${hosts[*]}"
    printf 'PIP_DISABLE_PIP_VERSION_CHECK=1\n'
}

# Environment of an ASV invocation, one KEY=VALUE per line.
numpy_asv_env() {
    local dir="${1:-${PERF_WORK_DIR}/home}" entry
    mkdir -p "${dir}" || return 30
    if [ "${PERF_VARIANT}" = "optimized" ]; then
        for entry in "${NUMPY_MEASUREMENT_ENV[@]}"; do
            case "${entry}" in
                http_proxy=*|https_proxy=*|HTTP_PROXY=*|HTTPS_PROXY=*|no_proxy=*|NO_PROXY=*)
                    continue
                    ;;
            esac
            printf '%s\n' "${entry}"
        done
        numpy_pip_index_env
    else
        printf '%s\n' "${NUMPY_MEASUREMENT_ENV[@]}"
    fi
    printf 'HOME=%s\n' "${dir}"
}

# ------------------------------------------------------------------------------
# Small guards shared by the stages
# ------------------------------------------------------------------------------
numpy_require_host_tools() {
    local missing=() tool
    for tool in docker curl sha256sum tar git; do
        command -v "${tool}" >/dev/null 2>&1 || missing+=("${tool}")
    done
    if [ "${#missing[@]}" -ne 0 ]; then
        log_message "ERROR: missing host tools: ${missing[*]}"
        return 30
    fi
}

numpy_container_python_version() {
    numpy_container_exec "${PYTHON_BIN}" -c 'import sys; print("%d.%d.%d" % sys.version_info[:3])'
}

numpy_container_numpy_version() {
    numpy_container_exec "${VENV_PY}" -c 'import numpy; print(numpy.__version__)'
}

numpy_repo_commit() {
    numpy_container_exec git -C "${NUMPY_REPO_DIR}" rev-parse HEAD
}

numpy_repo_tree() {
    numpy_container_exec git -C "${NUMPY_REPO_DIR}" rev-parse 'HEAD^{tree}'
}

# Verify the vendored ASV suite against its sha256 manifest.  The suite is the
# only mutable input that is not pinned by a git hash, so it is checked on every
# single stage instead of only at build time.
numpy_verify_asv_suite() {
    local dir="$1"
    [ -f "${dir}/manifest.sha256" ] || {
        log_message "ERROR: ASV suite manifest is missing in ${dir}"
        return 30
    }
    if ! numpy_container_exec_at "${dir}" sha256sum -c manifest.sha256 --quiet >/dev/null 2>&1; then
        log_message "ERROR: vendored ASV suite does not match manifest.sha256 (${dir})"
        return 30
    fi
}

numpy_count_benchmarks() {
    local list="$1"
    [ -f "${list}" ] || {
        log_message "ERROR: benchmark id list is missing: ${list}"
        return 30
    }
    grep -cve '^[[:space:]]*$' "${list}" || true
}

write_actual_version() {
    local version="${1:-${SOFTWARE_VERSION}}"
    printf '%s\n' "${version}" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    log_message "recorded actual software version: $(cat "${PERF_ACTUAL_VERSION_FILE}")"
}

# The base variant pins the measured commit in this file; the optimized variant
# measures the tip of a branch, so its build stage resolves the commit graph and
# records it.  Later stages read it back instead of guessing.
numpy_source_record_value() {
    local key="${1:?key required}" line
    [ -f "${NUMPY_SOURCE_RECORD}" ] || return 1
    while IFS= read -r line; do
        case "${line}" in
            "${key}="*) printf '%s\n' "${line#*=}"; return 0 ;;
        esac
    done < "${NUMPY_SOURCE_RECORD}"
    return 1
}

# Resolve the commit the measured checkout must be at.  Idempotent: the build
# stage already knows it, every other stage loads it from the source record.
numpy_load_expected_source() {
    if [ -n "${NUMPY_EXPECTED_COMMIT}" ]; then
        return 0
    fi
    if [ "${PERF_VARIANT}" = "optimized" ]; then
        NUMPY_EXPECTED_COMMIT="$(numpy_source_record_value head)" || {
            log_message "ERROR: ${NUMPY_SOURCE_RECORD} is missing; the optimized build stage must run first"
            return 30
        }
        NUMPY_EXPECTED_TREE="$(numpy_source_record_value head_tree)" || return 30
        NUMPY_EXPECTED_BRANCH="$(numpy_source_record_value branch)" || return 30
        NUMPY_EXPECTED_PARENT="$(numpy_source_record_value parent)" || return 30
        if [ "${NUMPY_EXPECTED_BRANCH}" != "${NUMPY_OPTIMIZED_BRANCH}" ]; then
            log_message "ERROR: ${NUMPY_SOURCE_RECORD} records branch ${NUMPY_EXPECTED_BRANCH}, expected ${NUMPY_OPTIMIZED_BRANCH}"
            return 30
        fi
    else
        NUMPY_EXPECTED_COMMIT="${NUMPY_BASELINE_COMMIT}"
        NUMPY_EXPECTED_TREE="${NUMPY_BASELINE_TREE}"
        NUMPY_EXPECTED_BRANCH=""
        NUMPY_EXPECTED_PARENT=""
    fi
    export NUMPY_EXPECTED_COMMIT NUMPY_EXPECTED_TREE NUMPY_EXPECTED_BRANCH NUMPY_EXPECTED_PARENT
    return 0
}

# Prove that the container really carries the pinned interpreter, the expected
# NumPy source (commit + tree), the vendored ASV suite (manifest-checked) and the
# shipped benchmark list.  Both the start stage (before discovery) and the test
# stage (before the expensive run) call this so neither can start from a
# half-built environment.
numpy_verify_runtime_payload() {
    local python_version numpy_version commit tree machine_file count
    python_version="$(numpy_container_python_version)" || return 30
    if [ "${python_version}" != "${PYTHON_VERSION}" ]; then
        log_message "ERROR: container CPython is ${python_version}, expected ${PYTHON_VERSION}"
        return 30
    fi
    numpy_version="$(numpy_container_numpy_version)" || return 30
    if [ "${numpy_version}" != "${SOFTWARE_VERSION}" ]; then
        log_message "ERROR: container NumPy is ${numpy_version}, expected ${SOFTWARE_VERSION}"
        return 30
    fi
    numpy_load_expected_source || return $?
    commit="$(numpy_repo_commit)" || return 30
    tree="$(numpy_repo_tree)" || return 30
    if [ "${commit}" != "${NUMPY_EXPECTED_COMMIT}" ] || [ "${tree}" != "${NUMPY_EXPECTED_TREE}" ]; then
        log_message "ERROR: NumPy checkout is ${commit}/${tree}, expected ${NUMPY_EXPECTED_COMMIT}/${NUMPY_EXPECTED_TREE}"
        return 30
    fi
    numpy_verify_asv_suite "${ASV_DIR}" || return $?
    machine_file="${PERF_WORK_DIR}/home/.asv-machine.json"
    numpy_container_exec test -s "${machine_file}" || {
        log_message "ERROR: asv machine file is missing: ${machine_file}"
        return 30
    }
    count="$(numpy_count_benchmarks "${ASV_LIST}")"
    if [ "${count}" -lt 1200 ]; then
        log_message "ERROR: the benchmark id list unexpectedly shrank to ${count} entries"
        return 30
    fi
    log_message "payload verified: CPython ${python_version}, NumPy ${numpy_version}, commit ${commit:0:8} (${NUMPY_EXPECTED_BRANCH:-${PERF_VARIANT}}), ${count} benchmark ids"
}

# ==============================================================================
# Local (pre-staged) dependency inputs
# ==============================================================================
# Every download in this case is tried from a local path first: a hit that
# passes its checksum is used as-is, a miss falls back to the configured
# mirrors, and a fallback that fails too returns 30.  The paths are read-only
# inputs shared by every run on the runner, so a runner can be pre-staged once
# and then build and measure without network access.  Every log line about
# them carries the [deps] prefix.
NUMPY_LOCAL_ROOT="${NUMPY_LOCAL_ROOT:-/home/runner/software}"
NUMPY_SOURCE_ARCHIVE_DIR="${NUMPY_SOURCE_ARCHIVE_DIR:-${NUMPY_LOCAL_ROOT}/numpy}"
NUMPY_WHEELHOUSE_DIR="${NUMPY_WHEELHOUSE_DIR:-}"
NUMPY_SUBMODULE_ARCHIVE_DIR="${NUMPY_SUBMODULE_ARCHIVE_DIR:-${NUMPY_SOURCE_ARCHIVE_DIR}/submodules}"
# Names of the pinned archives inside NUMPY_SOURCE_ARCHIVE_DIR.
NUMPY_LOCAL_NUMPY_ARCHIVE="${NUMPY_SOURCE_ARCHIVE_DIR}/numpy-${NUMPY_BASELINE_COMMIT:0:12}"

numpy_local_arch() {
    numpy_normalize_arch "${EXPECTED_ARCH:-$(uname -m)}"
}

# Absolute path of the measurement wheelhouse: every pinned wheel from
# requirements.lock for this architecture.
numpy_local_wheelhouse() {
    if [ -n "${NUMPY_WHEELHOUSE_DIR}" ]; then
        printf '%s\n' "${NUMPY_WHEELHOUSE_DIR}"
    else
        printf '%s\n' "${NUMPY_SOURCE_ARCHIVE_DIR}/wheels/$(numpy_local_arch)"
    fi
}

# Print the first pre-staged file that exists, return 1 when none does.
numpy_local_file() {
    local file
    for file in "$@"; do
        if [ -s "${file}" ]; then
            printf '%s\n' "${file}"
            return 0
        fi
    done
    return 1
}

# Git bundle (preferred) or directory holding one pre-staged NumPy submodule.
numpy_local_submodule_source() {
    local name="$1" candidate
    for candidate in "${NUMPY_SUBMODULE_ARCHIVE_DIR}/${name}.bundle" \
        "${NUMPY_SUBMODULE_ARCHIVE_DIR}/${name}"; do
        if [ -e "${candidate}" ]; then
            printf '%s\n' "${candidate}"
            return 0
        fi
    done
    return 1
}

# Whether this run may write into the shared image archive cache.
numpy_dir_writable() {
    local dir="$1" probe
    [ -n "${dir}" ] || return 1
    mkdir -p "${dir}" 2>/dev/null || return 1
    probe="${dir}/.write-probe.$$"
    if ( : > "${probe}" ) 2>/dev/null; then
        rm -f "${probe}"
        return 0
    fi
    return 1
}

# Returns 0 when the local wheelhouse may be used, 1 when it is absent and 30
# when its optional SHA256SUMS manifest does not match the wheels on disk.
numpy_verify_local_wheelhouse() {
    local dir="$1" manifest
    [ -d "${dir}" ] || return 1
    for manifest in "${dir}/SHA256SUMS" "${dir}/sha256sums"; do
        if [ -s "${manifest}" ]; then
            if numpy_container_exec bash -c \
                "cd '${dir}' && sha256sum -c '$(basename "${manifest}")'" >/dev/null 2>&1; then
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

# The private openEuler container runtime (generated block) follows below.  Do
# not hand edit it: regenerate with adaptation/scripts/add-container-block.py.

# >>> container-runtime:begin
# ==============================================================================
# Private openEuler container runtime
# ==============================================================================
# Every stage of this case runs inside a per-run openEuler 24.03 LTS SP4
# container.  The host keeps only Docker, download/verification tooling, the
# framework and the strict result parser; package installation, source
# extraction, builds, the measured process tree and cleanup happen inside the
# container.  The contract mirrors software/Database/mysql,
# software/Bigdata/ray and software/Others/unixbench.
#
# Generated by adaptation/scripts/add-container-block.py -- do not hand edit the
# region between the markers; change the template instead.
NUMPY_IMAGE_ARCHIVE_DIR="${NUMPY_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
NUMPY_CA_ANCHORS_DIR="${NUMPY_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
NUMPY_CONTAINER_IMAGE="${NUMPY_CONTAINER_IMAGE:-}"
NUMPY_CONTAINER_NAME="${NUMPY_CONTAINER_NAME:-}"
NUMPY_CONTAINER_HOME="${NUMPY_CONTAINER_HOME:-}"
declare -p NUMPY_CONTAINER_EXTRA_ARGS >/dev/null 2>&1 || NUMPY_CONTAINER_EXTRA_ARGS=()

numpy_normalize_arch() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

numpy_configure_container() {
    local arch
    arch="$(numpy_normalize_arch "${EXPECTED_ARCH:-$(uname -m)}")"
    [ -n "${NUMPY_CONTAINER_NAME}" ] || NUMPY_CONTAINER_NAME="boostkit-numpy-${arch}-${PERF_RUN_ID}"
    [ -n "${NUMPY_CONTAINER_HOME}" ] || NUMPY_CONTAINER_HOME="${PERF_WORK_DIR}/home"
    export NUMPY_CONTAINER_NAME NUMPY_CONTAINER_HOME
}

numpy_with_proxy() {
    if [ -n "${PERF_PROXY:-}" ]; then
        http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" no_proxy="localhost,127.0.0.1,::1" "$@"
    else
        "$@"
    fi
}

require_numpy_docker() {
    if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
        log_message 'ERROR: an accessible Docker daemon is required for the private container'
        return 30
    fi
}

verify_numpy_container_image_release() {
    local release
    release="$(docker run --rm --network=none "${NUMPY_CONTAINER_IMAGE}" cat /etc/os-release 2>/dev/null)" || {
        log_message 'ERROR: cannot read the loaded openEuler image release'
        return 30
    }
    case "${release}" in
        *'24.03'*) ;;
        *) log_message 'ERROR: loaded container image is not openEuler 24.03 LTS SP4'; return 30 ;;
    esac
}

prepare_numpy_container_image() {
    local arch archive_name archive checksum image_url load_output image_architecture
    arch="$(numpy_normalize_arch "${EXPECTED_ARCH}")"
    archive_name="openEuler-docker.${arch}.tar.xz"
    image_url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${arch}/${archive_name}"
    mkdir -p "${PERF_WORK_DIR}" || return 30
    mkdir -p "${NUMPY_IMAGE_ARCHIVE_DIR}" 2>/dev/null || true
    archive="${NUMPY_IMAGE_ARCHIVE_DIR}/${archive_name}"
    checksum="${archive}.sha256sum"
    if [ -s "${archive}" ]; then
        log_message "[deps] using the pre-staged container image archive ${archive}"
        if [ ! -s "${checksum}" ]; then
            log_message "[deps] fetching the missing checksum for the pre-staged archive: ${image_url}.sha256sum"
            numpy_with_proxy curl -fSL --retry 3 --connect-timeout 30 \
                -o "${checksum}.part" "${image_url}.sha256sum" || true
            if [ -s "${checksum}.part" ]; then
                mv -f "${checksum}.part" "${checksum}" || return 30
            else
                rm -f "${checksum}.part" || true
            fi
        fi
    elif numpy_dir_writable "${NUMPY_IMAGE_ARCHIVE_DIR}"; then
        # The archive is a shared cache: download it straight into it so every
        # later run on this runner starts from the local copy.
        log_message "[deps] no container image archive at ${archive}; downloading it once into the shared cache: ${image_url}"
        numpy_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${archive}.part" "${image_url}" || return 30
        mv -f "${archive}.part" "${archive}" || return 30
        numpy_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${image_url}.sha256sum" || return 30
    else
        log_message "[deps] WARNING: the shared cache ${NUMPY_IMAGE_ARCHIVE_DIR} is not writable, downloading ${archive_name} into ${PERF_WORK_DIR} for this run only"
        archive="${PERF_WORK_DIR}/${archive_name}"
        checksum="${archive}.sha256sum"
        numpy_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${archive}.part" "${image_url}" || return 30
        mv -f "${archive}.part" "${archive}" || return 30
        numpy_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${image_url}.sha256sum" || return 30
    fi
    if [ -s "${checksum}" ]; then
        ( cd "$(dirname "${archive}")" && sha256sum -c "$(basename "${checksum}")" ) >/dev/null || {
            log_message "ERROR: container image checksum mismatch: ${archive}"
            return 30
        }
    else
        log_message "WARNING: no checksum file next to ${archive}; relying on the pinned path only (pre-stage ${archive}.sha256sum to verify it)"
    fi
    log_message "loading verified openEuler container image: ${archive}"
    load_output="$(docker load --input "${archive}")" || return 30
    NUMPY_CONTAINER_IMAGE="$(printf '%s\n' "${load_output}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
    if [ -z "${NUMPY_CONTAINER_IMAGE}" ] || ! docker image inspect "${NUMPY_CONTAINER_IMAGE}" >/dev/null 2>&1; then
        log_message "ERROR: docker load did not report an inspectable image: ${load_output}"
        return 30
    fi
    image_architecture="$(docker image inspect --format '{{.Architecture}}' "${NUMPY_CONTAINER_IMAGE}")"
    case "${arch}:${image_architecture}" in
        x86_64:amd64|aarch64:arm64) ;;
        *)
            log_message "ERROR: loaded image architecture is ${image_architecture}, expected ${arch}"
            return 30
            ;;
    esac
    verify_numpy_container_image_release || return $?
    export NUMPY_CONTAINER_IMAGE
    log_message "openEuler container image is ready: ${NUMPY_CONTAINER_IMAGE} (${image_architecture})"
}

sweep_numpy_stale_containers() {
    local name label names
    command -v docker >/dev/null 2>&1 || return 0
    names="$(docker ps -a --filter "name=^boostkit-numpy-" --format '{{.Names}}' 2>/dev/null || true)"
    [ -n "${names}" ] || return 0
    while IFS= read -r name; do
        [ -n "${name}" ] || continue
        [ "${name}" = "${NUMPY_CONTAINER_NAME}" ] && continue
        label="$(docker inspect --format '{{index .Config.Labels "boostkit.numpy.run-id"}}' "${name}" 2>/dev/null || true)"
        [ -n "${label}" ] || continue
        [ "${label}" = "${PERF_RUN_ID}" ] && continue
        docker rm --force "${name}" >/dev/null 2>&1 || true
        log_message "removed stale container from an earlier run: ${name}"
    done <<< "${names}"
}

start_numpy_container() {
    local -a cert_mount=()
    local case_dir_mount_suffix=""
    numpy_configure_container
    require_numpy_docker || return $?
    if docker container inspect "${NUMPY_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "ERROR: refusing to reuse an existing container: ${NUMPY_CONTAINER_NAME}"
        return 40
    fi
    sweep_numpy_stale_containers || true
    prepare_numpy_container_image || return $?
    # The case directory carries the benchmark sources and the timing harness, so
    # it is mounted read-only unless the standalone entry point keeps its results
    # inside the case directory.
    case "${RESULTS_DIR}" in
        "${SCRIPT_DIR}"/*) ;;
        *) case_dir_mount_suffix=",readonly" ;;
    esac
    if [ -n "${PERF_PROXY:-}" ]; then
        [ -d "${NUMPY_CA_ANCHORS_DIR}" ] || {
            log_message "ERROR: proxy CA directory is missing: ${NUMPY_CA_ANCHORS_DIR}"
            return 30
        }
        cert_mount+=(--mount "type=bind,source=${NUMPY_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    # Read-only local dependency inputs: the pre-staged archives, the submodule
    # bundles and the measurement wheelhouse are mounted at their host paths, so
    # the builder reads them from inside the container without any download.
    # Directories that do not exist are skipped, which keeps a runner without
    # pre-staged inputs unchanged.
    local -a local_mounts=()
    local local_dir seen_mount=" "
    for local_dir in "${NUMPY_SOURCE_ARCHIVE_DIR}" "${NUMPY_SUBMODULE_ARCHIVE_DIR}" "$(numpy_local_wheelhouse)"; do
        [ -d "${local_dir}" ] || continue
        case "${seen_mount}" in
            *" ${local_dir} "*) continue ;;
        esac
        seen_mount="${seen_mount}${local_dir} "
        local_mounts+=(--mount "type=bind,source=${local_dir},target=${local_dir},readonly")
        log_message "[deps] mounting the read-only local dependency directory ${local_dir}"
    done
    mkdir -p "${NUMPY_CONTAINER_HOME}" || return 40
    log_message "starting private container ${NUMPY_CONTAINER_NAME} (host network, shared work and result directories)"
    docker run --detach --name "${NUMPY_CONTAINER_NAME}" \
        --label "boostkit.numpy.run-id=${PERF_RUN_ID}" \
        --network=host \
        --user "$(id -u):$(id -g)" \
        --ulimit nofile=1048576:1048576 \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount "type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR}${case_dir_mount_suffix}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
        "${cert_mount[@]}" ${local_mounts[@]+"${local_mounts[@]}"} \
        "${NUMPY_CONTAINER_EXTRA_ARGS[@]}" \
        "${NUMPY_CONTAINER_IMAGE}" sleep infinity >/dev/null || return 40
    if [ -n "${PERF_PROXY:-}" ]; then
        docker exec --user 0 "${NUMPY_CONTAINER_NAME}" update-ca-trust extract || {
            log_message 'ERROR: failed to update CA trust in the container'
            return 30
        }
    fi
    if docker exec --user 0 "${NUMPY_CONTAINER_NAME}" test -f /etc/yum.repos.d/openEuler.repo; then
        log_message 'switching private container repositories to the Huawei openEuler mirror'
        docker exec --user 0 "${NUMPY_CONTAINER_NAME}" sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || {
            log_message 'ERROR: failed to switch the container repositories to the Huawei mirror'
            return 30
        }
    fi
    log_message "private container is running: ${NUMPY_CONTAINER_NAME}"
}

check_numpy_container() {
    numpy_configure_container
    [ "$(docker inspect --format '{{.State.Running}}' "${NUMPY_CONTAINER_NAME}" 2>/dev/null)" = "true" ] || {
        log_message "ERROR: managed container is not running: ${NUMPY_CONTAINER_NAME}"
        return 40
    }
}

numpy_docker_exec() {
    local workdir="$1" user="$2"
    shift 2
    numpy_configure_container
    local -a options=()
    local -a proxy=()
    [ -z "${PERF_PROXY:-}" ] || proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}" -e 'no_proxy=localhost,127.0.0.1,::1')
    options+=("${proxy[@]}")
    options+=(-e "HOME=${NUMPY_CONTAINER_HOME}" -e "TMPDIR=${TMPDIR:-/tmp}" -e "PERF_RUN_ID=${PERF_RUN_ID}")
    [ -z "${workdir}" ] || options+=(--workdir "${workdir}")
    [ "${user}" != "root" ] || options+=(--user 0)
    docker exec "${options[@]}" "${NUMPY_CONTAINER_NAME}" "$@"
}

numpy_container_exec() { numpy_docker_exec '' '' "$@"; }

numpy_container_exec_at() {
    local workdir="$1"
    shift
    numpy_docker_exec "${workdir}" '' "$@"
}

numpy_container_exec_root() { numpy_docker_exec '' root "$@"; }

numpy_container_exec_root_at() {
    local workdir="$1"
    shift
    numpy_docker_exec "${workdir}" root "$@"
}

remove_numpy_container() {
    numpy_configure_container
    command -v docker >/dev/null 2>&1 || return 0
    docker container inspect "${NUMPY_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    if [ "$(docker inspect --format '{{index .Config.Labels "boostkit.numpy.run-id"}}' "${NUMPY_CONTAINER_NAME}" 2>/dev/null)" != "${PERF_RUN_ID}" ]; then
        log_message "ERROR: refusing to remove a container without this task's run-id label: ${NUMPY_CONTAINER_NAME}"
        return 60
    fi
    docker stop --time 30 "${NUMPY_CONTAINER_NAME}" >/dev/null || return 60
    docker rm "${NUMPY_CONTAINER_NAME}" >/dev/null || return 60
    log_message "removed managed container ${NUMPY_CONTAINER_NAME}"
}
# >>> container-runtime:end
