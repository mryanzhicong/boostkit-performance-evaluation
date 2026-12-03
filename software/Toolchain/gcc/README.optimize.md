# GCC 调优版（optimized）

本文件只描述 `optimized` 变体。调优版按被测版本分两条路径，二者都**只在 `aarch64` 上可用**，
测试口径与基础版完全一致：SPEC CPU2017 1.0.5 的 `runcpu` 命令、数据集、副本数（384）、
迭代次数（1 次）、ASLR/`drop_caches` 准备、结果解析器和 `SPECrate2017_int_base` 指标定义
都沿用主 [README.md](README.md)，差异只发生在“构建哪个 GCC”。

| 版本 | `base` | `optimized` |
|---|---|---|
| `14.4.0` | 上游官方源码包 | 上游同一源码包 + Kunpeng 920 目标默认值 |
| `12.5.0` | 上游官方源码包 | 上游同一源码包 + Kunpeng 920 目标默认值 |
| `12.3.1` | 不支持（上游没有 12.3.1 发布包，返回 30） | openEuler 社区 GCC 12.3.1（上游 12.3.0 + 社区补丁） |

`12.3.1` 的语义是 openEuler 社区的版本号：社区 `openeuler/gcc` 的 `master` 分支
`gcc/BASE-VER` 为 `12.3.1`，其 `src-openeuler/gcc` 的 rpm spec 也是
`%global gcc_version 12.3.1`、`Source0: gcc-12.3.0.tar.xz`。上游 GNU 没有 12.3.1 发布包，
所以这个版本只有调优版（社区源码），基础版对它明确返回 30。

## 路径 A：openEuler 社区 GCC 12.3.1

### 调优输入与来源

| 项目 | 值 |
|---|---|
| 仓库 | `https://gitcode.com/openeuler/gcc.git` |
| 分支 | `master` |
| 固定 commit | `3092a9751c69a50b092ade25f4ac861f25b01a6b` |
| `gcc/BASE-VER` | `12.3.1`（`DEV-PHASE` 为空，属 release 状态） |
| 离线输入 | 可选 `git bundle`：`/home/runner/software/gcc/openeuler-gcc-12.3.1.bundle`，存在时优先使用，仍校验 commit |
| 补丁 | 无单独补丁文件；调优差异就是社区源码本身（上游 12.3.0 + openEuler 补丁） |
| 适用架构 | 仅 `aarch64` |

社区源码相对上游 12.3.0 的 AArch64 差异可以直接核对：`gcc/config/aarch64/aarch64-cores.def`
里除了上游就有的 `tsv110`（`0x48/0xd01`，鲲鹏 920），还有上游 12.3.0 没有的

```text
hip09   (0x48, 0xd02)   hip10a (0x48, 0xd03)   hip10c (0x48, 0xd45)
hip11   (0x48, 0xd22)   hip12  (0x48, 0xd06)
```

### 构建（实际命令）

```bash
# 1. 基础依赖（与基础版同一份 install_dependencies）
dnf install -y gcc gcc-c++ gcc-gfortran make tar xz coreutils curl python3 grep \
  gawk findutils gmp-devel mpfr-devel libmpc-devel bison flex perl util-linux libnsl numactl

# 2. 从 git 检出构建需要的额外依赖（仅在缺失时安装）
dnf install -y git flex bison gperf texinfo gettext autoconf automake libtool m4

# 3. 按固定 commit 取源码（离线 bundle 存在时改为 git clone --branch master <bundle>）
git init "${PERF_WORK_DIR}/gcc-src"
git -C "${PERF_WORK_DIR}/gcc-src" remote add origin https://gitcode.com/openeuler/gcc.git
git -C "${PERF_WORK_DIR}/gcc-src" fetch --depth 1 origin 3092a9751c69a50b092ade25f4ac861f25b01a6b
git -C "${PERF_WORK_DIR}/gcc-src" checkout FETCH_HEAD
test "$(git -C "${PERF_WORK_DIR}/gcc-src" rev-parse HEAD)" = 3092a9751c69a50b092ade25f4ac861f25b01a6b
test "$(cat "${PERF_WORK_DIR}/gcc-src/gcc/BASE-VER")" = 12.3.1

# 4. 配置与基础版同选项（不加目标参数：调优来自源码本身）
mkdir -p "${PERF_WORK_DIR}/gcc-build"
cd "${PERF_WORK_DIR}/gcc-build"
"${PERF_WORK_DIR}/gcc-src/configure" \
  --prefix="${PERF_WORK_DIR}/gcc-install" \
  --enable-languages=c,c++,fortran \
  --disable-bootstrap \
  --disable-multilib \
  --disable-nls

# 5. 编译与安装
make -j"$(nproc)"
make install

# 6. 实际版本校验
"${PERF_WORK_DIR}/gcc-install/bin/gcc" --version | head -n 1   # gcc (GCC) 12.3.1
```

如果固定 commit 不能直接 `fetch`（服务端不允许按 sha 取），脚本回退到
`fetch --depth 1 origin refs/heads/master`，但检出后仍要求 `HEAD` 等于上表 commit，不等即返回
**30**，不会把移动后的分支当成固定输入。社区源码的 GMP/MPFR/MPC 使用系统开发包（与基础版
同一组 `gmp-devel`/`mpfr-devel`/`libmpc-devel`），不需要 `contrib/download_prerequisites`。

### 生效检查

社区补丁是否真的进了二进制，用“只有社区 GCC 才认识的核心名”验证：上游 12.3.0 不认识
`-mtune=hip12`，社区 master 认识。安装完成后脚本执行

```bash
"${PERF_WORK_DIR}/gcc-install/bin/gcc" -O2 -mtune=hip12 -c community-probe.c -o community-probe.o
"${PERF_WORK_DIR}/gcc-install/bin/gcc" -Q --help=target
```

第一条必须成功，否则返回 **40**；两条的输出写入
`${RESULTS_DIR}/optimized-community-probe.txt`。GCC 12.3 的 `-Q --help=target` 在未显式
指定 `-march`/`-mtune` 时这两行是空的（默认走通用目标），脚本把空值记成 `unset`，不要把它
当成“没取到值”；真正的生效证据是上面的 `-mtune=hip12` 编译。

`build_variant.json` 记录社区来源：

```json
{
  "variant": "optimized",
  "parameters": {"variant": "optimized"},
  "software_version": "12.3.1",
  "architecture": "aarch64",
  "run_id": "<运行ID>",
  "compiler": {
    "description": "openEuler community gcc 12.3.1 (upstream 12.3.0 plus openEuler AArch64 patches) from a pinned commit",
    "version_string": "gcc (GCC) 12.3.1",
    "install_dir": "<PERF_WORK_DIR>/gcc-install",
    "configure_options": ["--enable-languages=c,c++,fortran", "--disable-bootstrap", "--disable-multilib", "--disable-nls"],
    "source": {
      "repository": "https://gitcode.com/openeuler/gcc.git",
      "ref": "master",
      "commit": "3092a9751c69a50b092ade25f4ac861f25b01a6b",
      "tree": "<树哈希>",
      "base_ver": "12.3.1",
      "marker_tune": "hip12"
    }
  },
  "optimization": {
    "kind": "community-source",
    "configure_flags": [],
    "verification": {
      "probe_file": "optimized-community-probe.txt",
      "result": "-mtune=hip12 accepted; -march=unset; -mtune=unset"
    }
  }
}
```

### 实测结果（2026-12-03，Blue run `47069699395`）

构建与来源核对全部通过：`community source ready: commit 3092a975…, tree bc3fd107…,
BASE-VER 12.3.1`；`--version` 为 `gcc (GCC) 12.3.1`；`-mtune=hip12` 探针编译成功。

| 项目 | 值 |
|---|---|
| `SPECrate2017_int_base`（aarch64, optimized, 12.3.1） | **1100** |
| 同机 `base` 12.5.0（2026-11-13） | 1090 |
| 同机 `base` 14.4.0（2026-11-13 / 2026-10-12） | 1100 / 1060 |

结论是**没有可测收益**：1100 与同机 base 的最好值相同，而 base 自身跨次波动约 ±4%
（1060–1100）。社区 12.3.1 的代码基线（上游 12.3.0）比 14.4.0 老，本次又刻意不加目标调优
参数，所以“换社区源码”本身并不足以在这个负载上拉开差距。

### 结果口径

`12.3.1` 没有对应的 `base` 版本，因此这条路径**只能报绝对分**，不能与 `base` 做前后对照；
`benchmark_gcc.json` 的 `variant` 为 `optimized`、`runtime_context.gcc_version_string` 为
`gcc (GCC) 12.3.1`，是结果归属的直接证据。与 `14.4.0`、`12.5.0` 的历史分数也不构成受控对比
（编译器版本不同），只能作为趋势参考。

## 路径 B：上游源码 + Kunpeng 920 目标默认值（14.4.0 / 12.5.0）

测的仍是基础版同一份源码：`14.4.0` 用 `gcc-14.4.0.tar.xz`
（SHA-256 `752b6f567beac83159c77a7680b1316bdd784738bff9a9d070112c09da90f6d9`），`12.5.0`
用 `gcc-12.5.0.tar.xz`（SHA-256 `71cd373d0f04615e66c5b5b14d49c1a4c1a08efa7b30625cd240b11bab4062b3`），
离线包优先读 `/home/runner/software/gcc/`，缺失才从
`https://gcc.gnu.org/pub/gcc/releases/gcc-<版本>/` 下载。`configure` 比基础版多两条：

```bash
"${PERF_WORK_DIR}/gcc-src/configure" \
  --prefix="${PERF_WORK_DIR}/gcc-install" \
  --enable-languages=c,c++,fortran \
  --disable-bootstrap \
  --disable-multilib \
  --disable-nls \
  --with-arch=armv8.2-a \
  --with-tune=tsv110
make -j"$(nproc)"
make install
```

`tsv110` 是 GCC 自己登记的鲲鹏 920 核心
（`AARCH64_CORE("tsv110", tsv110, tsv110, V8_2A, (CRYPTO, F16), tsv110, 0x48, 0xd01, -1)`）；
`--with-arch=armv8.2-a` 只把基线抬到 ARMv8.2-A，不带 crypto/fp16/LSE 等可选扩展。

生效检查用私有编译器读回默认目标参数，写入 `${RESULTS_DIR}/optimized-target-probe.txt`：

```bash
"${PERF_WORK_DIR}/gcc-install/bin/gcc" -Q --help=target | grep -E '^  -m(arch|tune)='
```

必须同时读到 `-march= armv8.2-a` 与 `-mtune= tsv110`，否则返回 **40**。`build_variant.json`
记录 `optimization.kind = aarch64-target-defaults`、`target_arch`、`target_tune` 与探针结果。

**实测结论（2026-12-03，Blue run `47010120262`）**：在 `aarch64` Runner（Kunpeng 950 7592C，
384 核，openEuler 24.03 LTS-SP3）上跑出的 `SPECrate2017_int_base = 1090`，同机 `base`
历史为 `1100`（2026-11-13）与 `1060`（2026-10-12），差异落在基线的 ±4% 波动范围内，
**没有可测收益**。原因是该 Runner 是 Kunpeng 950，而 `tsv110` 对应 Kunpeng 920；需要按机型
调优时应改用路径 A 的社区编译器（它认识 `hip09/hip10a/hip10c/hip11/hip12`）。

## 运行

Framework（结果落在版本目录下的 `optimized/`，且不更新基础版 baseline）：

```bash
# 路径 A：社区 GCC 12.3.1
gh workflow run performance-test-blue.yml --ref <分支> \
  -f software=gcc -f version=12.3.1 -f architecture=aarch64 \
  -f variant=optimized -f update_baseline=false

# 路径 B：上游源码 + 目标默认值
gh workflow run performance-test-blue.yml --ref <分支> \
  -f software=gcc -f version=14.4.0 -f architecture=aarch64 \
  -f variant=optimized -f update_baseline=false
```

独立运行：不传 `--results-dir` 时 `common.sh` 在 `optimized` 变体下默认使用
`software/Toolchain/gcc/results/<版本>/optimized/<运行ID>/`：

```bash
bash software/Toolchain/gcc/gcc_test.sh --version 12.3.1 --variant optimized
bash software/Toolchain/gcc/gcc_test.sh --version 14.4.0 --variant optimized
```

构建之后的 `start` / `test` / `stop` 与基础版完全相同，只是把结果写进调优版自己的
`${RESULTS_DIR}`：挂载并安装 SPEC CPU2017 1.0.5、把 `gcc_dir` 指向本次的 `gcc-install`、
`runcpu --config=spec-gcc-aarch64.cfg intrate -n 1 -C 384`、复制结果并解析套件总分。

## 失败语义

`scripts/builders/optimized.sh` 的实际返回码：

- 非 `aarch64`：`gcc_optimized_require_aarch64` 返回 **30**，在装依赖、取源码之前失败，
  不创建 `gcc-src/`、`gcc-build/`、`gcc-install/`。
- 社区路径：固定 commit 取不到或 `HEAD` 不等于该 commit、`BASE-VER` 不是 12.3.1、缺少
  顶层 `configure`、`git`/`flex`/`bison`/`gperf`/`makeinfo` 装不上：返回 **30**。
- 版本既不是 12.3.1 也不在 14.4.0/12.5.0：返回 **30**，并打印支持范围。
- 源码包 SHA-256 不匹配、解压树不符合预期、依赖安装失败：`prepare_gcc_source` /
  `install_dependencies` 返回 **30**。
- `configure`、`make`、`make install` 失败，或 `bin/gcc`、`bin/g++`、`bin/gfortran` 缺失、
  实际版本不等于请求版本、生效探针失败：返回 **40**。
- 构建目录（`gcc-src/`、`gcc-build/`、`gcc-install/`）不干净：返回 **20**。

任一步失败都不会写成功的 `${RESULTS_DIR}/build_variant.json`，也不会回退到基础版构建。

## 结果与比较口径

- 指标仍是 `benchmark_gcc.json` 里的 `SPECrate2017_int_base` 套件总分，单位与方向与主
  [README.md](README.md) 相同；`variant` 字段为 `optimized`。
- 调优版只在 `aarch64` 上产出结果，不存在 `x86_64 optimized`；跨架构对比仍只做 `base`
  与 `base`，调优版不参与跨架构配对。
- 不生成同架构 `base → optimized` 的前后对照；`12.3.1` 更是没有对应 `base`，只能报绝对分。
- `-n 1` 的分数通常标为 `Est. SPECrate2017_int_base`，是估算值，不是可提交的 SPEC 正式成绩。

## 与基础版的差异 / 不变项

| 项目 | `base` | `optimized` |
|---|---|---|
| 构建源码 | 上游官方发布包 | 12.3.1：社区源码（固定 commit）；14.4.0/12.5.0：同一发布包 |
| `configure` 额外参数 | 无 | 12.3.1：无；14.4.0/12.5.0：`--with-arch=armv8.2-a --with-tune=tsv110` |
| 适用架构 | `x86_64`、`aarch64` | 仅 `aarch64` |
| 生效检查 | 版本校验 | 版本校验 + 目标参数/`-mtune=hip12` 探针 |
| `build_variant.json` | `dispatch.sh` 的默认文档 | 完整 provenance + 探针结果 |

不变项：SPEC CPU2017 1.0.5 ISO 与安装方式、数据集、`intrate` 命令、副本数 384、迭代 1 次、
ASLR/`drop_caches` 准备、结果解析器与指标定义。GCC 自身的构建参数（`-O2` 等）沿用 GCC
默认，没有为“编译得更快”做额外调优。

## 已知限制

- **只支持 `aarch64`**。`x86_64` 上选择 `optimized` 会在构建阶段以 **30** 明确失败。
- **`12.3.1` 只有 `optimized`**，`base` 对该版本返回 30；需要基础版对照请用 `14.4.0` 或 `12.5.0`。
- 社区路径依赖 Runner 能访问 `gitcode.com`（或预置 `openeuler-gcc-12.3.1.bundle`）；直连网络不可用时
  构建会以 30 失败，不会回退到别的源码。
- 调优版沿用 SPEC 配置里的 `<版本>-base` label（只决定 SPEC 临时输出目录名，与变体无关）；
  变体区分由 `${RESULTS_DIR}` 承担，不要靠 SPEC label 判断变体。
- `--with-tune=tsv110` 只改调度模型，不改变 ISA 要求；它针对鲲鹏 920，换机型不具代表性。
- 两个变体各自独立构建（不共享产物），跑一次调优版要付一次完整的 GCC 构建时间。

## 参考

- 基础版文档：[README.md](README.md)
- 社区源码：[https://gitcode.com/openeuler/gcc](https://gitcode.com/openeuler/gcc)（`master`，`BASE-VER` 12.3.1）
- 上游发布目录（路径 B 的源码与 SHA-256 来源）：[https://gcc.gnu.org/pub/gcc/releases/](https://gcc.gnu.org/pub/gcc/releases/)
- 调优实现：`scripts/builders/optimized.sh`；分派：`scripts/builders/dispatch.sh`；
  公共路径与默认结果目录：`scripts/common.sh`
