#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-6.0.1}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
UNIXBENCH_ARCHIVE_DIR="${UNIXBENCH_ARCHIVE_DIR:-/home/runner/software/unixbench}"
UNIXBENCH_ARCHIVE_URL="https://github.com/kdlucas/byte-unixbench/archive/refs/tags/v6.0.1.tar.gz"
UNIXBENCH_ARCHIVE_SHA256="e52257ae9ba6294a0c5804d802745294cf536e8c8d9383aabff7a8b039e31faa"
# The benchmark runs inside a private containerd container, never in a KVM VM.
UNIXBENCH_IMAGE_ARCHIVE_DIR="${UNIXBENCH_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
UNIXBENCH_CA_ANCHORS_DIR="${UNIXBENCH_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
UNIXBENCH_CONTAINERD_SOCKET="${UNIXBENCH_CONTAINERD_SOCKET:-/run/containerd/containerd.sock}"
UNIXBENCH_CONTAINERD_NAMESPACE="${UNIXBENCH_CONTAINERD_NAMESPACE:-boostkit-unixbench}"
UNIXBENCH_CONTAINERD_SNAPSHOTTER="${UNIXBENCH_CONTAINERD_SNAPSHOTTER:-overlayfs}"
# Containerd on the dedicated runners is either the distro service or the
# private instance docker starts itself; when neither is reachable the case
# starts its own instance with these paths (the container is always a
# containerd container, never a docker container).
UNIXBENCH_PRIVATE_CONTAINERD_STATE="${UNIXBENCH_PRIVATE_CONTAINERD_STATE:-/run/containerd-unixbench}"
UNIXBENCH_PRIVATE_CONTAINERD_ROOT="${UNIXBENCH_PRIVATE_CONTAINERD_ROOT:-/var/lib/containerd-unixbench}"
UNIXBENCH_PRIVATE_CONTAINERD_SOCKET="${UNIXBENCH_PRIVATE_CONTAINERD_SOCKET:-${UNIXBENCH_PRIVATE_CONTAINERD_STATE}/containerd.sock}"
UNIXBENCH_VCPUS="${UNIXBENCH_VCPUS:-32}"
UNIXBENCH_MEMORY_BYTES="${UNIXBENCH_MEMORY_BYTES:-68719476736}"
UNIXBENCH_CPUSET="${UNIXBENCH_CPUSET:-}"
UNIXBENCH_CONTAINER_NAME=""
UNIXBENCH_CONTAINER_IMAGE=""
UNIXBENCH_CONTAINER_ID=""
UNIXBENCH_CONTAINER_STATE_FILE=""
UNIXBENCH_CONTAINER_DIR=""
CONTAINER_SOURCE_DIR=""
CONTAINER_RUN_DIR=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

log() { printf '[unixbench] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"; }

normalize_arch() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

# The historical x86_64 reference cpuset assumes a specific 384-CPU host.  A
# replacement x86_64 runner can expose a different topology, so derive a
# 32-CPU set from the runner's affinity mask while keeping aarch64 unchanged.
resolve_unixbench_cpuset() {
    local derived
    if [[ -n "${PERF_UNIXBENCH_CPUSET:-}" ]]; then
        UNIXBENCH_CPUSET="${PERF_UNIXBENCH_CPUSET}"
        return 0
    fi
    if [[ -n "${UNIXBENCH_CPUSET}" ]]; then
        return 0
    fi
    if [[ "${EXPECTED_ARCH}" == aarch64 ]]; then
        UNIXBENCH_CPUSET="96-127"
        return 0
    fi
    derived="$(python3 "${SCRIPT_DIR}/scripts/results/select_cpuset.py" 2>/dev/null)" || {
        UNIXBENCH_CPUSET="24-39,216-231"
        return 0
    }
    [[ -n "${derived}" ]] || { UNIXBENCH_CPUSET="24-39,216-231"; return 0; }
    UNIXBENCH_CPUSET="${derived}"
}

configure_runtime_paths() {
    case "${PERF_VARIANT}" in
        base|optimized) ;;
        *) log "ERROR: invalid build variant: ${PERF_VARIANT}"; return 10 ;;
    esac
    PERF_RUN_ID="${PERF_RUN_ID:-local-$(date -u '+%Y%m%dT%H%M%SZ')-$$}"
    [[ "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]] || { log 'ERROR: unsafe run ID'; return 10; }
    EXPECTED_ARCH="$(normalize_arch "${EXPECTED_ARCH}")"
    case "${EXPECTED_ARCH}" in
        x86_64|aarch64) ;;
        *) log "ERROR: unsupported architecture: ${EXPECTED_ARCH}"; return 10 ;;
    esac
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
        PERF_WORK_DIR="/home/runner/boostkit-perf/unixbench/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    elif [[ "${PERF_WORK_DIR}" != /* ]]; then
        log 'ERROR: PERF_WORK_DIR must be an absolute path'
        return 10
    fi
    [[ "${PERF_WORK_DIR}" != / && "${PERF_WORK_DIR}" != /home/runner && "${PERF_WORK_DIR}" != /home/runner/boostkit-perf ]] || {
        log 'ERROR: PERF_WORK_DIR is too broad for a private run'
        return 10
    }
    TMPDIR="${PERF_WORK_DIR}/tmp"
    UB_RESULTDIR="${RESULTS_DIR}/unixbench-official"
    UB_TMPDIR="${PERF_WORK_DIR}/unixbench-tmp"
    UB_OUTPUT_FILE_NAME="unixbench-index"
    UNIXBENCH_CONTAINER_NAME="boostkit-unixbench-${EXPECTED_ARCH}-${PERF_RUN_ID}"
    UNIXBENCH_CONTAINER_STATE_FILE="${PERF_WORK_DIR}/container-state.env"
    UNIXBENCH_CONTAINER_DIR="${PERF_WORK_DIR}/containerd"
    CONTAINER_SOURCE_DIR="${PERF_WORK_DIR}/byte-unixbench-6.0.1"
    CONTAINER_RUN_DIR="${CONTAINER_SOURCE_DIR}/UnixBench"
    if [[ -z "${UNIXBENCH_CPUSET}" ]]; then
        resolve_unixbench_cpuset || return 20
    fi
    PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-${RESULTS_DIR}/actual-version.txt}"
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR PERF_WORK_DIR
    export PERF_ACTUAL_VERSION_FILE TMPDIR UB_RESULTDIR UB_TMPDIR UB_OUTPUT_FILE_NAME
    export UNIXBENCH_CONTAINER_NAME UNIXBENCH_CONTAINER_STATE_FILE UNIXBENCH_CONTAINER_DIR
    export CONTAINER_SOURCE_DIR CONTAINER_RUN_DIR UNIXBENCH_CPUSET UNIXBENCH_MEMORY_BYTES UNIXBENCH_VCPUS
}

initialize_runtime() {
    configure_runtime_paths || return $?
    mkdir -p "${RESULTS_DIR}" "${PERF_WORK_DIR}" "${TMPDIR}" "${UB_RESULTDIR}" "${UB_TMPDIR}" "${UNIXBENCH_CONTAINER_DIR}"
    # Pick the containerd socket this run uses; every stage re-resolves it so
    # that build, start, test and stop all talk to the same daemon.
    if command -v ctr >/dev/null 2>&1; then
        resolve_containerd_socket >/dev/null 2>&1 || true
    fi
    cd "${SCRIPT_DIR}"
    return 0
}

with_network_proxy() {
    if [[ -n "${PERF_PROXY:-}" ]]; then
        http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" "$@"
    else
        "$@"
    fi
}

# Run a command as root when the runner user is not root. The Blue runners
# provide passwordless sudo for the runtime commands.
unixbench_sudo() {
    if [[ "$(id -u)" -eq 0 ]]; then
        "$@"
    else
        sudo -n "$@"
    fi
}

containerd_cmd() {
    unixbench_sudo ctr \
        --address "${UNIXBENCH_CONTAINERD_SOCKET}" \
        --namespace "${UNIXBENCH_CONTAINERD_NAMESPACE}" "$@"
}

# The container shares the host network, so the host proxy value is used as-is.
guest_proxy_value() {
    printf '%s\n' "${PERF_PROXY:-}"
}

unixbench_containerd_candidates() {
    local candidate
    printf '%s\n' "${UNIXBENCH_PRIVATE_CONTAINERD_SOCKET}"
    for candidate in \
        "${UNIXBENCH_CONTAINERD_SOCKET}" \
        /run/containerd/containerd.sock \
        /var/run/containerd/containerd.sock \
        /var/run/docker/containerd/containerd.sock \
        /run/docker/containerd/containerd.sock; do
        [[ "${candidate}" == "${UNIXBENCH_PRIVATE_CONTAINERD_SOCKET}" ]] && continue
        printf '%s\n' "${candidate}"
    done
}

containerd_socket_usable() {
    local socket="$1"
    [[ -n "${socket}" ]] || return 1
    # The distro socket often lives in a root-only directory, so the probe runs
    # with the same sudo prefix as every ctr call.
    unixbench_sudo test -S "${socket}" 2>/dev/null || return 1
    unixbench_sudo ctr --address "${socket}" --namespace "${UNIXBENCH_CONTAINERD_NAMESPACE}" version >/dev/null 2>&1 || return 1
}

resolve_containerd_socket() {
    local candidate
    for candidate in $(unixbench_containerd_candidates); do
        if containerd_socket_usable "${candidate}"; then
            UNIXBENCH_CONTAINERD_SOCKET="${candidate}"
            export UNIXBENCH_CONTAINERD_SOCKET
            return 0
        fi
    done
    return 1
}

private_containerd_pid() {
    unixbench_sudo cat "${UNIXBENCH_PRIVATE_CONTAINERD_STATE}/containerd.pid" 2>/dev/null || true
}

private_containerd_running() {
    local pid
    pid="$(private_containerd_pid)"
    [[ -n "${pid}" ]] || return 1
    unixbench_sudo kill -0 "${pid}" 2>/dev/null || return 1
    containerd_socket_usable "${UNIXBENCH_PRIVATE_CONTAINERD_SOCKET}"
}

# When the runner has no reachable containerd socket (for example a runner that
# runs docker with its own containerd and no distro service), start a private
# containerd for this run instead of falling back to a different container
# engine: the container is still a containerd container.
start_private_containerd() {
    command -v containerd >/dev/null 2>&1 || return 1
    private_containerd_running && return 0
    unixbench_sudo mkdir -p "${UNIXBENCH_PRIVATE_CONTAINERD_STATE}" "${UNIXBENCH_PRIVATE_CONTAINERD_ROOT}" || return 1
    unixbench_sudo rm -f "${UNIXBENCH_PRIVATE_CONTAINERD_SOCKET}" || true
    log "starting a private containerd (socket ${UNIXBENCH_PRIVATE_CONTAINERD_SOCKET})"
    unixbench_sudo bash -c "echo \$\$ > '${UNIXBENCH_PRIVATE_CONTAINERD_STATE}/containerd.pid'; exec containerd --root '${UNIXBENCH_PRIVATE_CONTAINERD_ROOT}' --state '${UNIXBENCH_PRIVATE_CONTAINERD_STATE}/state' --address '${UNIXBENCH_PRIVATE_CONTAINERD_SOCKET}' --log-level warn >> '${UNIXBENCH_PRIVATE_CONTAINERD_STATE}/containerd.log' 2>&1" &
    local attempt
    for attempt in $(seq 1 30); do
        if containerd_socket_usable "${UNIXBENCH_PRIVATE_CONTAINERD_SOCKET}"; then
            UNIXBENCH_CONTAINERD_SOCKET="${UNIXBENCH_PRIVATE_CONTAINERD_SOCKET}"
            export UNIXBENCH_CONTAINERD_SOCKET
            log 'private containerd is ready'
            return 0
        fi
        sleep 1
    done
    log 'ERROR: the private containerd did not become ready'
    return 1
}

stop_private_containerd() {
    local pid attempt
    [[ -e "${UNIXBENCH_PRIVATE_CONTAINERD_STATE}/containerd.pid" ]] || return 0
    pid="$(private_containerd_pid)"
    if [[ -n "${pid}" ]]; then
        unixbench_sudo kill -TERM "${pid}" 2>/dev/null || true
        for attempt in $(seq 1 20); do
            unixbench_sudo kill -0 "${pid}" 2>/dev/null || break
            sleep 1
        done
        unixbench_sudo kill -KILL "${pid}" 2>/dev/null || true
    fi
    unixbench_sudo rm -rf "${UNIXBENCH_PRIVATE_CONTAINERD_STATE}" "${UNIXBENCH_PRIVATE_CONTAINERD_ROOT}" || true
    log 'private containerd stopped and removed'
}

diagnose_container_runtime() {
    local name socket_candidate
    log 'container runtime diagnostics:'
    for name in ctr containerd containerd-shim containerd-shim-runc-v2 docker dockerd runc nerdctl systemctl dnf; do
        log "  which ${name}: $(command -v "${name}" 2>/dev/null || printf 'missing')"
    done
    log "  passwordless sudo: $(unixbench_sudo true >/dev/null 2>&1 && printf 'ok' || printf 'denied')"
    for socket_candidate in $(unixbench_containerd_candidates); do
        log "  socket ${socket_candidate}: $(containerd_socket_usable "${socket_candidate}" && printf 'usable' || printf 'unusable')"
        if [[ -d "$(dirname "${socket_candidate}")" ]]; then
            log "  $(dirname "${socket_candidate}"): $(unixbench_sudo ls -l "$(dirname "${socket_candidate}")" 2>&1 | tr '\n' ' ')"
        fi
    done
    log "  processes: $(ps -eo comm,args 2>/dev/null | grep -E 'containerd|dockerd' | grep -v grep | tr '\n' ';' || true)"
    log "  service state: containerd=$(systemctl is-active containerd 2>&1 || true) docker=$(systemctl is-active docker 2>&1 || true)"
    log "  docker version: $(docker --version 2>&1 || true)"
    log "  ctr version: $(ctr version 2>&1 | tr '\n' ' ' || true)"
}

require_containerd() {
    local name
    for name in ctr xz tar python3 awk sed grep sha256sum; do
        command -v "${name}" >/dev/null 2>&1 || {
            log "ERROR: required host command is missing: ${name}"
            diagnose_container_runtime
            return 30
        }
    done
    if ! resolve_containerd_socket; then
        start_private_containerd || {
            log 'ERROR: no containerd socket is reachable and the private containerd could not be started'
            diagnose_container_runtime
            return 30
        }
    fi
    containerd_cmd version >/dev/null 2>&1 || {
        log "ERROR: cannot talk to containerd at ${UNIXBENCH_CONTAINERD_SOCKET} (passwordless sudo for ctr is required)"
        diagnose_container_runtime
        return 30
    }
    return 0
}

validate_unixbench_cpuset() {
    local online status
    online="$(cat /sys/devices/system/cpu/online 2>/dev/null || true)"
    [[ -n "${online}" ]] || return 0
    status="$(python3 - "${UNIXBENCH_CPUSET}" "${online}" <<'PY'
import sys

def ranges(text):
    out = []
    for part in text.split(","):
        part = part.strip()
        if not part:
            continue
        if "-" in part:
            a, b = part.split("-")
            out.append((int(a), int(b)))
        else:
            out.append((int(part), int(part)))
    return out

want, have = ranges(sys.argv[1]), ranges(sys.argv[2])
missing = [r for r in want if not any(a <= r[0] and r[1] <= b for a, b in have)]
if missing:
    print("missing " + ",".join(f"{a}-{b}" for a, b in missing))
else:
    print("ok")
PY
)"
    if [[ "${status}" != ok ]]; then
        log "ERROR: CPU set ${UNIXBENCH_CPUSET} is not online on this host (${status})"
        return 30
    fi
    return 0
}

load_unixbench_container_state() {
    [[ -f "${UNIXBENCH_CONTAINER_STATE_FILE}" ]] || return 0
    # shellcheck disable=SC1090
    source "${UNIXBENCH_CONTAINER_STATE_FILE}"
    return 0
}

save_unixbench_container_state() {
    {
        printf 'UNIXBENCH_CONTAINER_ID=%q\n' "${UNIXBENCH_CONTAINER_ID:-}"
        printf 'UNIXBENCH_CONTAINER_IMAGE=%q\n' "${UNIXBENCH_CONTAINER_IMAGE:-}"
        printf 'UNIXBENCH_CONTAINER_NAME=%q\n' "${UNIXBENCH_CONTAINER_NAME}"
        printf 'UNIXBENCH_CONTAINERD_SOCKET=%q\n' "${UNIXBENCH_CONTAINERD_SOCKET}"
    } > "${UNIXBENCH_CONTAINER_STATE_FILE}"
}

container_image_architecture() {
    case "${EXPECTED_ARCH}" in
        x86_64) printf 'amd64\n' ;;
        aarch64) printf 'arm64\n' ;;
    esac
}

# Every openEuler 24.03 LTS release ships the same image format; the runner may
# hold SP4 or SP3 archives, so search the provisioned directories newest first.
unixbench_image_archive_candidates() {
    local arch_name="openEuler-docker.${EXPECTED_ARCH}.tar.xz" dir
    [[ -n "${UNIXBENCH_IMAGE_ARCHIVE_DIR}" ]] && printf '%s\n' "${UNIXBENCH_IMAGE_ARCHIVE_DIR}/${arch_name}"
    for dir in $(ls -d /home/runner/software/openEuler-24.03-LTS-SP*/ 2>/dev/null | sort -rV); do
        printf '%s\n' "${dir%/}/${arch_name}"
    done
}

# Import the official openEuler docker archive into containerd. containerd keeps
# the docker RepoTags, so the images manifest is the source of truth for both
# the image reference and its architecture.
prepare_unixbench_container_image() {
    local archive_name="openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    local archive checksum expected actual image_tar manifest config_path image_ref image_arch
    local archive_url candidate url
    local -a image_urls=(
        "https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${archive_name}"
        "https://repo.openeuler.org/openEuler-24.03-LTS-SP3/docker_img/${EXPECTED_ARCH}/${archive_name}"
    )
    archive=''
    for candidate in $(unixbench_image_archive_candidates); do
        if [[ -s "${candidate}" ]]; then
            archive="${candidate}"
            log "using local openEuler image archive: ${archive}"
            break
        fi
    done
    if [[ -z "${archive}" ]]; then
        archive="${PERF_WORK_DIR}/${archive_name}"
        for url in "${image_urls[@]}"; do
            log "downloading openEuler image archive: ${url}"
            if with_network_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${archive}" "${url}"; then
                archive_url="${url}"
                break
            fi
            rm -f "${archive}"
        done
        [[ -s "${archive}" ]] || { log 'ERROR: unable to download the openEuler image archive'; return 30; }
    fi
    checksum=''
    if [[ -s "${archive}.sha256sum" ]]; then
        checksum="${archive}.sha256sum"
    elif [[ -n "${archive_url}" ]]; then
        checksum="${PERF_WORK_DIR}/${archive_name}.sha256sum"
        with_network_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${archive_url}.sha256sum" || return 30
    else
        checksum="$(ls "${archive%/*}/${archive_name}.sha256sum" 2>/dev/null || true)"
        [[ -n "${checksum}" ]] || { log 'ERROR: openEuler image checksum file is missing'; return 30; }
    fi
    expected="$(awk 'NR == 1 {print $1}' "${checksum}")"
    [[ "${expected}" =~ ^[[:xdigit:]]{64}$ ]] || { log 'ERROR: invalid image checksum'; return 30; }
    actual="$(sha256sum "${archive}")"
    [[ "${actual%% *}" == "${expected,,}" ]] || { log 'ERROR: image checksum mismatch'; return 30; }
    image_tar="${UNIXBENCH_CONTAINER_DIR}/${archive_name%.xz}"
    if [[ ! -s "${image_tar}" ]]; then
        log "decompressing ${archive_name} for containerd import"
        xz -dc "${archive}" > "${image_tar}.part" || { rm -f "${image_tar}.part"; return 30; }
        mv -f "${image_tar}.part" "${image_tar}" || return 30
    fi
    manifest="$(tar -xOf "${image_tar}" manifest.json)" || {
        log 'ERROR: the openEuler archive has no docker manifest.json'; return 30;
    }
    config_path="$(printf '%s' "${manifest}" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d[0]["Config"])')"
    image_ref="$(printf '%s' "${manifest}" | python3 -c 'import json,sys; d=json.load(sys.stdin); t=d[0].get("RepoTags") or []; print(t[0] if t else "")')"
    [[ -n "${image_ref}" ]] || { log 'ERROR: the openEuler archive carries no image tag'; return 30; }
    image_arch="$(tar -xOf "${image_tar}" "${config_path}" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("architecture",""))')"
    case "${EXPECTED_ARCH}:${image_arch}" in
        x86_64:amd64|aarch64:arm64) ;;
        *) log "ERROR: image architecture ${image_arch} differs from ${EXPECTED_ARCH}"; return 30 ;;
    esac
    log "importing ${image_ref} (${image_arch}) into containerd namespace ${UNIXBENCH_CONTAINERD_NAMESPACE}"
    containerd_cmd images import "${image_tar}" >"${PERF_WORK_DIR}/containerd-import.log" 2>&1 || {
        log 'ERROR: containerd rejected the openEuler image archive'
        sed 's/^/  /' "${PERF_WORK_DIR}/containerd-import.log" >&2 || true
        return 30
    }
    containerd_cmd images ls -q | grep -Fx -- "${image_ref}" >/dev/null || {
        log "ERROR: image ${image_ref} is not present in containerd"; return 30;
    }
    UNIXBENCH_CONTAINER_IMAGE="${image_ref}"
    rm -f "${image_tar}"
    log "openEuler container image is ready: ${UNIXBENCH_CONTAINER_IMAGE}"
}

container_running() {
    [[ -n "${UNIXBENCH_CONTAINER_ID:-}" ]] || return 1
    containerd_cmd containers ls -q | grep -Fx -- "${UNIXBENCH_CONTAINER_ID}" >/dev/null 2>&1 || return 1
    [[ "$(containerd_cmd tasks ls | awk -v id="${UNIXBENCH_CONTAINER_ID}" '$1 == id {print $3}')" == RUNNING ]]
}

unixbench_cpuset_mems() {
    python3 - "${UNIXBENCH_CPUSET}" <<'PY'
import glob
import sys

want = set()
for part in sys.argv[1].split(","):
    part = part.strip()
    if not part:
        continue
    if "-" in part:
        a, b = part.split("-")
        want.update(range(int(a), int(b) + 1))
    else:
        want.add(int(part))

nodes = []
for path in sorted(glob.glob("/sys/devices/system/node/node*/cpulist")):
    try:
        text = open(path).read().strip()
    except OSError:
        continue
    cpus = set()
    for part in text.split(","):
        part = part.strip()
        if not part:
            continue
        if "-" in part:
            a, b = part.split("-")
            cpus.update(range(int(a), int(b) + 1))
        else:
            cpus.add(int(part))
    if want & cpus:
        node = int(path.split("node")[-1].split("/")[0])
        nodes.append(str(node))
print(",".join(nodes))
PY
}

# Linux userland derives the CPU count from /sys/devices/system/cpu/online
# (getconf) and /proc/cpuinfo, and neither cgroup cpuset nor taskset affects
# them. Binding a 32-CPU view into the container makes upstream ./Run detect
# exactly the 32 CPUs of the reference environment, like the 32-vCPU VM did.
prepare_unixbench_cpu_view() {
    local cpuinfo="${UNIXBENCH_CONTAINER_DIR}/cpuinfo"
    local online="${UNIXBENCH_CONTAINER_DIR}/online"
    mkdir -p "${UNIXBENCH_CONTAINER_DIR}"
    awk -v n="${UNIXBENCH_VCPUS}" 'BEGIN { RS=""; ORS="\n\n" } NR <= n' /proc/cpuinfo > "${cpuinfo}" || return 30
    [[ "$(grep -c '^processor' "${cpuinfo}" || true)" == "${UNIXBENCH_VCPUS}" ]] || {
        log 'ERROR: cannot build the 32-CPU view from /proc/cpuinfo'
        return 30
    }
    printf '%s\n' "${UNIXBENCH_CPUSET}" > "${online}" || return 30
}

container_cgroup_dir() {
    local pid cg
    pid="$(containerd_cmd tasks ls | awk -v id="${UNIXBENCH_CONTAINER_ID}" '$1 == id {print $2}')"
    [[ -n "${pid}" ]] || return 1
    cg="$(awk -F: '$1 == "0" {print $3}' "/proc/${pid}/cgroup")"
    if [[ -n "${cg}" ]]; then
        printf '/sys/fs/cgroup%s\n' "${cg}"
        return 0
    fi
    cg="$(awk -F: '$2 ~ /(^|,)cpuset(,|$)/ {print $3}' "/proc/${pid}/cgroup")"
    [[ -n "${cg}" ]] || return 1
    printf '/sys/fs/cgroup/cpuset%s\n' "${cg}"
}

# cgroup v1 exposes the memory controller in a separate hierarchy, so the
# memory limit is written to /sys/fs/cgroup/memory/<path>/memory.limit_in_bytes
# instead of the unified memory.max.
container_memory_dir() {
    local pid cg
    pid="$(containerd_cmd tasks ls | awk -v id="${UNIXBENCH_CONTAINER_ID}" '$1 == id {print $2}')"
    [[ -n "${pid}" ]] || return 1
    cg="$(awk -F: '$2 ~ /(^|,)memory(,|$)/ {print $3; exit}' "/proc/${pid}/cgroup")"
    [[ -n "${cg}" ]] || return 1
    printf '/sys/fs/cgroup/memory%s\n' "${cg}"
}

# apply_unixbench_container_cpuset pins the whole container (all exec
# processes included) to the reference CPU set. ctr gained --cpuset-cpus only
# in containerd 2.x, so the cgroup is written directly, which also works on
# the containerd 1.6 and 1.7 shipped by openEuler 24.03. The writes go through
# the sudo prefix because the cgroup tree belongs to root.
apply_unixbench_container_cpuset() {
    local dir mems attempt parent
    dir="$(container_cgroup_dir)" || {
        log 'ERROR: cannot locate the reference container cgroup'
        return 40
    }
    if ! unixbench_sudo test -e "${dir}/cpuset.cpus"; then
        parent="$(dirname "${dir}")"
        unixbench_sudo bash -c "printf '+cpuset\n' > '${parent}/cgroup.subtree_control'" 2>/dev/null || true
    fi
    unixbench_sudo test -e "${dir}/cpuset.cpus" || {
        log "ERROR: cpuset controller is unavailable at ${dir}"
        return 40
    }
    mems="$(unixbench_cpuset_mems)"
    printf '%s\n' "${UNIXBENCH_CPUSET}" | unixbench_sudo tee "${dir}/cpuset.cpus" >/dev/null || {
        log "ERROR: cannot write ${dir}/cpuset.cpus"
        return 40
    }
    if [[ -n "${mems}" ]] && unixbench_sudo test -e "${dir}/cpuset.mems"; then
        printf '%s\n' "${mems}" | unixbench_sudo tee "${dir}/cpuset.mems" >/dev/null || {
            log "ERROR: cannot write ${dir}/cpuset.mems"
            return 40
        }
    fi
    if ! unixbench_sudo test -e "${dir}/memory.max"; then
        parent="$(dirname "${dir}")"
        unixbench_sudo bash -c "printf '+memory\n' > '${parent}/cgroup.subtree_control'" 2>/dev/null || true
    fi
    local mem_dir='' mem_file=''
    if unixbench_sudo test -e "${dir}/memory.max"; then
        mem_dir="${dir}"
        mem_file='memory.max'
    else
        mem_dir="$(container_memory_dir 2>/dev/null || true)"
        if [[ -n "${mem_dir}" ]] && unixbench_sudo test -e "${mem_dir}/memory.limit_in_bytes"; then
            mem_file='memory.limit_in_bytes'
        else
            mem_dir=''
        fi
    fi
    if [[ -n "${mem_dir}" ]]; then
        printf '%s\n' "${UNIXBENCH_MEMORY_BYTES}" | unixbench_sudo tee "${mem_dir}/${mem_file}" >/dev/null || {
            log "ERROR: cannot write ${mem_dir}/${mem_file}"
            return 40
        }
    else
        log 'WARN: the container cgroup exposes no memory controller; the memory limit is only a container annotation'
    fi
    for attempt in $(seq 1 30); do
        if [[ "$(container_exec nproc 2>/dev/null || true)" == "${UNIXBENCH_VCPUS}" ]]; then
            log "container cpuset pinned to ${UNIXBENCH_CPUSET} (NUMA node ${mems:-all})"
            return 0
        fi
        sleep 1
    done
    log 'ERROR: container did not adopt the configured cpuset'
    return 40
}

wait_for_unixbench_container() {
    local attempt cpus
    for attempt in $(seq 1 60); do
        if container_running; then
            cpus="$(container_exec nproc 2>/dev/null || true)"
            if [[ "${cpus}" == "${UNIXBENCH_VCPUS}" ]]; then
                return 0
            fi
        fi
        sleep 2
    done
    return 1
}

container_exec() {
    containerd_cmd tasks exec \
        --exec-id "unixbench-$(date +%s%N)-$$-${RANDOM}" \
        "${UNIXBENCH_CONTAINER_ID}" "$@"
}

container_exec_root() {
    containerd_cmd tasks exec \
        --exec-id "unixbench-root-$(date +%s%N)-$$-${RANDOM}" \
        "${UNIXBENCH_CONTAINER_ID}" "$@"
}

# ctr 1.6 (openEuler 24.03) has no --user flag for run/exec, so container
# processes run as root; the host bind mounts are handed back to the runner
# user after every stage that writes them, keeping the results and cleanup
# permissions identical to the KVM version.
container_chown_host_paths() {
    containerd_cmd tasks exec \
        --exec-id "unixbench-chown-$(date +%s%N)-$$-${RANDOM}" \
        "${UNIXBENCH_CONTAINER_ID}" \
        chown -R "$(id -u):$(id -g)" "${PERF_WORK_DIR}" "${RESULTS_DIR}" >/dev/null 2>&1 || true
}

container_exec_shell() {
    container_exec sh -c "$1"
}

container_exec_root_shell() {
    container_exec_root sh -c "$1"
}

sweep_unixbench_stale_containers() {
    local id
    while IFS= read -r id; do
        [[ -n "${id}" ]] || continue
        [[ "${id}" == "${UNIXBENCH_CONTAINER_NAME}" ]] && continue
        log "removing stale reference container: ${id}"
        containerd_cmd task kill -s SIGKILL "${id}" >/dev/null 2>&1 || true
        containerd_cmd task delete "${id}" >/dev/null 2>&1 || true
        containerd_cmd container rm "${id}" >/dev/null 2>&1 || true
        containerd_cmd snapshots rm "${UNIXBENCH_CONTAINERD_SNAPSHOTTER}" "${id}" >/dev/null 2>&1 || true
        containerd_cmd snapshots rm native "${id}" >/dev/null 2>&1 || true
    done < <(containerd_cmd containers ls -q 2>/dev/null | grep -E '^boostkit-unixbench-' || true)
}

start_unixbench_container() {
    require_containerd || return $?
    validate_unixbench_cpuset || return $?
    if containerd_cmd containers ls -q | grep -Fx -- "${UNIXBENCH_CONTAINER_NAME}" >/dev/null 2>&1; then
        log "ERROR: refusing to reuse existing container: ${UNIXBENCH_CONTAINER_NAME}"
        return 40
    fi
    sweep_unixbench_stale_containers
    prepare_unixbench_container_image || return $?
    prepare_unixbench_cpu_view || return $?
    local -a mounts=() envs=()
    mounts+=(
        --mount "type=bind,src=${PERF_WORK_DIR},dst=${PERF_WORK_DIR},options=rbind:rw"
        --mount "type=bind,src=${RESULTS_DIR},dst=${RESULTS_DIR},options=rbind:rw"
        --mount "type=bind,src=/etc/passwd,dst=/etc/passwd,options=rbind:ro"
        --mount "type=bind,src=/etc/group,dst=/etc/group,options=rbind:ro"
        --mount "type=bind,src=${UNIXBENCH_CONTAINER_DIR}/cpuinfo,dst=/proc/cpuinfo,options=rbind:ro"
        --mount "type=bind,src=${UNIXBENCH_CONTAINER_DIR}/online,dst=/sys/devices/system/cpu/online,options=rbind:ro"
    )
    if [[ -n "${PERF_PROXY:-}" ]]; then
        [[ -d "${UNIXBENCH_CA_ANCHORS_DIR}" ]] || {
            log "ERROR: proxy CA directory is missing: ${UNIXBENCH_CA_ANCHORS_DIR}"; return 30;
        }
        mounts+=(--mount "type=bind,src=${UNIXBENCH_CA_ANCHORS_DIR},dst=/etc/pki/ca-trust/source/anchors,options=rbind:ro")
        envs+=(--env "http_proxy=$(guest_proxy_value)" --env "https_proxy=$(guest_proxy_value)")
    fi
    envs+=(
        --env "TMPDIR=${TMPDIR}"
        --env "UB_RESULTDIR=${UB_RESULTDIR}"
        --env "UB_TMPDIR=${UB_TMPDIR}"
        --env "UB_OUTPUT_FILE_NAME=${UB_OUTPUT_FILE_NAME}"
    )
    log "starting private UnixBench container ${UNIXBENCH_CONTAINER_NAME} (${UNIXBENCH_VCPUS} CPUs pinned to ${UNIXBENCH_CPUSET}, $((UNIXBENCH_MEMORY_BYTES / 1024 / 1024 / 1024)) GiB memory limit, host network)"
    # containerd 1.6 (openEuler 24.03) does not expose every ctr run flag that
    # newer releases do, so probe the client instead of assuming support.
    local run_help
    run_help="$(containerd_cmd run --help 2>&1 || true)"
    local -a memory_args=() hostname_args=()
    if grep -q -- '--memory-limit' <<<"${run_help}"; then
        memory_args+=(--memory-limit "${UNIXBENCH_MEMORY_BYTES}")
    fi
    if grep -q -- '--hostname' <<<"${run_help}"; then
        hostname_args+=(--hostname unixbench)
    fi
    local -a run_args=(
        run --detach --null-io --net-host
        --snapshotter "${UNIXBENCH_CONTAINERD_SNAPSHOTTER}"
        "${hostname_args[@]}" --label "boostkit.unixbench.run-id=${PERF_RUN_ID}"
        "${memory_args[@]}"
        "${mounts[@]}" "${envs[@]}"
        "${UNIXBENCH_CONTAINER_IMAGE}" "${UNIXBENCH_CONTAINER_NAME}" sleep infinity
    )
    containerd_cmd "${run_args[@]}" >"${PERF_WORK_DIR}/containerd-run.log" 2>&1 || {
        log 'ERROR: containerd failed to start the reference container'
        sed 's/^/  /' "${PERF_WORK_DIR}/containerd-run.log" >&2 || true
        return 40
    }
    UNIXBENCH_CONTAINER_ID="${UNIXBENCH_CONTAINER_NAME}"
    save_unixbench_container_state
    if ! apply_unixbench_container_cpuset; then
        containerd_cmd task kill -s SIGKILL "${UNIXBENCH_CONTAINER_ID}" >/dev/null 2>&1 || true
        containerd_cmd task delete "${UNIXBENCH_CONTAINER_ID}" >/dev/null 2>&1 || true
        containerd_cmd container rm "${UNIXBENCH_CONTAINER_ID}" >/dev/null 2>&1 || true
        return 40
    fi
    if ! wait_for_unixbench_container; then
        log 'ERROR: reference container did not become ready'
        containerd_cmd task kill -s SIGKILL "${UNIXBENCH_CONTAINER_ID}" >/dev/null 2>&1 || true
        containerd_cmd task delete "${UNIXBENCH_CONTAINER_ID}" >/dev/null 2>&1 || true
        containerd_cmd container rm "${UNIXBENCH_CONTAINER_ID}" >/dev/null 2>&1 || true
        return 40
    fi
    if [[ -n "${PERF_PROXY:-}" ]]; then
        container_exec_root update-ca-trust extract || return 30
    fi
    if container_exec_root test -f /etc/yum.repos.d/openEuler.repo; then
        container_exec_root sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || return 30
    fi
    save_unixbench_container_state
    log "reference container is ready: ${UNIXBENCH_CONTAINER_NAME} (${UNIXBENCH_CONTAINER_IMAGE})"
}

check_unixbench_container() {
    load_unixbench_container_state
    [[ -n "${UNIXBENCH_CONTAINER_ID:-}" ]] || { log 'ERROR: reference container is unknown'; return 40; }
    container_running || {
        log "ERROR: managed UnixBench container is not running: ${UNIXBENCH_CONTAINER_ID}"; return 40
    }
    containerd_cmd tasks exec --exec-id "unixbench-check-$(date +%s%N)-$$" "${UNIXBENCH_CONTAINER_ID}" true >/dev/null 2>&1 || {
        log "ERROR: reference container is not reachable: ${UNIXBENCH_CONTAINER_ID}"; return 40
    }
    [[ "$(container_exec nproc)" == "${UNIXBENCH_VCPUS}" ]] || {
        log 'ERROR: reference container does not expose the expected vCPU count'; return 40
    }
    [[ "$(container_exec getconf _NPROCESSORS_ONLN)" == "${UNIXBENCH_VCPUS}" ]] || {
        log 'ERROR: reference container does not expose the expected CPU view'; return 40
    }
}

verify_unixbench_container_os() {
    local release version_id version
    release="$(container_exec cat /etc/os-release)" || {
        log 'ERROR: cannot read /etc/os-release inside the reference container'; return 30
    }
    version_id="$(printf '%s\n' "${release}" | sed -n 's/^VERSION_ID="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p')"
    version="$(printf '%s\n' "${release}" | sed -n 's/^VERSION="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p')"
    [[ "${version_id}" == "24.03" ]] || {
        log "ERROR: reference container is not openEuler 24.03 (VERSION_ID=${version_id:-unknown})"; return 30
    }
    log "reference container operating system: ${version:-openEuler ${version_id}}"
}

install_unixbench_container_packages() {
    log 'installing UnixBench build and runtime packages inside the reference container'
    container_exec_root dnf install -y --setopt=install_weak_deps=False \
        gcc make perl perl-Time-HiRes tar gzip coreutils findutils procps-ng \
        sed gawk grep util-linux || {
        log 'ERROR: container build dependencies failed'; return 30
    }
}

capture_unixbench_container_environment() {
    local output="${RESULTS_DIR}/container-environment.txt"
    {
        printf '# collected_at: %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
        printf '# host: %s\n' "$(uname -n)"
        printf '# host_arch: %s\n' "$(uname -m)"
        printf '# host_cpus: %s\n' "$(nproc)"
        printf '# host_cpu_online: %s\n' "$(cat /sys/devices/system/cpu/online 2>/dev/null || true)"
        printf '# container_name: %s\n' "${UNIXBENCH_CONTAINER_NAME}"
        printf '# container_image: %s\n' "${UNIXBENCH_CONTAINER_IMAGE}"
        printf '# cpuset: %s\n' "${UNIXBENCH_CPUSET}"
        printf '# memory_limit_bytes: %s\n' "${UNIXBENCH_MEMORY_BYTES}"
        printf '# --- container cpu view ---\n'
        printf 'getconf _NPROCESSORS_ONLN: %s\n' "$(container_exec getconf _NPROCESSORS_ONLN || true)"
        printf 'nproc: %s\n' "$(container_exec nproc || true)"
        printf 'cpuinfo processors: %s\n' "$(container_exec sh -c 'grep -c ^processor /proc/cpuinfo' || true)"
        printf '/sys/devices/system/cpu/online: %s\n' "$(container_exec cat /sys/devices/system/cpu/online || true)"
        printf '# --- containerd version ---\n'
        containerd_cmd version || true
        printf '# --- containerd task ---\n'
        containerd_cmd tasks ls || true
        printf '# --- contains ---\n'
        containerd_cmd containers ls || true
        printf '# --- container os-release ---\n'
        container_exec cat /etc/os-release || true
        printf '# --- container lscpu ---\n'
        container_exec lscpu 2>/dev/null || container_exec sh -c 'grep -m1 "model name" /proc/cpuinfo' || true
        printf '# --- container meminfo ---\n'
        container_exec sh -c 'grep -E "MemTotal|HugePages" /proc/meminfo' || true
        printf '# --- container cgroup ---\n'
        container_exec sh -c 'cat /proc/self/cgroup; cat /sys/fs/cgroup/cpuset.cpus.effective 2>/dev/null || cat /sys/fs/cgroup/cpuset/cpuset.cpus 2>/dev/null || true; cat /sys/fs/cgroup/memory.max 2>/dev/null || cat /sys/fs/cgroup/memory/memory.limit_in_bytes 2>/dev/null || true' || true
        printf '# --- container limits (host cgroup view) ---\n'
        local limit_dir=''
        if limit_dir="$(container_cgroup_dir 2>/dev/null)"; then
            printf 'cpuset.cpus: %s\n' "$(unixbench_sudo cat "${limit_dir}/cpuset.cpus" 2>/dev/null || true)"
            printf 'cpuset.mems: %s\n' "$(unixbench_sudo cat "${limit_dir}/cpuset.mems" 2>/dev/null || true)"
            printf 'memory.max: %s\n' "$(unixbench_sudo cat "${limit_dir}/memory.max" 2>/dev/null || true)"
        fi
        if limit_dir="$(container_memory_dir 2>/dev/null)"; then
            printf 'memory.limit_in_bytes: %s\n' "$(unixbench_sudo cat "${limit_dir}/memory.limit_in_bytes" 2>/dev/null || true)"
        fi
    } > "${output}"
    log "captured reference container environment evidence: ${output}"
}

stop_unixbench_container() {
    load_unixbench_container_state
    local id="${UNIXBENCH_CONTAINER_ID:-}"
    if [[ -n "${id}" ]]; then
        container_chown_host_paths
        containerd_cmd task kill -s SIGKILL "${id}" >/dev/null 2>&1 || true
        containerd_cmd task delete "${id}" >/dev/null 2>&1 || true
        containerd_cmd container rm "${id}" >/dev/null 2>&1 || true
        containerd_cmd snapshots rm "${UNIXBENCH_CONTAINERD_SNAPSHOTTER}" "${id}" >/dev/null 2>&1 || true
        containerd_cmd snapshots rm native "${id}" >/dev/null 2>&1 || true
    fi
    rm -f "${UNIXBENCH_CONTAINER_STATE_FILE}"
    log "reference container ${id:-${UNIXBENCH_CONTAINER_NAME}} stopped and removed"
    if [[ "${UNIXBENCH_CONTAINERD_SOCKET}" == "${UNIXBENCH_PRIVATE_CONTAINERD_SOCKET}" ]]; then
        stop_private_containerd || return $?
    fi
}
