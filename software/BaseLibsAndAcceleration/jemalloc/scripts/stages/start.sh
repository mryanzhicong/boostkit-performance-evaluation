#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_jemalloc_runtime() {
    local arch="$(jemalloc_arch "${EXPECTED_ARCH:-$(uname -m)}")"
    local bin=/home/runner/software/jemalloc/malloc_benchmark
    local lib="${PERF_WORK_DIR}/jemalloc-install/lib/libjemalloc.so.2"
    local runtime_env="${PERF_WORK_DIR}/jemalloc-runtime.env" variant
    jemalloc_existing_container "${arch}" "${PERF_RUN_ID}" || return $?
    if [[ -f "${runtime_env}" ]]; then
        # The build stage is the only writer of this marker; its presence means
        # the optimized build must supply the library and the runtime probe.
        # shellcheck disable=SC1090
        source "${runtime_env}"
        variant="${JEMALLOC_VARIANT:-}"
        [[ "${variant}" == optimized ]] || {
            jemalloc_log "ERROR: unexpected runtime variant in ${runtime_env}: ${variant}" >&2
            return 40
        }
        lib="${JEMALLOC_LIB:-}"
        [[ "${lib}" == "${PERF_WORK_DIR%/}"/* ]] || {
            jemalloc_log "ERROR: optimized library is outside the private work directory: ${lib}" >&2
            return 40
        }
        [[ -n "${JEMALLOC_MALLOC_CONF:-}" ]] || {
            jemalloc_log 'ERROR: optimized runtime marker does not define MALLOC_CONF' >&2
            return 40
        }
        [[ -n "${JEMALLOC_RUNTIME_CHECK:-}" && -x "${JEMALLOC_RUNTIME_CHECK}" ]] || {
            jemalloc_log 'ERROR: optimized runtime probe is missing from the marker' >&2
            return 40
        }
    fi
    jemalloc_container_exec test -s "${lib}" || {
        jemalloc_log 'ERROR: private jemalloc library is unavailable inside the container'; return 40;
    }
    [[ -s "${lib}" ]] || {
        jemalloc_log 'ERROR: private jemalloc library is missing'; return 40;
    }
    [[ -x "${bin}" ]] || { jemalloc_log "ERROR: preinstalled benchmark tool is missing: ${bin}"; return 40; }
    python3 - "${bin}" "${arch}" <<'PY'
import struct
import sys
from pathlib import Path
data = Path(sys.argv[1]).read_bytes()[:20]
machine = {"x86_64": 62, "aarch64": 183}[sys.argv[2]]
if len(data) < 20 or data[:5] != b"\x7fELF\x02" or data[5] != 1 or struct.unpack_from("<H", data, 18)[0] != machine:
    raise SystemExit("preinstalled malloc_benchmark ELF architecture mismatch")
PY
    jemalloc_log "private jemalloc library and ${arch} benchmark tool are ready"
}
