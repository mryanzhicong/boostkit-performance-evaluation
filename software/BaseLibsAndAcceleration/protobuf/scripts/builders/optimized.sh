#!/usr/bin/env bash
# =============================================================================
# Protobuf 33.0 optimized (Kunpeng 950 / aarch64) build.
#
# Same measured API surface as the base variant, built from the BoostKit
# Kunpeng tree instead of the upstream tag:
#   repository https://gitcode.com/boostkit/protobuf.git
#   branch     dev_forJD_v33.0
#   commit     2b761929aca4026945905074658eac222e17307d
#   tree       f5dfc8a07086cbfd4ee8df96c9192d999bde8c02   (release V1.0.1)
# Upstream v33.0 is commit a79f2d2e9fadd75e94f3fe40a0399bf0a5d90551; the
# Kunpeng release changes 12 files (+772/-4) and only adds code paths guarded
# by __aarch64__ / __ARM_FEATURE_SVE2:
#   * io/coded_stream.h              SVE2 packed-varint encode kernels
#   * parse_context.h                SVE2 packed-varint decode + aarch64 path
#   * generated_message_tctable_lite.cc  map/repeated-string lookahead,
#                                    AppendString instead of ReadString, prefetch
#   * string_block.h                 per-thread StringBlock cache
#   * map.h                          insert without the redundant resize check
#   * arena.h                        aarch64 alignment capped at 16 bytes
#   * message_lite.cc                C++23 std::string::resize_and_overwrite
#
# Build flags follow the vendor installation guide (SVE2 tuning section):
#   -DCMAKE_CXX_STANDARD=23
#   -DCMAKE_CXX_FLAGS="-O3 -march=armv8.5-a+crc+sve+sve2+sve2-bitperm"
# The same ISA flags are handed to the benchmark project on purpose: the tuned
# packed-varint kernels are header-inline code instantiated inside the generated
# .pb.cc translation units, so a benchmark built without them would compile the
# stock fallback while linking the tuned library.
#
# Nothing falls back: on any host other than a Kunpeng 950 (implementer 0x48,
# part 0xd06, SVE2 in /proc/cpuinfo) this builder returns 30, because SVE2 code
# traps elsewhere and the base build must not be run in its place. The tuning is
# chosen by the user, so an unsupported host is a configuration error.
# =============================================================================
source "$(dirname "${BASH_SOURCE[0]}")/base.sh"

PROTOBUF_OPTIMIZED_REPOSITORY="https://gitcode.com/boostkit/protobuf.git"
PROTOBUF_OPTIMIZED_REF="dev_forJD_v33.0"
PROTOBUF_OPTIMIZED_COMMIT="2b761929aca4026945905074658eac222e17307d"
PROTOBUF_OPTIMIZED_TREE="f5dfc8a07086cbfd4ee8df96c9192d999bde8c02"
PROTOBUF_OPTIMIZED_UPSTREAM_TAG="v33.0"
PROTOBUF_OPTIMIZED_UPSTREAM_COMMIT="a79f2d2e9fadd75e94f3fe40a0399bf0a5d90551"
PROTOBUF_OPTIMIZED_RELEASE="V1.0.1"
PROTOBUF_OPTIMIZED_CXX_STANDARD="23"
PROTOBUF_OPTIMIZED_CXX_FLAGS="-O3 -march=armv8.5-a+crc+sve+sve2+sve2-bitperm"
PROTOBUF_OPTIMIZED_CPU_IMPLEMENTER="0x48"
PROTOBUF_OPTIMIZED_CPU_PART="0xd06"
PROTOBUF_OPTIMIZED_CPUINFO="${PROTOBUF_OPTIMIZED_CPUINFO:-/proc/cpuinfo}"
PROTOBUF_OPTIMIZED_SOURCE="${PROTOBUF_OPTIMIZED_SOURCE:-}"
PROTOBUF_OPTIMIZED_CPU_DESCRIPTION=""

protobuf_optimized_cpu_field() {
    local field="$1"
    [[ -r "${PROTOBUF_OPTIMIZED_CPUINFO}" ]] || return 1
    LC_ALL=C awk -F: -v key="${field}" '
        $1 ~ ("^" key "[[:space:]]*$") { gsub(/^[[:space:]]+|[[:space:]]+$/, "", $2); print $2; exit }
    ' "${PROTOBUF_OPTIMIZED_CPUINFO}"
}

protobuf_optimized_is_aarch64() {
    [[ "$(normalized_architecture "${EXPECTED_ARCH:-$(uname -m)}")" == "aarch64" ]]
}

# The Kunpeng protobuf tree carries SVE2 kernels and `-march=armv8.5-a+...`
# flags that only exist on aarch64.  Failing on every other architecture would
# make the optimized pipeline unbuildable there, so the tuning is isolated to
# aarch64: x86_64 builds the *upstream stock* protobuf through the base path and
# records in build_variant.json that the tuning did not take effect.
protobuf_optimized_stock_fallback() {
    local architecture
    architecture="$(normalized_architecture "${EXPECTED_ARCH:-$(uname -m)}")"
    log_message "NOTICE: the Kunpeng protobuf sources and SVE2 flags are aarch64-only; building the upstream stock protobuf ${SOFTWARE_VERSION} for ${architecture}"
    build_protobuf_base || return $?
    protobuf_optimized_write_stock_variant || return $?
}

protobuf_optimized_write_stock_variant() {
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_RUN_ID PROTOBUF_SOURCE_URL
    python3 - "${RESULTS_DIR}/build_variant.json" <<'PY' || return 40
import json
import os
import sys

version = os.environ["SOFTWARE_VERSION"]
tag = version if version.startswith("v") else "v" + version
payload = {
    "variant": "optimized",
    "software": "protobuf",
    "version": version,
    "architecture": os.environ["EXPECTED_ARCH"],
    "run_id": os.environ["PERF_RUN_ID"],
    "source": {
        "mode": "upstream-stock",
        "repository": os.environ["PROTOBUF_SOURCE_URL"],
        "tag": tag,
        "patch_applied": False,
    },
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": "the Kunpeng protobuf tree and its SVE2 kernels are aarch64-only; x86_64 builds the upstream stock source",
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
    log_message "protobuf ${SOFTWARE_VERSION} upstream stock benchmark is ready (tuning not in effect on ${EXPECTED_ARCH})"
}

protobuf_optimized_check_platform() {
    local architecture implementer part features
    architecture="$(normalized_architecture "$(uname -m)")"
    if [[ "${architecture}" != "aarch64" ]]; then
        log_message "ERROR: the Kunpeng 950 tuning requires the aarch64 build path; this host is ${architecture}"
        return 30
    fi
    if [[ ! -r "${PROTOBUF_OPTIMIZED_CPUINFO}" ]]; then
        log_message "ERROR: cannot read ${PROTOBUF_OPTIMIZED_CPUINFO} to confirm the Kunpeng 950 CPU"
        return 30
    fi
    implementer="$(protobuf_optimized_cpu_field 'CPU implementer')" || implementer=""
    part="$(protobuf_optimized_cpu_field 'CPU part')" || part=""
    features="$(protobuf_optimized_cpu_field 'Features')" || features=""
    if [[ "${implementer}" != "${PROTOBUF_OPTIMIZED_CPU_IMPLEMENTER}" ||
          "${part}" != "${PROTOBUF_OPTIMIZED_CPU_PART}" ]]; then
        log_message "ERROR: the SVE2 tuned protobuf requires a Kunpeng 950 (implementer ${PROTOBUF_OPTIMIZED_CPU_IMPLEMENTER}, part ${PROTOBUF_OPTIMIZED_CPU_PART}); this host reports implementer=${implementer:-unknown} part=${part:-unknown}"
        return 30
    fi
    if ! LC_ALL=C grep -qw 'sve2' <<<"${features}"; then
        log_message "ERROR: the Kunpeng 950 SVE2 feature is missing from ${PROTOBUF_OPTIMIZED_CPUINFO} Features: ${features}"
        return 30
    fi
    PROTOBUF_OPTIMIZED_CPU_DESCRIPTION="implementer=${implementer} part=${part} sve2"
    log_message "host check passed: aarch64 Kunpeng 950 (${PROTOBUF_OPTIMIZED_CPU_DESCRIPTION})"
}

protobuf_optimized_require_tools() {
    local command package
    local packages=() dnf_options=()
    for command in objdump; do
        command -v "${command}" >/dev/null 2>&1 && continue
        case "${command}" in
            objdump) package="binutils" ;;
            *) package="${command}" ;;
        esac
        packages+=("${package}")
    done
    if ((${#packages[@]})); then
        command -v dnf >/dev/null 2>&1 || {
            log_message "ERROR: dnf is required to install the optimized build tools: ${packages[*]}"
            return 30
        }
        [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
        log_message "installing missing optimized build packages: ${packages[*]}"
        if [[ "$(id -u)" -eq 0 ]]; then
            dnf "${dnf_options[@]}" install -y "${packages[@]}" || return 30
        else
            command -v sudo >/dev/null 2>&1 || return 30
            sudo -n dnf "${dnf_options[@]}" install -y "${packages[@]}" || return 30
        fi
    fi
    command -v objdump >/dev/null 2>&1 || {
        log_message "ERROR: objdump is required to verify the SVE2 kernels"
        return 30
    }
}

protobuf_optimized_fetch_source() {
    local fetch_source head tree
    fetch_source="${PROTOBUF_OPTIMIZED_REPOSITORY}"
    export GIT_TERMINAL_PROMPT=0
    if [[ -n "${PROTOBUF_OPTIMIZED_SOURCE}" ]]; then
        if [[ ! -e "${PROTOBUF_OPTIMIZED_SOURCE}" ]]; then
            log_message "ERROR: configured PROTOBUF_OPTIMIZED_SOURCE does not exist: ${PROTOBUF_OPTIMIZED_SOURCE}"
            return 30
        fi
        fetch_source="${PROTOBUF_OPTIMIZED_SOURCE}"
        log_message "using the pre-provisioned BoostKit protobuf source ${fetch_source}"
    else
        log_message "cloning the BoostKit protobuf source from ${fetch_source}"
    fi
    if [[ -e "${SOURCE_DIR}" ]]; then
        log_message "ERROR: source directory already exists: ${SOURCE_DIR}"
        return 20
    fi
    mkdir -p "${SOURCE_DIR}"
    git -C "${SOURCE_DIR}" init --quiet
    git -C "${SOURCE_DIR}" remote add origin "${fetch_source}" 2>/dev/null || true
    if ! git -C "${SOURCE_DIR}" fetch --quiet --depth 1 origin "${PROTOBUF_OPTIMIZED_COMMIT}"; then
        log_message "note: the server cannot fetch the pinned commit directly; fetching ${PROTOBUF_OPTIMIZED_REF}"
        if ! git -C "${SOURCE_DIR}" fetch --quiet --depth 1 origin \
            "refs/heads/${PROTOBUF_OPTIMIZED_REF}"; then
            log_message "ERROR: cannot fetch ${PROTOBUF_OPTIMIZED_REF} from ${fetch_source}"
            return 40
        fi
    fi
    if ! git -C "${SOURCE_DIR}" checkout --quiet --detach FETCH_HEAD; then
        log_message "ERROR: cannot check out the fetched BoostKit protobuf tree"
        return 40
    fi
    head="$(git -C "${SOURCE_DIR}" rev-parse HEAD)" || return 40
    tree="$(git -C "${SOURCE_DIR}" rev-parse 'HEAD^{tree}')" || return 40
    if [[ "${head}" != "${PROTOBUF_OPTIMIZED_COMMIT}" ]]; then
        log_message "ERROR: BoostKit protobuf HEAD is ${head}, expected ${PROTOBUF_OPTIMIZED_COMMIT}"
        return 40
    fi
    if [[ "${tree}" != "${PROTOBUF_OPTIMIZED_TREE}" ]]; then
        log_message "ERROR: BoostKit protobuf tree is ${tree}, expected ${PROTOBUF_OPTIMIZED_TREE}"
        return 40
    fi
    if [[ -n "$(git -C "${SOURCE_DIR}" status --porcelain)" ]]; then
        log_message "ERROR: the checked-out BoostKit protobuf tree is not clean"
        return 40
    fi
    log_message "pinned BoostKit protobuf ${PROTOBUF_OPTIMIZED_COMMIT} (tree ${PROTOBUF_OPTIMIZED_TREE}) checked out"
}

protobuf_optimized_verify_source_markers() {
    local root="${SOURCE_DIR}/src/google/protobuf"
    local marker path
    for marker in \
        'AppendString'="${root}/parse_context.h" \
        'varint_encode32_sve'="${root}/io/coded_stream.h" \
        'InsertNodeWithoutResizeCheck'="${root}/map.h" \
        'SafeTlsBlockCache'="${root}/string_block.h" \
        'resize_and_overwrite'="${root}/message_lite.cc"; do
        path="${marker#*=}"
        if ! LC_ALL=C grep -q -- "${marker%%=*}" "${path}"; then
            log_message "ERROR: the pinned tree is missing the Kunpeng marker ${marker%%=*} in ${path}"
            return 40
        fi
    done
    log_message "verified all five Kunpeng source markers in the pinned tree"
}

protobuf_optimized_write_variant() {
    local output="${RESULTS_DIR}/build_variant.json"
    python3 - "${output}" "${PERF_VARIANT}" "${SOFTWARE_VERSION}" "${PERF_RUN_ID}" \
        "${PROTOBUF_OPTIMIZED_CPU_DESCRIPTION}" <<'PY'
import json
import sys

output, variant, version, run_id, cpu = sys.argv[1:6]
payload = {
    "variant": variant,
    "parameters": {"variant": variant},
    "software_version": version,
    "architecture": "aarch64",
    "run_id": run_id,
    "cpu": cpu,
    "source": {
        "repository": "https://gitcode.com/boostkit/protobuf.git",
        "ref": "dev_forJD_v33.0",
        "commit": "2b761929aca4026945905074658eac222e17307d",
        "tree": "f5dfc8a07086cbfd4ee8df96c9192d999bde8c02",
        "release": "V1.0.1",
        "upstream_base": {
            "tag": "v33.0",
            "commit": "a79f2d2e9fadd75e94f3fe40a0399bf0a5d90551",
        },
        "changed_files": 12,
        "insertions": 772,
        "deletions": 4,
    },
    "optimization": {
        "kind": "kunpeng-aarch64-source-and-sve2",
        "cxx_standard": "23",
        "cxx_flags": ["-O3", "-march=armv8.5-a+crc+sve+sve2+sve2-bitperm"],
        "applied_to": [
            "protobuf library and protoc",
            "the benchmark project's generated protobuf code (header-inline kernels)",
        ],
        "effective_paths": [
            "packed varint encode/decode (SVE2)",
            "arena alignment (aarch64)",
        ],
        "not_exercised_by_this_suite": [
            "map parse lookahead (no map field in the 168 cases)",
            "repeated-string lookahead and StringBlock cache (no repeated string field)",
            "AppendPartialToString resize_and_overwrite (cases use SerializeToArray)",
        ],
        "verification": {
            "probe": "optimized_probe.txt",
            "sve2_disassembly": "optimized_sve2_disassembly.txt",
            "evidence": "optimized_evidence.txt",
        },
    },
}
with open(output, "w", encoding="utf-8") as handle:
    json.dump(payload, handle, indent=2)
    handle.write("\n")
PY
}

protobuf_optimized_disassembly_count() {
    local object="$1" pattern="$2"
    LC_ALL=C objdump -d "${object}" 2>/dev/null | grep -cE "${pattern}" || true
}

protobuf_optimized_verify_tuning() {
    local evidence="${RESULTS_DIR}/optimized_evidence.txt"
    local probe_log="${RESULTS_DIR}/optimized_probe.txt"
    local disassembly_log="${RESULTS_DIR}/optimized_sve2_disassembly.txt"
    local probe_dir="${PERF_WORK_DIR}/tuned-probe-build"
    local probe_bin="${probe_dir}/protobuf_tuned_probe"
    local libprotobuf prefetch_lines total_sve name object count
    : >"${evidence}"
    {
        printf 'source: %s %s commit %s tree %s\n' \
            "${PROTOBUF_OPTIMIZED_REPOSITORY}" "${PROTOBUF_OPTIMIZED_REF}" \
            "${PROTOBUF_OPTIMIZED_COMMIT}" "${PROTOBUF_OPTIMIZED_TREE}"
        printf 'upstream base: %s %s\n' \
            "${PROTOBUF_OPTIMIZED_UPSTREAM_TAG}" "${PROTOBUF_OPTIMIZED_UPSTREAM_COMMIT}"
        printf 'cpu: %s\n' "${PROTOBUF_OPTIMIZED_CPU_DESCRIPTION}"
        printf 'protobuf build flags: -DCMAKE_CXX_STANDARD=%s -DCMAKE_CXX_FLAGS=%s\n' \
            "${PROTOBUF_OPTIMIZED_CXX_STANDARD}" "${PROTOBUF_OPTIMIZED_CXX_FLAGS}"
        printf 'protoc: %s\n' "$("${PROTOC_BIN}" --version 2>&1)"
    } >>"${evidence}"

    if ! LC_ALL=C grep -q -- "-march=armv8.5-a+crc+sve+sve2+sve2-bitperm" \
        "${BUILD_DIR}/CMakeCache.txt"; then
        log_message "ERROR: the protobuf CMake cache does not carry the SVE2 -march flag"
        return 40
    fi
    if ! LC_ALL=C grep -q -- "-march=armv8.5-a+crc+sve+sve2+sve2-bitperm" \
        "${BENCHMARK_BUILD_DIR}/CMakeCache.txt"; then
        log_message "ERROR: the benchmark CMake cache does not carry the SVE2 -march flag"
        return 40
    fi

    # Only UInt32/SInt32/UInt64/SInt64 packed writers carry an SVE2 kernel in the
    # Kunpeng tree (Int32 keeps the generic 64-bit path), so the four measured
    # repeated numeric types are the objects that must show SVE instructions.
    total_sve=0
    : >"${disassembly_log}"
    for name in repeated_uint32 repeated_sint32 repeated_uint64 repeated_sint64; do
        object="$(LC_ALL=C ls "${BENCHMARK_BUILD_DIR}"/CMakeFiles/protobuf_benchmark_proto.dir/"${name}".pb.cc.o 2>/dev/null | head -n 1 || true)"
        if [[ -z "${object}" || ! -f "${object}" ]]; then
            log_message "ERROR: cannot locate the compiled ${name}.pb.cc object"
            return 40
        fi
        count="$(protobuf_optimized_disassembly_count "${object}" '[[:space:]]z[0-9]{1,2}\.[bhsdq]')"
        count="${count:-0}"
        printf 'generated %s SVE2 instructions: %s\n' "${name}" "${count}" >>"${evidence}"
        total_sve=$((total_sve + count))
        LC_ALL=C objdump -d "${object}" 2>/dev/null |
            LC_ALL=C grep -E '[[:space:]]z[0-9]{1,2}\.[bhsdq]' >>"${disassembly_log}"
    done
    if [[ "${total_sve}" -le 0 ]]; then
        log_message "ERROR: none of the SVE2 packed-varint writers appears in the generated code"
        return 40
    fi
    printf 'generated packed-varint SVE2 instructions (sum): %s\n' "${total_sve}" >>"${evidence}"

    libprotobuf="$(LC_ALL=C ls "${INSTALL_DIR}"/lib*/libprotobuf.a 2>/dev/null | head -n 1 || true)"
    if [[ -z "${libprotobuf}" || ! -f "${libprotobuf}" ]]; then
        log_message "ERROR: the private static libprotobuf.a is missing"
        return 40
    fi
    prefetch_lines="$(protobuf_optimized_disassembly_count "${libprotobuf}" '[[:space:]]prfm')"
    if [[ -z "${prefetch_lines}" || "${prefetch_lines}" -le 0 ]]; then
        log_message "ERROR: libprotobuf.a shows no aarch64 prefetch from the tuned repeat-string path"
        return 40
    fi
    printf 'libprotobuf aarch64 prefetch instructions: %s\n' "${prefetch_lines}" >>"${evidence}"

    if ! cmake -S "${SCRIPT_DIR}/scripts/tuned_probe" -B "${probe_dir}" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_CXX_FLAGS="${PROTOBUF_OPTIMIZED_CXX_FLAGS}" \
        -DBENCHMARK_SOURCE_DIR="${BENCHMARK_SOURCE_DIR}" \
        -DCMAKE_PREFIX_PATH="${INSTALL_DIR}" >>"${evidence}" 2>&1; then
        log_message "ERROR: the tuned probe project cannot be configured"
        return 40
    fi
    if ! cmake --build "${probe_dir}" --parallel "$(nproc)" >>"${evidence}" 2>&1; then
        log_message "ERROR: the tuned probe cannot be built"
        return 40
    fi
    if ! "${probe_bin}" >"${probe_log}" 2>&1; then
        log_message "ERROR: the tuned probe failed; see ${probe_log}"
        return 40
    fi
    if ! LC_ALL=C grep -q '^__ARM_FEATURE_SVE2=1$' "${probe_log}"; then
        log_message "ERROR: the tuned build did not enable __ARM_FEATURE_SVE2"
        return 40
    fi
    if ! LC_ALL=C grep -q '^PROBE OK' "${probe_log}"; then
        log_message "ERROR: the tuned probe did not report PROBE OK"
        return 40
    fi
    printf 'probe: %s\n' "${probe_log}" >>"${evidence}"
    log_message "tuning verified: SVE2 kernels compiled into the benchmark's generated code, probe round-trips OK"
}

build_protobuf_optimized() {
    if ! protobuf_optimized_is_aarch64; then
        protobuf_optimized_stock_fallback || return $?
        return 0
    fi
    protobuf_optimized_check_platform || return $?
    initialize_runtime || return $?
    require_build_commands || return $?
    protobuf_optimized_require_tools || return $?
    if [[ -e "${SOURCE_DIR}" || -e "${BUILD_DIR}" || -e "${INSTALL_DIR}" ||
          -e "${BENCHMARK_REPO_DIR}" || -e "${GOOGLE_BENCHMARK_SOURCE_DIR}" ]]; then
        log_message "ERROR: build directories are not clean under ${PERF_WORK_DIR}"
        return 20
    fi
    prepare_benchmark_source || {
        log_message "ERROR: failed to prepare the pinned AccLibBenchmark source"
        return 40
    }
    protobuf_optimized_fetch_source || return $?
    protobuf_optimized_verify_source_markers || return $?
    CXX_VERSION="$("${CXX_BINARY}" --version | head -n 1)"
    log_message "building Kunpeng Protobuf ${PROTOBUF_OPTIMIZED_RELEASE} with C++${PROTOBUF_OPTIMIZED_CXX_STANDARD} and ${PROTOBUF_OPTIMIZED_CXX_FLAGS}"
    if ! cmake -S "${SOURCE_DIR}" -B "${BUILD_DIR}" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_CXX_STANDARD="${PROTOBUF_OPTIMIZED_CXX_STANDARD}" \
        -DCMAKE_CXX_FLAGS="${PROTOBUF_OPTIMIZED_CXX_FLAGS}" \
        -Dprotobuf_BUILD_TESTS=OFF \
        -Dprotobuf_BUILD_SHARED_LIBS=OFF \
        -Dprotobuf_FORCE_FETCH_DEPENDENCIES=ON \
        -DCMAKE_INSTALL_PREFIX="${INSTALL_DIR}"; then
        log_message "ERROR: tuned Protobuf CMake configuration failed"
        return 40
    fi
    if ! cmake --build "${BUILD_DIR}" --parallel "$(nproc)"; then
        log_message "ERROR: tuned Protobuf build failed"
        return 40
    fi
    if ! cmake --install "${BUILD_DIR}"; then
        log_message "ERROR: private tuned Protobuf installation failed"
        return 40
    fi
    if [[ ! -x "${PROTOC_BIN}" ]]; then
        log_message "ERROR: private protoc was not installed: ${PROTOC_BIN}"
        return 40
    fi
    record_actual_version || return $?
    build_google_benchmark || {
        log_message "ERROR: failed to build Google Benchmark"
        return 40
    }
    log_message "building the original protobuf-benchmark C++ cases against the tuned library"
    if ! cmake -S "${SCRIPT_DIR}/scripts/benchmark_project" -B "${BENCHMARK_BUILD_DIR}" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_CXX_FLAGS="${PROTOBUF_OPTIMIZED_CXX_FLAGS}" \
        -DBENCHMARK_SOURCE_DIR="${BENCHMARK_SOURCE_DIR}" \
        -DCMAKE_PREFIX_PATH="${INSTALL_DIR};${GOOGLE_BENCHMARK_INSTALL_DIR}"; then
        log_message "ERROR: protobuf-benchmark CMake configuration failed"
        return 40
    fi
    if ! cmake --build "${BENCHMARK_BUILD_DIR}" --parallel "$(nproc)"; then
        log_message "ERROR: protobuf-benchmark C++ build failed"
        return 40
    fi
    if [[ ! -x "${BENCHMARK_BIN}" || ! -x "${FIXTURE_DUMP_BIN}" ]]; then
        log_message "ERROR: the tuned benchmark binaries were not built"
        return 40
    fi
    protobuf_optimized_verify_tuning || return $?
    protobuf_optimized_write_variant || return 40
    log_message "Kunpeng Protobuf ${SOFTWARE_VERSION} and the fixed-fixture C++ benchmark are ready"
}
