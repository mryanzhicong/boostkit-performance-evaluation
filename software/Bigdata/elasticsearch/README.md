# Elasticsearch 7.10.2 ESRally 性能测试

本用例在 x86_64、aarch64 上使用同一个上游 Elasticsearch `7.10.2` 官方发行包与上游 ESRally `2.13.0`。构建、单节点集群启动与正式压测都在本次任务的 openEuler 24.03 LTS SP4 私有容器内完成；容器限额 `64U / 256G`、堆内存 `31g`，不绑核、不修改宿主机内核参数，也不添加架构专用调优。测试采用官方 `geonames` track（`rally-tracks` `7` 分支、`append-no-conflicts` challenge，11,396,503 文档 / 3.55 GB 未压缩语料），按 `benchmark-only` 模式连接容器内单节点集群。

软件入口为 `elasticsearch_test.sh`；Framework 按 `case.yaml` 调用 `scripts/builders/dispatch.sh` 和 `scripts/stages/`。`base` 构建上游原版；`optimized` 尚未实现，选择后明确失败，不会回退到基础版，也不会生成 `build_variant.json`。

## 软件与测试工具

| 项目 | 来源与版本 | 离线优先路径与回退 |
|---|---|---|
| Elasticsearch | [Elastic 官方发行包](https://artifacts.elastic.co/downloads/elasticsearch/) `7.10.2`（自带 JDK；双架构 SHA-512 强校验） | 优先 `/home/runner/software/elasticsearch/elasticsearch-7.10.2-linux-<arch>.tar.gz`，缺失时从上游下载到 `${PERF_WORK_DIR}/downloads/` |
| ESRally | [PyPI `esrally`](https://pypi.org/project/esrally/2.13.0/) `2.13.0`，安装在容器私有 venv `${PERF_WORK_DIR}/esrally-venv` | 优先 `/home/runner/software/elasticsearch/esrally-2.13.0-wheelhouse-<arch>.tar.gz` 或 `wheelhouse-<arch>/`，缺失时经 `ES_PYPI_INDEX_URL`（默认华为云 PyPI 镜像）在线安装 |
| Rally Track 与 Car | [elastic/rally-tracks](https://github.com/elastic/rally-tracks/tree/7) 与 [elastic/rally-teams](https://github.com/elastic/rally-teams/tree/7) `7` 分支 | 优先组合包 `rally-geonames-cache.tar.gz` 或 `rally-cache/`，其次单包 `rally-tracks-7.tar.gz` / `rally-teams-7.tar.gz`，缺失时 `git clone --depth 1 --branch 7`（支持 `PERF_GITHUB_DOWNLOAD_PROXY`） |
| Geonames 语料 | [Elastic Rally Tracks](https://rally-tracks.elastic.co/geonames/documents-2.json.bz2) `documents-2.json.bz2`（265,208,777 字节，解压 3,547,613,828 字节，11,396,503 文档） | 优先 `rally-geonames-cache.tar.gz` 或 `/home/runner/software/elasticsearch/documents-2.json.bz2`，缺失时下载并按精确字节数校验 |
| 容器镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz` 及 `.sha256sum`，缺失时下载并校验 SHA-256 |

官方发行包校验值（SHA-512）：

- `x86_64`：`d1956a9945b86099b1c89b246ec74ada294eab40f342a1af590f7dde7f69a3dce835f7f555dfeb1bc02726febc3facb3d92f52c8421b5d96cf803df16c1d4240`
- `aarch64`：`50e618298c53d80fc5d49dcce7d4cdd06a0989992329b63d2c7b9e08eb98f3f203d7f091800bdbde3e001d3fff0bd1e53203b4488c8e891206696653d966a403`

## 构建与容器

`build` 阶段先加载并校验 `openEuler 24.03 LTS SP4` 镜像（核对 SHA-256、镜像架构和 `/etc/os-release`），再创建本次任务独享的非特权容器 `boostkit-elasticsearch-<arch>-<run_id>`，并打上标签 `boostkit.elasticsearch.run-id=${PERF_RUN_ID}`。同名容器已存在时直接报错退出，不复用旧容器。

容器使用 `--network=host`、当前 Runner UID/GID、任务私有 `HOME=${PERF_WORK_DIR}/home`、`--cpus=64`、`--memory=256g`，以及 `--ulimit nofile=655350:655350` 和 `--ulimit nproc=65535:65535`；不启用特权模式，也不改动宿主机 `sysctl`、`swap`、`limits.conf` 或防火墙。宿主机存在 `/home/runner/.gitconfig` 或 `/home/runner/software/elasticsearch` 时以只读方式挂载；若工作流配置了 `PERF_PROXY`，额外只读挂载 `/home/runner/software/anchors` 并在容器内执行 `update-ca-trust extract`，同时把容器内 `openEuler.repo` 切到华为云镜像。

下面是同时存在代理证书、`.gitconfig` 与离线目录时的完整容器启动与初始化命令形态（缺省项自动省略对应的 `--mount`）：

```bash
docker run --detach --name "${ES_CONTAINER_NAME}" \
  --label "boostkit.elasticsearch.run-id=${PERF_RUN_ID}" \
  --network=host \
  --ulimit "nofile=${ES_NOFILE}:${ES_NOFILE}" \
  --ulimit "nproc=${ES_NPROC}:${ES_NPROC}" \
  --cpus="${ES_CONTAINER_CPUS}" \
  --memory="${ES_CONTAINER_MEMORY}" \
  --user "$(id -u):$(id -g)" \
  --env "HOME=${PERF_WORK_DIR}/home" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount "type=bind,source=/etc/passwd,target=/etc/passwd,readonly" \
  --mount "type=bind,source=/etc/group,target=/etc/group,readonly" \
  --mount "type=bind,source=${ES_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly" \
  --mount "type=bind,source=/home/runner/.gitconfig,target=/home/runner/.gitconfig,readonly" \
  --mount "type=bind,source=${ES_OFFLINE_DIR},target=${ES_OFFLINE_DIR},readonly" \
  "${ES_CONTAINER_IMAGE}" sleep infinity

docker exec --user 0 "${ES_CONTAINER_NAME}" update-ca-trust extract
docker exec --user 0 "${ES_CONTAINER_NAME}" sed -i \
  -e '/^meta/ s/^\(.*\)$/#\1/g' \
  -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
  /etc/yum.repos.d/openEuler.repo
```

基础版在容器内的关键构建命令如下（依赖安装使用 `docker exec --user 0`，其余均以 Runner 非 root UID/GID 执行）：

```bash
dnf install -y tar gzip bzip2 unzip curl git jq coreutils findutils which procps-ng \
  gcc gcc-c++ make python3 python3-devel python3-pip \
  libffi-devel openssl-devel zlib-devel ca-certificates

# 1. 获取并校验 Elasticsearch 7.10.2（优先离线目录，缺失则从 artifacts.elastic.co 下载）
printf '%s  %s\n' "${ES_SHA512}" "${ES_ARCHIVE}" | sha512sum -c -
tar -xzf "${ES_ARCHIVE}" -C "${PERF_WORK_DIR}"
ES_JAVA_HOME="${ES_HOME}/jdk" "${ES_HOME}/bin/elasticsearch" --version

# 2. 在私有 venv 中安装 ESRally 2.13.0（优先离线 wheelhouse，缺失则在线 pip 安装）
python3 -m venv "${ES_RALLY_VENV}"
"${ES_RALLY_VENV}/bin/pip" install --no-index --find-links "${PERF_WORK_DIR}/wheelhouse" esrally==2.13.0
# 无离线 wheelhouse 时回退：
# "${ES_RALLY_VENV}/bin/pip" install --cache-dir "${PERF_WORK_DIR}/pip-cache" \
#   -i "${ES_PYPI_INDEX_URL}" esrally==2.13.0
"${ES_RALLY_VENV}/bin/esrally" --version

# 3. 预置 rally.ini、tracks/default（7 分支）、teams/default（7 分支）与 documents-2.json.bz2
#    （优先离线缓存包，缺失项在 build 阶段下载并做精确字节数校验），然后离线自检：
ES_RALLY_TRACK_PATH="${ES_RALLY_HOME}/benchmarks/tracks/default/geonames"
"${ES_RALLY_VENV}/bin/esrally" list tracks --track-path="${ES_RALLY_TRACK_PATH}" --offline \
  2>&1 | tee "${RESULTS_DIR}/rally_track_check.log"
track_params="number_of_shards:5,number_of_replicas:0,bulk_indexing_clients:8,bulk_size:5000"
"${ES_RALLY_VENV}/bin/esrally" render-track --track-path="${ES_RALLY_TRACK_PATH}" \
  --track-params="${track_params}" --build-flavor=default --offline \
  --output-path="${RESULTS_DIR}/rally_track_rendered.json" \
  2>&1 | tee -a "${RESULTS_DIR}/rally_track_check.log"
python3 scripts/results/check_track.py "${RESULTS_DIR}/rally_track_rendered.json" \
  append-no-conflicts 11396503 265208777 3547613828 \
  2>&1 | tee -a "${RESULTS_DIR}/rally_track_check.log"
```

`track_params` 以默认值为例，实际分别取 `ES_RALLY_SHARDS`、`ES_RALLY_REPLICAS`、`ES_RALLY_BULK_CLIENTS` 和 `ES_RALLY_BULK_SIZE`，与正式测试相同。构建阶段核对渲染后的 33 项任务、报告所需任务及语料元数据。若有任务缺失、重复或禁用了必需指标，构建即失败，详情见 `rally_track_check.log`。

构建完成后，脚本校验 `elasticsearch --version` 输出 `7.10.2` 并写入 `${PERF_ACTUAL_VERSION_FILE}`，将 `esrally --version` 与 `pip freeze` 写入 `${RESULTS_DIR}/esrally_version.txt` 和 `${RESULTS_DIR}/python_dependencies.txt`。`build_variant.json` 顶层保留当前架构安装包的下载地址和 SHA-512，`parameters` 用于跨架构核对负载。

## 启动与测试

### 服务启动（`start` 阶段）

`start` 阶段复用 `build` 创建的同一容器，先只读读取 `/proc/sys/vm/max_map_count` 与主机 CPU 核数记录到 `${RESULTS_DIR}/runtime-context.json`（不写入跨架构比对的 `parameters`），随后在 `${PERF_WORK_DIR}/runtime/node-1/` 下生成单节点配置：

- 使用 `cp -R "${ES_HOME}/config" "${ES_NODE_DIR}/config"` 复制发行包的完整默认配置，保留 `jvm.options` 和 `log4j2.properties`；
- 端口按 `PERF_RUN_ID` 哈希从非特权端口段（`20000` 起步）确定性分配 `ES_HTTP_PORT` 与 `ES_TRANSPORT_PORT = ES_HTTP_PORT + 1`；
- `elasticsearch.yml` 固定写入 `cluster.name: es-perf`、`node.name: node-1`、`network.host: 127.0.0.1`、`discovery.type: single-node`、`bootstrap.memory_lock: false`、`xpack.security.enabled: false`、`xpack.ml.enabled: false`；
- `config/jvm.options.d/heap.options` 固定写入 `-Xms31g` / `-Xmx31g`（由 `ES_HEAP_SIZE` 控制）。

启动命令与就绪条件：

```bash
ES_PATH_CONF="${ES_NODE_DIR}/config" ES_JAVA_HOME="${ES_HOME}/jdk" \
  "${ES_HOME}/bin/elasticsearch" -d -p "${ES_NODE_DIR}/es.pid"

# 轮询 http://127.0.0.1:${ES_HTTP_PORT}/_cluster/health（上限 300s），
# 直到 status == "green" 且 number_of_nodes == 1。
```

### 正式测试（`test` 阶段）

`test` 阶段在同一容器内先确认集群为 `green`，再按轮次（默认 `ES_ROUNDS=1`，支持 `ES_ROUNDS=3` 且轮间执行 `POST /_cache/clear` 与 `POST /_refresh`）以离线模式执行 `esrally race`（并清空代理环境变量防止回环地址被代理拦截）：

```bash
env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
  "${ES_RALLY_VENV}/bin/esrally" race \
    --track-path="${ES_RALLY_TRACK_PATH}" \
    --challenge=append-no-conflicts \
    --pipeline=benchmark-only \
    --target-hosts="127.0.0.1:${ES_HTTP_PORT}" \
    --client-options="timeout:60,use_ssl:false" \
    --track-params="number_of_shards:5,number_of_replicas:0,bulk_indexing_clients:8,bulk_size:5000" \
    --user-tag="env:boostkit,es:7.10.2,arch:${EXPECTED_ARCH},round:${round}" \
    --race-id="boostkit-${SAFE_RUN_ID}-r${round}" \
    --on-error=abort \
    --report-format=csv \
    --report-file="${RESULTS_DIR}/esrally_report_round_${round}.csv" \
    --offline
```

默认 `geonames` / `append-no-conflicts` 包含 `index-append`（8 客户端、bulk size 5000，全量 11,396,503 文档）、`force-merge` 以及 25 项标准检索/聚合/脚本评分/排序/统计任务，单轮耗时约 65–75 分钟。运行中，Actions 的测试步骤会实时显示 Rally worker 的任务开始、完成和同步点。每轮结束后自动归档 `race.json`、完整控制台日志、分轮详细日志和 `esrally_report_round_<r>.csv`，并调用 `/geonames/_refresh`、`/geonames/_count`、`/_cat/indices` 与 `/_cluster/health` 校验文档数完整。若本地需要快速冒烟验证链路，可设置 `ES_RALLY_TEST_MODE=1`（追加 `--test-mode`，结果中会显式标记 `test_mode: true`，不可作正式成绩）。

### 清理边界（`stop` 阶段）

`stop` 阶段在容器销毁前先采集集群健康、节点状态、索引、写入线程池及 ES/Rally 日志到 `${RESULTS_DIR}/diagnostics/`，再按 `es.pid` 优雅停止 Elasticsearch 进程；最后核对容器标签 `boostkit.elasticsearch.run-id == ${PERF_RUN_ID}` 后仅 `docker stop` / `docker rm` 本任务容器，绝不触及宿主机共享缓存、其他任务容器或 `${RESULTS_DIR}`。

### 与测试指导手册的差异

| 差异项 | 手册原文 | 当前适配做法与原因 |
|---|---|---|
| 系统参数修改 | 手册 3.4 节修改 `limits.conf`、`sysctl vm.max_map_count=262144`、`swapoff -a`、关 `firewalld` | 容器化用例禁止修改宿主机内核参数；`nofile=655350`/`nproc=65535` 由容器 `--ulimit` 传入，`vm.max_map_count` 仅只读核查并记录到 `runtime-context.json`。 |
| 监听地址与端口 | 手册 4.2 节写 `network.host: 0.0.0.0` 与默认端口 `9200/9300` | ES 与 ESRally 同容器运行，绑定 `127.0.0.1` 并按 `PERF_RUN_ID` 分配非特权端口，避免宿主机端口冲突及对外暴露未认证接口。 |
| 离线缓存准备 | 手册 5.5 节要求在联网机跑完一次再手工拷贝 `~/.rally/benchmarks` | `build` 阶段自动实现“优先离线缓存、缺失则在线拉取并校验”，保证 `test` 阶段始终 `--offline` 可复现执行。 |
| 默认轮次 | 手册 7.7 节建议连续 3 轮取中位数 | CI 默认 `ES_ROUNDS=1` 以将单次耗时控制在 1.5 小时内；需要多轮时设置 `ES_ROUNDS=3`，解析器自动按中位数聚合。 |
| 测试负载范围 | 手册同时列出官方 `geonames`（默认）与自定义 `es-100g` 骨架 | 本用例默认采用手册主路径官方 `geonames`（`append-no-conflicts`），确保 100% 上游标准可复现。 |

## 结果与报告

| 产物 | 位置 | 用途 |
|---|---|---|
| ESRally 原始日志 | `${RESULTS_DIR}/esrally_race.log`（及分轮日志） | 完整控制台输出，保留原退出码 |
| ESRally 分轮详细日志 | `${RESULTS_DIR}/rally_detail_round_<r>.log` | 本轮 `rally.log` 新增记录，供进度复核与提取 `force-merge` 耗时 |
| ESRally 原始结果 | `${RESULTS_DIR}/race.json`（及 `race_round_<r>.json`） | ESRally 原始 `race.json`，结果复核依据 |
| ESRally CSV 摘要 | `${RESULTS_DIR}/esrally_report_round_<r>.csv` | ESRally 内置 CSV 汇总表 |
| 运行上下文 | `${RESULTS_DIR}/runtime-context.json` | 架构、主机核数、`vm.max_map_count`、容器配额与端口 |
| 归一化指标 | `${RESULTS_DIR}/benchmark_elasticsearch.json` | 共 129 项指标，供 Framework 单架构与跨架构报告读取 |
| 诊断归档 | `${RESULTS_DIR}/diagnostics/` | 结束前采集的集群健康、节点/索引状态与 ES/Rally 日志 |

`scripts/results/parse_esrally.py` 读取每轮 `race.json` 的 `results.op_metrics[]`、`rally_detail_round_<r>.log` 与 `index_count_round_<r>.json`，提取并校验以下 129 项指标。缺失任务、重复任务、任意任务 `error_rate > 0` 或正式模式下文档数不等于 `11,396,503` 均直接失败。

- **写入组（`write`，4 项）**：
  - `write/index_append_docs_per_sec`（`docs/s`，越高越好）：`document_count / (index-append.duration / 1000)`
  - `write/index_append_mb_per_sec`（`MB/s`，越高越好）：`uncompressed_bytes / 1048576 / (index-append.duration / 1000)`
  - `write/index_append_duration_s`（`s`，越低越好）
  - `write/force_merge_duration_s`（`s`，越低越好），取 `race.json` 中的任务耗时，若该操作未出现在报告中，则取本轮详细日志的唯一一条 `force-merge` 完成记录
- **查询与统计组（25 项任务 × 5 项 = 125 项，分入 `cluster_stats`、`search_query`、`search_agg`、`search_script`、`search_sort`）**：
  - `<task>/throughput_ops_s`（`ops/s`，越高越好，取 `throughput.median`）
  - `<task>/latency_mean_ms`、`latency_p50_ms`、`latency_p90_ms`、`latency_p99_ms`（`ms`，越低越好，取 `latency` 的 `mean`/`50_0`/`90_0`/`99_0`）

`results.total_time`、`merge_time`、`store_size`、`young_gc_time`、`old_gc_time` 与 `index-append` 稳态吞吐保留在 `benchmark_elasticsearch.json` 的 `summary` 字段中作辅助诊断。

## 独立执行

在仓库根目录运行；Runner 需具备 Docker 权限，并预留足够的内存（≥ 64 GB，推荐 256 GB）与磁盘空间（≥ 30 GB）：

```bash
bash software/Bigdata/elasticsearch/elasticsearch_test.sh \
  --version 7.10.2 \
  --variant base \
  --results-dir /tmp/elasticsearch-7.10.2-results
```

常用环境变量：

- `ES_OFFLINE_DIR`：离线包目录（默认 `/home/runner/software/elasticsearch`）；
- `ES_ROUNDS`：执行轮次（默认 `1`，设为 `3` 时自动取各指标中位数）；
- `ES_CONTAINER_CPUS` / `ES_CONTAINER_MEMORY` / `ES_HEAP_SIZE`：容器配额与 ES 堆大小（默认 `64` / `256g` / `31g`）；
- `ES_RALLY_TEST_MODE=1`：启用 ESRally `--test-mode` 快速冒烟（仅用于链路验证，不可作正式性能结果）。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`47976795475-1`（结果目录时间 2026-12-08 12:32:24 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47976795475（attempt 1）
- 版本记录时间：`2026-12-08T03:12:54Z`
- 版本：请求 `7.10.2` / 实际 `7.10.2`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：bulk_indexing_clients=8、bulk_size=5000、challenge=append-no-conflicts、elasticsearch_version=7.10.2、esrally_version=2.13.0、heap=31g、nodes=1、number_of_replicas=0、number_of_shards=5、rounds=1、track=geonames、track_branch=7、variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：esrally 2.13.0
- 数据出处：`normalized_result.json`（results 分支 performance-results：Bigdata/elasticsearch/7.10.2/2026-12-08-12-32-24_47976795475-1/aarch64/normalized_result.json）

指标总数：129 项（全部列出，无截断）

#### cluster_stats

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| index-stats/latency_mean_ms | 1.955 | ms | 越小越好 |
| index-stats/latency_p50_ms | 1.901 | ms | 越小越好 |
| index-stats/latency_p90_ms | 2.76 | ms | 越小越好 |
| index-stats/latency_p99_ms | 3.052 | ms | 越小越好 |
| index-stats/throughput_ops_s | 90.05 | ops/s | 越大越好 |
| node-stats/latency_mean_ms | 2.323 | ms | 越小越好 |
| node-stats/latency_p50_ms | 2.281 | ms | 越小越好 |
| node-stats/latency_p90_ms | 3.094 | ms | 越小越好 |
| node-stats/latency_p99_ms | 5.835 | ms | 越小越好 |
| node-stats/throughput_ops_s | 89.99 | ops/s | 越大越好 |

#### search_agg

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| country_agg_cached/latency_mean_ms | 2.068 | ms | 越小越好 |
| country_agg_cached/latency_p50_ms | 2.006 | ms | 越小越好 |
| country_agg_cached/latency_p90_ms | 2.873 | ms | 越小越好 |
| country_agg_cached/latency_p99_ms | 3.117 | ms | 越小越好 |
| country_agg_cached/throughput_ops_s | 98.99 | ops/s | 越大越好 |
| country_agg_uncached/latency_mean_ms | 161.591 | ms | 越小越好 |
| country_agg_uncached/latency_p50_ms | 161.018 | ms | 越小越好 |
| country_agg_uncached/latency_p90_ms | 164.315 | ms | 越小越好 |
| country_agg_uncached/latency_p99_ms | 173.489 | ms | 越小越好 |
| country_agg_uncached/throughput_ops_s | 3.0 | ops/s | 越大越好 |
| large_filtered_terms/latency_mean_ms | 356.708 | ms | 越小越好 |
| large_filtered_terms/latency_p50_ms | 356.182 | ms | 越小越好 |
| large_filtered_terms/latency_p90_ms | 359.151 | ms | 越小越好 |
| large_filtered_terms/latency_p99_ms | 364.23 | ms | 越小越好 |
| large_filtered_terms/throughput_ops_s | 1.1 | ops/s | 越大越好 |
| large_prohibited_terms/latency_mean_ms | 342.642 | ms | 越小越好 |
| large_prohibited_terms/latency_p50_ms | 341.935 | ms | 越小越好 |
| large_prohibited_terms/latency_p90_ms | 345.818 | ms | 越小越好 |
| large_prohibited_terms/latency_p99_ms | 349.613 | ms | 越小越好 |
| large_prohibited_terms/throughput_ops_s | 1.1 | ops/s | 越大越好 |
| large_terms/latency_mean_ms | 352.596 | ms | 越小越好 |
| large_terms/latency_p50_ms | 352.223 | ms | 越小越好 |
| large_terms/latency_p90_ms | 354.956 | ms | 越小越好 |
| large_terms/latency_p99_ms | 358.523 | ms | 越小越好 |
| large_terms/throughput_ops_s | 1.1 | ops/s | 越大越好 |

#### search_query

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| default/latency_mean_ms | 3.066 | ms | 越小越好 |
| default/latency_p50_ms | 3.032 | ms | 越小越好 |
| default/latency_p90_ms | 3.924 | ms | 越小越好 |
| default/latency_p99_ms | 4.364 | ms | 越小越好 |
| default/throughput_ops_s | 49.91 | ops/s | 越大越好 |
| phrase/latency_mean_ms | 1.911 | ms | 越小越好 |
| phrase/latency_p50_ms | 1.919 | ms | 越小越好 |
| phrase/latency_p90_ms | 2.32 | ms | 越小越好 |
| phrase/latency_p99_ms | 2.549 | ms | 越小越好 |
| phrase/throughput_ops_s | 109.88 | ops/s | 越大越好 |
| scroll/latency_mean_ms | 255.008 | ms | 越小越好 |
| scroll/latency_p50_ms | 253.381 | ms | 越小越好 |
| scroll/latency_p90_ms | 260.082 | ms | 越小越好 |
| scroll/latency_p99_ms | 282.39 | ms | 越小越好 |
| scroll/throughput_ops_s | 20.06 | ops/s | 越大越好 |
| term/latency_mean_ms | 2.467 | ms | 越小越好 |
| term/latency_p50_ms | 2.203 | ms | 越小越好 |
| term/latency_p90_ms | 3.541 | ms | 越小越好 |
| term/latency_p99_ms | 3.841 | ms | 越小越好 |
| term/throughput_ops_s | 99.94 | ops/s | 越大越好 |

#### search_script

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| decay_geo_gauss_function_score/latency_mean_ms | 343.007 | ms | 越小越好 |
| decay_geo_gauss_function_score/latency_p50_ms | 342.684 | ms | 越小越好 |
| decay_geo_gauss_function_score/latency_p90_ms | 345.508 | ms | 越小越好 |
| decay_geo_gauss_function_score/latency_p99_ms | 348.994 | ms | 越小越好 |
| decay_geo_gauss_function_score/throughput_ops_s | 1.0 | ops/s | 越大越好 |
| decay_geo_gauss_script_score/latency_mean_ms | 341.28 | ms | 越小越好 |
| decay_geo_gauss_script_score/latency_p50_ms | 340.213 | ms | 越小越好 |
| decay_geo_gauss_script_score/latency_p90_ms | 345.195 | ms | 越小越好 |
| decay_geo_gauss_script_score/latency_p99_ms | 348.73 | ms | 越小越好 |
| decay_geo_gauss_script_score/throughput_ops_s | 1.0 | ops/s | 越大越好 |
| expression/latency_mean_ms | 257.827 | ms | 越小越好 |
| expression/latency_p50_ms | 256.992 | ms | 越小越好 |
| expression/latency_p90_ms | 262.23 | ms | 越小越好 |
| expression/latency_p99_ms | 274.239 | ms | 越小越好 |
| expression/throughput_ops_s | 1.5 | ops/s | 越大越好 |
| field_value_function_score/latency_mean_ms | 104.834 | ms | 越小越好 |
| field_value_function_score/latency_p50_ms | 103.754 | ms | 越小越好 |
| field_value_function_score/latency_p90_ms | 108.093 | ms | 越小越好 |
| field_value_function_score/latency_p99_ms | 123.066 | ms | 越小越好 |
| field_value_function_score/throughput_ops_s | 1.5 | ops/s | 越大越好 |
| field_value_script_score/latency_mean_ms | 156.263 | ms | 越小越好 |
| field_value_script_score/latency_p50_ms | 155.653 | ms | 越小越好 |
| field_value_script_score/latency_p90_ms | 158.611 | ms | 越小越好 |
| field_value_script_score/latency_p99_ms | 163.848 | ms | 越小越好 |
| field_value_script_score/throughput_ops_s | 1.5 | ops/s | 越大越好 |
| painless_dynamic/latency_mean_ms | 325.595 | ms | 越小越好 |
| painless_dynamic/latency_p50_ms | 324.482 | ms | 越小越好 |
| painless_dynamic/latency_p90_ms | 330.8 | ms | 越小越好 |
| painless_dynamic/latency_p99_ms | 339.944 | ms | 越小越好 |
| painless_dynamic/throughput_ops_s | 1.4 | ops/s | 越大越好 |
| painless_static/latency_mean_ms | 322.961 | ms | 越小越好 |
| painless_static/latency_p50_ms | 322.248 | ms | 越小越好 |
| painless_static/latency_p90_ms | 326.765 | ms | 越小越好 |
| painless_static/latency_p99_ms | 338.676 | ms | 越小越好 |
| painless_static/throughput_ops_s | 1.4 | ops/s | 越大越好 |

#### search_sort

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| asc_sort_geonameid/latency_mean_ms | 4.411 | ms | 越小越好 |
| asc_sort_geonameid/latency_p50_ms | 4.397 | ms | 越小越好 |
| asc_sort_geonameid/latency_p90_ms | 4.805 | ms | 越小越好 |
| asc_sort_geonameid/latency_p99_ms | 4.945 | ms | 越小越好 |
| asc_sort_geonameid/throughput_ops_s | 6.02 | ops/s | 越大越好 |
| asc_sort_population/latency_mean_ms | 54.42 | ms | 越小越好 |
| asc_sort_population/latency_p50_ms | 54.239 | ms | 越小越好 |
| asc_sort_population/latency_p90_ms | 55.846 | ms | 越小越好 |
| asc_sort_population/latency_p99_ms | 57.742 | ms | 越小越好 |
| asc_sort_population/throughput_ops_s | 1.51 | ops/s | 越大越好 |
| asc_sort_with_after_geonameid/latency_mean_ms | 73.416 | ms | 越小越好 |
| asc_sort_with_after_geonameid/latency_p50_ms | 72.892 | ms | 越小越好 |
| asc_sort_with_after_geonameid/latency_p90_ms | 74.752 | ms | 越小越好 |
| asc_sort_with_after_geonameid/latency_p99_ms | 79.85 | ms | 越小越好 |
| asc_sort_with_after_geonameid/throughput_ops_s | 6.01 | ops/s | 越大越好 |
| asc_sort_with_after_population/latency_mean_ms | 80.082 | ms | 越小越好 |
| asc_sort_with_after_population/latency_p50_ms | 79.588 | ms | 越小越好 |
| asc_sort_with_after_population/latency_p90_ms | 81.996 | ms | 越小越好 |
| asc_sort_with_after_population/latency_p99_ms | 84.864 | ms | 越小越好 |
| asc_sort_with_after_population/throughput_ops_s | 1.5 | ops/s | 越大越好 |
| desc_sort_geonameid/latency_mean_ms | 5.067 | ms | 越小越好 |
| desc_sort_geonameid/latency_p50_ms | 5.134 | ms | 越小越好 |
| desc_sort_geonameid/latency_p90_ms | 5.473 | ms | 越小越好 |
| desc_sort_geonameid/latency_p99_ms | 5.767 | ms | 越小越好 |
| desc_sort_geonameid/throughput_ops_s | 6.02 | ops/s | 越大越好 |
| desc_sort_population/latency_mean_ms | 52.495 | ms | 越小越好 |
| desc_sort_population/latency_p50_ms | 52.352 | ms | 越小越好 |
| desc_sort_population/latency_p90_ms | 53.193 | ms | 越小越好 |
| desc_sort_population/latency_p99_ms | 55.009 | ms | 越小越好 |
| desc_sort_population/throughput_ops_s | 1.51 | ops/s | 越大越好 |
| desc_sort_with_after_geonameid/latency_mean_ms | 78.243 | ms | 越小越好 |
| desc_sort_with_after_geonameid/latency_p50_ms | 77.326 | ms | 越小越好 |
| desc_sort_with_after_geonameid/latency_p90_ms | 79.614 | ms | 越小越好 |
| desc_sort_with_after_geonameid/latency_p99_ms | 102.147 | ms | 越小越好 |
| desc_sort_with_after_geonameid/throughput_ops_s | 6.01 | ops/s | 越大越好 |

#### write

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| write/force_merge_duration_s | 0.913 | s | 越小越好 |
| write/index_append_docs_per_sec | 162695.9 | docs/s | 越大越好 |
| write/index_append_duration_s | 70.048 | s | 越小越好 |
| write/index_append_mb_per_sec | 48.3 | MB/s | 越大越好 |


### x86_64 · base 变体

- 运行：`50717140670-1`（结果目录时间 2026-12-21 12:04:11 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/50717140670（attempt 1）
- 版本记录时间：`2026-12-21T02:53:28Z`
- 版本：请求 `7.10.2` / 实际 `7.10.2`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：bulk_indexing_clients=8、bulk_size=5000、challenge=append-no-conflicts、elasticsearch_version=7.10.2、esrally_version=2.13.0、heap=31g、nodes=1、number_of_replicas=0、number_of_shards=5、rounds=1、track=geonames、track_branch=7、variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.x86_64
- 测试工具：esrally 2.13.0
- 数据出处：`normalized_result.json`（results 分支 performance-results：Bigdata/elasticsearch/7.10.2/2026-12-21-12-04-11_50717140670-1/x86_64/normalized_result.json）

指标总数：129 项（全部列出，无截断）

#### cluster_stats

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| index-stats/latency_mean_ms | 2.944 | ms | 越小越好 |
| index-stats/latency_p50_ms | 2.917 | ms | 越小越好 |
| index-stats/latency_p90_ms | 3.78 | ms | 越小越好 |
| index-stats/latency_p99_ms | 4.271 | ms | 越小越好 |
| index-stats/throughput_ops_s | 90.02 | ops/s | 越大越好 |
| node-stats/latency_mean_ms | 3.1 | ms | 越小越好 |
| node-stats/latency_p50_ms | 3.013 | ms | 越小越好 |
| node-stats/latency_p90_ms | 4.078 | ms | 越小越好 |
| node-stats/latency_p99_ms | 5.87 | ms | 越小越好 |
| node-stats/throughput_ops_s | 89.97 | ops/s | 越大越好 |

#### search_agg

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| country_agg_cached/latency_mean_ms | 2.497 | ms | 越小越好 |
| country_agg_cached/latency_p50_ms | 2.506 | ms | 越小越好 |
| country_agg_cached/latency_p90_ms | 3.28 | ms | 越小越好 |
| country_agg_cached/latency_p99_ms | 3.963 | ms | 越小越好 |
| country_agg_cached/throughput_ops_s | 99.18 | ops/s | 越大越好 |
| country_agg_uncached/latency_mean_ms | 114.376 | ms | 越小越好 |
| country_agg_uncached/latency_p50_ms | 113.652 | ms | 越小越好 |
| country_agg_uncached/latency_p90_ms | 116.16 | ms | 越小越好 |
| country_agg_uncached/latency_p99_ms | 123.844 | ms | 越小越好 |
| country_agg_uncached/throughput_ops_s | 3.0 | ops/s | 越大越好 |
| large_filtered_terms/latency_mean_ms | 366.657 | ms | 越小越好 |
| large_filtered_terms/latency_p50_ms | 366.138 | ms | 越小越好 |
| large_filtered_terms/latency_p90_ms | 370.447 | ms | 越小越好 |
| large_filtered_terms/latency_p99_ms | 376.407 | ms | 越小越好 |
| large_filtered_terms/throughput_ops_s | 1.1 | ops/s | 越大越好 |
| large_prohibited_terms/latency_mean_ms | 361.528 | ms | 越小越好 |
| large_prohibited_terms/latency_p50_ms | 362.74 | ms | 越小越好 |
| large_prohibited_terms/latency_p90_ms | 365.258 | ms | 越小越好 |
| large_prohibited_terms/latency_p99_ms | 369.106 | ms | 越小越好 |
| large_prohibited_terms/throughput_ops_s | 1.1 | ops/s | 越大越好 |
| large_terms/latency_mean_ms | 364.121 | ms | 越小越好 |
| large_terms/latency_p50_ms | 363.205 | ms | 越小越好 |
| large_terms/latency_p90_ms | 369.289 | ms | 越小越好 |
| large_terms/latency_p99_ms | 374.294 | ms | 越小越好 |
| large_terms/throughput_ops_s | 1.1 | ops/s | 越大越好 |

#### search_query

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| default/latency_mean_ms | 3.572 | ms | 越小越好 |
| default/latency_p50_ms | 3.493 | ms | 越小越好 |
| default/latency_p90_ms | 4.422 | ms | 越小越好 |
| default/latency_p99_ms | 5.221 | ms | 越小越好 |
| default/throughput_ops_s | 49.88 | ops/s | 越大越好 |
| phrase/latency_mean_ms | 2.851 | ms | 越小越好 |
| phrase/latency_p50_ms | 2.839 | ms | 越小越好 |
| phrase/latency_p90_ms | 3.36 | ms | 越小越好 |
| phrase/latency_p99_ms | 3.938 | ms | 越小越好 |
| phrase/throughput_ops_s | 109.86 | ops/s | 越大越好 |
| scroll/latency_mean_ms | 244.972 | ms | 越小越好 |
| scroll/latency_p50_ms | 244.51 | ms | 越小越好 |
| scroll/latency_p90_ms | 252.798 | ms | 越小越好 |
| scroll/latency_p99_ms | 267.556 | ms | 越小越好 |
| scroll/throughput_ops_s | 20.06 | ops/s | 越大越好 |
| term/latency_mean_ms | 2.894 | ms | 越小越好 |
| term/latency_p50_ms | 2.819 | ms | 越小越好 |
| term/latency_p90_ms | 3.338 | ms | 越小越好 |
| term/latency_p99_ms | 4.178 | ms | 越小越好 |
| term/throughput_ops_s | 99.91 | ops/s | 越大越好 |

#### search_script

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| decay_geo_gauss_function_score/latency_mean_ms | 262.899 | ms | 越小越好 |
| decay_geo_gauss_function_score/latency_p50_ms | 262.007 | ms | 越小越好 |
| decay_geo_gauss_function_score/latency_p90_ms | 265.571 | ms | 越小越好 |
| decay_geo_gauss_function_score/latency_p99_ms | 272.318 | ms | 越小越好 |
| decay_geo_gauss_function_score/throughput_ops_s | 1.0 | ops/s | 越大越好 |
| decay_geo_gauss_script_score/latency_mean_ms | 265.801 | ms | 越小越好 |
| decay_geo_gauss_script_score/latency_p50_ms | 264.875 | ms | 越小越好 |
| decay_geo_gauss_script_score/latency_p90_ms | 270.756 | ms | 越小越好 |
| decay_geo_gauss_script_score/latency_p99_ms | 279.53 | ms | 越小越好 |
| decay_geo_gauss_script_score/throughput_ops_s | 1.0 | ops/s | 越大越好 |
| expression/latency_mean_ms | 196.212 | ms | 越小越好 |
| expression/latency_p50_ms | 195.01 | ms | 越小越好 |
| expression/latency_p90_ms | 201.577 | ms | 越小越好 |
| expression/latency_p99_ms | 211.032 | ms | 越小越好 |
| expression/throughput_ops_s | 1.5 | ops/s | 越大越好 |
| field_value_function_score/latency_mean_ms | 87.607 | ms | 越小越好 |
| field_value_function_score/latency_p50_ms | 86.155 | ms | 越小越好 |
| field_value_function_score/latency_p90_ms | 91.143 | ms | 越小越好 |
| field_value_function_score/latency_p99_ms | 107.536 | ms | 越小越好 |
| field_value_function_score/throughput_ops_s | 1.51 | ops/s | 越大越好 |
| field_value_script_score/latency_mean_ms | 106.261 | ms | 越小越好 |
| field_value_script_score/latency_p50_ms | 105.23 | ms | 越小越好 |
| field_value_script_score/latency_p90_ms | 108.744 | ms | 越小越好 |
| field_value_script_score/latency_p99_ms | 125.564 | ms | 越小越好 |
| field_value_script_score/throughput_ops_s | 1.5 | ops/s | 越大越好 |
| painless_dynamic/latency_mean_ms | 224.724 | ms | 越小越好 |
| painless_dynamic/latency_p50_ms | 223.432 | ms | 越小越好 |
| painless_dynamic/latency_p90_ms | 230.802 | ms | 越小越好 |
| painless_dynamic/latency_p99_ms | 243.038 | ms | 越小越好 |
| painless_dynamic/throughput_ops_s | 1.4 | ops/s | 越大越好 |
| painless_static/latency_mean_ms | 226.015 | ms | 越小越好 |
| painless_static/latency_p50_ms | 223.011 | ms | 越小越好 |
| painless_static/latency_p90_ms | 232.365 | ms | 越小越好 |
| painless_static/latency_p99_ms | 246.516 | ms | 越小越好 |
| painless_static/throughput_ops_s | 1.4 | ops/s | 越大越好 |

#### search_sort

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| asc_sort_geonameid/latency_mean_ms | 4.418 | ms | 越小越好 |
| asc_sort_geonameid/latency_p50_ms | 4.43 | ms | 越小越好 |
| asc_sort_geonameid/latency_p90_ms | 4.844 | ms | 越小越好 |
| asc_sort_geonameid/latency_p99_ms | 5.137 | ms | 越小越好 |
| asc_sort_geonameid/throughput_ops_s | 6.02 | ops/s | 越大越好 |
| asc_sort_population/latency_mean_ms | 42.165 | ms | 越小越好 |
| asc_sort_population/latency_p50_ms | 41.968 | ms | 越小越好 |
| asc_sort_population/latency_p90_ms | 42.995 | ms | 越小越好 |
| asc_sort_population/latency_p99_ms | 47.288 | ms | 越小越好 |
| asc_sort_population/throughput_ops_s | 1.51 | ops/s | 越大越好 |
| asc_sort_with_after_geonameid/latency_mean_ms | 57.744 | ms | 越小越好 |
| asc_sort_with_after_geonameid/latency_p50_ms | 57.253 | ms | 越小越好 |
| asc_sort_with_after_geonameid/latency_p90_ms | 58.649 | ms | 越小越好 |
| asc_sort_with_after_geonameid/latency_p99_ms | 73.227 | ms | 越小越好 |
| asc_sort_with_after_geonameid/throughput_ops_s | 6.01 | ops/s | 越大越好 |
| asc_sort_with_after_population/latency_mean_ms | 61.615 | ms | 越小越好 |
| asc_sort_with_after_population/latency_p50_ms | 61.054 | ms | 越小越好 |
| asc_sort_with_after_population/latency_p90_ms | 62.75 | ms | 越小越好 |
| asc_sort_with_after_population/latency_p99_ms | 79.041 | ms | 越小越好 |
| asc_sort_with_after_population/throughput_ops_s | 1.5 | ops/s | 越大越好 |
| desc_sort_geonameid/latency_mean_ms | 4.902 | ms | 越小越好 |
| desc_sort_geonameid/latency_p50_ms | 4.902 | ms | 越小越好 |
| desc_sort_geonameid/latency_p90_ms | 5.427 | ms | 越小越好 |
| desc_sort_geonameid/latency_p99_ms | 5.755 | ms | 越小越好 |
| desc_sort_geonameid/throughput_ops_s | 6.02 | ops/s | 越大越好 |
| desc_sort_population/latency_mean_ms | 42.892 | ms | 越小越好 |
| desc_sort_population/latency_p50_ms | 41.467 | ms | 越小越好 |
| desc_sort_population/latency_p90_ms | 42.749 | ms | 越小越好 |
| desc_sort_population/latency_p99_ms | 67.335 | ms | 越小越好 |
| desc_sort_population/throughput_ops_s | 1.51 | ops/s | 越大越好 |
| desc_sort_with_after_geonameid/latency_mean_ms | 62.159 | ms | 越小越好 |
| desc_sort_with_after_geonameid/latency_p50_ms | 61.986 | ms | 越小越好 |
| desc_sort_with_after_geonameid/latency_p90_ms | 63.526 | ms | 越小越好 |
| desc_sort_with_after_geonameid/latency_p99_ms | 66.056 | ms | 越小越好 |
| desc_sort_with_after_geonameid/throughput_ops_s | 6.01 | ops/s | 越大越好 |

#### write

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| write/force_merge_duration_s | 0.423 | s | 越小越好 |
| write/index_append_docs_per_sec | 207999.9 | docs/s | 越大越好 |
| write/index_append_duration_s | 54.791 | s | 越小越好 |
| write/index_append_mb_per_sec | 61.75 | MB/s | 越大越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
