#!/usr/bin/env bash
# ==============================================================================
# onnxruntime 1.26.0 base (open-box) builder.
# ==============================================================================
# Steps, in order:
#   1. derive and pin the 16-core / 32-thread measurement slice,
#   2. start the private openEuler 24.03 LTS SP4 container on that slice,
#   3. install python3/pip inside it and the pinned numpy + onnxruntime wheels,
#   4. copy the two sha256-pinned ONNX models into the work directory,
#   5. prove the runtime payload (versions + models) and write
#      build_variant.json / actual-version.txt.
set -euo pipefail

ONNXRUNTIME_CONTAINER_PACKAGES=(
    python3 python3-pip tar gzip curl ca-certificates libgomp libstdc++ procps-ng
)

onnx_build_log_dir() {
    mkdir -p "${RESULTS_DIR}/build"
    printf '%s\n' "${RESULTS_DIR}/build"
}

onnx_install_container_packages() {
    local log
    log="$(onnx_build_log_dir)/dnf-install.log"
    log_message "installing container runtime packages (${#ONNXRUNTIME_CONTAINER_PACKAGES[@]} packages)"
    local -a dnf_options=()
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    onnxruntime_container_exec_root dnf "${dnf_options[@]}" install -y \
        "${ONNXRUNTIME_CONTAINER_PACKAGES[@]}" > "${log}" 2>&1 || {
        log_message "ERROR: container package installation failed, see ${log}"
        tail -30 "${log}" || true
        return 30
    }
    onnxruntime_container_exec sh -c 'python3 -c "import sys; assert sys.version_info[:2] == (3, 11), sys.version"; python3 -m pip --version >/dev/null' || {
        log_message "ERROR: Python 3.11 with pip is unavailable inside the container"
        return 30
    }
}

onnx_install_python_packages() {
    local log index
    log="$(onnx_build_log_dir)/pip-install.log"
    log_message "installing pinned wheels into ${ONNX_PYDEPS_DIR}: numpy==${ONNX_NUMPY_VERSION} onnxruntime==${ONNX_ORT_VERSION}"
    mkdir -p "${ONNX_PYDEPS_DIR}" || return 30
    : > "${log}"
    for index in "${ONNX_PIP_INDEXES[@]}"; do
        # --target keeps the install writable: the container runs as the
        # unprivileged host user, who cannot write the image's site-packages.
        if onnxruntime_container_exec sh -c '
            set -e
            index="$1"; target="$2"; cache="$3"; shift 3
            python3 -m pip install --disable-pip-version-check --no-input \
                --no-cache-dir --no-warn-script-location --upgrade \
                --target "$target" \
                --cache-dir "$cache" --index-url "$index" --timeout 120 \
                "$@"
        ' sh "${index}" "${ONNX_PYDEPS_DIR}" "${PIP_CACHE_DIR}" \
            "numpy==${ONNX_NUMPY_VERSION}" "onnxruntime==${ONNX_ORT_VERSION}" \
            >> "${log}" 2>&1; then
            log_message "wheels installed from ${index}"
            return 0
        fi
        log_message "pip index failed, trying the next mirror: ${index}"
    done
    log_message "ERROR: Python dependency installation failed, see ${log}"
    tail -40 "${log}" || true
    return 30
}

onnx_write_build_variant() {
    local versions_json="$1"
    python3 - "${RESULTS_DIR}/build_variant.json" <<PY
import json, sys
from pathlib import Path
payload = {
    "software": "onnxruntime",
    "version": "${SOFTWARE_VERSION}",
    "variant": "base",
    "architecture": "${EXPECTED_ARCH}",
    "implementation": "pip wheel onnxruntime==${ONNX_ORT_VERSION} (CPUExecutionProvider)",
    "python": "${ONNX_PYTHON_SHORT}",
    "numpy": "${ONNX_NUMPY_VERSION}",
    "cpu_list": "${ONNX_CPU_LIST}",
    "cores": ${ONNX_CORES},
    "threads": ${ONNX_THREADS},
    "threads_per_core": ${ONNX_THREADS_PER_CORE},
    "reps": ${PERF_REPS},
    "warmups": ${PERF_WARMUPS},
    "inferences_per_sample": ${ONNX_INFERENCES},
    "models": ["bst_mmoe", "wd_dcn"],
    "model_sha256": {
        "bst_mmoe": "${ONNX_MODEL_SHA256_bst_mmoe}",
        "wd_dcn": "${ONNX_MODEL_SHA256_wd_dcn}",
    },
    "container_image": "${ONNXRUNTIME_CONTAINER_IMAGE}",
    "runtime": json.loads(Path("${versions_json}").read_text(encoding="utf-8")),
}
Path(sys.argv[1]).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
print("wrote", sys.argv[1])
PY
}

build_onnxruntime_base() {
    initialize_runtime || return $?
    require_host_commands || return $?
    check_architecture || return $?
    validate_reps || return $?
    if [[ "${SOFTWARE_VERSION}" != "1.26.0" ]]; then
        log_message "ERROR: only onnxruntime 1.26.0 is supported by this case"
        return 10
    fi
    onnx_configure_cpu_set || return $?
    onnxruntime_configure_container || return $?
    start_onnxruntime_container || return $?
    onnx_install_container_packages || return $?
    onnx_install_python_packages || return $?
    onnx_fetch_models || return $?
    local versions_json="${PERF_WORK_DIR}/runtime-versions.json"
    onnx_container_runtime_versions > "${versions_json}" || return 30
    onnx_verify_runtime_payload || return $?
    onnx_write_build_variant "${versions_json}" || return 30
    write_actual_version "${SOFTWARE_VERSION}" || return $?
    log_message "base build finished: onnxruntime ${ONNX_ORT_VERSION} ready on ${ONNX_CPU_LIST}"
}
