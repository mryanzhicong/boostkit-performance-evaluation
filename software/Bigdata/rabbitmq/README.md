# RabbitMQ 3.11.28 性能测试

本用例在 openEuler 24.03 LTS SP4 私有容器内运行官方 RabbitMQ 3.11.28
Broker（generic-unix tarball）与官方压测工具 rabbitmq-perf-test 2.26.0，
对固定发布/消费负载计时。Erlang/OTP 使用 openEuler 仓库的 `erlang`（OTP 25.3，
RabbitMQ 3.11 官方支持范围），Java 使用 `java-17-openjdk-headless`。
支持 x86_64 与 aarch64；容器不限制 CPU、内存或 NUMA。软件入口为
`rabbitmq_test.sh`，Framework 六阶段与独立入口调用同一批阶段函数。基础版走
`scripts/builders/base.sh`；调优版入口位于 `scripts/builders/optimized.sh`，
目前**尚未实现**，选择后会在构建阶段明确失败，不会退回基础版。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| RabbitMQ Server（被测 Broker） | [GitHub Releases](https://github.com/rabbitmq/rabbitmq-server/releases/download/v3.11.28/) `rabbitmq-server-generic-unix-3.11.28.tar.xz`，SHA-256 `7b19ae061454ca1f8aeac0412673f718cb7a9b3a060b495dad0ec6345c3b8f30` | `${PERF_WORK_DIR}/rabbitmq_server-3.11.28/` |
| perf-test（官方压测工具） | [rabbitmq-perf-test v2.26.0](https://github.com/rabbitmq/rabbitmq-perf-test/releases/download/v2.26.0/) `perf-test-2.26.0.jar`，SHA-256 `51519b78d3e9fd1d2588119b4d06ca3ced1a350a80e5e70436d27a50b6200635` | `${PERF_WORK_DIR}/perf-test-2.26.0.jar` |
| Erlang/OTP（Broker 运行时） | openEuler 24.03 仓库 `erlang`（OTP 25.3.2） | 容器内系统包 |
| Java（压测工具运行时） | openEuler 24.03 仓库 `java-17-openjdk-headless` | 容器内系统包 |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load` |
| 计时包装 `scripts/run_timed.py` | 本用例自带（Python 3 标准库） | 只读挂载进容器的用例目录，在容器内执行 |
| 严格解析器 `scripts/results/parse_benchmark.py` | 本用例自带（Python 3 标准库） | 宿主机 Framework 侧执行，不进入容器 |

下载顺序：优先 `/home/runner/software/rabbitmq/`（`RQ_OFFLINE_DIR`），缺失时从
GitHub Releases 下载；任一来源都必须匹配同一 SHA-256，否则 `build` 退出 **30**。

## rabbitmq 获取、构建与容器启动

### 获取与安装

宿主机只负责下载与校验（**实际命令形态**）：

```bash
curl -fSL --retry 3 --retry-delay 3 --connect-timeout 30 --max-time 900 \
  -o "${PERF_WORK_DIR}/rabbitmq-server-generic-unix-3.11.28.tar.xz" \
  "https://github.com/rabbitmq/rabbitmq-server/releases/download/v3.11.28/rabbitmq-server-generic-unix-3.11.28.tar.xz"
printf '%s  %s\n' "7b19ae061454ca1f8aeac0412673f718cb7a9b3a060b495dad0ec6345c3b8f30" \
  "${PERF_WORK_DIR}/rabbitmq-server-generic-unix-3.11.28.tar.xz" | sha256sum -c -
```

容器内解包（**实际命令形态**）：

```bash
tar -C "${PERF_WORK_DIR}" -xJf "${PERF_WORK_DIR}/rabbitmq-server-generic-unix-3.11.28.tar.xz"
```

容器内依赖由 `dnf` 安装（只改本任务容器，不动宿主机）：

```bash
dnf --setopt=install_weak_deps=False install -y erlang java-17-openjdk-headless \
  tar gzip diffutils findutils coreutils sed gawk grep util-linux file python3 hostname
```

镜像源在装包前切换为华为镜像（仅本容器内 `/etc/yum.repos.d/openEuler.repo`）。

### 容器启动

`build` 阶段创建本次任务专属容器（**实际命令形态**）：

```bash
docker run --detach --name "${RQ_CONTAINER_NAME}" \
  --label "boostkit.rabbitmq.run-id=${PERF_RUN_ID}" \
  --network=host \
  --user "$(id -u):$(id -g)" \
  --ulimit nofile=1048576:1048576 \
  --mount type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR} \
  --mount type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR} \
  --mount type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR},readonly \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  "${RQ_CONTAINER_IMAGE}" sleep infinity
```

- 容器名 `boostkit-rabbitmq-<arch>-<运行ID>`，标签 `boostkit.rabbitmq.run-id=<运行ID>`；
  同名容器已存在时拒绝复用（退出 40），取消任务遗留的同前缀容器在下一次 build 前按标签清理。
- 基础镜像：优先 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`
  与同名 `.sha256sum`，缺失时从
  `https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/<arch>/` 下载，
  `sha256sum -c` 校验后 `docker load`，并核对镜像架构与容器内 `/etc/os-release` 含 `24.03`。
- `start`/`test` 复用 build 创建的同一容器；`stop` 先 `rabbitmqctl stop` 再幂等删除本任务容器。
- 宿主机职责边界：只负责下载校验、容器生命周期与结果解析，**不向宿主机安装任何软件、
  不修改宿主机系统配置/信任库/软件源**；`PERF_PROXY` 启用时仅将宿主机 CA 锚点只读挂载
  到 `/etc/pki/ca-trust/source/anchors/` 并在容器内以 root 执行 `update-ca-trust extract`。
- 与整机直跑的差异：Broker 与压测工具都在同一容器内，AMQP 走容器内 localhost
  （容器 `--network=host`，无端口发布，**端口固定 5672、不派生**——Broker 与压测同容器，
  无并发冲突）；不限制 CPU/内存/NUMA；测量进程由容器内 `run_timed.py` 直接派生，
  `docker exec` 的管理开销不进计时窗口。
- 独立运行同样需要 Docker 与可访问的 Docker daemon；缺失时 build 阶段返回 **30**。

- **脚本出处**：`scripts/common.sh`、`scripts/builders/{dispatch,base,optimized}.sh`、
  `scripts/stages/{start,test,stop}.sh`、`scripts/run_timed.py`、
  `scripts/results/{parse_benchmark.py,standalone_runtime.py}`。

## 数据与运行顺序

无外部数据集：负载由 perf-test 直接生成 1 KiB 消息。两个架构使用同一矩阵。

| 场景 | perf-test 参数 | 拓扑 | 消息数 | 预热 | 正式测量 |
|---|---|---|---|---|---|
| `fixed_1x1` | `-x 1 -y 1 -s 1024 -C 20000 -f confirm` | 1 发布 / 1 消费 | 20000 | 1 次 | ≥5 次 |
| `fixed_4x4` | `-x 4 -y 4 -s 1024 -C 5000 -f confirm` | 4 发布 / 4 消费 | 20000 | 1 次 | ≥5 次 |

1. **build**：下载校验两个制品（离线目录优先）→ 容器内解包 Broker → `dnf` 装
   erlang/java → 核对 `erl` OTP 版本与 `java -version`。
2. **start**：容器内启动 Broker（**实际命令形态**）：

   ```bash
   env RABBITMQ_LOG_BASE="${PERF_WORK_DIR}/log" \
       RABBITMQ_MNESIA_BASE="${PERF_WORK_DIR}/mnesia" \
       RABBITMQ_PID_FILE="${PERF_WORK_DIR}/rabbitmq.pid" \
       "${RQ_SERVER_HOME}/sbin/rabbitmq-server" -detached
   ```

   随后以 5 秒间隔轮询 `rabbitmq-diagnostics -q ping`（上限 `RQ_READY_SECONDS`
   默认 180 秒），就绪后把 `rabbitmqctl status` 存为 `server-status.log`。
3. **test**：对每个场景先跑 1 次预热，再连续 `PERF_REPS`（默认 5）次正式测量。
   每次测量为**独立进程**，队列名 `case-<运行ID>-<场景>-<label>` 自动删除。
   以下是单次测量的实际命令形态（容器内执行）：

   ```bash
   python3 "${SCRIPT_DIR}/scripts/run_timed.py" \
     --json "${RESULTS_DIR}/runs/fixed_1x1/rep1.json" \
     --log "${RESULTS_DIR}/runs/fixed_1x1/rep1.log" \
     --timeout 600 \
     -- java -jar "${PERF_WORK_DIR}/perf-test-2.26.0.jar" \
        -x 1 -y 1 -s 1024 -C 20000 -f confirm \
        --queue "case-${PERF_RUN_ID}-fixed_1x1-rep1" --auto-delete
   ```

4. **校验与解析**：宿主机解析器 `parse_benchmark.py` 逐场景要求：预热与全部正式样本
   存在；每个样本 `exit_code == 0` 且未超时；日志包含 perf-test 统计字段
   `sent`/`confirmed`/`consumed` 且最后报告的 `consumed` 总数 ≥ 该场景消息总数
   （两个场景均为 20000）；墙钟与 RSS 为正有限数。任一条件不满足 → 解析器非零 →
   `test` 退出 **50**（不补零、不插值、不估算）。
5. **stop/finalize**：`rabbitmqctl stop` → 删除本任务容器；Framework 收集
   `results.json`/`report.md`。

## 指标与产物

| 指标 | 来源 | 单位 | 方向 |
|---|---|---|---|
| `<scenario>.wall_seconds` | `run_timed.py` 记录的子进程墙钟（连接建立 + 发布 + 消费 + 退出） | s | 越低越好 |
| `<scenario>.peak_rss_mib` | `run_timed.py` 记录的子进程峰值 RSS | MiB | 越低越好 |

- 指标总数：2 场景 × 2 项 = **4 项**；分组规则为场景（`fixed_1x1`、`fixed_4x4`）。
- 每个指标保留全部样本与 `min/max/mean/median/stdev`，报告值为 **median**。
- 采样规则：每场景 1 次预热 + `PERF_REPS`（默认 5，≥5 才满足口径）次独立测量；
  每次测量都是独立进程、独立队列。
- 产物清单：

| 产物 | 内容 | 生成方 |
|---|---|---|
| `build_variant.json` | 变体记录（base） | Framework build 阶段（dispatch.sh 写出） |
| `actual-version.txt` | `rabbitmq-3.11.28 + perf-test-2.26.0 (OTP 25.x)` | build 阶段 |
| `server-status.log` / `server.log` | Broker 状态与日志（`start` 阶段输出） | start 阶段 |
| `runs/<scenario>/warmup1.{log,json}` | 预热样本原始输出与计时 | test 阶段 |
| `runs/<scenario>/rep<i>.{log,json}` | 第 i 次测量原始输出与计时 | test 阶段 |
| `raw-output.log` | 全部场景 × 全部样本合并原始输出 | test 阶段 |
| `benchmark_rabbitmq.json` | 聚合结果（全部样本 + 统计量） | 宿主机解析器 |
| `results.json` / `report.md` | 状态、指标与单架构报告 | Framework finalize（独立入口由 `standalone_runtime.py` 生成） |

## 独立运行

```bash
bash software/Bigdata/rabbitmq/rabbitmq_test.sh \
  --version 3.11.28 --variant base \
  --results-dir /home/runner/rabbitmq-results/3.11.28
```

内部实际执行：创建容器 `docker run --detach --name boostkit-rabbitmq-<arch>-<runid> …` →
宿主机下载校验两个制品 → 容器内 `tar -xJf …` + `dnf install erlang java-17…` →
容器内 `rabbitmq-server -detached` + 轮询 `rabbitmq-diagnostics ping` → 容器内
`python3 scripts/run_timed.py … -- java -jar perf-test-2.26.0.jar -x 1 -y 1 -s 1024
-C 20000 -f confirm --queue … --auto-delete` → 宿主机
`python3 scripts/results/parse_benchmark.py …`。`--keep-workdir` 保留
`${PERF_WORK_DIR}` 供调试；`--variant optimized` 在构建阶段明确失败、不写
`build_variant.json`。

环境变量：`SOFTWARE_VERSION`（只支持 `3.11.28`）、`PERF_REPS`（默认 5）、
`RQ_OFFLINE_DIR`、`RQ_TIMEOUT_SECONDS`（单样本超时，默认 600）、
`RQ_READY_SECONDS`（Broker 就绪等待上限，默认 180）、`PERF_VARIANT`。

## 已知限制

- RabbitMQ 版本选择受容器内 OTP 版本约束：openEuler 24.03 仓库 erlang 为 OTP 25.3，
  官方支持该 OTP 的最新稳定线为 3.11.x，因此固定 **3.11.28**；升级到 4.x 需要容器内
  从源码构建 OTP 26/27（本用例不做，记录原因）。
- perf-test 的逐秒统计行与最终 summary 由上游格式输出；本用例只校验统计字段存在与
  `consumed` 总数达标，不改口径。
- `optimized` 变体未实现（构建阶段明确失败，不退回基础版）。

## 许可证

RabbitMQ Server 采用 MPL 2.0（上游 LICENSE）；rabbitmq-perf-test 采用 Apache 2.0。
本用例只下载并运行官方发布制品，不分发其二进制。
