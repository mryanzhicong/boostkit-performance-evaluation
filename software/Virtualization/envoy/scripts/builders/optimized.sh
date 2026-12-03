#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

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

build_envoy_optimized() {
    initialize_runtime || return $?
    if [[ "${EXPECTED_ARCH}" != aarch64 ]]; then
        log_message "ERROR: KAE acceleration is aarch64-only, this runner is ${EXPECTED_ARCH}"
        return 30
    fi
    KAE_PROBE_LOG="${RESULTS_DIR}/kae_probe.txt"
    probe_kae_capability || return $?
    log_message "ERROR: optimized Envoy KAE build is not implemented yet; only the KAE capability probe ran (record: ${KAE_PROBE_LOG})"
    return 30
}
