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
