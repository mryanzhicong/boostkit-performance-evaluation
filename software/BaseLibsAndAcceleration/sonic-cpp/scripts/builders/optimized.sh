#!/usr/bin/env bash
# Optimized (Kunpeng 950 SVE2-256) variant for sonic-cpp.
#
# 基础版用上游 69deb02 的原始源码、-march=armv8-a；调优版在同一个上游提交的任务私有
# 副本上应用 BoostKit 鲲鹏 950 的 950-sve2-256.patch，再以 -DENABLE_SVE2_256=ON 重新
# 编译同一个 benchmark/bench（-march=armv8-a+sve+crc+sve2 -msve-vector-bits=256）。
# 测试命令、数据、场景和指标解析与基础版完全相同，只有构建产物不同。补丁只对鲲鹏 950
# 有效，其他架构明确失败，不回退基础版。
source "$(dirname "${BASH_SOURCE[0]}")/base.sh"

SONIC_CPP_PATCH_NAME="950-sve2-256.patch"
SONIC_CPP_PATCH_PATH="${SCRIPT_DIR}/fixtures/${SONIC_CPP_PATCH_NAME}"
SONIC_CPP_PATCH_SHA256="b02e9eae17410ca41e9b1f936862a075b1ff40dfc8caa6dfb1de32d9921badba"
SONIC_CPP_PATCH_BYTES="46559"
SONIC_CPP_PATCH_REPOSITORY="https://gitcode.com/boostkit/sonic-cpp"
SONIC_CPP_PATCH_BRANCH="master"
SONIC_CPP_PATCH_COMMIT="35fc90beb089f6ce3218ea6bdc5f44a8941d6d91"
SONIC_CPP_PATCH_TREE="ffe62bd7b367b8afd35190fd8e07b1aff04d1103"
# 69deb02 应用该补丁后的 git tree；与 BoostKit 分支 dev_sve2-256 的源码树一致。
SONIC_CPP_PATCHED_TREE="473b2e1a25113793873218c41c83f70928ad171f"
SONIC_CPP_SVE2_FLAGS="-march=armv8-a+sve+crc+sve2 -msve-vector-bits=256"
SONIC_CPP_SVE2_GREP="-msve-vector-bits=256"
SONIC_CPP_SVE2_INSTRUCTIONS="0"

# 补丁改写 arch 派发、只在 __ARM_FEATURE_SVE2 + 256 bit 时启用 sve2-256 内核，
# 因此只在 aarch64 上有意义；x86_64 打开同一开关不会产生任何 SVE2 代码。
# 优化逻辑隔离：非 aarch64 不失败，而是按基础版构建上游原版并声明调优未生效。
sonic_cpp_optimized_is_aarch64() {
    [[ "$(normalize_architecture "${EXPECTED_ARCH:-$(uname -m)}")" == "aarch64" ]]
}

sonic_cpp_optimized_stock_fallback() {
    local architecture
    architecture="$(normalize_architecture "${EXPECTED_ARCH:-$(uname -m)}")"
    log_message "NOTICE: ${SONIC_CPP_PATCH_NAME} is a Kunpeng 950 aarch64 patch;" \
        "building the upstream stock sonic-cpp for ${architecture} instead"
    build_sonic_cpp_base || return $?
    sonic_cpp_optimized_write_stock_variant || return $?
}

sonic_cpp_optimized_write_stock_variant() {
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_RUN_ID
    python3 - "${RESULTS_DIR}/build_variant.json" <<'PY' || return 40
import json
import os
import sys

payload = {
    "variant": "optimized",
    "software": "sonic-cpp",
    "version": os.environ["SOFTWARE_VERSION"],
    "architecture": os.environ["EXPECTED_ARCH"],
    "run_id": os.environ["PERF_RUN_ID"],
    "source": {
        "mode": "upstream-stock",
        "commit": "69deb02",
        "patch_applied": False,
    },
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": "the 950-sve2-256 patch is a Kunpeng 950 aarch64 patch; x86_64 builds the upstream stock source",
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
    log_message "sonic-cpp ${SOFTWARE_VERSION} upstream stock benchmark is ready (tuning not in effect on ${EXPECTED_ARCH})"
}

# 补丁校验要用 sha256sum，SVE2 生效检查要用 objdump；基础依赖已由 base.sh 准备，
# 这里只补这两件，安装方式与基础版一致（root 直接执行，否则 sudo -n）。
sonic_cpp_optimized_require_tools() {
    local required name
    local missing=() packages=() dnf_options=()
    for required in sha256sum objdump; do
        command -v "${required}" >/dev/null 2>&1 || missing+=("${required}")
    done
    ((${#missing[@]})) || return 0
    for name in "${missing[@]}"; do
        case "${name}" in
            objdump) packages+=("binutils") ;;
            sha256sum) packages+=("coreutils") ;;
        esac
    done
    command -v dnf >/dev/null 2>&1 || {
        log_message "ERROR: dnf is required to install ${packages[*]}"
        return 30
    }
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    log_message "installing sonic-cpp verification packages: ${packages[*]}"
    if [[ "$(id -u)" -eq 0 ]]; then
        dnf "${dnf_options[@]}" install -y "${packages[@]}" || return 30
    else
        command -v sudo >/dev/null 2>&1 || return 30
        sudo -n dnf "${dnf_options[@]}" install -y "${packages[@]}" || return 30
    fi
    for required in sha256sum objdump; do
        command -v "${required}" >/dev/null 2>&1 || {
            log_message "ERROR: required command remains unavailable: ${required}"
            return 30
        }
    done
}

sonic_cpp_optimized_verify_patch() {
    local actual_bytes actual_sha
    [[ -s "${SONIC_CPP_PATCH_PATH}" ]] || {
        log_message "ERROR: BoostKit patch is missing: ${SONIC_CPP_PATCH_PATH}"
        return 30
    }
    actual_bytes="$(wc -c < "${SONIC_CPP_PATCH_PATH}")"
    actual_bytes="${actual_bytes//[[:space:]]/}"
    [[ "${actual_bytes}" == "${SONIC_CPP_PATCH_BYTES}" ]] || {
        log_message "ERROR: ${SONIC_CPP_PATCH_NAME} is ${actual_bytes} bytes," \
            "expected ${SONIC_CPP_PATCH_BYTES}"
        return 30
    }
    actual_sha="$(sha256sum "${SONIC_CPP_PATCH_PATH}" | awk '{print $1}')"
    [[ "${actual_sha}" == "${SONIC_CPP_PATCH_SHA256}" ]] || {
        log_message "ERROR: ${SONIC_CPP_PATCH_NAME} SHA-256 ${actual_sha}" \
            "does not match the pinned ${SONIC_CPP_PATCH_SHA256}"
        return 30
    }
    log_message "verified ${SONIC_CPP_PATCH_NAME}: ${SONIC_CPP_PATCH_BYTES} bytes," \
        "SHA-256 ${SONIC_CPP_PATCH_SHA256}"
}

sonic_cpp_optimized_apply_patch() {
    git -C "${SOURCE_DIR}" apply --check "${SONIC_CPP_PATCH_PATH}" || {
        log_message "ERROR: ${SONIC_CPP_PATCH_NAME} does not apply to" \
            "sonic-cpp ${SONIC_CPP_REVISION}"
        return 40
    }
    git -C "${SOURCE_DIR}" apply "${SONIC_CPP_PATCH_PATH}" || {
        log_message "ERROR: applying ${SONIC_CPP_PATCH_NAME} failed"
        return 40
    }
    # --reverse --check 只有在上一步精确打上时才通过，用来排除半应用或冲突残留。
    git -C "${SOURCE_DIR}" apply --reverse --check "${SONIC_CPP_PATCH_PATH}" || {
        log_message "ERROR: ${SONIC_CPP_PATCH_NAME} was not applied exactly once"
        return 40
    }
    log_message "applied ${SONIC_CPP_PATCH_NAME} to the private source copy"
}

# 用 git tree 哈希证明“69deb02 + 补丁”与 BoostKit 发布的源码树逐字节一致，
# 而不是只看补丁退出码。
sonic_cpp_optimized_verify_tree() {
    local tree
    git -C "${SOURCE_DIR}" add -A || {
        log_message "ERROR: cannot stage the patched source tree"
        return 40
    }
    tree="$(git -C "${SOURCE_DIR}" write-tree)" || {
        log_message "ERROR: cannot compute the patched source tree"
        return 40
    }
    [[ "${tree}" == "${SONIC_CPP_PATCHED_TREE}" ]] || {
        log_message "ERROR: patched source tree ${tree} does not match" \
            "the pinned ${SONIC_CPP_PATCHED_TREE}"
        return 40
    }
    log_message "patched source tree matches the pinned tree ${tree}"
}

sonic_cpp_optimized_build() {
    (
        cmake -S "${SOURCE_DIR}" -B "${BUILD_DIR}" -DBUILD_BENCH=ON -DENABLE_SVE2_256=ON
        cmake --build "${BUILD_DIR}" --target bench -j
    ) 2>&1 | tee "${SONIC_CPP_BUILD_LOG}/build.log" || {
        log_message "ERROR: SVE2-256 benchmark build failed;" \
            "see ${SONIC_CPP_BUILD_LOG}/build.log"
        return 40
    }
    [[ -x "${BENCHMARK_BIN}" ]] || {
        log_message "ERROR: benchmark binary was not produced: ${BENCHMARK_BIN}"
        return 40
    }
}

# 只证明“配上了开关”不够：直接读 CMake 生成的 bench 编译参数。
sonic_cpp_optimized_verify_compile_flags() {
    local flags_file="${BUILD_DIR}/benchmark/CMakeFiles/bench.dir/flags.make"
    [[ -f "${flags_file}" ]] || {
        log_message "ERROR: bench compile flags were not generated: ${flags_file}"
        return 40
    }
    if ! grep -q -- "${SONIC_CPP_SVE2_GREP}" "${flags_file}" ||
        ! grep -q -- "+sve2" "${flags_file}"; then
        log_message "ERROR: bench was not compiled with the SVE2-256 flags;" \
            "see ${flags_file}"
        return 40
    fi
    log_message "bench CXX flags carry ${SONIC_CPP_SVE2_FLAGS}"
}

# 与 BoostKit 快速入门一致的生效判定：产物里必须有 SVE2 的 match 指令。
sonic_cpp_optimized_verify_binary() {
    local count
    count="$(objdump -d "${BENCHMARK_BIN}" 2>/dev/null |
        grep -cE '\b(nmatch|match|histcnt|bdep)\b' || true)"
    count="${count//[[:space:]]/}"
    [[ "${count}" =~ ^[0-9]+$ ]] || count=0
    if ((count < 1)); then
        log_message "ERROR: bench carries no SVE2 match instructions;" \
            "the sve2-256 kernels were not compiled in"
        return 40
    fi
    SONIC_CPP_SVE2_INSTRUCTIONS="${count}"
    log_message "bench carries ${count} SVE2 match/histcnt instructions"
}

# 编译成功 + 指令存在仍不排除硬件不支持；用极短的正式 benchmark 过滤器跑一遍，
# SIGILL 会在这里暴露，而不是等到测试阶段。
sonic_cpp_optimized_probe_runtime() {
    local log="${SONIC_CPP_BUILD_LOG}/sve2-probe.log"
    (
        cd "${SOURCE_DIR}"
        "${BENCHMARK_BIN}" \
            --benchmark_filter=Sonic \
            --benchmark_min_time=0.05s
    ) >"${log}" 2>&1 || {
        log_message "ERROR: the SVE2-256 benchmark probe failed on this CPU;" \
            "see ${log}"
        return 40
    }
    grep -q "Sonic" "${log}" || {
        log_message "ERROR: the SVE2-256 probe ran no Sonic benchmark; see ${log}"
        return 40
    }
    log_message "SVE2-256 runtime probe executed Sonic benchmarks on this CPU"
}

sonic_cpp_optimized_write_build_variant() {
    python3 - \
        "${RESULTS_DIR}/build_variant.json" \
        "${SOFTWARE_VERSION}" \
        "${PERF_VARIANT}" \
        "$(normalize_architecture "${EXPECTED_ARCH}")" \
        "${PERF_RUN_ID}" \
        "${SONIC_CPP_REVISION}" \
        "${SONIC_CPP_SOURCE_URL}" \
        "${SONIC_CPP_PATCH_NAME}" \
        "${SONIC_CPP_PATCH_SHA256}" \
        "${SONIC_CPP_PATCH_BYTES}" \
        "${SONIC_CPP_PATCH_REPOSITORY}" \
        "${SONIC_CPP_PATCH_BRANCH}" \
        "${SONIC_CPP_PATCH_COMMIT}" \
        "${SONIC_CPP_PATCH_TREE}" \
        "${SONIC_CPP_PATCHED_TREE}" \
        "${SONIC_CPP_SVE2_FLAGS}" \
        "${COMPILER_BINARY}" \
        "${COMPILER_VERSION_STRING}" \
        "${SONIC_CPP_SVE2_INSTRUCTIONS}" <<'PY' || {
import json
import sys
from pathlib import Path

(
    output,
    version,
    variant,
    architecture,
    run_id,
    base_commit,
    base_repository,
    patch_name,
    patch_sha256,
    patch_bytes,
    patch_repository,
    patch_branch,
    patch_commit,
    patch_tree,
    patched_tree,
    compile_flags,
    compiler,
    compiler_version,
    sve2_instructions,
) = sys.argv[1:]

payload = {
    "software": "sonic-cpp",
    "version": version,
    "variant": variant,
    "architecture": architecture,
    "run_id": run_id,
    "base_commit": base_commit,
    "base_repository": base_repository,
    "patch": {
        "name": patch_name,
        "sha256": patch_sha256,
        "bytes": int(patch_bytes),
        "repository": patch_repository,
        "branch": patch_branch,
        "commit": patch_commit,
        "tree": patch_tree,
    },
    "patched_tree": patched_tree,
    "cmake_options": ["-DBUILD_BENCH=ON", "-DENABLE_SVE2_256=ON"],
    "compile_flags": compile_flags,
    "compiler": {"path": compiler, "version": compiler_version},
    "verification": {
        "patch_sha256_matches": True,
        "patched_tree_matches": True,
        "compile_flags_present": True,
        "sve2_match_instructions": int(sve2_instructions),
        "runtime_probe": "passed",
    },
    "parameters": {
        "variant": variant,
        "base_commit": base_commit,
        "patched_tree": patched_tree,
        "patch_sha256": patch_sha256,
    },
}

Path(output).write_text(
    json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8"
)
PY
        log_message "ERROR: cannot write ${RESULTS_DIR}/build_variant.json"
        return 40
    }
    log_message "wrote ${RESULTS_DIR}/build_variant.json"
}

build_sonic_cpp_optimized() {
    initialize_runtime || return $?
    if ! sonic_cpp_optimized_is_aarch64; then
        sonic_cpp_optimized_stock_fallback || return $?
        return 0
    fi
    check_architecture || return $?
    require_sonic_cpp_tools || return $?
    sonic_cpp_optimized_require_tools || return $?
    SONIC_CPP_BUILD_LOG="${RESULTS_DIR}/build"
    mkdir -p "${SONIC_CPP_BUILD_LOG}" || return 30
    [[ ! -e "${SOURCE_DIR}" && ! -e "${BUILD_DIR}" ]] || {
        log_message "ERROR: build directories are not clean under ${PERF_WORK_DIR}"
        return 20
    }
    sonic_cpp_optimized_verify_patch || return $?
    prepare_sonic_cpp_source || return $?
    sonic_cpp_optimized_apply_patch || return $?
    sonic_cpp_optimized_verify_tree || return $?
    report_actual_version || return $?
    COMPILER_BINARY="$(command -v c++)"
    COMPILER_VERSION_STRING="$("${COMPILER_BINARY}" --version | head -n 1)"
    log_message "building the patched benchmark with ${COMPILER_BINARY}" \
        "(${SONIC_CPP_SVE2_FLAGS})"
    sonic_cpp_optimized_build || return $?
    sonic_cpp_optimized_verify_compile_flags || return $?
    sonic_cpp_optimized_verify_binary || return $?
    sonic_cpp_optimized_probe_runtime || return $?
    sonic_cpp_optimized_write_build_variant || return $?
    log_message "sonic-cpp ${SOFTWARE_VERSION} + ${SONIC_CPP_PATCH_NAME}" \
        "benchmark is ready"
}
