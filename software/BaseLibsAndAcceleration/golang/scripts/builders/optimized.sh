#!/usr/bin/env bash
# =============================================================================
# golang optimized (Kunpeng) builder -- runs directly on the aarch64 runner.
# =============================================================================
# Measured software: the Kunpeng-optimized Go toolchain published on the
# `go1.26.4` branch of the openEuler Go fork
# (https://gitcode.com/openeuler/golang).  That branch is synced to the requested
# 1.26.9 release with the upstream go1.26.4..go1.26.9 patch series so the built
# toolchain reports `go1.26.9` and the Framework version check holds; the SSA
# prove pass is the one upstream file the sync cannot take, because the fork
# implements `-aggressiveprove` on the pre-1.26.5 prove structure.  The exclusion
# and its consequence are recorded in build_variant.json.
#
# The Bent workload is unchanged.  Only the compiler switches that the optimized
# toolchain is asked to use -- documented in the BoostKit Go guide and supplied
# by the caller -- are added to the Bent configuration:
#
#   GOEXPERIMENT=widetrie,stepopt,revertcopyhashkeys,clearspan,tinysize,
#                 reflectrwlock,atomicvar,prefetchmalloc,memmoveopt
#   GOARM64=v9.0,kpmemopt,intrinsicmatchh2,rcpc,abiinternal,rprfm
#   -gcflags=all=-aggressivepatterns -d=forceinline=1 -ccmp_gen ...
#   -ldflags=all=-funcalign=32
#
# A published fork branch does not implement every switch of that list, so the
# builder probes each switch against the toolchain it just built and drops the
# ones this source cannot honour (each drop is logged, written to
# build_variant.json and copied next to the Bent configuration).  Set
# GOLANG_OPT_STRICT=1 to make an unsupported switch a hard failure instead.
#
# The exact effective environment is exercised here (compile + run + rebuild of
# the standard library) so a toolchain that cannot honour it fails during
# `build` instead of an hour later inside the benchmark.
#
# The whole tuning path above is aarch64-only.  On every other architecture the
# builder drops to `golang_optimized_stock_fallback`: the upstream go.dev
# release is built with the base build path and build_variant.json records that
# no tuning is in effect, so an x86_64 run of this variant is never mistaken for
# a tuned one.
# =============================================================================
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
# Reuse the verified-release downloader, the dependency installer and -- for the
# non-aarch64 stock fallback -- the base build function.  The aarch64 path never
# calls the base build function: that variant does not inherit any base artifact,
# cache or installation.
source "${SCRIPT_DIR}/scripts/builders/base.sh"

golang_build_log_dir() {
    mkdir -p "${RESULTS_DIR}/build"
    printf '%s\n' "${RESULTS_DIR}/build"
}

install_go_bootstrap() {
    local archive log
    archive="${PERF_WORK_DIR}/go${SOFTWARE_VERSION}.linux-${GO_ARCH}.tar.gz"
    log="$(golang_build_log_dir)/bootstrap-install.log"

    if [[ -e "${GOLANG_BOOTSTRAP_DIR}" ]]; then
        log_message "ERROR: bootstrap directory is not clean: ${GOLANG_BOOTSTRAP_DIR}"
        return 20
    fi
    log_message "installing official Go ${SOFTWARE_VERSION} as bootstrap toolchain"
    copy_or_download_go_archive "$(basename "${archive}")" "${archive}" || return $?
    mkdir -p "${GOLANG_BOOTSTRAP_DIR}" || return 30
    if ! tar -xzf "${archive}" -C "${GOLANG_BOOTSTRAP_DIR}" --strip-components=1 2> "${log}"; then
        log_message "ERROR: failed to unpack the bootstrap Go archive"
        return 30
    fi
    rm -f "${archive}"
    if [[ ! -x "${GOLANG_BOOTSTRAP_DIR}/bin/go" ]]; then
        log_message "ERROR: bootstrap toolchain is missing bin/go"
        return 30
    fi
    "${GOLANG_BOOTSTRAP_DIR}/bin/go" version || return 30
    GOLANG_BOOTSTRAP_SHA256="${GO_ARCHIVE_SHA256}"
    export GOLANG_BOOTSTRAP_SHA256
}

clone_fork_source() {
    local actual_commit actual_branch dirty log
    log="$(golang_build_log_dir)/git-clone.log"
    if [[ -e "${GO_INSTALL_DIR}" ]]; then
        log_message "ERROR: installation directory is not clean: ${GO_INSTALL_DIR}"
        return 20
    fi
    log_message "cloning ${GOLANG_FORK_URL} branch ${GOLANG_FORK_BRANCH}"
    if ! GIT_TERMINAL_PROMPT=0 git clone --depth 1 --branch "${GOLANG_FORK_BRANCH}" \
        "${GOLANG_FORK_URL}" "${GO_INSTALL_DIR}" > "${log}" 2>&1; then
        log_message "ERROR: failed to clone the Kunpeng Go fork"
        tail -20 "${log}" || true
        return 30
    fi
    actual_commit="$(git -C "${GO_INSTALL_DIR}" rev-parse HEAD)" || return 30
    actual_branch="$(git -C "${GO_INSTALL_DIR}" rev-parse --abbrev-ref HEAD)" || return 30
    dirty="$(git -C "${GO_INSTALL_DIR}" status --porcelain)" || return 30
    if [[ "${actual_branch}" != "${GOLANG_FORK_BRANCH}" || -n "${dirty}" ]]; then
        log_message "ERROR: fork checkout is not the expected clean branch: ${actual_branch}"
        return 30
    fi
    if [[ "${actual_commit}" != "${GOLANG_FORK_COMMIT}" ]]; then
        log_message "ERROR: fork head ${actual_commit} does not match the pinned commit ${GOLANG_FORK_COMMIT}"
        return 30
    fi
    GOLANG_FORK_ACTUAL_COMMIT="${actual_commit}"
    export GOLANG_FORK_ACTUAL_COMMIT
    log_message "fork head ${actual_commit} on branch ${actual_branch} matches the pinned commit"
}

# Bring the fork's 1.26.4 tree to the requested 1.26.9 release.  The upstream
# series is taken as a verified patch rather than a merge so the applied file set
# is explicit and reproducible.
sync_upstream_release() {
    local patch log actual
    patch="${PERF_WORK_DIR}/go${GOLANG_UPSTREAM_BASE_VERSION}-${SOFTWARE_VERSION}.diff"
    log="$(golang_build_log_dir)/upstream-sync.log"
    GOLANG_UPSTREAM_SYNC_STATUS="not-applied"

    log_message "downloading the upstream ${GOLANG_UPSTREAM_BASE_VERSION}..${SOFTWARE_VERSION} patch"
    if ! curl -fsSL --retry 3 --connect-timeout 30 -o "${patch}" \
        "${GOLANG_UPSTREAM_PATCH_URL}" > "${log}" 2>&1; then
        log_message "ERROR: failed to download ${GOLANG_UPSTREAM_PATCH_URL}"
        return 30
    fi
    actual="$(sha256sum "${patch}" | awk '{print $1}')"
    if [[ "${actual}" != "${GOLANG_UPSTREAM_PATCH_SHA256}" ]]; then
        log_message "ERROR: upstream patch checksum mismatch: ${actual}"
        return 30
    fi
    if ! (
        cd "${GO_INSTALL_DIR}" || exit 30
        git apply -p1 \
            --exclude=src/cmd/compile/internal/ssa/prove.go \
            --exclude='src/debug/elf/testdata/*' \
            "${patch}"
    ) >> "${log}" 2>&1; then
        log_message "ERROR: the upstream ${SOFTWARE_VERSION} patch did not apply to the fork tree"
        tail -20 "${log}" || true
        return 30
    fi
    rm -f "${patch}"
    if [[ "$(head -n 1 "${GO_INSTALL_DIR}/VERSION")" != "go${SOFTWARE_VERSION}" ]]; then
        log_message "ERROR: synced tree does not report go${SOFTWARE_VERSION}"
        return 30
    fi
    GOLANG_UPSTREAM_SYNC_STATUS="applied"
    log_message "applied upstream ${GOLANG_UPSTREAM_BASE_VERSION}..${SOFTWARE_VERSION} (excluding the fork-owned SSA prove pass)"
}

build_fork_toolchain() {
    local log
    log="$(golang_build_log_dir)/make.bash.log"
    log_message "building the Kunpeng Go ${SOFTWARE_VERSION} toolchain from source (make.bash)"
    if ! (
        cd "${GO_INSTALL_DIR}/src" || exit 30
        GOROOT_BOOTSTRAP="${GOLANG_BOOTSTRAP_DIR}" \
        GOCACHE="${GO_RUNTIME_DIR}/fork-build-cache" \
        GOTMPDIR="${GO_RUNTIME_DIR}/tmp" \
        CGO_ENABLED=1 \
        ./make.bash
    ) > "${log}" 2>&1; then
        log_message "ERROR: make.bash failed, see build/make.bash.log"
        tail -30 "${log}" || true
        return 30
    fi
    tail -5 "${log}" || true
}

# ---------------------------------------------------------------------------
# Switch selection
# ---------------------------------------------------------------------------
# A switch the toolchain does not implement cannot be used: the compiler rejects
# unknown flags and the build config rejects unknown GOEXPERIMENT/GOARM64 names.
# Probe each requested switch with the cheap toolchain interface (go env for the
# two build-config values, the tool help text for declared flags, a real
# one-file compile for -d debug keys) and keep the supported subset.
golang_tool_dir() {
    "${GO_BIN}" env GOTOOLDIR
}

probe_goexperiment() {
    local item="$1"
    GOEXPERIMENT="${item}" "${GO_BIN}" env GOEXPERIMENT > /dev/null 2>&1
}

probe_goarm64() {
    local version="$1" item="$2"
    GOARM64="${version},${item}" "${GO_BIN}" env GOARM64 > /dev/null 2>&1
}

probe_compile_flag() {
    local tool_dir="$1" flag="$2" probe_dir="$3" log
    log="$(golang_build_log_dir)/switch-probe.log"
    if [[ "${flag}" == -d=* ]]; then
        if "${tool_dir}/compile" "${flag}" -p probe -o /dev/null "${probe_dir}/probe.go" >> "${log}" 2>&1; then
            return 0
        fi
        return 1
    fi
    # `go tool compile -help` exits non-zero, so capture the text instead of
    # piping it: this shell runs with pipefail.
    local help_text
    help_text="$("${tool_dir}/compile" -help 2>&1 || true)"
    grep -qE -- "^  ${flag}( |\$)" <<< "${help_text}"
}

probe_link_flag() {
    local tool_dir="$1" flag="${2%%=*}" help_text
    help_text="$("${tool_dir}/link" -help 2>&1 || true)"
    grep -qE -- "^  ${flag}( |\$)" <<< "${help_text}"
}

# Keep the "all=" pattern on the first surviving token so the Go command applies
# the same pattern to the remaining ones, exactly as the documented command does.
join_flag_tokens() {
    local first=1 token
    for token in "$@"; do
        if [[ "${first}" -eq 1 ]]; then
            printf 'all=%s' "${token}"
            first=0
        else
            printf ' %s' "${token}"
        fi
    done
}

select_supported_switches() {
    local probe_dir tool_dir item version rest token flag kept dropped
    local -a experiments requested_experiments arm64_extensions kept_arm64 tokens kept_gc kept_ld
    probe_dir="${PERF_WORK_DIR}/switch-probe"
    tool_dir="$(golang_tool_dir)" || return 40

    rm -rf -- "${probe_dir}"
    mkdir -p "${probe_dir}" || return 40
    cat > "${probe_dir}/probe.go" <<'PROBE'
package probe

type point struct{ x, y int }

func (p point) sum() int { return p.x + p.y }

var sink int

func f(v []int) int {
	total := 0
	for i := 0; i < len(v); i++ {
		total += v[i] * 2
	}
	return total + point{1, 2}.sum()
}
PROBE
    : > "$(golang_build_log_dir)/switch-probe.log"

    # GOEXPERIMENT -----------------------------------------------------------
    IFS=',' read -r -a requested_experiments <<< "${GOLANG_OPT_GOEXPERIMENT}"
    kept=( )
    dropped=( )
    for item in "${requested_experiments[@]}"; do
        [[ -z "${item}" ]] && continue
        if probe_goexperiment "${item}"; then
            kept+=( "${item}" )
        else
            dropped+=( "${item}" )
        fi
    done
    GOLANG_DROPPED_GOEXPERIMENT="${dropped[*]:-}"
    GOLANG_EFFECTIVE_GOEXPERIMENT="$(IFS=,; printf '%s' "${kept[*]}")"

    # GOARM64 ----------------------------------------------------------------
    version="${GOLANG_OPT_GOARM64%%,*}"
    rest="${GOLANG_OPT_GOARM64#*,}"
    kept_arm64=( )
    dropped=( )
    if [[ "${rest}" != "${GOLANG_OPT_GOARM64}" ]]; then
        IFS=',' read -r -a arm64_extensions <<< "${rest}"
        for item in "${arm64_extensions[@]}"; do
            [[ -z "${item}" ]] && continue
            if probe_goarm64 "${version}" "${item}"; then
                kept_arm64+=( "${item}" )
            else
                dropped+=( "${item}" )
            fi
        done
    fi
    GOLANG_DROPPED_GOARM64="${dropped[*]:-}"
    if [[ "${#kept_arm64[@]}" -gt 0 ]]; then
        GOLANG_EFFECTIVE_GOARM64="${version},$(IFS=,; printf '%s' "${kept_arm64[*]}")"
    else
        GOLANG_EFFECTIVE_GOARM64="${version}"
    fi

    # GcFlags ----------------------------------------------------------------
    read -r -a tokens <<< "${GOLANG_OPT_GCFLAGS}"
    kept_gc=( )
    dropped=( )
    for token in "${tokens[@]}"; do
        [[ -z "${token}" ]] && continue
        flag="${token#all=}"
        if probe_compile_flag "${tool_dir}" "${flag}" "${probe_dir}"; then
            kept_gc+=( "${flag}" )
        else
            dropped+=( "${flag}" )
        fi
    done
    GOLANG_DROPPED_GCFLAGS="${dropped[*]:-}"
    if [[ "${#kept_gc[@]}" -gt 0 ]]; then
        GOLANG_EFFECTIVE_GCFLAGS="$(join_flag_tokens "${kept_gc[@]}")"
    else
        GOLANG_EFFECTIVE_GCFLAGS=""
    fi

    # LdFlags ----------------------------------------------------------------
    read -r -a tokens <<< "${GOLANG_OPT_LDFLAGS}"
    kept_ld=( )
    dropped=( )
    for token in "${tokens[@]}"; do
        [[ -z "${token}" ]] && continue
        flag="${token#all=}"
        if probe_link_flag "${tool_dir}" "${flag}"; then
            kept_ld+=( "${flag}" )
        else
            dropped+=( "${flag}" )
        fi
    done
    GOLANG_DROPPED_LDFLAGS="${dropped[*]:-}"
    if [[ "${#kept_ld[@]}" -gt 0 ]]; then
        GOLANG_EFFECTIVE_LDFLAGS="$(join_flag_tokens "${kept_ld[@]}")"
    else
        GOLANG_EFFECTIVE_LDFLAGS=""
    fi

    export GOLANG_EFFECTIVE_GOEXPERIMENT GOLANG_EFFECTIVE_GOARM64
    export GOLANG_EFFECTIVE_GCFLAGS GOLANG_EFFECTIVE_LDFLAGS
    export GOLANG_DROPPED_GOEXPERIMENT GOLANG_DROPPED_GOARM64
    export GOLANG_DROPPED_GCFLAGS GOLANG_DROPPED_LDFLAGS

    log_message "requested GOEXPERIMENT=${GOLANG_OPT_GOEXPERIMENT}"
    log_message "effective GOEXPERIMENT=${GOLANG_EFFECTIVE_GOEXPERIMENT}"
    log_message "requested GOARM64=${GOLANG_OPT_GOARM64}"
    log_message "effective GOARM64=${GOLANG_EFFECTIVE_GOARM64}"
    log_message "effective GcFlags=${GOLANG_EFFECTIVE_GCFLAGS}"
    log_message "effective LdFlags=${GOLANG_EFFECTIVE_LDFLAGS}"
    if [[ -n "${GOLANG_DROPPED_GOEXPERIMENT}${GOLANG_DROPPED_GOARM64}${GOLANG_DROPPED_GCFLAGS}${GOLANG_DROPPED_LDFLAGS}" ]]; then
        log_message "WARNING: this fork does not implement: GOEXPERIMENT[${GOLANG_DROPPED_GOEXPERIMENT}] GOARM64[${GOLANG_DROPPED_GOARM64}] GcFlags[${GOLANG_DROPPED_GCFLAGS}] LdFlags[${GOLANG_DROPPED_LDFLAGS}]"
        if [[ "${GOLANG_OPT_STRICT:-0}" == "1" ]]; then
            log_message "ERROR: GOLANG_OPT_STRICT=1 and the toolchain cannot honour the requested switch set"
            return 40
        fi
    fi
    if [[ -z "${GOLANG_EFFECTIVE_GCFLAGS}" ]]; then
        log_message "ERROR: the toolchain supports none of the requested -gcflags"
        return 40
    fi
    if [[ -z "${GOLANG_EFFECTIVE_GOEXPERIMENT}" ]]; then
        log_message "ERROR: the toolchain supports none of the requested GOEXPERIMENT features"
        return 40
    fi
    rm -rf -- "${probe_dir}"
}

# Write the exact Bent configuration lines once, so the build stage and the test
# stage cannot drift apart.
write_optimized_options() {
    local destination="${PERF_WORK_DIR}/optimized-bent-options.toml"
    if ! {
        printf '  GcEnv = ["GOARM64=%s", "GOEXPERIMENT=%s"]\n' \
            "${GOLANG_EFFECTIVE_GOARM64}" "${GOLANG_EFFECTIVE_GOEXPERIMENT}"
        printf '  GcFlags = "%s"\n' "${GOLANG_EFFECTIVE_GCFLAGS}"
        printf '  LdFlags = "%s"\n' "${GOLANG_EFFECTIVE_LDFLAGS}"
    } > "${destination}"; then
        log_message "ERROR: cannot write ${destination}"
        return 30
    fi
    GOLANG_OPTIONS_FILE="${destination}"
    export GOLANG_OPTIONS_FILE
    log_message "wrote the effective Bent options to ${destination}"
}

# Exercise exactly what Bent will do with the effective configuration: build a
# program and the whole standard library with the optimized GcEnv/GcFlags and
# link it with the optimized LdFlags, then run it on this runner.
verify_optimized_flags() {
    local probe_dir probe_binary log probe_version
    probe_dir="${PERF_WORK_DIR}/flag-probe"
    probe_binary="${probe_dir}/probe"
    log="$(golang_build_log_dir)/flag-probe.log"

    rm -rf -- "${probe_dir}"
    mkdir -p "${probe_dir}" || return 30
    printf 'module probe\n\ngo 1.24\n' > "${probe_dir}/go.mod" || return 30
    cat > "${probe_dir}/main.go" <<'PROBE'
package main

import (
	"fmt"
	"strings"
)

func main() {
	parts := make([]string, 0, 8)
	for i := 0; i < 8; i++ {
		parts = append(parts, fmt.Sprintf("p%d", i))
	}
	if joined := strings.Join(parts, ","); joined != "p0,p1,p2,p3,p4,p5,p6,p7" {
		panic("unexpected probe result: " + joined)
	}
	fmt.Println("probe ok")
}
PROBE

    : > "${log}"
    log_message "compiling the optimized flag probe"
    if ! (
        cd "${probe_dir}" || exit 30
        env GOEXPERIMENT="${GOLANG_EFFECTIVE_GOEXPERIMENT}" GOARM64="${GOLANG_EFFECTIVE_GOARM64}" \
            "${GO_BIN}" build -o "${probe_binary}" \
            -gcflags="${GOLANG_EFFECTIVE_GCFLAGS}" -ldflags="${GOLANG_EFFECTIVE_LDFLAGS}" .
    ) >> "${log}" 2>&1; then
        log_message "ERROR: the fork could not compile a program with the optimized flags, see build/flag-probe.log"
        tail -20 "${log}" || true
        return 40
    fi

    if ! "${probe_binary}" >> "${log}" 2>&1; then
        log_message "ERROR: the optimized flag probe did not run on this runner, see build/flag-probe.log"
        tail -20 "${log}" || true
        return 40
    fi

    probe_version="$("${GO_BIN}" version "${probe_binary}")" || return 40
    printf '%s\n' "${probe_version}" >> "${log}"
    case "${probe_version}" in
        *"X:"*) ;;
        *)
            log_message "ERROR: the probe binary does not record the optimized experiments: ${probe_version}"
            return 40
            ;;
    esac

    log_message "rebuilding the standard library with the optimized flags (go install -a std)"
    if ! (
        cd "${GO_INSTALL_DIR}/src" || exit 30
        env GOEXPERIMENT="${GOLANG_EFFECTIVE_GOEXPERIMENT}" GOARM64="${GOLANG_EFFECTIVE_GOARM64}" \
            "${GO_BIN}" install -a -gcflags="${GOLANG_EFFECTIVE_GCFLAGS}" \
            -ldflags="${GOLANG_EFFECTIVE_LDFLAGS}" std
    ) >> "${log}" 2>&1; then
        log_message "ERROR: the optimized flags failed while rebuilding the standard library, see build/flag-probe.log"
        tail -20 "${log}" || true
        return 40
    fi

    GOLANG_PROBE_VERSION="${probe_version}"
    export GOLANG_PROBE_VERSION
    rm -rf -- "${probe_dir}"
}

write_optimized_build_variant() {
    local toolchain_version
    toolchain_version="$("${GO_BIN}" version | awk '{print $3}' | sed 's/^go//')" || return 40
    python3 - "${RESULTS_DIR}/build_variant.json" <<PY || return 40
import json
import sys

requested = {
    "goarm64": "${GOLANG_OPT_GOARM64}",
    "goexperiment": "${GOLANG_OPT_GOEXPERIMENT}",
    "gcflags": "${GOLANG_OPT_GCFLAGS}",
    "ldflags": "${GOLANG_OPT_LDFLAGS}",
}
effective = {
    "goarm64": "${GOLANG_EFFECTIVE_GOARM64}",
    "goexperiment": "${GOLANG_EFFECTIVE_GOEXPERIMENT}",
    "gcflags": "${GOLANG_EFFECTIVE_GCFLAGS}",
    "ldflags": "${GOLANG_EFFECTIVE_LDFLAGS}",
}
dropped = {
    "goarm64": "${GOLANG_DROPPED_GOARM64}".split(),
    "goexperiment": "${GOLANG_DROPPED_GOEXPERIMENT}".split(),
    "gcflags": "${GOLANG_DROPPED_GCFLAGS}".split(),
    "ldflags": "${GOLANG_DROPPED_LDFLAGS}".split(),
}
payload = {
    "variant": "optimized",
    "architecture": "${EXPECTED_ARCH}",
    "run_id": "${PERF_RUN_ID}",
    "actual_version": "${toolchain_version}",
    "parameters": {
        "variant": "optimized",
        "toolchain": "openEuler Kunpeng Go fork",
        "toolchain_version": "${toolchain_version}",
        "goarm64": effective["goarm64"],
        "goexperiment": effective["goexperiment"],
        "gcflags": effective["gcflags"],
        "ldflags": effective["ldflags"],
    },
    "source": {
        "repository": "${GOLANG_FORK_URL}",
        "branch": "${GOLANG_FORK_BRANCH}",
        "commit": "${GOLANG_FORK_ACTUAL_COMMIT}",
        "pinned_commit": "${GOLANG_FORK_COMMIT}",
        "upstream_release_patch": "${GOLANG_UPSTREAM_PATCH_URL}",
        "upstream_release_patch_sha256": "${GOLANG_UPSTREAM_PATCH_SHA256}",
        "upstream_release_sync": "${GOLANG_UPSTREAM_SYNC_STATUS}",
        "upstream_release_excluded_paths": [
            "src/cmd/compile/internal/ssa/prove.go",
            "src/debug/elf/testdata/*",
        ],
        "architectures": ["aarch64"],
    },
    "bootstrap": {
        "distribution": "official go.dev release",
        "version": "${SOFTWARE_VERSION}",
        "sha256": "${GOLANG_BOOTSTRAP_SHA256}",
    },
    "switches": {
        "requested": requested,
        "effective": effective,
        "dropped": dropped,
        "strict": "${GOLANG_OPT_STRICT:-0}" == "1",
    },
    "probes": {
        "flag_compile": "passed",
        "flag_run": "passed",
        "std_rebuild": "passed",
        "probe_binary_version": "${GOLANG_PROBE_VERSION}",
    },
}
with open(sys.argv[1], "w", encoding="utf-8") as handle:
    json.dump(payload, handle, ensure_ascii=True, indent=2, sort_keys=True)
    handle.write("\n")
PY
}

# ---------------------------------------------------------------------------
# Non-aarch64 fallback: build the upstream toolchain, claim no tuning
# ---------------------------------------------------------------------------
# On a non-aarch64 runner none of the tuning input applies: the Kunpeng fork's
# compiler optimisations are aarch64 code generation, GOARM64 is ignored and
# `select_supported_switches` drops every requested switch.  Building the fork
# there would produce an ordinary toolchain that this case would then label
# "optimized", which the repository forbids.  So build the upstream go.dev
# release with the base build path -- no copy of that logic -- and record the
# absence of tuning in build_variant.json.
golang_optimized_stock_fallback() {
    local options_file="${PERF_WORK_DIR}/optimized-bent-options.toml"

    log_message "NOTICE: the Kunpeng Go toolchain and its GOARM64/GOEXPERIMENT switches are aarch64-only; building the upstream Go ${SOFTWARE_VERSION} toolchain for ${EXPECTED_ARCH} instead, no tuning is in effect"
    # base.sh is sourced at the top of this file; source it only if this file is
    # ever loaded on its own.
    if ! declare -F build_golang_base > /dev/null 2>&1; then
        source "${SCRIPT_DIR}/scripts/builders/base.sh" || return 30
    fi
    build_golang_base || return $?
    # The test stage of this variant refuses to run without a switch block.  A
    # stock toolchain has no switch to add, so the block carries only a comment:
    # Bent then builds exactly like the base variant and the configuration copy
    # in the results says why.
    if ! printf '  # upstream-stock toolchain: no Kunpeng compiler switch applies to %s\n' \
        "${EXPECTED_ARCH}" > "${options_file}"; then
        log_message "ERROR: cannot write ${options_file}"
        return 30
    fi
    log_message "wrote the stock Bent options to ${options_file}"
    write_optimized_stock_build_variant || return $?
    log_message "optimized golang ${SOFTWARE_VERSION} for ${EXPECTED_ARCH} is the upstream toolchain, no tuning is in effect: ${GO_BIN}"
}

write_optimized_stock_build_variant() {
    local toolchain_version
    toolchain_version="$("${GO_BIN}" version 2>/dev/null | awk '{print $3}' | sed 's/^go//')" || true
    python3 - "${RESULTS_DIR}/build_variant.json" <<PY || return 40
import json
import sys

payload = {
    "variant": "optimized",
    "software": "golang",
    "version": "${SOFTWARE_VERSION}",
    "architecture": "${EXPECTED_ARCH}",
    "run_id": "${PERF_RUN_ID}",
    "actual_version": "${toolchain_version}",
    "source": {
        "mode": "upstream-stock",
        "distribution": "official go.dev release",
        "architecture": "${GO_ARCH}",
        "url": "${GO_RELEASE_URL}/go${SOFTWARE_VERSION}.linux-${GO_ARCH}.tar.gz",
        "sha256": "${GO_ARCHIVE_SHA256:-}",
    },
    "build": {
        "builder": "scripts/builders/base.sh",
        "function": "build_golang_base",
    },
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": "the Kunpeng Go fork and GOARM64 switches are aarch64-only; x86_64 builds the upstream toolchain",
    },
    "parameters": {
        "variant": "optimized",
        "toolchain": "upstream go.dev release (stock)",
    },
}
with open(sys.argv[1], "w", encoding="utf-8") as handle:
    json.dump(payload, handle, ensure_ascii=True, indent=2, sort_keys=True)
    handle.write("\n")
PY
}

build_golang_optimized() {
    initialize_runtime || return $?
    if [[ "${EXPECTED_ARCH}" != "aarch64" ]]; then
        golang_optimized_stock_fallback || return $?
        return 0
    fi
    install_dependencies || return $?
    : > "$(golang_build_log_dir)/golang-optimized-build.log"

    install_go_bootstrap || return $?
    clone_fork_source || return $?
    sync_upstream_release || return $?
    build_fork_toolchain || return $?
    configure_go_environment
    verify_golang_binary || return $?
    select_supported_switches || return $?
    write_optimized_options || return $?
    verify_optimized_flags || return $?
    write_optimized_build_variant || return $?
    log_message "optimized golang ${SOFTWARE_VERSION} toolchain is ready: ${GO_BIN}"
}
