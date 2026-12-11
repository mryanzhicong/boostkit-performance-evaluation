#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
# base.sh is sourced here on purpose: sourcing it later re-runs common.sh's
# top-level defaults and would blank the paths configured by initialize_runtime.
source "$(dirname "${BASH_SOURCE[0]}")/base.sh"

# KAE (Kunpeng Accelerator Engine) probe for the optimized Envoy variant.
#
# Envoy 1.38.6's official aarch64 release is a static binary that embeds
# BoringSSL, and it exposes no runtime switch that would load an accelerator
# engine, so "install KAE on the host and start Envoy" cannot change anything.
# The KAE paths that exist today are both build-time:
#   * KAE for BoringSSL: a BoringSSL source patch that routes RSA private-key
#     operations to the kae_bssl engine, i.e. Envoy has to be rebuilt from
#     source with a patched BoringSSL.
#   * KAE for OpenSSL: OpenSSL 1.1.1x and 3.0.x only, while Envoy's OpenSSL
#     build vendors 3.5.7 (bazel/repository_locations.bzl).
# Before paying for a source rebuild this builder records what the aarch64
# runner really exposes: UACCE devices, KAE kernel modules and user-space
# engine packages.  It then fails with 30 because the optimized build is still
# unimplemented; it never falls back to the base release binary.

KAE_PROBE_LOG=""
KAE_PROBE_TIMEOUT="${KAE_PROBE_TIMEOUT:-30}"
# Minimal KAE build subset vendored with the case (uadk, KAEOpensslEngine,
# scripts/buildScript, scripts/patches, VERSION).  The Blue runner reaches
# github.com only intermittently - run 47268042176 lost the archive download to
# a 30-second connect timeout after one partial transfer - so the engine build
# must not depend on fetching KAE from the network.  The tree is part of the
# checkout, so every run gets the same bytes with no download.
KAE_VENDOR_DIR="${KAE_VENDOR_DIR:-${SCRIPT_DIR}/third_party/KAE-kae2}"
KAE_VENDOR_REF="${KAE_VENDOR_REF:-gitcode.com/boostkit/KAE kae2 084d718c2d951837bc43568038cf3a79c0cb15b7}"

# Time budgets for the optimized build.  The stage must never sit silently on
# one step: every phase logs its start/end with the elapsed time, and a bazel
# attempt that stops writing output (network stall) or exceeds its cap is
# killed so the stage fails fast and releases the runner.
ENVOY_BUILD_BUDGET_SECONDS="${ENVOY_BUILD_BUDGET_SECONDS:-13800}"
ENVOY_BAZEL_ATTEMPT_SECONDS="${ENVOY_BAZEL_ATTEMPT_SECONDS:-7200}"
ENVOY_BAZEL_STALL_SECONDS="${ENVOY_BAZEL_STALL_SECONDS:-900}"
# Bazel itself is a ~56 MB binary.  Letting bazelisk fetch it inside the
# container used to cost tens of minutes on the Blue runner (~11-27 KB/s) and
# bazelisk writes no progress at all in a non-TTY, so the stall watchdog killed
# the build mid-download.  The exact version pinned by the Envoy tree is staged
# on the host from a fast mirror instead (the Huawei mirror is byte-identical to
# releases.bazel.build for 7.7.1/aarch64) and then run directly.
ENVOY_BAZEL_BINARY_BASE_URL="${ENVOY_BAZEL_BINARY_BASE_URL:-https://repo.huaweicloud.com/bazel}"
ENVOY_BAZEL_BINARY_SHA256="${ENVOY_BAZEL_BINARY_SHA256:-71df04ec724f1b577f1f47ec9a6b81d13f39683f6c3215cacf45fdaf40b2c5c1}"
# Direct github.com downloads from the runner fail or crawl (connect timeouts,
# 11-27 KB/s), while the GitHub proxy the checkout already uses serves the same
# objects at MB/s.  Bazel's repository fetches are rewritten to it.
ENVOY_GITHUB_PROXY="${ENVOY_GITHUB_PROXY:-https://gh-proxy.test.osinfra.cn}"
# Silence at the start of an attempt is Bazel's bootstrap/fetch phase, which
# legitimately prints nothing for many minutes; only after this grace period
# does the stall watchdog apply the normal threshold.
ENVOY_BAZEL_BOOTSTRAP_SECONDS="${ENVOY_BAZEL_BOOTSTRAP_SECONDS:-1800}"
# Replaced with the staged `/usr/local/bin/bazel` once it is installed; the
# bazelisk fallback stays for trees that cannot stage the binary.
ENVOY_BAZEL_CMD="${ENVOY_BAZEL_CMD:-bazelisk}"
ENVOY_BUILD_STARTED_AT=0
ENVOY_PHASE_NAME=""
ENVOY_PHASE_STARTED_AT=0

envoy_format_duration() {
    local seconds="${1:-0}"
    printf '%dh%02dm%02ds' $((seconds / 3600)) $(((seconds % 3600) / 60)) $((seconds % 60))
}

envoy_phase_begin() {
    ENVOY_PHASE_NAME="$1"
    ENVOY_PHASE_STARTED_AT="$(date +%s)"
    log_message ">>> phase ${ENVOY_PHASE_NAME} started (build elapsed $(envoy_format_duration $(( ENVOY_PHASE_STARTED_AT - ENVOY_BUILD_STARTED_AT ))))"
}

envoy_phase_end() {
    local rc="${1:-0}"
    log_message "<<< phase ${ENVOY_PHASE_NAME} finished rc=${rc} after $(envoy_format_duration $(( $(date +%s) - ENVOY_PHASE_STARTED_AT )))"
}

envoy_check_build_budget() {
    local elapsed=$(( $(date +%s) - ENVOY_BUILD_STARTED_AT ))
    if (( elapsed > ENVOY_BUILD_BUDGET_SECONDS )); then
        log_message "::error::envoy build exceeded the ${ENVOY_BUILD_BUDGET_SECONDS}s budget after $(envoy_format_duration "${elapsed}"); aborting to release the runner"
        return 30
    fi
}

# Run one named build phase: log its start, execute the function, always log
# its end with the elapsed time, and keep the overall build inside its budget.
# The outer phase name is restored so nested phase markers stay readable.
envoy_run_phase() {
    local name="$1"
    shift
    local started rc=0
    local outer_name="${ENVOY_PHASE_NAME}"
    local outer_started="${ENVOY_PHASE_STARTED_AT}"
    envoy_check_build_budget || return $?
    started="$(date +%s)"
    ENVOY_PHASE_NAME="${name}"
    ENVOY_PHASE_STARTED_AT="${started}"
    log_message ">>> phase ${name} started (build elapsed $(envoy_format_duration $(( started - ENVOY_BUILD_STARTED_AT ))))"
    "$@" || rc=$?
    log_message "<<< phase ${name} finished rc=${rc} after $(envoy_format_duration $(( $(date +%s) - started )))"
    if (( rc != 0 )); then
        log_message "::error::phase ${name} failed"
    fi
    ENVOY_PHASE_NAME="${outer_name}"
    ENVOY_PHASE_STARTED_AT="${outer_started}"
    return "${rc}"
}

kae_probe_script() {
    cat <<'KAE_PROBE_BODY'
#!/usr/bin/env bash
# KAE capability probe. Read-only, bounded by the caller's timeout, and it
# never depends on the result to print the record: every command is tolerant.
set -u

section() { printf '\n===== %s =====\n' "$1"; }
have() { [ -e "$1" ]; }

os_pretty="$( . /etc/os-release 2>/dev/null && printf '%s' "${PRETTY_NAME:-unknown}" )"
hisi_uacce=0
for d in /sys/class/uacce/hisi_*; do
    [ -e "${d}" ] || continue
    hisi_uacce=$(( hisi_uacce + 1 ))
done
device_nodes=0
for n in /dev/hisi_* /dev/uacce*; do
    [ -e "${n}" ] || continue
    device_nodes=$(( device_nodes + 1 ))
done
kae_rpms="$(rpm -qa 2>/dev/null | grep -icE 'kae|uadk' || true)"
engine_libs="$(ldconfig -p 2>/dev/null | grep -icE 'kae_bssl|kae_engine|libuadk|kae\.so' || true)"

printf '## facts\n'
printf 'kernel=%s\n' "$(uname -r)"
printf 'machine=%s\n' "$(uname -m)"
printf 'os=%s\n' "${os_pretty}"
printf 'cpu_model=%s\n' "$(lscpu 2>/dev/null | sed -nE 's/^Model name:[[:space:]]*//p' | head -n 1)"
printf 'cpu_count=%s\n' "$(nproc 2>/dev/null || echo unknown)"
printf 'uacce_devices=%s\n' "${hisi_uacce}"
printf 'device_nodes=%s\n' "${device_nodes}"
printf 'kae_rpms=%s\n' "${kae_rpms}"
printf 'kae_libraries=%s\n' "${engine_libs}"
printf 'openssl=%s\n' "$(openssl version 2>/dev/null || echo unavailable)"

section "uacce class"
ls -l /sys/class/uacce/ 2>&1 || true
for d in /sys/class/uacce/hisi_*; do
    [ -e "${d}" ] || continue
    printf -- '-- %s\n' "${d}"
    for attr in available_instances qs; do
        if [ -r "${d}/attrs/${attr}" ]; then
            printf '%s=%s\n' "${attr}" "$(cat "${d}/attrs/${attr}" 2>/dev/null)"
        fi
    done
done

section "device nodes"
ls -l /dev/hisi_* /dev/uacce* 2>&1 || printf '(no /dev/hisi_* or /dev/uacce* node)\n'

section "kernel support"
for m in uacce hisi_qm hisi_hpre hisi_sec2 hisi_zip hisi_trng; do
    if [ -d "/sys/module/${m}" ]; then
        printf 'module %s: loaded\n' "${m}"
    else
        printf 'module %s: not loaded\n' "${m}"
    fi
done
lsmod 2>/dev/null | grep -E '^(uacce|hisi_)' || printf '(no uacce/hisi_* module in lsmod)\n'
printf '\n-- /proc/crypto matches --\n'
grep -iE 'hisilicon|hisi_' /proc/crypto 2>/dev/null | head -n 20 || printf '(no hisi entry in /proc/crypto)\n'

section "user space packages"
rpm -qa 2>/dev/null | grep -iE 'kae|uadk' || printf '(no kae/uadk rpm)\n'
ldconfig -p 2>/dev/null | grep -iE 'kae|uadk' || printf '(no kae/uadk shared library)\n'
for e in /usr/local/lib/engines-1.1 /usr/lib64/engines-1.1 /usr/lib64/engines-3 \
         /usr/lib/aarch64-linux-gnu/engines-3; do
    [ -d "${e}" ] && { printf 'engine dir %s:\n' "${e}"; ls -l "${e}" 2>&1; }
done
true

section "kernel log hints"
dmesg 2>/dev/null | grep -iE 'hisi_(hpre|sec2|zip|qm)|uacce|KAE' | tail -n 20 || \
    printf '(dmesg unavailable)\n'

section "container runtime"
docker info --format 'server={{.ServerVersion}} runtimes={{range $k, $v := .Runtimes}}{{$k}} {{end}}' 2>&1 || \
    printf '(docker info unavailable)\n'

printf '\n## verdict\n'
if [ "${hisi_uacce}" -gt 0 ] && [ "${device_nodes}" -gt 0 ]; then
    printf 'kae_hardware=present\n'
elif [ "${hisi_uacce}" -gt 0 ]; then
    printf 'kae_hardware=uacce-only\n'
else
    printf 'kae_hardware=absent\n'
fi
KAE_PROBE_BODY
}

probe_kae_capability() {
    local body="${PERF_WORK_DIR}/kae_probe_body.sh"
    local uacce_devices device_nodes kae_hardware summary

    mkdir -p "${PERF_WORK_DIR}" || return 30
    kae_probe_script > "${body}" || return 30
    {
        printf '# Envoy optimized KAE probe\n'
        printf 'run_id=%s\n' "${PERF_RUN_ID}"
        printf 'variant=%s\n' "${PERF_VARIANT}"
        printf 'expected_arch=%s\n' "${EXPECTED_ARCH}"
        printf 'collected_at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
    } > "${KAE_PROBE_LOG}" || return 30

    if command -v timeout >/dev/null 2>&1; then
        timeout "${KAE_PROBE_TIMEOUT}" bash "${body}" >> "${KAE_PROBE_LOG}" 2>&1 || true
    else
        bash "${body}" >> "${KAE_PROBE_LOG}" 2>&1 || true
    fi

    uacce_devices="$(sed -nE 's/^uacce_devices=//p' "${KAE_PROBE_LOG}" | head -n 1)"
    device_nodes="$(sed -nE 's/^device_nodes=//p' "${KAE_PROBE_LOG}" | head -n 1)"
    kae_hardware="$(sed -nE 's/^kae_hardware=//p' "${KAE_PROBE_LOG}" | head -n 1)"
    : "${uacce_devices:=unknown}"
    : "${device_nodes:=unknown}"
    : "${kae_hardware:=unknown}"

    summary="uacce_devices=${uacce_devices} device_nodes=${device_nodes} kae_hardware=${kae_hardware}"
    log_message "KAE probe: ${summary}"
    log_message "KAE probe record: ${KAE_PROBE_LOG}"
    return 0
}

# Second probe round: can the installed KAE engine actually load, and can a
# task container reach the accelerator device nodes at all?  Both answers gate
# the source rebuild, so they are measured before any build work is written.
probe_kae_engine() {
    local conf="${PERF_WORK_DIR}/kae-openssl.cnf"
    local engine_lib="/usr/local/lib/engines-3.0/kae.so"
    local state="missing"
    local ops="blocked"
    local -a kae_env=(
        "OPENSSL_ENGINES=/usr/local/lib/engines-3.0"
        "LD_LIBRARY_PATH=/usr/local/lib:/usr/local/lib/uadk"
    )

    {
        printf '\n===== KAE openssl engine =====\n'
        ls -l /usr/local/lib/engines-3.0/ 2>&1 || true
        printf '\n-- UADK libraries --\n'
        ls -l /usr/local/lib/libwd* /usr/local/lib/uadk/ 2>&1 | head -n 24 || true
        ldconfig -p 2>/dev/null | grep -iE 'libwd|hisi_hpre|hisi_sec|hisi_zip' || \
            printf '(no libwd/hisi entry in ldconfig -p)\n'
    } >> "${KAE_PROBE_LOG}"

    if [[ -f "${engine_lib}" ]] && command -v openssl >/dev/null 2>&1; then
        cat > "${conf}" <<'KAE_CNF'
openssl_conf=openssl_def
[openssl_def]
engines=engine_section
[engine_section]
kae=kae_section
[kae_section]
engine_id=kae
dynamic_path=/usr/local/lib/engines-3.0/kae.so
KAE_CMD_ENABLE_ASYNC=1
default_algorithms=ALL
init=1
KAE_CNF
        {
            printf '\n$ env %s openssl engine -t -c kae\n' "${kae_env[*]}"
            env "${kae_env[@]}" openssl engine -t -c kae 2>&1 || \
                printf '[probe] engine load failed as the runner user\n'
            printf '\n$ env %s openssl speed -seconds 1 -engine kae rsa2048\n' "${kae_env[*]}"
            env "${kae_env[@]}" openssl speed -seconds 1 -engine kae rsa2048 2>&1 | tail -n 4 || \
                printf '[probe] KAE rsa2048 speed failed as the runner user\n'
            printf '\n$ openssl speed -seconds 1 rsa2048   # software baseline\n'
            openssl speed -seconds 1 rsa2048 2>&1 | tail -n 4 || \
                printf '[probe] software rsa2048 speed failed\n'
        } >> "${KAE_PROBE_LOG}" 2>&1

        if env "${kae_env[@]}" openssl engine -t -c kae >/dev/null 2>&1; then
            state="loaded"
        fi

        # The accelerator nodes are 0600 root:root, so the crypto operations
        # themselves need root.  Use passwordless sudo only when it exists and
        # keep the run bounded to two one-second measurements.
        if [[ "${state}" == "loaded" ]] && sudo -n true >/dev/null 2>&1; then
            {
                printf '\n$ sudo -n env %s openssl speed -seconds 1 -engine kae rsa2048\n' "${kae_env[*]}"
                sudo -n env "${kae_env[@]}" openssl speed -seconds 1 -engine kae rsa2048 2>&1 | tail -n 4 || \
                    printf '[probe] KAE rsa2048 speed failed as root\n'
                printf '\n$ sudo -n env %s openssl speed -seconds 1 -evp aes-128-cbc\n' "${kae_env[*]}"
                sudo -n env "${kae_env[@]}" openssl speed -seconds 1 -evp aes-128-cbc 2>&1 | tail -n 3 || \
                    printf '[probe] KAE aes-128-cbc speed failed as root\n'
                printf '\n$ openssl speed -seconds 1 -evp aes-128-cbc   # software baseline\n'
                openssl speed -seconds 1 -evp aes-128-cbc 2>&1 | tail -n 3 || \
                    printf '[probe] software aes-128-cbc speed failed\n'
            } >> "${KAE_PROBE_LOG}" 2>&1
            if sudo -n env "${kae_env[@]}" openssl speed -seconds 1 -engine kae rsa2048 >/dev/null 2>&1; then
                ops="root-accelerated"
            else
                ops="root-denied"
            fi
        elif [[ "${state}" == "loaded" ]]; then
            ops="no-sudo"
        fi
    fi
    printf 'kae_engine=%s\n' "${state}" >> "${KAE_PROBE_LOG}"
    printf 'kae_ops=%s\n' "${ops}" >> "${KAE_PROBE_LOG}"
    log_message "KAE engine: ${state} (ops: ${ops})"
    return 0
}

# The accelerator nodes are created 0600 root:root, so a container started with
# --user <runner uid> can neither see nor open them.  Measure that instead of
# assuming it, then let the reason land in the record.
probe_kae_container_access() {
    local state="unavailable"

    printf '\n===== container device access =====\n' >> "${KAE_PROBE_LOG}"
    if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
        printf 'container_access=docker-unavailable\n' >> "${KAE_PROBE_LOG}"
        log_message "KAE container access: docker-unavailable"
        return 0
    fi
    if ! prepare_envoy_container_image >/dev/null 2>&1; then
        printf 'container_access=image-unavailable\n' >> "${KAE_PROBE_LOG}"
        log_message "KAE container access: image-unavailable"
        return 0
    fi

    docker run --rm --network=none --entrypoint bash "${ENVOY_CONTAINER_IMAGE}" -c \
        'ls -l /dev/hisi_* 2>&1 || echo "(no /dev/hisi_* without --device)"; ls /sys/class/uacce 2>&1 | head -n 3' \
        >> "${KAE_PROBE_LOG}" 2>&1 || true
    docker run --rm --network=none --device=/dev/hisi_hpre-2 --entrypoint bash "${ENVOY_CONTAINER_IMAGE}" -c \
        'ls -l /dev/hisi_hpre-2; if [ -r /dev/hisi_hpre-2 ]; then echo ROOT_READABLE; else echo ROOT_NOT_READABLE; fi' \
        >> "${KAE_PROBE_LOG}" 2>&1 || true
    docker run --rm --network=none --device=/dev/hisi_hpre-2 --user "$(id -u):$(id -g)" --entrypoint bash "${ENVOY_CONTAINER_IMAGE}" -c \
        'if [ -r /dev/hisi_hpre-2 ]; then echo USER_READABLE; else echo USER_NOT_READABLE; fi' \
        >> "${KAE_PROBE_LOG}" 2>&1 || true

    if grep -q '^USER_READABLE$' "${KAE_PROBE_LOG}"; then
        state="user-readable"
    elif grep -q '^ROOT_READABLE$' "${KAE_PROBE_LOG}"; then
        state="root-only"
    elif grep -q '^ROOT_NOT_READABLE$' "${KAE_PROBE_LOG}"; then
        state="not-readable"
    fi
    printf 'container_access=%s\n' "${state}" >> "${KAE_PROBE_LOG}"
    log_message "KAE container access: ${state}"
    return 0
}

kae_probe_verdict() {
    local key value out=""
    for key in uacce_devices device_nodes kae_engine kae_ops container_access kae_hardware engine_openssl container35_kae_engine container35_kae_rsa; do
        value="$(sed -nE "s/^${key}=//p" "${KAE_PROBE_LOG}" | head -n 1)"
        out="${out}${key}=${value:-unknown} "
    done
    printf '%s\n' "${out% }"
}

# ---------------------------------------------------------------------------
# Real optimized build: compile Envoy inside the task container against the
# container's system OpenSSL 3.0.x so the KAE engine can be loaded at runtime.
#
# Why the container has to run as root: the KAE driver creates /dev/hisi_* as
# 0600 root:root, and only root can open them (measured, see
# container_access=root-only).  The container gets exactly those device nodes
# via --device; there is no --privileged, no added capability, no host
# namespace and no change to the host itself.
# ---------------------------------------------------------------------------
require_kae_ready() {
    local key value
    for key in kae_hardware kae_engine kae_ops; do
        value="$(sed -nE "s/^${key}=//p" "${KAE_PROBE_LOG}" | head -n 1)"
        case "${key}:${value}" in
            kae_hardware:present|kae_engine:loaded|kae_ops:root-accelerated) ;;
            *)
                log_message "ERROR: KAE is not usable for the optimized build (${key}=${value:-unknown})"
                return 30
                ;;
        esac
    done
    log_message "KAE is ready: hardware present, engine loaded, hardware offload measured as root"
}

# The container only sees the task work dir, so stage the engine and its UADK
# dependencies there instead of touching the host or installing packages.
# GitHub is the only external dependency here and its throughput swings from
# 6 MB/s to "connect timed out" within minutes.  Retry the whole transfer and
# resume from the partial file (`-C -`) so a dropped connection does not throw
# away the bytes already received.  Restart from scratch only when the server
# refuses range requests.
fetch_with_retries() {
    local url="$1" output="$2"
    local attempt max="${FETCH_ATTEMPTS:-8}" rc=1 candidate
    local -a candidates=("${url}")

    # github.com is unreachable or crawl-slow from the runner, but the proxy the
    # checkout already trusts serves the same object at MB/s.  Alternate between
    # the proxy and the direct URL so a proxy outage cannot wedge the stage.
    if [[ -n "${ENVOY_GITHUB_PROXY}" && "${url}" == https://github.com/* ]]; then
        candidates=("${ENVOY_GITHUB_PROXY%/}/${url}" "${url}")
    fi
    for ((attempt = 1; attempt <= max; attempt++)); do
        candidate="${candidates[$(( (attempt - 1) % ${#candidates[@]} ))]}"
        rc=0
        curl -fsSL -C - --retry 2 --retry-delay 3 --retry-all-errors \
            --connect-timeout 30 --max-time 900 -o "${output}" "${candidate}" || rc=$?
        if (( rc == 0 )); then
            return 0
        fi
        if (( rc == 33 || rc == 36 )); then
            rm -f "${output}"
        fi
        log_message "download attempt ${attempt}/${max} failed (curl ${rc}) for ${candidate}"
        sleep 5
    done
    return 1
}

# File name of the Bazel release binary for one version/architecture, matching
# the layout of https://releases.bazel.build/<version>/release/<name>.
envoy_bazel_binary_name() {
    local version="$1" arch="$2"
    case "${arch}" in
        aarch64) printf 'bazel-%s-linux-arm64\n' "${version}" ;;
        x86_64) printf 'bazel-%s-linux-x86_64\n' "${version}" ;;
        *) return 1 ;;
    esac
}

# Pinned digest for the pair that has been verified against the official
# release; any other version falls back to a size plus ELF-header check.
envoy_expected_bazel_sha256() {
    local version="$1" arch="$2"
    if [[ -n "${ENVOY_BAZEL_BINARY_SHA256}" &&
          "${version}" == "7.7.1" && "${arch}" == "aarch64" ]]; then
        printf '%s\n' "${ENVOY_BAZEL_BINARY_SHA256}"
    fi
}

# Download the pinned Bazel binary on the host and verify it before it is
# copied into the container.  Runs on the host on purpose: the host can resume
# and retry a download, and the result is cached in the task work dir.
#
# Local-first: the pipeline pre-places the exact release file (for aarch64 the
# name really is bazel-7.7.1-linux-arm64, not ...-aarch64) in
# ${ENVOY_OFFLINE_DIR}; when it is there and matches the pinned digest, the
# binary is installed into the work dir with no network access at all.
stage_bazel_binary() {
    local version="$1" output="$2" arch="${EXPECTED_ARCH}"
    local name url expected actual size magic attempt
    local offline_binary

    name="$(envoy_bazel_binary_name "${version}" "${arch}")" || {
        log_message "ERROR: no Bazel binary mapping for architecture ${arch}"
        return 30
    }
    offline_binary="${ENVOY_OFFLINE_DIR}/${name}"
    expected="$(envoy_expected_bazel_sha256 "${version}" "${arch}")"
    if [[ -f "${offline_binary}" ]]; then
        # Verify the offline copy before trusting it: a wrong file here would
        # otherwise poison every later build from the shared work dir.
        size="$(wc -c < "${offline_binary}" | tr -d ' ')"
        magic="$(head -c 4 "${offline_binary}" 2>/dev/null | od -An -tx1 | tr -d ' \n')"
        if (( size < 10000000 )) || [[ "${magic}" != "7f454c46" ]]; then
            log_message "ERROR: ${offline_binary} is not a usable Bazel binary (size=${size} magic=${magic})"
            log_message "ERROR: replace it with the real release file or remove it to allow a download"
            return 30
        fi
        if [[ -n "${expected}" ]]; then
            actual="$(sha256sum "${offline_binary}" | awk '{print $1}')"
            if [[ "${actual}" != "${expected}" ]]; then
                log_message "ERROR: ${offline_binary} checksum mismatch (expected ${expected}, got ${actual})"
                log_message "ERROR: replace it with the real release file or remove it to allow a download"
                return 30
            fi
        fi
        log_deps "using pre-downloaded ${name} from ${offline_binary}"
        install -m 0755 "${offline_binary}" "${output}" || return 30
        log_message "staged Bazel ${version} from the offline directory (${size} bytes, sha256 ${actual:-unpinned})"
        return 0
    fi
    url="${ENVOY_BAZEL_BINARY_BASE_URL%/}/${version}/${name}"
    for attempt in 1 2; do
        if [[ ! -s "${output}" ]]; then
            log_deps "downloading ${name} from ${url} (not found at ${offline_binary})"
            fetch_with_retries "${url}" "${output}" || {
                log_message "ERROR: could not download ${name} from ${url}"
                envoy_offline_hint "${name}" "${expected}"
                return 30
            }
        else
            log_message "reusing the Bazel ${version} binary already staged at ${output}"
        fi
        size="$(wc -c < "${output}" | tr -d ' ')"
        magic="$(head -c 4 "${output}" 2>/dev/null | od -An -tx1 | tr -d ' \n')"
        if (( size >= 10000000 )) && [[ "${magic}" == "7f454c46" ]]; then
            break
        fi
        # A truncated file left by an interrupted transfer would otherwise be
        # reused forever; drop it and fetch once more from scratch.
        log_message "WARNING: ${output} is not a usable Bazel binary (size=${size} magic=${magic}); removing it"
        rm -f "${output}"
        if (( attempt == 2 )); then
            log_message "ERROR: ${name} still does not look like a Bazel ELF binary after a fresh download"
            return 30
        fi
    done

    expected="$(envoy_expected_bazel_sha256 "${version}" "${arch}")"
    if [[ -n "${expected}" ]]; then
        actual="$(sha256sum "${output}" | awk '{print $1}')"
        [[ "${actual}" == "${expected}" ]] || {
            log_message "ERROR: ${name} checksum mismatch (expected ${expected}, got ${actual})"
            envoy_offline_hint "${name}" "${expected}"
            return 30
        }
        log_message "Bazel ${version} binary verified (${size} bytes, sha256 ${actual})"
    else
        log_message "WARNING: no pinned sha256 for ${name}; verified size and ELF header only"
    fi
    return 0
}

# Install the staged binary next to bazelisk and prove it runs, so the build
# never depends on bazelisk's silent bootstrap download.
install_bazel_in_container() {
    local host_binary="$1"
    docker cp "${host_binary}" "${ENVOY_CONTAINER_NAME}:/usr/local/bin/bazel" || return 30
    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c '
        set -e
        chmod 0755 /usr/local/bin/bazel
        /usr/local/bin/bazel version 2>&1 | head -n 3' || return 30
}

# Bazel's repository fetches go straight to github.com, which the runner cannot
# reach.  This file rewrites only the GitHub prefixes, so every other host keeps
# bazel's normal behaviour.
write_bazel_downloader_config() {
    local path="$1"

    [[ -n "${ENVOY_GITHUB_PROXY}" ]] || return 1
    mkdir -p "$(dirname "${path}")" || return 30
    cat > "${path}" <<EOF
# Route GitHub-hosted archives through the same proxy the checkout uses.
# raw.githubusercontent.com serves several repository rule inputs directly and
# was still fetched over the slow direct route in run 48061931622.
rewrite (^https://github\.com/) ${ENVOY_GITHUB_PROXY%/}/\$1
rewrite (^https://codeload\.github\.com/) ${ENVOY_GITHUB_PROXY%/}/\$1
rewrite (^https://raw\.githubusercontent\.com/) ${ENVOY_GITHUB_PROXY%/}/\$1
rewrite (^https://objects\.githubusercontent\.com/) ${ENVOY_GITHUB_PROXY%/}/\$1
EOF
}

# A rewrite that points at an unreachable proxy would break every GitHub fetch,
# so confirm the proxy answers before handing it to bazel.  The HEAD request is
# against a small release asset and costs a second.
envoy_github_proxy_usable() {
    local probe status
    [[ -n "${ENVOY_GITHUB_PROXY}" ]] || return 1
    probe="${ENVOY_GITHUB_PROXY%/}/https://github.com/bazelbuild/bazelisk/releases/download/v1.25.0/bazelisk-linux-arm64"
    status="$(curl -sSI -o /dev/null -m 15 -w '%{http_code}' "${probe}" 2>/dev/null || true)"
    case "${status}" in
        200|206|302|307) return 0 ;;
        *) return 1 ;;
    esac
}


# A timed-out `docker exec` client does not kill its container-side child, so
# the build has to be stopped from the inside before the stage returns.
kill_bazel_in_container() {
    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c \
        'pkill -9 -f bazelisk >/dev/null 2>&1; pkill -9 -f bazel >/dev/null 2>&1; true' \
        >/dev/null 2>&1 || true
}

# Evaluate every repository the target needs with the same flags as the build.
# Failures are reported but not fatal: the build attempt that follows produces
# the authoritative error, and the repository cache keeps whatever was fetched.
# Uses source_dir / version_env / bazel_extra from build_envoy_in_container.
prefetch_envoy_repositories() {
    local log="${PERF_WORK_DIR}/build/envoy-bazel-prefetch.log"
    local rc=0

    mkdir -p "$(dirname "${log}")" || return 30
    log_message "prefetching the bazel repositories for //source/exe:envoy-static"
    docker exec --user 0 -w "${source_dir}" "${version_env[@]}" "${ENVOY_CONTAINER_NAME}" \
        bash -c "${ENVOY_BAZEL_CMD} fetch --config=openssl ${bazel_extra[*]} //source/exe:envoy-static 2>&1" \
        >> "${log}" 2>&1 || rc=$?
    if (( rc == 0 )); then
        log_message "bazel repository prefetch finished; target resolved"
    else
        log_message "WARNING: bazel repository prefetch exited rc=${rc} (log: ${log}); the build attempt decides next"
        tail -n 5 "${log}" 2>/dev/null | sed 's/^/    /' || true
    fi
    return 0
}

# Run one bazel attempt with a watchdog.  The log stays on the host (the
# network classifier reads it) and is streamed to the CI log with tail -F.
# The attempt is killed when it writes nothing for `stall` seconds or runs
# longer than `cap` seconds; both leave an explicit ::error:: annotation.
run_bazel_attempt() {
    local attempt="$1" log="$2" stall="$3" cap="$4"
    local bootstrap="${ENVOY_BAZEL_BOOTSTRAP_SECONDS:-1800}"
    local started now size last_size=0 last_change next_heartbeat pid tailer rc=0 killed=0 waited limit

    : > "${log}"
    started="$(date +%s)"
    last_change="${started}"
    next_heartbeat=$((started + 120))
    docker exec --user 0 -w "${source_dir}" "${version_env[@]}" \
        "${ENVOY_CONTAINER_NAME}" bash -c "
            ${ENVOY_BAZEL_CMD} build --config=openssl \
                --jobs=${jobs} --local_ram_resources=6144 \
                "${bazel_extra[@]}" \
                //source/exe:envoy-static 2>&1
        " >> "${log}" 2>&1 &
    pid=$!
    tail -n +1 -F "${log}" 2>/dev/null &
    tailer=$!

    while kill -0 "${pid}" 2>/dev/null; do
        sleep 20
        now="$(date +%s)"
        size="$(wc -c < "${log}" 2>/dev/null | tr -d ' ')"
        [[ -n "${size}" ]] || size=0
        if (( size != last_size )); then
            last_size="${size}"
            last_change="${now}"
        fi
        # Bazel's bootstrap/fetch phase legitimately prints nothing for a long
        # time (repository downloads report only when they finish), so give the
        # start of an attempt the wider grace budget before calling it a stall.
        limit="${stall}"
        if (( now - started < bootstrap && bootstrap > limit )); then
            limit="${bootstrap}"
        fi
        if (( now - last_change >= limit )); then
            log_message "::error::bazel attempt ${attempt} wrote no output for $((now - last_change))s (stall limit ${limit}s; bootstrap grace ${bootstrap}s); killing it"
            kill_bazel_in_container
            killed=124
            break
        fi
        if (( now - started >= cap )); then
            log_message "::error::bazel attempt ${attempt} exceeded the ${cap}s attempt budget; killing it (the persistent cache keeps the progress)"
            kill_bazel_in_container
            killed=125
            break
        fi
        if (( now >= next_heartbeat )); then
            log_message "bazel attempt ${attempt} still running: elapsed=$(envoy_format_duration $((now - started))) quiet=$((now - last_change))s log=$((size / 1048576))MiB"
            next_heartbeat=$((now + 120))
        fi
    done

    waited=0
    while kill -0 "${pid}" 2>/dev/null && (( waited < 60 )); do
        sleep 2
        waited=$((waited + 2))
    done
    if kill -0 "${pid}" 2>/dev/null; then
        kill -9 "${pid}" 2>/dev/null || true
    fi
    wait "${pid}" 2>/dev/null || rc=$?
    kill "${tailer}" 2>/dev/null || true
    wait "${tailer}" 2>/dev/null || true
    if (( killed == 125 )); then
        return 125
    fi
    if (( killed )); then
        return 124
    fi
    return "${rc}"
}

# Plan D: the packaged KAE engine is an OpenSSL 3.0 build, but KAE's own build
# script accepts any OpenSSL 3.x install path (configure only distinguishes
# 1.1.1 from 3.x).  Rebuild UADK and the engine inside the container against the
# container's OpenSSL 3.5.6 so engine and runtime share one version.
build_kae_engine_in_container() {
    local host_tarball="${PERF_WORK_DIR}/build/KAE-kae2.tar.gz"
    local offline_kae="${ENVOY_OFFLINE_DIR}/KAE-kae2.tar.gz"
    local host_log="${PERF_WORK_DIR}/build/kae-engine-build.log"
    local engine_dir="${PERF_WORK_DIR}/kae/engines35"
    local kae_src="" kae_source="missing" engine_state="missing" rsa_state="failed"
    local container_openssl="unknown" size

    mkdir -p "${PERF_WORK_DIR}/build" || return 30

    log_message "installing the KAE engine build toolchain inside the container"
    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" dnf install -y \
        gcc gcc-c++ make autoconf automake libtool pkgconf-pkg-config \
        numactl-devel libcap-devel openssl openssl-devel patch tar xz curl \
        which file || return 30
    container_openssl="$(docker exec --user 0 "${ENVOY_CONTAINER_NAME}" openssl version 2>/dev/null | awk '{print $2}')"
    container_openssl="${container_openssl:-unknown}"

    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" mkdir -p /opt/kae-src || return 30

    # Preferred source: the vendored tree that ships with this case.  It is
    # copied from the checkout, so the build needs no external network and
    # always compiles the same KAE revision.  Keep the GitHub archive as a
    # fallback for trees that do not have the vendored copy (for example an
    # older branch checked out by hand).
    if [[ -f "${KAE_VENDOR_DIR}/KAEOpensslEngine/configure.ac" &&
          -f "${KAE_VENDOR_DIR}/uadk/configure.ac" &&
          -f "${KAE_VENDOR_DIR}/scripts/buildScript/build_uadk.sh" &&
          -f "${KAE_VENDOR_DIR}/VERSION" ]]; then
        log_message "staging the vendored KAE source from ${KAE_VENDOR_DIR}"
        docker exec --user 0 "${ENVOY_CONTAINER_NAME}" rm -rf /opt/kae-src/KAE || return 30
        docker cp "${KAE_VENDOR_DIR}" "${ENVOY_CONTAINER_NAME}:/opt/kae-src/KAE" || {
            log_message "ERROR: could not copy the vendored KAE source into the container"
            return 30
        }
        kae_src="/opt/kae-src/KAE"
        kae_source="vendored"
        log_message "KAE source tree: ${kae_src} (vendored, ${KAE_VENDOR_REF})"
    else
        log_message "the vendored KAE source is absent (${KAE_VENDOR_DIR}); falling back to the GitHub archive"
        # The repository default branch is "kae2" and the archive expands to
        # KAE-kae2/, so the source directory is resolved instead of assumed.
        if [[ ! -s "${host_tarball}" ]]; then
            # Same local-first rule as the other assets: a pre-placed archive in
            # the read-only offline directory avoids the flaky GitHub transfer.
            if [[ -f "${offline_kae}" ]]; then
                log_deps "using pre-downloaded KAE-kae2.tar.gz from ${offline_kae}"
                install -m 0644 "${offline_kae}" "${host_tarball}" || return 30
            else
                log_deps "downloading KAE-kae2.tar.gz from https://github.com/kunpengcompute/KAE/archive/refs/heads/kae2.tar.gz (not found at ${offline_kae})"
                fetch_with_retries \
                    "https://github.com/kunpengcompute/KAE/archive/refs/heads/kae2.tar.gz" \
                    "${host_tarball}" || {
                    log_message "ERROR: could not download the KAE source archive"
                    envoy_offline_hint "KAE-kae2.tar.gz"
                    return 30
                }
            fi
        fi
        size="$(wc -c < "${host_tarball}" 2>/dev/null || echo 0)"
        log_message "KAE source archive: ${host_tarball} (${size} bytes)"
        [[ "${size}" -gt 1000000 ]] || {
            log_message "ERROR: the KAE source archive is too small (${size} bytes)"
            return 30
        }

        docker cp "${host_tarball}" "${ENVOY_CONTAINER_NAME}:/opt/kae-src/KAE.tar.gz" || {
            log_message "ERROR: could not copy the KAE source archive into the container"
            return 30
        }
        docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c "
            set -e
            cd /opt/kae-src
            rm -rf KAE-*
            tar -xzf KAE.tar.gz
            ls -d /opt/kae-src/KAE-*
        " >> "${KAE_PROBE_LOG}" 2>&1 || {
            log_message "ERROR: could not extract the KAE source archive"
            return 30
        }
        kae_src="$(docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c 'ls -d /opt/kae-src/KAE-* 2>/dev/null | head -n 1')"
        kae_source="github-archive"
        log_message "KAE source tree: ${kae_src} (github archive)"
    fi
    [[ -n "${kae_src}" ]] && docker exec --user 0 "${ENVOY_CONTAINER_NAME}" test -d "${kae_src}/KAEOpensslEngine" || {
        log_message "ERROR: the KAE source has no KAEOpensslEngine directory"
        return 30
    }
    printf 'kae_source=%s\nkae_source_ref=%s\n' "${kae_source}" "${KAE_VENDOR_REF}" >> "${KAE_PROBE_LOG}"

    log_message "building UADK inside the container against OpenSSL ${container_openssl}"
    if ! docker exec --user 0 -w "${kae_src}" "${ENVOY_CONTAINER_NAME}" bash -c \
        "bash scripts/buildScript/build_uadk.sh uadk" > "${PERF_WORK_DIR}/build/uadk-build.log" 2>&1; then
        log_message "ERROR: the UADK build failed inside the container"
        tail -n 20 "${PERF_WORK_DIR}/build/uadk-build.log" >> "${KAE_PROBE_LOG}" 2>/dev/null || true
        return 30
    fi

    log_message "building the KAE engine against /usr (OpenSSL ${container_openssl})"
    if ! docker exec --user 0 -w "${kae_src}" "${ENVOY_CONTAINER_NAME}" bash -c \
        "bash scripts/buildScript/build_engine.sh engine3 /usr" > "${PERF_WORK_DIR}/build/kae-engine.log" 2>&1; then
        log_message "ERROR: the KAE engine build failed inside the container"
        tail -n 20 "${PERF_WORK_DIR}/build/kae-engine.log" >> "${KAE_PROBE_LOG}" 2>/dev/null || true
        return 30
    fi

    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" test -f /usr/local/lib/engines-3.0/kae.so || {
        log_message "ERROR: the rebuilt KAE engine is missing from /usr/local/lib/engines-3.0"
        return 30
    }

    if docker exec --user 0 --env "OPENSSL_ENGINES=/usr/local/lib/engines-3.0" \
        --env "LD_LIBRARY_PATH=/usr/local/lib" \
        "${ENVOY_CONTAINER_NAME}" openssl engine -t -c kae >/dev/null 2>&1; then
        engine_state="loaded"
    fi

    {
        printf '\n===== KAE engine rebuilt against the container OpenSSL =====\n'
        docker exec --user 0 --env "OPENSSL_ENGINES=/usr/local/lib/engines-3.0" \
            --env "LD_LIBRARY_PATH=/usr/local/lib" "${ENVOY_CONTAINER_NAME}" bash -c '
                openssl version
                echo "--- engine ---"
                openssl engine -t -c kae 2>&1 || echo "[probe] engine load failed"
                echo "--- speed with engine ---"
                openssl speed -seconds 1 -engine kae rsa2048 2>&1 | tail -n 4 || echo "[probe] engine speed failed"
                echo "--- software baseline ---"
                openssl speed -seconds 1 rsa2048 2>&1 | tail -n 4 || echo "[probe] software speed failed"
            ' >> "${KAE_PROBE_LOG}" 2>&1
    }

    if [[ "${engine_state}" == loaded ]] && \
       docker exec --user 0 --env "OPENSSL_ENGINES=/usr/local/lib/engines-3.0" \
        --env "LD_LIBRARY_PATH=/usr/local/lib" \
        "${ENVOY_CONTAINER_NAME}" openssl speed -seconds 1 -engine kae rsa2048 >/dev/null 2>&1; then
        rsa_state="offloaded"
    fi

    docker cp "${ENVOY_CONTAINER_NAME}:/usr/local/lib/engines-3.0" "${engine_dir}" >/dev/null 2>&1 || true
    restore_work_dir_ownership

    printf 'engine_openssl=%s\n' "${container_openssl}" >> "${KAE_PROBE_LOG}"
    printf 'container35_kae_engine=%s\n' "${engine_state}" >> "${KAE_PROBE_LOG}"
    printf 'container35_kae_rsa=%s\n' "${rsa_state}" >> "${KAE_PROBE_LOG}"
    log_message "KAE rebuilt engine: openssl=${container_openssl} engine=${engine_state} rsa=${rsa_state}"
    return 0
}

# The engine we stage comes from the host's KAE 2.2.0 package, which is an
# OpenSSL 3.0-series build, while the task container ships OpenSSL 3.5.6 and
# Envoy's OpenSSL support needs >=3.5 at runtime.  OpenSSL does not guarantee
# ABI compatibility across minor releases, so whether the staged engine loads
# into the container's libcrypto has to be measured, not assumed.
restore_work_dir_ownership() {
    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" \
        chown -R "$(id -u):$(id -g)" "${PERF_WORK_DIR}" >/dev/null 2>&1 || \
        log_message "WARNING: failed to hand ${PERF_WORK_DIR} back to the runner user"
}

build_envoy_in_container() {
    local build_root="/opt/envoy-build"
    local source_dir="${build_root}/envoy-${SOFTWARE_VERSION}"
    local host_log="${PERF_WORK_DIR}/build/envoy-bazel-build.log"
    local host_tarball="${PERF_WORK_DIR}/build/envoy-v${SOFTWARE_VERSION}.tar.gz"
    local offline_tarball="${ENVOY_OFFLINE_DIR}/envoy-v${SOFTWARE_VERSION}.tar.gz"
    local host_bazelisk="${PERF_WORK_DIR}/build/bazelisk-linux-arm64"
    local offline_bazelisk="${ENVOY_OFFLINE_DIR}/bazelisk-linux-arm64"
    local host_bazel="" bazel_version="" tarball_size
    local jobs="${ENVOY_BUILD_JOBS:-3}"

    mkdir -p "${PERF_WORK_DIR}/build" || return 30

    envoy_phase_begin "envoy-toolchain"
    log_message "installing the Envoy build toolchain inside the container"
    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" dnf install -y \
        git python3 python3-devel clang lld llvm-devel gcc gcc-c++ make \
        patch unzip zip which tar xz curl wget perl libtool autoconf automake \
        cmake ninja-build libstdc++-devel glibc-devel openssl openssl-devel \
        zlib zlib-devel libcap libcap-devel || return 30

    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c '
        set -e
        test -f /usr/include/openssl/ssl.h
        test -f /usr/lib64/libssl.so.3
        test -f /usr/lib64/libcrypto.so.3
        openssl version' || {
        log_message "ERROR: the container OpenSSL development files are missing (openssl-devel)"
        return 30
    }
    envoy_phase_end 0

    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c 'clang --version | head -n 1' || return 30

    # Everything below stays inside the container filesystem so the shared work
    # dir never receives root-owned trees; only the final binary and the build
    # log are copied out and handed back to the runner user.
    #
    # Local-first: a pre-placed source archive in the offline directory wins over
    # the network (github.com on the runner times out at random).  Both paths end
    # with a size floor, because a truncated archive only fails much later inside
    # tar and wastes the rest of the stage.
    if [[ ! -s "${host_tarball}" ]]; then
        if [[ -f "${offline_tarball}" ]]; then
            log_deps "using pre-downloaded envoy-v${SOFTWARE_VERSION}.tar.gz from ${offline_tarball}"
            install -m 0644 "${offline_tarball}" "${host_tarball}" || return 30
        else
            log_deps "downloading envoy-v${SOFTWARE_VERSION}.tar.gz from https://github.com/envoyproxy/envoy/archive/refs/tags/v${SOFTWARE_VERSION}.tar.gz (not found at ${offline_tarball})"
            fetch_with_retries \
                "https://github.com/envoyproxy/envoy/archive/refs/tags/v${SOFTWARE_VERSION}.tar.gz" \
                "${host_tarball}" || {
                log_message "ERROR: could not download the Envoy ${SOFTWARE_VERSION} source archive"
                envoy_offline_hint "envoy-v${SOFTWARE_VERSION}.tar.gz"
                return 30
            }
        fi
    fi
    tarball_size="$(wc -c < "${host_tarball}" 2>/dev/null | tr -d ' ')"
    tarball_size="${tarball_size:-0}"
    if (( tarball_size < 1000000 )); then
        log_message "ERROR: the Envoy ${SOFTWARE_VERSION} source archive is too small (${tarball_size} bytes): ${host_tarball}"
        rm -f "${host_tarball}"
        envoy_offline_hint "envoy-v${SOFTWARE_VERSION}.tar.gz"
        return 30
    fi
    log_message "Envoy source archive ready: ${host_tarball} (${tarball_size} bytes)"
    envoy_phase_begin "envoy-source"
    log_message "extracting the Envoy ${SOFTWARE_VERSION} source inside the container"
    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" mkdir -p "${build_root}" || return 30
    docker cp "${host_tarball}" "${ENVOY_CONTAINER_NAME}:${build_root}/envoy.tar.gz" || return 30
    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c "
        set -e
        rm -rf '${source_dir}'
        tar -xzf '${build_root}/envoy.tar.gz' -C '${build_root}'
        test -f '${source_dir}/.bazelversion'
        # envoy-static is stamped, so bazel runs bazel/get_workspace_status,
        # which shells out to git; a release tarball has no .git and the
        # workspace-status action then fails the whole build (run 48061931622).
        # Envoy's script accepts SOURCE_VERSION for exactly this source-build
        # case and returns BUILD_SCM_REVISION from it.
        printf '%s\n' '${SOFTWARE_VERSION}' > '${source_dir}/SOURCE_VERSION'
    " || return 30
    envoy_phase_end 0

    # Bazel itself: bazelisk would download a ~56 MB release binary from
    # releases.bazel.build inside the container, which takes tens of minutes on
    # this runner and prints nothing in a non-TTY (the stall watchdog used to
    # kill the build there).  Stage the exact version the Envoy tree pins and
    # run it directly; bazelisk remains only as a fallback.
    envoy_phase_begin "bazel-binary"
    bazel_version="$(docker exec --user 0 "${ENVOY_CONTAINER_NAME}" cat "${source_dir}/.bazelversion" 2>/dev/null | tr -d '\r')"
    [[ -n "${bazel_version}" ]] || {
        log_message "ERROR: ${source_dir}/.bazelversion is missing; cannot pin the Bazel version"
        return 30
    }
    host_bazel="${PERF_WORK_DIR}/build/$(envoy_bazel_binary_name "${bazel_version}" "${EXPECTED_ARCH}" 2>/dev/null || printf 'bazel')"
    if stage_bazel_binary "${bazel_version}" "${host_bazel}" &&
       install_bazel_in_container "${host_bazel}"; then
        ENVOY_BAZEL_CMD="/usr/local/bin/bazel"
        log_message "using the staged Bazel ${bazel_version} binary; the bazelisk bootstrap download is skipped"
    else
        log_message "WARNING: could not stage Bazel ${bazel_version}; falling back to bazelisk inside the container"
        if [[ ! -s "${host_bazelisk}" ]]; then
            # bazelisk is only a fallback, so it is not worth a mutable
            # `releases/latest` lookup: pin v1.25.0 and prefer the pre-placed
            # copy in the offline directory.
            local bazelisk_url="https://github.com/bazelbuild/bazelisk/releases/download/v1.25.0/bazelisk-linux-arm64"
            if [[ -f "${offline_bazelisk}" ]]; then
                log_deps "using pre-downloaded bazelisk-linux-arm64 from ${offline_bazelisk}"
                install -m 0755 "${offline_bazelisk}" "${host_bazelisk}" || return 30
            else
                log_deps "downloading bazelisk-linux-arm64 from ${bazelisk_url} (not found at ${offline_bazelisk})"
                fetch_with_retries "${bazelisk_url}" "${host_bazelisk}" || {
                    log_message "ERROR: could not download bazelisk-linux-arm64"
                    envoy_offline_hint "bazelisk-linux-arm64"
                    return 30
                }
            fi
        fi
        docker cp "${host_bazelisk}" "${ENVOY_CONTAINER_NAME}:/usr/local/bin/bazelisk" || return 30
        docker exec --user 0 "${ENVOY_CONTAINER_NAME}" chmod 0755 /usr/local/bin/bazelisk || return 30
        ENVOY_BAZEL_CMD="bazelisk"
    fi
    envoy_phase_end 0

    # Bazel fetches ~114 external archives while it computes the repository
    # mapping, and the Blue runner's github.com access drops at random, so a
    # handful of them time out on almost every run.  Any archive that cannot be
    # downloaded on the runner can be fetched on a host that reaches GitHub and
    # placed under its URL basename, which is how bazel matches files in
    # --distdir (it then verifies the sha256 and downloads on a mismatch).  The
    # directory is optional: without it bazel downloads.
    #
    # ENVOY_BAZEL_DISTDIR (common.sh) points at the offline directory's full
    # distdir when it exists and otherwise at the vendored copy in the checkout.
    # The files are copied into the container, so the read-only offline input is
    # never mounted or written.
    local distdir="${ENVOY_BAZEL_DISTDIR}"
    local distdir_ready=0
    if [[ -d "${distdir}" ]] && [[ -n "$(ls -A "${distdir}" 2>/dev/null)" ]]; then
        log_deps "staging $(find "${distdir}" -type f | wc -l | tr -d ' ') pre-downloaded bazel archives from ${distdir}"
        docker exec --user 0 "${ENVOY_CONTAINER_NAME}" rm -rf "${build_root}/distdir" || return 30
        docker cp "${distdir}" "${ENVOY_CONTAINER_NAME}:${build_root}/distdir" || {
            log_message "ERROR: could not copy the bazel distdir into the container"
            return 30
        }
        distdir_ready=1
    fi

    # Envoy declares ~1 GB of FIPS toolchains (fips_clang_ppc64le 586 MB,
    # fips_go_* and fips_cmake_*) that an OpenSSL build never uses, but bazel
    # fetches every declared repository while computing the repository mapping.
    # On this runner those downloads alone can take over an hour.  Point the
    # unused FIPS repositories at empty local stubs so bazel skips them; the
    # repositories that the OpenSSL selects do reference (boringssl,
    # boringssl_fips, aws_lc) are deliberately left alone.
    local stub_root="${build_root}/stubs"
    local -a stub_flags=()
    local stub
    for stub in fips_ninja fips_cmake_linux_x86_64 fips_cmake_linux_aarch64 \
                fips_go_linux_amd64 fips_go_linux_arm64 fips_go_ppc64le \
                fips_clang_ppc64le fips_cmake_src; do
        docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c "
            mkdir -p '${stub_root}/${stub}'
            : > '${stub_root}/${stub}/WORKSPACE'
            : > '${stub_root}/${stub}/BUILD.bazel'
        " || return 30
        stub_flags+=("--override_repository=${stub}=${stub_root}/${stub}")
    done
    log_message "stubbed ${#stub_flags[@]} unused FIPS toolchain repositories"

    log_message "building envoy-static with --config=openssl and ${jobs} bazel jobs"
    # --config=openssl is Envoy's only supported OpenSSL entry point: it points
    # //bazel:ssl and //bazel:crypto at the compat layer, defines
    # ENVOY_SSL_OPENSSL and disables http3.  Setting those flags directly (or
    # linking libssl/libcrypto with cc_import) is rejected by the compat layer.
    local attempts="${ENVOY_BUILD_ATTEMPTS:-8}"
    local attempt build_ok=false
    local -a version_env=() bazel_extra=(
        "--repository_cache=${ENVOY_BAZEL_CACHE_MOUNT}"
        "--http_timeout_scaling=5"
    )
    if (( distdir_ready )); then
        bazel_extra+=("--distdir=${build_root}/distdir")
    fi
    if (( ${#stub_flags[@]} )); then
        bazel_extra+=("${stub_flags[@]}")
    fi
    [[ -z "${bazel_version}" ]] || version_env+=(--env "USE_BAZEL_VERSION=${bazel_version}")

    # Direct github.com fetches fail or crawl on the runner; rewrite them to the
    # proxy the checkout already uses.  Everything else keeps bazel's defaults.
    local host_downloader_cfg="${PERF_WORK_DIR}/build/bazel-downloader.cfg"
    local container_downloader_cfg="${build_root}/bazel-downloader.cfg"
    if write_bazel_downloader_config "${host_downloader_cfg}" &&
       envoy_github_proxy_usable &&
       docker cp "${host_downloader_cfg}" "${ENVOY_CONTAINER_NAME}:${container_downloader_cfg}" >/dev/null; then
        bazel_extra+=("--experimental_downloader_config=${container_downloader_cfg}")
        log_message "rewriting bazel GitHub downloads through ${ENVOY_GITHUB_PROXY}"
    else
        log_message "WARNING: GitHub proxy is not configured or not reachable; bazel will fetch from github.com directly"
    fi

    if docker exec --user 0 -w "${source_dir}" "${version_env[@]}" "${ENVOY_CONTAINER_NAME}" bash -c \
        "${ENVOY_BAZEL_CMD} help build 2>/dev/null | grep -q experimental_repository_downloader_retries"; then
        bazel_extra+=("--experimental_repository_downloader_retries=6")
        log_message "bazel supports the repository download retry flag"
    else
        log_message "WARNING: this bazel does not expose the repository download retry flag"
    fi

    # Bazel restarts a command when a repository fetched during that command
    # rewrites itself into its canonical form (crates_universe does exactly
    # that).  In run 48061931622 the restart re-issued the build without the
    # positional target and bazel answered "requested an empty set of targets",
    # so no compilation ever started.  Fetch the repositories once up front so
    # the build command itself does not trigger that restart.
    envoy_run_phase "bazel-fetch" prefetch_envoy_repositories || return $?
    if ! docker exec --user 0 -w "${source_dir}" "${ENVOY_CONTAINER_NAME}" bash -c \
        "${ENVOY_BAZEL_CMD} query //source/exe:envoy-static 2>/dev/null" | grep -q '^//source/exe:envoy-static$'; then
        log_message "WARNING: //source/exe:envoy-static does not resolve yet; the build attempt reports the real error"
    else
        log_message "target //source/exe:envoy-static resolves before the build"
    fi
    # Every attempt resumes from the repository cache and the container's bazel
    # output base, so a random GitHub timeout only costs the missing archives.
    # The watchdog logs progress every two minutes and kills an attempt that
    # stops writing output or exceeds its budget.
    local stall="${ENVOY_BAZEL_STALL_SECONDS:-900}"
    local cap="${ENVOY_BAZEL_ATTEMPT_SECONDS:-7200}"
    local cached after_size
    cached="$(du -sh "${ENVOY_BAZEL_CACHE_DIR}" 2>/dev/null | awk '{print $1}')"
    log_message "bazel repository cache (persistent): ${ENVOY_BAZEL_CACHE_DIR} (${cached:-unknown})"
    for ((attempt = 1; attempt <= attempts; attempt++)); do
        envoy_check_build_budget || return $?
        local attempt_rc=0
        envoy_phase_begin "bazel-attempt-${attempt}/${attempts}"
        run_bazel_attempt "${attempt}" "${host_log}" "${stall}" "${cap}" || attempt_rc=$?
        envoy_phase_end "${attempt_rc}"
        after_size="$(du -sh "${ENVOY_BAZEL_CACHE_DIR}" 2>/dev/null | awk '{print $1}')"
        log_message "bazel repository cache after attempt ${attempt}: ${after_size:-unknown}"
        if (( attempt_rc == 0 )); then
            build_ok=true
            break
        fi
        log_message "bazel attempt ${attempt} failed (rc=${attempt_rc})"
        if (( attempt_rc == 124 )); then
            log_message "::error::bazel attempt ${attempt} was stopped by the stall watchdog (no output for ${stall}s); not retrying"
            tail -n 40 "${host_log}" >> "${KAE_PROBE_LOG}" 2>/dev/null || true
            break
        fi
        if (( attempt_rc == 125 )); then
            # The attempt budget is not fatal: the persistent repository cache
            # keeps every archive fetched so far, so the next attempt resumes.
            log_message "bazel attempt ${attempt} hit the ${cap}s attempt budget; the persistent repository cache keeps the progress, retrying"
            continue
        fi
        # Only a network failure is worth retrying; a deterministic compile or
        # configuration error would just burn another attempt.
        if ! grep -qE 'java\.io\.IOException|Connect timed out|Error downloading|Could not resolve|timed out|could not download Bazel|requested an empty set of targets' \
            "${host_log}" 2>/dev/null; then
            log_message "ERROR: the bazel attempt failed for a non-network reason; not retrying"
            tail -n 40 "${host_log}" >> "${KAE_PROBE_LOG}" 2>/dev/null || true
            break
        fi
    done
    if [[ "${build_ok}" != true ]]; then
        log_message "ERROR: the Envoy source build failed with every flag set"
        return 30
    fi

    mkdir -p "${INSTALL_DIR}" || return 30
    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c "
        set -e
        install -m 0755 '${source_dir}/bazel-bin/source/exe/envoy-static' '${ENVOY_BIN}'
    " || {
        restore_work_dir_ownership
        return 30
    }
    restore_work_dir_ownership
    log_message "installed the locally built Envoy into ${ENVOY_BIN} (bazel log: ${host_log})"
}

verify_envoy_binary() {
    local version_output linkage

    [[ -x "${ENVOY_BIN}" ]] || {
        log_message "ERROR: the optimized Envoy binary is missing"
        return 40
    }
    # The binary runs inside the task container; its compat layer dlopen()s the
    # container's libssl.so.3, so the version string is the reliable proof that
    # this is the OpenSSL flavour (ldd shows no libssl for dlopen builds).
    version_output="$(docker exec --user 0 "${ENVOY_CONTAINER_NAME}" "${ENVOY_BIN}" --version 2>&1)" || {
        log_message "ERROR: the optimized Envoy binary does not run inside the container: ${version_output}"
        return 40
    }
    linkage="$(docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c "env LD_LIBRARY_PATH=/usr/lib64 ldd ${ENVOY_BIN}" 2>&1 || true)"
    {
        printf '%s\n' "${version_output}"
        printf '%s\n' "${linkage}"
    } > "${RESULTS_DIR}/optimized-envoy-linkage.txt"
    if [[ "${version_output}" != *"OpenSSL"* ]]; then
        log_message "ERROR: the optimized Envoy was not built with OpenSSL: ${version_output}"
        return 30
    fi
    [[ "${version_output}" == *"${SOFTWARE_VERSION}"* ]] || {
        log_message "ERROR: the optimized Envoy version does not contain ${SOFTWARE_VERSION}: ${version_output}"
        return 40
    }
    printf '%s\n' "${SOFTWARE_VERSION}" > "${PERF_ACTUAL_VERSION_FILE}" || return 40
    log_message "optimized Envoy ${SOFTWARE_VERSION} reports the OpenSSL flavour and runs in the container"
}

envoy_optimized_is_aarch64() {
    [[ "$(normalize_architecture "${EXPECTED_ARCH:-$(uname -m)}")" == aarch64 ]]
}

# The optimized Envoy variant is the KAE (Kunpeng Accelerator Engine) build,
# which only exists for aarch64.  Failing every other architecture with 30 makes
# the optimized pipeline unbuildable on x86_64, so isolate the tuning: x86_64
# installs the official upstream stock release through the base path and records
# in build_variant.json that the tuning did not take effect.
envoy_optimized_stock_fallback() {
    local architecture
    architecture="$(normalize_architecture "${EXPECTED_ARCH:-$(uname -m)}")"
    log_message "NOTICE: KAE acceleration is aarch64-only; installing the official stock Envoy ${SOFTWARE_VERSION} for ${architecture}"
    build_envoy_base || return $?
    envoy_optimized_write_stock_variant || return $?
}

envoy_optimized_write_stock_variant() {
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_RUN_ID
    python3 - "${RESULTS_DIR}/build_variant.json" <<'PY' || return 40
import json
import os
import sys

payload = {
    "variant": "optimized",
    "software": "envoy",
    "version": os.environ["SOFTWARE_VERSION"],
    "architecture": os.environ["EXPECTED_ARCH"],
    "run_id": os.environ["PERF_RUN_ID"],
    "source": {
        "mode": "upstream-stock",
        "distribution": "official-release",
        "patch_applied": False,
    },
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": "the KAE acceleration build is aarch64-only; x86_64 installs the official stock release",
    },
    "parameters": {"variant": "optimized"},
}
with open(sys.argv[1], "w", encoding="utf-8") as handle:
    json.dump(payload, handle, ensure_ascii=True, indent=2, sort_keys=True)
PY
    [[ -s "${RESULTS_DIR}/build_variant.json" ]] || {
        log_message "ERROR: failed to write build_variant.json"
        return 40
    }
    log_message "Envoy ${SOFTWARE_VERSION} official stock release is ready (KAE tuning not in effect on ${EXPECTED_ARCH})"
}

build_envoy_optimized() {
    ENVOY_BUILD_STARTED_AT="$(date +%s)"
    log_message "optimized build budget: ${ENVOY_BUILD_BUDGET_SECONDS}s total, ${ENVOY_BAZEL_ATTEMPT_SECONDS}s per bazel attempt, ${ENVOY_BAZEL_BOOTSTRAP_SECONDS}s bootstrap grace, ${ENVOY_BAZEL_STALL_SECONDS}s without bazel output = stalled"
    initialize_runtime || return $?
    if ! envoy_optimized_is_aarch64; then
        envoy_optimized_stock_fallback || return $?
        return 0
    fi
    KAE_PROBE_LOG="${RESULTS_DIR}/kae_probe.txt"
    probe_kae_capability || return $?
    probe_kae_engine || return $?
    probe_kae_container_access || return $?
    log_message "KAE verdict: $(kae_probe_verdict)"
    require_kae_ready || return $?

    [[ -n "${K6_BIN}" && -n "${ENVOY_BIN}" ]] || {
        log_message "ERROR: build paths were not initialised (K6_BIN or ENVOY_BIN is empty)"
        return 30
    }
    install_k6_artifact || return $?
    prepare_envoy_container_image || return $?
    envoy_run_phase "container" create_envoy_container || return $?
    envoy_run_phase "kae-engine" build_kae_engine_in_container || return $?
    envoy_run_phase "envoy-build" build_envoy_in_container || return $?
    envoy_run_phase "envoy-verify" verify_envoy_binary || return $?
    log_message "optimized build finished in $(envoy_format_duration $(( $(date +%s) - ENVOY_BUILD_STARTED_AT )))"
}
