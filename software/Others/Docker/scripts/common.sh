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
# The benchmark runs inside a docker container, never in a KVM VM.
UNIXBENCH_IMAGE_ARCHIVE_DIR="${UNIXBENCH_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
UNIXBENCH_CA_ANCHORS_DIR="${UNIXBENCH_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
UNIXBENCH_DOCKER_BIN="${UNIXBENCH_DOCKER_BIN:-docker}"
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
    UNIXBENCH_CONTAINER_DIR="${PERF_WORK_DIR}/docker"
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
# provide passwordless sudo for the docker CLI.
unixbench_sudo() {
    if [[ "$(id -u)" -eq 0 ]]; then
        "$@"
    else
        sudo -n "$@"
    fi
}

docker_cmd() {
    unixbench_sudo "${UNIXBENCH_DOCKER_BIN}" "$@"
}

# The container shares the host network, so the host proxy value is used as-is.
guest_proxy_value() {
    printf '%s\n' "${PERF_PROXY:-}"
}

diagnose_docker_runtime() {
    local name
    log 'docker runtime diagnostics:'
    for name in docker dockerd containerd runc xz tar python3 systemctl dnf; do
        log "  which ${name}: $(command -v "${name}" 2>/dev/null || printf 'missing')"
    done
    log "  passwordless sudo: $(unixbench_sudo true >/dev/null 2>&1 && printf 'ok' || printf 'denied')"
    log "  docker socket: $(unixbench_sudo ls -l /var/run/docker.sock 2>&1 | tr '\n' ' ')"
    log "  docker version: $(docker_cmd --version 2>&1 || true)"
    log "  docker info: $(docker_cmd info --format '{{.ServerVersion}} {{.Driver}}' 2>&1 | tr '\n' ' ' || true)"
    log "  service state: docker=$(systemctl is-active docker 2>&1 || true)"
    log "  processes: $(ps -eo comm,args 2>/dev/null | grep -E 'dockerd|containerd' | grep -v grep | tr '\n' ';' || true)"
}

require_docker() {
    local name
    for name in "${UNIXBENCH_DOCKER_BIN}" xz tar python3 awk sed grep sha256sum; do
        command -v "${name}" >/dev/null 2>&1 || {
            log "ERROR: required host command is missing: ${name}"
            diagnose_docker_runtime
            return 30
        }
    done
    docker_cmd version --format '{{.Server.Version}}' >/dev/null 2>&1 || {
        log 'ERROR: cannot talk to the docker daemon (passwordless sudo for docker is required)'
        diagnose_docker_runtime
        return 30
    }
    docker_cmd info >/dev/null 2>&1 || {
        log 'ERROR: docker daemon is not usable'
        diagnose_docker_runtime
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
        printf 'UNIXBENCH_CPUSET=%q\n' "${UNIXBENCH_CPUSET}"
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

# Load the official openEuler docker archive into docker. The archive carries the
# docker RepoTags, so the manifest is the source of truth for both the image
# reference and its architecture.
prepare_unixbench_container_image() {
    local archive_name="openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    local archive checksum expected actual image_tar manifest config_path image_ref image_arch tag loaded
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
        log "decompressing ${archive_name} for the docker image store"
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
    if ! docker_cmd image inspect "${image_ref}" >/dev/null 2>&1; then
        log "loading ${image_ref} (${image_arch}) into docker"
        docker_cmd load -i "${image_tar}" >"${PERF_WORK_DIR}/docker-load.log" 2>&1 || {
            log 'ERROR: docker rejected the openEuler image archive'
            sed 's/^/  /' "${PERF_WORK_DIR}/docker-load.log" >&2 || true
            return 30
        }
    fi
    # docker load keeps the archive tags, but some archives use full references.
    tag="${image_ref##*/}"
    loaded=''
    while IFS= read -r candidate; do
        case "${candidate}" in
            "${image_ref}"|"${tag}"|"docker.io/library/${tag}") loaded="${candidate}"; break ;;
        esac
    done < <(docker_cmd images --format '{{.Repository}}:{{.Tag}}' 2>/dev/null || true)
    [[ -n "${loaded}" ]] || {
        log "ERROR: image ${image_ref} is not present in docker"; return 30;
    }
    UNIXBENCH_CONTAINER_IMAGE="${loaded}"
    rm -f "${image_tar}"
    log "openEuler container image is ready: ${UNIXBENCH_CONTAINER_IMAGE}"
}

container_running() {
    [[ -n "${UNIXBENCH_CONTAINER_ID:-}" ]] || return 1
    [[ "$(docker_cmd inspect -f '{{.State.Running}}' "${UNIXBENCH_CONTAINER_ID}" 2>/dev/null || true)" == true ]]
}

docker_container_pid() {
    docker_cmd inspect -f '{{.State.Pid}}' "${UNIXBENCH_CONTAINER_ID}" 2>/dev/null || true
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
# (getconf) and /proc/cpuinfo, and neither the docker cpuset nor taskset affects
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

docker_cgroup_dir() {
    local pid cg
    pid="$(docker_container_pid)"
    [[ -n "${pid}" && "${pid}" != 0 ]] || return 1
    cg="$(awk -F: '$1 == "0" {print $3}' "/proc/${pid}/cgroup")"
    if [[ -n "${cg}" ]]; then
        printf '/sys/fs/cgroup%s\n' "${cg}"
        return 0
    fi
    cg="$(awk -F: '$2 ~ /(^|,)cpuset(,|$)/ {print $3}' "/proc/${pid}/cgroup")"
    [[ -n "${cg}" ]] || return 1
    printf '/sys/fs/cgroup/cpuset%s\n' "${cg}"
}

# cgroup v1 exposes the memory controller in a separate hierarchy, so the memory
# limit lives in /sys/fs/cgroup/memory/<path>/memory.limit_in_bytes there.
docker_memory_dir() {
    local pid cg
    pid="$(docker_container_pid)"
    [[ -n "${pid}" && "${pid}" != 0 ]] || return 1
    cg="$(awk -F: '$2 ~ /(^|,)memory(,|$)/ {print $3; exit}' "/proc/${pid}/cgroup")"
    [[ -n "${cg}" ]] || return 1
    printf '/sys/fs/cgroup/memory%s\n' "${cg}"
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
    docker_cmd exec -u "$(id -u):$(id -g)" "${UNIXBENCH_CONTAINER_ID}" "$@"
}

container_exec_root() {
    docker_cmd exec -u 0 "${UNIXBENCH_CONTAINER_ID}" "$@"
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
        docker_cmd rm -f "${id}" >/dev/null 2>&1 || true
    done < <(docker_cmd ps -a --format '{{.Names}}' 2>/dev/null | grep -E '^boostkit-unixbench-' || true)
}

start_unixbench_container() {
    require_docker || return $?
    validate_unixbench_cpuset || return $?
    if docker_cmd container inspect "${UNIXBENCH_CONTAINER_NAME}" >/dev/null 2>&1; then
        log "ERROR: refusing to reuse existing container: ${UNIXBENCH_CONTAINER_NAME}"
        return 40
    fi
    sweep_unixbench_stale_containers
    prepare_unixbench_container_image || return $?
    prepare_unixbench_cpu_view || return $?
    local mems
    mems="$(unixbench_cpuset_mems)"
    local -a mounts=() envs=()
    mounts+=(
        -v "${PERF_WORK_DIR}:${PERF_WORK_DIR}"
        -v "${RESULTS_DIR}:${RESULTS_DIR}"
        -v "/etc/passwd:/etc/passwd:ro"
        -v "/etc/group:/etc/group:ro"
        -v "${UNIXBENCH_CONTAINER_DIR}/cpuinfo:/proc/cpuinfo:ro"
        -v "${UNIXBENCH_CONTAINER_DIR}/online:/sys/devices/system/cpu/online:ro"
    )
    if [[ -n "${PERF_PROXY:-}" ]]; then
        [[ -d "${UNIXBENCH_CA_ANCHORS_DIR}" ]] || {
            log "ERROR: proxy CA directory is missing: ${UNIXBENCH_CA_ANCHORS_DIR}"; return 30;
        }
        mounts+=(-v "${UNIXBENCH_CA_ANCHORS_DIR}:/etc/pki/ca-trust/source/anchors:ro")
        envs+=(-e "http_proxy=$(guest_proxy_value)" -e "https_proxy=$(guest_proxy_value)")
    fi
    envs+=(
        -e "TMPDIR=${TMPDIR}"
        -e "UB_RESULTDIR=${UB_RESULTDIR}"
        -e "UB_TMPDIR=${UB_TMPDIR}"
        -e "UB_OUTPUT_FILE_NAME=${UB_OUTPUT_FILE_NAME}"
    )
    log "starting private UnixBench container ${UNIXBENCH_CONTAINER_NAME} (${UNIXBENCH_VCPUS} CPUs pinned to ${UNIXBENCH_CPUSET}, $((UNIXBENCH_MEMORY_BYTES / 1024 / 1024 / 1024)) GiB memory limit, host network)"
    local -a run_args=(
        run -d --name "${UNIXBENCH_CONTAINER_NAME}" --hostname unixbench
        --cpuset-cpus "${UNIXBENCH_CPUSET}"
        --memory "${UNIXBENCH_MEMORY_BYTES}"
        --network host
        --label "boostkit.unixbench.run-id=${PERF_RUN_ID}"
    )
    if [[ -n "${mems}" ]]; then
        run_args+=(--cpuset-mems "${mems}")
    fi
    run_args+=("${mounts[@]}" "${envs[@]}" "${UNIXBENCH_CONTAINER_IMAGE}" sleep infinity)
    docker_cmd "${run_args[@]}" >"${PERF_WORK_DIR}/docker-run.log" 2>&1 || {
        log 'ERROR: docker failed to start the reference container'
        sed 's/^/  /' "${PERF_WORK_DIR}/docker-run.log" >&2 || true
        return 40
    }
    UNIXBENCH_CONTAINER_ID="${UNIXBENCH_CONTAINER_NAME}"
    save_unixbench_container_state
    local actual_memory actual_cpuset
    actual_memory="$(docker_cmd inspect -f '{{.HostConfig.Memory}}' "${UNIXBENCH_CONTAINER_ID}" 2>/dev/null || true)"
    actual_cpuset="$(docker_cmd inspect -f '{{.HostConfig.CpusetCpus}}' "${UNIXBENCH_CONTAINER_ID}" 2>/dev/null || true)"
    if [[ "${actual_memory}" != "${UNIXBENCH_MEMORY_BYTES}" || "${actual_cpuset}" != "${UNIXBENCH_CPUSET}" ]]; then
        log "ERROR: docker did not apply the reference limits (memory=${actual_memory:-unknown} cpuset=${actual_cpuset:-unknown})"
        docker_cmd rm -f "${UNIXBENCH_CONTAINER_ID}" >/dev/null 2>&1 || true
        return 40
    fi
    if ! wait_for_unixbench_container; then
        log 'ERROR: reference container did not become ready'
        docker_cmd inspect -f 'status={{.State.Status}} exit={{.State.ExitCode}} error={{.State.Error}}' "${UNIXBENCH_CONTAINER_ID}" 2>&1 | sed 's/^/  /' || true
        docker_cmd logs --tail 20 "${UNIXBENCH_CONTAINER_ID}" 2>&1 | sed 's/^/  /' || true
        docker_cmd rm -f "${UNIXBENCH_CONTAINER_ID}" >/dev/null 2>&1 || true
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
    docker_cmd exec -u 0 "${UNIXBENCH_CONTAINER_ID}" true >/dev/null 2>&1 || {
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
        printf '# --- docker version ---\n'
        docker_cmd version 2>&1 || true
        printf '# --- docker container ---\n'
        docker_cmd inspect -f 'Name={{.Name}} Image={{.Config.Image}} CpusetCpus={{.HostConfig.CpusetCpus}} CpusetMems={{.HostConfig.CpusetMems}} Memory={{.HostConfig.Memory}} Pid={{.State.Pid}}' "${UNIXBENCH_CONTAINER_ID}" 2>&1 || true
        printf '# --- container os-release ---\n'
        container_exec cat /etc/os-release || true
        printf '# --- container lscpu ---\n'
        container_exec lscpu 2>/dev/null || container_exec sh -c 'grep -m1 "model name" /proc/cpuinfo' || true
        printf '# --- container meminfo ---\n'
        container_exec sh -c 'grep -E "MemTotal|HugePages" /proc/meminfo' || true
        printf '# --- container cgroup ---\n'
        container_exec sh -c 'cat /proc/self/cgroup' || true
        printf '# --- container limits (host cgroup view) ---\n'
        local limit_dir=''
        if limit_dir="$(docker_cgroup_dir 2>/dev/null)"; then
            printf 'cpuset.cpus: %s\n' "$(unixbench_sudo cat "${limit_dir}/cpuset.cpus" 2>/dev/null || true)"
            printf 'cpuset.mems: %s\n' "$(unixbench_sudo cat "${limit_dir}/cpuset.mems" 2>/dev/null || true)"
            printf 'memory.max: %s\n' "$(unixbench_sudo cat "${limit_dir}/memory.max" 2>/dev/null || true)"
        fi
        if limit_dir="$(docker_memory_dir 2>/dev/null)"; then
            printf 'memory.limit_in_bytes: %s\n' "$(unixbench_sudo cat "${limit_dir}/memory.limit_in_bytes" 2>/dev/null || true)"
        fi
    } > "${output}"
    log "captured reference container environment evidence: ${output}"
}

stop_unixbench_container() {
    load_unixbench_container_state
    local id="${UNIXBENCH_CONTAINER_ID:-}"
    if [[ -n "${id}" ]]; then
        docker_cmd rm -f "${id}" >/dev/null 2>&1 || true
    fi
    rm -f "${UNIXBENCH_CONTAINER_STATE_FILE}"
    log "reference container ${id:-${UNIXBENCH_CONTAINER_NAME}} stopped and removed"
}
