# Python 3.14.3 调优版（optimized，CPython + CinderX JIT）

本文件只描述 `optimized` 变体：在与基础版完全相同的 CPython `v3.14.3` 源码和
configure 选项（`--enable-optimizations --with-lto`）上，从源码构建并安装
[CinderX](https://gitcode.com/openeuler/cinderx) JIT 扩展，测量时启用 CinderX
插件与 AutoJIT。CinderX 只改变 Python 运行时，不替换 CPython 源码树；
`x86_64` 与 `aarch64` 两种架构都从源码构建。

基础版（`base`）的构建、启动、测试与指标见主 [README.md](README.md)。两个变体共用
`scripts/stages/` 下的启动、测试、停止脚本，共用 `pyperformance==1.13.0` 默认
测试集、同样的数据与场景、同样的 `--warmup 3` 预热与 CPU 选择方式、同一个解析器
`scripts/results/parse_benchmark.py` 和同一套指标定义；差异只在构建阶段和测量
环境变量。

## 调优输入与来源

| 项目 | 取值 | 记录位置 |
|---|---|---|
| 被测运行时 | CPython `v3.14.3`，configure 选项 `--enable-optimizations --with-lto` | `actual-version.txt`、`build_variant.json` |
| 调优组件 | `https://gitcode.com/openeuler/cinderx.git`，`master` 分支尖端 | `cinderx-source.txt`、`build_variant.json` |
| 取点形态 | 分支尖端，构建时解析为显式 commit | `build_variant.json` |
| 适用架构 | `aarch64` 构建 CinderX；`x86_64` 构建上游原版 CPython（见下节） | `build_variant.json` 的 `source.mode` / `optimization.tuned_paths_effective`、结果中的 `architecture` |

本用例不应用任何补丁，也没有补丁文件名或 SHA-256：调优内容来自独立仓库 CinderX，
构建期只把它安装进本次任务的私有解释器，不修改 CPython 源码树，也不替换 CPython
的任何文件。

`case.yaml` 的 `test_tools.python_optimized` 声明 `version: "3.14.3"`（被测 CPython
运行时版本）和 `revision: "master"`（CinderX 取点）；精确 commit 以构建产物为准。
CinderX 不锁定 release 版本：构建时从源码安装，安装后的发行版本由
`importlib.metadata` 读取并写入 `build_variant.json` 的 `cinderx.version`。构建阶段
把 `ref`、`branch`、`head`、`head_tree`、`parent`、`parent_tree`、`range` 写入
`${RESULTS_DIR}/cinderx-source.txt`，并把 `commit`、`commit_tree`、`branch`、
`ref`、`parent_commit`、`parent_tree`、`commit_range`、`cinderx` 构建参数和
`toolchain` 写入 `${RESULTS_DIR}/build_variant.json`。

`master` 尖端会移动，所以同一分支的两次构建可能对应不同 commit。复现结果时必须
核对 `build_variant.json` 与 `benchmark_python.json` 里的 commit，不能只凭分支名
或 `case.yaml` 的 `revision`。

`start` 和 `test` 阶段会重新读取 `cinderx-source.txt`：记录缺失、`head`/`head_tree`/
`parent`/`parent_tree` 不是 40 位十六进制、`ref` 与 `CINDERX_REF` 不符、`branch`
既不是 `detached` 也不是 `CINDERX_REF`、或 `range` 与 `parent..head` 不符时，
阶段以 30 退出，不会退回原生 CPython，也不会静默跳过调优。

可选的环境覆盖项来自 `scripts/common.sh`：

| 变量 | 默认值 | 作用 |
|---|---|---|
| `CINDERX_REPOSITORY` | `https://gitcode.com/openeuler/cinderx.git` | CinderX 克隆地址 |
| `CINDERX_REF` | `master` | 克隆的 branch/tag，也是取点校验基准 |
| `CINDERX_BUILD_TYPE` | `Release` | 传给 CMake 的构建类型 |
| `CINDERX_BUILD_JOBS` | 空，使用 `nproc` | 并发编译任务数，必须是正整数 |
| `CINDERX_LOCAL_DEPS` | 空 | 非空时透传给 CinderX 构建，指向本地依赖缓存 |
| `CINDERX_ENABLE_PGO` | `0` | CinderX 构建的 PGO 开关 |
| `CINDERX_ENABLE_LTO` | `0` | CinderX 构建的 LTO 开关 |
| `CINDERX_CC` / `CINDERX_CXX` | 空，自动选择 | 覆盖 CinderX 编译器；须同时给出且主版本 ≥ 13 |
| `CINDERX_PLUGIN_ENV` | `1` | 测量时导出为 `CINDERX_PLUGIN_ENABLE` |
| `CINDERX_PYTHONJITAUTO` | `auto:2` | 测量时导出为 `PYTHONJITAUTO` |

## 构建（Runner 宿主机上的实际命令）

本用例没有容器阶段：`build`、`start`、`test` 都在 Runner 宿主机上执行，源码、
私有解释器和结果只写进本次任务的 `PERF_WORK_DIR` 与 `RESULTS_DIR`，此外仅通过
`dnf` 安装编译依赖。构建从空目录开始，`cpython-source`、`cpython-install`、
`pyperformance-work` 任一已存在都会以 20 退出；`uname -m` 与 `EXPECTED_ARCH`
不一致也返回 20。

1. 依赖：缺少 `git`、`gcc`、`make`、`python3`、`nproc`、`sudo` 命令或
   `bzip2-devel`、`gdbm-devel`、`libffi-devel`、`openssl-devel`、`readline-devel`、
   `sqlite-devel`、`uuid-devel`、`xz-devel`、`zlib-devel` 包时，用 `dnf install -y`
   安装（root 直接执行，非 root 用 `sudo -n dnf`）；缺 `dnf` 或 `sudo` 时返回 30。
   CinderX 侧再检查 `git`、`gcc-c++`、`make`、`cmake`、`ninja-build`、`zlib-devel`。
2. 选择 CinderX 工具链：优先使用同时给出且可用的 `CINDERX_CC`/`CINDERX_CXX`；否则
   用 `/opt/openEuler/gcc-toolset-14/root/usr/bin/gcc` 与 `g++`；再否则用系统
   `gcc`/`g++`。编译器主版本必须 ≥ 13，否则安装 `gcc-toolset-14-gcc`、
   `gcc-toolset-14-gcc-c++`、`gcc-toolset-14-libgcc`、`gcc-toolset-14-libstdc++-devel`
   后重新选择；仍不可用返回 30。选中 toolset 时还会把它自带的 `lib64` 加入
   `LD_LIBRARY_PATH`，并给 CinderX 构建加 `-Wl,-rpath`。
3. 构建 CPython，步骤与基础版相同：

```bash
git clone --branch v3.14.3 --depth 1 https://github.com/python/cpython.git \
  "${PERF_WORK_DIR}/cpython-source"
cd "${PERF_WORK_DIR}/cpython-source"
./configure \
  --prefix="${PERF_WORK_DIR}/cpython-install" \
  --enable-optimizations \
  --with-lto
make -j"$(nproc)"
make install
```

随后校验私有解释器可执行、`--version` 等于 `3.14.3`、能导入 `ssl`/`zlib`/`ctypes`
且 `pip` 可用，并把实际版本写入 `actual-version.txt`；configure、make、install 或
这些校验失败均返回 40。

4. 安装 CinderX 构建后端（构建期强制关闭插件）：

```bash
CINDERX_PLUGIN_ENABLE=0 "${PERF_WORK_DIR}/cpython-install/bin/python3" -m pip install \
  --no-cache-dir \
  --index-url https://mirrors.huaweicloud.com/repository/pypi/simple \
  --trusted-host mirrors.huaweicloud.com \
  "setuptools>=77.0.3" wheel
```

5. 克隆 CinderX 并固定取点：

```bash
git clone --branch master \
  https://gitcode.com/openeuler/cinderx.git \
  "${PERF_WORK_DIR}/cinderx-source"
```

`--branch master` 失败时回退为完整克隆后 `git checkout --detach master`，并解析
`HEAD`、`HEAD^{tree}`、`HEAD~1`、`HEAD~1^{tree}` 写入 `cinderx-source.txt`。
克隆失败、`HEAD~1` 不存在或记录写入失败返回 30。

6. 编译并安装 CinderX 到私有解释器（核心参数）：

```bash
cd "${PERF_WORK_DIR}/cinderx-source"
CC="${CINDERX_CC}" \
CXX="${CINDERX_CXX}" \
CMAKE_BUILD_TYPE=Release \
CMAKE_BUILD_PARALLEL_LEVEL="${CINDERX_BUILD_JOBS:-$(nproc)}" \
CINDERX_PLUGIN_ENABLE=0 \
CINDERX_ENABLE_PGO=0 \
CINDERX_ENABLE_LTO=0 \
  "${PERF_WORK_DIR}/cpython-install/bin/python3" -m pip install --no-cache-dir \
    --no-build-isolation --no-deps --force-reinstall .
```

选中 toolset 时还会导出 `GCOV`、`LD_LIBRARY_PATH` 和 `LDFLAGS`（带 rpath）；
`CINDERX_LOCAL_DEPS` 非空时一并导出。`CINDERX_BUILD_JOBS` 不是正整数时返回 40，
CinderX 编译或安装失败返回 40。

7. 校验并记录：用私有解释器读取 `importlib.metadata.version("cinderx")` 并
   `import cinderx`，两者任一失败返回 40；成功后写出
   `${RESULTS_DIR}/build_variant.json`，其中 `variant` 为 `optimized`，包含
   CPython 版本与 `configure_options`、CinderX 的取点字段、`cinderx` 的
   `version`/`build_type`/`pgo`/`lto`/`plugin_enable`/`python_jit_auto`，以及
   `toolchain.python_gcc` 与 `toolchain.cinderx_gcc`。

构建失败即返回对应状态码，`dispatch.sh` 直接向上传递：不写 `build_variant.json`、
不回退基础版，也不会先调用 `build_python_base`。`build_variant.json` 只在优化版
构建函数末尾写入，因此它的存在即代表构建与导入校验均已通过。

## 生效检查

编译安装成功不等于 JIT 生效。`pip install` 成功、`metadata.version("cinderx")` 有值
只说明扩展装进了私有解释器；`cinderx.jit` 没有 `is_available()` 接口，`is_enabled()`
单独也只说明 JIT 处于运行状态。因此 `start` 阶段在通用检查（解释器可执行、
`--version`、导入 `ssl`/`zlib`/`ctypes`、`pip` 可用）之后，还会以测量环境启动解释器
做一次真实编译探针：

```bash
CINDERX_PLUGIN_ENABLE="${CINDERX_PLUGIN_ENV}" \
PYTHONJITAUTO="${CINDERX_PYTHONJITAUTO}" \
  "${PERF_WORK_DIR}/cpython-install/bin/python3" -c '
import cinderx
import cinderx.jit as jit

if not cinderx.is_initialized():
    raise SystemExit(f"CinderX is not initialized: {cinderx.get_import_error()}")


def _cinderx_probe(left, right):
    return left + right


if not jit.is_enabled():
    raise SystemExit(
        "CinderX JIT is not running; the native backend is missing from this "
        "build or dispatch is off (check CINDERX_PLUGIN_ENABLE, PYTHONJITAUTO "
        "and PYTHONJITDISABLE)"
    )
try:
    jit.force_compile(_cinderx_probe)
except Exception as exc:
    raise SystemExit(
        f"CinderX JIT cannot compile a trivial function: {type(exc).__name__}: {exc}"
    ) from None
if not jit.is_jit_compiled(_cinderx_probe):
    raise SystemExit("CinderX JIT compiled a trivial function but did not publish it")
print(f"CinderX initialized: {cinderx.__file__}")
print(f"CinderX JIT enabled: {jit.is_enabled()}, probe compiled: {jit.is_jit_compiled(_cinderx_probe)}")
'
```

默认值下 `CINDERX_PLUGIN_ENV` 为 `1`、`CINDERX_PYTHONJITAUTO` 为 `auto:2`。探针检查
以下五项，任一失败都让 `start` 返回 40，不进入测量：

1. `import cinderx` 与 `import cinderx.jit as jit` 成功；
2. `cinderx.is_initialized()` 为真，否则打印 `cinderx.get_import_error()`；
3. `jit.is_enabled()` 为真，否则说明本地后端缺失或 dispatch 被关闭；
4. `jit.force_compile(_cinderx_probe)` 能编译一个平凡函数；
5. `jit.is_jit_compiled(_cinderx_probe)` 为真，证明机器码已被发布。

成功时输出 `CinderX initialized: <cinderx.__file__>` 和
`CinderX JIT enabled: True, probe compiled: True`。这两行连同 `start` 日志中固定的
取点 `pinned CinderX source: <commit> (<branch>)` 就是可判定的生效证据。

构建阶段（aarch64）也会做一次 `import cinderx.jit` 的轻量探针：`import cinderx`
成功但 `cinderx.jit` 不可导入时构建以 40 失败，不再产出一个"装上了但没有 JIT"的
解释器；探针结果写入 `build_variant.json` 的
`cinderx.jit.{available,version,enabled}`，并随 `parse_benchmark.py` 进入
`benchmark_python.json` 的 `parameters.cinderx_build.jit`。`x86_64` 走 stock 回退时
不做这项检查，`build_variant.json` 仍是 `source.mode=upstream-stock`、`parameters.cinderx=false`。

`test` 阶段还会在 pyperformance 虚拟环境的解释器上重复同一组检查（同样的
`CINDERX_PLUGIN_ENABLE` 与 `PYTHONJITAUTO`），失败返回 50。这一步证明 benchmark
worker 实际使用的解释器也能加载并使用 CinderX，而不只是私有解释器可以导入。

## 运行

Framework 中把 `variant` 选为 `optimized`：`dispatch.sh` 只调用
`scripts/builders/optimized.sh` 的 `build_python_optimized`，启动、测试、停止仍走
`scripts/stages/` 的共用实现。结果默认写到
`<软件目录>/results/3.14.3/optimized/<run-id>`，正式归档到
`Toolchain/python/3.14.3/optimized/<时间戳_Run ID>/`。

调优版必须 `update_baseline=false`：框架层直接拒绝 optimized 与 update_baseline
同时为真，调优结果不会写基础版的 `baseline.json`，也不与 base 结果混放。

独立运行入口如下，依次执行 build、start、test、stop：

```bash
bash software/Toolchain/python/python_test.sh \
  --version 3.14.3 --variant optimized \
  --results-dir /home/runner/boostkit-perf/python/results/3.14.3/optimized
```

两个变体必须使用不同的 `--results-dir`。不加 `--keep-workdir` 时，入口脚本在结果
收集后删除本次自动创建的 `PERF_WORK_DIR`；外部传入的工作目录不会被删除。

## 结果与比较口径

主要产物：

| 文件 | 内容 |
|---|---|
| `build_variant.json` | `variant=optimized`、CPython 版本与 configure 选项、CinderX 取点字段、CinderX 构建参数与工具链 |
| `cinderx-source.txt` | 构建时固定的 `ref`/`branch`/`head`/`head_tree`/`parent`/`parent_tree`/`range` |
| `actual-version.txt` | 构建出的 CPython 实际版本 |
| `benchmark.json` | pyperformance 生成的官方原始 JSON |
| `benchmark_python.json` | 逐项 median 指标、执行命令、预热次数、构建参数、运行元数据，以及 `parameters.cinderx` 与 `parameters.cinderx_build` |

指标与主 README 完全一致：每个 benchmark 一个
`pyperformance <官方 benchmark 名称>: median`，单位 s，越小越好，不做平均、加权、
评分或跨场景聚合；解析器跳过只含 warmup 的校准记录，官方输出缺失、重名、无有效
测量值或无法换算单位时测试失败。

比较口径：

- 只做跨架构配对：同一版本、同一变体（都标 `optimized`）下，把 `x86_64` 与
  `aarch64` 的同名 benchmark 对齐比较。仓库的结果汇总也只按 `x86_64` 与 `aarch64`
  配对生成对照。
- 不生成同架构 base→optimized 前后对照。两者是不同运行时（原生 CPython 与
  CPython + CinderX），同一台机器上的差值不构成调优结论；调优版结果也不进入基础版
  基线。
- 两架构结果应在同一 CinderX commit（核对 `parameters.cinderx.commit`）和同一
  CPython 版本上；`master` 会移动，commit 不一致的两份结果不可直接配对。
- 结果汇总按 `category`/`software`/`version` 分组，不区分变体；调优版必须与基础版
  分开汇总，不要把两个变体的结果放进同一次比较输入，否则同一架构的结果会互相覆盖
  或参数校验失败。

## 与基础版的差异与不变项

差异只在构建和测量环境：

- 构建多出 CinderX 依赖（`gcc-c++`、`cmake`、`ninja-build`、GCC 13+ 工具链）、
  `setuptools>=77.0.3`/`wheel` 后端、CinderX 源码克隆与编译安装，以及取点记录、
  `cinderx-source.txt` 和 `build_variant.json` 的校验与写入。
- 测量时导出 `CINDERX_PLUGIN_ENABLE=1` 与 `PYTHONJITAUTO=auto:2`，
  `--inherit-environ` 相应增加 `CINDERX_PLUGIN_ENABLE`、`PYTHONJITAUTO`、
  `LD_LIBRARY_PATH` 三项。
- `test` 阶段先显式执行 `pyperformance venv create`，把
  `venv/<解释器标识>/pyvenv.cfg` 的 `include-system-site-packages` 改为 `true`
  （没有该行时追加），确认写入成功后用 venv 解释器做 CinderX 探针，再从私有
  解释器发起 `pyperformance run`。
- 结果默认落在版本目录下的 `optimized/`，解析器额外写 `parameters.cinderx` 与
  `parameters.cinderx_build`，`build_variant.json` 额外包含取点与工具链信息。

以下内容与基础版相同，不因调优改变：

- CPython `v3.14.3` 标签、`--enable-optimizations --with-lto` 构建选项、私有
  prefix 安装方式；
- `pyperformance==1.13.0`、默认测试集、`--warmup 3`、不使用 `-b` 限定基准；
- 不固定 CPU 编号，由测试工具选择可用 CPU；
- 逐 benchmark median 指标、单位 s、越小越好，以及同一个解析器；
- 任务超时 360 分钟；`stop` 阶段没有待停止的进程。

## x86_64（及其他非 aarch64）上的行为

CinderX 的 JIT 通过 `asmjit::a64` 生成 AArch64 指令，`asmjit::a64` 命名空间只在
aarch64 target 上存在，因此这个扩展**无法在 x86_64 上编译**（构建日志表现为
`FAILED: CMakeFiles/jit.dir/cinderx/Jit/codegen/autogen.cpp.o`）。

因此 `optimized` 变体在非 aarch64 上不再直接失败，而是：

1. 打一条 `NOTICE`，说明调优只适用于 aarch64；
2. 复用基础版构建路径（`build_python_base`）构建**上游原版 CPython 3.14.3**，
   配置选项、PGO+LTO 与基础版完全相同；
3. 在 `build_variant.json` 里记录：

```json
{
  "variant": "optimized",
  "source": {"mode": "upstream-stock"},
  "optimization": {
    "kind": "none-on-this-architecture",
    "tuned_paths_effective": false,
    "reason": "the CinderX JIT emits AArch64 code through asmjit::a64; x86_64 builds the upstream stock CPython"
  },
  "parameters": {"variant": "optimized", "cinderx": false}
}
```

后续阶段据此跳过 CinderX 相关检查：`start`/`test` 不再要求 `import cinderx`、不再做
JIT 编译探针，`parse_benchmark.py` 不再要求 `PYTHON_EXPECTED_COMMIT`，也不会写出
`parameters.cinderx` 块。

**读数据时注意**：非 aarch64 的 `optimized` 结果等价于基础版（原生 CPython），
与 aarch64 的 `optimized`（原生 CPython + CinderX）不是同一个运行时。跨架构对比的
比值里同时包含"架构差异"和"调优差异"，不能单独解读成调优收益。

## 本地依赖（离线预置）

调优版与基础版共用同一套"先查本地、没有才下载"的规则：顺序、`[deps]` 日志前缀与
缺失行为见 [README.md](README.md) 的「本地依赖（离线预置）」。本地根默认
`/home/runner/software`，组件目录 `/home/runner/software/python/`，全部只读输入，
脚本只往 `PERF_WORK_DIR` 里解压和编译。调优版额外用到的条目：

| 用途 | 默认本地路径 | 覆盖变量 | 来源 | 期望 sha256 |
|---|---|---|---|---|
| CPython 源码包 | `/home/runner/software/python/Python-3.14.3.tgz` | `PYTHON_SOURCE_ARCHIVE_DIR`、`PYTHON_SOURCE_TARBALL`、`PYTHON_SOURCE_SHA256` | <https://www.python.org/ftp/python/3.14.3/Python-3.14.3.tgz> | 脚本未内置；预置方生成并记录 |
| CinderX 源码 | `/home/runner/software/python/cinderx-4da05d2a9c8d.bundle`（或同名 `.tar.gz`） | `CINDERX_SOURCE_ARCHIVE_DIR`、`CINDERX_SOURCE_SHA12`、`CINDERX_SOURCE_SHA256` | <https://gitcode.com/openeuler/cinderx.git> | 同上，记录到 `<文件>.sha256` |
| CinderX 构建 RPM 闭包 | `/home/runner/software/python/rpms/<arch>/` | `PYTHON_RPM_DIR` | 各发行版仓库 / 华为云 openEuler 镜像 | 可选；`dnf` 校验签名 |
| wheelhouse | `/home/runner/software/python/wheels/` | `PYTHON_WHEELHOUSE_DIR` | 华为云 PyPI | `wheels/SHA256SUMS` |

`<sha12>` 是 `CINDERX_SOURCE_SHA12`，默认 `4da05d2a9c8d`（`cinderx 2026.11.26.0`，
即 `build_variant.json` 里的 `source.head` 前 12 位）。CinderX 预置命令（在
121.37.54.42 上执行）：

```bash
export DEPS=/home/runner/software/python
mkdir -p "${DEPS}"
git clone https://gitcode.com/openeuler/cinderx.git /tmp/cinderx-src
git -C /tmp/cinderx-src bundle create "${DEPS}/cinderx-4da05d2a9c8d.bundle" \
  4da05d2a9c8df1662539794b7d6d4c7493da8374
( cd "${DEPS}" && sha256sum cinderx-4da05d2a9c8d.bundle > cinderx-4da05d2a9c8d.bundle.sha256 )
rm -rf /tmp/cinderx-src

# CinderX 编译期 RPM 闭包（可选，离线装机时省掉在线仓库）
dnf download --resolve --destdir "${DEPS}/rpms/$(uname -m)" \
  gcc-c++ cmake ninja-build zlib-devel \
  gcc-toolset-14-gcc gcc-toolset-14-gcc-c++ gcc-toolset-14-libgcc gcc-toolset-14-libstdc++-devel
```

命中 bundle 时脚本先用 `git bundle list-heads` 确认可读（`git bundle verify` 要求工作树本身
在某个仓库里，不适用于 Runner 的临时目录），再 `git clone <bundle>` 并检出 `<sha12>`
对应的提交；包里不含该提交时告警并改用包内 `CINDERX_REF` 的最新提交，此时
`cinderx-source.txt` 里的 commit 与 `<sha12>` 不同，比较结果前要核对。`.tar.gz` 只在
解压后带 `.git`（能记录 commit）时可用，否则回退 gitcode 克隆。未命中时沿用原有的
`git clone https://gitcode.com/openeuler/cinderx.git` + 取点记录逻辑。

缺失与失败同样分两类：本地包缺失、摘要不符（返回 30，错误信息给出绝对路径与期望
摘要）、RPM 闭包不完整都会回退在线来源，回退也失败才返回 30；`dnf`/`sudo`/`gcc`
不可用、内存不足、Runner 网络不可达属于运行环境问题，不是缺依赖。

## 已知限制

- CinderX 官方预编译 wheel 以 AArch64 为主；本用例在两种架构上都从源码构建，
  `x86_64` 需要系统提供 GCC 13+ 或可安装 `gcc-toolset-14-*`，构建耗时明显高于
  原生 CPython。
- CinderX 在 Python 3.14 上默认关闭 PGO/LTO，本用例显式保持关闭并记录在
  `build_variant.json`，因此这些收益不在测量范围内。
- 测量期间 CinderX JIT 自动编译热点函数，`auto:2` 与上游性能测试文档一致；轻量帧、
  OSR 等运行时开关保持 CinderX 上游默认值，不额外调优。
- 构建阶段与测试阶段的外部输入都可以离线预置：CPython 源码包、CinderX 源码
  bundle/tarball、dnf RPM 闭包与 wheelhouse 预置到位后，构建、CinderX 编译、
  `pyperformance` 安装与基准 venv 创建都不再需要访问 dnf 仓库、GitHub、gitcode
  或华为云 PyPI；未预置时仍按「本地依赖（离线预置）」中的顺序回退在线来源。
- 调优版与基础版是不同运行时，不能把同一架构的 base 与 optimized 结果直接相减
  当作调优收益；本仓库也不生成这种对照。
- 静态检查只能证明脚本结构与边界；真实构建、JIT 加载和正式双架构矩阵仍需在
  Runner 上执行。

## 参考

- 基础版文档：[README.md](README.md)
- CinderX 仓库：[gitcode.com/openeuler/cinderx](https://gitcode.com/openeuler/cinderx)
- CinderX 性能测试流程（默认测试集与 `--warmup 3` 的依据）：
  [cinderx/Docs/README_CN.md](https://gitcode.com/openeuler/cinderx/blob/master/cinderx/Docs/README_CN.md)
- CPython 源码：<https://github.com/python/cpython>（标签 `v3.14.3`）
