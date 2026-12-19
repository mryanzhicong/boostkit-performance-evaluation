#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# Download the pinned model snapshot into the task-private directory so the
# measured stage runs fully offline.  Uses the default vLLM/HF cache layout
# rooted at PERF_WORK_DIR/hf-cache.
start_vllm_runtime() {
    initialize_runtime || return $?
    check_vl_container || return $?
    vl_container_exec test -x "${VL_PY_BIN}" || {
        log_message "ERROR: venv python is unavailable in the container: ${VL_PY_BIN}"
        return 40
    }
    local output
    output="$( vl_container_exec "${VL_PY_BIN}" -c 'import vllm, torch; print(vllm.__version__); print(torch.__version__)' 2>&1 )" || {
        log_message "ERROR: vllm/torch smoke import failed"
        printf '%s\n' "${output}" | while IFS= read -r line; do log_message "  ${line}"; done
        return 40
    }
    printf '%s\n' "${output}" | while IFS= read -r line; do log_message "  ${line}"; done
    printf '%s\n' "${output}" | grep -Eq "^0\.35\.0" || {
        log_message "ERROR: vllm smoke run did not report version 0.35.0"
        return 40
    }
    log_message "pre-downloading the pinned model snapshot (offline for the measured stage)"
    if ! vl_container_exec_at "${PERF_WORK_DIR}" \
        env HF_HOME="${PERF_WORK_DIR}/hf-cache" \
        "${VL_PY_BIN}" - <<'PYEOF' >"${RESULTS_DIR}/model-download.log" 2>&1; then
from huggingface_hub import snapshot_download
path = snapshot_download(
    repo_id="${VL_MODEL_REPO}",
    revision="${VL_MODEL_REVISION}",
    allow_patterns=["*.json", "*.txt", "*.bin", "tokenizer*", "vocab*", "merges*"],
    max_workers=4,
)
print("snapshot at", path)
PYEOF
        log_message "ERROR: model snapshot download failed"
        tail -n 40 -- "${RESULTS_DIR}/model-download.log" | while IFS= read -r line; do log_message "  ${line}"; done
        return 40
    fi
    log_message "vllm benchmark runtime is ready (model ${VL_MODEL_REPO}@${VL_MODEL_REVISION})"
}
