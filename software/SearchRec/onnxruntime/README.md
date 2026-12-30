# ONNX Runtime 1.26.0 性能测试

ONNX Runtime（下称 ORT）1.26.0 官方 CPU 版的**开箱性能用例**：不对 ORT 做任何源码补丁，直接在私有
openEuler 24.03 LTS SP4 容器里安装 PyPI 上钉死的 `onnxruntime==1.26.0`，跑华为《ORT 开箱测试指导》
自带的两张推荐模型（`bst_mmoe`、`wd_dcn`），度量**单次推理延迟**。

- **架构范围**：x86_64（AMD EPYC 9654）与 aarch64（Kunpeng 950）共用同一套脚本、同一份场景矩阵，
  仅 CPU 拓扑不同，映射不写死。
- **容器规格**：16 CPU（16 个物理核，SMT 打开时为 32 个逻辑 CPU）+ 64 GiB 内存。CPU 集合由宿主
  `/sys/devices/system/cpu/*/topology` 与 `os.sched_getaffinity()` 现算后压成 docker 的
  `--cpuset-cpus` 语法（Kunpeng 950 上得到 `0-15,48-63` 形态，9654 上得到 `0-15,192-207` 形态），
  **不写死 CPU 编号**。
- **入口脚本**：`software/SearchRec/onnxruntime/onnxruntime_test.sh`。Framework 六阶段
  （build → start → test → stop）与独立入口调用同一批函数：
  `build_onnxruntime` → `start_onnxruntime_runtime` → `run_onnxruntime_benchmarks` → `stop_onnxruntime_runtime`。
- **变体**：默认 `base`（开箱即用，无调优）。调优版入口位于 `scripts/builders/optimized.sh`，目前
  **尚未实现**，选择 `--variant optimized` 会在构建阶段明确失败（返回 30），不会退回基础版。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| 被测软件 ONNX Runtime | PyPI wheel `onnxruntime==1.26.0`，CPython 3.11、`manylinux_2_27_x86_64.manylinux_2_28_x86_64` / `manylinux_2_27_aarch64.manylinux_2_28_aarch64`，`CPUExecutionProvider` | 容器内 `python3 -m pip install` 装进容器 Python 3.11 的 site-packages |
| 测试工具 harness | 改编自《ORT 开箱测试指导》的 `bench_mark.py` / `run_dense.py`，只用 Python 标准库 + numpy | `${PERF_WORK_DIR}` 只读挂载的用例目录下 `scripts/bench/` |
| 数值依赖 numpy | PyPI wheel `numpy==2.4.6`（cp311，manylinux_2_28） | 同上，容器 Python 3.11 site-packages |
| 解释器 CPython | openEuler 24.03 LTS SP4 仓库自带 `python3` 3.11.6 | 容器内，`dnf install python3 python3-pip` |
| 模型资产 | 《ORT 开箱测试指导》自带：`bst_mmoe.onnx` 154 874 692 B、`wd_dcn.onnx` 587 324 428 B | 优先读公共目录 `/home/runner/software/onnxruntime/packages/models/`，缺失时回退 `${PERF_WORK_DIR}/models/` |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load` |

> 指导书写的 `numpy==2.5.3` 在 PyPI 上不存在（2.x 最新为 2.4.6），本用例钉 2.4.6 并在此处与
> 「已知限制」中同时说明；ORT 版本严格钉 1.26.0，任何其他版本都会被 `onnx_verify_runtime_payload`
> 判为 30 失败。

## ONNX Runtime 获取、构建与容器启动

本用例无需编译 ORT：被测对象就是官方发布的 wheel。构建阶段的实质是「准备一个带钉死版本 ORT 的
私有容器 + 把校验过的模型拷进工作目录」。

### 1. 获取顺序（离线优先）

1. **公共离线目录**（首选）：镜像归档读 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`，
   模型读 `/home/runner/software/onnxruntime/packages/models/`；
2. **本任务缓存**：镜像归档缺失时下载到 `${PERF_WORK_DIR}`（同一 run 内复用），模型缺失时用
   `${PERF_WORK_DIR}/models/` 中上一阶段已校验的副本；
3. **官网下载**：镜像回落到 `repo.openeuler.org`；模型**没有公网下载地址**，第三档不存在，缺失即
   以退出码 30 失败并在日志里点名指导书（绝不静默缩小负载）。

按架构的资产清单（两架构同名，仅镜像归档不同）：

| 资产 | 架构 | 版本 / 校验值 |
|---|---|---|
| `openEuler-docker.x86_64.tar.xz` | x86_64 | 官方归档里的 `.sha256sum` 同目录下载后 `sha256sum -c` 校验，再 `docker load` |
| `openEuler-docker.aarch64.tar.xz` | aarch64 | 同上 |
| `bst_mmoe.onnx` | 共用 | 154 874 692 B，`sha256=5627c9a592184ea95c80e48779aeece99b8f1b15c6ccfa95144546941b245173` |
| `wd_dcn.onnx` | 共用 | 587 324 428 B，`sha256=8633741a56d538bae22e598780dc6017f0bd3ca13c2883974901db3685d7f6ae` |
| `onnxruntime` wheel | 共用 | `onnxruntime==1.26.0`（cp311），由 pip 按本地 Python 标签选对应 manylinux wheel |
| `numpy` wheel | 共用 | `numpy==2.4.6`（cp311），同上 |

### 2. 实际命令形态

以下是构建阶段真正执行的命令行（`${PERF_WORK_DIR}`、`${RESULTS_DIR}` 由 Framework 注入，
`${ONNXRUNTIME_CONTAINER_NAME}` 形如 `boostkit-onnxruntime-<arch>-<run-id>`）：

```bash
# 1) 按宿主拓扑算出 16 核 CPU 集合，写 ${PERF_WORK_DIR}/cpu-topology.json
python3 "${SCRIPT_DIR}/scripts/bench/cpu_selection.py" --cores 16 \
  --json "${PERF_WORK_DIR}/cpu-topology.json"

# 2) 加载镜像（公共目录优先，缺失才下载；校验 SHA-256 后 load）
sha256sum -c "openEuler-docker.${arch}.tar.xz.sha256sum"
xz -dc "openEuler-docker.${arch}.tar.xz" | docker load

# 3) 起私有容器（完整参数见下一节）
docker run --detach --name "${ONNXRUNTIME_CONTAINER_NAME}" ...

# 4) 容器内安装解释器与运行时依赖
docker exec --user 0 "${ONNXRUNTIME_CONTAINER_NAME}" \
  dnf install -y python3 python3-pip tar gzip curl ca-certificates libgomp libstdc++ procps-ng

# 5) 容器内安装钉死版本的 wheel 到工作目录的 pydeps（容器以非 root 用户运行，
#    不写镜像的 site-packages；华为镜像优先，失败再换阿里云镜像）
docker exec "${ONNXRUNTIME_CONTAINER_NAME}" \
  python3 -m pip install --disable-pip-version-check --no-input --no-cache-dir \
  --upgrade --target "${PERF_WORK_DIR}/pydeps" \
  --cache-dir "${PIP_CACHE_DIR}" \
  --index-url https://mirrors.huaweicloud.com/repository/pypi/simple \
  numpy==2.4.6 onnxruntime==1.26.0

# 6) 校验容器内版本（不一致即退出 30）
docker exec -e PYTHONPATH="${PERF_WORK_DIR}/pydeps" "${ONNXRUNTIME_CONTAINER_NAME}" python3 -c \
  'import onnxruntime, numpy; print(onnxruntime.__version__, numpy.__version__)'

# 7) 拷贝并校验两张模型
cp /home/runner/software/onnxruntime/packages/models/bst_mmoe.onnx "${MODELS_DIR}/"
sha256sum "${MODELS_DIR}/bst_mmoe.onnx"
```

### 3. 容器创建（`docker run` 全参数）

```bash
docker run --detach --name "${ONNXRUNTIME_CONTAINER_NAME}" \
  --label "boostkit.onnxruntime.run-id=${PERF_RUN_ID}" \
  --network=host \
  --user "$(id -u):$(id -g)" \
  --ulimit nofile=1048576:1048576 \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount "type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR}${case_dir_mount_suffix}" \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  "${cert_mount[@]}" \
  --cpuset-cpus="${ONNX_CPU_LIST}" \
  --memory=64g \
  "${ONNXRUNTIME_CONTAINER_IMAGE}" sleep infinity
```

- `--cpuset-cpus` / `--memory` 由 `${ONNXRUNTIME_CONTAINER_EXTRA_ARGS[@]}` 注入，取值来自第 1 步的
  拓扑计算结果，所以**不出现固定的 CPU 区间**；`${ONNX_CPU_LIST}` 空值时构建阶段直接失败。
- `--network=host`：容器与宿主机共享网络命名空间；本用例不监听任何端口，端口无需由运行 ID 派生。
- `${cert_mount[@]}` 仅在 `PERF_PROXY` 启用时非空：把宿主 CA 锚点只读挂到
  `/etc/pki/ca-trust/source/anchors/`，随后在容器内以 root 执行 `update-ca-trust extract`。
- 容器内**只改本容器的软件源**：把 `/etc/yum.repos.d/openEuler.repo` 的 `repo.openeuler.org` 换成
  `repo.huaweicloud.com/openeuler` 并注释 `meta` 元数据地址，且在装包之前完成；**不修改宿主机**的
  源、信任库或系统配置，宿主机上不安装 ORT、numpy 或任何测量依赖。

### 4. 宿主职责边界

宿主机只做四件事：跑 Docker daemon、下载/校验镜像归档与模型、注入环境变量、运行严格解析器
（把原始 JSON 汇总成 `results.json`）。与**整机直跑**的差别是：推理进程全部在容器内，宿主机不跑任何
被测负载；容器不限制 NUMA，只限制 16 CPU 与 64 GiB 内存；容器与宿主机共享网络（`--network=host`）。
被测的 ORT、依赖 wheel、测量进程树全部在容器内，容器内 `--cpuset-cpus` 由 docker 对所有子进程
（含 oneTBB 工作线程）生效，因此不需要容器内的 `numactl`（openEuler 24.03 SP4 容器也没有该包）。

- **脚本出处**：`scripts/common.sh`、`scripts/builders/base.sh`

## 数据与运行顺序

两个架构使用同一份场景矩阵（模型 × batch size），共 6 个场景：

| 场景 | 模型 | batch size | 每样本推理次数 | 预热 | 有效样本 |
|---|---|---|---|---|---|
| `bst_mmoe/bs32` | `bst_mmoe.onnx` | 32 | 1000 | 1 次 | 6 次 |
| `bst_mmoe/bs64` | `bst_mmoe.onnx` | 64 | 1000 | 1 次 | 6 次 |
| `bst_mmoe/bs128` | `bst_mmoe.onnx` | 128 | 1000 | 1 次 | 6 次 |
| `wd_dcn/bs32` | `wd_dcn.onnx` | 32 | 1000 | 1 次 | 6 次 |
| `wd_dcn/bs64` | `wd_dcn.onnx` | 64 | 1000 | 1 次 | 6 次 |
| `wd_dcn/bs128` | `wd_dcn.onnx` | 128 | 1000 | 1 次 | 6 次 |

固定测量参数（与指导书一致）：`intra_op_num_threads=32`、`inter_op_num_threads=16`、
`graph_optimization_level=ORT_ENABLE_ALL`、`execution_mode=ORT_PARALLEL`、
`session.intra_op.allow_spinning=0`、`session.inter_op.allow_spinning=0`、随机种子 `42`、
每 50 条推理一批地预生成输入。每样本跑在新的 Python 进程里（新 session、新随机输入），
与 `bench_mark.py` 的行为一致。

运行顺序：

1. **前置检查**：确认 Docker daemon 可用、镜像可加载、容器内 Python 为 3.11、ORT 为 1.26.0、
   两张模型 sha256 正确；任一不满足即以 30 退出，不进入测量。
2. **预热**：每个场景先跑 1 个样本，只写 `runs/<scenario>/warmup1.log`，**不计入结果**。
3. **正式测量**：每场景 6 个样本，样本之间无 sleep；每个样本跑 1000 次推理，只把
   `session.run` 的耗时计入，输入生成在计时窗口之外。
4. **落盘**：每样本写 `runs/<scenario>/rep<i>.log`（完整 stdout/stderr + 命令行）与
   `runs/<scenario>/rep<i>.json`（结构化结果）。
5. **解析**：宿主侧把 6 个场景 × 6 个样本汇总成 `results.json`，重算 median/min/max 并与驱动写入
   的中位数逐位比对。
6. **清理**：stop 阶段按容器名 + `boostkit.onnxruntime.run-id` 标签删除容器；失败时保留
   `${RESULTS_DIR}` 下全部产物与 `${PERF_WORK_DIR}`（便于复跑）。

```bash
# 每个样本实际执行的命令行（容器内、工作目录 = 用例目录）
docker exec \
  -e PYTHONHASHSEED=0 -e LC_ALL=C -e OMP_NUM_THREADS=32 \
  -e http_proxy=http://127.0.0.1:9 -e https_proxy=http://127.0.0.1:9 \
  -e HOME="${PERF_WORK_DIR}/home" ${ONNXRUNTIME_CONTAINER_NAME} \
  python3 "${SCRIPT_DIR}/scripts/bench/run_inference.py" \
    --model-path "${MODELS_DIR}/bst_mmoe.onnx" --model bst_mmoe --batch-size 32 \
    --inferences 1000 --chunk 50 --seed 42 \
    --intra-threads 32 --inter-threads 16

# 解析（宿主机）
python3 "${SCRIPT_DIR}/scripts/results/parse_benchmark.py" \
  "${RESULTS_DIR}/benchmark_onnxruntime.json" "${RESULTS_DIR}/results.json" \
  --reps 6 --version 1.26.0
```

- 两个架构的磁盘需求相同：模型 742 MB + 镜像归档约 45 MB + 每 run 的日志与 JSON < 10 MB。
- 内存需求：容器限 64 GiB；`wd_dcn` 在 batch 128 时占用约十余 GiB，留足余量。
- 失败时保留 `benchmark_onnxruntime.json` 与全部 `runs/`，便于定位是哪个场景的哪一轮异常。

- **脚本出处**：`scripts/stages/test.sh`、`scripts/bench/benchmark.py`

## 指标与产物

| 指标 | 来源 | 单位 | 方向 |
|---|---|---|---|
| `bst_mmoe/bs32` | `runs/bst_mmoe-bs32/rep*.json` 的 `ms_per_inference`，取 6 个样本的中位数 | ms | 越小越好 |
| `bst_mmoe/bs64` | 同上（batch 64） | ms | 越小越好 |
| `bst_mmoe/bs128` | 同上（batch 128） | ms | 越小越好 |
| `wd_dcn/bs32` | `runs/wd_dcn-bs32/rep*.json` 的 `ms_per_inference`，取 6 个样本的中位数 | ms | 越小越好 |
| `wd_dcn/bs64` | 同上（batch 64） | ms | 越小越好 |
| `wd_dcn/bs128` | 同上（batch 128） | ms | 越小越好 |

- **指标总数**：6 项（2 个模型 × 3 个 batch size）；两架构指标名与参数完全一致，可直接配对。
- **分组规则**：`group` = 模型名（`bst_mmoe` / `wd_dcn`），`subgroup` = `batch <n>`，`source_name` =
  `<model>/bs<batch>`；`case.yaml` 的 `metrics.collection` 按 `source_name` 取 `value/unit/direction`。
- **统计量**：中位数（`statistic: median`）；`results.json` 同时保留每个指标的 `samples`（6 个原始样本）、
  `min`、`max`，不重新测量、不补零。
- **单位与方向**：`unit=ms`、`direction=lower_is_better`，与 `case.yaml` 的 `metrics` 一致。

产物清单：

| 产物 | 内容 |
|---|---|
| `benchmark_onnxruntime.json` | 驱动写出的原始 JSON：6 个场景、每个 6 个样本、参数快照、CPU 集合、起止时间 |
| `runs/<model>-bs<batch>/rep<i>.json` | 单样本结构化结果：`ms_per_inference`、`elapsed_s`、线程数、输出张量形状 |
| `runs/<model>-bs<batch>/rep<i>.log` | 单样本完整 stdout/stderr 与实际命令行 |
| `runs/<model>-bs<batch>/warmup1.log` | 预热样本日志（不参与统计） |
| `results.json` | 解析后的指标集合（Framework 报表与基线比对的输入） |
| `build_variant.json` | 构建阶段产物：ORT/numpy/Python 版本、CPU 集合、模型 sha256、容器镜像 |
| `runtime.json` | start 阶段产物的运行期快照 |
| `raw-output.log` | test 阶段完整输出（Framework 采集），含每个样本一行中位数打印 |

解析严格性：缺样本、多样本、场景缺失或多余、样本值非正、中位数被改写、版本或参数漂移、CPU 集合
为空，全部以 60 退出；**绝不补零、绝不静默降级**为部分指标。

- **脚本出处**：`scripts/results/parse_benchmark.py`

## 独立运行

```bash
bash software/SearchRec/onnxruntime/onnxruntime_test.sh \
  --version 1.26.0 --variant base \
  --results-dir /home/runner/onnxruntime-results/1.26.0
```

常用选项：`--work-dir` 指定私有工作目录（默认 `/home/runner/boostkit-perf/onnxruntime/local-<runid>`），
`--reps N` 覆盖有效样本数（默认 6，低于 5 会告警），`--keep-workdir` 保留工作目录。
独立入口按 build → start → test → stop 顺序调用与 Framework 完全相同的四个函数，失败时先清理容器再
返回对应的退出码（20 参数/环境不符、30 依赖或构建失败、40 产物或版本不符、50 测量失败、60 结果校验失败）。

内部实际执行的就是上面「数据与运行顺序」中的命令行：`docker run` 起容器 → 容器内
`python3 scripts/bench/run_inference.py` 逐样本测量 → 宿主 `python3 scripts/results/parse_benchmark.py`
解析。`--variant optimized` 未实现，会以 30 失败，不产生 `optimized/` 结果目录，也不会更新基线。

- **脚本出处**：`onnxruntime_test.sh`

## 已知限制

- `--variant optimized` **尚未实现**：本用例只测官方开箱 CPU 版，Kunpeng 调优版 ORT 属于另一条用例；
  用同一份源码重复构建再打 `optimized` 标签会给出误导性对比，因此选择后明确失败（30），不退回基础版。
- **numpy 版本偏差**：指导书钉 `numpy==2.5.3`，该版本在 PyPI 与国内镜像上都不存在（2.x 最新 2.4.6），
  故钉 2.4.6；numpy 只用于生成随机输入，不参与 ORT 的算子执行，对延迟指标无影响。
- **模型无公网来源**：两张 `.onnx` 来自《ORT 开箱测试指导》随附资产，仓库不托管、也不发布为
  release 资产；运行前必须把两个文件放到 `/home/runner/software/onnxruntime/packages/models/`
  （或在报错的日志提示下补齐后重跑），缺失时构建阶段以 30 失败而不是换小模型。
- **与指导书的差异**：指导书用 `numactl -C "0-31"` / `-C "0-15,192-207"` 绑核，本用例改用 docker
  `--cpuset-cpus`（容器内无 numactl，且 cpuset 对 oneTBB 线程同样生效）；指导书用 `--mem-bind 0`
  绑 NUMA，本用例不做 NUMA 绑定，只限制 16 核与 64 GiB 内存。
- **网络受限 runner**：镜像与 wheel 都依赖公共目录/镜像源；完全离线且未预置 wheel 的 runner 会在
  构建阶段以 30 失败（日志点名缺失项）。
- `onnxruntime` wheel 按 CPython 3.11 选择，容器 Python 版本被 `onnx_verify_runtime_payload` 钉死；
  升级到 3.12 需要同步改 `ONNX_PYTHON_SHORT` 并重新验证。

## 与参考材料的关系

用例的测量协议逐条对齐《ORT 开箱测试指导》的 `bench_mark.py` 与 `run_dense.py`：两张推荐模型、
batch 32/64/128、每样本 1000 次推理、intra 32 / inter 16 线程、`ORT_PARALLEL` + 关闭自旋、
随机输入在计时窗口外生成。差别只有三处并已在「已知限制」写明：绑核方式（docker cpuset 取代 numactl）、
不做 NUMA 内存绑定、numpy 版本取实际可安装的最新 2.x。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`49120038606-1`（结果目录时间 2026-12-13 23:29:23 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49120038606（attempt 1）
- 版本记录时间：`2026-12-13T14:14:56Z`
- 版本：请求 `1.26.0` / 实际 `1.26.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：cpython 3.11.6、models ORT-open-box-kit、numpy 2.4.6、onnxruntime 1.26.0
- 数据出处：`normalized_result.json`（results 分支 performance-results：AI/onnxruntime/1.26.0/2026-12-13-23-29-23_49120038606-1/aarch64/normalized_result.json）

指标总数：6 项（全部列出，无截断）

#### bst_mmoe

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bst_mmoe/bs32 | 2.833 | ms | 越小越好 |
| bst_mmoe/bs64 | 5.0494 | ms | 越小越好 |
| bst_mmoe/bs128 | 9.3281 | ms | 越小越好 |

#### wd_dcn

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| wd_dcn/bs32 | 0.8205 | ms | 越小越好 |
| wd_dcn/bs64 | 1.0294 | ms | 越小越好 |
| wd_dcn/bs128 | 1.5949 | ms | 越小越好 |


### x86_64 · base 变体

- 运行：`49120038606-1`（结果目录时间 2026-12-13 23:29:23 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49120038606（attempt 1）
- 版本记录时间：`2026-12-13T15:17:23Z`
- 版本：请求 `1.26.0` / 实际 `1.26.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.x86_64
- 测试工具：cpython 3.11.6、models ORT-open-box-kit、numpy 2.4.6、onnxruntime 1.26.0
- 数据出处：`normalized_result.json`（results 分支 performance-results：AI/onnxruntime/1.26.0/2026-12-13-23-29-23_49120038606-1/x86_64/normalized_result.json）

指标总数：6 项（全部列出，无截断）

#### bst_mmoe

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bst_mmoe/bs32 | 2.8867 | ms | 越小越好 |
| bst_mmoe/bs64 | 4.8601 | ms | 越小越好 |
| bst_mmoe/bs128 | 8.7145 | ms | 越小越好 |

#### wd_dcn

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| wd_dcn/bs32 | 1.072 | ms | 越小越好 |
| wd_dcn/bs64 | 1.759 | ms | 越小越好 |
| wd_dcn/bs128 | 2.9318 | ms | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
