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
# The benchmark runs inside a single-node k3s pod, never in a KVM VM or docker.
UNIXBENCH_IMAGE_ARCHIVE_DIR="${UNIXBENCH_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
UNIXBENCH_CA_ANCHORS_DIR="${UNIXBENCH_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
UNIXBENCH_K3S_VERSION="${UNIXBENCH_K3S_VERSION:-v1.32.13+k3s1}"
UNIXBENCH_K3S_CACHE_DIR="${UNIXBENCH_K3S_CACHE_DIR:-/home/runner/software/k3s}"
# sha256 of the k3s / k3s-arm64 assets published for UNIXBENCH_K3S_VERSION.
UNIXBENCH_K3S_SHA256_X86_64="4aaf9825a92dc885856baab578f18e1881e8d381d42578bcbdabd5d7b7285865"
UNIXBENCH_K3S_SHA256_AARCH64="66b5f9991fe6973169b3eb6e2200022474bb7242d702ada825fa467991717d3a"
UNIXBENCH_K3S_BIN_OVERRIDE="${UNIXBENCH_K3S_BIN:-}"
UNIXBENCH_K3S_BIN=""
UNIXBENCH_KUBELET_ARGS="${UNIXBENCH_KUBELET_ARGS:-}"
UNIXBENCH_POD_MANIFEST_DIR="${UNIXBENCH_POD_MANIFEST_DIR:-}"
UNIXBENCH_K3S_NODE_NAME="${UNIXBENCH_K3S_NODE_NAME:-boostkit-kubernetes}"
UNIXBENCH_VCPUS="${UNIXBENCH_VCPUS:-32}"
UNIXBENCH_MEMORY_BYTES="${UNIXBENCH_MEMORY_BYTES:-68719476736}"
UNIXBENCH_CPUSET="${UNIXBENCH_CPUSET:-}"
UNIXBENCH_POD_NAME=""
UNIXBENCH_POD_IMAGE=""
UNIXBENCH_POD_UID=""
UNIXBENCH_K3S_DIR=""
UNIXBENCH_K3S_DATA_DIR=""
UNIXBENCH_K3S_KUBECONFIG=""
UNIXBENCH_K3S_SERVER_LOG=""
UNIXBENCH_K3S_PID_FILE=""
UNIXBENCH_POD_MANIFEST=""
UNIXBENCH_K3S_STATE_FILE=""
UNIXBENCH_CONTAINER_DIR=""
CONTAINER_SOURCE_DIR=""
CONTAINER_RUN_DIR=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

log() { printf '[kubernetes] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"; }

# Kubernetes object names are RFC 1123 subdomains: lower case, digits, '-' and
# '.', and both ends alphanumeric (the architecture contains "_" and the run ID
# may contain upper case letters).
sanitize_k8s_name() {
    local value="${1,,}"
    value="${value//[^a-z0-9.-]/-}"
    while [[ "${value}" == -* ]]; do value="${value#-}"; done
    while [[ "${value}" == *- ]]; do value="${value%-}"; done
    printf '%s\n' "${value}"
}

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
    UNIXBENCH_POD_NAME="boostkit-unixbench-$(sanitize_k8s_name "${EXPECTED_ARCH}")-$(sanitize_k8s_name "${PERF_RUN_ID}")"
    UNIXBENCH_K3S_STATE_FILE="${PERF_WORK_DIR}/container-state.env"
    UNIXBENCH_K3S_DIR="${PERF_WORK_DIR}/k3s"
    UNIXBENCH_K3S_DATA_DIR="${UNIXBENCH_K3S_DIR}/data"
    UNIXBENCH_K3S_KUBECONFIG="${UNIXBENCH_K3S_DIR}/kubeconfig"
    UNIXBENCH_K3S_SERVER_LOG="${UNIXBENCH_K3S_DIR}/server.log"
    UNIXBENCH_K3S_PID_FILE="${UNIXBENCH_K3S_DIR}/server.pid"
    UNIXBENCH_POD_MANIFEST_DIR="${UNIXBENCH_POD_MANIFEST_DIR:-${UNIXBENCH_K3S_DIR}/manifests}"
    UNIXBENCH_POD_MANIFEST="${UNIXBENCH_POD_MANIFEST_DIR}/unixbench-pod.yaml"
    UNIXBENCH_CONTAINER_DIR="${UNIXBENCH_K3S_DIR}"
    CONTAINER_SOURCE_DIR="${PERF_WORK_DIR}/byte-unixbench-6.0.1"
    CONTAINER_RUN_DIR="${CONTAINER_SOURCE_DIR}/UnixBench"
    UNIXBENCH_MEMORY_GIB=$((UNIXBENCH_MEMORY_BYTES / 1024 / 1024 / 1024))
    if [[ -z "${UNIXBENCH_CPUSET}" ]]; then
        resolve_unixbench_cpuset || return 20
    fi
    # Deterministic binary path so every stage (build/start/test/stop) finds the
    # same k3s; prepare_k3s_binary() only downloads when the path is missing.
    UNIXBENCH_K3S_BIN="${UNIXBENCH_K3S_BIN_OVERRIDE:-${UNIXBENCH_K3S_CACHE_DIR}/${UNIXBENCH_K3S_VERSION}/k3s-${EXPECTED_ARCH}}"
    # When the shared cache is read-only for the runner user, the build stage
    # installs k3s into the per-run workspace.  Later stages run in a fresh
    # shell, so resolve that same fallback path again instead of reporting a
    # missing pod because kubectl could not start.
    if [[ -z "${UNIXBENCH_K3S_BIN_OVERRIDE:-}" && ! -x "${UNIXBENCH_K3S_BIN}" &&
          -x "${PERF_WORK_DIR}/k3s-bin/k3s" ]]; then
        UNIXBENCH_K3S_BIN="${PERF_WORK_DIR}/k3s-bin/k3s"
    fi
    PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-${RESULTS_DIR}/actual-version.txt}"
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR PERF_WORK_DIR
    export PERF_ACTUAL_VERSION_FILE TMPDIR UB_RESULTDIR UB_TMPDIR UB_OUTPUT_FILE_NAME
    export UNIXBENCH_POD_NAME UNIXBENCH_K3S_STATE_FILE UNIXBENCH_K3S_DIR UNIXBENCH_K3S_DATA_DIR
    export UNIXBENCH_K3S_KUBECONFIG UNIXBENCH_K3S_SERVER_LOG UNIXBENCH_K3S_PID_FILE
    export UNIXBENCH_POD_MANIFEST_DIR UNIXBENCH_POD_MANIFEST UNIXBENCH_CONTAINER_DIR
    export CONTAINER_SOURCE_DIR CONTAINER_RUN_DIR UNIXBENCH_CPUSET UNIXBENCH_MEMORY_BYTES
    export UNIXBENCH_VCPUS UNIXBENCH_MEMORY_GIB UNIXBENCH_K3S_BIN UNIXBENCH_K3S_VERSION
    export UNIXBENCH_K3S_NODE_NAME UNIXBENCH_KUBELET_ARGS
}

initialize_runtime() {
    configure_runtime_paths || return $?
    mkdir -p "${RESULTS_DIR}" "${PERF_WORK_DIR}" "${TMPDIR}" "${UB_RESULTDIR}" "${UB_TMPDIR}" \
        "${UNIXBENCH_CONTAINER_DIR}" "${UNIXBENCH_POD_MANIFEST_DIR}"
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

# k3s, its containerd socket and the kubelet must run as root; the Blue runners
# provide passwordless sudo for the runner user.
unixbench_sudo() {
    if [[ "$(id -u)" -eq 0 ]]; then
        "$@"
    else
        sudo -n "$@"
    fi
}

k3s_cmd() {
    ( cd / && unixbench_sudo "${UNIXBENCH_K3S_BIN}" "$@" )
}

k3s_kubectl() {
    ( cd / && unixbench_sudo "${UNIXBENCH_K3S_BIN}" kubectl --request-timeout=60s --kubeconfig "${UNIXBENCH_K3S_KUBECONFIG}" "$@" )
}

k3s_ctr() {
    if [[ "$(id -u)" -eq 0 ]]; then
        ( cd / && timeout -k 10 180 "${UNIXBENCH_K3S_BIN}" ctr "$@" )
    else
        ( cd / && timeout -k 10 180 sudo -n "${UNIXBENCH_K3S_BIN}" ctr "$@" )
    fi
}

# Registry pulls must see the proxy; sudo would otherwise drop the proxy
# variables, so pass them explicitly.
k3s_ctr_proxy() {
    if [[ -n "${PERF_PROXY:-}" ]]; then
        if [[ "$(id -u)" -eq 0 ]]; then
            ( cd / && timeout -k 10 180 env http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" \
                "${UNIXBENCH_K3S_BIN}" ctr "$@" )
        else
            ( cd / && timeout -k 10 180 sudo -n env http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" \
                "${UNIXBENCH_K3S_BIN}" ctr "$@" )
        fi
    else
        k3s_ctr "$@"
    fi
}

# The pod shares the host network, so the host proxy value is used as-is.
guest_proxy_value() {
    printf '%s\n' "${PERF_PROXY:-}"
}

k3s_asset_name() {
    case "${EXPECTED_ARCH}" in
        x86_64) printf 'k3s\n' ;;
        aarch64) printf 'k3s-arm64\n' ;;
    esac
}

k3s_sha256() {
    case "${EXPECTED_ARCH}" in
        x86_64) printf '%s\n' "${UNIXBENCH_K3S_SHA256_X86_64}" ;;
        aarch64) printf '%s\n' "${UNIXBENCH_K3S_SHA256_AARCH64}" ;;
    esac
}

diagnose_kubernetes_runtime() {
    local name
    log 'k3s runtime diagnostics:'
    for name in k3s kubectl xz tar python3 systemctl dnf curl; do
        log "  which ${name}: $(command -v "${name}" 2>/dev/null || printf 'missing')"
    done
    log "  k3s binary: ${UNIXBENCH_K3S_BIN} ($([[ -x "${UNIXBENCH_K3S_BIN}" ]] && printf 'present' || printf 'missing'))"
    log "  passwordless sudo: $(unixbench_sudo true >/dev/null 2>&1 && printf 'ok' || printf 'denied')"
    log "  cgroup: $(stat -fc %T /sys/fs/cgroup 2>/dev/null || true); root cgroup: $(cat /proc/self/cgroup 2>/dev/null | tr '\n' ' ')"
    log "  systemd k3s: $(systemctl is-active k3s 2>&1 || true)"
    log "  port 6443: $(ss -lnt 2>/dev/null | grep -c ':6443 ' || true) listener(s)"
    log "  processes: $(ps -eo comm,args 2>/dev/null | grep -E 'k3s|containerd' | grep -v grep | tr '\n' ';' || true)"
    if [[ -s "${UNIXBENCH_K3S_SERVER_LOG}" ]]; then
        log '  last server log lines:'
        tail -n 20 "${UNIXBENCH_K3S_SERVER_LOG}" 2>/dev/null | sed 's/^/    /' || true
    fi
}

require_kubernetes() {
    local name
    for name in xz tar python3 awk sed grep sha256sum; do
        command -v "${name}" >/dev/null 2>&1 || {
            log "ERROR: required host command is missing: ${name}"
            diagnose_kubernetes_runtime
            return 30
        }
    done
    unixbench_sudo true >/dev/null 2>&1 || {
        log 'ERROR: passwordless sudo is required to run the private k3s cluster'
        diagnose_kubernetes_runtime
        return 30
    }
    return 0
}

# Download and verify k3s once, then reuse the runner cache. The cache keeps the
# binary next to the published sha256 so later runs never touch the network.
prepare_k3s_binary() {
    local asset expected actual tmp
    asset="$(k3s_asset_name)"
    expected="$(k3s_sha256)"
    if [[ -x "${UNIXBENCH_K3S_BIN}" ]]; then
        actual="$(sha256sum "${UNIXBENCH_K3S_BIN}" 2>/dev/null || true)"
        if [[ "${actual%% *}" == "${expected}" ]]; then
            log "using cached k3s binary: ${UNIXBENCH_K3S_BIN}"
            return 0
        fi
        log "ERROR: cached k3s binary checksum mismatch: ${UNIXBENCH_K3S_BIN}"
        return 30
    fi
    tmp="${PERF_WORK_DIR}/${asset}.part"
    local k3s_url k3s_proxy_url
    k3s_url="https://github.com/k3s-io/k3s/releases/download/${UNIXBENCH_K3S_VERSION//+/%2B}/${asset}"
    k3s_proxy_url="https://gh-proxy.test.osinfra.cn/${k3s_url}"
    log "downloading k3s ${UNIXBENCH_K3S_VERSION} (${EXPECTED_ARCH})"
    if with_network_proxy curl -fL --retry 0 --connect-timeout 15 --max-time 60 \
        -o "${tmp}" "${k3s_url}"; then
        :
    elif with_network_proxy curl -fL --retry 2 --connect-timeout 30 --max-time 300 \
        -o "${tmp}" "${k3s_proxy_url}"; then
        :
    else
        log 'ERROR: unable to download the k3s binary'; rm -f "${tmp}"; return 30
    fi
    actual="$(sha256sum "${tmp}")"
    if [[ "${actual%% *}" != "${expected}" ]]; then
        log "ERROR: k3s checksum mismatch (expected ${expected}, got ${actual%% *})"
        rm -f "${tmp}"
        return 30
    fi
    if ! install -m 0755 "${tmp}" "${UNIXBENCH_K3S_BIN}" 2>/dev/null; then
        if ! unixbench_sudo install -m 0755 "${tmp}" "${UNIXBENCH_K3S_BIN}"; then
            # Blue x86_64 runners keep /home/runner/software read-only for the
            # runner user. Fall back to the per-run disposable workspace, which
            # k3s is allowed to execute from.
            mkdir -p "${PERF_WORK_DIR}/k3s-bin" || { rm -f "${tmp}"; return 30; }
            install -m 0755 "${tmp}" "${PERF_WORK_DIR}/k3s-bin/k3s" || {
                log "ERROR: cannot install k3s into ${PERF_WORK_DIR}/k3s-bin/k3s"
                rm -f "${tmp}"
                return 30
            }
            UNIXBENCH_K3S_BIN="${PERF_WORK_DIR}/k3s-bin/k3s"
        fi
    fi
    printf '%s  %s\n' "${expected}" "$(basename "${UNIXBENCH_K3S_BIN}")" | \
        unixbench_sudo tee "${UNIXBENCH_K3S_BIN}.sha256sum" >/dev/null || true
    rm -f "${tmp}"
    log "k3s binary is ready: ${UNIXBENCH_K3S_BIN}"
}

verify_k3s_version() {
    local version
    version="$(k3s_cmd --version 2>/dev/null || true)"
    [[ -n "${version}" ]] || { log 'ERROR: k3s --version failed'; return 30; }
    if [[ "${version}" != *"${UNIXBENCH_K3S_VERSION}"* ]]; then
        log "ERROR: k3s reports '${version}', expected ${UNIXBENCH_K3S_VERSION}"
        return 30
    fi
    log "k3s version: ${version}"
}

k3s_server_args() {
    local -a args=(
        server
        --data-dir "${UNIXBENCH_K3S_DATA_DIR}"
        --write-kubeconfig "${UNIXBENCH_K3S_KUBECONFIG}"
        --node-name "${UNIXBENCH_K3S_NODE_NAME}"
        --disable traefik,servicelb,metrics-server,local-storage,coredns
        --flannel-backend=none
        --disable-network-policy
        --disable-kube-proxy
        --kubelet-arg=cpu-manager-policy=static
        --kubelet-arg=topology-manager-policy=single-numa-node
        --kubelet-arg=topology-manager-scope=pod
        --kubelet-arg=reserved-cpus=0-1
        --kubelet-arg=fail-swap-on=false
    )
    local extra
    for extra in ${UNIXBENCH_KUBELET_ARGS}; do
        args+=("--kubelet-arg=${extra}")
    done
    printf '%s\n' "${args[@]}"
}

k3s_pid() {
    [[ -s "${UNIXBENCH_K3S_PID_FILE}" ]] || return 1
    tr -dc '0-9' < "${UNIXBENCH_K3S_PID_FILE}" 2>/dev/null
}

k3s_running() {
    local pid
    pid="$(k3s_pid)" || return 1
    [[ -n "${pid}" ]] || return 1
    ps -p "${pid}" >/dev/null 2>&1
}

start_k3s_server() {
    local launcher="${UNIXBENCH_K3S_DIR}/start-server.sh"
    local attempt ready=0 pid
    if k3s_running; then
        log "reusing running private k3s server (pid $(k3s_pid))"
    else
        prepare_k3s_binary || return $?
        verify_k3s_version || return $?
        mkdir -p "${UNIXBENCH_K3S_DIR}"
        cat > "${launcher}" <<'LAUNCHER'
#!/usr/bin/env bash
set -euo pipefail
pid_file="$1"
log_file="$2"
shift 2
# k3s looks helpers up relative to the working directory, so never inherit the
# caller's directory; the k3s data-dir is always passed as an absolute path.
cd /
printf '%s\n' "$$" > "${pid_file}"
exec "$@" >> "${log_file}" 2>&1
LAUNCHER
        chmod +x "${launcher}"
        local -a server_args=()
        mapfile -t server_args < <(k3s_server_args)
        log "starting a private single-node k3s server ${UNIXBENCH_K3S_VERSION} (node ${UNIXBENCH_K3S_NODE_NAME})"
        # Redirect at the caller as well: the sudo monitor stays alive for the
        # lifetime of the server and would otherwise hold the framework's
        # stdout pipe open, so the build stage would hang after it has returned.
        unixbench_sudo bash "${launcher}" "${UNIXBENCH_K3S_PID_FILE}" "${UNIXBENCH_K3S_SERVER_LOG}" \
            "${UNIXBENCH_K3S_BIN}" "${server_args[@]}" </dev/null >>"${UNIXBENCH_K3S_SERVER_LOG}" 2>&1 &
    fi
    for attempt in $(seq 1 60); do
        pid="$(k3s_pid || true)"
        if [[ -n "${pid}" ]] && ! ps -p "${pid}" >/dev/null 2>&1; then
            log 'ERROR: k3s server exited during startup'
            tail -n 40 "${UNIXBENCH_K3S_SERVER_LOG}" 2>/dev/null | sed 's/^/  /' || true
            return 30
        fi
        if [[ -z "${pid}" && "${attempt}" -gt 6 ]]; then
            log 'ERROR: k3s server did not start within 30s'
            tail -n 40 "${UNIXBENCH_K3S_SERVER_LOG}" 2>/dev/null | sed 's/^/  /' || true
            return 30
        fi
        if k3s_kubectl get --raw /readyz >/dev/null 2>&1; then
            ready=1
            break
        fi
        sleep 5
    done
    if [[ "${ready}" -ne 1 ]]; then
        log 'ERROR: k3s API server did not become ready within 300s'
        tail -n 40 "${UNIXBENCH_K3S_SERVER_LOG}" 2>/dev/null | sed 's/^/  /' || true
        return 30
    fi
    for attempt in $(seq 1 30); do
        if k3s_kubectl get node "${UNIXBENCH_K3S_NODE_NAME}" >/dev/null 2>&1; then
            break
        fi
        sleep 2
    done
    pid="$(k3s_pid || true)"
    log "private k3s server is ready (pid ${pid:-unknown}, kubeconfig ${UNIXBENCH_K3S_KUBECONFIG})"
}

stop_k3s_server() {
    local pid attempt
    pid="$(k3s_pid || true)"
    if [[ -n "${pid}" ]] && ps -p "${pid}" >/dev/null 2>&1; then
        log "stopping private k3s server (pid ${pid})"
        unixbench_sudo kill -TERM "${pid}" >/dev/null 2>&1 || true
        for attempt in $(seq 1 30); do
            ps -p "${pid}" >/dev/null 2>&1 || break
            sleep 2
        done
        if ps -p "${pid}" >/dev/null 2>&1; then
            log "WARN: k3s server ${pid} ignored SIGTERM, sending SIGKILL"
            unixbench_sudo kill -KILL "${pid}" >/dev/null 2>&1 || true
        fi
    fi
    rm -f "${UNIXBENCH_K3S_PID_FILE}"
    # Design: the private data-dir (and kubeconfig) never outlives the run.
    if [[ -d "${UNIXBENCH_K3S_DIR}" ]]; then
        unixbench_sudo rm -rf "${UNIXBENCH_K3S_DIR}" 2>/dev/null || true
    fi
    log 'private k3s server stopped and data-dir removed'
}

validate_unixbench_cpu_view() {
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
        log "ERROR: reference CPU view ${UNIXBENCH_CPUSET} is not online on this host (${status})"
        return 30
    fi
    return 0
}

load_unixbench_pod_state() {
    [[ -f "${UNIXBENCH_K3S_STATE_FILE}" ]] || return 0
    # shellcheck disable=SC1090
    source "${UNIXBENCH_K3S_STATE_FILE}"
    return 0
}

save_unixbench_pod_state() {
    {
        printf 'UNIXBENCH_POD_NAME=%q\n' "${UNIXBENCH_POD_NAME:-}"
        printf 'UNIXBENCH_POD_IMAGE=%q\n' "${UNIXBENCH_POD_IMAGE:-}"
        printf 'UNIXBENCH_POD_UID=%q\n' "${UNIXBENCH_POD_UID:-}"
        printf 'UNIXBENCH_K3S_VERSION=%q\n' "${UNIXBENCH_K3S_VERSION}"
    } > "${UNIXBENCH_K3S_STATE_FILE}"
}

unixbench_image_archive_candidates() {
    local arch_name="openEuler-docker.${EXPECTED_ARCH}.tar.xz" dir
    [[ -n "${UNIXBENCH_IMAGE_ARCHIVE_DIR}" ]] && printf '%s\n' "${UNIXBENCH_IMAGE_ARCHIVE_DIR}/${arch_name}"
    for dir in $(ls -d /home/runner/software/openEuler-24.03-LTS-SP*/ 2>/dev/null | sort -rV); do
        printf '%s\n' "${dir%/}/${arch_name}"
    done
}

# Every pod needs a sandbox (pause) container. k3s pulls
# rancher/mirrored-pause:3.6 from docker.io unless the image is already in its
# private containerd, so cache it once and never depend on the registry again.
pause_image_present() {
    k3s_ctr -n k8s.io images ls -q 2>/dev/null | grep -Fxq 'docker.io/rancher/mirrored-pause:3.6'
}

prepare_unixbench_pause_image() {
    local ref='docker.io/rancher/mirrored-pause:3.6'
    local mirror='docker.m.daocloud.io/rancher/mirrored-pause:3.6'
    local cache="${UNIXBENCH_K3S_CACHE_DIR}/${UNIXBENCH_K3S_VERSION}/pause-3.6.tar"
    if pause_image_present; then
        log 'k3s sandbox image is already present: docker.io/rancher/mirrored-pause:3.6'
        return 0
    fi
    if [[ -s "${cache}" ]]; then
        log "importing the cached k3s sandbox image: ${cache}"
        k3s_ctr -n k8s.io images import "${cache}" >"${PERF_WORK_DIR}/k3s-pause-import.log" 2>&1 || {
            log 'WARN: cached k3s sandbox image could not be imported'
            tail -n 10 "${PERF_WORK_DIR}/k3s-pause-import.log" 2>/dev/null | sed 's/^/  /' || true
        }
    else
        log "pulling the k3s sandbox image from the public mirror ${mirror}"
        if ! k3s_ctr_proxy -n k8s.io images pull "${mirror}" >"${PERF_WORK_DIR}/k3s-pause-pull.log" 2>&1; then
            log "WARN: mirror pull of ${mirror} failed; trying ${ref} directly"
            if k3s_ctr_proxy -n k8s.io images pull "${ref}" >>"${PERF_WORK_DIR}/k3s-pause-pull.log" 2>&1; then
                :
            fi
        fi
        if ! pause_image_present && k3s_ctr -n k8s.io images ls -q 2>/dev/null | grep -Fxq "${mirror}"; then
            k3s_ctr -n k8s.io images tag "${mirror}" "${ref}" >>"${PERF_WORK_DIR}/k3s-pause-pull.log" 2>&1 || true
        fi
        if pause_image_present; then
            log 'saving the k3s sandbox image to the runner cache'
            k3s_ctr -n k8s.io images export "${cache}.part" "${ref}" >/dev/null 2>&1 && \
                unixbench_sudo chmod 0644 "${cache}.part" >/dev/null 2>&1 && \
                unixbench_sudo mv -f "${cache}.part" "${cache}" >/dev/null 2>&1 || {
                log 'WARN: could not cache the k3s sandbox image; the next run needs registry access'
            }
        fi
    fi
    pause_image_present || {
        log "ERROR: the k3s sandbox image ${ref} is not available"
        log '  k3s needs it to create the pod sandbox; provide network/proxy access or a cached image'
        tail -n 10 "${PERF_WORK_DIR}/k3s-pause-pull.log" 2>/dev/null | sed 's/^/  /' || true
        return 30
    }
    log 'k3s sandbox image is ready: docker.io/rancher/mirrored-pause:3.6'
}

# Reuse the official openEuler docker archive, verify it, then import it into the
# private k3s containerd (namespace k8s.io, which is what the kubelet reads).
prepare_unixbench_pod_image() {
    local archive_name="openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    local archive checksum expected actual image_tar manifest config_path image_ref image_arch tag found
    local archive_url candidate url
    local -a image_urls=(
        "https://repo.huaweicloud.com/openeuler/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${archive_name}"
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
            if with_network_proxy curl -fSL --retry 3 --connect-timeout 30 --max-time 1800 -o "${archive}" "${url}"; then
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
        with_network_proxy curl -fSL --retry 3 --connect-timeout 30 --max-time 120 -o "${checksum}" "${archive_url}.sha256sum" || return 30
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
        log "decompressing ${archive_name} for the k3s containerd image store"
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
    tag="${image_ref##*/}"
    found=''
    while IFS= read -r candidate; do
        case "${candidate}" in
            "${image_ref}"|"${tag}"|"docker.io/library/${tag}") found="${candidate}"; break ;;
        esac
    done < <(k3s_ctr -n k8s.io images ls -q 2>/dev/null || true)
    if [[ -z "${found}" ]]; then
        log "importing ${image_ref} (${image_arch}) into the k3s containerd k8s.io namespace"
        k3s_ctr -n k8s.io images import "${image_tar}" >"${PERF_WORK_DIR}/k3s-import.log" 2>&1 || {
            log 'ERROR: k3s containerd rejected the openEuler image archive'
            sed 's/^/  /' "${PERF_WORK_DIR}/k3s-import.log" >&2 || true
            return 30
        }
        found=''
        while IFS= read -r candidate; do
            case "${candidate}" in
                "${image_ref}"|"${tag}"|"docker.io/library/${tag}") found="${candidate}"; break ;;
            esac
        done < <(k3s_ctr -n k8s.io images ls -q 2>/dev/null || true)
        [[ -n "${found}" ]] || {
            log "ERROR: image ${image_ref} is not present in the k3s containerd"
            return 30
        }
    fi
    UNIXBENCH_POD_IMAGE="${found}"
    rm -f "${image_tar}"
    log "openEuler pod image is ready: ${UNIXBENCH_POD_IMAGE}"
}

# Linux userland derives the CPU count from /sys/devices/system/cpu/online
# (getconf) and /proc/cpuinfo, and neither a kubelet cpuset nor taskset affects
# them. Binding a 32-CPU view into the pod makes upstream ./Run detect exactly
# the 32 CPUs of the reference environment, like the 32-vCPU VM did. The view is
# rebuilt from the host CPU blocks named by the cpuset, so the pod sees the CPUs
# it actually owns (renumbered 0..n-1) instead of unrelated host processors.
write_unixbench_cpuinfo_view() {
    local cpuset="$1"
    local output="${UNIXBENCH_CONTAINER_DIR}/cpuinfo"
    python3 - "${cpuset}" "${output}" <<'PY' || return 30
import sys

cpuset, output = sys.argv[1], sys.argv[2]


def expand(text):
    cpus = []
    for part in text.split(","):
        part = part.strip()
        if not part:
            continue
        if "-" in part:
            first, last = part.split("-")
            cpus.extend(range(int(first), int(last) + 1))
        else:
            cpus.append(int(part))
    return cpus


blocks = [block for block in open("/proc/cpuinfo").read().split("\n\n") if block.strip()]
by_cpu = {}
for block in blocks:
    for line in block.splitlines():
        if line.startswith("processor"):
            by_cpu[int(line.split(":", 1)[1])] = block
            break

wanted = expand(cpuset)
chosen = [by_cpu[cpu] for cpu in wanted if cpu in by_cpu]
while len(chosen) < len(wanted):
    chosen.append(chosen[-1] if chosen else blocks[0])

rendered = []
for index, block in enumerate(chosen):
    lines = block.splitlines()
    lines = [f"processor\t: {index}" if line.startswith("processor") else line for line in lines]
    rendered.append("\n".join(lines))
open(output, "w").write("\n\n".join(rendered) + "\n")
PY
}

prepare_unixbench_cpu_view() {
    local cpuinfo="${UNIXBENCH_CONTAINER_DIR}/cpuinfo"
    local online="${UNIXBENCH_CONTAINER_DIR}/online"
    mkdir -p "${UNIXBENCH_CONTAINER_DIR}"
    write_unixbench_cpuinfo_view "${UNIXBENCH_CPUSET}" || {
        log 'ERROR: cannot build the 32-CPU view from /proc/cpuinfo'
        return 30
    }
    [[ "$(grep -c '^processor' "${cpuinfo}" || true)" == "${UNIXBENCH_VCPUS}" ]] || {
        log 'ERROR: cannot build the 32-CPU view from /proc/cpuinfo'
        return 30
    }
    printf '%s\n' "${UNIXBENCH_CPUSET}" > "${online}" || return 30
}

pod_uid() {
    if [[ -n "${UNIXBENCH_POD_UID:-}" ]]; then
        printf '%s\n' "${UNIXBENCH_POD_UID}"
        return 0
    fi
    local uid
    uid="$(k3s_kubectl get pod "${UNIXBENCH_POD_NAME}" -o jsonpath='{.metadata.uid}' 2>/dev/null || true)"
    [[ -n "${uid}" ]] || return 1
    UNIXBENCH_POD_UID="${uid}"
    printf '%s\n' "${uid}"
}

# cgroup v1 keeps one hierarchy per controller (the Blue runner layout), cgroup
# v2 keeps one unified hierarchy; report the real host path the kubelet used and
# never silently skip an unsuccessful lookup.
pod_cgroup_dir() {
    local controller="$1" cgline path unified uid candidate
    cgline="$(pod_exec cat /proc/self/cgroup 2>/dev/null || true)"
    [[ -n "${cgline}" ]] || {
        log "WARN: cannot read /proc/self/cgroup inside pod ${UNIXBENCH_POD_NAME}"
        return 1
    }
    path="$(printf '%s\n' "${cgline}" | awk -F: -v c="${controller}" '$2 ~ ("(^|,)" c "(,|$)") {print $3; exit}')"
    if [[ -n "${path}" ]]; then
        for candidate in "/sys/fs/cgroup/${controller}${path}" "/sys/fs/cgroup${path}" "/sys/fs/cgroup/${controller}/${path#/}"; do
            if [[ -d "${candidate}" ]]; then
                printf '%s\n' "${candidate}"
                return 0
            fi
        done
        log "WARN: ${controller} cgroup path ${path} is not visible on the host; falling back to a pod-UID lookup"
    else
        unified="$(printf '%s\n' "${cgline}" | awk -F: '$1 == "0" {print $3; exit}')"
        if [[ -n "${unified}" && "${unified}" != / ]]; then
            candidate="/sys/fs/cgroup${unified}"
            if [[ -d "${candidate}" ]]; then
                printf '%s\n' "${candidate}"
                return 0
            fi
            log "WARN: cgroup v2 directory not found: ${candidate}; falling back to a pod-UID lookup"
        fi
    fi
    # A cgroup-namespaced container reports "/" as its own cgroup, so the kubelet
    # hierarchy can only be found from the host by the pod UID.
    uid="$(pod_uid || true)"
    if [[ -n "${uid}" ]]; then
        while IFS= read -r candidate; do
            if [[ -n "${candidate}" ]]; then
                printf '%s\n' "${candidate}"
                return 0
            fi
        done < <(unixbench_sudo find "/sys/fs/cgroup/${controller}" -maxdepth 6 -type d -name "pod${uid}*" 2>/dev/null | sort | head -1)
        while IFS= read -r candidate; do
            if [[ -n "${candidate}" ]]; then
                printf '%s\n' "${candidate}"
                return 0
            fi
        done < <(unixbench_sudo find /sys/fs/cgroup -maxdepth 6 -type d -name "pod${uid}*" 2>/dev/null | sort | head -1)
    fi
    log "WARN: ${controller} cgroup directory not found for pod ${UNIXBENCH_POD_NAME} (uid ${uid:-unknown}); searched ${path:-<unified>} and the kubelet hierarchy by pod UID"
    log "  kubepods candidates: $(unixbench_sudo ls -d /sys/fs/cgroup/kubepods* /sys/fs/cgroup/${controller}/kubepods* 2>/dev/null | tr '\n' ' ' || true)"
    return 1
}

# The kubelet creates one cgroup per container below the pod cgroup; the exclusive
# cpuset and the memory limit are enforced there, so prefer the container cgroup
# identified by the runtime container ID (never the sandbox or an unrelated
# sibling).
pod_container_id() {
    local id
    id="$(k3s_kubectl get pod "${UNIXBENCH_POD_NAME}" \
        -o jsonpath='{.status.containerStatuses[0].containerID}' 2>/dev/null || true)"
    printf '%s\n' "${id#*://}"
}

pod_cgroup_leaf_dir() {
    local controller="$1" base cid sub
    base="$(pod_cgroup_dir "${controller}")" || return 1
    cid="$(pod_container_id || true)"
    if [[ -n "${cid}" && -d "${base}/${cid}" ]]; then
        printf '%s\n' "${base}/${cid}"
        return 0
    fi
    while IFS= read -r sub; do
        if [[ -n "${sub}" ]]; then
            printf '%s\n' "${sub}"
            return 0
        fi
    done < <(unixbench_sudo find "${base}" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort | head -1)
    printf '%s\n' "${base}"
}

# The kubelet static CPU manager assigns exclusive cores, so the real assignment
# is only known after the pod starts; rewrite the bind-mounted view in place so
# the pod reports exactly the cores it owns.
sync_unixbench_pod_cpu_view() {
    local dir cpus count
    dir="$(pod_cgroup_leaf_dir cpuset 2>/dev/null)" || {
        log 'WARN: cannot read the pod cpuset; keeping the reference CPU view'
        return 0
    }
    cpus="$(unixbench_sudo cat "${dir}/cpuset.cpus" 2>/dev/null | tr -d ' \n')"
    if [[ -z "${cpus}" ]]; then
        cpus="$(unixbench_sudo cat "${dir}/cpuset.cpus.effective" 2>/dev/null | tr -d ' \n')"
    fi
    [[ -n "${cpus}" ]] || return 0
    count="$(python3 - "${cpus}" <<'PY'
import sys

count = 0
for part in sys.argv[1].split(","):
    part = part.strip()
    if not part:
        continue
    if "-" in part:
        a, b = part.split("-")
        count += int(b) - int(a) + 1
    else:
        count += 1
print(count)
PY
)"
    if [[ "${count}" != "${UNIXBENCH_VCPUS}" ]]; then
        log "WARN: kubelet assigned ${count} CPUs (${cpus}) instead of ${UNIXBENCH_VCPUS}; keeping the reference CPU view"
        return 0
    fi
    write_unixbench_cpuinfo_view "${cpus}" || {
        log 'WARN: cannot rebuild the /proc/cpuinfo view for the assigned cpuset'
        return 0
    }
    printf '%s\n' "${cpus}" > "${UNIXBENCH_CONTAINER_DIR}/online"
    log "pod CPU view now reflects the kubelet-assigned cpuset: ${cpus}"
}

pod_exec() {
    k3s_kubectl exec "${UNIXBENCH_POD_NAME}" -- "$@"
}

pod_exec_root() {
    pod_exec "$@"
}

pod_exec_shell() {
    pod_exec sh -c "$1"
}

pod_exec_root_shell() {
    pod_exec_root sh -c "$1"
}

write_unixbench_pod_manifest() {
    local anchors_mount=''
    mkdir -p "${UNIXBENCH_POD_MANIFEST_DIR}"
    cat > "${UNIXBENCH_POD_MANIFEST}" <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: ${UNIXBENCH_POD_NAME}
  labels:
    app.kubernetes.io/name: unixbench
    boostkit.unixbench.run-id: "${PERF_RUN_ID}"
spec:
  nodeName: ${UNIXBENCH_K3S_NODE_NAME}
  hostNetwork: true
  dnsPolicy: Default
  restartPolicy: Never
  tolerations:
    - operator: Exists
  containers:
    - name: unixbench
      image: "${UNIXBENCH_POD_IMAGE}"
      imagePullPolicy: Never
      command: ["sleep", "infinity"]
      resources:
        requests:
          cpu: "${UNIXBENCH_VCPUS}"
          memory: "${UNIXBENCH_MEMORY_GIB}Gi"
        limits:
          cpu: "${UNIXBENCH_VCPUS}"
          memory: "${UNIXBENCH_MEMORY_GIB}Gi"
      env:
        - name: TMPDIR
          value: "${TMPDIR}"
        - name: UB_RESULTDIR
          value: "${UB_RESULTDIR}"
        - name: UB_TMPDIR
          value: "${UB_TMPDIR}"
        - name: UB_OUTPUT_FILE_NAME
          value: "${UB_OUTPUT_FILE_NAME}"
EOF
    if [[ -n "${PERF_PROXY:-}" ]]; then
        anchors_mount=1
        cat >> "${UNIXBENCH_POD_MANIFEST}" <<EOF
        - name: http_proxy
          value: "$(guest_proxy_value)"
        - name: https_proxy
          value: "$(guest_proxy_value)"
EOF
    fi
    cat >> "${UNIXBENCH_POD_MANIFEST}" <<EOF
      volumeMounts:
        - name: work
          mountPath: ${PERF_WORK_DIR}
        - name: results
          mountPath: ${RESULTS_DIR}
        - name: passwd
          mountPath: /etc/passwd
          readOnly: true
        - name: group
          mountPath: /etc/group
          readOnly: true
        - name: cpuinfo
          mountPath: /proc/cpuinfo
          readOnly: true
        - name: online
          mountPath: /sys/devices/system/cpu/online
          readOnly: true
EOF
    if [[ -n "${anchors_mount}" ]]; then
        cat >> "${UNIXBENCH_POD_MANIFEST}" <<EOF
        - name: anchors
          mountPath: /etc/pki/ca-trust/source/anchors
          readOnly: true
EOF
    fi
    cat >> "${UNIXBENCH_POD_MANIFEST}" <<EOF
  volumes:
    - name: work
      hostPath:
        path: ${PERF_WORK_DIR}
        type: Directory
    - name: results
      hostPath:
        path: ${RESULTS_DIR}
        type: Directory
    - name: passwd
      hostPath:
        path: /etc/passwd
        type: File
    - name: group
      hostPath:
        path: /etc/group
        type: File
    - name: cpuinfo
      hostPath:
        path: ${UNIXBENCH_CONTAINER_DIR}/cpuinfo
        type: File
    - name: online
      hostPath:
        path: ${UNIXBENCH_CONTAINER_DIR}/online
        type: File
EOF
    if [[ -n "${anchors_mount}" ]]; then
        cat >> "${UNIXBENCH_POD_MANIFEST}" <<EOF
    - name: anchors
      hostPath:
        path: ${UNIXBENCH_CA_ANCHORS_DIR}
        type: Directory
EOF
    fi
    log "wrote pod manifest: ${UNIXBENCH_POD_MANIFEST}"
}

sweep_unixbench_stale_pods() {
    local name
    while IFS= read -r name; do
        [[ -n "${name}" ]] || continue
        name="${name#pod/}"
        [[ "${name}" == "${UNIXBENCH_POD_NAME}" ]] && continue
        log "removing stale reference pod: ${name}"
        k3s_kubectl delete pod "${name}" --ignore-not-found --wait=false >/dev/null 2>&1 || true
    done < <(k3s_kubectl get pods -o name 2>/dev/null | grep -E '^pod/boostkit-unixbench-' || true)
}

start_unixbench_pod() {
    local requests_cpu limits_cpu requests_memory limits_memory
    require_kubernetes || return $?
    validate_unixbench_cpu_view || return $?
    start_k3s_server || return $?
    prepare_unixbench_pause_image || return $?
    if k3s_kubectl get pod "${UNIXBENCH_POD_NAME}" >/dev/null 2>&1; then
        log "ERROR: refusing to reuse existing pod: ${UNIXBENCH_POD_NAME}"
        return 40
    fi
    sweep_unixbench_stale_pods
    prepare_unixbench_pod_image || return $?
    prepare_unixbench_cpu_view || return $?
    write_unixbench_pod_manifest || return $?
    log "creating reference pod ${UNIXBENCH_POD_NAME} (${UNIXBENCH_VCPUS} exclusive CPUs, ${UNIXBENCH_MEMORY_GIB} GiB memory, host network, image ${UNIXBENCH_POD_IMAGE})"
    if ! k3s_kubectl apply -f "${UNIXBENCH_POD_MANIFEST}" >"${PERF_WORK_DIR}/k3s-pod-apply.log" 2>&1; then
        log 'ERROR: kubectl apply rejected the pod manifest'
        sed 's/^/  /' "${PERF_WORK_DIR}/k3s-pod-apply.log" >&2 || true
        return 40
    fi
    save_unixbench_pod_state
    log 'waiting for the reference pod to become Ready (timeout 300s)'
    if ! k3s_kubectl wait --for=condition=Ready "pod/${UNIXBENCH_POD_NAME}" --timeout=300s >"${PERF_WORK_DIR}/k3s-pod-wait.log" 2>&1; then
        log 'ERROR: reference pod did not become Ready'
        k3s_kubectl get pod "${UNIXBENCH_POD_NAME}" -o yaml 2>&1 | sed 's/^/  /' || true
        k3s_kubectl describe pod "${UNIXBENCH_POD_NAME}" 2>&1 | sed 's/^/  /' || true
        k3s_kubectl delete pod "${UNIXBENCH_POD_NAME}" --ignore-not-found --wait=false >/dev/null 2>&1 || true
        return 40
    fi
    requests_cpu="$(k3s_kubectl get pod "${UNIXBENCH_POD_NAME}" -o jsonpath='{.spec.containers[0].resources.requests.cpu}' 2>/dev/null || true)"
    limits_cpu="$(k3s_kubectl get pod "${UNIXBENCH_POD_NAME}" -o jsonpath='{.spec.containers[0].resources.limits.cpu}' 2>/dev/null || true)"
    requests_memory="$(k3s_kubectl get pod "${UNIXBENCH_POD_NAME}" -o jsonpath='{.spec.containers[0].resources.requests.memory}' 2>/dev/null || true)"
    limits_memory="$(k3s_kubectl get pod "${UNIXBENCH_POD_NAME}" -o jsonpath='{.spec.containers[0].resources.limits.memory}' 2>/dev/null || true)"
    if [[ "${requests_cpu}" != "${UNIXBENCH_VCPUS}" || "${limits_cpu}" != "${UNIXBENCH_VCPUS}" ||
          "${requests_memory}" != "${UNIXBENCH_MEMORY_GIB}Gi" || "${limits_memory}" != "${UNIXBENCH_MEMORY_GIB}Gi" ]]; then
        log "ERROR: pod resources differ from the reference limits (cpu ${requests_cpu:-?}/${limits_cpu:-?}, memory ${requests_memory:-?}/${limits_memory:-?})"
        return 40
    fi
    sync_unixbench_pod_cpu_view
    if [[ -n "${PERF_PROXY:-}" ]]; then
        pod_exec_root update-ca-trust extract || return 30
    fi
    if pod_exec_root test -f /etc/yum.repos.d/openEuler.repo; then
        pod_exec_root sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || return 30
    fi
    UNIXBENCH_POD_UID="$(pod_uid || true)"
    save_unixbench_pod_state
    log "reference pod is ready: ${UNIXBENCH_POD_NAME} (${UNIXBENCH_POD_IMAGE})"
}

check_unixbench_pod() {
    local phase
    load_unixbench_pod_state
    [[ -n "${UNIXBENCH_POD_NAME:-}" ]] || { log 'ERROR: reference pod is unknown'; return 40; }
    phase="$(k3s_kubectl get pod "${UNIXBENCH_POD_NAME}" -o jsonpath='{.status.phase}' 2>/dev/null || true)"
    [[ "${phase}" == Running ]] || {
        log "ERROR: reference pod ${UNIXBENCH_POD_NAME} is not Running (phase=${phase:-missing})"
        return 40
    }
    pod_exec true >/dev/null 2>&1 || {
        log "ERROR: reference pod is not reachable: ${UNIXBENCH_POD_NAME}"
        return 40
    }
    [[ "$(pod_exec nproc)" == "${UNIXBENCH_VCPUS}" ]] || {
        log 'ERROR: reference pod does not expose the expected vCPU count'; return 40
    }
    [[ "$(pod_exec getconf _NPROCESSORS_ONLN)" == "${UNIXBENCH_VCPUS}" ]] || {
        log 'ERROR: reference pod does not expose the expected CPU view'; return 40
    }
}

verify_unixbench_pod_os() {
    local release version_id version
    release="$(pod_exec cat /etc/os-release)" || {
        log 'ERROR: cannot read /etc/os-release inside the reference pod'; return 30
    }
    version_id="$(printf '%s\n' "${release}" | sed -n 's/^VERSION_ID="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p')"
    version="$(printf '%s\n' "${release}" | sed -n 's/^VERSION="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p')"
    [[ "${version_id}" == "24.03" ]] || {
        log "ERROR: reference pod is not openEuler 24.03 (VERSION_ID=${version_id:-unknown})"; return 30
    }
    log "reference pod operating system: ${version:-openEuler ${version_id}}"
}

install_unixbench_pod_packages() {
    log 'installing UnixBench build and runtime packages inside the reference pod'
    pod_exec_root timeout 1200 dnf install -y --setopt=install_weak_deps=False \
        gcc make perl perl-Time-HiRes tar gzip coreutils findutils procps-ng \
        sed gawk grep util-linux || {
        log 'ERROR: pod build dependencies failed'; return 30
    }
}

# The pod runs as root, so hand the two bind-mounted host directories back to the
# runner user: same ownership contract as the containerd version.
container_chown_host_paths() {
    local path
    local -a paths=(
        "${PERF_WORK_DIR}/byte-unixbench-6.0.1"
        "${PERF_WORK_DIR}/v6.0.1.tar.gz"
        "${PERF_WORK_DIR}/unixbench-tmp"
        "${PERF_WORK_DIR}/tmp"
        "${RESULTS_DIR}"
    )
    for path in "${paths[@]}"; do
        [[ -e "${path}" ]] || continue
        unixbench_sudo chown -R "$(id -u):$(id -g)" "${path}" >/dev/null 2>&1 || true
    done
}

capture_unixbench_pod_environment() {
    local output="${RESULTS_DIR}/container-environment.txt"
    local node_capacity node_allocatable dir
    {
        printf '# collected_at: %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
        printf '# host: %s\n' "$(uname -n)"
        printf '# host_arch: %s\n' "$(uname -m)"
        printf '# host_cpus: %s\n' "$(nproc)"
        printf '# host_cpu_online: %s\n' "$(cat /sys/devices/system/cpu/online 2>/dev/null || true)"
        printf '# pod_name: %s\n' "${UNIXBENCH_POD_NAME}"
        printf '# pod_image: %s\n' "${UNIXBENCH_POD_IMAGE}"
        printf '# reference_cpuset_view: %s\n' "${UNIXBENCH_CPUSET}"
        printf '# memory_limit_bytes: %s\n' "${UNIXBENCH_MEMORY_BYTES}"
        printf '# --- k3s version ---\n'
        k3s_cmd --version 2>&1 || true
        printf '# --- kubectl version ---\n'
        k3s_kubectl version 2>&1 || true
        printf '# --- node ---\n'
        k3s_kubectl get node "${UNIXBENCH_K3S_NODE_NAME}" -o wide 2>&1 || true
        node_capacity="$(k3s_kubectl get node "${UNIXBENCH_K3S_NODE_NAME}" -o jsonpath='{.status.capacity.cpu} cpu / {.status.capacity.memory}' 2>/dev/null || true)"
        node_allocatable="$(k3s_kubectl get node "${UNIXBENCH_K3S_NODE_NAME}" -o jsonpath='{.status.allocatable.cpu} cpu / {.status.allocatable.memory}' 2>/dev/null || true)"
        printf 'node capacity: %s\n' "${node_capacity}"
        printf 'node allocatable: %s\n' "${node_allocatable}"
        printf '# --- pod yaml ---\n'
        k3s_kubectl get pod "${UNIXBENCH_POD_NAME}" -o yaml 2>&1 || true
        printf '# --- pod describe ---\n'
        k3s_kubectl describe pod "${UNIXBENCH_POD_NAME}" 2>&1 || true
        printf '# --- pod cpu view ---\n'
        printf 'getconf _NPROCESSORS_ONLN: %s\n' "$(pod_exec getconf _NPROCESSORS_ONLN || true)"
        printf 'nproc: %s\n' "$(pod_exec nproc || true)"
        printf 'cpuinfo processors: %s\n' "$(pod_exec sh -c 'grep -c ^processor /proc/cpuinfo' || true)"
        printf '/sys/devices/system/cpu/online: %s\n' "$(pod_exec cat /sys/devices/system/cpu/online || true)"
        printf '# --- pod os-release ---\n'
        pod_exec cat /etc/os-release || true
        printf '# --- pod lscpu ---\n'
        pod_exec lscpu 2>/dev/null || pod_exec sh -c 'grep -m1 "model name" /proc/cpuinfo' || true
        printf '# --- pod meminfo ---\n'
        pod_exec sh -c 'grep -E "MemTotal|HugePages" /proc/meminfo' || true
        printf '# --- pod /proc/self/cgroup ---\n'
        pod_exec sh -c 'cat /proc/self/cgroup' || true
        printf '# --- pod limits (host cgroup view) ---\n'
        if dir="$(pod_cgroup_leaf_dir cpuset 2>/dev/null)"; then
            printf 'cgroup_dir: %s\n' "${dir}"
            printf 'cpuset.cpus: %s\n' "$(unixbench_sudo cat "${dir}/cpuset.cpus" 2>/dev/null || true)"
            printf 'cpuset.cpus.effective: %s\n' "$(unixbench_sudo cat "${dir}/cpuset.cpus.effective" 2>/dev/null || true)"
            printf 'cpuset.mems: %s\n' "$(unixbench_sudo cat "${dir}/cpuset.mems" 2>/dev/null || true)"
            printf 'cpuset.mems.effective: %s\n' "$(unixbench_sudo cat "${dir}/cpuset.mems.effective" 2>/dev/null || true)"
        fi
        if dir="$(pod_cgroup_leaf_dir memory 2>/dev/null)"; then
            printf 'memory_cgroup_dir: %s\n' "${dir}"
            printf 'memory.max: %s\n' "$(unixbench_sudo cat "${dir}/memory.max" 2>/dev/null || true)"
            printf 'memory.limit_in_bytes: %s\n' "$(unixbench_sudo cat "${dir}/memory.limit_in_bytes" 2>/dev/null || true)"
            printf 'memory.usage_in_bytes: %s\n' "$(unixbench_sudo cat "${dir}/memory.usage_in_bytes" 2>/dev/null || true)"
        fi
    } > "${output}"
    log "captured reference pod environment evidence: ${output}"
}

stop_unixbench_pod() {
    load_unixbench_pod_state
    if [[ -n "${UNIXBENCH_POD_NAME:-}" ]]; then
        if k3s_kubectl get pod "${UNIXBENCH_POD_NAME}" >/dev/null 2>&1; then
            log "deleting reference pod ${UNIXBENCH_POD_NAME}"
            if ! k3s_kubectl delete pod "${UNIXBENCH_POD_NAME}" --wait=true --timeout=120s >/dev/null 2>&1; then
                k3s_kubectl delete pod "${UNIXBENCH_POD_NAME}" --force --grace-period=0 --wait=false >/dev/null 2>&1 || true
            fi
        fi
    fi
    stop_k3s_server
    container_chown_host_paths
    rm -f "${UNIXBENCH_K3S_STATE_FILE}"
    log "reference pod ${UNIXBENCH_POD_NAME:-unknown} stopped and removed"
}
