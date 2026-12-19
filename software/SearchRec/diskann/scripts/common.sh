#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

SOFTWARE_VERSION="${SOFTWARE_VERSION:-0.7.0}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
PERF_REPS="${PERF_REPS:-5}"
DISKANN_WARMUPS="${DISKANN_WARMUPS:-1}"
DISKANN_K="${DISKANN_K:-10}"
DISKANN_L_VALUES="${DISKANN_L_VALUES:-10 20 30 40 50 100}"
DISKANN_BUILD_THREADS="${DISKANN_BUILD_THREADS:-16}"
DISKANN_SEARCH_THREADS="${DISKANN_SEARCH_THREADS:-8}"
DISKANN_BEAMWIDTH="${DISKANN_BEAMWIDTH:-4}"
DISKANN_OFFLINE_DIR="${DISKANN_OFFLINE_DIR:-/home/runner/software/diskann}"
DISKANN_DATA_ROOT="${DISKANN_DATA_ROOT:-${DISKANN_OFFLINE_DIR}/data}"
DISKANN_CONTAINER_IMAGE="${DISKANN_CONTAINER_IMAGE:-}"
DISKANN_CONTAINER_NAME="${DISKANN_CONTAINER_NAME:-}"
DISKANN_CONTAINER_HOME="${DISKANN_CONTAINER_HOME:-}"
declare -a DISKANN_CONTAINER_EXTRA_ARGS=()
if [[ -n "${DISKANN_DOCKER_EXTRA_ARGS:-}" ]]; then
    read -r -a DISKANN_CONTAINER_EXTRA_ARGS <<< "${DISKANN_DOCKER_EXTRA_ARGS}"
fi

DISKANN_SOURCE_ARCHIVE="DiskANN-0.7.0.tar.gz"
DISKANN_SOURCE_URL="https://codeload.github.com/microsoft/DiskANN/tar.gz/refs/tags/0.7.0"
DISKANN_SOURCE_SHA256="e3a969542c16bbaa60da4a97ef6ee69da384a83571a28e4d0531fa0ed950c9de"
DISKANN_DATASET_ARCHIVE="sift-128-euclidean.hdf5"
DISKANN_DATASET_URL="https://ann-benchmarks.com/sift-128-euclidean.hdf5"
DISKANN_DATASET_SHA256="dd6f0a6ed6b7ebb8934680f861a33ed01ff33991eaee4fd60914d854a0ca5984"

DISKANN_BASE_PATCH="0002-diskann_0.7.0-optimize-eqv.patch"
DISKANN_BASE_PATCH_SHA256="48cd19dc127e1a09d185445978897cb969f32d1ff0b064603c93114ebe09b022"
DISKANN_OPTIMIZED_PATCH="0001-diskann_0.7.0-optimize-neq.patch"
DISKANN_OPTIMIZED_PATCH_SHA256="e1056c6ad90cf33d0cecf8fb5fa9c6ce9a200de379e7d4cc7bb154f952c759ad"

STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"
STANDALONE_STATUS="${STANDALONE_STATUS:-}"

log_message() { printf '[diskann] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"; }

diskann_arch() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) log_message "ERROR: unsupported architecture: $1" >&2; return 20 ;;
    esac
}

diskann_repo_root() {
    local root
    root="$(git -C "${SCRIPT_DIR}" rev-parse --show-toplevel 2>/dev/null || true)"
    if [[ -n "${root}" ]]; then
        printf '%s\n' "${root}"
    else
        printf '%s\n' "$(cd "${SCRIPT_DIR}/../../.." && pwd)"
    fi
}

diskann_validate_variant() {
    case "${PERF_VARIANT}" in
        base|optimized) ;;
        *) log_message "ERROR: invalid build variant: ${PERF_VARIANT}"; return 10 ;;
    esac
    [[ "${SOFTWARE_VERSION}" == "0.7.0" ]] || {
        log_message "ERROR: only DiskANN 0.7.0 is supported, requested ${SOFTWARE_VERSION}"
        return 10
    }
    [[ "${PERF_REPS}" =~ ^[0-9]+$ && "${PERF_REPS}" -ge 5 ]] || {
        log_message "ERROR: PERF_REPS must be an integer >= 5, got ${PERF_REPS}"
        return 10
    }
    [[ "${DISKANN_WARMUPS}" =~ ^[0-9]+$ && "${DISKANN_WARMUPS}" -ge 1 ]] || {
        log_message "ERROR: DISKANN_WARMUPS must be an integer >= 1, got ${DISKANN_WARMUPS}"
        return 10
    }
}

diskann_container_arg_contains() {
    local wanted="$1" existing
    for existing in "${DISKANN_CONTAINER_EXTRA_ARGS[@]}"; do
        [[ "${existing}" != "${wanted}" ]] || return 0
    done
    return 1
}

diskann_configure_paths() {
    local arch root
    diskann_validate_variant || return $?
    arch="$(diskann_arch "${EXPECTED_ARCH}")" || return $?
    if [[ "${arch}" != "$(diskann_arch "$(uname -m)")" ]]; then
        log_message "ERROR: expected ${arch}, runner is $(uname -m)"
        return 20
    fi
    if [[ -z "${PERF_RUN_ID}" ]]; then
        PERF_RUN_ID="local-diskann-$(date -u '+%Y%m%dT%H%M%SZ')-$$"
        if [[ -z "${PERF_WORK_DIR}" ]]; then
            STANDALONE_OWNS_WORK_DIR=1
        fi
    fi
    [[ "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]] || {
        log_message "ERROR: PERF_RUN_ID contains unsafe characters: ${PERF_RUN_ID}"
        return 10
    }
    root="$(diskann_repo_root)"
    if [[ -z "${PERF_WORK_DIR}" ]]; then
        if [[ "${STANDALONE_OWNS_WORK_DIR}" -eq 1 ]]; then
            PERF_WORK_DIR="${root}/.perf-work/diskann/${SOFTWARE_VERSION}/${arch}/${PERF_RUN_ID}"
        else
            PERF_WORK_DIR="/home/runner/boostkit-perf/diskann/${SOFTWARE_VERSION}/${arch}/${PERF_RUN_ID}"
        fi
    fi
    if [[ -z "${RESULTS_DIR}" ]]; then
        RESULTS_DIR="${root}/.perf-output/SearchRec/diskann/${SOFTWARE_VERSION}/${arch}/${PERF_RUN_ID}"
    fi
    [[ "${PERF_WORK_DIR}" == /* && "${PERF_WORK_DIR}" != *'/../'* ]] || {
        log_message "ERROR: work directory must be an absolute safe path"
        return 10
    }
    [[ "${RESULTS_DIR}" == /* && "${RESULTS_DIR}" != *'/../'* ]] || {
        log_message "ERROR: results directory must be an absolute safe path"
        return 10
    }
    [[ "${PERF_WORK_DIR}" != "${RESULTS_DIR}" ]] || {
        log_message "ERROR: work and result directories must differ"
        return 10
    }
    if [[ -z "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        PERF_ACTUAL_VERSION_FILE="${RESULTS_DIR}/actual-version.txt"
    fi
    TMPDIR="${PERF_WORK_DIR}/tmp"
    XDG_CACHE_HOME="${PERF_WORK_DIR}/cache"
    DISKANN_SOURCE_DIR="${PERF_WORK_DIR}/src"
    DISKANN_BUILD_DIR="${PERF_WORK_DIR}/build"
    DISKANN_DATA_DIR="${PERF_WORK_DIR}/data"
    DISKANN_INDEX_DIR="${PERF_WORK_DIR}/index"
    DISKANN_SOURCE_ARCHIVE_PATH="${PERF_WORK_DIR}/downloads/${DISKANN_SOURCE_ARCHIVE}"
    DISKANN_DATASET_PATH="${DISKANN_DATA_ROOT}/${DISKANN_DATASET_ARCHIVE}"

    # The generated container block mounts the work/results/case directories.
    # The SIFT1M archive may live outside all three (offline runner), so add a
    # read-only mount for its parent through the block's extra-args hook.
    if ! diskann_container_arg_contains "type=bind,source=${DISKANN_DATA_ROOT},target=${DISKANN_DATA_ROOT},readonly"; then
        DISKANN_CONTAINER_EXTRA_ARGS+=(--mount "type=bind,source=${DISKANN_DATA_ROOT},target=${DISKANN_DATA_ROOT},readonly")
    fi
    # DiskANN's aarch64 FAST_DISKANN path uses io_uring. Docker's default
    # seccomp profile denies io_uring_setup (EPERM) even on capable kernels;
    # this benchmark container runs only our own code, so opt out explicitly.
    if ! diskann_container_arg_contains "seccomp=unconfined"; then
        DISKANN_CONTAINER_EXTRA_ARGS+=(--security-opt seccomp=unconfined)
    fi

    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID
    export PERF_WORK_DIR RESULTS_DIR PERF_ACTUAL_VERSION_FILE PERF_REPS DISKANN_WARMUPS
    export DISKANN_K DISKANN_L_VALUES DISKANN_BUILD_THREADS DISKANN_SEARCH_THREADS DISKANN_BEAMWIDTH
    export DISKANN_OFFLINE_DIR DISKANN_DATA_ROOT
    export TMPDIR XDG_CACHE_HOME
}

diskann_initialize_runtime() {
    mkdir -p "${PERF_WORK_DIR}" "${RESULTS_DIR}" "${TMPDIR}" "${XDG_CACHE_HOME}" \
        "${PERF_WORK_DIR}/downloads" "${DISKANN_DATA_ROOT}" || return $?
    log_message "runtime: arch=$(diskann_arch "${EXPECTED_ARCH}") variant=${PERF_VARIANT} run_id=${PERF_RUN_ID}"
    log_message "work directory: ${PERF_WORK_DIR}"
    log_message "results directory: ${RESULTS_DIR}"
}

diskann_sha256() {
    local file="$1"
    [[ -s "${file}" ]] || return 1
    sha256sum "${file}" | awk '{print $1}'
}

diskann_verify_sha256() {
    local file="$1" expected="$2" actual
    actual="$(diskann_sha256 "${file}")" || {
        log_message "ERROR: missing file: ${file}"
        return 30
    }
    [[ "${actual}" == "${expected}" ]] || {
        log_message "ERROR: sha256 mismatch for ${file}: expected ${expected}, got ${actual}"
        return 30
    }
}

# diskann_fetch <source> <destination> <url> <sha256>
diskann_fetch() {
    local source="$1" destination="$2" url="$3" expected="$4"
    mkdir -p "$(dirname "${destination}")"
    if [[ -s "${destination}" ]] && diskann_verify_sha256 "${destination}" "${expected}" 2>/dev/null; then
        log_message "reusing verified $(basename "${destination}")"
        return 0
    fi
    if [[ -s "${source}" ]]; then
        cp -- "${source}" "${destination}.part" || return 30
    else
        log_message "downloading ${url}"
        if [[ -n "${PERF_PROXY:-}" ]]; then
            http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" \
                curl -fSL --retry 3 --connect-timeout 30 -o "${destination}.part" "${url}" || return 30
        else
            curl -fSL --retry 3 --connect-timeout 30 -o "${destination}.part" "${url}" || return 30
        fi
    fi
    diskann_verify_sha256 "${destination}.part" "${expected}" || {
        rm -f -- "${destination}.part"
        return 30
    }
    mv -f -- "${destination}.part" "${destination}" || return 30
    log_message "verified $(basename "${destination}") ($(stat -c '%s' "${destination}") bytes)"
}

diskann_fetch_inputs() {
    diskann_fetch "${DISKANN_OFFLINE_DIR}/${DISKANN_SOURCE_ARCHIVE}" \
        "${DISKANN_SOURCE_ARCHIVE_PATH}" "${DISKANN_SOURCE_URL}" "${DISKANN_SOURCE_SHA256}" || return $?
    diskann_fetch "${DISKANN_OFFLINE_DIR}/${DISKANN_DATASET_ARCHIVE}" \
        "${DISKANN_DATASET_PATH}" "${DISKANN_DATASET_URL}" "${DISKANN_DATASET_SHA256}" || return $?
}

diskann_patch_file() {
    case "${PERF_VARIANT}" in
        base) printf '%s/scripts/patches/%s\n' "${SCRIPT_DIR}" "${DISKANN_BASE_PATCH}" ;;
        optimized) printf '%s/scripts/patches/%s\n' "${SCRIPT_DIR}" "${DISKANN_OPTIMIZED_PATCH}" ;;
        *) return 10 ;;
    esac
}

diskann_patch_sha256() {
    case "${PERF_VARIANT}" in
        base) printf '%s\n' "${DISKANN_BASE_PATCH_SHA256}" ;;
        optimized) printf '%s\n' "${DISKANN_OPTIMIZED_PATCH_SHA256}" ;;
        *) return 10 ;;
    esac
}

diskann_verify_patch() {
    local patch
    patch="$(diskann_patch_file)"
    [[ -s "${patch}" ]] || { log_message "ERROR: missing patch: ${patch}"; return 30; }
    diskann_verify_sha256 "${patch}" "$(diskann_patch_sha256)" || return $?
}

diskann_prepare_openblas() {
    diskann_container_exec_root bash "${SCRIPT_DIR}/scripts/prepare-openblas.sh"
}

diskann_install_dependencies() {
    log_message 'installing DiskANN build dependencies inside the private container'
    diskann_container_exec_root bash "${SCRIPT_DIR}/scripts/install-dependencies.sh" || {
        log_message 'ERROR: dependency installation failed inside the container'
        return 30
    }
}

diskann_unpack_source() {
    rm -rf -- "${DISKANN_SOURCE_DIR}" || return 20
    mkdir -p "${DISKANN_SOURCE_DIR}" || return 30
    diskann_container_exec tar xzf "${DISKANN_SOURCE_ARCHIVE_PATH}" \
        -C "${DISKANN_SOURCE_DIR}" --strip-components=1 || return 30
    diskann_container_exec test -s "${DISKANN_SOURCE_DIR}/CMakeLists.txt" || {
        log_message 'ERROR: DiskANN source archive did not contain CMakeLists.txt'
        return 40
    }
    diskann_container_exec patch -p1 -d "${DISKANN_SOURCE_DIR}" \
        -i "$(diskann_patch_file)" > "${RESULTS_DIR}/patch.log" 2>&1 || {
        log_message "ERROR: failed to apply $(basename "$(diskann_patch_file)")"
        diskann_container_exec tail -n 20 "${RESULTS_DIR}/patch.log" || true
        return 40
    }
    diskann_container_exec test -s "${DISKANN_SOURCE_DIR}/perf_test/test_sift.sh" || {
        log_message 'ERROR: patched source is missing perf_test/test_sift.sh'
        return 40
    }
}

diskann_prepare_dataset() {
    mkdir -p "${DISKANN_DATA_DIR}" || return 30
    log_message 'converting SIFT1M HDF5 into DiskANN fbin/ground-truth files'
    diskann_container_exec python3 "${SCRIPT_DIR}/scripts/results/prepare_sift.py" \
        --input "${DISKANN_DATASET_PATH}" \
        --output-dir "${DISKANN_DATA_DIR}" \
        --expected-points 1000000 --expected-dimension 128 \
        --expected-queries 10000 --expected-neighbors 100 \
        > "${RESULTS_DIR}/dataset-prepare.log" 2>&1 || {
        log_message 'ERROR: SIFT1M preparation failed'
        diskann_container_exec tail -n 40 "${RESULTS_DIR}/dataset-prepare.log" || true
        return 30
    }
    local file
    for file in sift_learn.fbin sift_query.fbin sift_query_learn_gt100; do
        diskann_container_exec test -s "${DISKANN_DATA_DIR}/${file}" || {
            log_message "ERROR: dataset file is missing: ${file}"
            return 40
        }
    done
}

diskann_build_index() {
    mkdir -p "${DISKANN_INDEX_DIR}" || return 30
    log_message 'building the SIFT1M disk index (one build per run)'
    local started finished start_epoch end_epoch
    started="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
    start_epoch="$(date +%s)"
    if ! diskann_container_exec bash -c '
        set -e
        build_dir="$1"; data_dir="$2"; index_dir="$3"; threads="$4"
        cd "${index_dir}"
        "${build_dir}/apps/build_disk_index" \
            --data_type float --dist_fn l2 \
            --data_path "${data_dir}/sift_learn.fbin" \
            --index_path_prefix "${index_dir}/sift_R64_L100" \
            -R 64 -L 100 -M 1 -T "${threads}" --QD 64 \
            --search_DRAM_budget 0.5
    ' _ "${DISKANN_BUILD_DIR}" "${DISKANN_DATA_DIR}" "${DISKANN_INDEX_DIR}" "${DISKANN_BUILD_THREADS}" \
        > "${RESULTS_DIR}/index-build.log" 2>&1; then
        log_message 'ERROR: disk index build failed'
        diskann_container_exec tail -n 80 "${RESULTS_DIR}/index-build.log" || true
        return 50
    fi
    finished="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
    end_epoch="$(date +%s)"
    printf '%s\n' "${started}" > "${DISKANN_INDEX_DIR}/build-started-at.txt"
    printf '%s\n' "${finished}" > "${DISKANN_INDEX_DIR}/build-finished-at.txt"
    printf '%s\n' "$((end_epoch - start_epoch))" > "${DISKANN_INDEX_DIR}/build-seconds.txt"
    diskann_container_exec test -s "${DISKANN_INDEX_DIR}/sift_R64_L100_disk.index" || {
        log_message 'ERROR: disk index file is missing after build'
        return 50
    }
    log_message 'disk index build completed'
}

diskann_detect_version() {
    diskann_container_exec test -s "${DISKANN_SOURCE_DIR}/CMakeLists.txt" || return 40
    printf '%s\n' "0.7.0" > "${PERF_ACTUAL_VERSION_FILE}"
    log_message 'disk source is the pinned DiskANN 0.7.0 archive'
}

diskann_smoke_test() {
    local log="${RESULTS_DIR}/smoke.log"
    log_message 'running the full-query smoke search before the measured repetitions'
    if ! diskann_container_exec bash -c '
        set -e
        build_dir="$1"; data_dir="$2"; index_dir="$3"; log="$4"
        mkdir -p "${index_dir}/smoke-result"
        "${build_dir}/apps/search_disk_index" \
            --data_type float --dist_fn l2 \
            --index_path_prefix "${index_dir}/sift_R64_L100" \
            --query_file "${data_dir}/sift_query.fbin" \
            --gt_file "${data_dir}/sift_query_learn_gt100" \
            -K 10 -L 10 20 30 40 50 100 \
            --result_path "${index_dir}/smoke-result/" \
            -T 8 -W 4 > "${log}" 2>&1
    ' _ "${DISKANN_BUILD_DIR}" "${DISKANN_DATA_DIR}" "${DISKANN_INDEX_DIR}" "${log}"; then
        log_message 'ERROR: smoke search failed'
        diskann_container_exec tail -n 40 "${log}" || true
        return 50
    fi
}

diskann_write_build_variant() {
    local variant="$1" patch_name="$2" patch_sha="$3"
    local output="${RESULTS_DIR}/build_variant.json" compiler image fast_flag=ON
    compiler="$(diskann_container_exec g++ -dumpfullversion -dumpversion | head -n 1)"
    image="${DISKANN_CONTAINER_IMAGE:-unknown}"
    if [[ "$(diskann_arch "${EXPECTED_ARCH}")" == "x86_64" ]]; then
        fast_flag=OFF
    fi
    python3 "${SCRIPT_DIR}/scripts/results/write_build_variant.py" \
        --output "${output}" \
        --variant "${variant}" \
        --architecture "$(diskann_arch "${EXPECTED_ARCH}")" \
        --version "${SOFTWARE_VERSION}" \
        --run-id "${PERF_RUN_ID}" \
        --image "${image}" \
        --compiler "${compiler}" \
        --patch-name "${patch_name}" \
        --patch-sha "${patch_sha}" \
        --fast-diskann "${fast_flag}" \
        --build-dir "${DISKANN_BUILD_DIR}" \
        --data-dir "${DISKANN_DATA_DIR}" \
        --index-dir "${DISKANN_INDEX_DIR}" \
        --build-threads "${DISKANN_BUILD_THREADS}" \
        --search-threads "${DISKANN_SEARCH_THREADS}" \
        --beamwidth "${DISKANN_BEAMWIDTH}" \
        --k "${DISKANN_K}" \
        --l-values "${DISKANN_L_VALUES}" \
        --reps "${PERF_REPS}" \
        --warmups "${DISKANN_WARMUPS}" \
        --source-sha "${DISKANN_SOURCE_SHA256}" \
        --dataset-sha "${DISKANN_DATASET_SHA256}" || return 40
    [[ -s "${output}" ]] || { log_message 'ERROR: failed to write build_variant.json'; return 40; }
    log_message "wrote ${output}"
}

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
DISKANN_IMAGE_ARCHIVE_DIR="${DISKANN_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
DISKANN_CA_ANCHORS_DIR="${DISKANN_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
DISKANN_CONTAINER_IMAGE="${DISKANN_CONTAINER_IMAGE:-}"
DISKANN_CONTAINER_NAME="${DISKANN_CONTAINER_NAME:-}"
DISKANN_CONTAINER_HOME="${DISKANN_CONTAINER_HOME:-}"
declare -p DISKANN_CONTAINER_EXTRA_ARGS >/dev/null 2>&1 || DISKANN_CONTAINER_EXTRA_ARGS=()

diskann_normalize_arch() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

diskann_configure_container() {
    local arch
    arch="$(diskann_normalize_arch "${EXPECTED_ARCH:-$(uname -m)}")"
    [ -n "${DISKANN_CONTAINER_NAME}" ] || DISKANN_CONTAINER_NAME="boostkit-diskann-${arch}-${PERF_RUN_ID}"
    [ -n "${DISKANN_CONTAINER_HOME}" ] || DISKANN_CONTAINER_HOME="${PERF_WORK_DIR}/home"
    export DISKANN_CONTAINER_NAME DISKANN_CONTAINER_HOME
}

diskann_with_proxy() {
    if [ -n "${PERF_PROXY:-}" ]; then
        http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" no_proxy="localhost,127.0.0.1,::1" "$@"
    else
        "$@"
    fi
}

require_diskann_docker() {
    if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
        log_message 'ERROR: an accessible Docker daemon is required for the private container'
        return 30
    fi
}

verify_diskann_container_image_release() {
    local release
    release="$(docker run --rm --network=none "${DISKANN_CONTAINER_IMAGE}" cat /etc/os-release 2>/dev/null)" || {
        log_message 'ERROR: cannot read the loaded openEuler image release'
        return 30
    }
    case "${release}" in
        *'24.03'*) ;;
        *) log_message 'ERROR: loaded container image is not openEuler 24.03 LTS SP4'; return 30 ;;
    esac
}

prepare_diskann_container_image() {
    local arch archive_name archive checksum image_url load_output image_architecture
    arch="$(diskann_normalize_arch "${EXPECTED_ARCH}")"
    archive_name="openEuler-docker.${arch}.tar.xz"
    image_url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${arch}/${archive_name}"
    mkdir -p "${DISKANN_IMAGE_ARCHIVE_DIR}" "${PERF_WORK_DIR}" || return 30
    archive="${DISKANN_IMAGE_ARCHIVE_DIR}/${archive_name}"
    checksum="${archive}.sha256sum"
    if [ ! -s "${archive}" ]; then
        log_message "downloading openEuler container image archive: ${image_url}"
        archive="${PERF_WORK_DIR}/${archive_name}"
        diskann_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${archive}.part" "${image_url}" || return 30
        mv -f "${archive}.part" "${archive}" || return 30
        diskann_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${image_url}.sha256sum" || return 30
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
    DISKANN_CONTAINER_IMAGE="$(printf '%s\n' "${load_output}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
    if [ -z "${DISKANN_CONTAINER_IMAGE}" ] || ! docker image inspect "${DISKANN_CONTAINER_IMAGE}" >/dev/null 2>&1; then
        log_message "ERROR: docker load did not report an inspectable image: ${load_output}"
        return 30
    fi
    image_architecture="$(docker image inspect --format '{{.Architecture}}' "${DISKANN_CONTAINER_IMAGE}")"
    case "${arch}:${image_architecture}" in
        x86_64:amd64|aarch64:arm64) ;;
        *)
            log_message "ERROR: loaded image architecture is ${image_architecture}, expected ${arch}"
            return 30
            ;;
    esac
    verify_diskann_container_image_release || return $?
    export DISKANN_CONTAINER_IMAGE
    log_message "openEuler container image is ready: ${DISKANN_CONTAINER_IMAGE} (${image_architecture})"
}

sweep_diskann_stale_containers() {
    local name label names
    command -v docker >/dev/null 2>&1 || return 0
    names="$(docker ps -a --filter "name=^boostkit-diskann-" --format '{{.Names}}' 2>/dev/null || true)"
    [ -n "${names}" ] || return 0
    while IFS= read -r name; do
        [ -n "${name}" ] || continue
        [ "${name}" = "${DISKANN_CONTAINER_NAME}" ] && continue
        label="$(docker inspect --format '{{index .Config.Labels "boostkit.diskann.run-id"}}' "${name}" 2>/dev/null || true)"
        [ -n "${label}" ] || continue
        [ "${label}" = "${PERF_RUN_ID}" ] && continue
        docker rm --force "${name}" >/dev/null 2>&1 || true
        log_message "removed stale container from an earlier run: ${name}"
    done <<< "${names}"
}

start_diskann_container() {
    local -a cert_mount=()
    local case_dir_mount_suffix=""
    diskann_configure_container
    require_diskann_docker || return $?
    if docker container inspect "${DISKANN_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "ERROR: refusing to reuse an existing container: ${DISKANN_CONTAINER_NAME}"
        return 40
    fi
    sweep_diskann_stale_containers || true
    prepare_diskann_container_image || return $?
    # The case directory carries the benchmark sources and the timing harness, so
    # it is mounted read-only unless the standalone entry point keeps its results
    # inside the case directory.
    case "${RESULTS_DIR}" in
        "${SCRIPT_DIR}"/*) ;;
        *) case_dir_mount_suffix=",readonly" ;;
    esac
    if [ -n "${PERF_PROXY:-}" ]; then
        [ -d "${DISKANN_CA_ANCHORS_DIR}" ] || {
            log_message "ERROR: proxy CA directory is missing: ${DISKANN_CA_ANCHORS_DIR}"
            return 30
        }
        cert_mount+=(--mount "type=bind,source=${DISKANN_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    mkdir -p "${DISKANN_CONTAINER_HOME}" || return 40
    log_message "starting private container ${DISKANN_CONTAINER_NAME} (host network, shared work and result directories)"
    docker run --detach --name "${DISKANN_CONTAINER_NAME}" \
        --label "boostkit.diskann.run-id=${PERF_RUN_ID}" \
        --network=host \
        --user "$(id -u):$(id -g)" \
        --ulimit nofile=1048576:1048576 \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount "type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR}${case_dir_mount_suffix}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
        "${cert_mount[@]}" "${DISKANN_CONTAINER_EXTRA_ARGS[@]}" \
        "${DISKANN_CONTAINER_IMAGE}" sleep infinity >/dev/null || return 40
    if [ -n "${PERF_PROXY:-}" ]; then
        docker exec --user 0 "${DISKANN_CONTAINER_NAME}" update-ca-trust extract || {
            log_message 'ERROR: failed to update CA trust in the container'
            return 30
        }
    fi
    if docker exec --user 0 "${DISKANN_CONTAINER_NAME}" test -f /etc/yum.repos.d/openEuler.repo; then
        log_message 'switching private container repositories to the Huawei openEuler mirror'
        docker exec --user 0 "${DISKANN_CONTAINER_NAME}" sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || {
            log_message 'ERROR: failed to switch the container repositories to the Huawei mirror'
            return 30
        }
    fi
    log_message "private container is running: ${DISKANN_CONTAINER_NAME}"
}

check_diskann_container() {
    diskann_configure_container
    [ "$(docker inspect --format '{{.State.Running}}' "${DISKANN_CONTAINER_NAME}" 2>/dev/null)" = "true" ] || {
        log_message "ERROR: managed container is not running: ${DISKANN_CONTAINER_NAME}"
        return 40
    }
}

diskann_docker_exec() {
    local workdir="$1" user="$2"
    shift 2
    diskann_configure_container
    local -a options=()
    local -a proxy=()
    [ -z "${PERF_PROXY:-}" ] || proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}" -e 'no_proxy=localhost,127.0.0.1,::1')
    options+=("${proxy[@]}")
    options+=(-e "HOME=${DISKANN_CONTAINER_HOME}" -e "TMPDIR=${TMPDIR:-/tmp}" -e "PERF_RUN_ID=${PERF_RUN_ID}")
    [ -z "${workdir}" ] || options+=(--workdir "${workdir}")
    [ "${user}" != "root" ] || options+=(--user 0)
    docker exec "${options[@]}" "${DISKANN_CONTAINER_NAME}" "$@"
}

diskann_container_exec() { diskann_docker_exec '' '' "$@"; }

diskann_container_exec_at() {
    local workdir="$1"
    shift
    diskann_docker_exec "${workdir}" '' "$@"
}

diskann_container_exec_root() { diskann_docker_exec '' root "$@"; }

diskann_container_exec_root_at() {
    local workdir="$1"
    shift
    diskann_docker_exec "${workdir}" root "$@"
}

remove_diskann_container() {
    diskann_configure_container
    command -v docker >/dev/null 2>&1 || return 0
    docker container inspect "${DISKANN_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    if [ "$(docker inspect --format '{{index .Config.Labels "boostkit.diskann.run-id"}}' "${DISKANN_CONTAINER_NAME}" 2>/dev/null)" != "${PERF_RUN_ID}" ]; then
        log_message "ERROR: refusing to remove a container without this task's run-id label: ${DISKANN_CONTAINER_NAME}"
        return 60
    fi
    docker stop --time 30 "${DISKANN_CONTAINER_NAME}" >/dev/null || return 60
    docker rm "${DISKANN_CONTAINER_NAME}" >/dev/null || return 60
    log_message "removed managed container ${DISKANN_CONTAINER_NAME}"
}
# >>> container-runtime:end
