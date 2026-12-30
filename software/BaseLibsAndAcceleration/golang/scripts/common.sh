#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-1.26.9}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_VARIANT="${PERF_VARIANT:-base}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"

GO_RELEASE_URL="${GO_RELEASE_URL:-https://go.dev/dl}"
GO_OFFLINE_DIR="${GO_OFFLINE_DIR:-/home/runner/software/golang}"
BENT_MODULE_CACHE_DIR="${BENT_MODULE_CACHE_DIR:-${GO_OFFLINE_DIR}/bent-modules}"
GO_RUNTIME_ROOT="${GO_RUNTIME_ROOT:-}"
BENT_MODULE_VERSION="v0.0.0-20261009192853-4a545adeb0d5"

# Optimized variant: the Kunpeng Go fork published on the openEuler Go
# repository.  The go1.26.4 branch is the newest published branch of the 1.26
# line; it carries the nine GOEXPERIMENT features, the compiler optimizations and
# the GOARM64 extensions.  The builder syncs it to the requested 1.26.9 release
# with the verified upstream patch series, so the built toolchain reports
# go1.26.9 and the Framework version check holds.
GOLANG_FORK_URL="${GOLANG_FORK_URL:-https://gitcode.com/openeuler/golang.git}"
GOLANG_FORK_BRANCH="${GOLANG_FORK_BRANCH:-go1.26.4}"
GOLANG_FORK_COMMIT="${GOLANG_FORK_COMMIT:-8e75a03739a276bd299eda04ff41b7d4725d8ef9}"
GOLANG_UPSTREAM_BASE_VERSION="1.26.4"
GOLANG_UPSTREAM_PATCH_URL="https://github.com/golang/go/compare/go1.26.4...go1.26.9.diff"
GOLANG_UPSTREAM_PATCH_SHA256="be36b5ce3426028c8af6b907f5a6217975e486bc587587a77ff5a780f194ff15"
GOLANG_UPSTREAM_SYNC_STATUS="not-applied"
# Requested optimized switch set.  GOARM64 uses the fork spelling "rprfm" for
# range prefetch (the guide's "rpfrm" is rejected as invalid GOARM64).  The
# builder probes every entry and records the supported subset, because a
# published fork branch does not implement the full list.
GOLANG_OPT_GOARM64="${GOLANG_OPT_GOARM64:-v9.0,kpmemopt,intrinsicmatchh2,rcpc,abiinternal,rprfm}"
GOLANG_OPT_GOEXPERIMENT="${GOLANG_OPT_GOEXPERIMENT:-widetrie,stepopt,revertcopyhashkeys,clearspan,tinysize,reflectrwlock,atomicvar,prefetchmalloc,memmoveopt}"
GOLANG_OPT_GCFLAGS="${GOLANG_OPT_GCFLAGS:-all=-aggressivepatterns -d=forceinline=1 -ccmp_gen -aggressivelooprotate -bytesstringbytesopt -aggressivedse -d=aarch64ldst=all -d=blockpredict=2 -aggressiveprove}"
GOLANG_OPT_LDFLAGS="${GOLANG_OPT_LDFLAGS:-all=-funcalign=32}"
GOLANG_OPT_STRICT="${GOLANG_OPT_STRICT:-0}"
GOLANG_OPTIONS_FILE=""

GO_INSTALL_DIR=""
GO_BIN=""
GO_ARCH=""
GO_RUNTIME_DIR=""
GOLANG_BOOTSTRAP_DIR=""
GOLANG_BOOTSTRAP_SHA256=""
GOLANG_EFFECTIVE_GOARM64=""
GOLANG_EFFECTIVE_GOEXPERIMENT=""
GOLANG_EFFECTIVE_GCFLAGS=""
GOLANG_EFFECTIVE_LDFLAGS=""
GOLANG_DROPPED_GOARM64=""
GOLANG_DROPPED_GOEXPERIMENT=""
GOLANG_DROPPED_GCFLAGS=""
GOLANG_DROPPED_LDFLAGS=""
GOLANG_PROBE_VERSION=""
GOLANG_FORK_ACTUAL_COMMIT=""
GCC_VERSION_STRING=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"

log_message() {
    printf '[golang] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"
}

normalize_architecture() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

validate_variant() {
    case "${PERF_VARIANT}" in
        base|optimized) ;;
        *) log_message "ERROR: invalid build variant: ${PERF_VARIANT}"; return 10 ;;
    esac
}

configure_runtime_paths() {
    validate_variant || return $?
    case "${EXPECTED_ARCH,,}" in
        x86_64|amd64)
            EXPECTED_ARCH="x86_64"
            GO_ARCH="amd64"
            ;;
        aarch64|arm64)
            EXPECTED_ARCH="aarch64"
            GO_ARCH="arm64"
            ;;
        *)
            log_message "ERROR: unsupported expected architecture: ${EXPECTED_ARCH}"
            return 20
            ;;
    esac
    local runner_architecture
    runner_architecture="$(normalize_architecture "$(uname -m)")"
    if [[ "${runner_architecture}" != "${EXPECTED_ARCH}" ]]; then
        log_message "ERROR: expected architecture ${EXPECTED_ARCH}, runner is ${runner_architecture}"
        return 20
    fi

    if [[ -z "${PERF_RUN_ID}" ]]; then
        PERF_RUN_ID="local-$(date -u '+%Y%m%dT%H%M%SZ')-$$"
    fi
    if [[ ! "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]]; then
        log_message "ERROR: PERF_RUN_ID contains unsafe characters: ${PERF_RUN_ID}"
        return 10
    fi
    if [[ -z "${RESULTS_DIR}" ]]; then
        if [[ "${PERF_VARIANT}" == optimized ]]; then
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/optimized/${PERF_RUN_ID}"
        else
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/${PERF_RUN_ID}"
        fi
    fi
    if [[ -z "${PERF_WORK_DIR}" ]]; then
        PERF_WORK_DIR="/home/runner/boostkit-perf/golang/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    fi
    if [[ -z "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        PERF_ACTUAL_VERSION_FILE="${RESULTS_DIR}/actual-version.txt"
    fi
    if [[ -z "${GO_RUNTIME_ROOT}" ]]; then
        GO_RUNTIME_ROOT="${PERF_WORK_DIR}/runtime"
    fi
    GO_RUNTIME_DIR="${GO_RUNTIME_ROOT}"
    GO_INSTALL_DIR="${PERF_WORK_DIR}/go-install"
    GO_BIN="${GO_INSTALL_DIR}/bin/go"
    GOLANG_BOOTSTRAP_DIR="${PERF_WORK_DIR}/bootstrap-go"
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR PERF_WORK_DIR
    export PERF_ACTUAL_VERSION_FILE
    export GOLANG_BOOTSTRAP_DIR
}

initialize_runtime() {
    configure_runtime_paths || return $?
    if ! mkdir -p "${GO_RUNTIME_DIR}/tmp"; then
        log_message "ERROR: cannot create the Go runtime directory: ${GO_RUNTIME_DIR}"
        return 30
    fi
    export TMPDIR="${GO_RUNTIME_DIR}/tmp"
    mkdir -p "${RESULTS_DIR}" "${PERF_WORK_DIR}" "${TMPDIR}"
}

verify_golang_binary() {
    local actual_version actual_arch
    if [[ ! -x "${GO_BIN}" ]]; then
        log_message "ERROR: installed Go binary is missing: ${GO_BIN}"
        return 40
    fi
    actual_version="$("${GO_BIN}" version | awk '{print $3}' | sed 's/^go//')" || return 40
    actual_arch="$("${GO_BIN}" env GOARCH)" || return 40
    if [[ "${actual_version}" != "${SOFTWARE_VERSION}" || "${actual_arch}" != "${GO_ARCH}" ]]; then
        log_message "ERROR: installed Go is ${actual_version}/${actual_arch}, expected ${SOFTWARE_VERSION}/${GO_ARCH}"
        return 40
    fi
    printf '%s\n' "${actual_version}" > "${PERF_ACTUAL_VERSION_FILE}"
}

configure_go_environment() {
    export GOROOT="${GO_INSTALL_DIR}"
    # Bent invokes the Go command by its basename while it prepares each
    # official benchmark module.  Make this task's Go installation available
    # to those child processes instead of relying on a runner-wide Go command.
    export PATH="${GO_INSTALL_DIR}/bin:${PATH}"
    export GOCACHE="${GO_RUNTIME_DIR}/go-cache"
    export GOMODCACHE="${GO_RUNTIME_DIR}/go-mod-cache"
    export GOPATH="${GO_RUNTIME_DIR}/gopath"
    export GOTOOLCHAIN=local
    export GOENV=off
    export GOWORK=off
    if [[ "${PERF_DIRECT_NETWORK:-}" == "true" ]]; then
        export GOPROXY=direct
    else
        export GOPROXY="https://repo.huaweicloud.com/repository/goproxy/|https://goproxy.cn"
    fi
    export GOSUMDB="${GOSUMDB:-sum.golang.org}"
    unset GOFLAGS GO111MODULE GOOS GOARCH GOARM GOARM64 GOAMD64 GOEXPERIMENT
}
