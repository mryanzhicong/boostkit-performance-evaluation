# vLLM 0.35.0 (CPU) 性能测试

本用例在 openEuler 24.03 LTS SP4 私有容器内安装 vLLM 0.35.0（PyPI manylinux
wheel，torch 依赖从 PyTorch 官方 CPU 索引解析为 CPU 构建），预下载固定
revision 的 `facebook/opt-125m` 模型（通过 `HF_ENDPOINT` 镜像），并以固定
greedy 采样（temperature=0，seed=42）测量两个离线生成负载：

- `gen_64_batch1`：1 条固定提示词 × 64 token；
- `gen_64_batch8`：8 条固定提示词 × 64 token。

每次运行由 `scripts/bench_vllm.py` 先做 1 次短生成热身（排除引擎初始化开销
差异），再计时正式生成，记录生成 token 数、耗时与 tokens/s。支持 x86_64 与
aarch64（vLLM CPU 后端要求 AVX512，x86_64 目标 runner 为 AMD EPYC 9654）；
容器不限制 CPU、内存或 NUMA。软件入口为 `vllm_test.sh`，Framework 六阶段与
独立入口调用同一批阶段函数。基础版走 `scripts/builders/base.sh`；调优版入口
位于 `scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建阶段
明确失败，不会退回基础版。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| vLLM（被测推理引擎） | PyPI `vllm==0.35.0` manylinux wheel（`--extra-index-url https://download.pytorch.org/whl/cpu` 解析 torch CPU 构建） | `${PERF_WORK_DIR}/venv/`（python3.11 venv） |
| 被测模型 | [facebook/opt-125m](https://huggingface.co/facebook/opt-125m) 固定 revision `27dcfa74d334bc871f3234de431e71c6eeba5dd6`，经 `HF_ENDPOINT=https://hf-mirror.com` 下载 | `${PERF_WORK_DIR}/hf-cache/`（HF_HOME），`start` 阶段预下载 |
| Python 3.11 | openEuler 24.03 仓库 `python3.11` + `python3.11-pip` | 容器内系统包 |
| 基准 harness `scripts/bench_vllm.py` | 本用例自带（vLLM 离线 API，固定 seed） | 只读挂载进容器的用例目录 |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load` |
| 计时包装 `scripts/run_timed.py` | 本用例自带（Python 3 标准库） | 容器内执行 |
| 严格解析器 `scripts/results/parse_benchmark.py` | 本用例自带（Python 3 标准库） | 宿主机 Framework 侧执行，不进入容器 |

## vllm 获取、构建与容器启动

### 获取与安装

容器内创建 venv 并安装（**实际命令形态**）：

```bash
python3.11 -m venv "${PERF_WORK_DIR}/venv"
"${PERF_WORK_DIR}/venv/bin/python" -m pip install --no-input \
  --index-url "https://mirrors.huaweicloud.com/repository/pypi/simple" \
  --extra-index-url "https://download.pytorch.org/whl/cpu" \
  "vllm==0.35.0"
```

安装日志写入 `${RESULTS_DIR}/logs/pip-install.log`，失败打印尾部 60 行并退出
**30**。构建验证（**实际命令形态**）：`venv/bin/python -c 'import vllm; print(vllm.__version__)'`
必须输出 `0.35.0`，否则退出 **30**。

### 容器启动

`build` 阶段创建本次任务专属容器（**实际命令形态**）：

```bash
docker run --detach --name "${VL_CONTAINER_NAME}" \
  --label "boostkit.vllm.run-id=${PERF_RUN_ID}" \
  --network=host \
  --user "$(id -u):$(id -g)" \
  --ulimit nofile=1048576:1048576 \
  --shm-size=8g \
  --mount type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR} \
  --mount type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR} \
  --mount type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR},readonly \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  "${VL_CONTAINER_IMAGE}" sleep infinity
```

- 容器名 `boostkit-vllm-<arch>-<运行ID>`，标签 `boostkit.vllm.run-id=<运行ID>`；
  同名容器已存在时拒绝复用（退出 40），取消任务遗留的同前缀容器在下一次 build 前按标签清理。
- 基础镜像：优先 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`
  与同名 `.sha256sum`，缺失时从
  `https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/<arch>/` 下载，
  `sha256sum -c` 校验后 `docker load`，并核对镜像架构与容器内 `/etc/os-release` 含 `24.03`。
- `start`/`test` 复用 build 创建的同一容器；`stop` 幂等删除本任务容器。
- 宿主机职责边界：只负责容器生命周期、目录准备与结果解析，**不向宿主机安装任何
  软件、不修改宿主机系统配置/信任库/软件源**；`PERF_PROXY` 启用时仅将宿主机 CA 锚点
  只读挂载到 `/etc/pki/ca-trust/source/anchors/` 并在容器内以 root 执行
  `update-ca-trust extract`。
- 与整机直跑的差异：安装、模型下载与测量都在容器内进行，`--network=host`
  （测量阶段离线，仅 start 阶段模型下载需要网络）、不限制 CPU/内存/NUMA；
  容器内注入 `HF_ENDPOINT`、`VLLM_CPU_KVCACHE_SPACE`（默认 4 GB）与任务
  `HOME`/`TMPDIR`；测量进程由容器内 `run_timed.py` 直接派生，`docker exec`
  的管理开销不进计时窗口。
- 独立运行同样需要 Docker 与可访问的 Docker daemon；缺失时 build 阶段返回 **30**。

- **脚本出处**：`scripts/common.sh`、`scripts/builders/{dispatch,base,optimized}.sh`、
  `scripts/stages/{start,test,stop}.sh`、`scripts/bench_vllm.py`、`scripts/run_timed.py`、
  `scripts/results/{parse_benchmark.py,standalone_runtime.py}`。

## 数据与运行顺序

数据 = 固定 revision 的 opt-125m 权重与固定提示词文本（`bench_vllm.py` 内置）。
两个架构使用同一矩阵。

| 场景 | 提示词数 | max_tokens | 采样 | 预热 | 正式测量 | 单次预计耗时 |
|---|---|---|---|---|---|---|
| `gen_64_batch1` | 1 | 64 | temperature=0, seed=42 | 1 次短生成 | ≥5 次 | 分钟级（含引擎启动） |
| `gen_64_batch8` | 8 | 64 | 同上 | 同上 | ≥5 次 | 分钟级 |

1. **build**：容器装 python3.11/gcc → venv 安装 `vllm==0.35.0` → 导入并核对版本。
2. **start**：冒烟导入 vllm/torch 并核对版本；随后把固定 revision 的模型快照
   预下载到 `${PERF_WORK_DIR}/hf-cache`（**实际命令形态**，容器内执行）：

   ```bash
   env HF_HOME="${PERF_WORK_DIR}/hf-cache" \
     "${VL_PY_BIN}" - <<'PYEOF'
from huggingface_hub import snapshot_download
path = snapshot_download(
    repo_id="facebook/opt-125m",
    revision="27dcfa74d334bc871f3234de431e71c6eeba5dd6",
    allow_patterns=["*.json", "*.txt", "*.bin", "tokenizer*", "vocab*", "merges*"],
    max_workers=4,
)
print("snapshot at", path)
PYEOF
   ```

   下载日志存为 `model-download.log`，失败退出 40。
3. **test**：对每个场景先跑 1 次预热，再连续 `PERF_REPS`（默认 5）次正式测量。
   每次测量为**独立进程**（引擎每次启动，代价计入墙钟但两架构一致）。以下是
   单次测量的实际命令形态（容器内执行）：

   ```bash
   python3 "${SCRIPT_DIR}/scripts/run_timed.py" \
     --json "${RESULTS_DIR}/runs/gen_64_batch1/rep1.json" \
     --log "${RESULTS_DIR}/runs/gen_64_batch1/rep1.log" \
     --timeout 900 \
     -- "${VL_PY_BIN}" "${SCRIPT_DIR}/scripts/bench_vllm.py" \
        --scenario gen_64_batch1 \
        --model facebook/opt-125m \
        --revision 27dcfa74d334bc871f3234de431e71c6eeba5dd6 \
        --json "${RESULTS_DIR}/runs/gen_64_batch1/rep1.harness.json"
   ```

4. **校验与解析**：宿主机解析器 `parse_benchmark.py` 逐场景要求：预热与全部正式
   样本存在；`run_timed` 样本 `exit_code == 0` 且未超时；harness 记录存在且
   scenario/model/revision 与声明一致；`vllm_version` 以 `0.35.0` 开头；生成
   token 数 ≥ 场景目标（batch1=64、batch8=512）；`tokens_per_second` 与墙钟/RSS
   为正有限数。任一条件不满足 → 解析器非零 → `test` 退出 **50**（不补零、不插值、
   不估算）。
5. **stop/finalize**：删除本任务容器；Framework 收集 `results.json`/`report.md`。

## 指标与产物

| 指标 | 来源 | 单位 | 方向 |
|---|---|---|---|
| `<scenario>.wall_seconds` | `run_timed.py` 记录的子进程墙钟（含引擎启动） | s | 越低越好 |
| `<scenario>.tokens_per_second` | harness 记录的生成速率（tokens_generated / elapsed） | tokens/s | 越高越好 |
| `<scenario>.peak_rss_mib` | `run_timed.py` 记录的子进程峰值 RSS | MiB | 越低越好 |

- 指标总数：2 场景 × 3 项 = **6 项**；分组规则为场景（`gen_64_batch1`、
  `gen_64_batch8`）。
- 每个指标保留全部样本与 `min/max/mean/median/stdev`，报告值为 **median**。
- 采样规则：每场景 1 次预热 + `PERF_REPS`（默认 5，≥5 才满足口径）次独立测量；
  每次测量都是独立进程；测量阶段离线（模型在 start 阶段下载完成）。
- 产物清单：

| 产物 | 内容 | 生成方 |
|---|---|---|
| `build_variant.json` | 变体记录（base） | Framework build 阶段（dispatch.sh 写出） |
| `actual-version.txt` | vllm 实际版本 | build 阶段 |
| `model-download.log` | 模型快照下载日志 | start 阶段 |
| `runs/<scenario>/warmup1.{log,json,harness.json}` | 预热样本原始输出、计时与 harness 记录 | test 阶段 |
| `runs/<scenario>/rep<i>.{log,json,harness.json}` | 第 i 次测量原始输出、计时与 harness 记录 | test 阶段 |
| `raw-output.log` | 全部场景 × 全部样本合并原始输出 | test 阶段 |
| `benchmark_vllm.json` | 聚合结果（全部样本 + 统计量） | 宿主机解析器 |
| `results.json` / `report.md` | 状态、指标与单架构报告 | Framework finalize（独立入口由 `standalone_runtime.py` 生成） |

## 独立运行

```bash
bash software/SearchRec/vllm/vllm_test.sh \
  --version 0.35.0 --variant base \
  --results-dir /home/runner/vllm-results/0.35.0
```

内部实际执行：创建容器 `docker run --detach --name boostkit-vllm-<arch>-<runid> …` →
容器内 `python3.11 -m venv …` + `pip install vllm==0.35.0 --extra-index-url
https://download.pytorch.org/whl/cpu` → 容器内 `snapshot_download` 固定 revision →
容器内 `python3 scripts/run_timed.py … -- venv/bin/python scripts/bench_vllm.py
--scenario gen_64_batch1 --model facebook/opt-125m --revision 27dcfa74… --json …` →
宿主机 `python3 scripts/results/parse_benchmark.py …`。`--keep-workdir` 保留
`${PERF_WORK_DIR}` 供调试；`--variant optimized` 在构建阶段明确失败、不写
`build_variant.json`。

环境变量：`SOFTWARE_VERSION`（只支持 `0.35.0`）、`PERF_REPS`（默认 5）、
`VL_PIP_INDEX`/`VL_PIP_EXTRA_INDEX`、`VL_MODEL_REPO`/`VL_MODEL_REVISION`、
`VL_HF_ENDPOINT`（默认 `https://hf-mirror.com`）、`VL_CPU_KVCACHE_SPACE`（默认 4）、
`VL_TIMEOUT_SECONDS`（单样本超时，默认 900）、`PERF_VARIANT`。

## 已知限制

- vLLM CPU 后端需要 AVX512 指令集（上游要求）；x86_64 目标 runner 为 AMD EPYC
  9654（具备 AVX-512）。aarch64 路径使用 NEON 后端，两架构指标不强行配对。
- 每次测量独立启动引擎，墙钟含引擎初始化（占比较大且两架构一致）；吞吐类指标
  `tokens_per_second` 只计生成阶段，不受引擎启动影响。
- 模型走 `HF_ENDPOINT` 镜像下载，若镜像不可用可用 `VL_HF_ENDPOINT` 覆盖或
  预置 `${PERF_WORK_DIR}/hf-cache`。
- `optimized` 变体未实现（构建阶段明确失败，不退回基础版）。

## 许可证

vLLM 采用 Apache 2.0；facebook/opt-125m 权重采用 MIT（OPT 模型卡）。本用例只
安装并运行官方发布制品，不分发其二进制或权重。
