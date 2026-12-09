#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# Validate the pinned offline assets and build the private Milvus container
# image from the openEuler 22.03 LTS SP4 base archive.
build_milvus_base() {
    initialize_runtime || return $?
    prepare_base_image || return $?
    verify_milvus_assets || return $?
    build_milvus_image || return $?
    prepare_benchmark_venv || return $?
    printf '%s\n' "${SOFTWARE_VERSION}" > "${PERF_ACTUAL_VERSION_FILE}"
    log "Milvus ${SOFTWARE_VERSION} runtime is ready (indexes ${MILVUS_INDEX_TYPES})"
}

# The benchmark client runs on the runner host (outside the measured
# container), following the ann-benchmarks protocol with real process
# parallelism, so it gets its own pinned virtual environment.
prepare_benchmark_venv() {
    local python_prefix
    python_prefix="$(command -v python3 || true)"
    if [[ -z "${python_prefix}" ]]; then
        log "ERROR: python3 is required to build the benchmark environment"
        return 30
    fi
    if [[ ! -x "${MILVUS_VENV_PYTHON}" ]]; then
        log "creating benchmark virtual environment: ${MILVUS_VENV_DIR}"
        "${python_prefix}" -m venv "${MILVUS_VENV_DIR}" || return 30
    fi
    log "installing pinned benchmark packages: ${MILVUS_PYTHON_PACKAGES}"
    if ! "${MILVUS_VENV_PYTHON}" -m pip install --quiet --disable-pip-version-check \
        --index-url "${MILVUS_PYPI_INDEX}" ${MILVUS_PYTHON_PACKAGES}; then
        log "ERROR: failed to install the benchmark packages"
        return 30
    fi
    "${MILVUS_VENV_PYTHON}" - <<'PY' || return 30
import h5py
import numpy
import pymilvus

print(f"[milvus] benchmark client: numpy={numpy.__version__} "
      f"h5py={h5py.__version__} pymilvus={pymilvus.__version__}")
PY
}
