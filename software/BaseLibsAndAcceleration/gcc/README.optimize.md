# GCC 调优版（optimized）

本文件只描述 `optimized` 变体。调优版按被测版本分两条路径，测试口径与基础版完全一致：
SPEC CPU2017 1.0.5 的 `runcpu` 命令、数据集、副本数（384）、迭代次数（1 次）、
ASLR/`drop_caches` 准备、结果解析器和 `SPECrate2017_int_base` 指标定义都沿用主
[README.md](README.md)，差异只发生在“构建哪个 GCC、SPEC 用什么编译选项”。

| 版本 | `base` | `optimized` |
|---|---|---|
| `14.4.0` | 上游官方源码包 | 上游同一源码包 + Kunpeng 920 目标默认值（仅 aarch64） |
| `12.5.0` | 上游官方源码包 | 上游同一源码包 + Kunpeng 920 目标默认值（仅 aarch64） |
| `12.3.1` | 不支持（上游没有 12.3.1 发布包，`base` 在取源码阶段以 20 失败） | openEuler 社区 GCC 12.3.1，**configure 不加任何目标默认值**；SPEC 用 `-mcpu=hip12` 编译（aarch64），x86_64 走 configure 的基线参数 |

`12.3.1` 的语义是 openEuler 社区的版本号：社区 `openeuler/gcc` 的 `master` 分支
`gcc/BASE-VER` 为 `12.3.1`，其 `src-openeuler/gcc` 的 rpm spec 也是
`%global gcc_version 12.3.1`、`Source0: gcc-12.3.0.tar.xz`。上游 GNU 没有 12.3.1 发布包，
所以这个版本只有调优版（社区源码）：基础版只认上游发布包，对 12.3.1 会在
`prepare_gcc_source` 里以 20（unsupported GCC version）失败。

## 路径 A：openEuler 社区 GCC 12.3.1 + SPEC 编译期 `-mcpu=hip12`

### 源码来源

| 项目 | 值 |
|---|---|
| 仓库 | `https://gitcode.com/openeuler/gcc.git` |
| 分支 | `master` |
| 固定 commit | `3092a9751c69a50b092ade25f4ac861f25b01a6b` |
| `gcc/BASE-VER` | `12.3.1`（`DEV-PHASE` 为空，release 状态） |
| 离线输入 | 可选 `git bundle`：`/home/runner/software/gcc/openeuler-gcc-12.3.1.bundle`，存在时优先，仍校验 commit |
| 补丁 | 无单独补丁文件；调优差异就是社区源码本身（上游 12.3.0 + openEuler 补丁） |
| 适用架构 | `aarch64`（SPEC 加 `-mcpu=hip12`）、`x86_64`（configure 加 `x86-64-vN`） |

社区源码相对上游 12.3.0 的 AArch64 差异可以直接核对：`gcc/config/aarch64/aarch64-cores.def`
里除了上游就有的 `tsv110`（`0x48/0xd01`，鲲鹏 920），还有上游 12.3.0 没有的

```text
hip09   (0x48, 0xd02)   hip10a (0x48, 0xd03)   hip10c (0x48, 0xd45)
hip11   (0x48, 0xd22)   hip12  (0x48, 0xd06)
```

### 调优手段：把目标核心放进 SPEC 编译选项

调优**不再**通过 `configure --with-cpu=hip12` 把目标核心烘进编译器默认值，而是让
SPEC CPU2017 的配置文件直接给被测程序加目标参数：

```text
default=base:         # 渲染后的 ${SPEC_DIR}/config/spec-gcc-aarch64.cfg
   OPTIMIZE         = -O3 -mcpu=hip12
   EXTRA_COPTIMIZE  = -fno-strict-aliasing -fgnu89-inline -fcommon
```

原因与边界：

- `--with-cpu` 同时改“编译器自己的目标默认值”和“用它编译 benchmark 时的默认目标”，调优
  藏在编译器构建里；把 `-mcpu=hip12` 放在 `OPTIMIZE` 里，被测程序的编译参数直接可见、
  可核对，编译器本身保持通用目标，调优变量只剩一个。
- 仓库里的 `scripts/spec-gcc-aarch64.cfg` 保持上游原样（`OPTIMIZE = -O3`）。渲染时
  `scripts/stages/test.sh` 只在**同时满足** `variant=optimized`、`version=12.3.1`、
  `architecture=aarch64` 时，把该行替换成 `OPTIMIZE = -O3 -mcpu=hip12`，并校验替换结果
  恰好命中一次；其他组合（含全部 `base`）渲染出的仍是 `OPTIMIZE = -O3`，基础版口径不变。
- `-mcpu=hip12` 同时决定 ISA 基线与调度模型，且 `hip12` 只有社区源码认识。因此
  aarch64 的构建机会校验 `/proc/cpuinfo` 的 `CPU part` 必须是 `0xd06`（鲲鹏 950）；
  其他 part 直接返回 **30**，避免把只能在 hip12 上运行的二进制放到别的机器上跑。
- 编译器本身按通用目标构建（`configure` 只有 4 条固定选项，没有 `--with-cpu`/`--with-arch`/
  `--with-tune`）。调优收益只来自被测程序的 `-mcpu=hip12`，不混入“编译器自己也被调优”的变量。
- x86_64 保持原路径：`configure --with-arch=x86-64-vN --with-tune=<解析值>`，SPEC 渲染结果
  仍是 `-O3`，`build_variant.json` 的 `spec_cfg_flags` 为空。

### 构建（实际命令）

```bash
# 1. 基础依赖（与基础版同一份 install_dependencies）
dnf install -y gcc gcc-c++ gcc-gfortran make tar xz coreutils curl python3 grep \
  gawk findutils gmp-devel mpfr-devel libmpc-devel bison flex perl util-linux libnsl numactl

# 2. git 检出构建需要的额外依赖（仅在缺失时安装）
dnf install -y git flex bison gperf texinfo gettext autoconf automake libtool m4

# 3. 按固定 commit 取源码（离线 bundle 存在时改为 git clone --branch master <bundle>）
git init "${PERF_WORK_DIR}/gcc-src"
git -C "${PERF_WORK_DIR}/gcc-src" remote add origin https://gitcode.com/openeuler/gcc.git
git -C "${PERF_WORK_DIR}/gcc-src" fetch --depth 1 origin 3092a9751c69a50b092ade25f4ac861f25b01a6b
git -C "${PERF_WORK_DIR}/gcc-src" checkout FETCH_HEAD
test "$(git -C "${PERF_WORK_DIR}/gcc-src" rev-parse HEAD)" = 3092a9751c69a50b092ade25f4ac861f25b01a6b
test "$(cat "${PERF_WORK_DIR}/gcc-src/gcc/BASE-VER")" = 12.3.1

# 4. 配置：aarch64 只有 4 条固定选项，不加任何目标默认值
mkdir -p "${PERF_WORK_DIR}/gcc-build"
cd "${PERF_WORK_DIR}/gcc-build"
"${PERF_WORK_DIR}/gcc-src/configure" \
  --prefix="${PERF_WORK_DIR}/gcc-install" \
  --enable-languages=c,c++,fortran \
  --disable-bootstrap \
  --disable-multilib \
  --disable-nls
# x86_64 另加：--with-arch=x86-64-v4|v3|v2|x86-64 --with-tune=<宿主 gcc -mtune=native 解析值>

# 5. 编译与安装
make -j"$(nproc)"
make install

# 6. 实际版本校验
"${PERF_WORK_DIR}/gcc-install/bin/gcc" --version | head -n 1   # gcc (GCC) 12.3.1
```

如果固定 commit 不能直接 `fetch`（服务端不允许按 sha 取），脚本回退到
`fetch --depth 1 origin refs/heads/master`，检出后仍要求 `HEAD` 等于上表 commit，不等即返回
**30**。社区源码的 GMP/MPFR/MPC 用系统开发包，不需要 `contrib/download_prerequisites`。

### 生效检查

aarch64 上必须同时满足下面三条，任何一条不通过构建以 **40** 失败：

```bash
# (1) 编译器没有被烘进任何目标默认值：Configured-with 行里不能出现 --with-cpu
"${PERF_WORK_DIR}/gcc-install/bin/gcc" -v 2>&1 | grep 'Configured with:'

# (2) 编译器接受 SPEC 配置将要传的精确参数（hip12 只有社区源码认识，编译通过即证明
#     openEuler AArch64 补丁真的进了二进制）
printf 'int main(void) { return 0; }\n' > probe.c
"${PERF_WORK_DIR}/gcc-install/bin/gcc" -O2 -mcpu=hip12 -c probe.c -o probe.o

# (3) SPEC 渲染结果确实带上了参数（渲染后由 test.sh 校验，并原样保存在结果目录）
grep '^   OPTIMIZE' "${SPEC_DIR}/config/spec-gcc-aarch64.cfg"   # -O3 -mcpu=hip12
```

`gcc -Q --help=target` 的输出也会写进探针文件，仅作记录：通用构建下
`-march/-mcpu/-mtune` 默认值本来就应为空，不再拿它当调优证据。
`${RESULTS_DIR}/optimized-community-probe.txt` 汇总 (1)(2) 与 `--help=target` 的实际输出；
`${RESULTS_DIR}/spec-gcc-aarch64.cfg` 是实际参与 `runcpu` 的渲染结果。

`build_variant.json` 记录机器身份与调优参数（`spec_cfg_flags` 是实际生效的那一项）：

```json
{
  "variant": "optimized",
  "parameters": {"variant": "optimized"},
  "software_version": "12.3.1",
  "architecture": "aarch64",
  "run_id": "<运行ID>",
  "cpu": "implementer=0x48 part=0xd06 core=hip12",
  "compiler": {
    "description": "openEuler community gcc 12.3.1 (upstream 12.3.0 plus openEuler patches) from a pinned commit; the aarch64 SPEC run compiles every benchmark with -mcpu=hip12",
    "version_string": "gcc (GCC) 12.3.1",
    "install_dir": "<PERF_WORK_DIR>/gcc-install",
    "configure_options": ["--enable-languages=c,c++,fortran", "--disable-bootstrap", "--disable-multilib", "--disable-nls"],
    "source": {
      "repository": "https://gitcode.com/openeuler/gcc.git",
      "ref": "master",
      "commit": "3092a9751c69a50b092ade25f4ac861f25b01a6b",
      "tree": "<树哈希>",
      "base_ver": "12.3.1"
    }
  },
  "optimization": {
    "kind": "community-source",
    "configure_flags": [],
    "spec_cfg_flags": ["-mcpu=hip12"],
    "tuned_marker": "hip12",
    "verification": {
      "probe_file": "optimized-community-probe.txt",
      "result": "configured without target defaults; -march=unset -mcpu=unset -mtune=unset; SPEC CPU2017 compiles with -mcpu=hip12"
    }
  }
}
```

x86_64 上 `cpu` 形如 `model=Intel(R) Xeon(R) ... baseline=x86-64-v3 host_gcc=12.3.1`，
`configure_flags` 为 `["--with-arch=x86-64-v3", "--with-tune=<解析值>"]`，
`spec_cfg_flags` 为 `[]`，`tuned_marker` 为 `x86-64-v3/<tune>`，且不做 `-mcpu=hip12` 探针。

### 实测记录

| 运行 | 参数 | `SPECrate2017_int_base`（aarch64） |
|---|---|---|
| `47069699395`（2026-12-03） | 社区 12.3.1，**未加目标参数** | 1100 |
| `47204952950`（2026-12-04） | 社区 12.3.1，`--with-cpu=hip12` 进 configure（探针显示编译器默认 `-mcpu=hip12`，benchmark 也因此按 hip12 编译） | 1090 |
| `47440014683`（2026-12-05） | 社区 12.3.1，configure 不加目标默认值，SPEC `OPTIMIZE = -O3 -mcpu=hip12` | **1340** |
| 同机 `base` 12.5.0（2026-11-13） | 上游 12.5.0 | 1090 |
| 同机 `base` 14.4.0（2026-11-13 / 10-12） | 上游 14.4.0 | 1100 / 1060 |

`47440014683` 的构建日志确认了这条链路：`detected aarch64 CPU implementer=0x48 part=0xd06
core=hip12`、`configuring GCC 12.3.1 without target defaults`、`verified the community compiler
accepts -mcpu=hip12`；artifact 里 `build_variant.json` 为 `configure_flags=[]`、
`spec_cfg_flags=["-mcpu=hip12"]`，渲染后的 `spec-gcc-aarch64.cfg` 是
`OPTIMIZE = -O3 -mcpu=hip12`，`status.json` 为 `passed`。

与 `47204952950`（1090）相比整体高约 23%，但逐项看主要由 `505.mcf_r`（773 → 2182）拉高，
其余 9 项在 +3%～+19%。两次调优运行在探针上都显示 benchmark 会按 hip12 编译，因此这个差距
不能直接归因于“参数从 configure 改到 cfg”：旧 run 的 mcf 更像受到了内存带宽/干扰影响。
要得到可归因的差值，应在同一个空闲窗口里背靠背跑一次 base 与 optimized 复测。

## 路径 B：上游源码 + Kunpeng 920 目标默认值（14.4.0 / 12.5.0，仅 aarch64）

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
`--with-arch=armv8.2-a` 只把基线抬到 ARMv8.2-A，不带 crypto/fp16/LSE 等可选扩展。这条路径
不改 SPEC 配置（`spec_cfg_flags` 为空），`Configured with:` 行必须包含这两条，否则返回 **40**。

**实测结论（Blue run `47010120262`）**：Kunpeng 950 7592C 上 `SPECrate2017_int_base = 1090`，
同机 base 为 1100/1060，落在波动带内，**没有可测收益**——因为 `tsv110` 对应 Kunpeng 920，
这条路径也不认 950 的核心名，所以 12.3.1 的 SPEC `-mcpu=hip12` 路径才是对 950 有意义的方向。

## 运行

Framework（结果落在版本目录下的 `optimized/`，且不更新基础版 baseline）：

```bash
# 社区 12.3.1 aarch64：要求 Runner 是 CPU part 0xd06（Kunpeng 950）
gh workflow run performance-test-blue.yml --ref <分支> \
  -f software=gcc -f version=12.3.1 -f architecture=aarch64 \
  -f variant=optimized -f update_baseline=false

# 社区 12.3.1 x86_64（configure 基线参数，SPEC 不加 -mcpu）
gh workflow run performance-test-blue.yml --ref <分支> \
  -f software=gcc -f version=12.3.1 -f architecture=x86_64 \
  -f variant=optimized -f update_baseline=false

# 上游源码 + 目标默认值（仅 aarch64）
gh workflow run performance-test-blue.yml --ref <分支> \
  -f software=gcc -f version=14.4.0 -f architecture=aarch64 \
  -f variant=optimized -f update_baseline=false
```

独立运行：不传 `--results-dir` 时 `common.sh` 在 `optimized` 变体下默认使用
`software/BaseLibsAndAcceleration/gcc/results/<版本>/optimized/<运行ID>/`：

```bash
bash software/BaseLibsAndAcceleration/gcc/gcc_test.sh --version 12.3.1 --variant optimized
```

构建之后的 `start` / `test` / `stop` 与基础版完全相同：挂载并安装 SPEC CPU2017 1.0.5、
把 `gcc_dir` 指向本次的 `gcc-install`、渲染 `spec-gcc-aarch64.cfg`（调优版额外得到
`OPTIMIZE = -O3 -mcpu=hip12`）、执行
`runcpu --config=spec-gcc-aarch64.cfg intrate -n 1 -C 384`（x86_64 用 `spec-gcc-x86.cfg`）、
复制结果并解析套件总分。

## 失败语义

`scripts/builders/optimized.sh` 与 `scripts/stages/test.sh` 的实际返回码：

- 架构既不是 `aarch64` 也不是 `x86_64`：**30**。
- 社区路径：固定 commit 取不到或 `HEAD` 不等于该 commit、`BASE-VER` 不是 12.3.1、缺少顶层
  `configure`、`git`/`flex`/`bison`/`gperf`/`makeinfo` 装不上：**30**。
- aarch64 的 `CPU part` 不是 `0xd06`（含 `0xd01` 鲲鹏 920 等）：**30**，打印实际 part，
  因为 SPEC 会按 `-mcpu=hip12` 编译，不静默回退。
- 版本既不是 12.3.1 也不在 14.4.0/12.5.0：**30**，并打印支持范围。
- `14.4.0`/`12.5.0` 在 x86_64 上选 `optimized`：**30**（这两条路径仅 aarch64）。
- 源码包 SHA-256 不匹配、解压树不符合预期、依赖安装失败：**30**。
- `configure`、`make`、`make install` 失败，或 `bin/gcc`/`bin/g++`/`bin/gfortran` 缺失、
  实际版本不等于请求版本、aarch64 的 Configured-with 行出现 `--with-cpu`、
  `-mcpu=hip12` 探针编译失败：**40**。
- 构建目录（`gcc-src/`、`gcc-build/`、`gcc-install/`）不干净：**20**。
- `test` 阶段渲染后的 `OPTIMIZE` 行没有带上预期参数（或 base/其他组合多带了参数）：**50**。

任一步失败都不会写成功的 `${RESULTS_DIR}/build_variant.json`，也不会回退到基础版构建。

## 结果与比较口径

- 指标仍是 `benchmark_gcc.json` 里的 `SPECrate2017_int_base` 套件总分，单位与方向与主
  [README.md](README.md) 相同；`variant` 为 `optimized`。
- `12.3.1` 在 aarch64 与 x86_64 都有结果，因此可以做**同变体跨架构对比**
  （`x86_64 optimized` 对 `aarch64 optimized`）。
- `12.3.1` 没有对应 `base`，不能做同架构 `base → optimized` 前后对照；`14.4.0`/`12.5.0`
  的调优版同样不生成前后对照（变体不同，混比会掩盖差异来源）。
- `-n 1` 的分数通常标为 `Est. SPECrate2017_int_base`，是估算值，不是可提交的 SPEC 正式成绩。

## 与基础版的差异 / 不变项

| 项目 | `base` | `optimized` |
|---|---|---|
| 构建源码 | 上游官方发布包 | 12.3.1：社区源码（固定 commit）；14.4.0/12.5.0：同一发布包 |
| `configure` 额外参数 | 无 | 12.3.1 aarch64：无（调优在 SPEC 配置里）；12.3.1 x86_64：`--with-arch=x86-64-vN --with-tune=<解析值>`；14.4.0/12.5.0：`--with-arch=armv8.2-a --with-tune=tsv110` |
| SPEC 编译选项 | `OPTIMIZE = -O3` | 12.3.1 aarch64：`OPTIMIZE = -O3 -mcpu=hip12`；其余与 base 相同 |
| 适用架构 | `x86_64`、`aarch64` | 12.3.1：两者（aarch64 需 part 0xd06）；14.4.0/12.5.0：仅 aarch64 |
| 生效检查 | 版本校验 | 版本校验 + Configured-with 行无 `--with-cpu` + `-mcpu=hip12` 探针 + 渲染后的 `OPTIMIZE` 行 |
| `build_variant.json` | `dispatch.sh` 的默认文档 | 完整 provenance（含 `cpu`、`configure_flags`、`spec_cfg_flags`、探针结果） |

不变项：SPEC CPU2017 1.0.5 ISO 与安装方式、数据集、`intrate` 命令、副本数 384、迭代 1 次、
ASLR/`drop_caches` 准备、结果解析器与指标定义。GCC 自身的构建参数（`-O2` 等）沿用 GCC
默认，没有为“编译得更快”做额外调优。

## 已知限制

- **`-mcpu=hip12` 与机器绑定**：SPEC 与编译器在同一次 run 的同一台 Runner 上编译并运行，
  构建阶段会校验 `CPU part == 0xd06`，不会把 hip12 二进制带到别的机型上；换机型需要改
  `GCC_AARCH64_TUNED_CORE`/`GCC_AARCH64_TUNED_PART` 并同步 README 与测试。
- 共享的 `scripts/spec-gcc-aarch64.cfg` 保持上游原样，`-mcpu=hip12` 只在渲染阶段按
  `variant=optimized` + `12.3.1` + `aarch64` 注入；`base` 与 14.4.0/12.5.0 的渲染结果仍是
  `OPTIMIZE = -O3`，不能用同一份 cfg 直接手跑调优版，必须走 Framework/独立入口。
- `12.3.1` 只有 `optimized`，`base` 对该版本以 20 失败（base 不参与任何 12.3.1 的调优逻辑）；
  需要基础版对照请用 `14.4.0` 或 `12.5.0`。
- x86_64 的 `--with-arch` 由 flags 推导（v4/v3/v2/base），`--with-tune` 依赖宿主 gcc 的
  native 解析，解析不到时记为 `generic`；两者都会写进 `build_variant.json`。
- 社区路径依赖 Runner 能访问 `gitcode.com`（或预置 `openeuler-gcc-12.3.1.bundle`）。
- 调优版沿用 SPEC 配置里的 `<版本>-base` label（只决定 SPEC 临时输出目录名，与变体无关）。

## 参考

- 基础版文档：[README.md](README.md)
- 社区源码：[https://gitcode.com/openeuler/gcc](https://gitcode.com/openeuler/gcc)（`master`，`BASE-VER` 12.3.1）
- 上游发布目录（路径 B 的源码与 SHA-256 来源）：[https://gcc.gnu.org/pub/gcc/releases/](https://gcc.gnu.org/pub/gcc/releases/)
- 调优实现：`scripts/builders/optimized.sh`；SPEC 渲染与注入：`scripts/stages/test.sh`；
  分派：`scripts/builders/dispatch.sh`；公共路径与默认结果目录：`scripts/common.sh`
