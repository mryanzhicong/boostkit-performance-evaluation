# PyTorch 2.16.0 (CPU) 性能测试

本用例在 openEuler 24.03 LTS SP4 私有容器内安装官方 CPU 轮子
`torch==2.16.0+cpu`（[PyTorch 官方 CPU 索引](https://download.pytorch.org/whl/cpu/)，
URL+SHA-256 双重固定），并以固定随机种子（seed=42）测量三个确定性 CPU
张量算子负载：矩阵乘法（4096³ fp32）、卷积（N=32, 64 通道, 224×224, 3×3 fp32）、
逐元素加法（64M 元素 fp32）。每次运行由 `scripts/bench_torch.py` 先做 2 次热身
再计时 20 次迭代，记录逐次毫秒与实际线程数。支持 x86_64 与 aarch64；容器
不限制 CPU、内存或 NUMA（torch 默认使用全部可用核，实际线程数写入样本）。
软件入口为 `pytorch_test.sh`，Framework 六阶段与独立入口调用同一批阶段函数。
基础版走 `scripts/builders/base.sh`；调优版入口位于 `scripts/builders/optimized.sh`，
目前**尚未实现**，选择后会在构建阶段明确失败，不会退回基础版。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| PyTorch（被测框架） | 官方 CPU 轮子 `torch-2.16.0+cpu-cp311-cp311-manylinux_2_28_x86_64.whl`（aarch64 为 `..._aarch64.whl`，同一索引、同一 URL 形态），SHA-256 按 URL 片段固定 | `${PERF_WORK_DIR}/venv/`（python3.11 venv） |
| Python 3.11 | openEuler 24.03 仓库 `python3.11` + `python3.11-pip` | 容器内系统包 |
| 基准 harness `scripts/bench_torch.py` | 本用例自带（torch API，固定 seed） | 只读挂载进容器的用例目录 |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load` |
| 计时包装 `scripts/run_timed.py` | 本用例自带（Python 3 标准库） | 容器内执行 |
| 严格解析器 `scripts/results/parse_benchmark.py` | 本用例自带（Python 3 标准库） | 宿主机 Framework 侧执行，不进入容器 |

轮子固定值（x86_64）：URL
`https://download.pytorch.org/whl/cpu/torch-2.16.0%2Bcpu-cp311-cp311-manylinux_2_28_x86_64.whl`，
SHA-256 `b6f70dde4aad8e4f92eddc17631408b6498ae9b0305829fa52fa7a17d0758a4c`（索引自带
hash 片段；aarch64 对应轮子同样来自该索引并以 `PT_WHEEL_SHA256` 覆盖）。
获取顺序：优先 `/home/runner/software/pytorch/`（`PT_WHEEL_DIR`）离线目录，缺失时
按固定 URL 下载；pip 安装时再次按 URL hash 片段校验。

## pytorch 获取、构建与容器启动

### 获取与安装

轮子下载与校验（宿主机下载，容器内安装；**实际命令形态**）：

```bash
curl -fSL --retry 3 --connect-timeout 30 --max-time 1800 \
  -o "${PERF_WORK_DIR}/torch-2.16.0+cpu-cp311-cp311-manylinux_2_28_x86_64.whl" \
  "https://download.pytorch.org/whl/cpu/torch-2.16.0%2Bcpu-cp311-cp311-manylinux_2_28_x86_64.whl"
printf '%s  %s\n' "b6f70dde4aad8e4f92eddc17631408b6498ae9b0305829fa52fa7a17d0758a4c" \
  "${PERF_WORK_DIR}/torch-2.16.0+cpu-cp311-cp311-manylinux_2_28_x86_64.whl" | sha256sum -c -
```

容器内创建 venv 并安装（**实际命令形态**）：

```bash
python3.11 -m venv "${PERF_WORK_DIR}/venv"
"${PERF_WORK_DIR}/venv/bin/python" -m pip install --no-input --no-cache-dir \
  "file://${PERF_WORK_DIR}/torch-2.16.0+cpu-cp311-cp311-manylinux_2_28_x86_64.whl"
```

容器内依赖由 `dnf` 安装：`python3.11 python3.11-pip python3.11-devel tar gzip
diffutils findutils coreutils sed gawk grep util-linux file python3`。镜像源在装包前
切换为华为镜像（仅本容器内）。

### 构建验证

```bash
"${PERF_WORK_DIR}/venv/bin/python" -c 'import torch; print(torch.__version__)'
```

输出必须以 `2.16.0` 开头，否则 `build` 退出 **30**；实际版本写入
`PERF_ACTUAL_VERSION_FILE`。

### 容器启动

`build` 阶段创建本次任务专属容器（**实际命令形态**）：

```bash
docker run --detach --name "${PT_CONTAINER_NAME}" \
  --label "boostkit.pytorch.run-id=${PERF_RUN_ID}" \
  --network=host \
  --user "$(id -u):$(id -g)" \
  --ulimit nofile=1048576:1048576 \
  --mount type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR} \
  --mount type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR} \
  --mount type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR},readonly \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  "${PT_CONTAINER_IMAGE}" sleep infinity
```

- 容器名 `boostkit-pytorch-<arch>-<运行ID>`，标签 `boostkit.pytorch.run-id=<运行ID>`；
  同名容器已存在时拒绝复用（退出 40），取消任务遗留的同前缀容器在下一次 build 前按标签清理。
- 基础镜像：优先 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`
  与同名 `.sha256sum`，缺失时从
  `https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/<arch>/` 下载，
  `sha256sum -c` 校验后 `docker load`，并核对镜像架构与容器内 `/etc/os-release` 含 `24.03`。
- `start`/`test` 复用 build 创建的同一容器；`stop` 幂等删除本任务容器。
- 宿主机职责边界：只负责轮子下载校验、容器生命周期与结果解析，**不向宿主机安装任何
  软件、不修改宿主机系统配置/信任库/软件源**；`PERF_PROXY` 启用时仅将宿主机 CA 锚点
  只读挂载到 `/etc/pki/ca-trust/source/anchors/` 并在容器内以 root 执行
  `update-ca-trust extract`。
- 与整机直跑的差异：安装与测量都在容器内进行，`--network=host`（被测负载不发起外部
  连接）、不限制 CPU/内存/NUMA；测量进程由容器内 `run_timed.py` 直接派生，
  `docker exec` 的管理开销不进计时窗口。
- 独立运行同样需要 Docker 与可访问的 Docker daemon；缺失时 build 阶段返回 **30**。

- **脚本出处**：`scripts/common.sh`、`scripts/builders/{dispatch,base,optimized}.sh`、
  `scripts/stages/{start,test,stop}.sh`、`scripts/bench_torch.py`、`scripts/run_timed.py`、
  `scripts/results/{parse_benchmark.py,standalone_runtime.py}`。

## 数据与运行顺序

无外部数据集：三个负载的张量均由固定种子（42）合成。两个架构使用同一矩阵。

| 场景 | harness 调用 | 负载 | 迭代 | 热身 | 单次预计耗时 |
|---|---|---|---|---|---|
| `matmul_fp32` | `bench_torch.py --scenario matmul_fp32` | 4096×4096 fp32 GEMM | 20 | 2 | 秒级 |
| `conv2d_fp32` | `bench_torch.py --scenario conv2d_fp32` | N=32,64ch,224²,3×3 fp32 | 20 | 2 | 秒级 |
| `elementwise_fp32` | `bench_torch.py --scenario elementwise_fp32` | 64M 元素 fp32 加法 | 20 | 2 | 亚秒级 |

1. **build**：容器装 python3.11 → 下载校验轮子 → venv 安装 → 导入 torch 核对版本。
2. **start**：容器内冒烟 `import torch; print(torch.__version__); print(torch.get_num_threads())`，
   版本不符退出 40。
3. **test**：对每个场景先跑 1 次预热（`runs/<场景>/warmup1.{log,json}`），再连续
   `PERF_REPS`（默认 5）次正式测量（`rep1..repN`）。以下是单次测量的实际命令形态
   （容器内执行）：

   ```bash
   python3 "${SCRIPT_DIR}/scripts/run_timed.py" \
     --json "${RESULTS_DIR}/runs/matmul_fp32/rep1.json" \
     --log "${RESULTS_DIR}/runs/matmul_fp32/rep1.log" \
     --timeout 900 \
     -- "${PT_PY_BIN}" "${SCRIPT_DIR}/scripts/bench_torch.py" \
        --scenario matmul_fp32 \
        --json "${RESULTS_DIR}/runs/matmul_fp32/rep1.harness.json"
   ```

4. **校验与解析**：宿主机解析器 `parse_benchmark.py` 逐场景要求：预热与全部正式样本
   存在；`run_timed` 样本 `exit_code == 0` 且未超时；harness 记录存在且 scenario/
   workload 与声明一致；`torch_version` 以 `2.16.0` 开头；线程数为正整数；
   `per_iter_ms` 全部为正有限数；墙钟与 RSS 为正有限数。任一条件不满足 → 解析器非零 →
   `test` 退出 **50**（不补零、不插值、不估算）。
5. **stop/finalize**：删除本任务容器；Framework 收集 `results.json`/`report.md`。

## 指标与产物

| 指标 | 来源 | 单位 | 方向 |
|---|---|---|---|
| `<scenario>.wall_seconds` | `run_timed.py` 记录的子进程墙钟（含 venv Python 启动） | s | 越低越好 |
| `<scenario>.per_iter_median_ms` | harness 记录 20 次迭代毫秒的中位数 | ms | 越低越好 |
| `<scenario>.peak_rss_mib` | `run_timed.py` 记录的子进程峰值 RSS | MiB | 越低越好 |

- 指标总数：3 场景 × 3 项 = **9 项**；分组规则为场景（`matmul_fp32`、`conv2d_fp32`、
  `elementwise_fp32`）。
- 每个指标保留全部样本与 `min/max/mean/median/stdev`，报告值为 **median**。
- 采样规则：每场景 1 次预热 + `PERF_REPS`（默认 5，≥5 才满足口径）次独立测量；
  每次测量都是独立进程；测量阶段离线（轮子在 build 阶段安装完成）。
- 产物清单：

| 产物 | 内容 | 生成方 |
|---|---|---|
| `build_variant.json` | 变体记录（base） | Framework build 阶段（dispatch.sh 写出） |
| `actual-version.txt` | torch 实际版本 | build 阶段 |
| `runs/<scenario>/warmup1.{log,json,harness.json}` | 预热样本原始输出、计时与 harness 记录 | test 阶段 |
| `runs/<scenario>/rep<i>.{log,json,harness.json}` | 第 i 次测量原始输出、计时与 harness 记录 | test 阶段 |
| `raw-output.log` | 全部场景 × 全部样本合并原始输出 | test 阶段 |
| `benchmark_pytorch.json` | 聚合结果（全部样本 + 统计量） | 宿主机解析器 |
| `results.json` / `report.md` | 状态、指标与单架构报告 | Framework finalize（独立入口由 `standalone_runtime.py` 生成） |

## 独立运行

```bash
bash software/SearchRec/pytorch/pytorch_test.sh \
  --version 2.16.0 --variant base \
  --results-dir /home/runner/pytorch-results/2.16.0
```

内部实际执行：创建容器 `docker run --detach --name boostkit-pytorch-<arch>-<runid> …` →
容器内 `python3.11 -m venv …` + `pip install file://<pinned wheel>` → 容器内
`python3 scripts/run_timed.py … -- venv/bin/python scripts/bench_torch.py
--scenario matmul_fp32 --json …` → 宿主机
`python3 scripts/results/parse_benchmark.py …`。`--keep-workdir` 保留
`${PERF_WORK_DIR}` 供调试；`--variant optimized` 在构建阶段明确失败、不写
`build_variant.json`。

环境变量：`SOFTWARE_VERSION`（只支持 `2.16.0`）、`PERF_REPS`（默认 5）、
`PT_WHEEL_URL`/`PT_WHEEL_SHA256`（按架构覆盖轮子）、`PT_WHEEL_DIR`（离线目录）、
`PT_TIMEOUT_SECONDS`（单样本超时，默认 900）、`PERF_VARIANT`。

## 已知限制

- torch 版本以官方 CPU 索引轮子固定；aarch64 轮子来自同一索引，安装时通过
  `PT_WHEEL_SHA256` 覆盖为对应架构的固定 hash（索引同样提供 hash 片段）。
- 指标为 CPU 张量算子延迟（GEMM/conv/逐元素），不反映分布式或 GPU 性能；
  torch 默认使用容器可见全部核，实际线程数随样本记录，跨架构报告不强行配对线程数差异。
- `optimized` 变体未实现（构建阶段明确失败，不退回基础版）。

## 许可证

PyTorch 采用 BSD-3 许可；本用例只安装并运行官方发布轮子，不分发其二进制。
