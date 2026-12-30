# NumPy 2.4.3 调优版（optimized，鲲鹏优化 `master` 分支）

本文件只描述 `optimized` 变体：被测软件是 GitCode `boostkit/numpy` 仓库 **`master` 分支**上的
鲲鹏优化版 NumPy 2.4.3，测量的是构建时解析出的分支尖端 `HEAD`。与基础版的差异只在构建：
被测源码换成 `master` 尖端，并让 ASV 在测量阶段自行构建该提交；容器、CPython 3.14.10、
asv 0.6.4、1256 条聚合 ASV 用例、1 预热 + 5 样本的采样协议、严格解析器与指标定义全部共用。
基础版（`base`）的容器、构建、数据、命令与指标见主 [README.md](README.md)。

适用架构：`aarch64` 与 `x86_64` 都可以跑，脚本不按架构裁剪源码；`EXPECTED_ARCH` 必须与
runner 的 `uname -m` 一致（否则构建阶段返回 20），容器镜像的架构校验只接受
`x86_64`/`amd64` 与 `aarch64`/`arm64`。Blue 工作流在 `architecture=all` 时会分别跑
aarch64 与 x86_64 两条线，两条线都使用 `variant=optimized`。

## 调优输入与来源

| 项 | 取值 |
| --- | --- |
| 仓库 | `https://gitcode.com/boostkit/numpy.git`（`NUMPY_REPOSITORY`） |
| 分支 | `master`（`NUMPY_OPTIMIZED_BRANCH`） |
| 被测提交 | 构建时 `master` 尖端 `HEAD`，**不钉死任何 commit**；commit 与 tree 由 build 阶段解析并记录 |
| 提交范围 | `HEAD~1..HEAD`（`NUMPY_OPTIMIZED_RANGE`）；`git rev-list --first-parent` 只选中 `HEAD`，`HEAD~1` 仅作 range 的排除端 |
| 父提交 | `HEAD~1^{commit}` 与 `HEAD~1^{tree}` 必须可解析，否则构建返回 30 |
| 补丁 | **无补丁文件，也无补丁 SHA-256**：鲲鹏优化就在 `master` 源码里，不存在"把补丁打到 `289c872f`"的步骤 |
| 优化内容 | `master` 源码自带的鲲鹏优化（源码内 NEON/Highway 等）；KML FFT 后端默认不启用（需要 HPCKit/KML 库），FFT 走 pocketfft |
| 离线目录 | 无：源码克隆走 gitcode，submodule 与 ASV 侧依赖需要 github.com 与 PyPI（或其镜像） |
| 来源记录 | `${PERF_WORK_DIR}/numpy-source.txt`：`branch` / `head` / `head_tree` / `parent` / `parent_tree` / `range` |
| 用例套件 | 与基础版同一颗钉子：main@`95422b2`（`benchmarks` tree `b76e6b454f70b2ceb13b7cfe8a22bce57717ac3f`），逐字节 vendor，并由 `asv_bench/manifest.sha256` 在每个 stage 校验 |
| 解释器 | CPython 3.14.10 官方源码，sha256 `9e4996c19ae5a3df31f10c37723661f71d3455d73bd005f79df7098e5cc13192`，31671453 字节（与基础版相同） |
| 测量工具 | asv 0.6.4，`requirements.lock` 全量钉住（与基础版相同） |

来源核实方式：构建阶段 `git clone --branch master` 后用
`git rev-parse --abbrev-ref HEAD` 校验分支必须等于 `master`（否则 30），再解析 `HEAD` 与
`HEAD~1` 的 commit/tree，把六个值写入 `numpy-source.txt`，同一组值同时写入
`build_variant.json`（`commit` / `tree` / `branch` / `parent_commit` / `parent_tree` /
`commit_range`）。后续 start/test 阶段不再猜提交，而是用 `numpy_load_expected_source`
从记录里读回；记录缺失或记录的 branch 不是 `master` 都直接返回 30。

测量窗口的镜像依赖：源码克隆走 gitcode；submodule 初始化走 github.com（先做 25 s 可达性
探测，再按 `gh-proxy` → `ghfast` 顺序重写 URL）；ASV 建环境、装构建依赖与隔离构建走 PyPI
（`NUMPY_PIP_INDEXES` 里的三个镜像）。优化版不像基础版那样零网络。

## 构建（容器内实际命令）

所有命令都经 `numpy_container_exec*` 包装成 `docker exec`：容器名
`boostkit-numpy-<arch>-<run-id>`，包装额外注入 `HOME=${PERF_WORK_DIR}/home`、`TMPDIR`、
`PERF_RUN_ID`，`_root` 变体加 `--user 0`，`_at` 变体加 `--workdir`。下面的命令是等价形态。

**1. 工具链（`numpy_install_container_packages`）**

```bash
docker exec --user 0 boostkit-numpy-<arch>-<run-id> \
    dnf install -y --setopt=install_weak_deps=False --setopt=keepcache=True \
    --setopt=tsflags=noscripts \
    gcc gcc-c++ make binutils patch diffutils findutils which file \
    zlib-devel libffi-devel openssl-devel bzip2-devel xz-devel sqlite-devel \
    ncurses-devel readline-devel gdbm-devel libuuid-devel \
    openblas-devel pkgconf-pkg-config \
    git-core curl tar gzip ca-certificates coreutils        # 共 27 个包
docker exec --user 0 boostkit-numpy-<arch>-<run-id> ldconfig
```

随后检查 `gcc`/`g++`/`make`/`git` 存在、`gcc --version`、`git --version`、
`pkg-config --modversion openblas`，并**编译并链接**一个调用 `CblasRowMajor` 的小程序，证明
跳过 rpm scriptlet 后工具链仍可用。任一步失败返回 30。

**2. CPython 3.14.10（`numpy_acquire_cpython_source` / `numpy_build_cpython_runtime`）**

```bash
docker exec ... curl -fSL --retry 3 --connect-timeout 30 --max-time 900 \
    -o Python-3.14.10.tgz.part <huaweicloud|aliyun|python.org>
docker exec ... sha256sum Python-3.14.10.tgz      # 必须 9e4996c1…，且 31671453 字节
docker exec --workdir ${PERF_WORK_DIR}/cpython-build \
    .../cpython-source/Python-3.14.10/configure \
    --prefix=${PERF_WORK_DIR}/cpython-install --with-ensurepip=install --enable-optimizations
docker exec --workdir ${PERF_WORK_DIR}/cpython-build ... make -j$(nproc)
docker exec --workdir ${PERF_WORK_DIR}/cpython-build ... make install
```

安装后校验 `bin/python3` 报告 3.14.10，并能 import `zlib ssl ctypes bz2 lzma sqlite3 venv
ensurepip`。任一步失败 30；已存在同版本 `cpython-install/bin/python3` 时复用。

**3. 测量 venv（`numpy_create_measurement_venv`）**

```bash
docker exec ... ${PYTHON_BIN} -m venv ${PERF_WORK_DIR}/numpy-venv
docker exec ... ${VENV_PY} -m ensurepip --upgrade --default-pip   # 仅在 pip 缺失时
docker exec ... ${VENV_PY} -m pip install --no-cache-dir --retries 3 --timeout 60 \
    --index-url <第一个可用镜像> --trusted-host <host> -r requirements.lock
docker exec ... ${VENV_DIR}/bin/asv --version     # 必须 0.6.4
```

三个 PyPI 镜像按序尝试，全部失败返回 30。

**4. 克隆 `master` 并记录被测提交（`numpy_clone_optimized` / `numpy_write_source_record`）**

```bash
docker exec ... git clone --branch master \
    https://gitcode.com/boostkit/numpy.git ${PERF_WORK_DIR}/src/numpy
docker exec ... git -C ${PERF_WORK_DIR}/src/numpy rev-parse --abbrev-ref HEAD    # master
docker exec ... git -C ${PERF_WORK_DIR}/src/numpy rev-parse HEAD
docker exec ... git -C ${PERF_WORK_DIR}/src/numpy rev-parse 'HEAD^{tree}'
docker exec ... git -C ${PERF_WORK_DIR}/src/numpy rev-parse 'HEAD~1^{commit}'
docker exec ... git -C ${PERF_WORK_DIR}/src/numpy rev-parse 'HEAD~1^{tree}'
```

分支不是 `master`、或 `HEAD~1` 不存在都返回 30。六个值由宿主侧写入
`${PERF_WORK_DIR}/numpy-source.txt`（该目录与容器共享）。已有 `.git` 时复用 checkout，但仍
重新校验分支并重新解析提交。

**5. submodule（`numpy_init_submodules`）**

需要 6 个路径：`numpy/_core/src/common/pythoncapi-compat`、`numpy/_core/src/highway`、
`numpy/fft/pocketfft`、`vendored-meson/meson`、`numpy/_core/src/npysort/x86-simd-sort`、
`numpy/_core/src/umath/svml`。全部存在时跳过，否则：

```bash
docker exec ... timeout 25 git ls-remote --heads https://github.com/numpy/meson.git
docker exec ... git -C ${PERF_WORK_DIR}/src/numpy \
    -c url.<mirror>.insteadOf=https://github.com/ \
    submodule update --init --depth 1 -- <submodule>
```

mirror 顺序：直连 → `https://gh-proxy.com/https://github.com/` →
`https://ghfast.top/https://github.com/`。全部失败返回 30。后两个 submodule 在 aarch64 上
不参与编译，但 numpy 的 `license-files` 要求其 LICENSE 文件存在，所以仍要初始化。

**6. 构建并安装 wheel（`numpy_build_wheel` / `numpy_install_wheel`）**

```bash
docker exec --workdir ${PERF_WORK_DIR}/src/numpy \
    env PATH=${VENV_DIR}/bin:/usr/local/bin:/usr/bin:/bin \
    ${VENV_PY} -m build --wheel --no-isolation --outdir ${PERF_WORK_DIR}/wheelhouse/numpy .
docker exec ... ${VENV_PY} -m pip install --no-cache-dir --no-deps \
    --force-reinstall <wheel>
docker exec --workdir ${PERF_WORK_DIR} ... -c 'import numpy; print(numpy.__version__)'
```

导入结果必须是 `2.4.3`，否则 30。wheel 的 sha256 与字节数记录进 `build_variant.json`。
这个 wheel 只证明"分支尖端可构建、可导入"；真正被测量的提交由 test 阶段的 ASV 自己构建。

**7. 套件、ASV 机器与 ASV 侧准备**

```bash
docker exec ... sha256sum -c manifest.sha256 --quiet      # 在 ${PERF_WORK_DIR}/asv_bench
docker exec --workdir ${PERF_WORK_DIR}/asv_bench \
    env <NUMPY_MEASUREMENT_ENV> HOME=${PERF_WORK_DIR}/home ${ASV_BIN} machine --yes
docker exec --user 0 ... install -m 0755 ${VENV_DIR}/bin/patchelf /usr/local/bin/patchelf
docker exec --user 0 ... install -m 0755 ${VENV_DIR}/bin/ninja    /usr/local/bin/ninja
docker exec ... env HOME=${PERF_WORK_DIR}/home \
    git config --global protocol.file.allow always
docker exec ... env HOME=${PERF_WORK_DIR}/home \
    git config --global --replace-all url.<mirror>.insteadOf https://github.com/
```

- `patchelf` 与 `ninja` 必须在测量 venv 里存在，再装到 `/usr/local/bin`：ASV 按
  `asv.conf.json` 的 `build_command`（`python -m build --wheel`）做**隔离**构建，
  meson-python 需要 PATH 上有这两个可执行文件。
- git 配置供 ASV 在被测提交的 checkout 里递归初始化 submodule；github 直连不可达时先探测
  可用 mirror，一个都没有则返回 30。
- `asv machine --yes` 必须写出 `${PERF_WORK_DIR}/home/.asv-machine.json`，否则 30。

**8. 运行期版本与 `build_variant.json`**

- `runtime-versions.json`：Python / 平台 / 关键包版本 / gcc / openblas。
- `build_variant.json` 字段：`software`、`version`、`variant`、`architecture`、`run_id`、
  `commit`、`tree`、`branch`、`parent_commit`、`parent_tree`、`commit_range`、
  `suite_commit`、`suite_tree`、`container_image`、`python`、`python_sha256`、`asv`、
  `wheel`、`wheel_sha256`、`wheel_bytes`、`toolchain`，以及
  `parameters`（`variant` / `commit` / `commit_range` / `parent_commit` / `suite_commit` /
  `python` / `asv` / `reps` / `warmups`）。
- `actual-version.txt` 写入 `2.4.3`。

失败语义：以上任一步失败返回 30；`dispatch.sh` 在 builder 返回后再检查
`${RESULTS_DIR}/build_variant.json` 是否存在且非空，缺失同样返回 30。失败的构建不会写入
新的 `build_variant.json`，也不会回退到基础版。其它返回码：非法变体 10、
`EXPECTED_ARCH` 与 runner 不一致 20、容器启动或复用冲突 40、stop 删除失败 60。

## 生效检查

脚本能判定的证据，按阶段列出：

1. **分支**：`git rev-parse --abbrev-ref HEAD` 必须等于 `master`（否则 30）。
2. **提交身份**：`HEAD` / `head_tree` / `HEAD~1` 被解析并写入 `numpy-source.txt` 与
   `build_variant.json`；start 与 test 的 `numpy_verify_runtime_payload` 重新读取容器内
   checkout 的 commit 与 tree，必须与记录**逐字相等**（否则 30）。
3. **版本**：测量 venv 里 `numpy.__version__ == 2.4.3`，CPython == 3.14.10（否则 30）。
4. **套件**：`asv_bench/manifest.sha256` 在 build/start/test 都校验通过（否则 30），1256 条
   id 全部可解析（`runs/expected.json`）。
5. **测量绑定**：test 阶段 `asv run HEAD~1..HEAD` 完成后，必须在 `asv_bench/results` 找到
   `<HEAD 前 8 位>-*.json`（否则 50）；宿主解析器要求结果里的 `commit_hash` 等于构建阶段
   记录的 `HEAD`（经 `NUMPY_EXPECTED_COMMIT` 传入，否则 50），不满足就不写 `results.json`。
6. **结果留档**：`results.json` 写入 `branch`、`parent_commit`、`commit_range`；
   `build_variant.json` 同时记录同一组来源。

明确**不做**的检查：

- 没有符号表、`objdump`、指令级或功能探针检查，也不检查 KML FFT 后端是否启用；脚本不假设
  某个具体优化函数被调用。
- 因此"编译成功"本身不算生效证据。本用例可判定的"生效"是：**被测量结果的 `commit_hash`
  就是 `master` 尖端 `HEAD`，且该提交的源码就是构建阶段校验过的那棵树**。至于该 HEAD 里
  包含哪些鲲鹏优化，不在本用例的自动检查范围内（脚本不做逐函数或指令级判定）。
- build 阶段自建的 wheel 不是被测量的产物：ASV 在 test 阶段会按 `asv.conf.json` 重新构建
  被测 HEAD，两者不是同一个构建产物。

## 运行

框架（每个 stage 都要显式带 `PERF_VARIANT=optimized`，否则默认 `base`）：

```bash
PERF_VARIANT=optimized python3 framework/run_case.py --case software/BaseLibsAndAcceleration/numpy/case.yaml \
    --version 2.4.3 --architecture aarch64 --run-id opt-arm-1 --stage build
# start / test / stop / finalize 同理；x86_64 把 --architecture 换成 x86_64
```

独立入口（没有 `--variant` 参数，变体只由环境变量选择）：

```bash
PERF_VARIANT=optimized ./software/BaseLibsAndAcceleration/numpy/numpy_test.sh
PERF_VARIANT=optimized PERF_REPS=1 ./software/BaseLibsAndAcceleration/numpy/numpy_test.sh   # 冒烟
```

测量阶段容器内的实际命令（`<numpy_asv_env>` 即 `numpy_asv_env` 输出的环境，已去掉代理封堵
并带上 pip 镜像）：

```bash
docker exec --workdir ${PERF_WORK_DIR}/asv_bench env <numpy_asv_env> \
    ${ASV_BIN} run HEAD~1..HEAD --config asv.conf.json --no-pull \
    --record-samples -a rounds=1 -a repeat=6 <每条 id 一个 -b 精确正则>
```

start 阶段会先用 `asv run --python=same --set-commit-hash <HEAD> --no-pull --quick -b
<第一条正则>` 做一次 discovery（结果随后删除，只保留 `benchmarks.json`），test 阶段才跑
上面这条完整测量。

结果目录：

- 默认 `software/BaseLibsAndAcceleration/numpy/results/2.4.3/optimized/<run-id>`（`configure_runtime_paths` 在
  optimized 变体下自动插入 `optimized/`）；独立入口用 `--results-dir` 时以传入值为准。
- 产物：`build_variant.json`、`results.json`、`runs/`、`asv/results/`、`asv/html/` 与
  build 阶段日志 `build/`；工作目录里另有 `numpy-source.txt`。
- `update_baseline` 必须为 false：工作流在输入校验与发布两处都拒绝
  `variant=optimized && update_baseline`，`prepare_result_history.py` 的
  `--variant optimized` 与 `update_baseline` 同用也直接报错；optimized 结果只落在
  `optimized/` 下，不修改基础版 `baseline.json`。
- 不要与 base 混跑：结果目录分离；历史入库要求记录里的 variant 与请求一致；跨架构对比要求
  两侧 `parameters` 完全相同（`parameters` 里含 variant，所以 base 与 optimized 不会被配成
  一对）。

Blue 工作流：`software=numpy`、`version=2.4.3`、`architecture=all`、`variant=optimized`、
`update_baseline=false`；runner 上的容器必须能访问 PyPI 与 GitHub 镜像。

## 结果与比较口径

- 指标与主 README 完全一致：1256 条聚合用例，每条"单次调用耗时（s）"、
  `lower_is_better`、`group` = "模块.类"；1 预热 + 5 有效样本（`repeat=6`、`rounds=1`），
  解析器丢弃第 1 个样本、其余取中位数。
- 输出：`results.json`（指标文档，含 `variant=optimized`、`commit`、`branch`、
  `parent_commit`、`commit_range`）、`runs/`（`asv-results.json`、`asv-benchmarks.json`、
  `asv-machine.json`、`samples.json`、`asv-run.log`、`asv-show.txt`、`expected.json`）、
  `asv/results`、`asv/html`；构建阶段的 `build_variant.json` 记录同一组来源。
- 父提交结果：`HEAD~1` 只是 range 的排除端，正常不会有它的测量。若 ASV 的
  `asv_bench/results` 里恰好存在 `<parent 前 8 位>-*.json`，会复制为 `runs/asv-results-parent.json` 并生成
  `runs/asv-show-parent.txt`，但**不进入** `results.json`。需要父提交数值就另跑一次
  `asv run HEAD~2..HEAD~1`，或直接用基础版。
- 比较口径：框架只生成**跨架构**对比（x86_64 vs aarch64，且两侧 `parameters` 必须相同），
  因此 optimized 的对比对象是 x86_64 optimized 与 aarch64 optimized；**不生成**同架构
  base→optimized 的前后对照，base 与 optimized 在结果树上分开存放。
- 跨 run 比较时以 `build_variant.json` / `numpy-source.txt` 记录的 commit 为准：`master`
  尖端会前进，不同时间、相同 run-id 的 HEAD 可能不同，不要按 run-id 对齐。

## 与基础版的差异 / 不变项

差异只在构建与激活：

1. 被测源码：`master` 尖端（不钉 commit）对基础版的 `289c872f`。
2. build 阶段多出：`master` 克隆与 `HEAD`/`HEAD~1` 解析、来源记录；把 `patchelf` 与 `ninja`
   装到 `/usr/local/bin`；容器 git 的 `protocol.file.allow=always` 与 GitHub 镜像配置。
3. test 阶段：不用 `--python=same`，改为 `asv run HEAD~1..HEAD --no-pull`，由 ASV 为被测
   提交建环境并按 `asv.conf.json` 构建；`numpy_asv_env` 对 optimized 去掉
   `http(s)_proxy` 封堵并导出 `PIP_INDEX_URL` / `PIP_EXTRA_INDEX_URL` /
   `PIP_TRUSTED_HOST`（基础版保留代理黑洞、不导出 pip 镜像）。
4. 测量窗口需要网络：ASV 建环境、装构建依赖、隔离构建 NumPy 都在窗口内。
5. 容器内会构建两次 NumPy：build 阶段的 HEAD wheel + ASV 对 HEAD 的隔离构建。
6. 结果默认落 `optimized/` 子目录；基础版结果路径不变。

不变项：容器镜像与启动参数（`--network=host`、`--ulimit nofile=…`）、CPython 3.14.10、
27 个系统包、asv 0.6.4 与 `requirements.lock`、聚合套件与 manifest、1256 条 id、采样协议、
严格解析器、指标定义、stop 清理逻辑；不修改 OS/BIOS（不写 `sysctl` / `/proc/sys` / `/sys`，
不改 governor、THP、hugepage、tuned，不碰 BIOS/MSR）。

## 已知限制

- 测量窗口不再零网络：容器必须能访问 PyPI 与 GitHub（或其镜像）；网络不通直接失败
  （构建 30、测量 50），不静默降级。
- 单次 run 明显长于基础版：容器内两次 NumPy 构建 + ASV 建环境，300 min 上限内余量更小；
  aarch64 首次运行建议观察一次耗时。
- 默认不启用 KML FFT 后端（需要 HPCKit/KML 库），FFT 走 pocketfft；如需 KML，要另行准备
  KML 库并显式传 `-Dfft-backend=kml -Dfft-include-dir=... -Dfft-lib-dir=...`，脚本不提供
  这个开关。
- `master` 尖端随时间变化；跨 run 对比以记录 commit 为准。
- 没有符号 / `objdump` / 功能探针，也没有按架构的指令检查；"编译成功"不等于生效，生效的
  硬证据是记录的 HEAD 身份与结果里的 `commit_hash`。
- 容器镜像架构校验只接受 `x86_64`/`amd64` 与 `aarch64`/`arm64`；`EXPECTED_ARCH` 与 runner
  不一致时 20 失败。
- `master` 没有父提交（`HEAD~1` 不可解析）时构建 30 失败，不存在"退回 base"的分支。
- 若把套件换回 `289c872f`，40 条 `aggregate_950.*` 会让解析失败（与基础版相同）。

## 参考

- 基础版说明：[README.md](README.md)
- 构建实现：[scripts/builders/optimized.sh](scripts/builders/optimized.sh)、
  [scripts/builders/dispatch.sh](scripts/builders/dispatch.sh)
- 公共常量与来源解析：[scripts/common.sh](scripts/common.sh)
- 测量阶段：[scripts/stages/start.sh](scripts/stages/start.sh)、
  [scripts/stages/test.sh](scripts/stages/test.sh)
- 聚合套件来源：[asv_bench/PROVENANCE.md](asv_bench/PROVENANCE.md)
- 用例定义：[case.yaml](case.yaml)
- 上游仓库：<https://gitcode.com/boostkit/numpy.git>（`master` 分支）
