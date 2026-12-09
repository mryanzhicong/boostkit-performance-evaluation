# Parquet 3.5.2 单节点 TPC-DS 性能测试

> 软件名称：本用例在 `config/categories.yaml`、`case.yaml` 与流水线中的软件名称为 `Parquet`（分支 `adapt-Parquet-3.5.2`）；Spark 3.5.2 是本用例的执行引擎。

本用例在单台 aarch64（鲲鹏）服务器上，用 openEuler 24.03 LTS SP4 官方容器镜像启动**一个私有容器**，
在容器内构建完整的单机大数据栈——ZooKeeper 3.4.6、HDFS/YARN（Hadoop 3.2.0）、MariaDB、Hive 3.1.0
（Metastore + HiveServer2）、Tez 0.10.0 与 Spark 3.5.2——并由 Spark 原生引擎（YARN client 模式）
执行 TPC-DS SF100 的 103 个查询。容器**不设置 CPU、内存或 NUMA 配额**（不传 `--cpus`/`--memory`，
也不做绑核），宿主机只提供 Docker、Python 3、curl 与校验命令，不向宿主机安装任何大数据服务、不修改宿主机配置。
同一批阶段函数既是 Framework 六阶段（`prepare/build/start/test/stop/finalize`）的实现，也是独立入口
`Parquet_test.sh` 的实现；两条路径产出同一份结果目录（Framework 下为
`.perf-output/Bigdata/Parquet/3.5.2/aarch64/<run-id>/`）。用例不区分 `base/optimized` 变体：`--variant base`
是默认路径，`optimized` 入口位于 `scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建阶段
（创建容器之前）以退出码 10 明确失败，不会退回基础版，也不会有任何指标落盘。本次只在 aarch64 上验证；
x86_64 的包下载映射已提供，但不宣称实测通过。

> **分支说明**：本分支（`Parquet`）把 TPC-DS 数据集格式从 ORC 换成 **Parquet**，
> 其余软件栈、资源参数、查询集与计时口径与 `codex/adapter-spark-3.5.2` 分支完全一致，
> 便于对比两种文件格式下的查询耗时。数据格式由 `scripts/runtime.py` 的
> `DATASET_FORMAT` 统一控制（`tpcds-setup.sh` 的 `FORMAT` 环境变量），库名为
> `tpcds_bin_partitioned_decimal_parquet_100`。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| 被测软件 | Spark 3.5.2（`spark-3.5.2-bin-hadoop3`，原生引擎、未加载 Gluten/Velox/Bolt/OmniOperator/Celeborn/数据湖插件），配 Hadoop 3.2.0、Hive 3.1.0、Tez 0.10.0、ZooKeeper 3.4.6、MariaDB（openEuler 24.03 发行源版本）、OpenJDK 8u252-b09 | 全部安装在同一私有容器内，解包到 `${PERF_WORK_DIR}/packages/<发行目录>`；版本与 RPM 清单写入 `versions.json`、`rpm-packages.txt` |
| 测试工具 | TPC-DS 工具包 `hive-testbench-hdp3-arm.zip`（OmniOperatorDebugAgent `tpcds` release，提交 `5bd9edd86452ca27d9d2a34812f34d626168c449`，sha256 `11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de`）；用其中的 `tpcds-gen/target/`（`dsdgen`/`dsqgen`）、`settings/`、`ddl-tpcds/`、`tpcds-setup.sh` 与 `spark-queries-tpcds/`；计时由自研 `runtime.py` 读取 `spark-sql` 的 `Time taken:` 行完成 | 103 份 SQL 的 SHA-256 冻结在 `scripts/reference/queries.sha256.json`，安装与测量前各校验一次；工具包解包到 `${PERF_WORK_DIR}/packages`，`spark-sql` 在容器内调用 |
| 测试数据集 | TPC-DS SF100（100 GB 级），24 张表，Parquet + decimal + 分区表，库名 `tpcds_bin_partitioned_decimal_parquet_100`，由工具包 `FORMAT=parquet bash tpcds-setup.sh 100` 在本次容器的私有 HDFS 上现场生成 | HDFS 内的 `tpcds-data` 与结果目录的 `dataset.json`、`ddl/`、`table-counts/`、`data-files.log` |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz` 与其 `.sha256sum`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load`，并在 `docker run` 前核对发行版与镜像架构 |

> 内网加速地址 `https://mirrors.tools.huawei.com/openeuler/openEuler-24.03-LTS-SP4/docker_img/` 与官方
> `repo.openeuler.org` 目录结构一致。容器内的 openEuler 源在装包前改写为
> `repo.huaweicloud.com/openeuler`（并注释 `meta` 元数据地址），只影响本次容器。

## Spark 获取、构建与容器启动

### 1. 获取顺序与校验

三段式：公共离线目录 `/home/runner/software/spark/packages/` → 本任务 `${PERF_WORK_DIR}/downloads/`
→ 官方发布地址。命中缓存的判定标准是**发布校验值逐字相符**，不只看文件名。按架构的包与校验值：

| 组件 | 归档 | 校验算法与发布校验值 | 下载源 |
|---|---|---|---|
| Spark | `spark-3.5.2-bin-hadoop3.tgz` | sha512 `ae243483c2d07dc0feade02ac681956e9577e22935e32bb4ffca4fce02243682ca71dadeff9e6566153e132b0a71c518ded2dc58d08a124679843bffd3237539` | `archive.apache.org/dist/spark/spark-3.5.2/` |
| Hadoop | `hadoop-3.2.0.tar.gz` | sha256 `226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64` | `archive.apache.org/dist/hadoop/common/hadoop-3.2.0/` |
| Hive | `apache-hive-3.1.0-bin.tar.gz` | sha256 `f90b5988d4d81dafa97fa3059cfbb89ac6c8c1015b34b20f1e72902ddbb9927e` | `archive.apache.org/dist/hive/hive-3.1.0/` |
| Tez | `apache-tez-0.10.0-bin.tar.gz` | sha512 `bfdd65d031bf92b078237e6653c3a918eec18641981b17461c7d1faeefcfae9c84ab3bee64622bc15f1e5c647e292e3aa0df004fd6da2cf1f85caad91b94755e` | `archive.apache.org/dist/tez/0.10.0/` |
| ZooKeeper | `zookeeper-3.4.6.tar.gz` | sha1 `2a9e53f5990dfe0965834a525fbcad226bf93474` | `archive.apache.org/dist/zookeeper/zookeeper-3.4.6/` |
| JDBC | `mysql-connector-java-5.1.49.jar` | sha1 `cf76d2e4c9c3782a85c15c87bec5772b34ffd0e5` | Maven Central |
| JDK（aarch64） | `OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz` | sha256 `536bf397d98174b376da9ed49d2f659d65c7310318d8211444f4b7ba7c15e453` | AdoptOpenJDK `jdk8u252-b09` release |
| JDK（x86_64） | `OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz` | sha256 `2b59b5282ff32bce7abba8ad6b9fde34c15a98f949ad8ae43e789bbd78fc8862` | 同上（未实测） |
| TPC-DS（aarch64） | `hive-testbench-hdp3-arm.zip` | sha256 `11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de` | gitcode `helloxteen_/OmniOperatorDebugAgent` release |
| TPC-DS（x86_64） | `hive-testbench-hdp3-x86.zip` | sha256 `7248c0f9d3d4dfe8435cd6e8137c2023ed8008dcf9bc2d55ff7f2427699b81ee` | 同上（未实测） |

ZooKeeper 3.4.6 与 MySQL Connector/J 5.1.49 的上游只发布 SHA-1，这里保留该事实并在 `sources.json`
里记录算法，其余包使用 SHA-256/SHA-512。以下是实际命令形态（`${PERF_WORK_DIR}` 由
`PERF_WORK_DIR` 环境变量或默认值 `/home/runner/boostkit-perf/spark/<version>/<arch>/<run-id>` 给出）：

```bash
# 1) 资源预检：CPU、可用内存、剩余磁盘任一不足即失败（不改 SF、不降资源）
python3 software/Bigdata/Parquet/scripts/assets.py preflight      # 写 preflight.json

# 2) 校验并按需下载（缓存命中时只做校验，不联网）
python3 software/Bigdata/Parquet/scripts/assets.py download       # 写 sources.json
sha512sum "${PERF_WORK_DIR}/downloads/spark-3.5.2-bin-hadoop3.tgz"
sha256sum "${PERF_WORK_DIR}/downloads/apache-hive-3.1.0-bin.tar.gz"

# 3) 校验基础镜像归档后再 docker load
sha256sum "/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.${ARCH}.tar.xz"
docker load --input "/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.${ARCH}.tar.xz"
docker image inspect --format '{{.Architecture}}' "${IMAGE}"    # 必须是 arm64
docker run --rm --network=none "${IMAGE}" cat /etc/os-release   # 必须是 24.03 LTS SP4
```

### 2. 容器创建与容器内安装

容器只跑本用例的服务栈，`--hostname server1` 是 HDFS/YARN/Hive 互相寻址的唯一名字；
工作目录、结果目录按相同绝对路径挂进容器，用例自身目录只读挂载：

```bash
docker run --detach --name "boostkit-spark-${EXPECTED_ARCH}-${PERF_RUN_ID}" \
  --hostname server1 --network bridge \
  --label "boostkit.spark.run-id=${PERF_RUN_ID}" \
  --ulimit "nofile=1048576:1048576" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount "type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR},readonly" \
  "${IMAGE}" sleep infinity

docker exec "boostkit-spark-${EXPECTED_ARCH}-${PERF_RUN_ID}" sed -i \
  -e '/^meta/ s/^/#/' -e 's,repo.openeuler.org,repo.huaweicloud.com/openeuler,g' \
  /etc/yum.repos.d/openEuler.repo
docker exec "boostkit-spark-${EXPECTED_ARCH}-${PERF_RUN_ID}" dnf install -y \
  python3 mariadb-server mariadb procps-ng util-linux coreutils findutils tar gzip unzip \
  hostname shadow libaio openssl-libs zlib snappy which make gcc
docker exec -e PERF_WORK_DIR -e RESULTS_DIR -e BENCH_UID="$(id -u)" -e BENCH_GID="$(id -g)" \
  "boostkit-spark-${EXPECTED_ARCH}-${PERF_RUN_ID}" \
  python3 "${SCRIPT_DIR}/scripts/runtime.py" install
```

- **不设置 CPU、内存或 NUMA 配额**：不传 `--cpus`/`--cpuset-cpus`/`--cpuset-mems`/`--memory`，
  资源约束来自宿主机本身；YARN 自己的 64 vcore / 371200 MB 是**被测软件配置**，不是容器配额。
  `--ulimit nofile=1048576:1048576` 只是文件描述符上限（openEuler 镜像默认软/硬都是 1024，
  YARN NodeManager 启动时就会 `Too many open files`），与 CPU、内存、NUMA 配额无关。
- **与其它容器用例的差异（有意取舍）**：本用例不使用 `--network=host`——HDFS DataNode、YARN
  NodeManager、Hive Metastore 与 Spark executor 全部通过 `server1` 在容器网络内互访，host 网络会与
  宿主已有的 9000/8088/9083 冲突；容器以 root 启动守护进程，再以与 runner 相同 UID/GID 的 `bench`
  用户运行全部计算进程，因此也没有 `--user`；宿主不新增任何监听项，无需映射。
- 容器内 `install` 做六件事：按上面表格解包并逐项核对版本；把 Tez 客户端 jar（仅 `tez-*.jar`）
  与 `tez-site.xml` 放进 Hive 目录（`HADOOP_CLASSPATH` 保持不设，否则会顶掉 Hive 启动脚本自建的
  classpath）；从 `hive-exec-3.1.0.jar` 里删掉它自带打包的 `com/google/common/**`（原因见下）；用容器
  自带的 gcc 重编 `dsdgen` 并重打 `tpcds-gen/target/lib/dsdgen.jar`（原因见下）；写
  `core-site.xml`、`hdfs-site.xml`、`yarn-site.xml`、`hive-site.xml`、`tez-site.xml`、
  `spark-defaults.conf`；写 `runtime-context.json`。
- 三处 guava 处理都是为 arm64 容器内的 Tez 链路服务的，且都不能省：Hive 自带的 guava-19 与 Hadoop 的
  guava-11 互相不替换（Hadoop 3.2 仍随包 guava-11，Hive 3.1 的 Calcite 1.16 需要 guava-19，替换会让
  Calcite 报 `ImmutableSortedMap` 的 `IncompatibleClassChangeError`）；`hive-exec` 里打包的 guava-19 必须
  删掉，因为 YARN 把该 jar 放进 Tez AM 的 `$PWD/*`，排在 Tez 归档之前，会让 AM 里的 Hadoop 3.2 报
  `NoSuchMethodError: Preconditions.checkArgument`；删掉后 HiveServer2 仍从 `$HIVE_HOME/lib` 取 guava-19，
  AM 改从 Tez 归档取 guava-27。
- 上传到 HDFS 的 `/apps/tez/tez.tar.gz` 由 Tez 随包的 `share/tez.tar.gz` 重打包：该归档的根目录必须直接放
  `tez-*.jar`（AM 的 classpath 是 `tezlib/*`），并且要把 Spark 自带的 `snappy-java-1.1.10.5.jar` 放到归档根目录
  覆盖 Tez 自带的 `lib/snappy-java-1.0.5.jar`——后者不含 aarch64 native，`DAGAppMaster` 会在
  `TezUtils.createByteStringFromConf` 处报 `FAILED_TO_LOAD_NATIVE_LIBRARY`。
- TPC-DS 的 `dsdgen` 把整条命令行重建进 201 字节的静态缓冲，参数累计超过 200 字节就报
  `QERR_CMDLINE_TOO_LONG`，而负责打印的函数又直接解引用当时为空的 `pCurrentFile`，于是生成任务不是
  打印错误而是段错误——表现为每个 map 任务都以退出码 139 失败。容器里的 YARN 任务目录
  （`.../usercache/bench/appcache/application_*/container_*`）经 `-dir` 拼进命令行后必然超过 200 字节，
  因此 `install` 把该缓冲放大到 4096 字节、给报错函数补上空指针保护，然后用容器自带的 gcc 按工具包里的
  `makefile` 重编 `dsdgen`（本机架构直接编译，无交叉编译），再用重编后的 `tools/` 重打
  `tpcds-gen/target/lib/dsdgen.jar`：`GenTable` 正是把这个 jar 作为分布式缓存发给 map 任务，任务解包后
  执行的就是其中的 `dsdgen`。重编后会以与真实任务等长的 `-dir` 跑一次 `call_center` 生成作为自检。
- 删除容器前必须核对 `boostkit.spark.run-id` 标签与本次 `PERF_RUN_ID` 相等，不等则拒绝清理（退出码 70）。

- **脚本出处**：`scripts/assets.py`、`scripts/builders/base.sh`、`scripts/runtime.py`

## 数据与运行顺序

1. **启动服务**（容器内，`runtime.py start`）：ZooKeeper（2181）→ HDFS（`namenode -format`、DataNode、
   SecondaryNameNode、JournalNode，9000）→ YARN（ResourceManager、NodeManager、TimelineServer，8088）
   → MariaDB（3306，`mariadb-install-db` + `hive` 库与本地测试账户）→ `schematool -initSchema` →
   Hive Metastore（9083）→ HiveServer2（10000）。每一步都做就绪判定（等待监听就绪、`hdfs dfsadmin
   -safemode wait`、`yarn node -list` 的 `Total Nodes` ≥ 1），失败即停。
2. **服务自检**：通过 HiveServer2 建表、插入、查询（Hive-on-Tez），确认 Metastore、Tez 与 HDFS 通路正常；
   日志与 `yarn node -list` 快照留在 `services/`。
3. **生成 TPC-DS SF100 数据**：在容器内的工具包目录执行 `FORMAT=parquet bash tpcds-setup.sh 100`，由 `dsdgen` 生成并
   转换成 Parquet（decimal schema），落到私有 HDFS 的 `tpcds_bin_partitioned_decimal_parquet_100` 库；
   随后校验 24 张表齐全、格式为 Parquet、每张表行数非零，并把 DDL、文件清单、行数写入结果目录。
   数据生成上限 12 小时，超时失败。
4. **执行查询**：4 轮全部查询，第 0 轮预热（不计入指标），第 1–3 轮测量；每轮按自然顺序执行
   `q1 … q99`（其中 q14/q23/q24/q39 各有 a/b 两个文件，共 103 个），单查询上限 30 分钟。
5. **采样与计时**：每份 SQL 单独起一个 `spark-sql` 进程，读取 CLI 的 `Time taken: N seconds` 作为该次
   查询耗时（含规划、执行与结果获取），同时记录返回行数与 YARN 分配采样。
6. **快照与清理**：停止服务前收集 `services/`、`effective-config/`、`spark-events/`（HDFS 上的事件日志），
   把工作目录与结果目录归还 runner 属主，然后停止并删除本 run-id 的容器；Framework 随后清理工作目录，
   独立入口在清理成功后同样删除工作目录。

实际执行形态（单查询，全部在容器内，客户端就是容器里的 `spark-sql` 进程）：

```bash
docker exec -e JAVA_HOME -e HADOOP_CONF_DIR -e HIVE_CONF_DIR -e TEZ_CONF_DIR \
  -e HADOOP_CLASSPATH -e SPARK_HOME "boostkit-spark-${EXPECTED_ARCH}-${PERF_RUN_ID}" \
  "${SPARK_HOME}/bin/spark-sql" --master yarn --deploy-mode client \
  --driver-cores 8 --driver-memory 20G \
  --num-executors 200 --executor-cores 8 --executor-memory 23g \
  --database tpcds_bin_partitioned_decimal_parquet_100 -f q1.sql
```

| 项目 | 取值（保留文档配置，不自动缩减） |
|---|---|
| YARN CPU / 内存 | 64 vcore / 371200 MB |
| driver | 8 核、20G |
| executor 请求 | 200 个，每个 8 核、23g（单机 64 vcore 不可能同时满足，保留原参数并记录实际获配） |
| 并行度 / shuffle partitions | 960 / 960 |
| JVM | executor 用 G1GC、`ActiveProcessorCount=8` |
| SQL 语义 | native Parquet、100M 广播阈值、AQE（含 join/skewed join）等文档其余配置 |
| 轮次 × 查询 | 4 轮 × 103 = 412 次执行（1 预热 + 3 测量） |
| 时间上限 | 数据生成 12 h、单查询 30 min、整用例 24 h（`case.yaml` 的 `timeout_minutes: 1440`） |

> **与整机直跑的差异**：服务端在容器、客户端在宿主机（组装容器、发起 `docker exec`、解析结果都在宿主，
> 容器内不跑任何计时包装器）；容器**不限制 CPU、内存与 NUMA 配额**，网络为 bridge（非 host），
> 因此数值接近整机直跑，但不与 host 网络或设了配额的场景横向比较。

- **脚本出处**：`scripts/runtime.py`、`scripts/stages/start.sh`、`scripts/stages/test.sh`

## 指标与产物

| 报告分组 | 指标 | 原始输出字段 | 单位 | 方向 |
|---|---|---|---|---|
| `TPC-DS SF100 / native Spark / partitioned Parquet` | 103 项，命名 `q<编号>/query_time`（`q1`…`q99`，`q14a`/`q14b`、`q23a`/`q23b`、`q24a`/`q24b`、`q39a`/`q39b` 为独立指标） | 第 1–3 轮 `spark-sql` 的 `Time taken: N seconds` 取中位数；同时保留 `samples`、`warmup_seconds`、`row_counts` | s | 越小越好 |

指标总数 **103 项**、1 个分组，与 `case.yaml` 的 `metrics.collection`（`results` → `value/unit/direction/group`）
一一对应；进程总墙钟时间、结果行数、YARN 分配只作为上下文，不混进查询指标。不输出官方 TPC-DS 分数，
也不做跨架构结论。

| 产物 | 内容 |
|---|---|
| `benchmark_spark.json` | 103 项指标 + 3 个原始样本 + 预热值 + 参数与资源采样，供 Framework 采集 |
| `timings.jsonl` | 412 次执行的命令、状态、计时、行数、分配采样 |
| `benchmark_spark_raw.log`、`queries/` | 完整逐查询输出（含失败输出） |
| `dataset.json`、`ddl/`、`table-counts/`、`data-files.log` | 24 张表的数据校验证据 |
| `versions.json`、`sources.json`、`rpm-packages.txt` | 安装版本、来源与校验值、系统依赖 |
| `preflight.json`、`runtime-context.json` | 资源预检、文档参数、实际获配资源 |
| `services/`、`effective-config/`、`spark-events/` | 服务日志、生效配置、Spark 事件日志 |
| `results.json`、`report.md` | 独立入口报告；Framework 运行由框架生成正式报告 |

解析严格性：`parse_benchmark.py` 要求 103 份 SQL 的文件集合与 SHA-256 全部吻合、412 次执行齐全且
每个查询都有 1 次预热 + 3 次测量、轮次与阶段标签一致、耗时与行数为有限值、`spark-sql` 退出码为 0 且输出
不含 `Error in query`/`FAILED`/`ParseException`/`SparkException` 之类的错误特征；缺样本、重复记录、
NaN、退出码非 0 一律失败，**绝不补零、不静默跳过**。错误特征只在**该查询完成之前**的输出现判：
查询结果与 `Time taken` 行之后、Spark 关闭阶段偶发的
`Could not find CoarseGrainedScheduler`（YARN 晚到的 `RemoveExecutor` 消息，退出码仍为 0）不属于测量，
原样保留在 `queries/` 日志里但不计为失败；查询完成之前出现同样特征仍判失败。

- **脚本出处**：`scripts/results/parse_benchmark.py`、`case.yaml`

## 独立运行

```bash
bash software/Bigdata/Parquet/Parquet_test.sh \
  --version 3.5.2 --variant base \
  --results-dir /home/runner/spark-results/3.5.2
```

独立入口依次执行 build → start → test → stop，任一阶段失败仍会执行 stop/finalize 并记录失败阶段；
只有 `stop` 清理成功才删除 `${PERF_WORK_DIR}`（`/home/runner/boostkit-perf/spark/` 前缀以外的路径拒绝清理），
因此完整数据集不会长期驻留。`--variant optimized` 在创建容器之前以退出码 10 明确失败。

```bash
# 1) 构建：预检 + 下载校验 + docker load + docker run + 容器内 install（见「获取、构建与容器启动」）
# 2) 启动：容器内起 ZooKeeper/HDFS/YARN/MariaDB/Hive/Tez，并做服务自检
# 3) 数据：bash tpcds-setup.sh 100，校验 24 张表
# 4) 测量：4 轮 × 103 查询，逐条 spark-sql；详见上节命令
# 5) 解析：python3 scripts/results/parse_benchmark.py <结果目录>
# 6) 收尾：python3 scripts/results/standalone_runtime.py 生成 results.json / report.md
```

Framework 调用方式：`framework/run_case.py --case software/Bigdata/Parquet/case.yaml --version 3.5.2
--architecture aarch64 --run-id <run-id> --stage {prepare,build,start,test,stop,finalize}` 逐个调用同名
阶段函数；两条路径产出同一批文件、同一批指标。本用例不更新基线（`update_baseline=false`）。

## 与参考材料的关系

- 部署手册来自用户提供的《大数据单机环境部署+tpcds.docx》；本用例把其中的手工步骤（宿主装包、
  改 `/etc/profile`、SSH 免密、固定 `/data` 与 `/usr/local` 路径）改写为单容器内的可重复流程：
  路径换成 `${PERF_WORK_DIR}`，守护进程直接在前台/后台启动，不依赖 SSH 与宿主机防火墙。
- Tez 使用同版本 Apache 官方 binary 包，不引入文档里未固定版本的定制 JNI 替换包；Hadoop native 库
  可用性单独记录（`hadoop checknative` 的结果进日志），不冒充原文的定制包。
- 修正了原文的几处笔误：Spark 解压目录、`JAVA_HOME` 含空格、`--databases` 应为 `--database`、
  Hadoop 3 的 HTTP 配置名。
- 原包默认生成的是 `tpcds_bin_partitioned_decimal_orc_100`；本分支通过工具包的 `FORMAT=parquet`
  开关生成同 schema 的 `tpcds_bin_partitioned_decimal_parquet_100`，不伪称文档示例里的 varchar schema。
- 查询集合就是原包的 99 个模板 / 103 个文件，a/b 两组按独立指标执行；不裁剪、不只跑子集。

## 已知限制

- `optimized` 变体未实现，构建阶段以退出码 10 失败，不会退回基础版，也不会产出指标。
- 只验证 aarch64；x86_64 需要同名的 `amd64` 包（JDK 与 TPC-DS 工具包），脚本按架构拼路径但尚无 x86_64 证据。
- 资源门槛固定：预检要求 ≥64 个可用逻辑 CPU、≥416 GiB 可用内存、≥500 GB 剩余磁盘（YARN + driver +
  服务 + SF100 临时数据）。资源不足直接失败，不降低 SF、不降低 YARN/executor 参数。
- 200 个 8 核 executor 在 64 vcore 单机上不可能同时满足：保留申请值，实际并发由 YARN 决定，
  `runtime-context.json` 记录观测到的最大 executor 数；等待资源会显著拉长总时长。
- 容器不设 CPU/内存/NUMA 配额，因此本用例的数值不能与设了配额的用例横向比较；跨用例比较只看同一
  配置下的历史 run。
- 查询结果不做官方 TPC-DS 答案集校验，只记录行数与完整性；不宣称等价于官方审计结果。
- 离线 runner 不能访问 Docker Hub：镜像取自 openEuler 官方归档，Spark/Hadoop/Hive/Tez/ZooKeeper/JDK
  必须能访问公网或预先放入 `/home/runner/software/spark/packages/`。

## 实测结果

以下数值是 **ORC 版本（`codex/adapter-spark-3.5.2` 分支）** 的 aarch64 单容器完整运行
`spark-rehearsal-2`，在此仅作格式对比参考；本分支（Parquet）的数值由 aarch64 Blue 运行产出，
结果目录中的 `benchmark_spark.json` 与运行记录为准，运行结束后回填本节。

| 项目 | 结果 |
|---|---|
| 参考运行 | `spark-rehearsal-2`（ORC 分支），aarch64，单容器，24 张 ORC 表（SF100） |
| 执行 | 412 次 `spark-sql` 进程，全部退出码 0 且各含唯一 `Time taken:` |
| 测量阶段墙钟 | 2026-11-29 19:33 – 2026-11-30 01:09 UTC，约 5.6 h（含 412 次进程启动/结束） |
| 预热轮（第 0 轮） | 合计 1362.9 s，单查询 3.85–30.09 s |
| 测量轮（第 1–3 轮） | 每轮合计 1359.1 / 1362.1 / 1361.5 s；103 项中位数合计 1360.7 s |
| 单查询中位数 | 最快 `q32` 4.07 s，最慢 `q23b` 28.83 s，中位数 11.41 s |

| 查询 | 中位数 (s) | 预热 (s) | 3 轮样本 (s) | 返回行数（预热/3 轮测量） |
|---|---|---|---|---|
| `q1` | 10.75 | 11.04 | 10.69/11.35/10.75 | 100/100/100/100 |
| `q2` | 12.96 | 12.78 | 13.21/12.96/12.90 | 2513/2513/2513/2513 |
| `q3` | 8.25 | 8.47 | 7.97/8.28/8.25 | 100/100/100/100 |
| `q4` | 28.82 | 30.09 | 29.35/28.82/28.58 | 100/100/100/100 |
| `q5` | 13.64 | 13.78 | 13.89/13.64/13.63 | 100/100/100/100 |
| `q6` | 10.10 | 10.66 | 10.10/10.02/11.66 | 52/52/52/52 |
| `q7` | 9.64 | 9.51 | 9.65/9.64/9.42 | 100/100/100/100 |
| `q8` | 10.02 | 9.99 | 10.02/9.15/10.48 | 10/10/10/10 |
| `q9` | 13.07 | 13.73 | 12.47/13.27/13.07 | 1/1/1/1 |
| `q10` | 11.79 | 11.30 | 11.79/11.83/11.72 | 100/100/100/100 |
| `q11` | 19.97 | 20.04 | 20.48/19.97/19.32 | 100/100/100/100 |
| `q12` | 9.01 | 9.22 | 9.01/8.93/9.18 | 100/100/100/100 |
| `q13` | 9.32 | 8.70 | 9.32/8.98/9.33 | 1/1/1/1 |
| `q14a` | 25.34 | 25.22 | 25.32/25.34/25.49 | 100/100/100/100 |
| `q14b` | 23.33 | 23.63 | 23.10/25.09/23.33 | 100/100/100/100 |
| `q15` | 8.30 | 8.07 | 8.32/8.30/8.19 | 100/100/100/100 |
| `q16` | 17.77 | 17.25 | 18.16/16.82/17.77 | 1/1/1/1 |
| `q17` | 13.31 | 12.67 | 12.51/13.54/13.31 | 37/37/37/37 |
| `q18` | 10.53 | 10.30 | 10.53/10.36/10.69 | 100/100/100/100 |
| `q19` | 8.38 | 8.71 | 8.38/8.22/8.78 | 100/100/100/100 |
| `q20` | 9.11 | 8.74 | 9.24/9.07/9.11 | 100/100/100/100 |
| `q21` | 9.94 | 9.96 | 9.32/9.94/10.57 | 100/100/100/100 |
| `q22` | 18.41 | 18.09 | 19.35/18.41/17.83 | 100/100/100/100 |
| `q23a` | 26.48 | 26.44 | 25.77/27.97/26.48 | 1/1/1/1 |
| `q23b` | 28.83 | 28.03 | 28.83/28.66/28.89 | 100/100/100/100 |
| `q24a` | 23.61 | 22.51 | 23.62/22.26/23.61 | 187/187/187/187 |
| `q24b` | 23.27 | 22.49 | 23.27/22.26/23.52 | 30/30/30/30 |
| `q25` | 12.13 | 11.82 | 12.13/12.30/12.11 | 14/14/14/14 |
| `q26` | 9.51 | 9.44 | 9.57/9.47/9.51 | 100/100/100/100 |
| `q27` | 9.74 | 9.68 | 9.72/10.88/9.74 | 100/100/100/100 |
| `q28` | 17.35 | 17.33 | 17.35/16.59/17.36 | 1/1/1/1 |
| `q29` | 14.30 | 14.23 | 13.99/14.30/14.69 | 62/62/62/62 |
| `q30` | 12.54 | 12.25 | 12.54/12.55/12.47 | 100/100/100/100 |
| `q31` | 12.19 | 11.89 | 11.93/12.19/12.26 | 275/275/275/275 |
| `q32` | 4.07 | 3.85 | 4.07/4.08/3.91 | 0/0/0/0 |
| `q33` | 11.43 | 10.47 | 11.43/10.87/11.45 | 100/100/100/100 |
| `q34` | 9.03 | 9.15 | 9.03/8.62/9.17 | 2900/2900/2900/2900 |
| `q35` | 12.44 | 12.50 | 12.44/12.61/12.36 | 100/100/100/100 |
| `q36` | 9.66 | 9.18 | 9.66/10.37/9.51 | 100/100/100/100 |
| `q37` | 10.07 | 9.71 | 9.78/10.11/10.07 | 3/3/3/3 |
| `q38` | 15.22 | 15.16 | 15.22/15.24/15.10 | 1/1/1/1 |
| `q39a` | 11.40 | 11.78 | 11.22/11.86/11.40 | 7367/7367/7367/7367 |
| `q39b` | 11.88 | 12.60 | 11.54/11.88/11.92 | 297/297/297/297 |
| `q40` | 11.14 | 11.23 | 11.76/11.14/10.59 | 100/100/100/100 |
| `q41` | 8.46 | 9.03 | 7.84/9.09/8.46 | 100/100/100/100 |
| `q42` | 7.91 | 8.25 | 7.91/8.45/7.90 | 11/11/11/11 |
| `q43` | 8.63 | 8.45 | 8.75/8.63/8.46 | 100/100/100/100 |
| `q44` | 10.77 | 10.58 | 10.61/10.77/10.83 | 10/10/10/10 |
| `q45` | 8.41 | 8.16 | 8.41/8.17/8.95 | 100/100/100/100 |
| `q46` | 9.35 | 9.53 | 9.38/9.23/9.35 | 100/100/100/100 |
| `q47` | 12.76 | 12.75 | 12.43/13.01/12.76 | 100/100/100/100 |
| `q48` | 8.78 | 9.12 | 8.78/7.72/8.79 | 1/1/1/1 |
| `q49` | 14.22 | 14.14 | 14.10/15.25/14.22 | 100/100/100/100 |
| `q50` | 15.75 | 15.59 | 16.06/15.69/15.75 | 100/100/100/100 |
| `q51` | 15.89 | 16.65 | 15.89/16.41/15.49 | 100/100/100/100 |
| `q52` | 8.19 | 8.19 | 8.21/8.19/8.11 | 100/100/100/100 |
| `q53` | 9.38 | 9.79 | 9.22/9.38/9.59 | 100/100/100/100 |
| `q54` | 10.96 | 11.25 | 10.96/11.20/10.82 | 100/100/100/100 |
| `q55` | 8.29 | 8.18 | 8.29/8.03/8.37 | 100/100/100/100 |
| `q56` | 10.78 | 11.25 | 9.66/11.11/10.78 | 100/100/100/100 |
| `q57` | 12.86 | 12.83 | 12.92/12.77/12.86 | 100/100/100/100 |
| `q58` | 13.09 | 12.44 | 12.40/13.41/13.09 | 100/100/100/100 |
| `q59` | 12.75 | 13.11 | 12.75/13.06/12.56 | 100/100/100/100 |
| `q60` | 11.14 | 11.19 | 10.84/11.14/11.77 | 100/100/100/100 |
| `q61` | 8.48 | 8.42 | 8.56/8.48/8.24 | 1/1/1/1 |
| `q62` | 10.24 | 10.65 | 10.24/10.20/10.35 | 100/100/100/100 |
| `q63` | 9.21 | 9.15 | 9.10/9.21/9.76 | 100/100/100/100 |
| `q64` | 28.08 | 29.00 | 27.99/28.42/28.08 | 466/466/466/466 |
| `q65` | 12.96 | 13.10 | 12.97/12.63/12.96 | 100/100/100/100 |
| `q66` | 11.69 | 12.03 | 11.44/12.01/11.69 | 15/15/15/15 |
| `q67` | 20.54 | 20.79 | 20.71/20.54/20.41 | 100/100/100/100 |
| `q68` | 8.91 | 8.95 | 8.87/8.91/9.01 | 100/100/100/100 |
| `q69` | 11.08 | 11.41 | 11.05/11.37/11.08 | 100/100/100/100 |
| `q70` | 11.41 | 11.26 | 11.44/11.41/11.28 | 20/20/20/20 |
| `q71` | 10.52 | 10.71 | 10.69/10.21/10.52 | 59606/59606/59606/59606 |
| `q72` | 28.34 | 27.82 | 28.34/27.66/28.52 | 100/100/100/100 |
| `q73` | 8.76 | 8.81 | 9.07/8.76/8.67 | 58/58/58/58 |
| `q74` | 17.23 | 17.78 | 17.19/17.23/17.24 | 100/100/100/100 |
| `q75` | 25.28 | 25.08 | 25.69/25.28/24.88 | 100/100/100/100 |
| `q76` | 12.18 | 12.76 | 12.57/12.18/12.18 | 100/100/100/100 |
| `q77` | 11.81 | 12.14 | 11.81/12.55/11.48 | 100/100/100/100 |
| `q78` | 27.23 | 26.06 | 27.90/27.23/26.20 | 1/1/1/1 |
| `q79` | 8.84 | 8.52 | 8.73/8.84/9.24 | 100/100/100/100 |
| `q80` | 18.07 | 18.39 | 18.07/18.23/17.48 | 100/100/100/100 |
| `q81` | 11.76 | 11.45 | 12.10/11.76/11.51 | 100/100/100/100 |
| `q82` | 10.78 | 11.17 | 11.11/10.78/10.49 | 14/14/14/14 |
| `q83` | 12.43 | 13.14 | 12.43/11.19/12.81 | 100/100/100/100 |
| `q84` | 7.39 | 7.83 | 7.39/6.96/7.64 | 100/100/100/100 |
| `q85` | 12.62 | 12.31 | 12.35/12.96/12.62 | 50/50/50/50 |
| `q86` | 9.11 | 9.27 | 9.11/9.06/9.22 | 100/100/100/100 |
| `q87` | 14.99 | 15.16 | 14.78/16.04/14.99 | 1/1/1/1 |
| `q88` | 17.37 | 17.32 | 18.52/17.21/17.37 | 1/1/1/1 |
| `q89` | 9.53 | 9.21 | 9.53/9.16/9.55 | 100/100/100/100 |
| `q90` | 10.39 | 10.76 | 9.97/10.39/10.71 | 1/1/1/1 |
| `q91` | 9.07 | 9.05 | 9.32/9.04/9.07 | 30/30/30/30 |
| `q92` | 9.17 | 9.09 | 9.17/8.83/9.25 | 1/1/1/1 |
| `q93` | 16.85 | 16.81 | 16.86/16.59/16.85 | 100/100/100/100 |
| `q94` | 16.46 | 16.42 | 16.89/16.46/16.00 | 1/1/1/1 |
| `q95` | 22.60 | 23.59 | 22.60/22.50/22.65 | 1/1/1/1 |
| `q96` | 8.92 | 8.98 | 8.59/8.92/9.28 | 1/1/1/1 |
| `q97` | 12.85 | 12.91 | 12.96/12.85/12.62 | 1/1/1/1 |
| `q98` | 10.13 | 10.30 | 10.08/10.13/10.21 | 30579/30579/30579/30579 |
| `q99` | 11.03 | 11.13 | 10.43/11.07/11.03 | 100/100/100/100 |

`spark-sql` 的 `Time taken:` 覆盖查询规划、执行与结果获取；YARN 每次都要为新 driver 申请container，因此 412 次进程启动不计入单查询耗时才使数值可比。原始逐查询输出保存在 `queries/round-<0-3>/<查询>.sql.log`，`timings.jsonl` 保留每次执行的命令、退出码与分配采样。
