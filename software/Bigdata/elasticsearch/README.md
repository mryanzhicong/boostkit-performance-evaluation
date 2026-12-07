# Elasticsearch 7.10.2 100G 性能测试（基础版）

本用例在 x86_64、aarch64 上使用同一个 Elasticsearch `7.10.2` 官方 tar 包，在本次任务的 openEuler
24.03 LTS SP4 私有容器内以 **4 个实例**、**64 vCPU / 256 GiB** 的形式部署单集群，用预置的 es-perf
写入约 100 GB（1 亿 × 1 KB）数据，再执行 8 类查询各 10 万次，按墙钟时间统计写入吞吐与查询 QPS/延迟。
容器不启用 `--privileged`；宿主只调整 `vm.max_map_count` 与 `vm.swappiness` 两个参数，并在结束时还原，
其余系统配置（swap、SELinux、firewalld、limits.conf）不做任何修改。

结构参考 `software/AI/lance/`。软件入口为 `elasticsearch_test.sh`；Framework 按 `case.yaml` 调用
`scripts/builders/dispatch.sh` 与 `scripts/stages/`。`base` 为上游原版、开箱配置；`optimized`
尚未实现，选择后明确失败，不回退基础版。

## 软件与测试工具

| 项目 | 来源与版本 | 位置 |
|---|---|---|
| Elasticsearch | 官方 `elasticsearch-7.10.2-linux-<arch>.tar.gz`（aarch64 315846360 B，x86_64 318808405 B），SHA-512 按架构固定 | 优先 `/home/runner/software/elasticsearch/` 同名归档，缺失才从 `https://artifacts.elastic.co/downloads/elasticsearch/` 下载；解到 `${PERF_WORK_DIR}/elasticsearch-7.10.2` |
| es-perf | 预置测试包（`com.huawei.fusioninsight.es.performance.ESPerformanceMain`） | 优先 `/home/runner/software/elasticsearch/es-perf/`，也接受同目录 `es-perf*.zip`；构建阶段复制到 `${PERF_WORK_DIR}/es-perf` |
| JDK | ES 7.10.2 自带 JDK（`${ES_HOME}/jdk`） | 不额外安装 |
| 容器镜像 | openEuler 24.03 LTS SP4 官方 Docker 归档 | 优先 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载 |

es-perf 不是公开下载的产物：只有预置目录存在可用工具时用例才会开始，否则构建阶段直接失败并打印
所需路径。

## 构建与容器

容器名 `boostkit-elasticsearch-<arch>-<PERF_RUN_ID>`，label
`boostkit.elasticsearch.run-id=<PERF_RUN_ID>`。资源与网络按手册口径：

```bash
mkdir -p "${PERF_WORK_DIR}/home"
docker run --detach --name "${ES_CONTAINER_NAME}" \
  --label "boostkit.elasticsearch.run-id=${PERF_RUN_ID}" --network=host \
  --ulimit "nofile=655350:655350" \
  --cpus=64 --memory=256g \
  --user "$(id -u):$(id -g)" \
  --env "HOME=${PERF_WORK_DIR}/home" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  --mount "type=bind,source=/home/runner/software/elasticsearch,target=/home/runner/software/elasticsearch,readonly" \
  "${ES_CONTAINER_IMAGE}" sleep infinity
```

- **不使用 `--privileged`**。宿主只改两个参数，且 `start` 记录、`stop` 还原：
  `vm.max_map_count`（设置为 262144）与 `vm.swappiness`（设置为 0），原值写入
  `host_tuning.state`。swap、SELinux、firewalld、`/etc/security/limits.conf` 一概不动；
  文件句柄与进程数改用容器参数 `--ulimit nofile=655350:655350 --ulimit nproc=65535:65535`。
  需要 Runner 具备免密 sudo，失败时 `start` 直接非零退出。
- 容器以 Runner 的 UID/GID 运行；`ES_PATH_CONF` 指向任务私有目录，数据与日志都在
  `${PERF_WORK_DIR}/runtime/node-0N/` 下。
- `--cpus` / `--memory` / `--heap` / 实例数都可以用 `ES_CONTAINER_CPUS`、`ES_CONTAINER_MEMORY`、
  `ES_HEAP_SIZE`、`ES_INSTANCES` 覆盖，实际取值记入 `build_variant.json`。

容器内只装最小依赖（`tar gzip curl coreutils findutils which procps-ng`），ES 与 es-perf 都来自预置或
固定来源：

```bash
# 归档：预置优先，缺失下载，两种来源都验 SHA-512
cp "/home/runner/software/elasticsearch/elasticsearch-7.10.2-linux-${arch}.tar.gz" "${ES_ARCHIVE}"
sha512sum -c <<< "<sha512>  ${ES_ARCHIVE}"
tar -xzf "${ES_ARCHIVE}" -C "${PERF_WORK_DIR}"

# es-perf：目录或 zip 二选一，复制到任务私有目录
cp -a /home/runner/software/elasticsearch/es-perf "${PERF_WORK_DIR}/es-perf"
```

构建结束在容器内执行 `${ES_HOME}/bin/elasticsearch --version`，输出必须包含 `7.10.2`，然后写
`actual-version.txt`。

## 数据准备与测试

`start` 阶段为 4 个实例生成独立配置（集群名 `my-application`，节点 `node-01`～`node-04`，
8 主分片、1 副本，堆 31 GiB），端口按 run ID 派生：HTTP 端口为
`20000 + (cksum("${PERF_RUN_ID}") % 3000) * 10` 起的连续 4 个，transport 端口为其后 4 个。

```yaml
cluster.name: my-application
node.name: node-01
node.roles: [ master, data, ingest ]
path.data: ${PERF_WORK_DIR}/runtime/node-01/data
path.logs: ${PERF_WORK_DIR}/runtime/node-01/logs
network.host: 0.0.0.0
http.port: ${HTTP_PORT}
transport.port: ${TRANSPORT_PORT}
discovery.seed_hosts: ["127.0.0.1:9301", "127.0.0.1:9302", "127.0.0.1:9303", "127.0.0.1:9304"]
cluster.initial_master_nodes: ["node-01", "node-02", "node-03", "node-04"]
bootstrap.memory_lock: false
xpack.security.enabled: false
```

实例通过 `docker exec` 以 `-d -p` 方式拉起，随后有界等待 `_cluster/health` 变为 `green`
（默认最多 900 s）。

`test` 阶段按手册顺序执行：

1. 创建索引（不存在时）：`PUT /index0 {"settings":{"number_of_shards":8,"number_of_replicas":1}}`；
2. 写入：es-perf `isIndex=0`、`processRecordNum=100000000`、`singleRecordData=1000`、`threadNum=100`，
   `httpUrl` 指向 4 个实例；墙钟计时写入 `elasticsearch_timings.tsv`；
3. 校验：`_refresh` 后 `_count` 必须达到 1 亿；
4. 查询：`isIndex=1`、`processRecordNum=100000`，依次执行 `a1 a3 m1 m3 m5 s1 s3 default`
   八类查询，各自墙钟计时；
5. 解析：`parse_es.py` 生成指标文档。

```bash
# 写入（节选）
java -cp "conf/*:libs/*" com.huawei.fusioninsight.es.performance.ESPerformanceMain
# 查询（每类一次）
sed -i 's/^isIndex=.*/isIndex=1/;s/^processRecordNum=.*/processRecordNum=100000/;s/^queryType=.*/queryType=a1/' conf/espara.properties
java -cp "conf/*:libs/*" com.huawei.fusioninsight.es.performance.ESPerformanceMain
```

### 与参考材料的差异

| 项目 | 参考手册 | 本用例 | 原因 |
|---|---|---|---|
| 镜像 | 手册内 `Dockerfile` 基于 `openeuler/openeuler:22.03-lts` 自建 `es-7.10.2:latest` | 仓库规范镜像 openEuler 24.03 LTS **SP4**，容器内解包官方 ES tar | 与仓库其他用例统一，且不依赖私有镜像仓库 |
| 特权 | `--privileged` | 不启用 | 仓库规范禁止；ES 不需要特权，`nofile` 在创建容器时设置 |
| 宿主调优 | `sysctl vm.max_map_count`、`vm.swappiness`、`swapoff`、`limits.conf`、SELinux、firewalld | **只改 `vm.max_map_count` 与 `vm.swappiness`**，开始设置、结束还原；其余不动，`nofile/nproc` 通过 `--ulimit` 作用于容器 | 用户明确只允许这两个参数；限制进入容器而不是改系统文件 |
| 路径 | `/data/es-config`、`/data/data1..4/es` | `${PERF_WORK_DIR}/runtime/node-0N/` | 任务私有目录，避免跨任务串扰 |
| 端口 | 固定 9201–9204 / 9301–9304 | 按 run ID 派生 4 组 HTTP + 4 组 transport | 并行任务不冲突 |
| 工具 | `es-perf` 从“测试工具包仓库或项目提供的链接”获取 | 只读预置目录 `/home/runner/software/elasticsearch/` | 无公开下载地址，缺失即失败 |
| 资源 | 64U / 256G，`--cpuset-cpus=0-63` | 64U / 256G，不绑定具体 CPU 集合；每实例 `node.processors: 16` | 不写死机器核编号；实际值记录在构建产物 |
| 数据盘 | 4 块 NVMe，每实例 `path.data` 跨 4 个目录 | 每实例 1 个数据目录，位于任务私有 `runtime/node-0N/data` | Runner 磁盘布局未知；多条 `path.data` 需要多块盘才有意义 |
| 堆配置 | 直接改 `jvm.options` | `jvm.options.d/heap.options` 覆盖 `-Xms/-Xmx` | 不改上游包内文件，效果相同 |
| 数据量 | 1 亿 × 1 KB ≈ 100 GB，1 副本 | 相同 | 严格按 100G 口径 |

## 结果与报告

| 结果 | 位置 | 用途 |
|---|---|---|
| 写入原始日志 | `${RESULTS_DIR}/write_100g.log` | es-perf 完整输出 |
| 查询原始日志 | `${RESULTS_DIR}/query_<type>.log` | 8 类查询各自输出 |
| 墙钟计时 | `${RESULTS_DIR}/elasticsearch_timings.tsv` | 写入与各类查询的毫秒耗时 |
| 文档数 | `${RESULTS_DIR}/elasticsearch_count.json` | 写入后 `_count` 原始响应 |
| 归一化指标 | `${RESULTS_DIR}/benchmark_elasticsearch.json` | Framework 读取的指标 |
| 运行诊断 | `${RESULTS_DIR}/diagnostics/` | 集群健康、索引状态、各实例日志 |

指标共 27 项：写入 3 项（`write/elapsed_s`、`write/docs_per_sec`、`write/mb_per_sec`），8 类查询各 3 项
（`query_<type>/elapsed_s`、`qps`、`latency_ms`）。写入吞吐按 1 亿文档与 `docs × 1000 B` 计算，
查询 QPS 与平均延迟按 10 万次操作和墙钟时间计算；`parameters` 只记录实例数、分片、副本、文档数、
单文档字节数与查询次数等固定负载，不含端口等环境相关值。

解析器要求：写入计时存在且为正、`_count` 不小于 1 亿、8 类查询计时齐全、数值有限为正；缺项直接非零
退出，不生成“成功”指标。

## 独立执行

全量只在 Runner 上执行（写入 100 GB + 8 类查询，耗时以小时计）：

```bash
bash software/Bigdata/elasticsearch/elasticsearch_test.sh \
  --version 7.10.2 --variant base \
  --results-dir /home/runner/elasticsearch-results
```

独立入口依次构建、启动、写入、查询、停止容器，并在结果目录写出 `results.json`、`status.json` 和
`report.md`；工作目录默认位于 `/home/runner/boostkit-perf/elasticsearch/local-<运行 ID>/`，正常结束后
清理该私有目录，`--keep-workdir` 保留现场。**不要在本地运行**：本用例没有缩小负载的快速档，
100 GB 写入与 8 类查询只适合在 Runner 上做正式验证。
