#!/usr/bin/env bash
# Optimized OpenCV 4.10.0 build: the stock 4.10.0 source archive plus the three
# BoostKit Kunpeng patches, built entirely inside the private openEuler
# container.  The measured workload (cv2.norm L1 on a gray8 frame) is unchanged;
# the patched cv::norm is forced back to one thread with KCV_NORM_T=1 so the
# single-threaded measurement contract still holds.
#
# The patches use unguarded NEON intrinsics, so the tuning can only be enabled
# on aarch64.  Any other architecture builds the *upstream stock* OpenCV through
# the base path and records in build_variant.json that the tuning did not take
# effect, so the optimized pipeline still compiles and runs on x86_64.

opencv_verify_optimized_patches() {
    local i path bytes actual
    for i in "${!OPENCV_OPT_PATCH_FILES[@]}"; do
        path="${OPENCV_OPT_PATCH_DIR}/${OPENCV_OPT_PATCH_FILES[$i]}"
        if [[ ! -f "${path}" ]]; then
            log_message "ERROR: vendored patch is missing: ${path}"
            return 30
        fi
        bytes="$(wc -c < "${path}")"
        bytes="${bytes//[[:space:]]/}"
        if [[ "${bytes}" != "${OPENCV_OPT_PATCH_BYTES[$i]}" ]]; then
            log_message "ERROR: patch size mismatch: ${path} (${bytes} bytes)"
            return 30
        fi
        actual="$(sha256sum "${path}" 2>/dev/null | awk '{print $1}' || shasum -a 256 "${path}" | awk '{print $1}')"
        if [[ "${actual}" != "${OPENCV_OPT_PATCH_SHA256[$i]}" ]]; then
            log_message "ERROR: patch checksum mismatch: ${path} (${actual})"
            return 30
        fi
    done
    log_message "verified ${#OPENCV_OPT_PATCH_FILES[@]} Kunpeng patches (${OPENCV_OPT_SOURCE_COMMIT:0:12})"
}

opencv_write_optimized_variant() {
    local gcc_version cmake_version i last
    gcc_version="$(opencv_container_exec bash -c 'gcc --version | head -n 1' 2>/dev/null || true)"
    cmake_version="$(opencv_container_exec bash -c 'cmake --version | head -n 1' 2>/dev/null || true)"
    last=$((${#OPENCV_OPT_PATCH_FILES[@]} - 1))
    {
        printf '{\n'
        printf '  "variant": "optimized",\n'
        printf '  "parameters": {"variant": "optimized", "source_mode": "patched", "norm_threads": %s},\n' \
            "${OPENCV_OPT_NORM_THREADS}"
        printf '  "software": "%s",\n' "${SOFTWARE_NAME}"
        printf '  "version": "%s",\n' "${SOFTWARE_VERSION}"
        printf '  "architecture": "%s",\n' "$(normalize_architecture "${EXPECTED_ARCH}")"
        printf '  "archive_sha256": "%s",\n' "${OPENCV_ARCHIVE_SHA256}"
        printf '  "container_image": "%s",\n' "${OPENCV_CONTAINER_IMAGE:-unknown}"
        printf '  "source": {"repository": "%s", "commit": "%s", "archive_sha256": "%s"},\n' \
            "${OPENCV_OPT_SOURCE_REPO}" "${OPENCV_OPT_SOURCE_COMMIT}" "${OPENCV_ARCHIVE_SHA256}"
        printf '  "build": {"cmake_version": "%s", "compiler": "%s", "openmp": true, "norm_threads": %s},\n' \
            "${cmake_version//\"/}" "${gcc_version//\"/}" "${OPENCV_OPT_NORM_THREADS}"
        printf '  "patches": [\n'
        for i in "${!OPENCV_OPT_PATCH_FILES[@]}"; do
            printf '    {"name": "%s", "sha256": "%s", "bytes": %s}%s\n' \
                "${OPENCV_OPT_PATCH_FILES[$i]}" "${OPENCV_OPT_PATCH_SHA256[$i]}" \
                "${OPENCV_OPT_PATCH_BYTES[$i]}" "$([[ "${i}" -lt "${last}" ]] && printf ',' || true)"
        done
        printf '  ]\n'
        printf '}\n'
    } > "${RESULTS_DIR}/build_variant.json" || return 30
    log_message "recorded optimized build provenance: ${RESULTS_DIR}/build_variant.json"
}

opencv_optimized_is_aarch64() {
    [[ "$(normalize_architecture "${EXPECTED_ARCH:-$(uname -m)}")" == "aarch64" ]]
}

# The three Kunpeng patches use unguarded NEON intrinsics, so they cannot be
# compiled on x86_64.  Instead of failing the optimized pipeline there, build
# the upstream stock OpenCV 4.10.0 through the base path and state in
# build_variant.json that no tuning took effect; such a run must never be read
# as a tuning gain.
opencv_optimized_stock_fallback() {
    log_message "NOTICE: the Kunpeng OpenCV patches use NEON intrinsics and are aarch64-only; building the upstream stock OpenCV ${SOFTWARE_VERSION} for $(normalize_architecture "${EXPECTED_ARCH:-$(uname -m)}")"
    build_opencv_base || return $?
    opencv_optimized_write_stock_variant || return $?
}

opencv_optimized_write_stock_variant() {
    export SOFTWARE_NAME SOFTWARE_VERSION EXPECTED_ARCH PERF_RUN_ID
    export OPENCV_ARCHIVE_SHA256 OPENCV_CONTAINER_IMAGE
    python3 - "${RESULTS_DIR}/build_variant.json" <<'PY' || return 40
import json
import os
import sys

payload = {
    "variant": "optimized",
    "software": os.environ["SOFTWARE_NAME"],
    "version": os.environ["SOFTWARE_VERSION"],
    "architecture": os.environ["EXPECTED_ARCH"],
    "run_id": os.environ["PERF_RUN_ID"],
    "archive_sha256": os.environ.get("OPENCV_ARCHIVE_SHA256", ""),
    "container_image": os.environ.get("OPENCV_CONTAINER_IMAGE") or "unknown",
    "parameters": {
        "variant": "optimized",
        "source_mode": "upstream-stock",
        "tuned_paths_effective": False,
    },
    "source": {"mode": "upstream-stock", "patch_applied": False},
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": "the three Kunpeng OpenCV patches use NEON intrinsics and are aarch64-only; x86_64 builds the upstream stock source",
    },
}
with open(sys.argv[1], "w", encoding="utf-8") as handle:
    json.dump(payload, handle, ensure_ascii=True, indent=2, sort_keys=True)
PY
    [[ -s "${RESULTS_DIR}/build_variant.json" ]] || {
        log_message "ERROR: failed to write build_variant.json"
        return 40
    }
    log_message "OpenCV ${SOFTWARE_VERSION} upstream stock benchmark is ready (tuning not in effect on ${EXPECTED_ARCH})"
}

build_opencv_optimized() {
    initialize_runtime || return $?
    if ! opencv_optimized_is_aarch64; then
        opencv_optimized_stock_fallback || return $?
        return 0
    fi
    check_architecture || return $?
    opencv_resolve_media || return $?
    opencv_require_host_tools || return $?
    opencv_verify_optimized_patches || return $?

    log_message "fetching the pinned OpenCV ${SOFTWARE_VERSION} archive"
    opencv_fetch_archive || return $?

    opencv_media_mount_args
    start_opencv_container || return $?

    log_message "installing build dependencies inside the container"
    opencv_container_exec_root dnf -y --setopt=install_weak_deps=False \
        --setopt=tsflags=noscripts install "${OPENCV_CONTAINER_DEPS[@]}" patch binutils || return 30

    # A private tree: never reuse an object file or install prefix produced by
    # the base build, even if PERF_WORK_DIR is shared between stages.
    if [[ "${OPENCV_SRC_DIR}" != *-optimized ]]; then
        log_message "ERROR: refusing to clean a source directory without the -optimized suffix: ${OPENCV_SRC_DIR}"
        return 30
    fi
    log_message "preparing a fresh patched source tree: ${OPENCV_SRC_DIR}"
    opencv_container_exec rm -rf -- "${OPENCV_SRC_DIR}" || return 40
    opencv_container_exec mkdir -p "${OPENCV_SRC_DIR}" || return 40
    opencv_container_exec tar -xzf "${PERF_WORK_DIR}/downloads/${OPENCV_ARCHIVE_NAME}" \
        --strip-components=1 -C "${OPENCV_SRC_DIR}" || return 40

    local i patch_path
    for i in "${!OPENCV_OPT_PATCH_FILES[@]}"; do
        patch_path="${OPENCV_OPT_PATCH_DIR}/${OPENCV_OPT_PATCH_FILES[$i]}"
        log_message "applying $(basename "${patch_path}")"
        opencv_container_exec_at "${OPENCV_SRC_DIR}" \
            patch -p1 --batch --forward --input "${patch_path}" || {
            log_message "ERROR: failed to apply ${OPENCV_OPT_PATCH_FILES[$i]}"
            return 30
        }
    done
    opencv_container_exec bash -c "test -z \"\$(find '${OPENCV_SRC_DIR}' \\( -name '*.rej' -o -name '*.orig' \\) -print -quit)\"" || {
        log_message "ERROR: rejected or backup files remain after patching"
        return 30
    }
    opencv_container_exec grep -q 'kcv_norm_L1' "${OPENCV_SRC_DIR}/modules/core/src/norm.cpp" || {
        log_message "ERROR: the patched cv::norm entry point is missing"
        return 30
    }
    opencv_container_exec grep -q 'KCV_NORM_T' "${OPENCV_SRC_DIR}/modules/core/src/norm.cpp" || {
        log_message "ERROR: the KCV_NORM_T knob is missing"
        return 30
    }

    local python_layout
    python_layout="$(opencv_container_exec python3 -B -c "
import os, sysconfig, sys
from pathlib import Path
import numpy
include = Path(os.environ.get('PYTHON3_INCLUDE_DIR', sysconfig.get_path('include')))
if not (include / 'Python.h').is_file():
    sys.exit('ERROR: matching Python development headers are required.')
lib = Path(sysconfig.get_config_var('LIBDIR')) / sysconfig.get_config_var('LDLIBRARY')
if not lib.exists():
    lib = Path(str(lib) + '.1.0')
if not lib.exists():
    sys.exit('ERROR: matching Python shared library is required.')
print(Path(sys.executable).resolve())
print(include)
print(numpy.get_include())
print(lib)
print(numpy.__version__)
")" || return 40
    local python_executable python_include numpy_include python_library numpy_version
    {
        read -r python_executable
        read -r python_include
        read -r numpy_include
        read -r python_library
        read -r numpy_version
    } <<< "${python_layout}"
    log_message "container python3: ${python_executable} (numpy ${numpy_version})"

    log_message "configuring OpenCV (core, imgproc, python3; WITH_OPENMP=ON for the patch)"
    opencv_container_exec bash -c "set -o pipefail; cmake -S '${OPENCV_SRC_DIR}' -B '${OPENCV_BUILD_DIR}' \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX='${OPENCV_INSTALL_DIR}' \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DCMAKE_C_FLAGS='-O3 -ffp-contract=off -march=armv8-a' \
        -DCMAKE_CXX_FLAGS='-O3 -ffp-contract=off -march=armv8-a' \
        -DBUILD_SHARED_LIBS=ON \
        -DBUILD_LIST=core,imgproc,python3 \
        -DBUILD_opencv_python3=ON -DBUILD_opencv_python2=OFF \
        -DPYTHON3_EXECUTABLE='${python_executable}' \
        -DPYTHON3_INCLUDE_DIR='${python_include}' \
        -DPYTHON3_INCLUDE_PATH='${python_include}' \
        -DPYTHON3_NUMPY_INCLUDE_DIRS='${numpy_include}' \
        -DPYTHON3_LIBRARY='${python_library}' \
        -DPYTHON3_PACKAGES_PATH='${OPENCV_PYTHON_DIR}' \
        -DOPENCV_PYTHON3_INSTALL_PATH='${OPENCV_PYTHON_DIR}' \
        -DOPENCV_SKIP_PYTHON_LOADER=ON \
        -DWITH_IPP=OFF -DWITH_OPENCL=OFF -DWITH_OPENVX=OFF -DWITH_LAPACK=OFF -DWITH_EIGEN=OFF \
        -DWITH_HALIDE=OFF -DWITH_CAROTENE=OFF -DWITH_TBB=OFF -DWITH_PTHREADS_PF=OFF -DWITH_OPENMP=ON \
        -DWITH_ITT=OFF -DWITH_VA=OFF -DWITH_VA_INTEL=OFF \
        -DBUILD_TESTS=OFF -DBUILD_PERF_TESTS=OFF -DBUILD_EXAMPLES=OFF -DBUILD_DOCS=OFF \
        -DBUILD_JAVA=OFF -DCMAKE_POLICY_VERSION_MINIMUM=3.5 2>&1 | tee '${OPENCV_BUILD_LOG_DIR}/configure.log'" || return 40
    opencv_container_exec grep -q 'opencv_python3' "${OPENCV_BUILD_DIR}/CMakeCache.txt" || {
        log_message "ERROR: the python3 bindings were not configured"
        return 40
    }

    log_message "building OpenCV with ${OPENCV_BUILD_JOBS} jobs (log: ${OPENCV_BUILD_LOG_DIR}/build.log)"
    opencv_container_exec bash -c "set -o pipefail; cmake --build '${OPENCV_BUILD_DIR}' \
        --parallel '${OPENCV_BUILD_JOBS}' 2>&1 | tee '${OPENCV_BUILD_LOG_DIR}/build.log'" || return 40
    opencv_container_exec cmake --install "${OPENCV_BUILD_DIR}" || return 40

    opencv_verify_runtime_payload || return $?
    opencv_verify_optimized_activation || return $?
    write_actual_version || return $?
    opencv_write_optimized_variant || return $?
    log_message "optimized OpenCV ${SOFTWARE_VERSION} build completed"
}
