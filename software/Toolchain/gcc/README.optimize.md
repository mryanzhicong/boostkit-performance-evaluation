# GCC 14.4.0 调优版（optimized，Kunpeng 920 AArch64 目标默认值）

本文件只描述 `optimized` 变体。它测的仍是同一个 GCC 14.4.0：源码是与基础版同一张
`gcc-14.4.0.tar.xz`、SHA-256 与校验流程不变，`configure` 只比基础版多两条
`--with-arch=armv8.2-a --with-tune=tsv110`，让这个私有编译器把 SPEC CPU2017 用例默认
调度到鲲鹏 920（`tsv110`）而不是通用 AArch64 目标。除这一组默认目标参数外，SPEC 的
`runcpu` 命令、数据集、副本数（384）、迭代次数（1 次）、预热/系统准备、结果解析器和
`SPECrate2017_int_base` 指标定义都与基础版共用。

变体只在 `aarch64` 上可用：`--with-tune=tsv110` 是 AArch64 专有选项。基础版（`base`）的
依赖安装、源码获取、SPEC 安装、数据、测试命令、指标与产物见主
[README.md](README.md)。

## 调优输入与来源

| 项目 | 值 |
|---|---|
| 源码包 | `gcc-14.4.0.tar.xz`，与基础版同一个包 |
| 源码 SHA-256 | `752b6f567beac83159c77a7680b1316bdd784738bff9a9d070112c09da90f6d9` |
| 离线目录 | `/home/runner/software/gcc/`（优先读取）；缺失时从 `https://gcc.gnu.org/pub/gcc/releases/gcc-14.4.0/` 下载 |
| 变体标识 | `optimized`（`--variant optimized`） |
| 适用架构 | 仅 `aarch64` |
| 补丁 | 无。调优不引入第三方补丁，全部差异是 `configure` 的两条目标参数 |

调优没有外部补丁或替换依赖，因此不存在“补丁文件名 + SHA-256”这类输入；可核实的来源就是
上面这张表：源码包与其 SHA-256 常量定义在 `scripts/builders/base.sh` 的
`prepare_gcc_source` 中（按 `${SOFTWARE_VERSION}` 选择），下载 URL 由 `common.sh` 的
`GCC_SOURCE_BASE` 决定。`tsv110` 是 GCC 自己在 `gcc/config/aarch64/aarch64-cores.def`
里登记的鲲鹏 920 核心：

```text
AARCH64_CORE("tsv110", tsv110, tsv110, V8_2A, (CRYPTO, F16), tsv110, 0x48, 0xd01, -1)
```

`--with-arch=armv8.2-a` 只把基线抬到 ARMv8.2-A，不带 crypto/fp16/LSE 等可选扩展，生成的
二进制仍能在任意 ARMv8.2 及以上的 aarch64 服务器上运行。

## 构建（实际命令）

本用例的构建直接发生在 Runner shell 上，不经容器；`scripts/builders/dispatch.sh` 的
`build_gcc` 按 `PERF_VARIANT` 分派到 `scripts/builders/optimized.sh` 的
`build_gcc_optimized`，该文件 source `base.sh` 复用 `install_dependencies` 与
`prepare_gcc_source`，但不运行基础版构建，也不复用基础版产物。

```bash
# 1. 依赖：initialize_runtime 之后执行 install_dependencies；命令齐全且 gmp/mpfr/mpc
#    头文件与 libnsl.so.1 都在时直接跳过，否则用 dnf（非 root 时脚本用 sudo -n dnf）
dnf install -y gcc gcc-c++ gcc-gfortran make tar xz coreutils curl python3 grep \
  gawk findutils gmp-devel mpfr-devel libmpc-devel bison flex perl util-linux libnsl numactl

# 2. 源码获取与校验（离线包优先，解压前必须匹配 SHA-256）
cp /home/runner/software/gcc/gcc-14.4.0.tar.xz "${PERF_WORK_DIR}/gcc-14.4.0.tar.xz" \
  || curl -fsSL --retry 3 --connect-timeout 30 \
       -o "${PERF_WORK_DIR}/gcc-14.4.0.tar.xz" \
       https://gcc.gnu.org/pub/gcc/releases/gcc-14.4.0/gcc-14.4.0.tar.xz
sha256sum "${PERF_WORK_DIR}/gcc-14.4.0.tar.xz"
tar -xJf "${PERF_WORK_DIR}/gcc-14.4.0.tar.xz" -C "${PERF_WORK_DIR}"
# 解压出的 gcc-14.4.0/ 被移动为 gcc-src/

# 3. 配置（基础版 4 条 + 调优 2 条）
mkdir -p "${PERF_WORK_DIR}/gcc-build"
cd "${PERF_WORK_DIR}/gcc-build"
"${PERF_WORK_DIR}/gcc-src/configure" \
  --prefix="${PERF_WORK_DIR}/gcc-install" \
  --enable-languages=c,c++,fortran \
  --disable-bootstrap \
  --disable-multilib \
  --disable-nls \
  --with-arch=armv8.2-a \
  --with-tune=tsv110

# 4. 编译与安装（GCC 自身仍用默认构建参数）
make -j"$(nproc)"
make install

# 5. 实际版本校验
"${PERF_WORK_DIR}/gcc-install/bin/gcc" --version | head -n 1   # gcc (GCC) 14.4.0
```

失败语义（`scripts/builders/optimized.sh` 的实际返回码）：

- 非 `aarch64` 架构：`gcc_optimized_require_aarch64` 返回 **30**，在装依赖、取源码之前
  就失败，因此不会创建 `gcc-src/`、`gcc-build/`、`gcc-install/`（只会留下
  `initialize_runtime` 建好的空 `${RESULTS_DIR}` 与 `${PERF_WORK_DIR}`）。
- 源码包 SHA-256 不匹配、解压后源码树不符合预期、依赖安装失败：`prepare_gcc_source` /
  `install_dependencies` 返回 **30**。
- `configure`、`make`、`make install` 失败，或 `bin/gcc`、`bin/g++`、`bin/gfortran`
  缺失，或 `gcc --version` 的实际版本不是 14.4.0：返回 **40**。
- 构建目录（`gcc-src/`、`gcc-build/`、`gcc-install/`）不干净：返回 **20**。

任一步失败都不会写入成功的 `${RESULTS_DIR}/build_variant.json`（失败时 `dispatch.sh`
的兜底写入也不会执行，因为它用 `build_gcc_optimized || return $?` 直接返回），也不会
回退到基础版构建。

## 生效检查

编译成功不等于生效：一个只编译通过、但仍使用通用目标默认值的编译器会被当作失败。安装
完成后，脚本用本次任务的私有编译器读回它自己的默认目标参数，写入
`${RESULTS_DIR}/optimized-target-probe.txt`：

```bash
"${PERF_WORK_DIR}/gcc-install/bin/gcc" -Q --help=target | grep -E '^  -m(arch|tune)='
```

探针文件保存的是 `-Q --help=target` 的完整输出（脚本用重定向写入，不是上面这条管道）；
判定时脚本取出其中 `-march=` / `-mtune=` 行的最后一个字段逐项比对，必须同时等于
`armv8.2-a` 与 `tsv110`，任一不符即以 **40** 失败。
校验通过的编译器版本号仍是 `14.4.0`，与请求版本一致。

构建来源、目标参数与探针结果一并写入 `${RESULTS_DIR}/build_variant.json`，字段与
`gcc_optimized_write_build_variant` 一致：

```json
{
  "variant": "optimized",
  "parameters": {"variant": "optimized"},
  "software_version": "14.4.0",
  "architecture": "aarch64",
  "run_id": "<运行ID>",
  "compiler": {
    "description": "same official GCC release tarball and configure options as the base variant, plus the Kunpeng 920 AArch64 target defaults",
    "source_base": "https://gcc.gnu.org/pub/gcc/releases",
    "source_archive": "gcc-14.4.0.tar.xz",
    "source_sha256": "752b6f567beac83159c77a7680b1316bdd784738bff9a9d070112c09da90f6d9",
    "version_string": "gcc (GCC) 14.4.0",
    "install_dir": "<PERF_WORK_DIR>/gcc-install",
    "configure_options": ["--enable-languages=c,c++,fortran", "--disable-bootstrap", "--disable-multilib", "--disable-nls"]
  },
  "optimization": {
    "kind": "aarch64-target-defaults",
    "target_arch": "armv8.2-a",
    "target_tune": "tsv110",
    "configure_flags": ["--with-arch=armv8.2-a", "--with-tune=tsv110"],
    "verification": {
      "probe_file": "optimized-target-probe.txt",
      "default_march": "armv8.2-a",
      "default_mtune": "tsv110"
    }
  }
}
```

## 运行

Framework（结果落在版本目录下的 `optimized/`，且不更新基础版 baseline）：

```bash
gh workflow run performance-test-blue.yml \
  --ref <分支> \
  -f software=gcc -f version=14.4.0 -f architecture=aarch64 \
  -f variant=optimized -f update_baseline=false
```

独立运行：不传 `--results-dir` 时，`common.sh` 在 `optimized` 变体下默认使用
`software/Toolchain/gcc/results/14.4.0/optimized/<运行ID>/`；显式传 `--results-dir` 时
该目录按原样使用，需要自己去区分变体：

```bash
bash software/Toolchain/gcc/gcc_test.sh \
  --version 14.4.0 \
  --variant optimized \
  --results-dir /home/runner/boostkit-perf/gcc/results/14.4.0/optimized
```

构建之后各阶段与基础版完全相同，只是把结果写进调优版自己的 `${RESULTS_DIR}`：
挂载并安装 SPEC CPU2017 1.0.5、把 `gcc_dir` 指向本次的 `gcc-install`、`runcpu
--config=spec-gcc-aarch64.cfg intrate -n 1 -C 384`、复制结果并解析套件总分。不要把
`optimized` 的结果写进基础版结果目录，也不要与 `base` 结果混在同一目录比较。

## 结果与比较口径

- 指标仍是 `benchmark_gcc.json` 里的 `SPECrate2017_int_base` 套件总分，单位与方向与主
  [README.md](README.md) 相同；`benchmark_gcc.json` 的 `variant` 字段会写成
  `optimized`，可作为变体归属的直接证据。
- 调优版只在 `aarch64` 上产出结果，因此不存在 `x86_64 optimized` 结果；跨架构对比仍只做
  `base` 与 `base`（`x86_64` 对 `aarch64`），调优版不参与跨架构配对。
- 不生成同架构 `base → optimized` 的前后对照：两者架构相同、但变体不同，混比会掩盖
  差异来源。
- `-n 1` 的分数通常标为 `Est. SPECrate2017_int_base`，是估算值，不是可提交的 SPEC
  正式成绩。

## 与基础版的差异 / 不变项

差异只在构建与激活：

| 项目 | `base` | `optimized` |
|---|---|---|
| `configure` 额外参数 | 无 | `--with-arch=armv8.2-a --with-tune=tsv110` |
| 编译器默认目标 | `-march=armv8-a -mtune=generic` | `-march=armv8.2-a -mtune=tsv110` |
| 适用架构 | `x86_64`、`aarch64` | 仅 `aarch64` |
| 生效检查 | 版本校验 | 版本校验 + `-Q --help=target` 探针 |
| `build_variant.json` | `dispatch.sh` 的默认文档 | 完整 provenance + 探针结果 |

不变项：源码包与 SHA-256、依赖集合、SPEC CPU2017 1.0.5 ISO 与安装方式、数据集、
`intrate` 命令、副本数 384、迭代 1 次、ASLR/`drop_caches` 准备、结果解析器与指标定义。
GCC 自身的构建参数（`-O2` 等）沿用 GCC 默认，没有为“编译得更快”做额外调优。

## 已知限制

- **只支持 `aarch64`**。在 `x86_64` 上选择 `optimized` 会在构建阶段以 **30** 明确失败，
  不回退基础版，也不写 `build_variant.json`。
- 调优版沿用 SPEC 配置里的 `<版本>-base` label（`scripts/stages/test.sh` 会校验并改写该
  label，它只决定 SPEC 临时输出目录名，与变体无关）；变体区分由 `${RESULTS_DIR}` 承担，
  不要靠 SPEC label 判断变体。
- `--with-tune=tsv110` 只改调度模型，不改变 ISA 要求；但它针对鲲鹏 920 调优，在其它
  `aarch64` 平台上跑分不具代表性。
- 调优差异只有这一组默认目标参数，因此调优收益只可能来自“SPEC 用例被按鲲鹏 920 调度”
  这一项，不涉及测试口径变化。
- 两个变体各自独立构建（不共享产物），跑一次调优版要付一次完整的 GCC 构建时间，与基础版
  相当；`-j"$(nproc)"` 的核数直接决定这段耗时。

## 参考

- 基础版文档：[README.md](README.md)
- GCC 官方发布目录（源码包与 SHA-256 的来源）：[https://gcc.gnu.org/pub/gcc/releases/](https://gcc.gnu.org/pub/gcc/releases/)
- 调优实现：`scripts/builders/optimized.sh`；分派：`scripts/builders/dispatch.sh`；
  公共路径与默认结果目录：`scripts/common.sh`
