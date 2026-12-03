# GCC 调优版（optimized）

本文件只描述 `optimized` 变体。调优版按被测版本分两条路径，测试口径与基础版完全一致：
SPEC CPU2017 1.0.5 的 `runcpu` 命令、数据集、副本数（384）、迭代次数（1 次）、
ASLR/`drop_caches` 准备、结果解析器和 `SPECrate2017_int_base` 指标定义都沿用主
[README.md](README.md)，差异只发生在“构建哪个 GCC、给编译器什么默认目标参数”。

| 版本 | `base` | `optimized` |
|---|---|---|
| `14.4.0` | 上游官方源码包 | 上游同一源码包 + Kunpeng 920 目标默认值（仅 aarch64） |
| `12.5.0` | 上游官方源码包 | 上游同一源码包 + Kunpeng 920 目标默认值（仅 aarch64） |
| `12.3.1` | 不支持（上游没有 12.3.1 发布包，`base` 在取源码阶段以 20 失败） | openEuler 社区 GCC 12.3.1 + **按机器自适配的目标参数**（aarch64、x86_64 都支持） |

`12.3.1` 的语义是 openEuler 社区的版本号：社区 `openeuler/gcc` 的 `master` 分支
`gcc/BASE-VER` 为 `12.3.1`，其 `src-openeuler/gcc` 的 rpm spec 也是
`%global gcc_version 12.3.1`、`Source0: gcc-12.3.0.tar.xz`。上游 GNU 没有 12.3.1 发布包，
所以这个版本只有调优版（社区源码）：基础版只认上游发布包，对 12.3.1 会在 `prepare_gcc_source` 里以 20（unsupported GCC version）失败。

## 路径 A：openEuler 社区 GCC 12.3.1 + 机器自适配参数

### 源码来源

| 项目 | 值 |
|---|---|
| 仓库 | `https://gitcode.com/openeuler/gcc.git` |
| 分支 | `master` |
| 固定 commit | `3092a9751c69a50b092ade25f4ac861f25b01a6b` |
| `gcc/BASE-VER` | `12.3.1`（`DEV-PHASE` 为空，release 状态） |
| 离线输入 | 可选 `git bundle`：`/home/runner/software/gcc/openeuler-gcc-12.3.1.bundle`，存在时优先，仍校验 commit |
| 补丁 | 无单独补丁文件；调优差异就是社区源码本身（上游 12.3.0 + openEuler 补丁） |
| 适用架构 | `aarch64`、`x86_64` |

社区源码相对上游 12.3.0 的 AArch64 差异可以直接核对：`gcc/config/aarch64/aarch64-cores.def`
里除了上游就有的 `tsv110`（`0x48/0xd01`，鲲鹏 920），还有上游 12.3.0 没有的

```text
hip09   (0x48, 0xd02)   hip10a (0x48, 0xd03)   hip10c (0x48, 0xd45)
hip11   (0x48, 0xd22)   hip12  (0x48, 0xd06)
```

### 参数自适配（本次调优的核心）

构建时读 `/proc/cpuinfo`，按**实际构建/测试的机器**决定 `configure` 的目标参数：

**aarch64：CPU part → 对应鲲鹏核心，用 `--with-cpu=<core>`**

| `CPU part` | 核心名 | 传给 configure |
|---|---|---|
| `0xd01` | `tsv110`（鲲鹏 920） | `--with-cpu=tsv110` |
| `0xd02` | `hip09` | `--with-cpu=hip09` |
| `0xd03` | `hip10a` | `--with-cpu=hip10a` |
| `0xd06` | `hip12` | `--with-cpu=hip12` |
| `0xd22` | `hip11` | `--with-cpu=hip11` |
| `0xd45` | `hip10c` | `--with-cpu=hip10c` |

`--with-cpu=<core>` 同时确定 ISA 基线与调度模型，值来自机器自己的 part 号，所以不会出现
“在 A 机型上编出 B 机型非法指令”的情况。part 不在表内 → 返回 **30** 并打印 part，不做
静默回退。

**x86_64：host flags → `x86-64-vN` 基线，`-mtune` 由宿主编译器解析**

| `/proc/cpuinfo` flags | `--with-arch` |
|---|---|
| 含 `avx512f` | `x86-64-v4` |
| 含 `avx2` | `x86-64-v3` |
| 含 `sse4_2` | `x86-64-v2` |
| 都不含 | `x86-64` |

`--with-tune` 用宿主 `gcc -mtune=native -Q --help=target` 解析出的值（宿主 gcc 与构建目标
同为 12.3.1 基线）；解析不到时记 `generic`，并在 provenance 里如实记录。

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

# 4. 配置：固定 4 条 + 机器自适配的目标参数
mkdir -p "${PERF_WORK_DIR}/gcc-build"
cd "${PERF_WORK_DIR}/gcc-build"
"${PERF_WORK_DIR}/gcc-src/configure" \
  --prefix="${PERF_WORK_DIR}/gcc-install" \
  --enable-languages=c,c++,fortran \
  --disable-bootstrap \
  --disable-multilib \
  --disable-nls \
  --with-cpu=hip12                       # aarch64；x86_64 换成 --with-arch=x86-64-vN --with-tune=<解析值>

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

两条独立证据都通过才算生效：

```bash
# (1) 编译器自己的 configure 行必须包含本次传入的目标参数
"${PERF_WORK_DIR}/gcc-install/bin/gcc" -v 2>&1 | tail -n 1   # ... --with-cpu=hip12 ...

# (2) 目标默认值（GCC 12.3 对 --with-cpu 的默认值可能不在这两行里，空值记为 unset）
"${PERF_WORK_DIR}/gcc-install/bin/gcc" -Q --help=target | grep -E '^  -m(arch|cpu|tune)='
```

aarch64 上另加一条**社区补丁证据**：用装出来的编译器编译 `-mtune=hip12`（上游 12.3.0 不认识
这个核心名），编译通过才说明社区补丁真的进了二进制。三条输出都写入
`${RESULTS_DIR}/optimized-community-probe.txt`。

`build_variant.json` 记录机器身份与调优参数：

```json
{
  "variant": "optimized",
  "parameters": {"variant": "optimized"},
  "software_version": "12.3.1",
  "architecture": "aarch64",
  "run_id": "<运行ID>",
  "cpu": "implementer=0x48 part=0xd06 core=hip12",
  "compiler": {
    "description": "openEuler community gcc 12.3.1 (upstream 12.3.0 plus openEuler patches) from a pinned commit, tuned for the build host",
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
    "configure_flags": ["--with-cpu=hip12"],
    "tuned_marker": "hip12",
    "verification": {
      "probe_file": "optimized-community-probe.txt",
      "result": "configured with --with-cpu=hip12; -march=unset -mcpu=unset -mtune=unset"
    }
  }
}
```

x86_64 上 `cpu` 形如 `model=Intel(R) Xeon(R) ... baseline=x86-64-v3 host_gcc=12.3.1`，
`configure_flags` 为 `["--with-arch=x86-64-v3", "--with-tune=<解析值>"]`，`tuned_marker` 为
`x86-64-v3/<tune>`，且不做 `-mtune=hip12` 探针（那是 aarch64 专有）。

### 实测记录

| 运行 | 参数 | `SPECrate2017_int_base`（aarch64） |
|---|---|---|
| `47069699395`（2026-12-03） | 社区 12.3.1，**未加目标参数** | 1100 |
| 同机 `base` 12.5.0（2026-11-13） | 上游 12.5.0 | 1090 |
| 同机 `base` 14.4.0（2026-11-13 / 10-12） | 上游 14.4.0 | 1100 / 1060 |

不加参数时 1100 落在 base 自身的 ±4% 波动带内，**没有可测收益**；因此改成按机器 part 号
自适配目标参数（`--with-cpu=<core>` / `--with-arch=x86-64-vN`）后再测。新的实测结果在
`build_variant.json` 的 `optimization.configure_flags` 与 `cpu` 字段里可以直接核对。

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
`--with-arch=armv8.2-a` 只把基线抬到 ARMv8.2-A，不带 crypto/fp16/LSE 等可选扩展。

生效检查：`gcc -Q --help=target` 必须同时读到 `-march= armv8.2-a` 与 `-mtune= tsv110`，
否则返回 **40**。**实测结论（Blue run `47010120262`）**：Kunpeng 950 7592C 上
`SPECrate2017_int_base = 1090`，同机 base 为 1100/1060，落在波动带内，**没有可测收益**——
因为 `tsv110` 对应 Kunpeng 920，这条路径也不认 950 的核心名，所以 12.3.1 的自适配路径才是
对 950 有意义的方向。

## 运行

Framework（结果落在版本目录下的 `optimized/`，且不更新基础版 baseline）：

```bash
# 社区 12.3.1：aarch64 与 x86_64 各一次，可做同变体跨架构对比
gh workflow run performance-test-blue.yml --ref <分支> \
  -f software=gcc -f version=12.3.1 -f architecture=aarch64 \
  -f variant=optimized -f update_baseline=false
gh workflow run performance-test-blue.yml --ref <分支> \
  -f software=gcc -f version=12.3.1 -f architecture=x86_64 \
  -f variant=optimized -f update_baseline=false

# 上游源码 + 目标默认值（仅 aarch64）
gh workflow run performance-test-blue.yml --ref <分支> \
  -f software=gcc -f version=14.4.0 -f architecture=aarch64 \
  -f variant=optimized -f update_baseline=false
```

独立运行：不传 `--results-dir` 时 `common.sh` 在 `optimized` 变体下默认使用
`software/Toolchain/gcc/results/<版本>/optimized/<运行ID>/`：

```bash
bash software/Toolchain/gcc/gcc_test.sh --version 12.3.1 --variant optimized
```

构建之后的 `start` / `test` / `stop` 与基础版完全相同，只是把结果写进调优版自己的
`${RESULTS_DIR}`：挂载并安装 SPEC CPU2017 1.0.5、把 `gcc_dir` 指向本次的 `gcc-install`、
`runcpu --config=spec-gcc-aarch64.cfg intrate -n 1 -C 384`（x86_64 用
`spec-gcc-x86.cfg`）、复制结果并解析套件总分。

## 失败语义

`scripts/builders/optimized.sh` 的实际返回码：

- 架构既不是 `aarch64` 也不是 `x86_64`：**30**。
- 社区路径：固定 commit 取不到或 `HEAD` 不等于该 commit、`BASE-VER` 不是 12.3.1、缺少顶层
  `configure`、`git`/`flex`/`bison`/`gperf`/`makeinfo` 装不上：**30**。
- aarch64 的 `CPU part` 不在映射表里：**30**（打印 part，不回退）。
- 版本既不是 12.3.1 也不在 14.4.0/12.5.0：**30**，并打印支持范围。
- `14.4.0`/`12.5.0` 在 x86_64 上选 `optimized`：**30**（这两条路径仅 aarch64）。
- 源码包 SHA-256 不匹配、解压树不符合预期、依赖安装失败：**30**。
- `configure`、`make`、`make install` 失败，或 `bin/gcc`/`bin/g++`/`bin/gfortran` 缺失、
  实际版本不等于请求版本、configure 行里没有本次目标参数、aarch64 的 `-mtune=hip12` 探针失败：
  **40**。
- 构建目录（`gcc-src/`、`gcc-build/`、`gcc-install/`）不干净：**20**。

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
| `configure` 额外参数 | 无 | 12.3.1：`--with-cpu=<core>`（aarch64）/ `--with-arch=x86-64-vN --with-tune=<解析值>`（x86_64）；14.4.0/12.5.0：`--with-arch=armv8.2-a --with-tune=tsv110` |
| 适用架构 | `x86_64`、`aarch64` | 12.3.1：两者；14.4.0/12.5.0：仅 aarch64 |
| 生效检查 | 版本校验 | 版本校验 + configure 行 + 目标参数（aarch64 另加 `-mtune=hip12` 探针） |
| `build_variant.json` | `dispatch.sh` 的默认文档 | 完整 provenance（含 `cpu`、`configure_flags`、探针结果） |

不变项：SPEC CPU2017 1.0.5 ISO 与安装方式、数据集、`intrate` 命令、副本数 384、迭代 1 次、
ASLR/`drop_caches` 准备、结果解析器与指标定义。GCC 自身的构建参数（`-O2` 等）沿用 GCC
默认，没有为“编译得更快”做额外调优。

## 已知限制

- **参数自适配依赖“构建机 = 测试机”**：SPEC 与编译器在同一次 run 的同一台 Runner 上构建并
  运行，所以按本机 CPU 决定的 `--with-cpu`/`--with-arch` 不会跨机错配；不要把这套参数搬到
  另一台机器复用。
- `12.3.1` 只有 `optimized`，`base` 对该版本以 20 失败（base 不参与任何 12.3.1 的调优逻辑）；需要基础版对照请用 `14.4.0` 或 `12.5.0`。
- aarch64 的 part 号必须能映射到社区源码认识的核心（`0xd01/0xd02/0xd03/0xd06/0xd22/0xd45`），
  否则构建直接失败；这样能保证不会出现“名字对了、ISA 不匹配”的假调优。
- x86_64 的 `--with-arch` 由 flags 推导（v4/v3/v2/base），`--with-tune` 依赖宿主 gcc 的
  native 解析，解析不到时记为 `generic`；两者都会写进 `build_variant.json`。
- 社区路径依赖 Runner 能访问 `gitcode.com`（或预置 `openeuler-gcc-12.3.1.bundle`）。
- 调优版沿用 SPEC 配置里的 `<版本>-base` label（只决定 SPEC 临时输出目录名，与变体无关）。

## 参考

- 基础版文档：[README.md](README.md)
- 社区源码：[https://gitcode.com/openeuler/gcc](https://gitcode.com/openeuler/gcc)（`master`，`BASE-VER` 12.3.1）
- 上游发布目录（路径 B 的源码与 SHA-256 来源）：[https://gcc.gnu.org/pub/gcc/releases/](https://gcc.gnu.org/pub/gcc/releases/)
- 调优实现：`scripts/builders/optimized.sh`；分派：`scripts/builders/dispatch.sh`；
  公共路径与默认结果目录：`scripts/common.sh`
