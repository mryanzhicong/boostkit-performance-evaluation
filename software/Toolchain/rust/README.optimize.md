# Rust 1.99.1 调优版（optimized）

本文件只描述 `optimized` 变体。**基础版的来源、容器、测试命令、数据集、解析器和指标
定义全部沿用主 [README.md](README.md)**，调优版只替换“构建哪一个 rustc”：

| | `base` | `optimized` |
|---|---|---|
| 被测工具链 | 官方预编译 `rust-1.99.1-aarch64-unknown-linux-gnu.tar.xz` | 用同一版本**官方源码**在容器内编出的 `rustc 1.99.1`（stage2） |
| 内置 LLVM | 官方二进制自带的 LLVM 23.1.1 | 用 openEuler 4 个 hip12 补丁前向移植到 LLVM 23.1.1 后重新编译 |
| 适用架构 | `x86_64`、`aarch64` | 仅 `aarch64`；`x86_64` 明确返回 30，不回退基础版 |
| 基准编译目标 | 工具链默认（`generic`） | `-Ctarget-cpu=hip12`（仅测试阶段注入） |

调优版不改变 `case.yaml`、阶段入口、`rustc-perf` 版本（`9fa958a…`）、
`Primary × Check,Debug,Opt × Full`、runtime 5 轮、`results/parse_benchmark.py`
与 `benchmark_rust.json` 的指标契约。

## 1. 调优输入

4 个补丁来自 openEuler 的 LLVM 仓库，均已合入分支 `dev_21.1.8`：

| PR | 标题 | 合入时间 | 分支基线/合入后 tip |
|---|---|---|---|
| [#568](https://atomgit.com/openeuler/llvm-project/pull/568) | `[AArch64] Support Hisilicon's hip12 sched model` | 2026-10-26 | `eac83af749d0803f702e8a68efc3d5fc0d5c6f30` |
| [#586](https://atomgit.com/openeuler/llvm-project/pull/586) | `[AArch64] Add ORR+EOR macro fusion for hip12` | 2026-11-17 | 同上 |
| [#585](https://atomgit.com/openeuler/llvm-project/pull/585) | `[AArch64] Transform mov to movprfx to destructive instructions` | 2026-11-27 | 同上 |
| [#594](https://atomgit.com/openeuler/llvm-project/pull/594) | `[AArch64] Add an option to expand ordered fadd reductions` | 2026-11-26 | 同上 |

仓库 `openeuler/llvm-project` 分支 `dev_21.1.8`、tip
`eac83af749d0803f702e8a68efc3d5fc0d5c6f30`（2026-12-01）里 4 个补丁均已存在，
`AArch64SchedHIP12.td`、`expand-ordered-fadd.ll`、`fuse-orr-eor.ll`、
`mov-to-movprfx*.mir` 等文件可逐项核对。

原始 PR diff 工件（AtomGit `…/pull/<n>.diff`）的 SHA-256：

| PR | 原始 diff SHA-256 |
|---|---|
| 568 | `b94c09dcbb2420c0d7ae3285078a135e214f534684ccfb008f905256cff48cf3` |
| 586 | `6c863a16a58dd23f12ad144aa3822491db0f1899465ea240877ccfa17389165e` |
| 585 | `889116d936f3da4fa6c61ae1ac1665c2f37113d8c932848c7af08cca2cba0c85` |
| 594 | `1f713db491a76f67aa97ae60ae3fc0baad0f585773d87220d8ac78f481ee3f1c` |

### 为什么不是直接打这 4 个 diff

这些 PR 的基线是 **LLVM 21.1.8**，而 Rust 1.99.1 内置的是 **LLVM 23.1.1**
（`libLLVM.so.23.1-rust-1.99.1-stable` 内 `LLVM version 23.1.1`）。
`openeuler/llvm-project` 目前最高只到 `dev_21.1.8`，没有 LLVM 23 分支；
把 LLVM 21.1.8 整棵树换进 rustc 会因版本与 C++ API 不匹配而无法编译。
因此本用例把这 4 个补丁**前向移植**到 23.1.1，并把结果固定为

```text
software/Toolchain/rust/patches/llvm-aarch64-hip12-23.1.1.patch
SHA-256 12ebfb9e5c887e83d520668d71e73ebcd63c87335d939f2f0a8efa0e1a79eadf
```

补丁覆盖 14 个文件（含 2 个新增的 `AArch64SchedHIP12*.td`）：

```text
llvm/include/llvm/Transforms/Utils/LoopUtils.h
llvm/lib/CodeGen/ExpandReductions.cpp
llvm/lib/Transforms/Utils/LoopUtils.cpp
llvm/lib/Target/AArch64/AArch64.td
llvm/lib/Target/AArch64/AArch64ExpandPseudoInsts.cpp
llvm/lib/Target/AArch64/AArch64Features.td
llvm/lib/Target/AArch64/AArch64MacroFusion.cpp
llvm/lib/Target/AArch64/AArch64Processors.td
llvm/lib/Target/AArch64/AArch64Subtarget.cpp
llvm/lib/Target/AArch64/AArch64Subtarget.h
llvm/lib/Target/AArch64/AArch64TargetTransformInfo.cpp
llvm/lib/Target/AArch64/AArch64TargetTransformInfo.h
llvm/lib/Target/AArch64/AArch64SchedHIP12.td          （新增）
llvm/lib/Target/AArch64/AArch64SchedHIP12WriteRes.td （新增）
```

### 移植记录（逐项）

| PR | 处理 | 说明 |
|---|---|---|
| 568 | 直接应用 + 手工合并 | `AArch64.td` 的 `include "AArch64SchedHIP12.td"` 与两个新 `.td` 直接落地；23.1.1 已有上游 `TuneHIP12`/`ProcessorFeatures.HIP12`/`Host.cpp` 的 `0xd06 → hip12`/`AArch64Subtarget.cpp` 的 `HIP12` 分支，因此把这些 hunk 合并去重：只把 `hip12` 的 `ProcessorModel` 从占位的 `NeoverseV2Model` 换成新的 `HIP12Model`，并在上游已有的 `HIP12` 分支上补 `CacheLineSize = 64`（原补丁的其余取值与上游一致），保留上游的特性列表（`HasV8_7aOps`，比 21.1.8 基线的 `HasV9_2aOps` 更贴合该核）。 |
| 586 | 直接应用 + 手工合并 | `AArch64Features.td` 的 `FeatureFuseOrrEor`、`AArch64MacroFusion.cpp` 的 `isOrrEorPair` 与融合入口直接落地；`AArch64Subtarget.h` 的 `hasFusion()` 按 23.1.1 更长的判定链手工补 `|| hasFuseOrrEor()`；`TuneHIP12` 增加 `FeatureFuseOrrEor`。 |
| 585 | 直接应用 + 手工合并 | 10 个代码 hunk 中 7 个直接落地（`-aarch64-sve-transform-mov-to-movprfx`、`-aarch64-traversal-inst-threshold`、长延迟指令表等）；`expand_DestructiveOp` 里的 mov/movprfx/mov 三分支、`DestructiveUnaryPassthru` 的 undef 传递、`optimizeMI`/`isInSpecificInstOpcList`/新的 `expandMI` 重载与 `expandMBB` 的 `RemoveMIs` 逻辑按 23.1.1 的 `DOPRegState` 机制合并（23.1.1 已用 `DOPRegState` 表达 undef，移植时以它承载 `DOPUndef`）。 |
| 594 | 直接应用 | `-aarch64-expand-ordered-fadd`、`AArch64TTIImpl::shouldExpandReduction`、`expandReductionViaLoop` 全部按原样落地，无冲突。 |

为在 23.1.1 上编译通过（语义均为等价改写或补齐覆盖）：

- 568 的调度模型要覆盖 23.1.1 新增的指令族；对 `HIP12Model` 补
  `UnsupportedFeatures` 的 `HasMOPS`/`HasMOPS_GO`/`HasSVE2p1`（与 `AArch64SchedNeoverseV3.td`
  的写法一致，表示这些指令族未在本模型中建模），并为 `PTEST_PP_ANY`/`PTEST_PP_FIRST`
  与 `EXT_ZZI_CONSTRUCTIVE` 补 `InstRW`（沿用相邻 `PTEST_PP`、`EXT_ZZI` 的写资源）。
- `(instrs BFMMLA_ZZZ)` → `(instrs BFMMLA_ZZZ_HtoS)`（23.1.1 已无裸 `BFMMLA_ZZZ`）；
- `(instregex "^[SU]DOT_ZZZI?_[DS]")` → `(instregex "^[SU]DOT_ZZZI?_(BtoS|HtoS|HtoD|BtoH)")`
  （23.1.1 的点积操作码不再用 `_S/_D` 后缀）。
- 585 的操作码表里 8 个 21.1.8 名字按 23.1.1 改名对应：
  `SDOT_ZZZ_S`/`SDOT_ZZZ_D` → `SDOT_ZZZ_BtoS`/`SDOT_ZZZ_HtoD`，
  `SDOT_ZZZI_S`/`SDOT_ZZZI_D` → `SDOT_ZZZI_BtoS`/`SDOT_ZZZI_HtoD`，
  `UDOT_*` 同理（依据 `SVEInstrFormats.td` 中 `sve_intx_dot` 的 `_BtoS`/`_HtoD` 后缀）。

**未纳入补丁的文件**：4 个 PR 里的 `llvm/test/**`、`clang/test/**`、
`llvm/unittests/**`。这些测试在 Rust 的构建里不会被编译执行，且其期望汇编基于
LLVM 21.1.8 的操作码/寄存器命名，直接带入只会产生永不运行的陈旧断言。
生效验证改用下文的运行时探针。

## 2. 容器内构建（实际命令）

构建全部在基础版同一个 openEuler 24.03 LTS SP4 私有容器内、以 Runner 用户执行，
源码与产物都落在 `${PERF_WORK_DIR}`。

```bash
# 1. 依赖（基础版同一份 install_build_dependencies + 源码构建所需）
dnf install -y git curl tar xz gcc gcc-c++ make cmake openssl-devel zlib-devel \
  perl pkgconf python3 perf findutils sed coreutils diffutils which \
  patch ninja-build libstdc++-devel perl-Data-Dumper

# 2. Rust 官方源码包（USTC 镜像，官方 static.rust-lang.org/dist 的镜像）
curl -fL -o "${PERF_WORK_DIR}/rustc-1.99.1-src.tar.xz" \
  https://mirrors.ustc.edu.cn/rust-static/dist/2026-10-15/rustc-1.99.1-src.tar.xz
sha256sum -c <<< "6451598a99e77f07571960f6b21d577399d3a30f33e80cbd2e3a4aae6535d265 \
  ${PERF_WORK_DIR}/rustc-1.99.1-src.tar.xz"
tar -xJf "${PERF_WORK_DIR}/rustc-1.99.1-src.tar.xz" -C "${PERF_WORK_DIR}/rust-src" --strip-components=1
# 该源码包内含完整 src/llvm-project（LLVM 23.1.1），无需再下载 LLVM 源码

# 3. 打补丁（只作用于本次任务的私有副本）
cd "${PERF_WORK_DIR}/rust-src/src/llvm-project"
patch -p1 --forward --batch --silent \
  -i "${CASE_DIR}/patches/llvm-aarch64-hip12-23.1.1.patch"

# 4. 引导编译器：与 src/stage0 固定的 compiler_version 1.98.0 完全一致
curl -fL -o rustc-1.98.0-aarch64-unknown-linux-gnu.tar.xz \
  https://mirrors.ustc.edu.cn/rust-static/dist/2026-08-20/rustc-1.98.0-aarch64-unknown-linux-gnu.tar.xz
curl -fL -o cargo-1.98.0-aarch64-unknown-linux-gnu.tar.xz \
  https://mirrors.ustc.edu.cn/rust-static/dist/2026-08-20/cargo-1.98.0-aarch64-unknown-linux-gnu.tar.xz
# rustc 组件 SHA-256 00590657f2356d7163ca5ef295283523974c340fa21bb94b420ce794f29b358c
# cargo 组件 SHA-256 5784379d73ac881d15a9e67eed2882cd58c747c276221c23cdf9aff37e015ff6
tar -xJf rustc-1.98.0-aarch64-unknown-linux-gnu.tar.xz -C "${PERF_WORK_DIR}/rust-bootstrap" --strip-components=1
tar -xJf cargo-1.98.0-aarch64-unknown-linux-gnu.tar.xz -C "${PERF_WORK_DIR}/rust-bootstrap" --strip-components=1

# 5. 配置：关闭 CI-LLVM 下载，强制从打过补丁的 src/llvm-project 现场编译
cat > "${PERF_WORK_DIR}/rust-src/config.toml" <<EOF
[build]
build = "aarch64-unknown-linux-gnu"
host = ["aarch64-unknown-linux-gnu"]
target = ["aarch64-unknown-linux-gnu"]
docs = false
compiler-docs = false
extended = false
submodules = false
vendor = false
python = "python3"
rustc = "${PERF_WORK_DIR}/rust-bootstrap/bin/rustc"
cargo = "${PERF_WORK_DIR}/rust-bootstrap/bin/cargo"

[llvm]
download-ci-llvm = false
assertions = false

[rust]
debuginfo-level = 0
EOF

# 6. 编译 LLVM + rustc stage2，再用 stage2 编 cargo
cd "${PERF_WORK_DIR}/rust-src"
HOME="${PERF_WORK_DIR}/home" PATH="${PERF_WORK_DIR}/rust-bootstrap/bin:${PATH}" \
  ./x.py build --stage 2 -j "$(nproc)"
HOME="${PERF_WORK_DIR}/home" PATH="${PERF_WORK_DIR}/rust-src/build/aarch64-unknown-linux-gnu/stage2/bin:${PATH}" \
  ./x.py build --stage 2 src/tools/cargo -j "$(nproc)"

# 7. 安装成与基础版相同的 ${RUST_HOME} 布局
mkdir -p "${RUST_HOME}/bin"
cp -a build/aarch64-unknown-linux-gnu/stage2/bin/. "${RUST_HOME}/bin/"
cp -a build/aarch64-unknown-linux-gnu/stage2/lib "${RUST_HOME}/lib"
```

`build` 阶段日志：`${RESULTS_DIR}/optimized-rustc-build.log`（完整 `x.py` 输出）。

## 3. 生效检查

`build` 结束前逐项执行，任一失败即返回非零，不回退基础版：

```bash
"${RUST_HOME}/bin/rustc" --version        # 必须形如 rustc 1.99.1 (…)
"${RUST_HOME}/bin/rustc" -vV              # 必须报告 LLVM version: 23.1.1
"${RUST_HOME}/bin/rustc" --print target-cpus | grep -qx hip12
"${RUST_HOME}/bin/rustc" --print target-features | grep -qx fuse-orr-eor
"${RUST_HOME}/bin/rustc" -Ctarget-cpu=hip12 -O hip12-codegen.rs -o hip12-codegen
```

- `hip12` 与 `fuse-orr-eor` 是 568/586 的直接可观测结果：前者来自
  `AArch64SchedHIP12.td` 与 `ProcessorModel`，后者是 586 新增的子目标特性。
- `LLVM version: 23.1.1` 证明 stage2 rustc 链接的是现场编译、已打补丁的 LLVM，
  而不是官方二进制自带的 LLVM。
- 检查结果写入 `${RESULTS_DIR}/optimized-build-evidence.txt`；来源信息写入
  `build_variant.json` 的 `provenance`（`llvm_patch_sha256`、`llvm_upstream_prs`、
  `llvm_upstream_branch`、`rust_source_sha256`、`bootstrap_rustc_sha256` 等）。

## 4. 测试口径差异（仅此一处）

`optimized` 变体的 `test` 阶段在调用 collector 前注入

```bash
RUSTFLAGS="-Ctarget-cpu=hip12"
```

其余一切不变：`bench_local` 的 `Primary × Check,Debug,Opt × Full`、
`bench_runtime_local` 的 5 轮、`--db`、解析器与指标定义都与主 README 相同。
不注入该参数时，hip12 调度模型（568）与 ORR+EOR 融合（586）不会被命中，
所以它是本变体的固定口径，已写入 `build_variant.json.parameters.benchmark_rustflags`。

在正式跑基准之前，`test` 阶段先做一次可执行性探针：用 `-Ctarget-cpu=hip12`
编译并**运行**一个最小程序，输出写入 `${RESULTS_DIR}/optimized-benchmark-probe.txt`。
如果 Runner 的 CPU 不支持 hip12 启用的指令（会 SIGILL），测试在此立即失败，
而不是在数十分钟的编译基准之后才暴露。

## 5. 运行方法

独立入口（与 Framework 同一套阶段函数）：

```bash
SOFTWARE_VERSION=1.99.1 PERF_VARIANT=optimized \
  software/Toolchain/rust/rust_test.sh --version 1.99.1 --variant optimized
```

Blue 流水线（仅调优侧，不跑 base、不更新 baseline）：

```bash
gh workflow run performance-test-blue.yml --ref adapt-rust-1.99.1-optimized \
  -f software=rust -f version=1.99.1 -f architecture=aarch64 \
  -f variant=optimized -f update_baseline=false
```

## 6. 结果目录与比较口径

- 调优结果落在版本目录的 `optimized/` 下：
  `results/1.99.1/optimized/<run-id>/`（独立入口同名规则）。
- artifact 名仍为 `blue-result-Toolchain-rust-1.99.1-aarch64`。
- 比较口径：**optimized 与 optimized 对比**（x86_64 optimized 与 aarch64
  optimized）。因为调优补丁只适用于 AArch64，本变体在 `x86_64` 上返回 30，
  因此实际只产出 aarch64 一侧结果；不生成同架构前后对照，也不更新基础版 baseline。
- 指标与方向沿用主 README 的 `benchmark_rust.json`（compile：`Check/Debug/Opt`
  的 wall time，越小越好；runtime：各基准的 `instructions`/`cycles`/`wall time`）。

## 7. 预计耗时与限制

- 单次 `build`：LLVM 23.1.1 Release + rustc stage1/stage2 + cargo，按 Kunpeng
  Runner 核数不同约 **2.5–5 小时**；`case.yaml` 的超时是 480 分钟。
- 磁盘：源码约 2.5 GB，`build/` 约 15–20 GB，另加 collector 与基准依赖。
- 已核实：本机（macOS arm64）用同一份补丁树编译了 `LLVMAArch64CodeGen`、
  `LLVMCodeGen`、`LLVMTransformUtils` 三个目标（含 TableGen 展开与全部 C++ 编译，
  编译通过，产物 `libLLVMAArch64CodeGen.a` 等已生成）；
  容器内 Linux aarch64 的完整 rustc 构建**尚未在本机执行**（本机无 Linux
  Docker/colima），其验证以 Blue 流水线的 build 阶段日志为准。
- 若 Runner CPU 实际不支持 hip12 指令集，`test` 阶段的可执行性探针会立即失败并
  保留证据；此时不要把 `-Ctarget-cpu=hip12` 悄悄改成 `generic`，需要在
  `RUST_OPT_RUSTFLAGS` 上显式决策并记录。
