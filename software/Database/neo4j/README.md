# Neo4j 4.4.24 LDBC SNB Interactive SF10 性能测试

本用例使用 Neo4j Community 4.4.24、LDBC SNB Interactive v1 官方 Driver 和 Cypher adapter。数据库和 Driver 位于同一任务的两个私有容器，通过任务专属 bridge 网络使用 Bolt 通信。数据库和 Driver 使用不同 NUMA 节点上的完整 SMT2 物理核。

独立入口为 `neo4j_test.sh`。Framework 按 `case.yaml` 调用构建分流和阶段脚本。`base` 使用上游原版，`optimized` 入口目前返回错误。

## 软件与测试工具

| 项目 | 来源与版本 | 位置 |
|---|---|---|
| Neo4j 与服务端 Java | [官方 Neo4j 4.4.24 Community 镜像](https://hub.docker.com/_/neo4j)，Temurin 11.0.20+8 | 数据库容器，优先使用本地同 ID 镜像，其次加载 `/home/runner/software/neo4j/neo4j-4.4.24-community.<架构>.tar` |
| LDBC Driver | [1.2.0，提交 4cd13735](https://github.com/ldbc/ldbc_snb_interactive_v1_driver/tree/4cd13735f964406ad34f34ccd5bef4d6e6c284d0) | 构建于 Driver 容器，源码在任务目录的 `driver/` |
| Cypher adapter | [1.2.0-SNAPSHOT，提交 faee974f](https://github.com/ldbc/ldbc_snb_interactive_v1_impls/tree/faee974fd8f2648abafb3e471fd8be779ca947d5) | 构建于 Driver 容器，源码在任务目录的 `impls/` |
| Driver Java | BiSheng JDK 8u482-b13，架构后缀 `x64` 或 `aarch64` | 优先读取 `/home/runner/software/neo4j/bisheng-jdk-8u482-b13-linux-<后缀>.tar.gz` |
| Driver 容器 | [openEuler 24.03 LTS SP4 官方镜像归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<架构>.tar.xz` |

上游源码预置文件沿用 `ldbc_snb_interactive_v1_driver-<完整提交>.tar.gz` 和 `ldbc_snb_interactive_v1_impls-<完整提交>.tar.gz`，放在 `/home/runner/software/neo4j/`。缺失时从 `https://codeload.github.com/ldbc/<仓库>/tar.gz/<完整提交>` 下载。BiSheng JDK 缺失时从 `https://repo.huaweicloud.com/kunpeng/archive/compiler/bisheng_jdk/` 下载同名归档。各归档 SHA-256 固定在[基础版构建脚本](scripts/builders/base.sh)，数据校验值见 [SF10 清单](scripts/sf10-inputs.txt)。

| 架构 | Neo4j 平台镜像 manifest | Docker image ID |
|---|---|---|
| x86_64 | `sha256:4e263576afd9694d54d411b3d9dbd1ad11a6627cae25a63ede20566b5813f5b0` | `sha256:0078ab4e9e4976ab06453f01b57d4975e5224528b6f5c2d414f871d5d1fa6fc6` |
| aarch64 | `sha256:b133c2a9b52e6272811aa4f44355dea41c204fb8eccd166fb36fbaab0688226e` | `sha256:05e408e84f33921d1ce862ec3ceacdb33b9591c4856863f287b082c406d01d9d` |

## 构建与容器

`build` 创建容器并记录 CID，后续阶段复用这两个容器。普通命令使用 Runner UID/GID，工作目录和结果目录以原路径挂载。数据库监听任务网络的 `neo4j-db:39687`，HTTP 监听数据库容器内的 `127.0.0.1:39474`。任务网络由运行 ID 命名，两个容器的 `nofile` 软硬上限均为 1,048,576。

下例为直连环境。`TASK=boostkit-neo4j-${EXPECTED_ARCH}-${PERF_RUN_ID}`，`DB_IMAGE` 为上表的镜像 ID，`DRIVER_IMAGE` 为校验后使用 `docker load --input` 加载的 openEuler 镜像 ID。Neo4j 本地镜像缺失时，脚本通过 `docker load --input` 读取预置包，或按 manifest digest 从 `docker.io` 拉取；直连失败时回退到 `docker.1ms.run` 的同 digest 镜像，并核对对应 ID 和架构。

```bash
docker network create --label "boostkit.neo4j.run-id=${PERF_RUN_ID}" "${TASK}-network"
common=(--init --network "${TASK}-network" --user "$(id -u):$(id -g)"
  --label "boostkit.neo4j.run-id=${PERF_RUN_ID}" --ulimit nofile=1048576:1048576
  --volume "${PERF_WORK_DIR}:${PERF_WORK_DIR}:z" --volume "${RESULTS_DIR}:${RESULTS_DIR}:z"
  --env "HOME=${PERF_WORK_DIR}/home" --env "TMPDIR=${PERF_WORK_DIR}/tmp" --entrypoint /bin/bash)
docker create "${common[@]}" --name "${TASK}-db" --network-alias neo4j-db \
  --cidfile "${PERF_WORK_DIR}/db.cid" --env "NEO4J_CONF=${PERF_WORK_DIR}/conf" --env NEO4J_SHUTDOWN_TIMEOUT=45 \
  --volume "${PERF_WORK_DIR}/db-data:/data:z" --volume "${PERF_WORK_DIR}/converted:/import:z" \
  --volume "${PERF_WORK_DIR}/db-logs:/logs:z" "${DB_IMAGE}" -c 'exec sleep infinity'
docker create "${common[@]}" --name "${TASK}-driver" --cidfile "${PERF_WORK_DIR}/driver.cid" \
  "${DRIVER_IMAGE}" -c 'exec sleep infinity'
docker start "$(cat "${PERF_WORK_DIR}/db.cid")" "$(cat "${PERF_WORK_DIR}/driver.cid")"
```

Neo4j 预置目录由 `NEO4J_PACKAGE_DIR`、`NEO4J_DATASET_DIR` 和 `NEO4J_IMAGE_DIR` 指定，默认分别为 `/home/runner/software/neo4j`、其中的 `sf10/`，以及 openEuler 预置目录。下载使用 `curl -fsSL --retry 3 --connect-timeout 20 --max-time 7200`，通过校验后才解包。设置 `PERF_PROXY` 时向下载及 Driver 容器内的 `dnf`、Maven 传入代理；如果 `NEO4J_CA_DIR`（默认 `/home/runner/software/anchors`）存在，则只读挂载到 Driver 的 CA 路径并更新容器信任库。

以下为 Driver 构建命令。 `DRIVER_CID` 来自 `driver.cid`，`JAVA_HOME` 为解包后的 `${PERF_WORK_DIR}/bisheng-jdk1.8.0_482`。脚本将已校验的 JDK 和源码归档放在任务的 `inputs/`。下方 `JDK_ARCHIVE`、`DRIVER_ARCHIVE` 和 `IMPLS_ARCHIVE` 为该目录下的完整归档路径。Maven 本地仓库存放于任务目录。

```bash
docker exec --user 0 -e HOME=/root -e TMPDIR=/tmp "${DRIVER_CID}" \
  dnf -y install maven curl tar gzip coreutils zstd
docker exec "${DRIVER_CID}" tar -xzf "${JDK_ARCHIVE}" -C "${PERF_WORK_DIR}"
docker exec "${DRIVER_CID}" mkdir -- "${PERF_WORK_DIR}/driver" "${PERF_WORK_DIR}/impls"
docker exec "${DRIVER_CID}" tar -xzf "${DRIVER_ARCHIVE}" --strip-components=1 -C "${PERF_WORK_DIR}/driver"
docker exec "${DRIVER_CID}" tar -xzf "${IMPLS_ARCHIVE}" --strip-components=1 -C "${PERF_WORK_DIR}/impls"
docker exec "${DRIVER_CID}" env "JAVA_HOME=${JAVA_HOME}" \
  mvn -B "-Dmaven.repo.local=${PERF_WORK_DIR}/maven" -f "${PERF_WORK_DIR}/driver/pom.xml" clean install -DskipTests
docker exec "${DRIVER_CID}" env "JAVA_HOME=${JAVA_HOME}" \
  mvn -B "-Dmaven.repo.local=${PERF_WORK_DIR}/maven" -f "${PERF_WORK_DIR}/impls/pom.xml" -Pcypher clean package -DskipTests
```

## 数据准备与测试

| SF10 输入 | 下载 | 预置位置 |
|---|---|---|
| 初始图 | [social_network-sf10-CsvComposite-LongDateFormatter.tar.zst](https://datasets.ldbcouncil.org/snb-interactive-v1/social_network-sf10-CsvComposite-LongDateFormatter.tar.zst) | `/home/runner/software/neo4j/sf10/` |
| 更新流 | [social_network-sf10-numpart-1.tar.zst](https://datasets.ldbcouncil.org/snb-interactive-v1-updates/social_network-sf10-numpart-1.tar.zst) | 同上 |
| 替换参数 | [substitution_parameters-sf10.tar.zst](https://datasets.ldbcouncil.org/snb-interactive-v1-parameters/substitution_parameters-sf10.tar.zst) | 同上 |

三个归档压缩后共约 3.41 GB。Driver 容器以 `tar --no-same-owner --zstd -xf -` 解压，运行原版 `cypher/scripts/convert-csvs.sh`，以 `NEO4J_VANILLA_CSV_DIR` 指向解压的初始图，`NEO4J_CONVERTED_CSV_DIR` 指向任务的 `converted/`。数据库容器运行 `neo4j-admin import`，使用原版 `import-to-neo4j.sh` 的 `--id-type=INTEGER`、31 项节点与关系映射和 `--delimiter '|'`，转换结果挂载到 `/import`。

`start` 以 4C16G 启动数据库，通过认证的 `cypher-shell` 执行 `RETURN 1` 检查 Bolt，并执行[指导中的建索引语句](scripts/indexes.cypher)。初始库须满足 18 项索引在线、29,987,835 节点和 176,623,433 关系。首次停库后保留基线及逐文件 SHA-256，每轮从该基线恢复并校验。每轮还核对各节点标签、关系类型的计数是否与首次建库一致。

`DB_CID` 来自 `db.cid`，密码从 `${PERF_WORK_DIR}/private/password` 读取。首次运行在启动前用 `neo4j-admin set-initial-password` 设置认证；下方是设置认证后的启动和检查命令。脚本最多尝试 120 次，每次失败后间隔 1 秒。

```bash
docker exec "${DB_CID}" neo4j start
docker exec -i "${DB_CID}" sh -c '
  NEO4J_PASSWORD=$(cat "$1") || exit 1
  export NEO4J_PASSWORD
  exec cypher-shell -a bolt://127.0.0.1:39687 -u neo4j --format plain "RETURN 1 AS ready;"
' neo4j "${PERF_WORK_DIR}/private/password"
```

| 规格 | 数据库 CPU | 内存及 swap 上限 | Java 堆 | Page cache |
|---|---|---|---|---|
| 4C16G | 同一 NUMA 节点的 2 个 SMT2 核 | 16 GiB | 4 GiB | 8 GiB |
| 16C64G | 同一 NUMA 节点的 8 个 SMT2 核 | 64 GiB | 16 GiB | 32 GiB |

Driver 在另一个 NUMA 节点使用 16 个完整 SMT2 核、32 个逻辑 CPU，JVM 使用 `-Xmx8G`。脚本从可用 CPU 和 SMT 拓扑选取这两组资源，通过 Docker `--cpuset-cpus` 和 `--cpuset-mems` 约束；数据库还设置 `--cpus`、`--memory`、`--memory-swap`。实际 CPU 清单记录在 `cpu-layout.json`。

每台 Runner 测 24 轮。每个重复轮次依次测试 8×、4×、2×、1×，每档先 4C16G 后 16C64G。四档 TCR 依次为 0.07、0.14、0.28、0.56。所有轮次使用 16 个读 worker、6,000 扫描预算预热和 30,994 扫描预算测量。Driver 按原版调度执行 29 类操作，使用 SF10 的 466 ms 更新基准间隔和 14 类 IC 频率。`short_read_dissipation=0.2`、`update_parser=CHAR_SEEKER`、`sk=0`，每轮预热和测量共享该轮初始库。

```bash
docker exec -w "${PERF_WORK_DIR}/impls/cypher" "${DRIVER_CID}" env \
  "PATH=${JAVA_HOME}/bin:/usr/bin:/bin" "JAVA_HOME=${JAVA_HOME}" \
  "JAVA_TOOL_OPTIONS=-Xmx8G -Duser.language=en -Duser.country=US -Duser.timezone=UTC -Djava.io.tmpdir=${WORK_ROUND}/tmp -Xloggc:${RESULT_ROUND}/driver-gc.log -XX:+PrintGCDetails -XX:+PrintGCDateStamps" \
  timeout --signal=TERM --kill-after=20s 3500s bash driver/benchmark.sh "${WORK_ROUND}/benchmark.properties"
```

`WORK_ROUND` 为任务目录内的 `runs/<规格>-x<负载>-r<轮次>`，`RESULT_ROUND` 为结果目录下的同名 `rounds/` 子目录。脚本从官方模板生成本轮 properties，填入 Bolt 地址、认证、SF10 路径和负载参数，并追加官方频率文件。配置和未经脱敏的 Driver 日志留在任务工作目录。每轮 Driver 上限 3500 秒，24 轮上限约 23 小时 20 分钟，另计构建、导入、索引及基线恢复。工作盘需要容纳归档、解包和转换后的 CSV，以及初始库和运行库两份副本。

### 与测试指导的差异

| 项目 | 当前做法与原因 |
|---|---|
| 部署 | 使用现有 Docker daemon 管理两个任务容器。Driver 从任务私有 bridge 连接数据库，保留独立的 CPU 与 NUMA 资源。 |
| 导入 | 保留原版导入参数，在任务数据库容器内直接执行 `neo4j-admin import`，导入前创建全新的私有数据目录。 |
| 清理 | Framework 核对 CID 和任务标签，保存诊断日志、停止服务，并移除该任务的两个容器及网络。 |

## 结果与报告

| 结果 | 位置 | 用途 |
|---|---|---|
| Driver 原始输出 | `${RESULTS_DIR}/rounds/` | 分轮保留预热和测量 CSV、Driver JSON、可用的验证 JSON、脱敏运行日志、GC 日志和退出码 |
| 环境及诊断 | `${RESULTS_DIR}/cpu-layout.json`、`build.log`、`service-logs/` | 记录资源隔离、构建和服务清理 |
| 结构化指标 | `${RESULTS_DIR}/benchmark_neo4j.json` | 每档三轮吞吐均值、最小值、最大值、样本 CV，以及各操作的合并 mean 和 nearest-rank p99 |

吞吐以测量 CSV 的实际操作数除以时间包络计算。结束时间取所有操作中 `actual_start_time × 1000 + duration` 的最大值，起点取最早实际启动时间。耗时由微秒换算为 ms，逐操作统计合并三轮测量样本。吞吐以 ops/s 记录，方向为越大越好；延迟以 ms 记录，方向为越小越好。报告按规格和负载分组。预热 CSV 留作诊断；报告注明未观测到的操作类型及已观测样本数。

## 独立执行

在仓库根目录运行，建议使用符合拓扑要求且磁盘空间充足的专用 Runner。设置 `PERF_WORK_DIR` 指向该 Runner 上新建或空闲的私有工作目录。

```bash
PERF_WORK_DIR=/home/runner/boostkit-perf/neo4j/sf10-local-work \
  bash software/Database/neo4j/neo4j_test.sh --version 4.4.24 --variant base \
    --results-dir /home/runner/neo4j-sf10-results
```

独立入口依次构建、初始化、测试和清理，写入 `status.json`，成功时另生成 `results.json` 和 `report.md`。调用者传入的工作目录由调用者管理，添加 `--keep-workdir` 可保留独立入口自行创建的工作目录。
