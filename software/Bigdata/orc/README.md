# Apache ORC 2.3.1 性能测试

本用例在 openEuler 24.03 LTS SP4 私有容器内克隆未修改的上游
[apache/orc](https://github.com/apache/orc)（固定 tag `v2.3.1`），用上游 maven
wrapper 构建 `bench/core` 官方基准 uber jar，并以**合成的 sales 数据集**
（`-s 2000000` 行）测量四种文件格式的写入（`generate`）与全量读取（`scan`）
耗时：ORC / Parquet / JSON / Avro。JSON 上游不支持 zstd，因此 JSON 用 snappy、
其余用 zstd。支持 x86_64 与 aarch64；容器不限制 CPU、内存或 NUMA。
软件入口为 `orc_test.sh`，Framework 六阶段与独立入口调用同一批阶段函数。
基础版走 `scripts/builders/base.sh`；调优版入口位于 `scripts/builders/optimized.sh`，
目前**尚未实现**，选择后会在构建阶段明确失败，不会退回基础版。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| Apache ORC（被测 + 基准工具） | [GitHub v2.3.1](https://github.com/apache/orc/releases/tag/v2.3.1)，`git checkout v2.3.1` 后 `git rev-parse HEAD` 必须等于 `git rev-parse refs/tags/v2.3.1^{commit}`（同一 commit 上还有 `rel/release-2.3.1` 等别名 tag，故不按 `describe` 的单个名字判断） | `${PERF_WORK_DIR}/src/orc/` |
| bench/core uber jar | 上游 `java/bench` 模块（`-Pbenchmark`），`./mvnw -pl bench/core -am package -Pbenchmark -DskipTests` 构建 | `java/bench/core/target/orc-benchmarks-core-*-uber.jar` |
| Java 17（构建与运行时） | openEuler 24.03 仓库 `java-17-openjdk-devel` | 容器内系统包 |
| Maven wrapper（mvnw） | 上游仓库自带（首次运行下载 Maven 发行版与依赖到任务私有 `~/.m2`） | `${PERF_WORK_DIR}/m2/` |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load` |
| 计时包装 `scripts/run_timed.py` | 本用例自带（Python 3 标准库） | 容器内执行 |
| 严格解析器 `scripts/results/parse_benchmark.py` | 本用例自带（Python 3 标准库） | 宿主机 Framework 侧执行，不进入容器 |

获取顺序：优先离线目录 `${OR_OFFLINE_DIR:-/home/runner/software/orc}/orc.git`，
缺失时在容器内先尝试 GitHub 镜像
`https://gh-proxy.test.osinfra.cn/https://github.com/apache/orc.git`、
`https://gh-proxy.com/https://github.com/apache/orc.git`，最后回退上游
`https://github.com/apache/orc.git`（单次克隆限时 `OR_REPO_CLONE_TIMEOUT`，默认 180 s），
克隆后 checkout `v2.3.1`；`git rev-parse HEAD` 与 `refs/tags/v2.3.1^{commit}` 比对核对。

## orc 获取、构建与容器启动

### 获取与构建

容器内克隆并检出（**实际命令形态**）：

```bash
git clone --no-checkout https://gh-proxy.test.osinfra.cn/https://github.com/apache/orc.git "${PERF_WORK_DIR}/src/orc" \
  || git clone --no-checkout https://gh-proxy.com/https://github.com/apache/orc.git "${PERF_WORK_DIR}/src/orc" \
  || git clone --no-checkout https://github.com/apache/orc.git "${PERF_WORK_DIR}/src/orc"
git -C "${PERF_WORK_DIR}/src/orc" checkout --detach v2.3.1
```

容器内构建 bench/core（**实际命令形态**，日志 `logs/mvn-build.log`）：

```bash
env MAVEN_OPTS="-Xmx2g" ./mvnw -pl bench/core -am package -Pbenchmark -DskipTests \
  -Dmaven.repo.local="${PERF_WORK_DIR}/m2"
```

构建失败打印日志尾部 60 行并退出 **30**。容器内依赖由 `dnf` 安装：
`java-17-openjdk-devel git tar gzip diffutils findutils coreutils sed gawk grep
util-linux file binutils python3`。镜像源在装包前切换为华为镜像（仅本容器内）。

### 容器启动

`build` 阶段创建本次任务专属容器（**实际命令形态**）：

```bash
docker run --detach --name "${OR_CONTAINER_NAME}" \
  --label "boostkit.orc.run-id=${PERF_RUN_ID}" \
  --network=host \
  --user "$(id -u):$(id -g)" \
  --ulimit nofile=1048576:1048576 \
  --mount type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR} \
  --mount type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR} \
  --mount type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR},readonly \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  "${OR_CONTAINER_IMAGE}" sleep infinity
```

- 容器名 `boostkit-orc-<arch>-<运行ID>`，标签 `boostkit.orc.run-id=<运行ID>`；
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
- 与整机直跑的差异：克隆、构建与测量都在容器内进行，`--network=host`（构建期
  maven 下载需要网络，测量期离线）、不限制 CPU/内存/NUMA；测量进程由容器内
  `run_timed.py` 直接派生，`docker exec` 的管理开销不进计时窗口。
- 独立运行同样需要 Docker 与可访问的 Docker daemon；缺失时 build 阶段返回 **30**。

- **脚本出处**：`scripts/common.sh`、`scripts/builders/{dispatch,base,optimized}.sh`、
  `scripts/stages/{start,test,stop}.sh`、`scripts/run_timed.py`、
  `scripts/results/{parse_benchmark.py,standalone_runtime.py}`。

## 数据与运行顺序

数据 = 上游 `generate` 命令合成的 sales 数据集（纯合成，无外部下载；
`fetch-data.sh` 的 taxi/github 源数据不使用）。两个架构使用同一矩阵。

| 场景 | bench/core 命令 | 压缩 | 数据 | 预热 | 正式测量 |
|---|---|---|---|---|---|
| `write_orc` | `generate data -d sales -s 2000000 -c zstd -f orc` | zstd | 2,000,000 行 | 1 次 | ≥5 次 |
| `write_parquet` | `generate data -d sales -s 2000000 -c zstd -f parquet` | zstd | 同上 | 1 次 | ≥5 次 |
| `write_json` | `generate data -d sales -s 2000000 -c snappy -f json` | snappy | 同上 | 1 次 | ≥5 次 |
| `write_avro` | `generate data -d sales -s 2000000 -c zstd -f avro` | zstd | 同上 | 1 次 | ≥5 次 |
| `scan_orc` | `scan data -d sales -c zstd -f orc` | zstd | 同上 | 1 次 | ≥5 次 |
| `scan_parquet` | `scan data -d sales -c zstd -f parquet` | zstd | 同上 | 1 次 | ≥5 次 |
| `scan_json` | `scan data -d sales -c snappy -f json` | snappy | 同上 | 1 次 | ≥5 次 |
| `scan_avro` | `scan data -d sales -c zstd -f avro` | zstd | 同上 | 1 次 | ≥5 次 |

1. **build**：容器装 Java17/git → 克隆 checkout 固定 tag → maven 构建 uber jar →
   核对 tag 与 jar 存在。
2. **start**：`java -jar <uber jar> --help` 必须打印 `Commands:` 用例块，否则退出 40。
3. **test**：对每个场景先跑 1 次预热，再连续 `PERF_REPS`（默认 5）次正式测量。
   每次测量为**独立进程**。以下是单次测量的实际命令形态（容器内执行）：

   ```bash
   python3 "${SCRIPT_DIR}/scripts/run_timed.py" \
     --json "${RESULTS_DIR}/runs/scan_orc/rep1.json" \
     --log "${RESULTS_DIR}/runs/scan_orc/rep1.log" \
     --timeout 1800 \
     -- java -Xmx4g -jar "${OR_UBER_JAR}" \
        scan "${OR_DATA_DIR}" -d sales -c zstd -f orc
   ```

4. **校验与解析**：宿主机解析器 `parse_benchmark.py` 逐场景要求：预热与全部正式
   样本存在；每个样本 `exit_code == 0` 且未超时；scan 场景日志必须报告
   `rows: 2000000`（行数不符即失败）；墙钟与 RSS 为正有限数。任一条件不满足 →
   解析器非零 → `test` 退出 **50**（不补零、不插值、不估算）。
5. **stop/finalize**：删除本任务容器；Framework 收集 `results.json`/`report.md`。

## 指标与产物

| 指标 | 来源 | 单位 | 方向 |
|---|---|---|---|
| `<scenario>.wall_seconds` | `run_timed.py` 记录的子进程墙钟（write 含全量写出、scan 含全量读取） | s | 越低越好 |
| `<scenario>.peak_rss_mib` | `run_timed.py` 记录的子进程峰值 RSS | MiB | 越低越好 |

- 指标总数：8 场景 × 2 项 = **16 项**；分组规则为场景（`write_*`、`scan_*`）。
- 每个指标保留全部样本与 `min/max/mean/median/stdev`，报告值为 **median**。
- 采样规则：每场景 1 次预热 + `PERF_REPS`（默认 5，≥5 才满足口径）次独立测量；
  每次测量都是独立进程；测量阶段离线（构建与 jar 在 build 阶段完成）。
- 产物清单：

| 产物 | 内容 | 生成方 |
|---|---|---|
| `build_variant.json` | 变体记录（base） | Framework build 阶段（dispatch.sh 写出） |
| `actual-version.txt` / `source-commit.txt` | `actual-version.txt` 写 `2.3.1`（framework 要求与请求版本逐字一致）；`source-commit.txt` 写完整 commit | build 阶段 |
| `orc-uber-jar.path` | build 阶段产出的 bench/core uber jar 绝对路径，供 start/test 阶段恢复 `OR_UBER_JAR` | build 阶段 |
| `runs/<scenario>/warmup1.{log,json}` | 预热样本原始输出与计时 | test 阶段 |
| `runs/<scenario>/rep<i>.{log,json}` | 第 i 次测量原始输出与计时 | test 阶段 |
| `raw-output.log` | 全部场景 × 全部样本合并原始输出 | test 阶段 |
| `benchmark_orc.json` | 聚合结果（全部样本 + 统计量） | 宿主机解析器 |
| `results.json` / `report.md` | 状态、指标与单架构报告 | Framework finalize（独立入口由 `standalone_runtime.py` 生成） |

## 独立运行

```bash
bash software/Bigdata/orc/orc_test.sh \
  --version 2.3.1 --variant base \
  --results-dir /home/runner/orc-results/2.3.1
```

内部实际执行：创建容器 `docker run --detach --name boostkit-orc-<arch>-<runid> …` →
容器内 `git clone --no-checkout … && git checkout --detach v2.3.1` →
`./mvnw -pl bench/core -am package -Pbenchmark -DskipTests` → 容器内
`python3 scripts/run_timed.py … -- java -Xmx4g -jar <uber jar> generate data -d sales
-s 2000000 -c zstd -f orc`（以及 scan 变体）→ 宿主机
`python3 scripts/results/parse_benchmark.py …`。`--keep-workdir` 保留
`${PERF_WORK_DIR}` 供调试；`--variant optimized` 在构建阶段明确失败、不写
`build_variant.json`。

环境变量：`SOFTWARE_VERSION`（只支持 `2.3.1`）、`PERF_REPS`（默认 5）、
`OR_REPO_URL`、`OR_OFFLINE_DIR`、`OR_DATA_ROWS`（默认 2000000）、`OR_ORC_JOBS`
（maven 并行度，默认 4）、`OR_TIMEOUT_SECONDS`（单样本超时，默认 1800）、
`PERF_VARIANT`。

## 已知限制

- 数据集为上游 `SalesGenerator` 纯合成数据（2M 行）；上游 README 的 taxi/github
  数据集需要约 4 GB 外部下载，本用例不使用。
- `generate` 每次重复都会重写对应格式的数据文件（上游行为，删除后重建）；
  `scan` 场景读取最近一次 generate 产出的文件。
- maven 构建需联网下载 Maven 与依赖（首次约数百 MB，缓存在任务私有
  `${PERF_WORK_DIR}/m2`）；测量阶段离线。
- `optimized` 变体未实现（构建阶段明确失败，不退回基础版）。

## 许可证

Apache ORC 采用 Apache 2.0 许可；本用例只克隆、构建并运行上游制品，不分发
其二进制。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`50594892001-1`（结果目录时间 2026-12-20 15:40:04 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/50594892001（attempt 1）
- 版本记录时间：`2026-12-20T07:26:02Z`
- 版本：请求 `2.3.1` / 实际 `2.3.1`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：orc-benchmarks-core 2.3.1 upstream bench/core uber jar
- 数据出处：`normalized_result.json`（results 分支 performance-results：Bigdata/orc/2.3.1/2026-12-20-15-40-04_50594892001-1/aarch64/normalized_result.json）

指标总数：16 项（全部列出，无截断）

#### scan_avro

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| scan_avro.peak_rss_mib | 1429.469 | MiB | 越小越好 |
| scan_avro.wall_seconds | 5.570492 | s | 越小越好 |

#### scan_json

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| scan_json.peak_rss_mib | 1338.145 | MiB | 越小越好 |
| scan_json.wall_seconds | 22.289619 | s | 越小越好 |

#### scan_orc

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| scan_orc.peak_rss_mib | 409.77 | MiB | 越小越好 |
| scan_orc.wall_seconds | 1.415416 | s | 越小越好 |

#### scan_parquet

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| scan_parquet.peak_rss_mib | 734.117 | MiB | 越小越好 |
| scan_parquet.wall_seconds | 7.872955 | s | 越小越好 |

#### write_avro

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| write_avro.peak_rss_mib | 1333.281 | MiB | 越小越好 |
| write_avro.wall_seconds | 17.383719 | s | 越小越好 |

#### write_json

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| write_json.peak_rss_mib | 1314.219 | MiB | 越小越好 |
| write_json.wall_seconds | 46.468271 | s | 越小越好 |

#### write_orc

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| write_orc.peak_rss_mib | 367.988 | MiB | 越小越好 |
| write_orc.wall_seconds | 8.874318 | s | 越小越好 |

#### write_parquet

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| write_parquet.peak_rss_mib | 1547.93 | MiB | 越小越好 |
| write_parquet.wall_seconds | 16.933565 | s | 越小越好 |


### x86_64 · base 变体

- 运行：`50524951581-1`（结果目录时间 2026-12-20 03:03:30 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/50524951581（attempt 1）
- 版本记录时间：`2026-12-19T18:54:04Z`
- 版本：请求 `2.3.1` / 实际 `2.3.1`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.x86_64
- 测试工具：orc-benchmarks-core 2.3.1 upstream bench/core uber jar
- 数据出处：`normalized_result.json`（results 分支 performance-results：Bigdata/orc/2.3.1/2026-12-20-03-03-30_50524951581-1/x86_64/normalized_result.json）

指标总数：16 项（全部列出，无截断）

#### scan_avro

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| scan_avro.peak_rss_mib | 1450.395 | MiB | 越小越好 |
| scan_avro.wall_seconds | 4.572008 | s | 越小越好 |

#### scan_json

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| scan_json.peak_rss_mib | 1323.508 | MiB | 越小越好 |
| scan_json.wall_seconds | 18.401863 | s | 越小越好 |

#### scan_orc

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| scan_orc.peak_rss_mib | 423.934 | MiB | 越小越好 |
| scan_orc.wall_seconds | 1.216055 | s | 越小越好 |

#### scan_parquet

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| scan_parquet.peak_rss_mib | 718.852 | MiB | 越小越好 |
| scan_parquet.wall_seconds | 6.125525 | s | 越小越好 |

#### write_avro

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| write_avro.peak_rss_mib | 1327.715 | MiB | 越小越好 |
| write_avro.wall_seconds | 9.183175 | s | 越小越好 |

#### write_json

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| write_json.peak_rss_mib | 1314.434 | MiB | 越小越好 |
| write_json.wall_seconds | 18.898325 | s | 越小越好 |

#### write_orc

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| write_orc.peak_rss_mib | 364.949 | MiB | 越小越好 |
| write_orc.wall_seconds | 6.174504 | s | 越小越好 |

#### write_parquet

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| write_parquet.peak_rss_mib | 1527.539 | MiB | 越小越好 |
| write_parquet.wall_seconds | 10.83275 | s | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
