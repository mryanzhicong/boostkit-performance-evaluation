# NebulaGraph 3.8.0 LDBC SNB Interactive SF10 性能测试

本用例使用 NebulaGraph Community 3.8.0、LDBC SNB Interactive v1 Driver 1.2.0 和 NebulaGraph 厂商公开的 nGQL connector。Graph、Meta 和 Storage 在同一个数据库容器中共用资源限额。Driver 在同一任务的另一个容器中运行，通过任务专属 bridge 网络连接数据库。独立入口为 `nebulagraph_test.sh`，Framework 通过 `case.yaml` 调用同一套阶段函数。

## 软件与测试工具

| 项目 | 来源和版本 | 离线预置 |
|---|---|---|
| NebulaGraph | `vesoft/nebula-graphd`、`vesoft/nebula-metad`、`vesoft/nebula-storaged` 的 `v3.8.0` 官方镜像，两种架构的 manifest 和 image ID 见镜像清单 | `/home/runner/software/nebulagraph/nebula-<graphd 或 metad 或 storaged>-v3.8.0.<x86_64 或 aarch64>.tar` |
| Console 和 Importer | Console v3.8.0、Importer v3.2.0，架构后缀为 `amd64` 或 `arm64` | `/home/runner/software/nebulagraph/nebula-console-linux-<arch>-v3.8.0`、`nebula-importer-linux-<arch>-v3.2.0` |
| LDBC Driver | 1.2.0，提交 `4cd13735f964406ad34f34ccd5bef4d6e6c284d0` | `/home/runner/software/neo4j/ldbc_snb_interactive_v1_driver-4cd13735f964406ad34f34ccd5bef4d6e6c284d0.tar.gz` |
| NebulaGraph connector | 1.0.0，厂商的 `nebula1.2.0` 分支，提交 `663aa8dee51905a8774b432815d67249a8f7dffc` | `/home/runner/software/nebulagraph/ldbc_snb_interactive_implementations-663aa8dee51905a8774b432815d67249a8f7dffc.tar.gz` |
| Driver Java | BiSheng JDK 8u482-b13，架构后缀 `x64` 或 `aarch64` | `/home/runner/software/neo4j/bisheng-jdk-8u482-b13-linux-<后缀>.tar.gz` |
| Driver 容器 | openEuler 24.03 LTS SP4 官方 Docker 归档 | `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<架构>.tar.xz` |

预置路径可用 `NEBULA_PACKAGE_DIR`、`NEBULA_LDBC_DIR`、`NEBULA_DATASET_DIR`、`NEBULA_IMAGE_DIR` 覆盖。镜像优先复用同 ID 的本地镜像，缺失时加载预置 TAR 或按平台 manifest digest 从 `docker.io` 拉取；直连失败时依次回退到 `docker.1ms.run`、`docker.m.daocloud.io` 的同 digest 镜像。归档和二进制缺失时从相应官方链接下载并检查固定 SHA-256。 [镜像清单](scripts/images.txt) [基础构建及下载地址](scripts/builders/base.sh) [厂商 connector](https://github.com/vesoft-inc/ldbc_snb_interactive_implementations/tree/663aa8dee51905a8774b432815d67249a8f7dffc/nebula)

## 构建与容器

`build` 创建任务网络和两个容器，记录 CID，后续阶段复用。普通命令使用 Runner UID/GID，任务目录与结果目录按原路径挂载。数据库容器从 graphd 官方镜像启动，构建时从同版本 metad 和 storaged 官方镜像读取二进制与默认配置。三个服务在测试时一起受数据库容器的限制。Driver 容器只读挂载用例脚本，执行 Maven 构建、导入和压测。

下例中 `TASK=boostkit-nebulagraph-${EXPECTED_ARCH}-${PERF_RUN_ID}`，`DB_IMAGE` 为清单中的 graphd image ID。 `DRIVER_IMAGE` 为校验并加载 openEuler 归档取得的 image ID，`CASE_DIR` 为用例的绝对路径。

```bash
docker network create --label "boostkit.nebulagraph.run-id=${PERF_RUN_ID}" "${TASK}-network"
common=(--init --network "${TASK}-network" --user "$(id -u):$(id -g)"
  --label "boostkit.nebulagraph.run-id=${PERF_RUN_ID}" --ulimit nofile=1048576:1048576
  --volume "${PERF_WORK_DIR}:${PERF_WORK_DIR}:z" --volume "${RESULTS_DIR}:${RESULTS_DIR}:z"
  --env "HOME=${PERF_WORK_DIR}/home" --env "TMPDIR=${PERF_WORK_DIR}/tmp" --entrypoint /bin/bash)
docker create "${common[@]}" --name "${TASK}-db" --network-alias nebula-db \
  --cidfile "${PERF_WORK_DIR}/db.cid" "${DB_IMAGE}" -c 'exec sleep infinity'
docker create "${common[@]}" --name "${TASK}-driver" --cidfile "${PERF_WORK_DIR}/driver.cid" \
  --volume "${CASE_DIR}:${CASE_DIR}:ro" "${DRIVER_IMAGE}" -c 'exec sleep infinity'
docker start "$(cat "${PERF_WORK_DIR}/db.cid")" "$(cat "${PERF_WORK_DIR}/driver.cid")"
```

设置 `PERF_PROXY` 时，下载、Driver 容器内的 dnf 和 Maven 使用该代理。若 `NEBULA_CA_DIR`（默认 `/home/runner/software/anchors`）存在，将证书只读挂载到 Driver 的 CA 路径并刷新信任库。Driver 归档和 connector 归档分别解压到 `driver/` 和 `impls/`。在任务内的 connector 源码上应用可复查的错误处理修改，数据库查询或写入出错时，让 Driver 结束并报错。 [connector 检查脚本](scripts/patch_connector.py)

下例中 `DRIVER_CID` 来自 `driver.cid`，`JAVA_HOME=${PERF_WORK_DIR}/bisheng-jdk1.8.0_482`。Maven 本地缓存位于任务目录。

```bash
docker exec --user 0 -e HOME=/root -e TMPDIR=/tmp "${DRIVER_CID}" \
  dnf -y install maven python3 tar gzip coreutils zstd
docker exec "${DRIVER_CID}" env "JAVA_HOME=${JAVA_HOME}" \
  mvn -B "-Dmaven.repo.local=${PERF_WORK_DIR}/maven" -f "${PERF_WORK_DIR}/driver/pom.xml" clean install -DskipTests
docker exec "${DRIVER_CID}" env "JAVA_HOME=${JAVA_HOME}" \
  mvn -B "-Dmaven.repo.local=${PERF_WORK_DIR}/maven" -f "${PERF_WORK_DIR}/impls/pom.xml" -Pnebula clean package -DskipTests
```

## 数据准备与测试

| 输入 | 预置目录 | 官方下载 |
|---|---|---|
| SF10 初始图 | `/home/runner/software/neo4j/sf10/` | [social_network-sf10-CsvComposite-LongDateFormatter.tar.zst](https://datasets.ldbcouncil.org/snb-interactive-v1/social_network-sf10-CsvComposite-LongDateFormatter.tar.zst) |
| SF10 更新流 | 同上 | [social_network-sf10-numpart-1.tar.zst](https://datasets.ldbcouncil.org/snb-interactive-v1-updates/social_network-sf10-numpart-1.tar.zst) |
| SF10 替换参数 | 同上 | [substitution_parameters-sf10.tar.zst](https://datasets.ldbcouncil.org/snb-interactive-v1-parameters/substitution_parameters-sf10.tar.zst) |

三个归档压缩后共 3.41 GB，可与 Neo4j 共用。Driver 容器解包后，将日期转成 NebulaGraph 接受的 UTC 文本，并按消息 ID 合并创作者边和消息属性。导入沿用厂商的 31 项映射、图空间的 30 个分区和三个标签索引。单 Storage 服务使用一份副本。空间数据、转换 CSV、外部排序临时文件以及初始库和测试库均需要独立工作盘。 [SF10 校验清单](scripts/sf10-inputs.txt) [导入转换](scripts/prepare_import.py)

`start` 使用默认 flagfile 启动 Meta、Storage 和 Graph。三个进程都在同一个数据库容器，以前台方式运行并由阶段脚本记录 PID，`log_dir` 和 `pid_file` 指向本次任务目录。Meta 和 Storage 分别使用 `db-data/meta` 和 `db-data/storage`。Graph 启用认证并为初始管理员生成任务密码。注册 `127.0.0.1:9779` 后等待 Storage 在线，再建立空间、schema 和索引。批量导入前用临时顶点和边验证读写，成功后删除探针记录。Driver 通过 `nebula-db:9669` 访问 Graph。

```bash
docker exec "${DRIVER_CID}" "${PERF_WORK_DIR}/bin/nebula-importer" -config "${PERF_WORK_DIR}/private/import.yaml"
```

导入后，脚本运行 `SUBMIT JOB STATS` 并等待完成，通过 `SHOW STATS` 核对 29,987,835 个点和 176,623,433 条边。停掉三个服务后备份 Meta 和 Storage 的文件，并生成逐文件 SHA-256。每轮先校验恢复后的初始库，再启动服务。确认全部 30 个分区的 leader 可通过索引查询后运行 Driver。

| 规格 | 数据库 CPU | CPU 配额 | 内存及 swap 上限 |
|---|---|---|---|
| 4C16G | 一个 NUMA 节点内的 2 个完整 SMT2 核 | 4 个逻辑 CPU | 16 GiB |
| 16C64G | 同一 NUMA 节点内的 8 个完整 SMT2 核 | 16 个逻辑 CPU | 64 GiB |

Driver 使用另一个 NUMA 节点上的 16 个完整 SMT2 核、32 个逻辑 CPU 和 8 GiB Java 堆。每台 Runner 执行 24 轮。每个重复轮次依次跑 8×、4×、2×、1×，各档先 4C16G、后 16C64G。TCR 分别为 0.07、0.14、0.28、0.56。每轮保持 16 个读 worker、6,000 预热扫描预算和 30,994 测量扫描预算，全部 29 类交互操作启用。Driver 使用 SF10 官方频率配置、`CHAR_SEEKER` 更新解析器和 `short_read_dissipation=0.2`。

`WORK_ROUND` 和 `RESULT_ROUND` 分别是任务工作目录和结果目录下的分轮目录。每轮的 properties 来自厂商模板，并由脚本填入固定频率、数据路径、负载和认证字段。

```bash
docker exec -w "${PERF_WORK_DIR}/impls/nebula" "${DRIVER_CID}" env \
  "PATH=${JAVA_HOME}/bin:/usr/bin:/bin" "JAVA_HOME=${JAVA_HOME}" \
  "JAVA_TOOL_OPTIONS=-Xmx8G -Duser.language=en -Duser.country=US -Duser.timezone=UTC -Djava.io.tmpdir=${WORK_ROUND}/tmp -Xloggc:${RESULT_ROUND}/driver-gc.log -XX:+PrintGCDetails -XX:+PrintGCDateStamps" \
  timeout --signal=TERM --kill-after=20s 3500s java -cp target/nebula-1.0.0.jar \
  org.ldbcouncil.snb.driver.Client -P "${WORK_ROUND}/benchmark.properties"
```

每轮 Driver 上限 3,500 秒，24 轮上限约 23 小时 20 分钟，另计导入、统计、建索引及恢复。厂商 connector 的部分写操作由多个 nGQL 语句组成。IC13 使用 nGQL FIND SHORTEST PATH 的默认 5 跳上限，IC14 的厂商查询使用 15 跳上限。报告使用相同的 LDBC 调度和 29 类操作，跨库解读时需考虑这些实现边界。 `stop` 校验 CID 和任务标签，收集日志，停止本任务两个容器并移除专属网络。

## 结果与报告

| 结果 | 路径 | 内容 |
|---|---|---|
| LDBC Driver 原始输出 | `${RESULTS_DIR}/rounds/` | 每轮的预热及测量 CSV、Driver JSON、退出码、脱敏日志和 GC 日志 |
| 环境与导入 | `${RESULTS_DIR}/cpu-layout.json`、`container-images.txt`、`import.log`、`baseline-check.log` | 实际 CPU 和 NUMA 分配、镜像 ID、导入记录及数据计数 |
| 结构化指标 | `${RESULTS_DIR}/benchmark_nebulagraph.json` | 各规格与负载的三轮吞吐均值、最小值、最大值和样本 CV，以及逐操作合并 mean、nearest-rank p99 |

吞吐取测量 CSV 的操作数除以实际时间包络，时间包络从最早实际开始时间到最后一个操作结束。延迟由微秒换算为毫秒，报告同时记录各操作样本数和未观测到的类别。数据库诊断日志保存在各轮目录和 `service-logs/`。

## 独立执行

在仓库根目录运行。Runner 需提供两个独立的 NUMA 节点，数据库节点至少有 8 个完整 SMT2 核，Driver 节点至少有 16 个完整 SMT2 核。

```bash
PERF_WORK_DIR=/home/runner/boostkit-perf/nebulagraph/sf10-local-work \
  bash software/Database/nebulagraph/nebulagraph_test.sh --version 3.8.0 --variant base \
    --results-dir /home/runner/nebulagraph-sf10-results
```

独立入口使用相同的四个阶段，写出 `status.json`，成功时生成 `results.json` 和 `report.md`。`--keep-workdir` 可保留独立入口自动创建的工作目录。
