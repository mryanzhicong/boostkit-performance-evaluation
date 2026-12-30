# Python 性能测试说明

本目录从 CPython 官方仓库构建指定版本解释器，并参考
[CinderX 的性能测试流程](https://gitcode.com/openeuler/cinderx/blob/master/cinderx/Docs/README_CN.md)，
直接运行官方 `pyperformance` 默认测试集，进行 `x86_64` 与 `aarch64` 的原生
CPython 开箱性能对比。CinderX 插件不参与基础版测试。软件入口为
`python_test.sh`；Framework 通过 `case.yaml` 分别调用构建、启动、测试和停止脚本。
直接执行入口脚本也使用这些阶段函数。

正式与开发工作流提供 `base`、`optimized` 下拉选项，默认 `base`。基础版调用
`scripts/builders/base.sh` 完整构建。

调优版（`optimized`）的来源、构建与生效检查见 [README.optimize.md](README.optimize.md)。

启动、测试和停止阶段共用 `scripts/stages/` 下的脚本；`scripts/common.sh` 提供
阶段间一致的私有路径约定，结果解析位于 `scripts/results/`。

当前清单仅声明 CPython `3.14.3`。新增版本时，必须确认 CPython 官方标签存在，
并保持两种架构使用相同的 CPython 版本、构建选项和 pyperformance 版本。

## 构建与安装

这里的“构建”是从 CPython 官方源码构建私有解释器，不覆盖或升级 Runner 的系统
Python，也不向系统路径安装 Python。

1. 优先使用本地预置的 CPython 源码包（见「本地依赖（离线预置）」）；
   未预置时才从 CPython 官方 Git 仓库浅克隆 `v<版本>` 标签；
2. 在本次任务的 `PERF_WORK_DIR/cpython-source` 中执行配置和编译；
3. 安装到本次任务私有的 `PERF_WORK_DIR/cpython-install`；
4. 校验私有解释器的实际版本、`pip` 与 `ssl`、`zlib`、`ctypes` 模块。

基础构建脚本自动检查缺失依赖：先尝试本地预置的 RPM 闭包，未预置时才通过 `dnf`
在线安装；非 root Runner 使用 `sudo -n dnf`。其中包括
`git`、`gcc`、`make`、`python3`、`nproc` 以及 CPython 标准库模块和官方基准集所需
的 `openssl-devel`、`zlib-devel`、`libffi-devel`、`sqlite-devel`、`bzip2-devel`、
`xz-devel`、`readline-devel`、`gdbm-devel`、`uuid-devel`。

构建命令如下，安装前缀由每次任务运行时生成：

```bash
git clone --branch v3.14.3 --depth 1 https://github.com/python/cpython.git cpython-source
cd cpython-source
./configure \
  --prefix="${PERF_WORK_DIR}/cpython-install" \
  --enable-optimizations \
  --with-lto
make -j"$(nproc)"
make install
```

`--enable-optimizations` 启用 PGO，`--with-lto` 启用链接时优化。两项均是本用例
固定的性能构建配置，构建后的实际版本写入 `actual-version.txt`。

## 服务启动

Python 性能测试不启动后台服务。`start` 阶段仅检查本次任务构建出的私有解释器是否
可执行、是否能导入 `ssl`、`zlib` 和 `ctypes`，并确认 `pip` 可用；只有检查通过才
进入性能测试。`stop` 阶段没有待停止的进程。

核心检查命令如下：

```bash
"${PERF_WORK_DIR}/cpython-install/bin/python3" --version
"${PERF_WORK_DIR}/cpython-install/bin/python3" -c 'import ssl, zlib, ctypes'
"${PERF_WORK_DIR}/cpython-install/bin/python3" -m pip --version
```

## 性能测试

测试采用固定版本的 Python 官方性能测试套件：

| 组件 | 固定来源 |
|---|---|
| CPython | `https://github.com/python/cpython.git`，标签 `v3.14.3`（可预置本地源码包） |
| pyperformance | `1.13.0`，优先用本地 wheelhouse，未预置时通过华为云 PyPI 安装 |

正式流程如下：

1. 使用本次任务私有 CPython 安装 `pyperformance==1.13.0`：先试本地 wheelhouse，
   未预置或装不上时才走华为云 PyPI；
2. 执行文档中的默认测试命令 `pyperformance run --warmup 3`，不使用 `-b`
   限定三项代表性基准；
3. 由 pyperformance 运行其固定版本定义的默认测试集，每项预热 3 次；
4. 保留官方原始 JSON，并从每个 benchmark 的全部有效测量值中提取 median。

实际命令如下：

```bash
"${PYTHON_BIN}" -m pip install --no-cache-dir \
  --index-url https://mirrors.huaweicloud.com/repository/pypi/simple \
  --trusted-host mirrors.huaweicloud.com \
  pyperformance==1.13.0

"${PYTHON_BIN}" -m pyperformance run \
  --warmup 3 \
  --inherit-environ PIP_INDEX_URL,PIP_TRUSTED_HOST,http_proxy,https_proxy,no_proxy,all_proxy,HTTP_PROXY,HTTPS_PROXY,NO_PROXY,ALL_PROXY \
  -o "${RESULTS_DIR}/benchmark.json"
```

脚本将华为云 PyPI 地址与可信主机写入 `PIP_INDEX_URL`、`PIP_TRUSTED_HOST`，并通过
`--inherit-environ` 传入 pyperformance 创建的测试虚拟环境。文档示例的
`--affinity=300` 是单机 CPU 编号，这里不固定 CPU 编号；两种架构均由测试工具
选择可用 CPU。测试命令不加载任何 JIT 插件，因此结果只代表原生 CPython。默认测试集
耗时可能明显长于三项代表性基准，任务超时设置为 360 分钟。

可以脱离 Workflow 执行完整流程；脚本会依次执行 build、start、test、stop 并保存
相同的产物。例如：

```bash
bash software/Toolchain/python/python_test.sh \
  --version 3.14.3 --variant base \
  --results-dir /home/runner/boostkit-perf/python/results/3.14.3
```

独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`。两种模式应使用
不同的 `--results-dir`；不指定时，基础版保留现有结果路径，调优版位于该版本下的
`optimized/` 子目录。

正式工作流中基础版的 OBS 与 `performance-results` 路径不变；构建阶段保存
`build_variant.json` 以标识实际选择的变体。

## 本地依赖（离线预置）

脚本对所有外部输入使用同一顺序：**先查本地，命中且校验通过就用本地；未命中才下载；
下载失败返回 30**。本地根默认 `/home/runner/software`，本组件目录默认
`/home/runner/software/python/`。所有路径都是只读输入，脚本只在
`PERF_WORK_DIR` 里解压、克隆和编译；所有查找、命中与缺失日志都带 `[deps]` 前缀。

| 用途 | 默认本地路径 | 覆盖变量 | 官方来源 | 期望 sha256 |
|---|---|---|---|---|
| CPython 源码包 | `/home/runner/software/python/Python-3.14.3.tgz` | `PYTHON_SOURCE_ARCHIVE_DIR`、`PYTHON_SOURCE_TARBALL`、`PYTHON_SOURCE_SHA256` | <https://www.python.org/ftp/python/3.14.3/Python-3.14.3.tgz> | 脚本未内置；预置方生成并记录到 `Python-3.14.3.tgz.sha256` 或 `PYTHON_SOURCE_SHA256` |
| CinderX 源码 | `/home/runner/software/python/cinderx-4da05d2a9c8d.bundle`（或同名 `.tar.gz`） | `CINDERX_SOURCE_ARCHIVE_DIR`、`CINDERX_SOURCE_SHA12`、`CINDERX_SOURCE_SHA256` | <https://gitcode.com/openeuler/cinderx.git> | 同上；记录到 `<文件>.sha256` 或 `CINDERX_SOURCE_SHA256` |
| pyperformance 与基准依赖 wheel | `/home/runner/software/python/wheels/` | `PYTHON_WHEELHOUSE_DIR` | 华为云 PyPI `https://mirrors.huaweicloud.com/repository/pypi/simple` | `wheels/SHA256SUMS`，脚本用 `sha256sum -c` 校验 |
| dnf 安装包（可选） | `/home/runner/software/python/rpms/<arch>/` | `PYTHON_RPM_DIR` | 各发行版仓库 / 华为云 openEuler 镜像 | 可选；`dnf` 仍校验 RPM 签名与仓库元数据 |

`<sha12>` 是调优版记录的 CinderX 提交前 12 位，当前为 `4da05d2a9c8d`
（`cinderx 2026.11.26.0`，见 `build_variant.json` 的 `source.head`）。版本探测与提交
记录的现有逻辑不变：预置包命中时先 `git bundle list-heads` 确认可读，再检出该提交；包内不含该
提交时告警并使用包内 `CINDERX_REF` 的最新提交。

`wheels/` 里的二进制 wheel 与架构相关。两种架构共用一个预置目录时，建议按
`wheels/aarch64`、`wheels/x86_64` 分开放，并把 `PYTHON_WHEELHOUSE_DIR` 指向当前
架构的子目录；`SHA256SUMS` 记录相对该目录的文件名。

### 预置命令（在 121.37.54.42 上执行）

```bash
export DEPS=/home/runner/software/python
mkdir -p "${DEPS}"

# 1) CPython 源码包（python.org 官方 tarball）
curl -fL -o "${DEPS}/Python-3.14.3.tgz" \
  https://www.python.org/ftp/python/3.14.3/Python-3.14.3.tgz
( cd "${DEPS}" && sha256sum "Python-3.14.3.tgz" > "Python-3.14.3.tgz.sha256" )

# 2) CinderX 源码（gitcode openeuler/cinderx）；bundle 里带上要用的提交
git clone https://gitcode.com/openeuler/cinderx.git "${DEPS}/cinderx-src"
git -C "${DEPS}/cinderx-src" bundle create \
  "${DEPS}/cinderx-4da05d2a9c8d.bundle" 4da05d2a9c8df1662539794b7d6d4c7493da8374
( cd "${DEPS}" && sha256sum "cinderx-4da05d2a9c8d.bundle" > "cinderx-4da05d2a9c8d.bundle.sha256" )
rm -rf "${DEPS}/cinderx-src"

# 3) wheelhouse：先抓到 pyperformance 及其依赖闭包
python3 -m pip download -d "${DEPS}/wheels" "pyperformance==1.13.0"
# 若基准 venv 还缺包，按下面的离线自检提示补齐后重新生成清单
( cd "${DEPS}/wheels" && sha256sum ./* > SHA256SUMS )

# 4) 可选：dnf 包闭包（需 dnf-plugins-core；离线装机时省掉在线仓库）
dnf download --resolve --destdir "${DEPS}/rpms/$(uname -m)" \
  git gcc make python3 coreutils sudo \
  bzip2-devel gdbm-devel libffi-devel openssl-devel readline-devel sqlite-devel \
  uuid-devel xz-devel zlib-devel \
  gcc-c++ cmake ninja-build gcc-toolset-14-gcc gcc-toolset-14-gcc-c++ \
  gcc-toolset-14-libgcc gcc-toolset-14-libstdc++-devel
( cd "${DEPS}/rpms/$(uname -m)" && sha256sum ./*.rpm > SHA256SUMS )
```

预置完成后，在目标机上用同样两条命令自检是否真的够用（任何一条失败就补包并更新
`SHA256SUMS`）：

```bash
pip install --no-index --find-links /home/runner/software/python/wheels pyperformance==1.13.0
PIP_NO_INDEX=1 PIP_FIND_LINKS=/home/runner/software/python/wheels \
  python3 -m pyperformance venv create
```

### 查找顺序

1. CPython 源码：`${PYTHON_SOURCE_ARCHIVE_DIR}/${PYTHON_SOURCE_TARBALL}` →
   未命中则 `git clone --branch v3.14.3 --depth 1 https://github.com/python/cpython.git`；
2. CinderX 源码：`cinderx-<sha12>.bundle` → `cinderx-<sha12>.tar.gz` →
   未命中则 `git clone https://gitcode.com/openeuler/cinderx.git`；
3. 构建/测试依赖：`${PYTHON_RPM_DIR}` 的完整 RPM 闭包 →
   未闭环则 `dnf install`；
4. `pyperformance==1.13.0` 与基准 venv：`${PYTHON_WHEELHOUSE_DIR}` 的
   `--no-index --find-links` → 未命中或装不上则华为云 PyPI。

### 缺失行为

- 本地包存在但 sha256 不符：立即失败（返回 30），错误信息同时给出绝对路径、实际
  摘要与期望摘要，不回退下载；
- 本地包不存在：`[deps]` 日志给出期望的绝对路径与摘要，然后按上表回退官方来源，
  回退也失败才返回 30；
- `wheels/SHA256SUMS` 校验失败：返回 30，不尝试在线安装（避免混入未校验的包）；
  wheelhouse 缺失或装不全时只告警并回退华为云 PyPI，不中断流程；
- 离线边界：本地命中后，构建、`pyperformance` 安装与基准 venv 创建都不再需要网络；
  但 pyperformance 跑默认测试集时，若基准依赖不在 wheelhouse 里，`pyperformance`
  仍会用继承的 `PIP_INDEX_URL` 去华为云 PyPI 补包。要让整条链路完全离线，
  wheelhouse 必须覆盖该架构的完整基准依赖闭包（用上面的自检两条命令确认）。

缺少依赖（本地没有且下载失败）与运行环境问题要分开看：本地包缺失/摘要不符是依赖
问题，日志前缀为 `[deps]`；`dnf`、`sudo`、`gcc`、`git` 等工具不可用、内存不足、
Runner 无法访问网络属于运行环境问题，不会因为预置了依赖就消失。

## 指标

默认测试集中每个 pyperformance benchmark 保留一个指标，不做平均、加权、评分或
跨场景聚合。报告按原始 benchmark 名称对齐两个架构；具体项目和数量以
`pyperformance==1.13.0` 的实际输出为准。

| 原始字段 | 报告中的指标名 | 单位 | 优化方向 | 含义 |
|---|---|---:|---|---|
| 所有有效测量值 | `pyperformance <官方 benchmark 名称>: median` | s | 越小越好 | 该官方 benchmark 全部有效测量值的中位执行时间 |

解析时跳过仅含 warmup 的校准记录；其他每条测量值必须是正数且单位可换算为秒。官方
输出缺失、benchmark 重名、无有效测量值或无法换算单位时，测试立即失败。

## 结果与清理

`case.yaml` 要求以下产物：

- `build_variant.json`：本次运行的变体标识，基础版为 `variant` 与
  `parameters.variant` 均为 `base`；
- `benchmark.json`：pyperformance 生成的官方原始 JSON；
- `benchmark_python.json`：逐项 median 指标、执行命令、预热次数、构建参数及
  pyperformance 运行元数据。

`stop` 阶段不需要停止服务。直接执行入口脚本时，会在结果收集后删除本次自动创建的
工作目录；Framework 执行时，由 Runner 级环境清理移除该任务的隔离工作目录。

## 边界与已知限制

- 本用例不使用容器：构建、启动与测试都在 Runner 宿主机上执行，源码、私有解释器与
  基准工作目录只落在本次任务的 `PERF_WORK_DIR`，结果落在 `RESULTS_DIR`；不覆盖或
  升级 Runner 的系统 Python。
- 构建阶段与测试阶段的外部输入都可以离线预置：预置后不再需要访问 GitHub、
  华为云 PyPI，也不需要在 Runner 上 `dnf install`。未预置时的回退路径仍需这些
  网络与仓库，具体顺序、摘要与缺失行为见「本地依赖（离线预置）」。pyperformance
  运行默认测试集时可能仍按继承的 `PIP_INDEX_URL` 为个别基准补包，完全离线需要
  预置完整的 wheelhouse。
- 不写 `sysctl`、`/proc/sys`、`/sys`，不修改 CPU governor、THP、hugepage、tuned
  或 BIOS/MSR 参数，不使用特权容器。
- 静态检查只能证明脚本结构与边界；真实构建与正式双架构矩阵仍需在 Runner 上执行。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`44072893375-1`（结果目录时间 2026-11-17 20:52:38 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44072893375（attempt 1）
- 版本记录时间：`2026-11-17T11:23:10Z`
- 版本：请求 `3.14.3` / 实际 `3.14.3`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：pyperformance 1.13.0
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/python/3.14.3/2026-11-17-20-52-38_44072893375-1/aarch64/normalized_result.json）

指标总数：112 项（全部列出，无截断）

#### 其他指标

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| 2to3 | 0.20859936653869227 | s | 越小越好 |
| async_generators | 0.29027043149108067 | s | 越小越好 |
| async_tree_cpu_io_mixed | 0.41670646448619664 | s | 越小越好 |
| async_tree_cpu_io_mixed_tg | 0.4017558454652317 | s | 越小越好 |
| async_tree_eager | 0.07868213375331834 | s | 越小越好 |
| async_tree_eager_cpu_io_mixed | 0.34158629801822826 | s | 越小越好 |
| async_tree_eager_cpu_io_mixed_tg | 0.3810513835051097 | s | 越小越好 |
| async_tree_eager_io | 0.45100167900091037 | s | 越小越好 |
| async_tree_eager_io_tg | 0.45630642148898914 | s | 越小越好 |
| async_tree_eager_memoization | 0.16312471247510985 | s | 越小越好 |
| async_tree_eager_memoization_tg | 0.20896516146603972 | s | 越小越好 |
| async_tree_eager_tg | 0.1476467460161075 | s | 越小越好 |
| async_tree_io | 0.45614512148313224 | s | 越小越好 |
| async_tree_io_tg | 0.4287343149771914 | s | 越小越好 |
| async_tree_memoization | 0.22092905489262193 | s | 越小越好 |
| async_tree_memoization_tg | 0.222447199979797 | s | 越小越好 |
| async_tree_none | 0.19551272102398798 | s | 越小越好 |
| async_tree_none_tg | 0.19054314395179972 | s | 越小越好 |
| asyncio_tcp | 0.3353503094986081 | s | 越小越好 |
| asyncio_tcp_ssl | 1.415317565551959 | s | 越小越好 |
| asyncio_websockets | 0.5426684860140085 | s | 越小越好 |
| bench_mp_pool | 0.061876882376964204 | s | 越小越好 |
| bench_thread_pool | 0.0007947029880597256 | s | 越小越好 |
| bpe_tokeniser | 4.051259733445477 | s | 越小越好 |
| chameleon | 0.010489969779882813 | s | 越小越好 |
| chaos | 0.04811691310897004 | s | 越小越好 |
| comprehensions | 1.4071717650665505e-05 | s | 越小越好 |
| connected_components | 0.3574193399399519 | s | 越小越好 |
| coroutines | 0.021807457313116174 | s | 越小越好 |
| coverage | 0.07248015474760905 | s | 越小越好 |
| create_gc_cycles | 0.002573873562141671 | s | 越小越好 |
| crypto_pyaes | 0.0647607010032516 | s | 越小越好 |
| dask | 0.4333394640125334 | s | 越小越好 |
| deepcopy | 0.00019598488830752103 | s | 越小越好 |
| deepcopy_memo | 2.272719470397533e-05 | s | 越小越好 |
| deepcopy_reduce | 2.0427839277914472e-06 | s | 越小越好 |
| deltablue | 0.0027118121333842282 | s | 越小越好 |
| django_template | 0.027401548868510872 | s | 越小越好 |
| docutils | 2.0245071420213208 | s | 越小越好 |
| dulwich_log | 0.03164835700590629 | s | 越小越好 |
| fannkuch | 0.3274727009702474 | s | 越小越好 |
| float | 0.059805445722304285 | s | 越小越好 |
| gc_traversal | 0.005134519216881017 | s | 越小越好 |
| generators | 0.029684901994187385 | s | 越小越好 |
| genshi_text | 0.01804660399648128 | s | 越小越好 |
| genshi_xml | 0.038167538252309896 | s | 越小越好 |
| go | 0.09231059497687966 | s | 越小越好 |
| hexiom | 0.004924915032461286 | s | 越小越好 |
| html5lib | 0.03868510661413893 | s | 越小越好 |
| json_dumps | 0.0081258349964628 | s | 越小越好 |
| json_loads | 2.1349592782371473e-05 | s | 越小越好 |
| k_core | 1.7666139295324683 | s | 越小越好 |
| logging_format | 4.797330311134828e-06 | s | 越小越好 |
| logging_silent | 9.050374107921755e-08 | s | 越小越好 |
| logging_simple | 4.426012365854603e-06 | s | 越小越好 |
| mako | 0.008889273030945333 | s | 越小越好 |
| many_optionals | 0.0005977153357434872 | s | 越小越好 |
| mdp | 1.0212539430358447 | s | 越小越好 |
| meteor_contest | 0.08785069501027465 | s | 越小越好 |
| nbody | 0.08822726900689304 | s | 越小越好 |
| nqueens | 0.06916902551893145 | s | 越小越好 |
| pathlib | 0.011870372312841937 | s | 越小越好 |
| pickle | 8.694950022913871e-06 | s | 越小越好 |
| pickle_dict | 2.397055557139538e-05 | s | 越小越好 |
| pickle_list | 3.3590568619956684e-06 | s | 越小越好 |
| pickle_pure_python | 0.0002448201320476073 | s | 越小越好 |
| pidigits | 0.21680161100812256 | s | 越小越好 |
| pprint_pformat | 1.1088488714885898 | s | 越小越好 |
| pprint_safe_repr | 0.5443333420553245 | s | 越小越好 |
| pyflate | 0.3760745970066637 | s | 越小越好 |
| python_startup | 0.009612198093236657 | s | 越小越好 |
| python_startup_no_site | 0.006399149875505827 | s | 越小越好 |
| raytrace | 0.22393196198390797 | s | 越小越好 |
| regex_compile | 0.08439477425417863 | s | 越小越好 |
| regex_dna | 0.14932806900469586 | s | 越小越好 |
| regex_effbot | 0.0023278928121726493 | s | 越小越好 |
| regex_v8 | 0.01867232993390644 | s | 越小越好 |
| richards | 0.03761904138082173 | s | 越小越好 |
| richards_super | 0.04200067024794407 | s | 越小越好 |
| scimark_fft | 0.2697407819214277 | s | 越小越好 |
| scimark_lu | 0.09985516950837336 | s | 越小越好 |
| scimark_monte_carlo | 0.054324895987519994 | s | 越小越好 |
| scimark_sor | 0.0962648815184366 | s | 越小越好 |
| scimark_sparse_mat_mult | 0.004347775438873214 | s | 越小越好 |
| shortest_path | 0.3854117704904638 | s | 越小越好 |
| spectral_norm | 0.09228373746736906 | s | 越小越好 |
| sphinx | 0.7746350474772044 | s | 越小越好 |
| sqlalchemy_declarative | 0.09350330373854376 | s | 越小越好 |
| sqlalchemy_imperative | 0.009603726273780921 | s | 越小越好 |
| sqlglot_v2_normalize | 0.08210992946987972 | s | 越小越好 |
| sqlglot_v2_optimize | 0.04125493661558721 | s | 越小越好 |
| sqlglot_v2_parse | 0.0009621518343010393 | s | 越小越好 |
| sqlglot_v2_transpile | 0.0012065936844010139 | s | 越小越好 |
| sqlite_synth | 1.6721035080990987e-06 | s | 越小越好 |
| subparsers | 0.007938161248603137 | s | 越小越好 |
| sympy_expand | 0.31025928497547284 | s | 越小越好 |
| sympy_integrate | 0.014727520559972618 | s | 越小越好 |
| sympy_str | 0.1832324790302664 | s | 越小越好 |
| sympy_sum | 0.09905314448405989 | s | 越小越好 |
| telco | 0.005743101643020054 | s | 越小越好 |
| tomli_loads | 1.7028343639685772 | s | 越小越好 |
| tornado_http | 0.08618806322920136 | s | 越小越好 |
| typing_runtime_protocols | 0.0001291043486730814 | s | 越小越好 |
| unpack_sequence | 3.474166595296424e-08 | s | 越小越好 |
| unpickle | 1.1618124364076721e-05 | s | 越小越好 |
| unpickle_list | 4.783361706017786e-06 | s | 越小越好 |
| unpickle_pure_python | 0.00017324861173619868 | s | 越小越好 |
| xdsl_constant_fold | 0.03001821000361815 | s | 越小越好 |
| xml_etree_generate | 0.06759253900963813 | s | 越小越好 |
| xml_etree_iterparse | 0.08129707726766355 | s | 越小越好 |
| xml_etree_parse | 0.12308210448827595 | s | 越小越好 |
| xml_etree_process | 0.04831001137790736 | s | 越小越好 |


### x86_64 · base 变体

- 运行：`42476884540-1`（结果目录时间 2026-11-08 21:34:43 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42476884540（attempt 1）
- 版本记录时间：`2026-11-08T11:45:08Z`
- 版本：请求 `3.14.3` / 实际 `3.14.3`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：pyperformance 1.13.0
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/python/3.14.3/2026-11-08-21-34-43_42476884540-1/x86_64/normalized_result.json）

指标总数：112 项（全部列出，无截断）

#### 其他指标

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| 2to3 | 0.19296766724437475 | s | 越小越好 |
| async_generators | 0.2781244767829776 | s | 越小越好 |
| async_tree_cpu_io_mixed | 0.40471122204326093 | s | 越小越好 |
| async_tree_cpu_io_mixed_tg | 0.3907469704281539 | s | 越小越好 |
| async_tree_eager | 0.08429199305828661 | s | 越小越好 |
| async_tree_eager_cpu_io_mixed | 0.3169507042039186 | s | 越小越好 |
| async_tree_eager_cpu_io_mixed_tg | 0.36584706068970263 | s | 越小越好 |
| async_tree_eager_io | 0.46808727108873427 | s | 越小越好 |
| async_tree_eager_io_tg | 0.48761519859544933 | s | 越小越好 |
| async_tree_eager_memoization | 0.17318628844805062 | s | 越小越好 |
| async_tree_eager_memoization_tg | 0.21983544318936765 | s | 越小越好 |
| async_tree_eager_tg | 0.16303750942461193 | s | 越小越好 |
| async_tree_io | 0.46604437357746065 | s | 越小越好 |
| async_tree_io_tg | 0.4652319187298417 | s | 越小越好 |
| async_tree_memoization | 0.24386226432397962 | s | 越小越好 |
| async_tree_memoization_tg | 0.24636126402765512 | s | 越小越好 |
| async_tree_none | 0.20587051240727305 | s | 越小越好 |
| async_tree_none_tg | 0.20473597408272326 | s | 越小越好 |
| asyncio_tcp | 0.29610113985836506 | s | 越小越好 |
| asyncio_tcp_ssl | 1.1490519817452878 | s | 越小越好 |
| asyncio_websockets | 0.5134881029371172 | s | 越小越好 |
| bench_mp_pool | 0.007802194493706338 | s | 越小越好 |
| bench_thread_pool | 0.0010211215776507743 | s | 越小越好 |
| bpe_tokeniser | 3.1219022704754025 | s | 越小越好 |
| chameleon | 0.010349745411076583 | s | 越小越好 |
| chaos | 0.0400394934695214 | s | 越小越好 |
| comprehensions | 1.1905914860221856e-05 | s | 越小越好 |
| connected_components | 0.35882520861923695 | s | 越小越好 |
| coroutines | 0.017048052774043754 | s | 越小越好 |
| coverage | 0.05504027788992971 | s | 越小越好 |
| create_gc_cycles | 0.0017766362507245503 | s | 越小越好 |
| crypto_pyaes | 0.051510131801478565 | s | 越小越好 |
| dask | 0.501984401838854 | s | 越小越好 |
| deepcopy | 0.0001923569184327789 | s | 越小越好 |
| deepcopy_memo | 2.1812530178522138e-05 | s | 越小越好 |
| deepcopy_reduce | 2.0924938688438033e-06 | s | 越小越好 |
| deltablue | 0.0023706579704594333 | s | 越小越好 |
| django_template | 0.026289228990208358 | s | 越小越好 |
| docutils | 1.87638269062154 | s | 越小越好 |
| dulwich_log | 0.033006743353325874 | s | 越小越好 |
| fannkuch | 0.27051457529887557 | s | 越小越好 |
| float | 0.04910399252548814 | s | 越小越好 |
| gc_traversal | 0.004590546850522514 | s | 越小越好 |
| generators | 0.0219909762381576 | s | 越小越好 |
| genshi_text | 0.017007633607136086 | s | 越小越好 |
| genshi_xml | 0.0389839667477645 | s | 越小越好 |
| go | 0.08463694446254522 | s | 越小越好 |
| hexiom | 0.004256860549503472 | s | 越小越好 |
| html5lib | 0.038384074810892344 | s | 越小越好 |
| json_dumps | 0.0075632619264069945 | s | 越小越好 |
| json_loads | 1.7412063721167213e-05 | s | 越小越好 |
| k_core | 1.7342632480431348 | s | 越小越好 |
| logging_format | 5.0115841986553274e-06 | s | 越小越好 |
| logging_silent | 7.524671197245425e-08 | s | 越小越好 |
| logging_simple | 4.5734186301160665e-06 | s | 越小越好 |
| mako | 0.008900666623958386 | s | 越小越好 |
| many_optionals | 0.000620870191596623 | s | 越小越好 |
| mdp | 0.8877324927598238 | s | 越小越好 |
| meteor_contest | 0.07899854308925569 | s | 越小越好 |
| nbody | 0.08135314378887415 | s | 越小越好 |
| nqueens | 0.060374669497832656 | s | 越小越好 |
| pathlib | 0.01636653472087346 | s | 越小越好 |
| pickle | 8.520645280896133e-06 | s | 越小越好 |
| pickle_dict | 2.152230504179897e-05 | s | 越小越好 |
| pickle_list | 3.034470643115128e-06 | s | 越小越好 |
| pickle_pure_python | 0.00022345472607412375 | s | 越小越好 |
| pidigits | 0.16739979293197393 | s | 越小越好 |
| pprint_pformat | 1.0952557679265738 | s | 越小越好 |
| pprint_safe_repr | 0.5400276030413806 | s | 越小越好 |
| pyflate | 0.3264338271692395 | s | 越小越好 |
| python_startup | 0.009210504562361166 | s | 越小越好 |
| python_startup_no_site | 0.00604462661431171 | s | 越小越好 |
| raytrace | 0.18870233441703022 | s | 越小越好 |
| regex_compile | 0.07692178257275373 | s | 越小越好 |
| regex_dna | 0.13609630661085248 | s | 越小越好 |
| regex_effbot | 0.0022755594400223345 | s | 越小越好 |
| regex_v8 | 0.017908831679960713 | s | 越小越好 |
| richards | 0.030984134878963232 | s | 越小越好 |
| richards_super | 0.035045813012402505 | s | 越小越好 |
| scimark_fft | 0.25580171635374427 | s | 越小越好 |
| scimark_lu | 0.08032395446207374 | s | 越小越好 |
| scimark_monte_carlo | 0.049770279321819544 | s | 越小越好 |
| scimark_sor | 0.08768373040948063 | s | 越小越好 |
| scimark_sparse_mat_mult | 0.004098417528439313 | s | 越小越好 |
| shortest_path | 0.3716205982491374 | s | 越小越好 |
| spectral_norm | 0.07964522612746805 | s | 越小越好 |
| sphinx | 0.7098380231764168 | s | 越小越好 |
| sqlalchemy_declarative | 0.08180207875557244 | s | 越小越好 |
| sqlalchemy_imperative | 0.00828852791164536 | s | 越小越好 |
| sqlglot_v2_normalize | 0.07625406770966947 | s | 越小越好 |
| sqlglot_v2_optimize | 0.03676193201681599 | s | 越小越好 |
| sqlglot_v2_parse | 0.0009051716260728426 | s | 越小越好 |
| sqlglot_v2_transpile | 0.0011297361434117192 | s | 越小越好 |
| sqlite_synth | 1.7861973553578991e-06 | s | 越小越好 |
| subparsers | 0.007506949259550311 | s | 越小越好 |
| sympy_expand | 0.2872435029130429 | s | 越小越好 |
| sympy_integrate | 0.013427072379272431 | s | 越小越好 |
| sympy_str | 0.1651413287036121 | s | 越小越好 |
| sympy_sum | 0.0899456349434331 | s | 越小越好 |
| telco | 0.005808172434626613 | s | 越小越好 |
| tomli_loads | 1.5766534539870918 | s | 越小越好 |
| tornado_http | 0.0931722124805674 | s | 越小越好 |
| typing_runtime_protocols | 0.00011760535153371166 | s | 越小越好 |
| unpack_sequence | 3.6740383961841874e-08 | s | 越小越好 |
| unpickle | 1.0172441761824302e-05 | s | 越小越好 |
| unpickle_list | 3.5944961553013855e-06 | s | 越小越好 |
| unpickle_pure_python | 0.00015908503446553367 | s | 越小越好 |
| xdsl_constant_fold | 0.02680119499564171 | s | 越小越好 |
| xml_etree_generate | 0.06055435771122575 | s | 越小越好 |
| xml_etree_iterparse | 0.062178172753192484 | s | 越小越好 |
| xml_etree_parse | 0.09968035807833076 | s | 越小越好 |
| xml_etree_process | 0.04362074920209125 | s | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

