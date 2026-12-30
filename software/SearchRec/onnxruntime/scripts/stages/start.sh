#!/usr/bin/env bash
# ==============================================================================
# onnxruntime start stage -- prove the containerised payload before measuring.
# ==============================================================================
# Nothing is timed here.  The stage re-checks the container started by the build
# stage, the pinned interpreter/wheels and both sha256-pinned models, records the
# runtime snapshot used by the report and refuses to continue otherwise.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_onnxruntime_runtime() {
    initialize_runtime || return $?
    check_onnxruntime_container || return $?
    onnx_configure_cpu_set || return $?
    onnx_verify_runtime_payload || return $?
    python3 - "${RUNTIME_INFO_JSON}" <<PY
import json, platform, sys
from pathlib import Path
payload = {
    "software": "onnxruntime",
    "version": "${SOFTWARE_VERSION}",
    "variant": "${PERF_VARIANT}",
    "architecture": "${EXPECTED_ARCH}",
    "cpu_list": "${ONNX_CPU_LIST}",
    "cores": ${ONNX_CORES},
    "threads": ${ONNX_THREADS},
    "threads_per_core": ${ONNX_THREADS_PER_CORE},
    "reps": ${PERF_REPS},
    "warmups": ${PERF_WARMUPS},
    "inferences_per_sample": ${ONNX_INFERENCES},
    "container": "${ONNXRUNTIME_CONTAINER_NAME}",
    "aicore": platform.machine(),
}
Path(sys.argv[1]).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
print("wrote", sys.argv[1])
PY
    log_message "start stage finished: container ${ONNXRUNTIME_CONTAINER_NAME} pinned to ${ONNX_CPU_LIST} is ready"
}
