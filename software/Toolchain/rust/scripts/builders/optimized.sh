#!/usr/bin/env bash
# =============================================================================
# Rust 调优版（optimized）构建器 —— 仅 aarch64。
# =============================================================================
# 被测对象从官方预编译工具链改成**用同一份官方源码在容器内编译出来的
# rustc 1.99.1**，其内置 LLVM（23.1.1）打上 openEuler llvm-project 的 4 个
# AArch64 hip12 优化补丁：
#
#   * #568  [AArch64] Support Hisilicon's hip12 sched model
#   * #586  [AArch64] Add ORR+EOR macro fusion for hip12
#   * #585  [AArch64] Transform mov to movprfx to destructive instructions
#   * #594  [AArch64] Add an option to expand ordered fadd reductions
#
# 这 4 个 PR 的基线是 openeuler/llvm-project 的 dev_21.1.8（LLVM 21.1.8），
# 而 Rust 1.99.1 内置 LLVM 23.1.1，因此补丁先前向移植到 23.1.1，再以
# `patches/llvm-aarch64-hip12-23.1.1.patch` 的形式固定在用例内（见
# README.optimize.md 的移植记录）。补丁只作用于本任务目录里的私有源码副本。
#
# 基准命令、数据集、轮次、解析器和指标定义完全沿用基础版：唯一新增的是
# optimized 变体在测试阶段给基准代码注入
# `-Ctarget-cpu=hip12 -Cllvm-args=-aarch64-expand-ordered-fadd=true`
# （RUST_OPT_RUSTFLAGS）：前者让 hip12 调度模型（568）与 ORR+EOR 融合（586）
# 被命中，后者打开 594 新增的 ordered fadd reduction 展开选项。
# =============================================================================
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
# 复用基础版的依赖安装、rustc-perf 获取与 collector 构建；不会调用
# build_rust_base，也不依赖基础版留下的任何产物。
source "${SCRIPT_DIR}/scripts/builders/base.sh"

# 官方源码包（与基础版同一个 Rust 版本，取自官方 static.rust-lang.org 镜像）。
RUST_SRC_ARCHIVE="rustc-${SOFTWARE_VERSION}-src.tar.xz"
RUST_SRC_SHA256="6451598a99e77f07571960f6b21d577399d3a30f33e80cbd2e3a4aae6535d265"
RUST_SRC_DATE="2026-10-15"

# 引导编译器：与 src/stage0 固定的 compiler_version 1.98.0 完全一致，
# 校验值取自同一份 src/stage0 清单。
RUST_BOOTSTRAP_VERSION="1.98.0"
RUST_BOOTSTRAP_DATE="2026-08-20"
RUSTC_BOOT_SHA256="00590657f2356d7163ca5ef295283523974c340fa21bb94b420ce794f29b358c"
CARGO_BOOT_SHA256="5784379d73ac881d15a9e67eed2882cd58c747c276221c23cdf9aff37e015ff6"
# stage0 还需要宿主目标的 rust-std：rustc 组件只带编译器与 lld，不含 libstd。
RUST_STD_BOOT_SHA256="a36f7ac98af20ef0ba6368aace0345efabbebaef7962eba99f47190fd256162d"

# 固定在仓库内的 LLVM 23.1.1 前向移植补丁（4 个 PR 的合并结果）。
RUST_LLVM_PATCH="${CASE_DIR}/patches/llvm-aarch64-hip12-23.1.1.patch"
RUST_LLVM_PATCH_SHA256="12ebfb9e5c887e83d520668d71e73ebcd63c87335d939f2f0a8efa0e1a79eadf"
RUST_LLVM_BASE_VERSION="23.1.1"

# The task directories only exist after initialize_runtime, so the paths are
# derived there instead of at source time (a standalone run starts with an
# empty PERF_WORK_DIR/RESULTS_DIR and gets them from configure_runtime_paths).
rust_optimized_paths() {
    RUST_SRC_DIR="${PERF_WORK_DIR}/rust-src"
    RUST_BUILD_HOME="${PERF_WORK_DIR}/home"
    RUST_BOOTSTRAP_DIR="${PERF_WORK_DIR}/rust-bootstrap"
    RUST_STAGE2_DIR="${RUST_SRC_DIR}/build/${RUST_TARGET_TRIPLE}/stage2"
    RUST_CARGO_TOOL_BIN="${RUST_SRC_DIR}/build/${RUST_TARGET_TRIPLE}/stage2-tools-bin/cargo"
    RUST_OPT_CONFIG="${RUST_SRC_DIR}/config.toml"
    RUST_OPT_EVIDENCE="${RESULTS_DIR}/optimized-build-evidence.txt"
    # 组件包名带目标三元组，而 RUST_TARGET_TRIPLE 由 configure_runtime_paths
    # 在运行时才按架构填好；在文件顶层展开会得到 `rustc-1.98.0-.tar.xz`。
    RUSTC_BOOT_ARCHIVE="rustc-${RUST_BOOTSTRAP_VERSION}-${RUST_TARGET_TRIPLE}.tar.xz"
    CARGO_BOOT_ARCHIVE="cargo-${RUST_BOOTSTRAP_VERSION}-${RUST_TARGET_TRIPLE}.tar.xz"
    RUST_STD_BOOT_ARCHIVE="rust-std-${RUST_BOOTSTRAP_VERSION}-${RUST_TARGET_TRIPLE}.tar.xz"
}

rust_optimized_require_aarch64() {
    if [[ "${EXPECTED_ARCH}" != "aarch64" ]]; then
        log_message "ERROR: the optimized Rust variant carries AArch64 LLVM hip12 patches and cannot build on ${EXPECTED_ARCH}"
        return 30
    fi
    [[ "${SOFTWARE_VERSION}" == "1.99.1" ]] || {
        log_message "ERROR: the optimized Rust variant is pinned to 1.99.1 (bundles LLVM ${RUST_LLVM_BASE_VERSION})"
        return 30
    }
}

# The hip12 LLVM patches only exist for AArch64.  On any other target the
# optimized leg installs the same official prebuilt toolchain the base variant
# uses and records that no tuned code path is in the artifact.
rust_optimized_is_aarch64() {
    [[ "${EXPECTED_ARCH}" == "aarch64" ]]
}

rust_optimized_write_stock_variant() {
    mkdir -p "${RESULTS_DIR}" || return 30
    python3 - "${RESULTS_DIR}/build_variant.json" "${EXPECTED_ARCH}" \
        "${SOFTWARE_VERSION}" "${PERF_RUN_ID}" <<'PY'
import json
import sys
from pathlib import Path

output, architecture, version, run_id = sys.argv[1:5]
payload = {
    "variant": "optimized",
    "software": "rust",
    "version": version,
    "architecture": architecture,
    "run_id": run_id,
    "source": {"mode": "upstream-stock"},
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": (
            "the LLVM hip12 patches are AArch64-only; x86_64 installs the official "
            "prebuilt Rust toolchain without any hip12 code generation"
        ),
    },
    "parameters": {"variant": "optimized", "target_cpu": None, "benchmark_rustflags": None},
}
Path(output).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
PY
    log_message "recorded build variant: optimized (upstream stock toolchain, tuned paths not in effect)"
}

rust_optimized_install_dependencies() {
    install_build_dependencies || return $?
    log_message 'installing the extra packages needed to build rustc and LLVM from source'
    local -a dnf_options=()
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    container_exec_root dnf "${dnf_options[@]}" install -y patch ninja-build \
        libstdc++-devel perl-Data-Dumper || {
        log_message 'ERROR: failed to install the rustc/LLVM source build packages'
        return 30
    }
    local command_name
    for command_name in patch ninja cmake; do
        container_exec command -v "${command_name}" >/dev/null 2>&1 || {
            log_message "ERROR: required command is missing in the Rust container: ${command_name}"
            return 30
        }
    done
}

# 源码包优先取 Runner 预置目录，其次任务缓存，最后官方镜像；三种来源都先校验。
rust_optimized_fetch_source() {
    local offline="${RUST_ARCHIVE_DIR}/${RUST_SRC_ARCHIVE}"
    local archive="${PERF_WORK_DIR}/${RUST_SRC_ARCHIVE}"
    local source_url="https://mirrors.ustc.edu.cn/rust-static/dist/${RUST_SRC_DATE}/${RUST_SRC_ARCHIVE}"
    if [[ -s "${offline}" ]]; then
        log_message "using local Rust source archive: ${offline}"
        cp "${offline}" "${archive}" || return 30
    elif [[ -s "${archive}" ]]; then
        log_message "using cached Rust source archive: ${archive}"
    else
        log_message "downloading the official Rust ${SOFTWARE_VERSION} source archive"
        with_network_proxy curl -fL --retry 3 --connect-timeout 30 -o "${archive}" \
            "${source_url}" || return 30
    fi
    printf '%s  %s\n' "${RUST_SRC_SHA256}" "${archive}" | sha256sum -c - || return 30
    container_exec rm -rf "${RUST_SRC_DIR}" || return 30
    container_exec mkdir -p "${RUST_SRC_DIR}" || return 30
    log_message "extracting the Rust source archive into ${RUST_SRC_DIR}"
    container_exec tar -xJf "${archive}" -C "${RUST_SRC_DIR}" --strip-components=1 || return 30
    container_exec test -f "${RUST_SRC_DIR}/src/version" && \
        container_exec test -d "${RUST_SRC_DIR}/src/llvm-project/llvm" || {
        log_message 'ERROR: the Rust source archive is incomplete or misses the bundled llvm-project'
        return 30
    }
    rm -f "${archive}"
}

# 补丁只作用于本任务目录里的私有 llvm-project 副本，并在应用前后各校验一次。
rust_optimized_apply_llvm_patches() {
    [[ -s "${RUST_LLVM_PATCH}" ]] || {
        log_message "ERROR: the LLVM hip12 patch is missing: ${RUST_LLVM_PATCH}"
        return 30
    }
    printf '%s  %s\n' "${RUST_LLVM_PATCH_SHA256}" "${RUST_LLVM_PATCH}" | sha256sum -c - || return 30
    # Only PERF_WORK_DIR/RESULTS_DIR are mounted into the container, so the
    # repository patch is staged in the work directory before it is applied.
    local staged_patch="${PERF_WORK_DIR}/$(basename "${RUST_LLVM_PATCH}")"
    cp "${RUST_LLVM_PATCH}" "${staged_patch}" || return 30
    log_message "applying the AArch64 hip12 LLVM patch to the bundled LLVM ${RUST_LLVM_BASE_VERSION}"
    container_exec sh -c "cd '${RUST_SRC_DIR}/src/llvm-project' && patch -p1 --forward --batch --silent -i '${staged_patch}'" || {
        log_message 'ERROR: the LLVM hip12 patch did not apply cleanly; refusing to build an unpatched LLVM'
        return 30
    }
    # 每个补丁留一个可核对的落点，缺任何一个都说明补丁没有真正生效。
    local marker
    for marker in "llvm/lib/Target/AArch64/AArch64SchedHIP12.td:HIP12Model" \
                  "llvm/lib/Target/AArch64/AArch64MacroFusion.cpp:isOrrEorPair" \
                  "llvm/lib/Target/AArch64/AArch64ExpandPseudoInsts.cpp:TransformMovToMovprfx" \
                  "llvm/lib/Target/AArch64/AArch64TargetTransformInfo.cpp:ExpandOrderedFAdd"; do
        container_exec grep -q "${marker#*:}" "${RUST_SRC_DIR}/src/llvm-project/${marker%%:*}" || {
            log_message "ERROR: patch marker '${marker#*:}' is missing from ${marker%%:*} after patching"
            return 30
        }
    done
}

# 引导编译器解包到本任务目录，作为 x.py 的 stage0。
rust_optimized_install_bootstrap() {
    local archive expected offline index
    container_exec rm -rf "${RUST_BOOTSTRAP_DIR}" || return 30
    container_exec mkdir -p "${RUST_BOOTSTRAP_DIR}" || return 30
    # 归档名与校验值放在并列数组里：早期版本用 "name:archive:sha256" 字符串
    # 再 ${var#*:} 取值，最短前缀匹配会把 :sha256 一起留在归档名里，导致
    # 下载 URL 末尾多出 ":<digest>" 而 404。
    local -a bootstrap_archives=("${RUSTC_BOOT_ARCHIVE}" "${CARGO_BOOT_ARCHIVE}" "${RUST_STD_BOOT_ARCHIVE}")
    local -a bootstrap_digests=("${RUSTC_BOOT_SHA256}" "${CARGO_BOOT_SHA256}" "${RUST_STD_BOOT_SHA256}")
    for index in "${!bootstrap_archives[@]}"; do
        archive="${bootstrap_archives[index]}"
        expected="${bootstrap_digests[index]}"
        offline="${RUST_ARCHIVE_DIR}/${archive}"
        if [[ ! -s "${PERF_WORK_DIR}/${archive}" ]]; then
            if [[ -s "${offline}" ]]; then
                log_message "using the local bootstrap component: ${offline}"
                cp "${offline}" "${PERF_WORK_DIR}/${archive}" || return 30
            else
                log_message "downloading the bootstrap component: ${archive}"
                with_network_proxy curl -fL --retry 3 --connect-timeout 30 \
                    -o "${PERF_WORK_DIR}/${archive}" \
                    "https://mirrors.ustc.edu.cn/rust-static/dist/${RUST_BOOTSTRAP_DATE}/${archive}" || return 30
            fi
        fi
        printf '%s  %s\n' "${expected}" "${PERF_WORK_DIR}/${archive}" | sha256sum -c - || return 30
        # The component tarballs keep one <package>/ level below the top
        # directory, so strip two components to get bin/ and lib/ at the root.
        container_exec tar -xJf "${PERF_WORK_DIR}/${archive}" -C "${RUST_BOOTSTRAP_DIR}" --strip-components=2 || return 30
        rm -f "${PERF_WORK_DIR}/${archive}"
    done
    container_exec test -x "${RUST_BOOTSTRAP_DIR}/bin/rustc" || {
        log_message 'ERROR: the bootstrap rustc is missing'
        return 30
    }
    container_exec test -x "${RUST_BOOTSTRAP_DIR}/bin/cargo" || {
        log_message 'ERROR: the bootstrap cargo is missing'
        return 30
    }
    log_message "bootstrap toolchain ready: $(container_exec "${RUST_BOOTSTRAP_DIR}/bin/rustc" --version 2>/dev/null)"
}

rust_optimized_configure() {
    container_exec mkdir -p "${RUST_BUILD_HOME}" || return 30
    log_message "writing ${RUST_OPT_CONFIG}"
    # 关闭 CI-LLVM 预编译包下载，强制从打过补丁的 src/llvm-project 现场编译。
    local config
    config="$(cat <<EOF
[build]
build = "${RUST_TARGET_TRIPLE}"
host = ["${RUST_TARGET_TRIPLE}"]
target = ["${RUST_TARGET_TRIPLE}"]
docs = false
compiler-docs = false
extended = false
submodules = false
# 源码 tarball 自带 vendor/ 与 .cargo/config.toml：必须让 bootstrap 走 vendoring，
# 否则 rust_remap_debuginfo 会去扫空的 $CARGO_HOME/registry/src 并直接 panic，
# 同时 --frozen 也保证编译不依赖外网。
vendor = true
python = "python3"
rustc = "${RUST_BOOTSTRAP_DIR}/bin/rustc"
cargo = "${RUST_BOOTSTRAP_DIR}/bin/cargo"

[llvm]
download-ci-llvm = false
assertions = false

[rust]
debuginfo-level = 0

[install]
prefix = "${PERF_WORK_DIR}/rust-stage2-prefix"

[dist]
compression-formats = ["xz"]
EOF
)"
    # PERF_WORK_DIR is bind-mounted at the same absolute path, so the host
    # write lands directly in the container's build directory.
    printf '%s\n' "${config}" > "${RUST_OPT_CONFIG}" || return 30
    container_exec test -s "${RUST_OPT_CONFIG}" || {
        log_message 'ERROR: failed to write the rustc build configuration'
        return 30
    }
}

rust_optimized_build() {
    log_message 'building LLVM and rustc stage2 from the patched source (this takes hours)'
    # pipefail keeps x.py's exit status visible through the tee that writes the
    # full build log into the result directory.
    if ! container_exec bash -c \
        "set -o pipefail; export HOME='${RUST_BUILD_HOME}' PATH=\"${RUST_BOOTSTRAP_DIR}/bin:\$PATH\" && \
         cd '${RUST_SRC_DIR}' && ./x.py build --stage 2 -j \$(nproc) 2>&1 | tee '${RESULTS_DIR}/optimized-rustc-build.log'"; then
        log_message 'ERROR: rustc stage2 build failed; see optimized-rustc-build.log'
        return 30
    fi
    container_exec test -x "${RUST_STAGE2_DIR}/bin/rustc" || {
        log_message 'ERROR: stage2 rustc is missing after the build'
        return 30
    }
    log_message 'building the cargo tool with the freshly built stage2 rustc'
    if ! container_exec bash -c \
        "set -o pipefail; export HOME='${RUST_BUILD_HOME}' PATH=\"${RUST_STAGE2_DIR}/bin:${RUST_BOOTSTRAP_DIR}/bin:\$PATH\" && \
         cd '${RUST_SRC_DIR}' && ./x.py build --stage 2 src/tools/cargo -j \$(nproc) 2>&1 | tee -a '${RESULTS_DIR}/optimized-rustc-build.log'"; then
        log_message 'ERROR: the stage2 cargo build failed; see optimized-rustc-build.log'
        return 30
    fi
    # cargo 是“工具”而不是 rustc 本体：bootstrap 把工具链接到
    # build/<triple>/stage2-tools-bin/，不会出现在 stage2/bin 里。
    container_exec test -x "${RUST_CARGO_TOOL_BIN}" || {
        log_message "ERROR: the stage2 cargo tool is missing after the build: ${RUST_CARGO_TOOL_BIN}"
        return 30
    }
}

# 把 stage2 的 bin/lib 安装成与基础版相同的 RUST_HOME 布局，start/test/stop 无需改动。
rust_optimized_install_toolchain() {
    container_exec rm -rf "${RUST_HOME}" || return 30
    container_exec mkdir -p "${RUST_HOME}/bin" || return 30
    log_message "installing the stage2 toolchain into ${RUST_HOME}"
    container_exec cp -a "${RUST_STAGE2_DIR}/bin/." "${RUST_HOME}/bin/" || return 30
    container_exec cp -a "${RUST_STAGE2_DIR}/lib" "${RUST_HOME}/lib" || return 30
    container_exec cp -a "${RUST_CARGO_TOOL_BIN}" "${CARGO_BIN}" || return 30
    container_exec test -x "${RUSTC_BIN}" && container_exec test -x "${CARGO_BIN}" || {
        log_message 'ERROR: the installed toolchain is incomplete'
        return 30
    }
    record_actual_version || return $?
    log_message "installed rustc: $(< "${PERF_WORK_DIR}/rustc-version.txt")"
}

# 生效检查：真实版本、内置 LLVM 版本、hip12 CPU、ORR+EOR 融合特性、hip12 代码生成。
rust_optimized_verify() {
    local rustc_version llvm_version
    rustc_version="$(container_exec "${RUSTC_BIN}" --version 2>/dev/null | head -n 1)"
    llvm_version="$(container_exec "${RUSTC_BIN}" -vV 2>/dev/null | sed -n 's/^LLVM version: //p' | head -n 1)"
    [[ "${rustc_version}" == "rustc ${SOFTWARE_VERSION} "* ]] || {
        log_message "ERROR: the built rustc reports '${rustc_version}', expected ${SOFTWARE_VERSION}"
        return 30
    }
    [[ "${llvm_version}" == "${RUST_LLVM_BASE_VERSION}"* ]] || {
        log_message "ERROR: the built rustc reports LLVM '${llvm_version}', expected ${RUST_LLVM_BASE_VERSION}"
        return 30
    }
    container_exec sh -c "export PATH=\"${RUST_HOME}/bin:\$PATH\" && rustc --print target-cpus | grep -qw hip12" || {
        log_message 'ERROR: the built rustc does not know the hip12 CPU'
        return 30
    }
    container_exec sh -c "export PATH=\"${RUST_HOME}/bin:\$PATH\" && rustc --print target-features | grep -qw fuse-orr-eor" || {
        log_message 'ERROR: the built rustc does not expose the fuse-orr-eor feature (PR #586 not active)'
        return 30
    }
    # hip12 代码生成探针：用测试阶段同一组 RUSTFLAGS 编译一段 SVE2 可用的代码。
    # `-aarch64-expand-ordered-fadd` 是补丁 AArch64 后端的 cl::opt，选项不存在时
    # LLVM 在启动阶段就会报错，所以这条探针同时证明 594 的选项已被 stage2 rustc
    # 链接进来；探针失败说明补丁 LLVM 或 RUSTFLAGS 没有真正生效。
    container_exec sh -c \
        "export PATH=\"${RUST_HOME}/bin:\$PATH\" && cd '${TMPDIR}' && \
         printf 'pub fn f(a: [u64; 4], b: [u64; 4]) -> [u64; 4] { [a[0]|b[0], a[1]^b[1], a[2]&b[2], a[3]|b[3]] }\nfn main() { println!(\"{:?}\", f([1,2,3,4],[5,6,7,8])); }\n' > hip12-codegen.rs && \
         rustc ${RUST_OPT_RUSTFLAGS} -O hip12-codegen.rs -o hip12-codegen" || {
        log_message "ERROR: optimized code generation probe failed with RUSTFLAGS='${RUST_OPT_RUSTFLAGS}'"
        return 30
    }
    {
        printf 'variant=optimized\n'
        printf 'rustc_version=%s\n' "${rustc_version}"
        printf 'llvm_version=%s\n' "${llvm_version}"
        printf 'llvm_base_version=%s\n' "${RUST_LLVM_BASE_VERSION}"
        printf 'rust_source_sha256=%s\n' "${RUST_SRC_SHA256}"
        printf 'llvm_patch_sha256=%s\n' "${RUST_LLVM_PATCH_SHA256}"
        printf 'bootstrap_rustc_sha256=%s\n' "${RUSTC_BOOT_SHA256}"
        printf 'bootstrap_cargo_sha256=%s\n' "${CARGO_BOOT_SHA256}"
        printf 'bootstrap_rust_std_sha256=%s\n' "${RUST_STD_BOOT_SHA256}"
        printf 'benchmark_rustflags=%s\n' "${RUST_OPT_RUSTFLAGS}"
        printf 'expand_ordered_fadd=accepted\n'
        printf 'hip12_feature=fuse-orr-eor\n'
        printf 'hip12_cpu=present\n'
    } > "${RUST_OPT_EVIDENCE}"
    log_message "optimized toolchain verified: ${rustc_version} (LLVM ${llvm_version})"
}

build_rust_optimized() {
    initialize_runtime || return $?
    rust_optimized_paths
    if ! rust_optimized_is_aarch64; then
        log_message "NOTICE: the LLVM hip12 patches are AArch64-only (EXPECTED_ARCH=${EXPECTED_ARCH}); installing the official stock Rust ${SOFTWARE_VERSION} toolchain for this run"
        build_rust_base || return $?
        rust_optimized_write_stock_variant || return $?
        return 0
    fi
    rust_optimized_require_aarch64 || return $?
    configure_cargo_mirror || return $?
    require_rust_container || return $?
    rust_optimized_install_dependencies || return $?
    rust_optimized_fetch_source || return $?
    rust_optimized_apply_llvm_patches || return $?
    rust_optimized_install_bootstrap || return $?
    rust_optimized_configure || return $?
    rust_optimized_build || return $?
    rust_optimized_install_toolchain || return $?
    rust_optimized_verify || return $?
    install_rustc_perf || return $?
    build_collector || return $?
    cat > "${RESULTS_DIR}/build_variant.json" <<EOF
{
  "variant": "optimized",
  "parameters": {
    "variant": "optimized",
    "target_cpu": "hip12",
    "benchmark_rustflags": "${RUST_OPT_RUSTFLAGS}"
  },
  "provenance": {
    "rust_version": "${SOFTWARE_VERSION}",
    "rust_source_archive": "${RUST_SRC_ARCHIVE}",
    "rust_source_sha256": "${RUST_SRC_SHA256}",
    "llvm_version": "${RUST_LLVM_BASE_VERSION}",
    "llvm_patch": "patches/llvm-aarch64-hip12-23.1.1.patch",
    "llvm_patch_sha256": "${RUST_LLVM_PATCH_SHA256}",
    "llvm_upstream_prs": [568, 585, 586, 594],
    "llvm_upstream_branch": "dev_21.1.8",
    "llvm_upstream_commit": "eac83af749d0803f702e8a68efc3d5fc0d5c6f30",
    "bootstrap_rustc": "${RUST_BOOTSTRAP_VERSION}",
    "bootstrap_rustc_sha256": "${RUSTC_BOOT_SHA256}",
    "bootstrap_cargo_sha256": "${CARGO_BOOT_SHA256}",
    "bootstrap_rust_std_sha256": "${RUST_STD_BOOT_SHA256}",
    "build_stage": "2",
    "evidence": "optimized-build-evidence.txt"
  }
}
EOF
}
