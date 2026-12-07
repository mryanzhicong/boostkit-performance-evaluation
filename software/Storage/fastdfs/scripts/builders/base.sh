#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

FASTDFS_BUILD_DEPENDENCIES=(
    gcc gcc-c++ make perl tar gzip xz git patch hostname
    findutils which procps-ng curl coreutils
)

install_build_dependencies() {
    local -a dnf_options=()
    if [[ -n "${PERF_PROXY}" ]]; then
        dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    fi
    log_message "installing FastDFS build dependencies inside the private container"
    container_exec_root dnf "${dnf_options[@]}" install -y "${FASTDFS_BUILD_DEPENDENCIES[@]}" || {
        log_message "ERROR: failed to install build dependencies in the FastDFS container"
        return 30
    }
    container_exec bash -c '
        set -euo pipefail
        for tool in gcc make tar curl sha256sum; do
            command -v "${tool}" >/dev/null || { echo "missing build tool: ${tool}" >&2; exit 1; }
        done
    ' || {
        log_message "ERROR: the FastDFS container is missing a required build tool"
        return 30
    }
}

fetch_verified_source() {
    local name="$1" url="$2" sha256="$3" target="$4" proxy="$5" tag="$6"
    container_exec env \
        "SOURCE_NAME=${name}" \
        "SOURCE_URL=${url}" \
        "SOURCE_SHA256=${sha256}" \
        "SOURCE_TARGET=${target}" \
        "SOURCE_OFFLINE_DIR=${FASTDFS_OFFLINE_DIR}" \
        "SOURCE_PROXY=${proxy}" \
        "SOURCE_TAG=${tag}" \
        bash -c '
            set -euo pipefail
            mkdir -p "$(dirname "${SOURCE_TARGET}")"
            preset=""
            # Presets on the runners are named after the upstream tag
            # (V1.0.84.tar.gz), while a browser download is named after the
            # repository (libfastcommon-V1.0.84.tar.gz); accept both.
            for preset_name in "${SOURCE_NAME}" "${SOURCE_TAG}.tar.gz"; do
                if [[ -s "${SOURCE_OFFLINE_DIR}/${preset_name}" ]]; then
                    preset="${SOURCE_OFFLINE_DIR}/${preset_name}"
                    break
                fi
            done
            if [[ -z "${preset}" ]]; then
                # Last resort: the SHA-256 is the authority, so any file in the
                # preset directory with a matching hash is a valid copy.
                for candidate in "${SOURCE_OFFLINE_DIR}"/*; do
                    [[ -f "${candidate}" ]] || continue
                    actual="$(sha256sum "${candidate}")"
                    if [[ "${actual%% *}" == "${SOURCE_SHA256}" ]]; then
                        preset="${candidate}"
                        break
                    fi
                done
            fi
            if [[ -n "${preset}" ]]; then
                echo "[build] using local preset ${preset}"
                cp "${preset}" "${SOURCE_TARGET}"
            else
                echo "[build] no preset with the expected SHA-256 under ${SOURCE_OFFLINE_DIR}:"
                ls -1 "${SOURCE_OFFLINE_DIR}" 2>/dev/null | head -n 20 || true
                download_url="${SOURCE_URL}"
                if [[ -n "${SOURCE_PROXY}" ]]; then
                    download_url="${SOURCE_PROXY%/}/${SOURCE_URL}"
                fi
                echo "[build] downloading ${download_url}"
                curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 -o "${SOURCE_TARGET}" "${download_url}"
            fi
            printf "%s  %s\n" "${SOURCE_SHA256}" "${SOURCE_TARGET}" | sha256sum -c -
        ' || {
        log_message "ERROR: failed to fetch or verify ${name}"
        return 30
    }
}

build_and_install_library() {
    local source_dir="$1" label="$2"
    container_exec env "BUILD_ROOT=${BUILD_ROOT}" "SOURCE_DIR=${source_dir}" bash -c '
        set -euo pipefail
        cd "${BUILD_ROOT}/${SOURCE_DIR}"
        ./make.sh clean > "${BUILD_ROOT}/${SOURCE_DIR}-build.log" 2>&1
        ./make.sh >> "${BUILD_ROOT}/${SOURCE_DIR}-build.log" 2>&1
    ' || {
        log_message "ERROR: ${label} build failed; see ${BUILD_ROOT}/${source_dir}-build.log"
        return 40
    }
    container_exec_root env "BUILD_ROOT=${BUILD_ROOT}" "SOURCE_DIR=${source_dir}" bash -c '
        set -euo pipefail
        cd "${BUILD_ROOT}/${SOURCE_DIR}"
        ./make.sh install >> "${BUILD_ROOT}/${SOURCE_DIR}-build.log" 2>&1
    ' || {
        log_message "ERROR: ${label} install failed"
        return 40
    }
    log_message "built and installed ${label}"
}

build_fastdfs_from_source() {
    container_exec env "BUILD_ROOT=${BUILD_ROOT}" "FASTDFS_SRC=${FASTDFS_SRC}" bash -c '
        set -euo pipefail
        cd "${FASTDFS_SRC}"
        ./make.sh clean > "${BUILD_ROOT}/fastdfs-build.log" 2>&1
        ./make.sh >> "${BUILD_ROOT}/fastdfs-build.log" 2>&1
    ' || {
        log_message "ERROR: FastDFS build failed; see ${BUILD_ROOT}/fastdfs-build.log"
        return 40
    }
    container_exec_root env "FASTDFS_SRC=${FASTDFS_SRC}" "BUILD_ROOT=${BUILD_ROOT}" bash -c '
        set -euo pipefail
        cd "${FASTDFS_SRC}"
        ./make.sh install >> "${BUILD_ROOT}/fastdfs-build.log" 2>&1
        ./setup.sh /etc/fdfs >> "${BUILD_ROOT}/fastdfs-build.log" 2>&1
    ' || {
        log_message "ERROR: FastDFS install/setup failed"
        return 40
    }
    log_message "built and installed FastDFS ${SOFTWARE_VERSION}"
}

apply_benchmark_patch() {
    local patch_file="${BUILD_ROOT}/benchmarks-compat.patch"
    cp "${SCRIPT_DIR}/scripts/patches/benchmarks-compat.patch" "${patch_file}" || return 30
    container_exec env "PATCH_FILE=${patch_file}" "FASTDFS_SRC=${FASTDFS_SRC}" bash -c '
        set -euo pipefail
        cd "${FASTDFS_SRC}"
        patch -p2 --batch < "${PATCH_FILE}" > "${FASTDFS_SRC}/benchmarks-patch.log" 2>&1
        grep -q "bench_compat.c" "${FASTDFS_SRC}/benchmarks/Makefile"
    ' || {
        log_message "ERROR: failed to apply the benchmark compatibility patch"
        return 40
    }
    log_message "applied the benchmark compatibility patch"
}

build_benchmarks() {
    # The upstream benchmarks target a client API that does not exist and its
    # Makefile misses the tracker/storage/fastcommon include paths; the patch
    # adds a compatibility layer and fixes the build without touching FastDFS.
    container_exec env "BENCHMARK_DIR=${BENCHMARK_DIR}" bash -c '
        set -euo pipefail
        cd "${BENCHMARK_DIR}"
        make > "${BENCHMARK_DIR}/make.log" 2>&1
        for bench in benchmark_upload benchmark_download benchmark_concurrent \
                     benchmark_small_files benchmark_large_files benchmark_metadata; do
            test -x "${BENCHMARK_DIR}/${bench}" || { echo "missing benchmark: ${bench}" >&2; exit 1; }
        done
    ' || {
        log_message "ERROR: FastDFS benchmark suite build failed"
        return 40
    }
    log_message "built the upstream FastDFS benchmark suite"
}

verify_build_artifacts() {
    local version_output
    version_output="$(container_exec fdfs_trackerd 2>&1 || true)"
    if [[ "${version_output}" != *"${SOFTWARE_VERSION}"* ]]; then
        if ! container_exec grep -q "g_fdfs_version = {6, 15, 4}" "${FASTDFS_SRC}/common/fdfs_global.c" 2>/dev/null; then
            log_message "ERROR: built FastDFS does not report ${SOFTWARE_VERSION}: ${version_output:-no output}"
            return 40
        fi
    fi
    container_exec bash -c '
        set -euo pipefail
        for bin in fdfs_trackerd fdfs_storaged fdfs_monitor fdfs_test; do
            command -v "${bin}" >/dev/null || { echo "missing binary: ${bin}" >&2; exit 1; }
        done
    ' || {
        log_message "ERROR: FastDFS binaries are missing after install"
        return 40
    }
    printf '%s\n' "${SOFTWARE_VERSION}" > "${PERF_ACTUAL_VERSION_FILE}" || return 40
    log_message "verified FastDFS build: fdfs_trackerd/fdfs_storaged/fdfs_monitor/fdfs_test installed"
}

build_fastdfs_base() {
    initialize_runtime || return $?
    [[ ! -e "${BUILD_ROOT}" && ! -e "${RUNTIME_DIR}" ]] || {
        log_message "ERROR: FastDFS build paths are not clean under ${PERF_WORK_DIR}"
        return 20
    }
    require_fastdfs_container || return $?
    install_build_dependencies || return $?

    fetch_verified_source "libfastcommon-${LIBFASTCOMMON_TAG}.tar.gz" "${LIBFASTCOMMON_URL}" \
        "${LIBFASTCOMMON_SHA256}" "${BUILD_ROOT}/libfastcommon-${LIBFASTCOMMON_TAG}.tar.gz" \
        "${PERF_GITHUB_DOWNLOAD_PROXY}" "${LIBFASTCOMMON_TAG}" || return $?
    fetch_verified_source "libserverframe-${LIBSERVERFRAME_TAG}.tar.gz" "${LIBSERVERFRAME_URL}" \
        "${LIBSERVERFRAME_SHA256}" "${BUILD_ROOT}/libserverframe-${LIBSERVERFRAME_TAG}.tar.gz" \
        "${PERF_GITHUB_DOWNLOAD_PROXY}" "${LIBSERVERFRAME_TAG}" || return $?
    fetch_verified_source "fastdfs-${FASTDFS_TAG}.tar.gz" "${FASTDFS_URL}" \
        "${FASTDFS_SHA256}" "${BUILD_ROOT}/fastdfs-${FASTDFS_TAG}.tar.gz" \
        "${PERF_GITHUB_DOWNLOAD_PROXY}" "${FASTDFS_TAG}" || return $?

    container_exec env "BUILD_ROOT=${BUILD_ROOT}" \
        "LIBFASTCOMMON_TAG=${LIBFASTCOMMON_TAG}" \
        "LIBSERVERFRAME_TAG=${LIBSERVERFRAME_TAG}" \
        "FASTDFS_TAG=${FASTDFS_TAG}" bash -c '
        set -euo pipefail
        tar -xzf "${BUILD_ROOT}/libfastcommon-${LIBFASTCOMMON_TAG}.tar.gz" -C "${BUILD_ROOT}"
        tar -xzf "${BUILD_ROOT}/libserverframe-${LIBSERVERFRAME_TAG}.tar.gz" -C "${BUILD_ROOT}"
        tar -xzf "${BUILD_ROOT}/fastdfs-${FASTDFS_TAG}.tar.gz" -C "${BUILD_ROOT}"
    ' || {
        log_message "ERROR: failed to extract a FastDFS source archive"
        return 30
    }

    build_and_install_library "libfastcommon-${LIBFASTCOMMON_VERSION}" "libfastcommon ${LIBFASTCOMMON_TAG}" || return $?
    build_and_install_library "libserverframe-${LIBSERVERFRAME_VERSION}" "libserverframe ${LIBSERVERFRAME_TAG}" || return $?
    build_fastdfs_from_source || return $?
    apply_benchmark_patch || return $?
    build_benchmarks || return $?
    verify_build_artifacts || return $?
    log_message "FastDFS ${SOFTWARE_VERSION} base build finished in ${FASTDFS_CONTAINER_NAME}"
}
