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

预置路径可用 `NEBULA_PACKAGE_DIR`、`NEBULA_LDBC_DIR`、`NEBULA_DATASET_DIR`、`NEBULA_IMAGE_DIR` 覆盖。镜像优先复用同 ID 的本地镜像，缺失时加载预置 TAR 或按平台 manifest 拉取。归档和二进制缺失时从相应官方链接下载并检查固定 SHA-256。 [镜像清单](scripts/images.txt) [基础构建及下载地址](scripts/builders/base.sh) [厂商 connector](https://github.com/vesoft-inc/ldbc_snb_interactive_implementations/tree/663aa8dee51905a8774b432815d67249a8f7dffc/nebula)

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

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`50466457165-1`（结果目录时间 2026-12-20 14:01:44 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/50466457165（attempt 1）
- 版本记录时间：`2026-12-19T08:58:17Z`
- 版本：请求 `3.8.0` / 实际 `3.8.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：ldbc_snb_interactive 1.2.0、nebula_connector 1.0.0
- 数据出处：`normalized_result.json`（results 分支 performance-results：Database/nebulagraph/3.8.0/2026-12-20-14-01-44_50466457165-1/aarch64/normalized_result.json）

指标总数：496 项（全部列出，无截断）

#### 4C16G/x1

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| 4C16G/x1/IC1/mean | 29489.520541496597 | ms | 越小越好 |
| 4C16G/x1/IC1/p99 | 38461.338 | ms | 越小越好 |
| 4C16G/x1/IC2/mean | 1351.4787674418603 | ms | 越小越好 |
| 4C16G/x1/IC2/p99 | 2957.677 | ms | 越小越好 |
| 4C16G/x1/IC3/mean | 9075.743733333333 | ms | 越小越好 |
| 4C16G/x1/IC3/p99 | 17443.961 | ms | 越小越好 |
| 4C16G/x1/IC4/mean | 2142.042890772128 | ms | 越小越好 |
| 4C16G/x1/IC4/p99 | 5593.606 | ms | 越小越好 |
| 4C16G/x1/IC5/mean | 18268.509788194446 | ms | 越小越好 |
| 4C16G/x1/IC5/p99 | 40823.775 | ms | 越小越好 |
| 4C16G/x1/IC6/mean | 4502.439641975308 | ms | 越小越好 |
| 4C16G/x1/IC6/p99 | 8630.826 | ms | 越小越好 |
| 4C16G/x1/IC7/mean | 239.8841723163842 | ms | 越小越好 |
| 4C16G/x1/IC7/p99 | 3305.333 | ms | 越小越好 |
| 4C16G/x1/IC8/mean | 254.2369231372549 | ms | 越小越好 |
| 4C16G/x1/IC8/p99 | 2834.137 | ms | 越小越好 |
| 4C16G/x1/IC9/mean | 131074.3218181818 | ms | 越小越好 |
| 4C16G/x1/IC9/p99 | 159877.488 | ms | 越小越好 |
| 4C16G/x1/IC10/mean | 22958.08163003663 | ms | 越小越好 |
| 4C16G/x1/IC10/p99 | 31395.488 | ms | 越小越好 |
| 4C16G/x1/IC11/mean | 1479.4663601990048 | ms | 越小越好 |
| 4C16G/x1/IC11/p99 | 5386.21 | ms | 越小越好 |
| 4C16G/x1/IC12/mean | 5512.997009195402 | ms | 越小越好 |
| 4C16G/x1/IC12/p99 | 10328.852 | ms | 越小越好 |
| 4C16G/x1/IC13/mean | 162.45955223880597 | ms | 越小越好 |
| 4C16G/x1/IC13/p99 | 2207.12 | ms | 越小越好 |
| 4C16G/x1/IC14/mean | 23702.72344871795 | ms | 越小越好 |
| 4C16G/x1/IC14/p99 | 73350.805 | ms | 越小越好 |
| 4C16G/x1/IS1/mean | 115.11903121261555 | ms | 越小越好 |
| 4C16G/x1/IS1/p99 | 2096.529 | ms | 越小越好 |
| 4C16G/x1/IS2/mean | 1883.646574333877 | ms | 越小越好 |
| 4C16G/x1/IS2/p99 | 11379.459 | ms | 越小越好 |
| 4C16G/x1/IS3/mean | 179.52839891245242 | ms | 越小越好 |
| 4C16G/x1/IS3/p99 | 2351.011 | ms | 越小越好 |
| 4C16G/x1/IS4/mean | 127.46510774081322 | ms | 越小越好 |
| 4C16G/x1/IS4/p99 | 2111.991 | ms | 越小越好 |
| 4C16G/x1/IS5/mean | 93.12559839095456 | ms | 越小越好 |
| 4C16G/x1/IS5/p99 | 1722.672 | ms | 越小越好 |
| 4C16G/x1/IS6/mean | 157.77685192433137 | ms | 越小越好 |
| 4C16G/x1/IS6/p99 | 2414.572 | ms | 越小越好 |
| 4C16G/x1/IS7/mean | 110.30388562731028 | ms | 越小越好 |
| 4C16G/x1/IS7/p99 | 1919.571 | ms | 越小越好 |
| 4C16G/x1/IU1/mean | 136.21383333333335 | ms | 越小越好 |
| 4C16G/x1/IU1/p99 | 214.567 | ms | 越小越好 |
| 4C16G/x1/IU2/mean | 15.810931547619047 | ms | 越小越好 |
| 4C16G/x1/IU2/p99 | 83.781 | ms | 越小越好 |
| 4C16G/x1/IU3/mean | 17.486649207628254 | ms | 越小越好 |
| 4C16G/x1/IU3/p99 | 65.498 | ms | 越小越好 |
| 4C16G/x1/IU4/mean | 31.588137254901962 | ms | 越小越好 |
| 4C16G/x1/IU4/p99 | 135.349 | ms | 越小越好 |
| 4C16G/x1/IU5/mean | 20.470818335983044 | ms | 越小越好 |
| 4C16G/x1/IU5/p99 | 68.692 | ms | 越小越好 |
| 4C16G/x1/IU6/mean | 54.51538592420727 | ms | 越小越好 |
| 4C16G/x1/IU6/p99 | 156.794 | ms | 越小越好 |
| 4C16G/x1/IU7/mean | 56.34692290026247 | ms | 越小越好 |
| 4C16G/x1/IU7/p99 | 176.783 | ms | 越小越好 |
| 4C16G/x1/IU8/mean | 13.530669270833334 | ms | 越小越好 |
| 4C16G/x1/IU8/p99 | 77.039 | ms | 越小越好 |
| 4C16G/x1/throughput | 15.976889363519263 | ops/s | 越大越好 |
| 4C16G/x1/throughput_cv | 0.004465868176605488 | ratio | 越小越好 |
| 4C16G/x1/throughput_max | 16.040211219562984 | ops/s | 越大越好 |
| 4C16G/x1/throughput_min | 15.899581127806993 | ops/s | 越大越好 |

#### 4C16G/x2

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| 4C16G/x2/IC1/mean | 29803.19747755102 | ms | 越小越好 |
| 4C16G/x2/IC1/p99 | 37993.545 | ms | 越小越好 |
| 4C16G/x2/IC2/mean | 1370.9467519379846 | ms | 越小越好 |
| 4C16G/x2/IC2/p99 | 2967.296 | ms | 越小越好 |
| 4C16G/x2/IC3/mean | 9496.034528571428 | ms | 越小越好 |
| 4C16G/x2/IC3/p99 | 21298.006 | ms | 越小越好 |
| 4C16G/x2/IC4/mean | 2184.697527306968 | ms | 越小越好 |
| 4C16G/x2/IC4/p99 | 5646.261 | ms | 越小越好 |
| 4C16G/x2/IC5/mean | 18093.97621875 | ms | 越小越好 |
| 4C16G/x2/IC5/p99 | 38342.539 | ms | 越小越好 |
| 4C16G/x2/IC6/mean | 4615.832950617283 | ms | 越小越好 |
| 4C16G/x2/IC6/p99 | 8629.457 | ms | 越小越好 |
| 4C16G/x2/IC7/mean | 230.53523163841808 | ms | 越小越好 |
| 4C16G/x2/IC7/p99 | 2818.819 | ms | 越小越好 |
| 4C16G/x2/IC8/mean | 274.6300909803922 | ms | 越小越好 |
| 4C16G/x2/IC8/p99 | 3291.039 | ms | 越小越好 |
| 4C16G/x2/IC9/mean | 129831.69342424242 | ms | 越小越好 |
| 4C16G/x2/IC9/p99 | 158599.518 | ms | 越小越好 |
| 4C16G/x2/IC10/mean | 23259.42814102564 | ms | 越小越好 |
| 4C16G/x2/IC10/p99 | 30279.553 | ms | 越小越好 |
| 4C16G/x2/IC11/mean | 1501.6315343283582 | ms | 越小越好 |
| 4C16G/x2/IC11/p99 | 5692.562 | ms | 越小越好 |
| 4C16G/x2/IC12/mean | 5680.050041379311 | ms | 越小越好 |
| 4C16G/x2/IC12/p99 | 10912.694 | ms | 越小越好 |
| 4C16G/x2/IC13/mean | 166.9319383084577 | ms | 越小越好 |
| 4C16G/x2/IC13/p99 | 2004.523 | ms | 越小越好 |
| 4C16G/x2/IC14/mean | 24087.858448717947 | ms | 越小越好 |
| 4C16G/x2/IC14/p99 | 72048.422 | ms | 越小越好 |
| 4C16G/x2/IS1/mean | 115.9101405048207 | ms | 越小越好 |
| 4C16G/x2/IS1/p99 | 2044.334 | ms | 越小越好 |
| 4C16G/x2/IS2/mean | 1904.2682086447837 | ms | 越小越好 |
| 4C16G/x2/IS2/p99 | 11158.623 | ms | 越小越好 |
| 4C16G/x2/IS3/mean | 182.50978203878236 | ms | 越小越好 |
| 4C16G/x2/IS3/p99 | 2532.027 | ms | 越小越好 |
| 4C16G/x2/IS4/mean | 136.7712796564097 | ms | 越小越好 |
| 4C16G/x2/IS4/p99 | 2212.933 | ms | 越小越好 |
| 4C16G/x2/IS5/mean | 113.66209666195499 | ms | 越小越好 |
| 4C16G/x2/IS5/p99 | 2010.488 | ms | 越小越好 |
| 4C16G/x2/IS6/mean | 170.6712184407959 | ms | 越小越好 |
| 4C16G/x2/IS6/p99 | 2611.533 | ms | 越小越好 |
| 4C16G/x2/IS7/mean | 115.15706719582472 | ms | 越小越好 |
| 4C16G/x2/IS7/p99 | 1931.245 | ms | 越小越好 |
| 4C16G/x2/IU1/mean | 119.446 | ms | 越小越好 |
| 4C16G/x2/IU1/p99 | 159.207 | ms | 越小越好 |
| 4C16G/x2/IU2/mean | 12.839099867724869 | ms | 越小越好 |
| 4C16G/x2/IU2/p99 | 61.647 | ms | 越小越好 |
| 4C16G/x2/IU3/mean | 15.686223744292239 | ms | 越小越好 |
| 4C16G/x2/IU3/p99 | 64.514 | ms | 越小越好 |
| 4C16G/x2/IU4/mean | 30.874470588235294 | ms | 越小越好 |
| 4C16G/x2/IU4/p99 | 94.549 | ms | 越小越好 |
| 4C16G/x2/IU5/mean | 15.897209114997349 | ms | 越小越好 |
| 4C16G/x2/IU5/p99 | 69.831 | ms | 越小越好 |
| 4C16G/x2/IU6/mean | 50.69480665119876 | ms | 越小越好 |
| 4C16G/x2/IU6/p99 | 187.006 | ms | 越小越好 |
| 4C16G/x2/IU7/mean | 55.14275 | ms | 越小越好 |
| 4C16G/x2/IU7/p99 | 173.802 | ms | 越小越好 |
| 4C16G/x2/IU8/mean | 13.764859375 | ms | 越小越好 |
| 4C16G/x2/IU8/p99 | 107.137 | ms | 越小越好 |
| 4C16G/x2/throughput | 16.105672455233467 | ops/s | 越大越好 |
| 4C16G/x2/throughput_cv | 0.00645467170880587 | ratio | 越小越好 |
| 4C16G/x2/throughput_max | 16.188981427331157 | ops/s | 越大越好 |
| 4C16G/x2/throughput_min | 15.989173239669354 | ops/s | 越大越好 |

#### 4C16G/x4

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| 4C16G/x4/IC1/mean | 29732.830704761906 | ms | 越小越好 |
| 4C16G/x4/IC1/p99 | 36619.663 | ms | 越小越好 |
| 4C16G/x4/IC2/mean | 1446.7147248062017 | ms | 越小越好 |
| 4C16G/x4/IC2/p99 | 3881.664 | ms | 越小越好 |
| 4C16G/x4/IC3/mean | 9467.872947619047 | ms | 越小越好 |
| 4C16G/x4/IC3/p99 | 20872.423 | ms | 越小越好 |
| 4C16G/x4/IC4/mean | 2200.449288135593 | ms | 越小越好 |
| 4C16G/x4/IC4/p99 | 5199.679 | ms | 越小越好 |
| 4C16G/x4/IC5/mean | 18004.289892361114 | ms | 越小越好 |
| 4C16G/x4/IC5/p99 | 39774.317 | ms | 越小越好 |
| 4C16G/x4/IC6/mean | 4789.736074074073 | ms | 越小越好 |
| 4C16G/x4/IC6/p99 | 9228.916 | ms | 越小越好 |
| 4C16G/x4/IC7/mean | 250.12904237288134 | ms | 越小越好 |
| 4C16G/x4/IC7/p99 | 2658.094 | ms | 越小越好 |
| 4C16G/x4/IC8/mean | 244.99516 | ms | 越小越好 |
| 4C16G/x4/IC8/p99 | 2782.383 | ms | 越小越好 |
| 4C16G/x4/IC9/mean | 129516.2418030303 | ms | 越小越好 |
| 4C16G/x4/IC9/p99 | 158537.177 | ms | 越小越好 |
| 4C16G/x4/IC10/mean | 23180.94862087912 | ms | 越小越好 |
| 4C16G/x4/IC10/p99 | 31262.766 | ms | 越小越好 |
| 4C16G/x4/IC11/mean | 1503.4237124378108 | ms | 越小越好 |
| 4C16G/x4/IC11/p99 | 5792.867 | ms | 越小越好 |
| 4C16G/x4/IC12/mean | 5766.523128735633 | ms | 越小越好 |
| 4C16G/x4/IC12/p99 | 10428.703 | ms | 越小越好 |
| 4C16G/x4/IC13/mean | 175.86885472636814 | ms | 越小越好 |
| 4C16G/x4/IC13/p99 | 2016.881 | ms | 越小越好 |
| 4C16G/x4/IC14/mean | 24059.18612820513 | ms | 越小越好 |
| 4C16G/x4/IC14/p99 | 75773.701 | ms | 越小越好 |
| 4C16G/x4/IS1/mean | 116.23669100096764 | ms | 越小越好 |
| 4C16G/x4/IS1/p99 | 2004.253 | ms | 越小越好 |
| 4C16G/x4/IS2/mean | 1926.7773967315343 | ms | 越小越好 |
| 4C16G/x4/IS2/p99 | 11018.395 | ms | 越小越好 |
| 4C16G/x4/IS3/mean | 192.06728308784002 | ms | 越小越好 |
| 4C16G/x4/IS3/p99 | 2458.584 | ms | 越小越好 |
| 4C16G/x4/IS4/mean | 134.3292336408496 | ms | 越小越好 |
| 4C16G/x4/IS4/p99 | 2208.133 | ms | 越小越好 |
| 4C16G/x4/IS5/mean | 104.24972420081528 | ms | 越小越好 |
| 4C16G/x4/IS5/p99 | 1811.914 | ms | 越小越好 |
| 4C16G/x4/IS6/mean | 171.03456018021882 | ms | 越小越好 |
| 4C16G/x4/IS6/p99 | 2659.833 | ms | 越小越好 |
| 4C16G/x4/IS7/mean | 123.53319289775774 | ms | 越小越好 |
| 4C16G/x4/IS7/p99 | 2190.4 | ms | 越小越好 |
| 4C16G/x4/IU1/mean | 135.976 | ms | 越小越好 |
| 4C16G/x4/IU1/p99 | 251.416 | ms | 越小越好 |
| 4C16G/x4/IU2/mean | 13.417752645502645 | ms | 越小越好 |
| 4C16G/x4/IU2/p99 | 69.814 | ms | 越小越好 |
| 4C16G/x4/IU3/mean | 15.963528874563524 | ms | 越小越好 |
| 4C16G/x4/IU3/p99 | 69.947 | ms | 越小越好 |
| 4C16G/x4/IU4/mean | 28.20763725490196 | ms | 越小越好 |
| 4C16G/x4/IU4/p99 | 73.055 | ms | 越小越好 |
| 4C16G/x4/IU5/mean | 16.11877859035506 | ms | 越小越好 |
| 4C16G/x4/IU5/p99 | 60.256 | ms | 越小越好 |
| 4C16G/x4/IU6/mean | 50.01401856148492 | ms | 越小越好 |
| 4C16G/x4/IU6/p99 | 181.87 | ms | 越小越好 |
| 4C16G/x4/IU7/mean | 57.34395702099737 | ms | 越小越好 |
| 4C16G/x4/IU7/p99 | 212.839 | ms | 越小越好 |
| 4C16G/x4/IU8/mean | 10.390989583333335 | ms | 越小越好 |
| 4C16G/x4/IU8/p99 | 40.862 | ms | 越小越好 |
| 4C16G/x4/throughput | 16.17536707903201 | ops/s | 越大越好 |
| 4C16G/x4/throughput_cv | 0.008794753106092557 | ratio | 越小越好 |
| 4C16G/x4/throughput_max | 16.339629643978824 | ops/s | 越大越好 |
| 4C16G/x4/throughput_min | 16.092342338097716 | ops/s | 越大越好 |

#### 4C16G/x8

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| 4C16G/x8/IC1/mean | 29476.966794557826 | ms | 越小越好 |
| 4C16G/x8/IC1/p99 | 37748.954 | ms | 越小越好 |
| 4C16G/x8/IC2/mean | 1419.9942286821706 | ms | 越小越好 |
| 4C16G/x8/IC2/p99 | 3755.05 | ms | 越小越好 |
| 4C16G/x8/IC3/mean | 9487.878533333333 | ms | 越小越好 |
| 4C16G/x8/IC3/p99 | 18923.149 | ms | 越小越好 |
| 4C16G/x8/IC4/mean | 2280.793096045198 | ms | 越小越好 |
| 4C16G/x8/IC4/p99 | 5501.632 | ms | 越小越好 |
| 4C16G/x8/IC5/mean | 18168.57976041667 | ms | 越小越好 |
| 4C16G/x8/IC5/p99 | 38524.55 | ms | 越小越好 |
| 4C16G/x8/IC6/mean | 4876.759086419753 | ms | 越小越好 |
| 4C16G/x8/IC6/p99 | 8314.706 | ms | 越小越好 |
| 4C16G/x8/IC7/mean | 261.67941525423726 | ms | 越小越好 |
| 4C16G/x8/IC7/p99 | 2739.675 | ms | 越小越好 |
| 4C16G/x8/IC8/mean | 267.3784250980392 | ms | 越小越好 |
| 4C16G/x8/IC8/p99 | 2807.251 | ms | 越小越好 |
| 4C16G/x8/IC9/mean | 128961.67762121212 | ms | 越小越好 |
| 4C16G/x8/IC9/p99 | 162609.367 | ms | 越小越好 |
| 4C16G/x8/IC10/mean | 23361.74174908425 | ms | 越小越好 |
| 4C16G/x8/IC10/p99 | 30978.569 | ms | 越小越好 |
| 4C16G/x8/IC11/mean | 1538.3314119402985 | ms | 越小越好 |
| 4C16G/x8/IC11/p99 | 5299.763 | ms | 越小越好 |
| 4C16G/x8/IC12/mean | 5878.249889655172 | ms | 越小越好 |
| 4C16G/x8/IC12/p99 | 10852.631 | ms | 越小越好 |
| 4C16G/x8/IC13/mean | 171.9094119402985 | ms | 越小越好 |
| 4C16G/x8/IC13/p99 | 2632.04 | ms | 越小越好 |
| 4C16G/x8/IC14/mean | 24306.966397435895 | ms | 越小越好 |
| 4C16G/x8/IC14/p99 | 71938.837 | ms | 越小越好 |
| 4C16G/x8/IS1/mean | 118.58011322990735 | ms | 越小越好 |
| 4C16G/x8/IS1/p99 | 2159.95 | ms | 越小越好 |
| 4C16G/x8/IS2/mean | 1958.0319995689656 | ms | 越小越好 |
| 4C16G/x8/IS2/p99 | 11556.213 | ms | 越小越好 |
| 4C16G/x8/IS3/mean | 189.1538494612069 | ms | 越小越好 |
| 4C16G/x8/IS3/p99 | 2436.108 | ms | 越小越好 |
| 4C16G/x8/IS4/mean | 132.06659538195942 | ms | 越小越好 |
| 4C16G/x8/IS4/p99 | 2129.818 | ms | 越小越好 |
| 4C16G/x8/IS5/mean | 106.28986554440488 | ms | 越小越好 |
| 4C16G/x8/IS5/p99 | 1981.438 | ms | 越小越好 |
| 4C16G/x8/IS6/mean | 179.62692305201813 | ms | 越小越好 |
| 4C16G/x8/IS6/p99 | 2623.686 | ms | 越小越好 |
| 4C16G/x8/IS7/mean | 114.60318609671847 | ms | 越小越好 |
| 4C16G/x8/IS7/p99 | 2052.244 | ms | 越小越好 |
| 4C16G/x8/IU1/mean | 162.71383333333335 | ms | 越小越好 |
| 4C16G/x8/IU1/p99 | 343.224 | ms | 越小越好 |
| 4C16G/x8/IU2/mean | 11.96449933862434 | ms | 越小越好 |
| 4C16G/x8/IU2/p99 | 64.62 | ms | 越小越好 |
| 4C16G/x8/IU3/mean | 11.373844211657266 | ms | 越小越好 |
| 4C16G/x8/IU3/p99 | 54.505 | ms | 越小越好 |
| 4C16G/x8/IU4/mean | 32.30845098039216 | ms | 越小越好 |
| 4C16G/x8/IU4/p99 | 108.541 | ms | 越小越好 |
| 4C16G/x8/IU5/mean | 14.223698463169052 | ms | 越小越好 |
| 4C16G/x8/IU5/p99 | 54.38 | ms | 越小越好 |
| 4C16G/x8/IU6/mean | 46.197313225058004 | ms | 越小越好 |
| 4C16G/x8/IU6/p99 | 163.802 | ms | 越小越好 |
| 4C16G/x8/IU7/mean | 61.29153674540682 | ms | 越小越好 |
| 4C16G/x8/IU7/p99 | 211.755 | ms | 越小越好 |
| 4C16G/x8/IU8/mean | 10.3210703125 | ms | 越小越好 |
| 4C16G/x8/IU8/p99 | 39.857 | ms | 越小越好 |
| 4C16G/x8/throughput | 16.06937781365535 | ops/s | 越大越好 |
| 4C16G/x8/throughput_cv | 0.007020967312441173 | ratio | 越小越好 |
| 4C16G/x8/throughput_max | 16.189807916888746 | ops/s | 越大越好 |
| 4C16G/x8/throughput_min | 15.966135138200986 | ops/s | 越大越好 |

#### 16C64G/x1

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| 16C64G/x1/IC1/mean | 2490.709360544218 | ms | 越小越好 |
| 16C64G/x1/IC1/p99 | 3215.275 | ms | 越小越好 |
| 16C64G/x1/IC2/mean | 123.59635852713178 | ms | 越小越好 |
| 16C64G/x1/IC2/p99 | 257.236 | ms | 越小越好 |
| 16C64G/x1/IC3/mean | 690.1201 | ms | 越小越好 |
| 16C64G/x1/IC3/p99 | 1334.706 | ms | 越小越好 |
| 16C64G/x1/IC4/mean | 167.56948964218455 | ms | 越小越好 |
| 16C64G/x1/IC4/p99 | 371.949 | ms | 越小越好 |
| 16C64G/x1/IC5/mean | 1624.3822083333332 | ms | 越小越好 |
| 16C64G/x1/IC5/p99 | 3369.678 | ms | 越小越好 |
| 16C64G/x1/IC6/mean | 306.3172592592593 | ms | 越小越好 |
| 16C64G/x1/IC6/p99 | 651.499 | ms | 越小越好 |
| 16C64G/x1/IC7/mean | 9.36816384180791 | ms | 越小越好 |
| 16C64G/x1/IC7/p99 | 87.743 | ms | 越小越好 |
| 16C64G/x1/IC8/mean | 8.059286274509804 | ms | 越小越好 |
| 16C64G/x1/IC8/p99 | 72.148 | ms | 越小越好 |
| 16C64G/x1/IC9/mean | 11635.325651515152 | ms | 越小越好 |
| 16C64G/x1/IC9/p99 | 13802.584 | ms | 越小越好 |
| 16C64G/x1/IC10/mean | 1949.6957967032968 | ms | 越小越好 |
| 16C64G/x1/IC10/p99 | 2863.9 | ms | 越小越好 |
| 16C64G/x1/IC11/mean | 98.08695124378109 | ms | 越小越好 |
| 16C64G/x1/IC11/p99 | 298.017 | ms | 越小越好 |
| 16C64G/x1/IC12/mean | 372.95528735632183 | ms | 越小越好 |
| 16C64G/x1/IC12/p99 | 692.242 | ms | 越小越好 |
| 16C64G/x1/IC13/mean | 10.14510646766169 | ms | 越小越好 |
| 16C64G/x1/IC13/p99 | 61.849 | ms | 越小越好 |
| 16C64G/x1/IC14/mean | 1756.7538974358974 | ms | 越小越好 |
| 16C64G/x1/IC14/p99 | 6354.917 | ms | 越小越好 |
| 16C64G/x1/IS1/mean | 1.3286241273996509 | ms | 越小越好 |
| 16C64G/x1/IS1/p99 | 18.915 | ms | 越小越好 |
| 16C64G/x1/IS2/mean | 73.81555082897033 | ms | 越小越好 |
| 16C64G/x1/IS2/p99 | 660.507 | ms | 越小越好 |
| 16C64G/x1/IS3/mean | 4.802405977312391 | ms | 越小越好 |
| 16C64G/x1/IS3/p99 | 32.845 | ms | 越小越好 |
| 16C64G/x1/IS4/mean | 1.4649310982910635 | ms | 越小越好 |
| 16C64G/x1/IS4/p99 | 19.198 | ms | 越小越好 |
| 16C64G/x1/IS5/mean | 1.836320779362142 | ms | 越小越好 |
| 16C64G/x1/IS5/p99 | 25.21 | ms | 越小越好 |
| 16C64G/x1/IS6/mean | 3.772951561989768 | ms | 越小越好 |
| 16C64G/x1/IS6/p99 | 42.397 | ms | 越小越好 |
| 16C64G/x1/IS7/mean | 3.9277491019919455 | ms | 越小越好 |
| 16C64G/x1/IS7/p99 | 26.126 | ms | 越小越好 |
| 16C64G/x1/IU1/mean | 6.262666666666667 | ms | 越小越好 |
| 16C64G/x1/IU1/p99 | 7.15 | ms | 越小越好 |
| 16C64G/x1/IU2/mean | 2.269597222222222 | ms | 越小越好 |
| 16C64G/x1/IU2/p99 | 22.933 | ms | 越小越好 |
| 16C64G/x1/IU3/mean | 2.70922455009401 | ms | 越小越好 |
| 16C64G/x1/IU3/p99 | 25.623 | ms | 越小越好 |
| 16C64G/x1/IU4/mean | 8.385078431372548 | ms | 越小越好 |
| 16C64G/x1/IU4/p99 | 49.711 | ms | 越小越好 |
| 16C64G/x1/IU5/mean | 2.4417721250662425 | ms | 越小越好 |
| 16C64G/x1/IU5/p99 | 24.922 | ms | 越小越好 |
| 16C64G/x1/IU6/mean | 7.221211910286156 | ms | 越小越好 |
| 16C64G/x1/IU6/p99 | 69.254 | ms | 越小越好 |
| 16C64G/x1/IU7/mean | 7.855415026246719 | ms | 越小越好 |
| 16C64G/x1/IU7/p99 | 87.529 | ms | 越小越好 |
| 16C64G/x1/IU8/mean | 3.1665989583333336 | ms | 越小越好 |
| 16C64G/x1/IU8/p99 | 23.955 | ms | 越小越好 |
| 16C64G/x1/throughput | 18.60407180516984 | ops/s | 越大越好 |
| 16C64G/x1/throughput_cv | 0.0050931697004526835 | ratio | 越小越好 |
| 16C64G/x1/throughput_max | 18.69159346649493 | ops/s | 越大越好 |
| 16C64G/x1/throughput_min | 18.503449460441907 | ops/s | 越大越好 |

#### 16C64G/x2

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| 16C64G/x2/IC1/mean | 2874.0043496598637 | ms | 越小越好 |
| 16C64G/x2/IC1/p99 | 3984.548 | ms | 越小越好 |
| 16C64G/x2/IC2/mean | 153.0864612403101 | ms | 越小越好 |
| 16C64G/x2/IC2/p99 | 436.478 | ms | 越小越好 |
| 16C64G/x2/IC3/mean | 893.9707285714286 | ms | 越小越好 |
| 16C64G/x2/IC3/p99 | 1942.386 | ms | 越小越好 |
| 16C64G/x2/IC4/mean | 208.68426553672316 | ms | 越小越好 |
| 16C64G/x2/IC4/p99 | 592.68 | ms | 越小越好 |
| 16C64G/x2/IC5/mean | 1953.3123506944446 | ms | 越小越好 |
| 16C64G/x2/IC5/p99 | 4348.431 | ms | 越小越好 |
| 16C64G/x2/IC6/mean | 417.2 | ms | 越小越好 |
| 16C64G/x2/IC6/p99 | 1049.375 | ms | 越小越好 |
| 16C64G/x2/IC7/mean | 23.94948305084746 | ms | 越小越好 |
| 16C64G/x2/IC7/p99 | 231.572 | ms | 越小越好 |
| 16C64G/x2/IC8/mean | 20.891294901960784 | ms | 越小越好 |
| 16C64G/x2/IC8/p99 | 259.356 | ms | 越小越好 |
| 16C64G/x2/IC9/mean | 13408.397469696969 | ms | 越小越好 |
| 16C64G/x2/IC9/p99 | 16848.34 | ms | 越小越好 |
| 16C64G/x2/IC10/mean | 2266.224998168498 | ms | 越小越好 |
| 16C64G/x2/IC10/p99 | 3296.792 | ms | 越小越好 |
| 16C64G/x2/IC11/mean | 136.9389631840796 | ms | 越小越好 |
| 16C64G/x2/IC11/p99 | 476.42 | ms | 越小越好 |
| 16C64G/x2/IC12/mean | 461.96075862068966 | ms | 越小越好 |
| 16C64G/x2/IC12/p99 | 943.106 | ms | 越小越好 |
| 16C64G/x2/IC13/mean | 22.938854726368156 | ms | 越小越好 |
| 16C64G/x2/IC13/p99 | 247.929 | ms | 越小越好 |
| 16C64G/x2/IC14/mean | 2136.979787179487 | ms | 越小越好 |
| 16C64G/x2/IC14/p99 | 7455.589 | ms | 越小越好 |
| 16C64G/x2/IS1/mean | 3.17670243796256 | ms | 越小越好 |
| 16C64G/x2/IS1/p99 | 32.549 | ms | 越小越好 |
| 16C64G/x2/IS2/mean | 103.48810165433174 | ms | 越小越好 |
| 16C64G/x2/IS2/p99 | 858.065 | ms | 越小越好 |
| 16C64G/x2/IS3/mean | 7.181774814976055 | ms | 越小越好 |
| 16C64G/x2/IS3/p99 | 60.574 | ms | 越小越好 |
| 16C64G/x2/IS4/mean | 3.0882448559670785 | ms | 越小越好 |
| 16C64G/x2/IS4/p99 | 36.935 | ms | 越小越好 |
| 16C64G/x2/IS5/mean | 3.698736950400693 | ms | 越小越好 |
| 16C64G/x2/IS5/p99 | 43.973 | ms | 越小越好 |
| 16C64G/x2/IS6/mean | 6.549133311674247 | ms | 越小越好 |
| 16C64G/x2/IS6/p99 | 74.177 | ms | 越小越好 |
| 16C64G/x2/IS7/mean | 5.672324344812648 | ms | 越小越好 |
| 16C64G/x2/IS7/p99 | 54.349 | ms | 越小越好 |
| 16C64G/x2/IU1/mean | 12.509166666666665 | ms | 越小越好 |
| 16C64G/x2/IU1/p99 | 45.721 | ms | 越小越好 |
| 16C64G/x2/IU2/mean | 4.414726521164021 | ms | 越小越好 |
| 16C64G/x2/IU2/p99 | 26.824 | ms | 越小越好 |
| 16C64G/x2/IU3/mean | 4.8314141821112 | ms | 越小越好 |
| 16C64G/x2/IU3/p99 | 29.048 | ms | 越小越好 |
| 16C64G/x2/IU4/mean | 13.177578431372549 | ms | 越小越好 |
| 16C64G/x2/IU4/p99 | 61.603 | ms | 越小越好 |
| 16C64G/x2/IU5/mean | 4.835475463698993 | ms | 越小越好 |
| 16C64G/x2/IU5/p99 | 28.943 | ms | 越小越好 |
| 16C64G/x2/IU6/mean | 15.72575947409126 | ms | 越小越好 |
| 16C64G/x2/IU6/p99 | 89.051 | ms | 越小越好 |
| 16C64G/x2/IU7/mean | 16.033458989501312 | ms | 越小越好 |
| 16C64G/x2/IU7/p99 | 95.993 | ms | 越小越好 |
| 16C64G/x2/IU8/mean | 5.371942708333333 | ms | 越小越好 |
| 16C64G/x2/IU8/p99 | 29.955 | ms | 越小越好 |
| 16C64G/x2/throughput | 37.26889018696776 | ops/s | 越大越好 |
| 16C64G/x2/throughput_cv | 0.0021941825537660285 | ratio | 越小越好 |
| 16C64G/x2/throughput_max | 37.32167936880419 | ops/s | 越大越好 |
| 16C64G/x2/throughput_min | 37.17469378024072 | ops/s | 越大越好 |

#### 16C64G/x4

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| 16C64G/x4/IC1/mean | 5938.048718367347 | ms | 越小越好 |
| 16C64G/x4/IC1/p99 | 7550.76 | ms | 越小越好 |
| 16C64G/x4/IC2/mean | 333.06181782945737 | ms | 越小越好 |
| 16C64G/x4/IC2/p99 | 945.259 | ms | 越小越好 |
| 16C64G/x4/IC3/mean | 2236.88430952381 | ms | 越小越好 |
| 16C64G/x4/IC3/p99 | 3870.463 | ms | 越小越好 |
| 16C64G/x4/IC4/mean | 570.6343050847457 | ms | 越小越好 |
| 16C64G/x4/IC4/p99 | 1271.646 | ms | 越小越好 |
| 16C64G/x4/IC5/mean | 3824.1645243055555 | ms | 越小越好 |
| 16C64G/x4/IC5/p99 | 7711.832 | ms | 越小越好 |
| 16C64G/x4/IC6/mean | 1215.6516666666666 | ms | 越小越好 |
| 16C64G/x4/IC6/p99 | 2203.095 | ms | 越小越好 |
| 16C64G/x4/IC7/mean | 101.57643220338983 | ms | 越小越好 |
| 16C64G/x4/IC7/p99 | 874.904 | ms | 越小越好 |
| 16C64G/x4/IC8/mean | 110.85204470588235 | ms | 越小越好 |
| 16C64G/x4/IC8/p99 | 886.397 | ms | 越小越好 |
| 16C64G/x4/IC9/mean | 24682.16465151515 | ms | 越小越好 |
| 16C64G/x4/IC9/p99 | 29832.799 | ms | 越小越好 |
| 16C64G/x4/IC10/mean | 4917.748183150184 | ms | 越小越好 |
| 16C64G/x4/IC10/p99 | 6828.785 | ms | 越小越好 |
| 16C64G/x4/IC11/mean | 447.91287263681596 | ms | 越小越好 |
| 16C64G/x4/IC11/p99 | 1349.377 | ms | 越小越好 |
| 16C64G/x4/IC12/mean | 1344.2783310344828 | ms | 越小越好 |
| 16C64G/x4/IC12/p99 | 2439.988 | ms | 越小越好 |
| 16C64G/x4/IC13/mean | 74.24494925373135 | ms | 越小越好 |
| 16C64G/x4/IC13/p99 | 614.722 | ms | 越小越好 |
| 16C64G/x4/IC14/mean | 5316.706474358974 | ms | 越小越好 |
| 16C64G/x4/IC14/p99 | 15024.803 | ms | 越小越好 |
| 16C64G/x4/IS1/mean | 40.36973036988968 | ms | 越小越好 |
| 16C64G/x4/IS1/p99 | 486.357 | ms | 越小越好 |
| 16C64G/x4/IS2/mean | 563.83169024443 | ms | 越小越好 |
| 16C64G/x4/IS2/p99 | 2719.349 | ms | 越小越好 |
| 16C64G/x4/IS3/mean | 70.76618981181052 | ms | 越小越好 |
| 16C64G/x4/IS3/p99 | 649.564 | ms | 越小越好 |
| 16C64G/x4/IS4/mean | 44.539990660295395 | ms | 越小越好 |
| 16C64G/x4/IS4/p99 | 519.559 | ms | 越小越好 |
| 16C64G/x4/IS5/mean | 55.22583927019982 | ms | 越小越好 |
| 16C64G/x4/IS5/p99 | 607.146 | ms | 越小越好 |
| 16C64G/x4/IS6/mean | 104.92225695047784 | ms | 越小越好 |
| 16C64G/x4/IS6/p99 | 847.177 | ms | 越小越好 |
| 16C64G/x4/IS7/mean | 69.12307678105995 | ms | 越小越好 |
| 16C64G/x4/IS7/p99 | 698.783 | ms | 越小越好 |
| 16C64G/x4/IU1/mean | 148.59733333333335 | ms | 越小越好 |
| 16C64G/x4/IU1/p99 | 200.373 | ms | 越小越好 |
| 16C64G/x4/IU2/mean | 12.124496362433861 | ms | 越小越好 |
| 16C64G/x4/IU2/p99 | 36.497 | ms | 越小越好 |
| 16C64G/x4/IU3/mean | 11.614153908138599 | ms | 越小越好 |
| 16C64G/x4/IU3/p99 | 35.436 | ms | 越小越好 |
| 16C64G/x4/IU4/mean | 34.69237254901961 | ms | 越小越好 |
| 16C64G/x4/IU4/p99 | 76.978 | ms | 越小越好 |
| 16C64G/x4/IU5/mean | 11.755782511923687 | ms | 越小越好 |
| 16C64G/x4/IU5/p99 | 34.227 | ms | 越小越好 |
| 16C64G/x4/IU6/mean | 49.132375096674394 | ms | 越小越好 |
| 16C64G/x4/IU6/p99 | 115.987 | ms | 越小越好 |
| 16C64G/x4/IU7/mean | 54.235962598425196 | ms | 越小越好 |
| 16C64G/x4/IU7/p99 | 143.589 | ms | 越小越好 |
| 16C64G/x4/IU8/mean | 11.6991953125 | ms | 越小越好 |
| 16C64G/x4/IU8/p99 | 32.306 | ms | 越小越好 |
| 16C64G/x4/throughput | 63.677782388599994 | ops/s | 越大越好 |
| 16C64G/x4/throughput_cv | 0.004040285729558212 | ratio | 越小越好 |
| 16C64G/x4/throughput_max | 63.85549085380831 | ops/s | 越大越好 |
| 16C64G/x4/throughput_min | 63.38275846788558 | ops/s | 越大越好 |

#### 16C64G/x8

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| 16C64G/x8/IC1/mean | 5986.350662585034 | ms | 越小越好 |
| 16C64G/x8/IC1/p99 | 7752.231 | ms | 越小越好 |
| 16C64G/x8/IC2/mean | 342.6543643410852 | ms | 越小越好 |
| 16C64G/x8/IC2/p99 | 1176.257 | ms | 越小越好 |
| 16C64G/x8/IC3/mean | 2233.519661904762 | ms | 越小越好 |
| 16C64G/x8/IC3/p99 | 3982.154 | ms | 越小越好 |
| 16C64G/x8/IC4/mean | 569.0430225988702 | ms | 越小越好 |
| 16C64G/x8/IC4/p99 | 1369.352 | ms | 越小越好 |
| 16C64G/x8/IC5/mean | 3799.1405416666666 | ms | 越小越好 |
| 16C64G/x8/IC5/p99 | 7940.062 | ms | 越小越好 |
| 16C64G/x8/IC6/mean | 1171.6122098765431 | ms | 越小越好 |
| 16C64G/x8/IC6/p99 | 2183.957 | ms | 越小越好 |
| 16C64G/x8/IC7/mean | 99.49785875706215 | ms | 越小越好 |
| 16C64G/x8/IC7/p99 | 838.085 | ms | 越小越好 |
| 16C64G/x8/IC8/mean | 103.38512549019607 | ms | 越小越好 |
| 16C64G/x8/IC8/p99 | 806.603 | ms | 越小越好 |
| 16C64G/x8/IC9/mean | 24841.781818181815 | ms | 越小越好 |
| 16C64G/x8/IC9/p99 | 29876.184 | ms | 越小越好 |
| 16C64G/x8/IC10/mean | 4957.6307710622705 | ms | 越小越好 |
| 16C64G/x8/IC10/p99 | 6614.044 | ms | 越小越好 |
| 16C64G/x8/IC11/mean | 450.43305273631836 | ms | 越小越好 |
| 16C64G/x8/IC11/p99 | 1341.037 | ms | 越小越好 |
| 16C64G/x8/IC12/mean | 1383.8372 | ms | 越小越好 |
| 16C64G/x8/IC12/p99 | 2500.919 | ms | 越小越好 |
| 16C64G/x8/IC13/mean | 80.19342388059701 | ms | 越小越好 |
| 16C64G/x8/IC13/p99 | 715.254 | ms | 越小越好 |
| 16C64G/x8/IC14/mean | 5360.981946153846 | ms | 越小越好 |
| 16C64G/x8/IC14/p99 | 15686.564 | ms | 越小越好 |
| 16C64G/x8/IS1/mean | 41.93220398492191 | ms | 越小越好 |
| 16C64G/x8/IS1/p99 | 489.935 | ms | 越小越好 |
| 16C64G/x8/IS2/mean | 572.0131557350564 | ms | 越小越好 |
| 16C64G/x8/IS2/p99 | 2808.04 | ms | 越小越好 |
| 16C64G/x8/IS3/mean | 72.1137872913301 | ms | 越小越好 |
| 16C64G/x8/IS3/p99 | 638.756 | ms | 越小越好 |
| 16C64G/x8/IS4/mean | 44.701237982067624 | ms | 越小越好 |
| 16C64G/x8/IS4/p99 | 503.559 | ms | 越小越好 |
| 16C64G/x8/IS5/mean | 55.7246681430269 | ms | 越小越好 |
| 16C64G/x8/IS5/p99 | 591.513 | ms | 越小越好 |
| 16C64G/x8/IS6/mean | 107.14692600194448 | ms | 越小越好 |
| 16C64G/x8/IS6/p99 | 819.467 | ms | 越小越好 |
| 16C64G/x8/IS7/mean | 72.94198876525871 | ms | 越小越好 |
| 16C64G/x8/IS7/p99 | 735.997 | ms | 越小越好 |
| 16C64G/x8/IU1/mean | 132.89466666666667 | ms | 越小越好 |
| 16C64G/x8/IU1/p99 | 151.592 | ms | 越小越好 |
| 16C64G/x8/IU2/mean | 12.240498015873015 | ms | 越小越好 |
| 16C64G/x8/IU2/p99 | 37.867 | ms | 越小越好 |
| 16C64G/x8/IU3/mean | 11.859999194198227 | ms | 越小越好 |
| 16C64G/x8/IU3/p99 | 34.318 | ms | 越小越好 |
| 16C64G/x8/IU4/mean | 33.34128431372549 | ms | 越小越好 |
| 16C64G/x8/IU4/p99 | 78.109 | ms | 越小越好 |
| 16C64G/x8/IU5/mean | 11.673478855325914 | ms | 越小越好 |
| 16C64G/x8/IU5/p99 | 35.007 | ms | 越小越好 |
| 16C64G/x8/IU6/mean | 46.058458623356536 | ms | 越小越好 |
| 16C64G/x8/IU6/p99 | 115.641 | ms | 越小越好 |
| 16C64G/x8/IU7/mean | 54.11237631233596 | ms | 越小越好 |
| 16C64G/x8/IU7/p99 | 158.819 | ms | 越小越好 |
| 16C64G/x8/IU8/mean | 11.583791666666666 | ms | 越小越好 |
| 16C64G/x8/IU8/p99 | 37.714 | ms | 越小越好 |
| 16C64G/x8/throughput | 63.81574826884708 | ops/s | 越大越好 |
| 16C64G/x8/throughput_cv | 0.007046429724426858 | ratio | 越小越好 |
| 16C64G/x8/throughput_max | 64.29319847162299 | ops/s | 越大越好 |
| 16C64G/x8/throughput_min | 63.40028338232575 | ops/s | 越大越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
