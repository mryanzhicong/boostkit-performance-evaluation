#!/usr/bin/env bash
set -euo pipefail

# Global cleanup for dedicated performance runners. Software processes inherit
# a run isolation token; cwd/exe/fd and work-root references provide a fallback.

MODE="${1:-}"
WORK_ROOT="${PERF_WORK_ROOT:-/home/runner/boostkit-perf}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() { printf '[cleanup] %s\n' "$*"; }
fail() { printf '[cleanup] ERROR: %s\n' "$*" >&2; exit 1; }

if [[ "${PERF_DEDICATED_RUNNER:-}" != "true" ]]; then
    fail "PERF_DEDICATED_RUNNER=true is required; refusing global cleanup"
fi
if [[ "${WORK_ROOT}" != "/home/runner/boostkit-perf" ]]; then
    fail "PERF_WORK_ROOT must be exactly /home/runner/boostkit-perf"
fi
if [[ "${MODE}" != "--before" && "${MODE}" != "--after" && "${MODE}" != "--verify" ]]; then
    fail "usage: $0 --before|--after|--verify"
fi

matching_processes() {
    python3 "${SCRIPT_DIR}/process_scanner.py" \
        --root "${WORK_ROOT}" \
        --exclude "$$" \
        --exclude "${PPID}"
}

describe_processes() {
    local pid
    while read -r pid; do
        [[ -n "${pid}" ]] || continue
        ps -p "${pid}" -o pid=,user=,args= 2>/dev/null || true
    done
}

matching_mounts() {
    command -v findmnt >/dev/null 2>&1 || return 0
    findmnt -rn -o TARGET | awk -v root="${WORK_ROOT}/" 'index($0, root) == 1'
}

live_run_dirs() {
    local run_dir
    while read -r run_dir; do
        [[ -n "${run_dir}" ]] || continue
        if [[ "$(basename "${run_dir}")" == "${PERF_RUN_ID:-}" ]]; then
            printf '%s\n' "${run_dir}"
        elif [[ -n "$(python3 "${SCRIPT_DIR}/process_scanner.py" --root "${run_dir}" 2>/dev/null)" ]]; then
            printf '%s\n' "${run_dir}"
        fi
    # Scan the whole topology (software/version/arch/run) so a different layout
    # cannot hide a live run from the protection set.
    done < <(find "${WORK_ROOT}" -mindepth 1 -maxdepth 4 -type d 2>/dev/null)
}

is_live() {
    local candidate="${1}" run_dir
    while read -r run_dir; do
        [[ -n "${run_dir}" ]] || continue
        # The candidate may be the live run's own directory, something inside it, or
        # one of its parents (which must survive while the run uses it).
        [[ "${candidate}" == "${run_dir}" || "${candidate}" == "${run_dir}/"* \
            || "${run_dir}" == "${candidate}"/* ]] && return 0
    done <<< "${LIVE_RUN_DIRS}"
    return 1
}

stale_entries() {
    local entry
    while read -r entry; do
        [[ -n "${entry}" ]] || continue
        is_live "${entry}" || printf '%s\n' "${entry}"
    done < <(find "${WORK_ROOT}" -mindepth 1 -maxdepth 4 2>/dev/null)
}

remove_tree() {
    local target="${1}"
    rm -rf -- "${target}" 2>/dev/null && return 0
    if sudo -n true 2>/dev/null; then
        sudo -n rm -rf -- "${target}" 2>/dev/null && return 0
    fi
    return 1
}

verify_clean() {
    local dirty=0 leftover
    LIVE_RUN_DIRS="$(live_run_dirs)"
    if [[ -n "$(matching_processes)" ]]; then
        log "residual isolated performance processes still exist"
        matching_processes | describe_processes >&2
        dirty=1
    fi
    # A second run may legitimately own a work directory on the same host; only
    # entries outside every live run count against the runner.
    if [[ -n "$(stale_entries)" ]]; then
        log "${WORK_ROOT} still holds entries no live run owns"
        stale_entries | head -5 >&2
        dirty=1
    fi
    if matching_mounts | grep -q .; then
        log "mounts remain below ${WORK_ROOT}"
        dirty=1
    fi
    [[ "${dirty}" -eq 0 ]] || fail "runner cleanliness verification failed; quarantine this runner"
    log "runner cleanliness verification passed"
}

if [[ "${MODE}" == "--verify" ]]; then
    verify_clean
    exit 0
fi

log "starting ${MODE#--} global cleanup on dedicated runner"

mkdir -p "${WORK_ROOT}"
# A second job may share this host, so only processes and mounts that no live run
# owns are terminated; killing a sibling run's JVM is worse than a stale tree.
LIVE_RUN_DIRS="$(live_run_dirs)"
protected_pids() {
    local run_dir pid
    while read -r run_dir; do
        [[ -n "${run_dir}" ]] || continue
        while read -r pid; do
            [[ -n "${pid}" ]] && printf '%s\n' "${pid}"
        done < <(python3 "${SCRIPT_DIR}/process_scanner.py" --root "${run_dir}" 2>/dev/null)
    done <<< "${LIVE_RUN_DIRS}"
}
protected=" $(protected_pids | sort -u | tr '\n' ' ') "

mapfile -t pids < <(matching_processes)
mapfile -t victims < <(for pid in "${pids[@]}"; do
    [[ "${protected}" == *" ${pid} "* ]] && continue
    printf '%s\n' "${pid}"
done)
if ((${#victims[@]})); then
    kill -TERM "${victims[@]}" 2>/dev/null || true
    mapfile -t pids < <(matching_processes)
    mapfile -t victims < <(for pid in "${pids[@]}"; do
        [[ "${protected}" == *" ${pid} "* ]] && continue
        printf '%s\n' "${pid}"
    done)
    if ((${#victims[@]})); then
        kill -KILL "${victims[@]}" 2>/dev/null || true
    fi
fi

if command -v findmnt >/dev/null 2>&1; then
    mapfile -t mounts < <(matching_mounts | sort -r)
    for mountpoint in "${mounts[@]}"; do
        [[ "${mountpoint}" == "${WORK_ROOT}" ]] && continue
        is_live "${mountpoint}" && continue
        umount --lazy --force "${mountpoint}" || true
    done
fi
while read -r run_dir; do
    [[ -n "${run_dir}" ]] || continue
    is_live "${run_dir}" && continue
    # Container-managed runtimes (mariadb data directories among them) are owned by
    # root; the runner user cannot remove them without the sudo fallback.
    remove_tree "${run_dir}" || log "warning: could not remove ${run_dir}"
done < <(find "${WORK_ROOT}" -mindepth 4 -maxdepth 4 -type d 2>/dev/null)
while read -r entry; do
    [[ -n "${entry}" ]] || continue
    is_live "${entry}" && continue
    remove_tree "${entry}" || log "warning: could not remove ${entry}"
done < <(find "${WORK_ROOT}" -mindepth 1 -maxdepth 3 2>/dev/null)
find "${WORK_ROOT}" -mindepth 1 -maxdepth 3 -type d -empty -delete 2>/dev/null || true

verify_clean
