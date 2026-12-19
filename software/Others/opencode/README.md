# opencode 1.19.6 性能测试

本用例在 openEuler 24.03 LTS SP4 私有容器内安装并测量 AI 编码代理 CLI
**opencode**（上游 <https://github.com/sst/opencode>，npm 包 `opencode-ai`，
linux-x64 原生二进制随 npm `optionalDependencies` 分发）的命令行启动延迟。
被测负载是两个**离线** CLI 调用：`opencode --version` 与 `opencode --help`——
不访问 LLM 后端、不访问任何远端服务。支持 x86_64 与 aarch64；容器不限制
CPU、内存或 NUMA。软件入口为 `opencode_test.sh`，Framework 六阶段与独立入口
调用同一批阶段函数。基础版走 `scripts/builders/base.sh`；调优版入口位于
`scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建阶段明确失败，
不会退回基础版。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| opencode（被测 CLI） | npm 包 `opencode-ai@1.19.6`（<https://www.npmjs.com/package/opencode-ai>），二进制由可选依赖 `opencode-linux-x64@1.19.6`（x86_64）/`opencode-linux-arm64@1.19.6`（aarch64）提供 | 私有 npm 前缀 `${PERF_WORK_DIR}/npm-prefix/`，入口 `${PERF_WORK_DIR}/npm-prefix/bin/opencode` |
| Node.js / npm（安装工具） | openEuler 24.03 仓库 `nodejs` + `npm` | 容器内系统包 |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load` |
| 计时包装 `scripts/run_timed.py` | 本用例自带（Python 3 标准库） | 只读挂载进容器的用例目录，在容器内执行 |
| 严格解析器 `scripts/results/parse_benchmark.py` | 本用例自带（Python 3 标准库） | 宿主机 Framework 侧执行，不进入容器 |

## opencode 获取、构建与容器启动

### 获取与安装顺序

1. `npm install --global --prefix "${PERF_WORK_DIR}/npm-prefix" --no-audit --no-fund opencode-ai@1.19.6`
   （npm registry 可用 `OC_NPM_REGISTRY` 覆盖，默认 `https://registry.npmjs.org/`；
   `PERF_PROXY` 启用时代理环境变量由容器执行层注入）。
2. npm 通过 `optionalDependencies` 自动安装 `opencode-linux-x64@1.19.6` 平台二进制，
   wrapper 落在 `${PERF_WORK_DIR}/npm-prefix/bin/opencode`。
3. 安装日志写入 `${RESULTS_DIR}/logs/npm-install.log`，失败打印尾部 40 行并退出 **30**。

以下是实际命令形态（在私有容器内执行）：

```bash
npm install --global --prefix "${PERF_WORK_DIR}/npm-prefix" \
  --no-audit --no-fund "opencode-ai@1.19.6"
```

### 构建验证

```bash
"${PERF_WORK_DIR}/npm-prefix/bin/opencode" --version
```

输出必须包含 `1.19.6`，否则 `build` 退出 **30**；实际版本写入
`PERF_ACTUAL_VERSION_FILE`。npm 安装并非编译，`build` 阶段同时完成该版本验证。

### 容器启动

`build` 阶段创建本次任务专属容器（**实际命令形态**）：

```bash
docker run --detach --name "${OC_CONTAINER_NAME}" \
  --label "boostkit.opencode.run-id=${PERF_RUN_ID}" \
  --network=host \
  --user "$(id -u):$(id -g)" \
  --ulimit nofile=1048576:1048576 \
  --mount type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR} \
  --mount type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR} \
  --mount type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR},readonly \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  "${OC_CONTAINER_IMAGE}" sleep infinity
```

- 容器名 `boostkit-opencode-<arch>-<运行ID>`，标签 `boostkit.opencode.run-id=<运行ID>`；
  同名容器已存在时拒绝复用（退出 40），取消任务遗留的同前缀容器在下一次 build 前按标签清理。
- 基础镜像：优先 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`
  与同名 `.sha256sum`，缺失时从
  `https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/<arch>/` 下载，
  `sha256sum -c` 校验后 `docker load`，并核对镜像架构（x86_64→amd64、aarch64→arm64）
  与容器内 `/etc/os-release` 含 `24.03`。
- `start`/`test` 复用 build 创建的同一容器；`stop` 幂等删除本任务容器（标签不符拒绝删除）。
- 宿主机职责边界：只负责容器生命周期、目录准备与结果解析（`parse_benchmark.py`），
  **不向宿主机安装任何软件、不修改宿主机系统配置/信任库/软件源**；`PERF_PROXY` 启用时
  仅将宿主机 CA 锚点只读挂载到 `/etc/pki/ca-trust/source/anchors/` 并在容器内以 root
  执行 `update-ca-trust extract`。
- 与整机直跑的差异：安装与测量都在容器内进行，`--network=host`（被测命令本身不发起
  外部连接）、不限制 CPU/内存/NUMA；测量进程由容器内 `run_timed.py` 直接派生，
  `docker exec` 的管理开销不进计时窗口。
- 独立运行同样需要 Docker 与可访问的 Docker daemon；缺失时 build 阶段返回 **30**。

- **脚本出处**：`scripts/common.sh`、`scripts/builders/{dispatch,base,optimized}.sh`、
  `scripts/stages/{start,test,stop}.sh`、`scripts/run_timed.py`、
  `scripts/results/{parse_benchmark.py,standalone_runtime.py}`。

## 数据与运行顺序

无外部数据集：负载是 opencode CLI 自身的启动（进程冷启动 + 参数解析 + 退出）。
两个架构使用同一矩阵。

| 场景 | 实际命令 | 预热 | 正式测量 | 单次预计耗时 |
|---|---|---|---|---|
| `version` | `opencode --version` | 1 次 | ≥5 次 | 亚秒级 |
| `help` | `opencode --help` | 1 次 | ≥5 次 | 亚秒级 |

1. **build**：容器内装 `nodejs`/`npm` → npm 安装 `opencode-ai@1.19.6` →
   `opencode --version` 验证版本。
2. **start**：确认容器内二进制可执行并做一次 `opencode --version` 冒烟（输出须含
   版本号，否则退出 40）。
3. **test**：对每个场景先跑 1 次预热（`runs/<场景>/warmup1.{log,json}`），再连续跑
   `PERF_REPS`（默认 5）次正式测量（`rep1..repN`）。以下是单次测量的实际命令形态
   （容器内执行）：

   ```bash
   python3 "${SCRIPT_DIR}/scripts/run_timed.py" \
     --json "${RESULTS_DIR}/runs/version/rep1.json" \
     --log "${RESULTS_DIR}/runs/version/rep1.log" \
     --timeout 120 \
     -- "${OC_BIN}" --version
   ```

4. **校验与解析**：宿主机解析器 `parse_benchmark.py` 逐场景要求：预热与全部正式样本
   存在；每个样本 `exit_code == 0` 且未超时；`version` 场景日志包含版本号
   `1.19.6`、`help` 场景日志包含 `Usage`；墙钟与 RSS 为正有限数。任一条件不满足 →
   解析器非零 → `test` 退出 **50**（不补零、不插值、不估算）。
5. **stop/finalize**：删除本任务容器；Framework 收集 `results.json`/`report.md`。

## 指标与产物

| 指标 | 来源 | 单位 | 方向 |
|---|---|---|---|
| `<scenario>.wall_seconds` | `run_timed.py` 记录的子进程墙钟 | s | 越低越好 |
| `<scenario>.peak_rss_mib` | `run_timed.py` 记录的子进程峰值 RSS | MiB | 越低越好 |

- 指标总数：2 场景 × 2 项 = **4 项**；分组规则为场景（`version`、`help`）。
- 每个指标保留全部样本与 `min/max/mean/median/stdev`，报告值为 **median**。
- 采样规则：每场景 1 次预热 + `PERF_REPS`（默认 5，≥5 才满足口径）次独立测量；
  每次测量都是独立进程；测量阶段离线（安装与二进制在 build 阶段完成）。
- 产物清单：

| 产物 | 内容 | 生成方 |
|---|---|---|
| `build_variant.json` | 变体记录（base） | Framework build 阶段（dispatch.sh 写出） |
| `actual-version.txt` | 实际安装的版本 | build 阶段 |
| `runs/<scenario>/warmup1.{log,json}` | 预热样本原始输出与计时 | test 阶段 |
| `runs/<scenario>/rep<i>.{log,json}` | 第 i 次测量原始输出与计时 | test 阶段 |
| `raw-output.log` | 全部场景 × 全部样本合并原始输出 | test 阶段 |
| `benchmark_opencode.json` | 聚合结果（全部样本 + 统计量） | 宿主机解析器 |
| `results.json` / `report.md` | 状态、指标与单架构报告 | Framework finalize（独立入口由 `standalone_runtime.py` 生成） |

## 独立运行

```bash
bash software/Others/opencode/opencode_test.sh \
  --version 1.19.6 --variant base \
  --results-dir /home/runner/opencode-results/1.19.6
```

内部实际执行：创建容器 `docker run --detach --name boostkit-opencode-<arch>-<runid> …` →
容器内 `npm install --global --prefix … opencode-ai@1.19.6` → 容器内
`python3 scripts/run_timed.py … -- <prefix>/bin/opencode --version`（以及 `--help`）→
宿主机 `python3 scripts/results/parse_benchmark.py --runs … --output
benchmark_opencode.json --reps 5 --version 1.19.6`。`--keep-workdir` 保留
`${PERF_WORK_DIR}` 供调试；`--variant optimized` 在构建阶段明确失败、不写
`build_variant.json`。

环境变量：`SOFTWARE_VERSION`（默认/仅支持 `1.19.6`）、`PERF_REPS`（默认 5）、
`OC_NPM_PACKAGE`（默认 `opencode-ai`）、`OC_NPM_REGISTRY`、`OC_TIMEOUT_SECONDS`
（单样本超时，默认 120）、`PERF_VARIANT`。

## 已知限制

- 上游 opencode 迭代快：版本以 npm `opencode-ai@1.19.6` 固定；升级需改
  `case.yaml` 的 `versions` 与本 README。
- 被测负载仅覆盖 CLI 冷启动（`--version`/`--help`）；交互式 TUI、会话与
  `opencode run` 的 LLM 推理负载需要模型后端与 API 凭据，超出本用例边界。
- npm 安装在 build 阶段需要访问 npm registry（必要时走 `PERF_PROXY`）；
  测量阶段完全离线。
- `optimized` 变体未实现（构建阶段明确失败，不退回基础版）。

## 许可证

opencode 上游采用 MIT 许可（见仓库 LICENSE）；本用例只安装并运行官方发布的
npm 包，不分发其二进制。
