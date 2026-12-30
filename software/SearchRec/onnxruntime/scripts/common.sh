#!/usr/bin/env bash
# ==============================================================================
# onnxruntime 1.26.0 open-box performance case -- shared configuration.
# ==============================================================================
# The case measures the unmodified ONNX Runtime 1.26.0 CPU build (installed from
# the pinned wheel) on the two recommendation models that ship with the
# "ORT 开箱测试指导" kit: bst_mmoe (sparse+dense MMoE) and wd_dcn (wide&deep DCN).
# Every timed process runs inside a private openEuler 24.03 LTS SP4 container;
# the host only orchestrates Docker and runs the strict result parser.
#
# Layout inside the per-run work directory (${PERF_WORK_DIR}):
#   models/                 sha256-verified copies of the two .onnx files
#   pip-cache/              wheel cache handed to the container pip
#   cpu-topology.json       the core/thread selection the container is pinned to
#   home/                   container HOME
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

SOFTWARE_NAME="onnxruntime"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-1.26.0}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
PERF_REPS="${PERF_REPS:-6}"
PERF_WARMUPS="${PERF_WARMUPS:-1}"

# ------------------------------------------------------------------------------
# Pinned inputs
# ------------------------------------------------------------------------------
# ONNX Runtime 1.26.0 CPU wheel from PyPI (manylinux_2_27/2_28, cp311).  The
# wheel is installed by version, never by hash: PyPI republishes identical
# wheels across mirrors and an unbuildable pin would break the offline runner.
ONNX_ORT_VERSION="1.26.0"
# The kit pins numpy==2.5.3, a version that does not exist on PyPI (the newest
# 2.x release is 2.4.6).  The case therefore pins the newest available 2.x
# release and records the deviation in the README.
ONNX_NUMPY_VERSION="2.4.6"
ONNX_PYTHON_SHORT="3.11"

# Measurement shape, taken verbatim from the kit:
#   1000 inferences per sample, random inputs generated in chunks of 50,
#   batch sizes 32/64/128, intra-op 32 threads, inter-op 16 threads.
ONNX_INFERENCES=1000
ONNX_CHUNK=50
ONNX_SEED=42
ONNX_INTRA_THREADS=32
ONNX_INTER_THREADS=16
ONNX_BATCH_SIZES=(32 64 128)
ONNX_MODELS=(bst_mmoe wd_dcn)
# The kit measures on a 16-core / 32-thread slice (numactl -C "0-31" on the
# 950, "0-15,192-207" on the 9654).  The case derives the same 16 physical cores
# from the host topology instead of hardcoding CPU numbers.
ONNX_CORES=16
ONNX_MEMORY_LIMIT="${ONNX_MEMORY_LIMIT:-64g}"

ONNX_MODEL_SHA256_bst_mmoe="5627c9a592184ea95c80e48779aeece99b8f1b15c6ccfa95144546941b245173"
ONNX_MODEL_SHA256_wd_dcn="8633741a56d538bae22e598780dc6017f0bd3ca13c2883974901db3685d7f6ae"
ONNX_MODEL_BYTES_bst_mmoe="154874692"
ONNX_MODEL_BYTES_wd_dcn="587324428"
# Offline-first asset order.  The models ship with the Huawei test kit and have
# no public download URL, so the runner cache is the only automatic source; a
# missing model aborts the build with an explicit instruction instead of
# silently shrinking the load.
ONNX_MODEL_CACHE_DIRS=(
    "/home/runner/software/${SOFTWARE_NAME}/packages/models"
    "/home/runner/software/${SOFTWARE_NAME}/models"
)
ONNX_PIP_INDEXES=(
    "https://mirrors.huaweicloud.com/repository/pypi/simple"
    "https://mirrors.aliyun.com/pypi/simple/"
)

# Environment shared by every timed process.  The network black hole keeps a
# measurement from blocking on an unexpected download; the locale and hash seed
# are pinned so input generation is reproducible.
ONNX_MEASUREMENT_ENV=(
    "PYTHONHASHSEED=0"
    "PYTHONDONTWRITEBYTECODE=1"
    "LC_ALL=C"
    "LANG=C"
    "TZ=UTC"
    "OMP_NUM_THREADS=${ONNX_INTRA_THREADS}"
    "KMP_AFFINITY=disabled"
    "http_proxy=http://127.0.0.1:9"
    "https_proxy=http://127.0.0.1:9"
    "HTTP_PROXY=http://127.0.0.1:9"
    "HTTPS_PROXY=http://127.0.0.1:9"
    "no_proxy="
    "NO_PROXY="
)

MODELS_DIR=""
PIP_CACHE_DIR=""
ONNX_PYDEPS_DIR=""
RUNS_DIR=""
CPU_TOPOLOGY_JSON=""
BENCH_RAW_JSON=""
BENCH_RESULT_JSON=""
RUNTIME_INFO_JSON=""
ONNX_CPU_LIST=""
ONNX_THREADS=""
ONNX_THREADS_PER_CORE=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

log_message() {
    printf '[onnxruntime] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"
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
    if [[ ! "${PERF_REPS}" =~ ^[0-9]+$ ]] || [[ "${PERF_REPS}" -lt 1 ]]; then
        log_message "ERROR: PERF_REPS must be a positive integer, got ${PERF_REPS}"
        return 20
    fi
    if [[ ! "${PERF_WARMUPS}" =~ ^[0-9]+$ ]] || [[ "${PERF_WARMUPS}" -lt 1 ]]; then
        log_message "ERROR: PERF_WARMUPS must be at least 1 (the first sample is always discarded)"
        return 20
    fi
    if [[ "${PERF_REPS}" -lt 5 ]]; then
        log_message "WARNING: PERF_REPS=${PERF_REPS} is below the 5-sample minimum used for published numbers"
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

    MODELS_DIR="${PERF_WORK_DIR}/models"
    PIP_CACHE_DIR="${PERF_WORK_DIR}/pip-cache"
    # The container runs as the invoking (unprivileged) user, so the wheels are
    # installed into a work-directory target instead of the system site-packages.
    ONNX_PYDEPS_DIR="${PERF_WORK_DIR}/pydeps"
    RUNS_DIR="${RESULTS_DIR}/runs"
    CPU_TOPOLOGY_JSON="${PERF_WORK_DIR}/cpu-topology.json"
    BENCH_RAW_JSON="${RESULTS_DIR}/benchmark_onnxruntime.json"
    BENCH_RESULT_JSON="${RESULTS_DIR}/results.json"
    RUNTIME_INFO_JSON="${RESULTS_DIR}/runtime.json"

    export SOFTWARE_NAME SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT
    export PERF_RUN_ID RESULTS_DIR PERF_WORK_DIR PERF_ACTUAL_VERSION_FILE TMPDIR
    export MODELS_DIR PIP_CACHE_DIR ONNX_PYDEPS_DIR RUNS_DIR CPU_TOPOLOGY_JSON
    export BENCH_RAW_JSON BENCH_RESULT_JSON RUNTIME_INFO_JSON
    export ONNX_ORT_VERSION ONNX_NUMPY_VERSION ONNX_PYTHON_SHORT
    export ONNX_INFERENCES ONNX_CHUNK ONNX_SEED ONNX_INTRA_THREADS ONNX_INTER_THREADS
    export ONNX_CORES ONNX_MEMORY_LIMIT ONNX_CPU_LIST ONNX_THREADS ONNX_THREADS_PER_CORE
    export PERF_REPS PERF_WARMUPS
}

initialize_runtime() {
    configure_runtime_paths || return $?
    mkdir -p "${RESULTS_DIR}" "${PERF_WORK_DIR}" "${TMPDIR}" "${RUNS_DIR}" \
        "${MODELS_DIR}" "${PIP_CACHE_DIR}" "${ONNX_PYDEPS_DIR}" "${PERF_WORK_DIR}/home"
}

# Run the container interpreter with the case's wheel target on PYTHONPATH.  The
# container executes as the unprivileged host user, so every wheel lives under
# ${ONNX_PYDEPS_DIR} and never in the image's site-packages.
onnx_container_python() {
    onnxruntime_container_exec env "PYTHONPATH=${ONNX_PYDEPS_DIR}" python3 "$@"
}

# Everything a measured process must inherit.  The container exec wrapper only
# forwards HOME/TMPDIR/PERF_RUN_ID, so callers pass this array explicitly.
onnx_measurement_env() {
    local dir="${1:-${PERF_WORK_DIR}/home}"
    mkdir -p "${dir}" "${TMPDIR}"
    printf '%s\n' "${ONNX_MEASUREMENT_ENV[@]}" "HOME=${dir}"
}

# ------------------------------------------------------------------------------
# Pinned CPU slice
# ------------------------------------------------------------------------------
# Derive a 16-physical-core slice (all SMT threads of those cores, at most 32
# logical CPUs) from the host topology and pin the container to it.  Pure
# function of /sys + the allowed CPU mask, never of hardcoded CPU numbers.
onnx_configure_cpu_set() {
    local selection
    if [[ -n "${ONNX_CPU_LIST}" ]]; then
        ONNX_THREADS="${ONNX_THREADS:-${ONNX_INTRA_THREADS}}"
        ONNX_THREADS_PER_CORE="${ONNX_THREADS_PER_CORE:-2}"
        ONNXRUNTIME_CONTAINER_EXTRA_ARGS=(
            "--cpuset-cpus=${ONNX_CPU_LIST}"
            "--memory=${ONNX_MEMORY_LIMIT}"
        )
        export ONNX_CPU_LIST ONNX_THREADS ONNX_THREADS_PER_CORE
        export ONNXRUNTIME_CONTAINER_EXTRA_ARGS
        return 0
    fi
    selection="$(python3 "${SCRIPT_DIR}/scripts/bench/cpu_selection.py" \
        --cores "${ONNX_CORES}" --json "${CPU_TOPOLOGY_JSON}")" || {
        log_message "ERROR: cannot derive the CPU slice from the host topology"
        return 30
    }
    ONNX_CPU_LIST="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["cpu_list"])' <<<"${selection}")" || return 30
    ONNX_THREADS="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["threads"])' <<<"${selection}")" || return 30
    ONNX_THREADS_PER_CORE="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["threads_per_core"])' <<<"${selection}")" || return 30
    if [[ -z "${ONNX_CPU_LIST}" || -z "${ONNX_THREADS}" ]]; then
        log_message "ERROR: CPU slice selection returned an empty result"
        return 30
    fi
    export ONNX_CPU_LIST ONNX_THREADS ONNX_THREADS_PER_CORE
    # The container is pinned to the slice instead of relying on numactl inside
    # it: docker's cpuset is enforced for every process the container spawns,
    # including onetbb worker threads that numactl does not follow.
    ONNXRUNTIME_CONTAINER_EXTRA_ARGS=(
        "--cpuset-cpus=${ONNX_CPU_LIST}"
        "--memory=${ONNX_MEMORY_LIMIT}"
    )
    export ONNXRUNTIME_CONTAINER_EXTRA_ARGS
    log_message "measurement CPU slice: ${ONNX_CPU_LIST} (${ONNX_CORES} cores, ${ONNX_THREADS} threads, ${ONNX_THREADS_PER_CORE} thread(s)/core)"
}

# ------------------------------------------------------------------------------
# Model assets
# ------------------------------------------------------------------------------
onnx_model_sha256() {
    local name="$1"
    local var="ONNX_MODEL_SHA256_${name}"
    printf '%s\n' "${!var}"
}

onnx_model_bytes() {
    local name="$1"
    local var="ONNX_MODEL_BYTES_${name}"
    printf '%s\n' "${!var}"
}

# Copy a verified model out of the first cache directory that carries it.
onnx_fetch_models() {
    local name target source dir found
    mkdir -p "${MODELS_DIR}" || return 30
    for name in "${ONNX_MODELS[@]}"; do
        target="${MODELS_DIR}/${name}.onnx"
        if [[ -f "${target}" ]]; then
            continue
        fi
        found=""
        for dir in "${ONNX_MODEL_CACHE_DIRS[@]}"; do
            if [[ -f "${dir}/${name}.onnx" ]]; then
                found="${dir}/${name}.onnx"
                break
            fi
        done
        if [[ -z "${found}" ]]; then
            log_message "ERROR: ${name}.onnx is missing from every model cache: ${ONNX_MODEL_CACHE_DIRS[*]}"
            log_message "ERROR: the ORT test kit models have no public download URL; stage both files on the runner (see README '获取、构建与容器启动')"
            return 30
        fi
        source="${found}"
        log_message "copying model ${name}.onnx from ${source}"
        cp -- "${source}" "${target}.part" || return 30
        mv -- "${target}.part" "${target}" || return 30
    done
    onnx_verify_models
}

onnx_verify_models() {
    local name target expected_bytes actual_bytes digest
    for name in "${ONNX_MODELS[@]}"; do
        target="${MODELS_DIR}/${name}.onnx"
        [[ -s "${target}" ]] || {
            log_message "ERROR: model file is missing or empty: ${target}"
            return 30
        }
        digest="$(sha256sum "${target}" | cut -d' ' -f1)" || return 30
        if [[ "${digest}" != "$(onnx_model_sha256 "${name}")" ]]; then
            log_message "ERROR: sha256 mismatch for ${target}: ${digest}"
            return 30
        fi
        expected_bytes="$(onnx_model_bytes "${name}")"
        actual_bytes="$(stat -c '%s' "${target}")"
        if [[ "${actual_bytes}" != "${expected_bytes}" ]]; then
            log_message "ERROR: ${target} is ${actual_bytes} bytes, expected ${expected_bytes}"
            return 30
        fi
        log_message "model verified: ${name}.onnx (${actual_bytes} bytes, sha256 ${digest:0:12})"
    done
}

# ------------------------------------------------------------------------------
# Runtime probes (container side)
# ------------------------------------------------------------------------------
onnx_container_python_version() {
    onnx_container_python -c 'import sys; print("%d.%d.%d" % sys.version_info[:3])'
}

onnx_container_runtime_versions() {
    onnx_container_python -c '
import json
import numpy
import onnxruntime
print(json.dumps({
    "python": "%d.%d.%d" % __import__("sys").version_info[:3],
    "numpy": numpy.__version__,
    "onnxruntime": onnxruntime.__version__,
}))
'
}

onnx_verify_runtime_payload() {
    local python_version runtime_versions ort_version numpy_version
    python_version="$(onnx_container_python_version)" || return 30
    case "${python_version}" in
        "${ONNX_PYTHON_SHORT}".*) ;;
        *) log_message "ERROR: container Python is ${python_version}, expected ${ONNX_PYTHON_SHORT}.x"; return 30 ;;
    esac
    runtime_versions="$(onnx_container_runtime_versions)" || return 30
    ort_version="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["onnxruntime"])' <<<"${runtime_versions}")" || return 30
    numpy_version="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["numpy"])' <<<"${runtime_versions}")" || return 30
    if [[ "${ort_version}" != "${ONNX_ORT_VERSION}" ]]; then
        log_message "ERROR: container onnxruntime is ${ort_version}, expected ${ONNX_ORT_VERSION}"
        return 30
    fi
    if [[ "${numpy_version}" != "${ONNX_NUMPY_VERSION}" ]]; then
        log_message "ERROR: container numpy is ${numpy_version}, expected ${ONNX_NUMPY_VERSION}"
        return 30
    fi
    onnx_verify_models || return $?
    log_message "payload verified: Python ${python_version}, onnxruntime ${ort_version}, numpy ${numpy_version}, 2 models"
}

# The scenario matrix, one "model:batch" token per line.
onnx_scenarios() {
    local model batch
    for model in "${ONNX_MODELS[@]}"; do
        for batch in "${ONNX_BATCH_SIZES[@]}"; do
            printf '%s:%s\n' "${model}" "${batch}"
        done
    done
}

write_actual_version() {
    local version="${1:-${SOFTWARE_VERSION}}"
    printf '%s\n' "${version}" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    log_message "recorded actual software version: $(cat "${PERF_ACTUAL_VERSION_FILE}")"
}

require_host_commands() {
    local missing=() tool
    for tool in docker python3 sha256sum stat curl; do
        command -v "${tool}" >/dev/null 2>&1 || missing+=("${tool}")
    done
    if [[ "${#missing[@]}" -ne 0 ]]; then
        log_message "ERROR: missing host tools: ${missing[*]}"
        return 30
    fi
}

# The private openEuler container runtime (generated block) follows below.
# Do not hand edit it: regenerate with adaptation/scripts/add-container-block.py.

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
ONNXRUNTIME_IMAGE_ARCHIVE_DIR="${ONNXRUNTIME_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
ONNXRUNTIME_CA_ANCHORS_DIR="${ONNXRUNTIME_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
ONNXRUNTIME_CONTAINER_IMAGE="${ONNXRUNTIME_CONTAINER_IMAGE:-}"
ONNXRUNTIME_CONTAINER_NAME="${ONNXRUNTIME_CONTAINER_NAME:-}"
ONNXRUNTIME_CONTAINER_HOME="${ONNXRUNTIME_CONTAINER_HOME:-}"
declare -p ONNXRUNTIME_CONTAINER_EXTRA_ARGS >/dev/null 2>&1 || ONNXRUNTIME_CONTAINER_EXTRA_ARGS=()

onnxruntime_normalize_arch() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

onnxruntime_configure_container() {
    local arch
    arch="$(onnxruntime_normalize_arch "${EXPECTED_ARCH:-$(uname -m)}")"
    [ -n "${ONNXRUNTIME_CONTAINER_NAME}" ] || ONNXRUNTIME_CONTAINER_NAME="boostkit-onnxruntime-${arch}-${PERF_RUN_ID}"
    [ -n "${ONNXRUNTIME_CONTAINER_HOME}" ] || ONNXRUNTIME_CONTAINER_HOME="${PERF_WORK_DIR}/home"
    export ONNXRUNTIME_CONTAINER_NAME ONNXRUNTIME_CONTAINER_HOME
}

onnxruntime_with_proxy() {
    if [ -n "${PERF_PROXY:-}" ]; then
        http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" no_proxy="localhost,127.0.0.1,::1" "$@"
    else
        "$@"
    fi
}

require_onnxruntime_docker() {
    if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
        log_message 'ERROR: an accessible Docker daemon is required for the private container'
        return 30
    fi
}

verify_onnxruntime_container_image_release() {
    local release
    release="$(docker run --rm --network=none "${ONNXRUNTIME_CONTAINER_IMAGE}" cat /etc/os-release 2>/dev/null)" || {
        log_message 'ERROR: cannot read the loaded openEuler image release'
        return 30
    }
    case "${release}" in
        *'24.03'*) ;;
        *) log_message 'ERROR: loaded container image is not openEuler 24.03 LTS SP4'; return 30 ;;
    esac
}

prepare_onnxruntime_container_image() {
    local arch archive_name archive checksum image_url load_output image_architecture
    arch="$(onnxruntime_normalize_arch "${EXPECTED_ARCH}")"
    archive_name="openEuler-docker.${arch}.tar.xz"
    image_url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${arch}/${archive_name}"
    mkdir -p "${ONNXRUNTIME_IMAGE_ARCHIVE_DIR}" "${PERF_WORK_DIR}" || return 30
    archive="${ONNXRUNTIME_IMAGE_ARCHIVE_DIR}/${archive_name}"
    checksum="${archive}.sha256sum"
    if [ ! -s "${archive}" ]; then
        log_message "downloading openEuler container image archive: ${image_url}"
        archive="${PERF_WORK_DIR}/${archive_name}"
        onnxruntime_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${archive}.part" "${image_url}" || return 30
        mv -f "${archive}.part" "${archive}" || return 30
        onnxruntime_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${image_url}.sha256sum" || return 30
    fi
    if [ -s "${checksum}" ]; then
        ( cd "$(dirname "${archive}")" && sha256sum -c "$(basename "${checksum}")" ) >/dev/null || {
            log_message "ERROR: container image checksum mismatch: ${archive}"
            return 30
        }
    else
        log_message "WARNING: no checksum file next to ${archive}; relying on the pinned path only"
    fi
    log_message "loading verified openEuler container image: ${archive}"
    load_output="$(docker load --input "${archive}")" || return 30
    ONNXRUNTIME_CONTAINER_IMAGE="$(printf '%s\n' "${load_output}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
    if [ -z "${ONNXRUNTIME_CONTAINER_IMAGE}" ] || ! docker image inspect "${ONNXRUNTIME_CONTAINER_IMAGE}" >/dev/null 2>&1; then
        log_message "ERROR: docker load did not report an inspectable image: ${load_output}"
        return 30
    fi
    image_architecture="$(docker image inspect --format '{{.Architecture}}' "${ONNXRUNTIME_CONTAINER_IMAGE}")"
    case "${arch}:${image_architecture}" in
        x86_64:amd64|aarch64:arm64) ;;
        *)
            log_message "ERROR: loaded image architecture is ${image_architecture}, expected ${arch}"
            return 30
            ;;
    esac
    verify_onnxruntime_container_image_release || return $?
    export ONNXRUNTIME_CONTAINER_IMAGE
    log_message "openEuler container image is ready: ${ONNXRUNTIME_CONTAINER_IMAGE} (${image_architecture})"
}

sweep_onnxruntime_stale_containers() {
    local name label names
    command -v docker >/dev/null 2>&1 || return 0
    names="$(docker ps -a --filter "name=^boostkit-onnxruntime-" --format '{{.Names}}' 2>/dev/null || true)"
    [ -n "${names}" ] || return 0
    while IFS= read -r name; do
        [ -n "${name}" ] || continue
        [ "${name}" = "${ONNXRUNTIME_CONTAINER_NAME}" ] && continue
        label="$(docker inspect --format '{{index .Config.Labels "boostkit.onnxruntime.run-id"}}' "${name}" 2>/dev/null || true)"
        [ -n "${label}" ] || continue
        [ "${label}" = "${PERF_RUN_ID}" ] && continue
        docker rm --force "${name}" >/dev/null 2>&1 || true
        log_message "removed stale container from an earlier run: ${name}"
    done <<< "${names}"
}

start_onnxruntime_container() {
    local -a cert_mount=()
    local case_dir_mount_suffix=""
    onnxruntime_configure_container
    require_onnxruntime_docker || return $?
    if docker container inspect "${ONNXRUNTIME_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "ERROR: refusing to reuse an existing container: ${ONNXRUNTIME_CONTAINER_NAME}"
        return 40
    fi
    sweep_onnxruntime_stale_containers || true
    prepare_onnxruntime_container_image || return $?
    # The case directory carries the benchmark sources and the timing harness, so
    # it is mounted read-only unless the standalone entry point keeps its results
    # inside the case directory.
    case "${RESULTS_DIR}" in
        "${SCRIPT_DIR}"/*) ;;
        *) case_dir_mount_suffix=",readonly" ;;
    esac
    if [ -n "${PERF_PROXY:-}" ]; then
        [ -d "${ONNXRUNTIME_CA_ANCHORS_DIR}" ] || {
            log_message "ERROR: proxy CA directory is missing: ${ONNXRUNTIME_CA_ANCHORS_DIR}"
            return 30
        }
        cert_mount+=(--mount "type=bind,source=${ONNXRUNTIME_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    mkdir -p "${ONNXRUNTIME_CONTAINER_HOME}" || return 40
    log_message "starting private container ${ONNXRUNTIME_CONTAINER_NAME} (host network, shared work and result directories)"
    docker run --detach --name "${ONNXRUNTIME_CONTAINER_NAME}" \
        --label "boostkit.onnxruntime.run-id=${PERF_RUN_ID}" \
        --network=host \
        --user "$(id -u):$(id -g)" \
        --ulimit nofile=1048576:1048576 \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount "type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR}${case_dir_mount_suffix}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
        "${cert_mount[@]}" "${ONNXRUNTIME_CONTAINER_EXTRA_ARGS[@]}" \
        "${ONNXRUNTIME_CONTAINER_IMAGE}" sleep infinity >/dev/null || return 40
    if [ -n "${PERF_PROXY:-}" ]; then
        docker exec --user 0 "${ONNXRUNTIME_CONTAINER_NAME}" update-ca-trust extract || {
            log_message 'ERROR: failed to update CA trust in the container'
            return 30
        }
    fi
    if docker exec --user 0 "${ONNXRUNTIME_CONTAINER_NAME}" test -f /etc/yum.repos.d/openEuler.repo; then
        log_message 'switching private container repositories to the Huawei openEuler mirror'
        docker exec --user 0 "${ONNXRUNTIME_CONTAINER_NAME}" sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || {
            log_message 'ERROR: failed to switch the container repositories to the Huawei mirror'
            return 30
        }
    fi
    log_message "private container is running: ${ONNXRUNTIME_CONTAINER_NAME}"
}

check_onnxruntime_container() {
    onnxruntime_configure_container
    [ "$(docker inspect --format '{{.State.Running}}' "${ONNXRUNTIME_CONTAINER_NAME}" 2>/dev/null)" = "true" ] || {
        log_message "ERROR: managed container is not running: ${ONNXRUNTIME_CONTAINER_NAME}"
        return 40
    }
}

onnxruntime_docker_exec() {
    local workdir="$1" user="$2"
    shift 2
    onnxruntime_configure_container
    local -a options=()
    local -a proxy=()
    [ -z "${PERF_PROXY:-}" ] || proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}" -e 'no_proxy=localhost,127.0.0.1,::1')
    options+=("${proxy[@]}")
    options+=(-e "HOME=${ONNXRUNTIME_CONTAINER_HOME}" -e "TMPDIR=${TMPDIR:-/tmp}" -e "PERF_RUN_ID=${PERF_RUN_ID}")
    [ -z "${workdir}" ] || options+=(--workdir "${workdir}")
    [ "${user}" != "root" ] || options+=(--user 0)
    docker exec "${options[@]}" "${ONNXRUNTIME_CONTAINER_NAME}" "$@"
}

onnxruntime_container_exec() { onnxruntime_docker_exec '' '' "$@"; }

onnxruntime_container_exec_at() {
    local workdir="$1"
    shift
    onnxruntime_docker_exec "${workdir}" '' "$@"
}

onnxruntime_container_exec_root() { onnxruntime_docker_exec '' root "$@"; }

onnxruntime_container_exec_root_at() {
    local workdir="$1"
    shift
    onnxruntime_docker_exec "${workdir}" root "$@"
}

remove_onnxruntime_container() {
    onnxruntime_configure_container
    command -v docker >/dev/null 2>&1 || return 0
    docker container inspect "${ONNXRUNTIME_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    if [ "$(docker inspect --format '{{index .Config.Labels "boostkit.onnxruntime.run-id"}}' "${ONNXRUNTIME_CONTAINER_NAME}" 2>/dev/null)" != "${PERF_RUN_ID}" ]; then
        log_message "ERROR: refusing to remove a container without this task's run-id label: ${ONNXRUNTIME_CONTAINER_NAME}"
        return 60
    fi
    docker stop --time 30 "${ONNXRUNTIME_CONTAINER_NAME}" >/dev/null || return 60
    docker rm "${ONNXRUNTIME_CONTAINER_NAME}" >/dev/null || return 60
    log_message "removed managed container ${ONNXRUNTIME_CONTAINER_NAME}"
}
# >>> container-runtime:end
