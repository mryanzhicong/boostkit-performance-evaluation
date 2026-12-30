#!/usr/bin/env bash
# Shared build orchestration for the two pinned DiskANN build variants.
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

diskann_prepare_x86_compat() {
    # Upstream's x86_platform CMake path is Intel-MKL oriented; expose the
    # OpenBLAS compatibility tree and drop a stale install target that upstream
    # references but does not create in FAST_DISKANN=OFF mode.
    diskann_container_exec python3 "${SCRIPT_DIR}/scripts/fix-x86-cmake.py" \
        "${DISKANN_SOURCE_DIR}" || return 30
}

diskann_compile() {
    local fast_flag=ON
    local -a extra_cmake=()
    if [[ "$(diskann_arch "${EXPECTED_ARCH}")" == "x86_64" ]]; then
        # The Kunpeng patch is ARM-only.  The x86_64 job is a functional
        # six-stage smoke test of this case, not performance evidence, so it
        # deliberately builds upstream's x86 path with FAST_DISKANN=OFF.
        fast_flag=OFF
        extra_cmake=(
            -DOMP_PATH=/opt/OpenBLAS/lib
            -DMKL_PATH=/opt/OpenBLAS/lib
            -DMKL_INCLUDE_PATH=/opt/OpenBLAS/include
        )
        diskann_prepare_x86_compat || return $?
    fi
    log_message "configuring DiskANN (FAST_DISKANN=${fast_flag}) in ${DISKANN_BUILD_DIR}"
    mkdir -p "${DISKANN_BUILD_DIR}"
    diskann_container_exec cmake -S "${DISKANN_SOURCE_DIR}" -B "${DISKANN_BUILD_DIR}" \
        -DCMAKE_BUILD_TYPE=Release -DFAST_DISKANN="${fast_flag}" "${extra_cmake[@]}" \
        > "${RESULTS_DIR}/cmake-configure.log" 2>&1 || {
        log_message 'ERROR: cmake configure failed'
        diskann_container_exec tail -n 60 "${RESULTS_DIR}/cmake-configure.log" || true
        return 30
    }
    log_message 'building DiskANN binaries'
    diskann_container_exec bash -c 'cmake --build "$1" -j "$(nproc)"' _ "${DISKANN_BUILD_DIR}" \
        > "${RESULTS_DIR}/cmake-build.log" 2>&1 || {
        log_message 'ERROR: cmake build failed'
        diskann_container_exec tail -n 80 "${RESULTS_DIR}/cmake-build.log" || true
        return 30
    }
    local target
    for target in build_disk_index search_disk_index; do
        diskann_container_exec test -x "${DISKANN_BUILD_DIR}/apps/${target}" || {
            log_message "ERROR: expected executable is missing: ${DISKANN_BUILD_DIR}/apps/${target}"
            return 40
        }
    done
    diskann_container_exec test -x "${DISKANN_BUILD_DIR}/apps/utils/compute_groundtruth" || {
        log_message 'ERROR: compute_groundtruth binary is missing'
        return 40
    }
}

diskann_build_variant() {
    # Run in a subshell so the EXIT trap also fires when a helper returns early
    # with an error; without it a failed build leaked its private container.
    ( _diskann_build_variant "$@" )
}

_diskann_build_variant() {
    local variant="$1" patch_name="$2" patch_sha="$3"
    diskann_configure_paths || return $?
    diskann_initialize_runtime || return $?
    log_message "building DiskANN ${SOFTWARE_VERSION} variant=${variant} patch=${patch_name}"
    diskann_fetch_inputs || return $?
    diskann_verify_patch || return $?
    start_diskann_container || return $?
    trap 'remove_diskann_container || true' EXIT
    diskann_install_dependencies || return $?
    diskann_prepare_openblas || return $?
    diskann_unpack_source || return $?
    diskann_compile || return $?
    diskann_prepare_dataset || return $?
    diskann_build_index || return $?
    diskann_smoke_test || return $?
    diskann_detect_version || return $?
    diskann_write_build_variant "${variant}" "${patch_name}" "${patch_sha}" || return $?
    trap - EXIT
    log_message "build finished; container ${DISKANN_CONTAINER_NAME} retained for start/test"
}
