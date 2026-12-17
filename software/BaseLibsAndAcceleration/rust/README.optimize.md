# Rust 1.99.1 调优版（optimized）

本文件只描述 `optimized` 变体。**基础版的来源、容器、测试命令、数据集、解析器和指标
定义全部沿用主 [README.md](README.md)**，调优版只替换“构建哪一个 rustc、用哪份 LLVM”：

| | `base` | `optimized` |
|---|---|---|
| 被测工具链 | 官方预编译 `rust-1.99.1-aarch64-unknown-linux-gnu.tar.xz` | 用同一版本**官方源码**在容器内编出的 `rustc 1.99.1`（stage2） |
| 内置 LLVM | 官方二进制自带的 LLVM 23.1.1 | 从 openEuler 源码树**单独编译的 LLVM 21.1.8**（已含 4 个 hip12 优化） |
| 适用架构 | `x86_64`、`aarch64` | 仅 `aarch64` 使用 hip12 优化；`x86_64` 安装官方原版工具链并标记调优未生效 |
| RUSTFLAGS | 不注入 | 构建期 `RUSTFLAGS_NOT_BOOTSTRAP`、测试期 `RUSTFLAGS`，均为 `-Ctarget-cpu=hip12 -Cllvm-args=-aarch64-expand-ordered-fadd=true` |

调优版不改变 `case.yaml`、阶段入口、`rustc-perf` 版本（`9fa958a…`）、
`Primary × Check,Debug,Opt × Full`、runtime 5 轮、`results/parse_benchmark.py`
与 `benchmark_rust.json` 的指标契约。

## 1. 调优输入

4 个 AArch64 hip12 优化来自 openEuler 的 LLVM 仓库，均已合入分支 `dev_21.1.8`：

| PR | 标题 | 合入时间 | 分支基线/合入后 tip |
|---|---|---|---|
| [#568](https://atomgit.com/openeuler/llvm-project/pull/568) | `[AArch64] Support Hisilicon's hip12 sched model` | 2026-10-26 | `eac83af749d0803f702e8a68efc3d5fc0d5c6f30` |
| [#586](https://atomgit.com/openeuler/llvm-project/pull/586) | `[AArch64] Add ORR+EOR macro fusion for hip12` | 2026-11-17 | 同上 |
| [#585](https://atomgit.com/openeuler/llvm-project/pull/585) | `[AArch64] Transform mov to movprfx to destructive instructions` | 2026-11-27 | 同上 |
| [#594](https://atomgit.com/openeuler/llvm-project/pull/594) | `[AArch64] Add an option to expand ordered fadd reductions` | 2026-11-26 | 同上 |

调优版编译的 LLVM 就是这棵树本身（`openeuler-mirror/llvm-project` 分支
`dev_21.1.8`，commit `eac83af749d0803f702e8a68efc3d5fc0d5c6f30`，2026-12-01），
因此**不再需要任何补丁**：

```text
仓库      openeuler-mirror/llvm-project
分支/提交  dev_21.1.8 / eac83af749d0803f702e8a68efc3d5fc0d5c6f30
归档      llvm-project-eac83af749d0803f702e8a68efc3d5fc0d5c6f30.tar.gz
SHA-256   68d88c2eba189dc6f0fc840d12eddcc235125e24255bb4fd83c15cccaed4eb8c
大小      242,982,948 字节
```

4 个优化在这棵树里的落点（构建前逐项核对，缺一个即失败）：

| PR | 文件 | 落点标记 |
|---|---|---|
| 568 | `llvm/lib/Target/AArch64/AArch64SchedHIP12.td` | `HIP12Model` |
| 586 | `llvm/lib/Target/AArch64/AArch64MacroFusion.cpp` | `isOrrEorPair` |
| 586 | `llvm/lib/Target/AArch64/AArch64Features.td` | `fuse-orr-eor` |
| 585 | `llvm/lib/Target/AArch64/AArch64ExpandPseudoInsts.cpp` | `TransformMovToMovprfx` |
| 594 | `llvm/lib/Target/AArch64/AArch64TargetTransformInfo.cpp` | `ExpandOrderedFAdd` |

原始 PR diff 工件（AtomGit `…/pull/<n>.diff`）的 SHA-256，供来源核对：

| PR | 原始 diff SHA-256 |
|---|---|
| 568 | `b94c09dcbb2420c0d7ae3285078a135e214f534684ccfb008f905256cff48cf3` |
| 586 | `6c863a16a58dd23f12ad144aa3822491db0f1899465ea240877ccfa17389165e` |
| 585 | `889116d936f3da4fa6c61ae1ac1665c2f37113d8c932848c7af08cca2cba0c85` |
| 594 | `1f713db491a76f67aa97ae60ae3fc0baad0f585773d87220d8ac78f481ee3f1c` |

### 为什么把 LLVM 换成 21.1.8

- 这 4 个 PR 的基线就是 **LLVM 21.1.8**，`openeuler-mirror/llvm-project` 也只有
  `dev_21.1.8`（没有 LLVM 23 分支）。直接用这份树编译，4 个优化**原样生效**，
  不存在前向移植带来的操作码改名、`DOPRegState` 语义差异等风险。
- rustc 1.99.1 的 bootstrap 接受 `>= 21` 的外部 LLVM：`check_llvm_version` 在
  `src/bootstrap/src/core/build_steps/llvm.rs` 里是
  `if major >= 21 { ok } else panic!("bad LLVM version: ..., need >=21")`，
  `compiler/rustc_llvm/build.rs` 的注释也把“最低 LLVM 版本升到 22”留作未来清理项
   —— 21 在支持区间内。
- 用法是 `[target.<triple>] llvm-config`：LLVM 编成静态库前缀后由 `rustc_llvm`
  通过 `llvm-config --link-static` 链接，不碰 `src/llvm-project`，也不下载
  CI 预编译 LLVM。

此前版本的“LLVM 23.1.1 前向移植补丁”
（`patches/llvm-aarch64-hip12-23.1.1.patch`）已随本次切换删除。

## 2. 容器内构建（实际命令）

构建全部在基础版同一个 openEuler 24.03 LTS SP4 私有容器内、以 Runner 用户执行，
源码与产物都落在 `${PERF_WORK_DIR}`。

```bash
# 1. 依赖（基础版同一份 install_build_dependencies + LLVM/rustc 源码构建所需）
dnf install -y git curl tar xz gcc gcc-c++ make cmake openssl-devel zlib-devel \
  perl pkgconf python3 perf findutils sed coreutils diffutils which \
  ninja-build libstdc++-devel perl-Data-Dumper

# 2. Rust 官方源码包：download_rust_dist 按 RUST_DIST_MIRRORS（默认 USTC →
#    SJTU → static.rust-lang.org）依次尝试，持续 <300 KB/s 超过 45 秒即换源，
#    并用 --continue-at - 断点续传，避免单镜像掉速把 build 卡住数小时。
curl -fL --continue-at - --speed-limit 300000 --speed-time 45 \
  -o "${PERF_WORK_DIR}/rustc-1.99.1-src.tar.xz" \
  https://mirrors.ustc.edu.cn/rust-static/dist/2026-10-15/rustc-1.99.1-src.tar.xz
sha256sum -c <<< "6451598a99e77f07571960f6b21d577399d3a30f33e80cbd2e3a4aae6535d265 \
  ${PERF_WORK_DIR}/rustc-1.99.1-src.tar.xz"
tar -xJf "${PERF_WORK_DIR}/rustc-1.99.1-src.tar.xz" -C "${PERF_WORK_DIR}/rust-src" --strip-components=1

# 3. 外部 LLVM 21.1.8：先 gh-proxy、再直连 codeload，带速度下限与断点续传；
#    解包后核对 5 个 hip12 落点（见第 1 节），缺任何一个都失败。
curl -fL --continue-at - --speed-limit 200000 --speed-time 60 \
  -o "${PERF_WORK_DIR}/llvm-project-eac83af749d0803f702e8a68efc3d5fc0d5c6f30.tar.gz" \
  "https://gh-proxy.com/https://codeload.github.com/openeuler-mirror/llvm-project/tar.gz/eac83af749d0803f702e8a68efc3d5fc0d5c6f30"
sha256sum -c <<< "68d88c2eba189dc6f0fc840d12eddcc235125e24255bb4fd83c15cccaed4eb8c \
  ${PERF_WORK_DIR}/llvm-project-eac83af749d0803f702e8a68efc3d5fc0d5c6f30.tar.gz"
tar -xzf "${PERF_WORK_DIR}/llvm-project-eac83af749d0803f702e8a68efc3d5fc0d5c6f30.tar.gz" \
  -C "${PERF_WORK_DIR}/llvm-project" --strip-components=1

# 3b. 只编 AArch64 后端的 Release 静态库 LLVM（测试/示例/文档全关）
mkdir -p "${PERF_WORK_DIR}/llvm-project-build"
cd "${PERF_WORK_DIR}/llvm-project-build"
cmake -G Ninja "${PERF_WORK_DIR}/llvm-project/llvm" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="${PERF_WORK_DIR}/llvm-21.1.8" \
  -DLLVM_TARGETS_TO_BUILD=AArch64 \
  -DLLVM_ENABLE_ASSERTIONS=OFF \
  -DLLVM_ENABLE_PROJECTS= \
  -DLLVM_ENABLE_BINDINGS=OFF \
  -DLLVM_ENABLE_ZLIB=OFF -DLLVM_ENABLE_ZSTD=OFF -DLLVM_ENABLE_LIBXML2=OFF \
  -DLLVM_ENABLE_TERMINFO=OFF -DLLVM_ENABLE_LIBEDIT=OFF -DLLVM_ENABLE_CURL=OFF \
  -DLLVM_INCLUDE_TESTS=OFF -DLLVM_INCLUDE_EXAMPLES=OFF \
  -DLLVM_INCLUDE_DOCS=OFF -DLLVM_INCLUDE_BENCHMARKS=OFF
ninja install

# 4. 引导编译器：与 src/stage0 固定的 compiler_version 1.98.0 完全一致
# rustc 组件只带编译器与 lld，stage0 编译还需要宿主目标的 rust-std，三个组件
# 都解包到同一个 sysroot（各组件顶层多一层 <package>/，所以 strip 2 层）。
for component in \
  rustc-1.98.0-aarch64-unknown-linux-gnu.tar.xz \
  cargo-1.98.0-aarch64-unknown-linux-gnu.tar.xz \
  rust-std-1.98.0-aarch64-unknown-linux-gnu.tar.xz; do
  curl -fL --continue-at - --speed-limit 300000 --speed-time 45 \
    -o "${PERF_WORK_DIR}/${component}" \
    "https://mirrors.ustc.edu.cn/rust-static/dist/2026-08-20/${component}"
done
# rustc     组件 SHA-256 00590657f2356d7163ca5ef295283523974c340fa21bb94b420ce794f29b358c
# cargo     组件 SHA-256 5784379d73ac881d15a9e67eed2882cd58c747c276221c23cdf9aff37e015ff6
# rust-std  组件 SHA-256 a36f7ac98af20ef0ba6368aace0345efabbebaef7962eba99f47190fd256162d
for component in rustc-1.98.0-aarch64-unknown-linux-gnu.tar.xz \
                 cargo-1.98.0-aarch64-unknown-linux-gnu.tar.xz \
                 rust-std-1.98.0-aarch64-unknown-linux-gnu.tar.xz; do
  tar -xJf "${PERF_WORK_DIR}/${component}" -C "${PERF_WORK_DIR}/rust-bootstrap" \
    --strip-components=2
done
# 解包后应有 ${PERF_WORK_DIR}/rust-bootstrap/bin/{rustc,cargo} 与
# lib/rustlib/aarch64-unknown-linux-gnu/lib/libstd-*.rlib

# 5. 配置：llvm-config 指向外部 LLVM 21.1.8，bootstrap 既不下载也不编译 LLVM
cat > "${PERF_WORK_DIR}/rust-src/config.toml" <<EOF
[build]
build = "aarch64-unknown-linux-gnu"
host = ["aarch64-unknown-linux-gnu"]
target = ["aarch64-unknown-linux-gnu"]
docs = false
compiler-docs = false
extended = false
submodules = false
vendor = true   # 源码 tarball 自带 vendor/ 与 .cargo/config.toml
python = "python3"
rustc = "${PERF_WORK_DIR}/rust-bootstrap/bin/rustc"
cargo = "${PERF_WORK_DIR}/rust-bootstrap/bin/cargo"

[llvm]
download-ci-llvm = false
assertions = false

[target.aarch64-unknown-linux-gnu]
llvm-config = "${PERF_WORK_DIR}/llvm-21.1.8/bin/llvm-config"

[rust]
debuginfo-level = 0
EOF

# 6. RUSTFLAGS 全局生效（构建期）+ 编译 rustc stage2，再用 stage2 编 cargo。
#    注意变量名：bootstrap 的 Rustflags::propagate_rustflag_envs 会无条件把
#    环境里的 RUSTFLAGS 折进 **stage0** 的每次 cargo 调用，而 stage0 是官方
#    1.98.0（其 LLVM 不认识 hip12 与 -aarch64-expand-ordered-fadd），所以构建期
#    必须用只作用于 stage≠0 的 RUSTFLAGS_NOT_BOOTSTRAP —— 它覆盖 stage1→stage2
#    rustc、std 与 tools，等价于“新编译器编出来的一切都带调优 flags”。
export RUSTFLAGS_NOT_BOOTSTRAP="-Ctarget-cpu=hip12 -Cllvm-args=-aarch64-expand-ordered-fadd=true"
cd "${PERF_WORK_DIR}/rust-src"
HOME="${PERF_WORK_DIR}/home" PATH="${PERF_WORK_DIR}/rust-bootstrap/bin:${PATH}" \
  ./x.py build --stage 2 -j "$(nproc)"
HOME="${PERF_WORK_DIR}/home" PATH="${PERF_WORK_DIR}/rust-src/build/aarch64-unknown-linux-gnu/stage2/bin:${PATH}" \
  ./x.py build --stage 2 src/tools/cargo -j "$(nproc)"

# 7. 安装成与基础版相同的 ${RUST_HOME} 布局
mkdir -p "${RUST_HOME}/bin"
cp -a build/aarch64-unknown-linux-gnu/stage2/bin/. "${RUST_HOME}/bin/"
cp -a build/aarch64-unknown-linux-gnu/stage2/lib "${RUST_HOME}/lib"
# cargo 属于 bootstrap 的“工具”，产物在 stage2-tools-bin/，不在 stage2/bin：
cp -a build/aarch64-unknown-linux-gnu/stage2-tools-bin/cargo "${RUST_HOME}/bin/cargo"
```

`vendor = true` 是必须的：bootstrap 在 `rust_remap_debuginfo` 打开时会用
`vendored_crates_path()`；取不到 vendor 目录时它会去读
`$CARGO_HOME/registry/src`，而该目录在首次构建前并不存在，会直接 panic
（`std::fs::read_dir(registry_src) failed`）。走 vendoring 同时让 cargo 带
`--frozen`，源码包里的 `vendor/` 就是完整依赖集。

日志：LLVM 构建写 `${RESULTS_DIR}/llvm-21.1.8-build.log`，rustc 构建写
`${RESULTS_DIR}/optimized-rustc-build.log`；CMake 参数与源码来源写
`${RESULTS_DIR}/llvm-build-provenance.txt`。

## 3. 生效检查

`build` 结束前逐项执行，任一失败即返回非零，不回退基础版：

```bash
"${RUST_HOME}/bin/rustc" --version        # 必须形如 rustc 1.99.1 (…)
"${RUST_HOME}/bin/rustc" -vV              # 必须报告 LLVM version: 21.1.8
"${PERF_WORK_DIR}/llvm-21.1.8/bin/llvm-config" --version   # 必须报告 21.1.8
"${RUST_HOME}/bin/rustc" --print target-cpus | grep -qw hip12
"${RUST_HOME}/bin/rustc" --print target-features | grep -qw fuse-orr-eor
"${RUST_HOME}/bin/rustc" -Ctarget-cpu=hip12 \
  -Cllvm-args=-aarch64-expand-ordered-fadd=true -O hip12-codegen.rs -o hip12-codegen
```

- `LLVM version: 21.1.8` 证明 stage2 rustc 链接的就是容器内编出来的 LLVM 21.1.8，
  而不是官方二进制自带的 23.1.1。
- `hip12` 与 `fuse-orr-eor` 是 568/586 的直接可观测结果：前者来自
  `AArch64SchedHIP12.td` 与 `ProcessorModel`，后者是 586 新增的子目标特性。
- 最后一条探针用与测试阶段完全相同的 RUSTFLAGS 编译：`-aarch64-expand-ordered-fadd`
  是 AArch64 后端的 `cl::opt`，选项不存在时 LLVM 会在启动阶段报未知参数，
  所以探针通过即证明 594 的选项已随这份 LLVM 链接进 stage2 rustc。
- 检查结果写入 `${RESULTS_DIR}/optimized-build-evidence.txt`（含
  `llvm_source_commit`、`llvm_source_sha256`、`build_rustflags_env`、
  `build_rustflags`、`benchmark_rustflags` 等）；来源信息同时写入
  `build_variant.json` 的 `provenance`。

## 4. 测试口径差异（仅此一处）

`optimized` 变体的 `test` 阶段在调用 collector 前**全局导出**

```bash
export RUSTFLAGS="-Ctarget-cpu=hip12 -Cllvm-args=-aarch64-expand-ordered-fadd=true"
```

`common.sh` 的 `container_exec` 会把 `RUSTFLAGS` 原样带进容器的每个命令，
所以 collector 及其派生的每个 `cargo` 都命中这组 flags；同一处也会把
`RUST_OPT_RUSTFLAGS` 带进容器，因此测试进程既能读到生效的 `RUSTFLAGS`，
也能读到用例选定的优化选项 `RUST_OPT_RUSTFLAGS`。两者同时写入
`${RESULTS_DIR}/benchmark-rustflags.env`。除此之外一切不变：`bench_local` 的
`Primary × Check,Debug,Opt × Full`、`bench_runtime_local` 的 5 轮、`--db`、
解析器与指标定义都与主 README 相同。

两个选项各自的作用：

- `-Ctarget-cpu=hip12`：让 hip12 调度模型（568）与 ORR+EOR 融合（586）被命中；
  不注入时基准代码按 `generic` 编译，这两项优化不会生效。
- `-Cllvm-args=-aarch64-expand-ordered-fadd=true`：打开 594 新增的后端选项
  `ExpandOrderedFAdd`（`cl::Hidden`，默认 `false`）。开启后
  `AArch64TTIImpl::shouldExpandReduction` 会对 **不允许重排** 的
  `llvm.vector.reduce.fadd` 返回 `true`，让 `ExpandReductions` 在指令选择前
  把有序向量浮点归约展开成标量加法链，而不是交给 SVE 的 `FADDA`；允许
  `reassoc` 的归约仍然走并行归约路径。该选项只存在于本用例编译的 LLVM 21.1.8
  （PR #594），官方基础版工具链会把它当成未知选项直接报错，因此两个选项
  固定成对出现。

这组选项是本变体的固定口径，已写入
`build_variant.json.parameters.benchmark_rustflags`、
`build_variant.json.parameters.build_rustflags` 与
`optimized-build-evidence.txt`。仅在 `PERF_VARIANT=optimized` 且
`EXPECTED_ARCH=aarch64` 时注入；x86_64 的上游原版回退见第 7 节。

在正式跑基准之前，`test` 阶段先做一次可执行性探针：用同一组 RUSTFLAGS
编译并**运行**一个最小程序，输出写入 `${RESULTS_DIR}/optimized-benchmark-probe.txt`。
探针同时覆盖两件事：Runner 的 CPU 不支持 hip12 指令时会 SIGILL；
构建出的 rustc 若没有 594 的选项（LLVM 没带上 594），LLVM 解析 `llvm-args`
时报未知参数。两种情况都会在数十分钟的编译基准之前立即失败。

## 5. 运行方法

独立入口（与 Framework 同一套阶段函数）：

```bash
SOFTWARE_VERSION=1.99.1 PERF_VARIANT=optimized \
  software/BaseLibsAndAcceleration/rust/rust_test.sh --version 1.99.1 --variant optimized
```

Blue 流水线（仅调优侧，不跑 base、不更新 baseline）：

```bash
# aarch64：LLVM 21.1.8 + hip12 调优工具链
gh workflow run performance-test-blue.yml --ref adapt-rust-1.99.1-optimized \
  -f software=rust -f version=1.99.1 -f architecture=aarch64 \
  -f variant=optimized -f update_baseline=false

# x86_64：官方原版工具链回退，provenance 标记 tuned_paths_effective=false
gh workflow run performance-test-blue.yml --ref adapt-rust-1.99.1-optimized \
  -f software=rust -f version=1.99.1 -f architecture=x86_64 \
  -f variant=optimized -f update_baseline=false
```

## 6. 结果目录与比较口径

- 调优结果落在版本目录的 `optimized/` 下：
  `results/1.99.1/optimized/<run-id>/`（独立入口同名规则）。
- artifact 名仍为 `blue-result-Toolchain-rust-1.99.1-aarch64`。
- 比较口径：**optimized 与 optimized 对比**（x86_64 optimized 与 aarch64
  optimized）。调优只适用于 AArch64：`x86_64` 上游原版回退会写入
  `optimization.tuned_paths_effective=false`，该侧数据只代表官方工具链的原版性能，
  不能解读为 hip12 调优收益；不生成同架构前后对照，也不更新基础版 baseline。
- 指标与方向沿用主 README 的 `benchmark_rust.json`（compile：`Check/Debug/Opt`
  的 wall time，越小越好；runtime：各基准的 `instructions`/`cycles`/`wall time`）。

## 7. x86_64（及其他非 aarch64）上的行为

`build_rust_optimized` 在 `initialize_runtime` 之后判断 `EXPECTED_ARCH`：不是
`aarch64` 时打印一条 `NOTICE`，不下载/编译 LLVM 21.1.8，直接调用基础版构建函数
`build_rust_base`，安装官方预编译 Rust 1.99.1 工具链并用同一份 rustc-perf 构建
collector，然后写入：

```json
{
  "variant": "optimized",
  "source": {"mode": "upstream-stock"},
  "optimization": {
    "kind": "none-on-this-architecture",
    "tuned_paths_effective": false,
    "reason": "the LLVM hip12 optimizations are AArch64-only; x86_64 installs the official prebuilt Rust toolchain without any hip12 code generation"
  },
  "parameters": {"variant": "optimized", "target_cpu": null, "benchmark_rustflags": null}
}
```

`scripts/stages/test.sh` 的 `rust_optimized_effective()` 只在
`PERF_VARIANT=optimized` 且 `EXPECTED_ARCH=aarch64` 时全局导出 `RUSTFLAGS` 并执行
hip12 可执行性探针；x86_64 回退不注入 `-Ctarget-cpu=hip12`，也不要求 runner 认识
hip12。测试命令、数据集、轮次、解析器与指标仍与基础版一致。
x86_64 侧标为 `optimized` 的结果只是官方工具链的原版性能，不代表 hip12 收益。

## 8. 预计耗时与限制

- 单次 aarch64 `build`：LLVM 21.1.8（仅 AArch64 后端、无测试/示例/文档）Release
  静态库 + rustc stage1/stage2 + cargo，按 Kunpeng Runner 核数不同约 **2.5–5 小时**；
  `case.yaml` 的超时是 480 分钟。
  x86_64 上游原版回退只安装官方预编译工具链并构建 collector，通常十余分钟。
- 磁盘：Rust 源码约 2.5 GB、LLVM 源码约 1.5 GB（解包后约 4 GB），两个 `build/`
  合计约 20–25 GB，另加 collector 与基准依赖。
- 已核实：LLVM 21.1.8 归档已在本机实拉并核对 SHA-256（242,982,948 字节），解包后
  `AArch64SchedHIP12.td`、`isOrrEorPair`、`TransformMovToMovprfx`、
  `ExpandOrderedFAdd`、`fuse-orr-eor` 五个落点齐全；引导编译器组件
  `rustc-1.98.0`/`cargo-1.98.0`（`dist/2026-08-20/`）已从 USTC 镜像实拉，SHA-256 与
  `src/stage0` 清单一致；rustc 1.99.1 的 `check_llvm_version` 确认接受 LLVM 21。
  容器内 Linux aarch64 的完整 LLVM + rustc 构建**尚未在本机执行**（本机无 Linux
  Docker/colima），其验证以 Blue 流水线的 build 阶段日志为准。
- 若 Runner CPU 实际不支持 hip12 指令集、或构建出的 rustc 不带 594 的选项，
  `test` 阶段的可执行性探针会立即失败并保留证据；此时不要把
  `RUST_OPT_RUSTFLAGS` 悄悄降级成 `generic` 或删掉 `-Cllvm-args`，需要在
  该变量上显式决策并记录。
