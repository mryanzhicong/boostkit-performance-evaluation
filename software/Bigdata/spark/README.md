# Spark 3.5.2 单节点 TPC-DS 性能测试

本用例在单台 aarch64（鲲鹏）服务器上，用 openEuler 24.03 LTS SP4 官方容器镜像启动**一个私有容器**，
在容器内构建完整的单机大数据栈——ZooKeeper 3.4.6、HDFS/YARN（Hadoop 3.2.0）、MariaDB、Hive 3.1.0
（Metastore + HiveServer2）、Tez 0.10.0 与 Spark 3.5.2——并由 Spark 原生引擎（YARN client 模式）
执行 TPC-DS SF100 的 103 个查询。容器**不设置 CPU、内存或 NUMA 配额**（不传 `--cpus`/`--memory`，
也不做绑核），宿主机只提供 Docker、Python 3、curl 与校验命令，不向宿主机安装任何大数据服务、不修改宿主机配置。
同一批阶段函数既是 Framework 六阶段（`prepare/build/start/test/stop/finalize`）的实现，也是独立入口
`spark_test.sh` 的实现；两条路径产出同一份结果目录（Framework 下为
`.perf-output/Bigdata/spark/3.5.2/aarch64/<run-id>/`）。用例不区分 `base/optimized` 变体：`--variant base`
是默认路径，`optimized` 入口位于 `scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建阶段
（创建容器之前）以退出码 10 明确失败，不会退回基础版，也不会有任何指标落盘。本次只在 aarch64 上验证；
x86_64 的包下载映射已提供，但不宣称实测通过。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| 被测软件 | Spark 3.5.2（`spark-3.5.2-bin-hadoop3`，原生引擎、未加载 Gluten/Velox/Bolt/OmniOperator/Celeborn/数据湖插件），配 Hadoop 3.2.0、Hive 3.1.0、Tez 0.10.0、ZooKeeper 3.4.6、MariaDB（openEuler 24.03 发行源版本）、OpenJDK 8u252-b09 | 全部安装在同一私有容器内，解包到 `${PERF_WORK_DIR}/packages/<发行目录>`；版本与 RPM 清单写入 `versions.json`、`rpm-packages.txt` |
| 测试工具 | TPC-DS 工具包 `hive-testbench-hdp3-arm.zip`（OmniOperatorDebugAgent `tpcds` release，提交 `5bd9edd86452ca27d9d2a34812f34d626168c449`，sha256 `11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de`）；用其中的 `tpcds-gen/target/`（`dsdgen`/`dsqgen`）、`settings/`、`ddl-tpcds/`、`tpcds-setup.sh` 与 `spark-queries-tpcds/`；计时由自研 `runtime.py` 读取 `spark-sql` 的 `Time taken:` 行完成 | 103 份 SQL 的 SHA-256 冻结在 `scripts/reference/queries.sha256.json`，安装与测量前各校验一次；工具包解包到 `${PERF_WORK_DIR}/packages`，`spark-sql` 在容器内调用 |
| 测试数据集 | TPC-DS SF100（100 GB 级），24 张表，ORC + decimal + 分区表，库名 `tpcds_bin_partitioned_decimal_orc_100`，由工具包 `tpcds-setup.sh 100` 在本次容器的私有 HDFS 上现场生成 | HDFS 内的 `tpcds-data` 与结果目录的 `dataset.json`、`ddl/`、`table-counts/`、`data-files.log` |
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
python3 software/Bigdata/spark/scripts/assets.py preflight      # 写 preflight.json

# 2) 校验并按需下载（缓存命中时只做校验，不联网）
python3 software/Bigdata/spark/scripts/assets.py download       # 写 sources.json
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
3. **生成 TPC-DS SF100 数据**：在容器内的工具包目录执行 `bash tpcds-setup.sh 100`，由 `dsdgen` 生成并
   转换成 ORC（decimal schema），落到私有 HDFS 的 `tpcds_bin_partitioned_decimal_orc_100` 库；
   随后校验 24 张表齐全、格式为 ORC、每张表行数非零，并把 DDL、文件清单、行数写入结果目录。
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
  --database tpcds_bin_partitioned_decimal_orc_100 -f q1.sql
```

| 项目 | 取值（保留文档配置，不自动缩减） |
|---|---|
| YARN CPU / 内存 | 64 vcore / 371200 MB |
| driver | 8 核、20G |
| executor 请求 | 200 个，每个 8 核、23g（单机 64 vcore 不可能同时满足，保留原参数并记录实际获配） |
| 并行度 / shuffle partitions | 960 / 960 |
| JVM | executor 用 G1GC、`ActiveProcessorCount=8` |
| SQL 语义 | native ORC、100M 广播阈值、AQE（含 join/skewed join）等文档其余配置 |
| 轮次 × 查询 | 4 轮 × 103 = 412 次执行（1 预热 + 3 测量） |
| 时间上限 | 数据生成 12 h、单查询 30 min、整用例 24 h（`case.yaml` 的 `timeout_minutes: 1440`） |

> **与整机直跑的差异**：服务端在容器、客户端在宿主机（组装容器、发起 `docker exec`、解析结果都在宿主，
> 容器内不跑任何计时包装器）；容器**不限制 CPU、内存与 NUMA 配额**，网络为 bridge（非 host），
> 因此数值接近整机直跑，但不与 host 网络或设了配额的场景横向比较。

- **脚本出处**：`scripts/runtime.py`、`scripts/stages/start.sh`、`scripts/stages/test.sh`

## 指标与产物

| 报告分组 | 指标 | 原始输出字段 | 单位 | 方向 |
|---|---|---|---|---|
| `TPC-DS SF100 / native Spark / partitioned ORC` | 103 项，命名 `q<编号>/query_time`（`q1`…`q99`，`q14a`/`q14b`、`q23a`/`q23b`、`q24a`/`q24b`、`q39a`/`q39b` 为独立指标） | 第 1–3 轮 `spark-sql` 的 `Time taken: N seconds` 取中位数；同时保留 `samples`、`warmup_seconds`、`row_counts` | s | 越小越好 |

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
bash software/Bigdata/spark/spark_test.sh \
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

Framework 调用方式：`framework/run_case.py --case software/Bigdata/spark/case.yaml --version 3.5.2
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
- 原包实际生成的是 `tpcds_bin_partitioned_decimal_orc_100`，本用例使用真实 schema/库名，不伪称
  文档示例里的 varchar schema。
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

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`47357712479-1`（结果目录时间 2026-12-05 06:36:44 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47357712479（attempt 1）
- 版本记录时间：`2026-12-04T16:33:16Z`
- 版本：请求 `3.5.2` / 实际 `3.5.2`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：hive_testbench tpcds release 2026-10-15
- 数据出处：`normalized_result.json`（results 分支 performance-results：Bigdata/spark/3.5.2/2026-12-05-06-36-44_47357712479-1/aarch64/normalized_result.json）

指标总数：103 项（全部列出，无截断）

#### TPC-DS SF100 / native Spark / partitioned Parquet

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q1/query_time | 10.365 | s | 越小越好 |
| q2/query_time | 13.874 | s | 越小越好 |
| q3/query_time | 7.883 | s | 越小越好 |
| q4/query_time | 27.671 | s | 越小越好 |
| q5/query_time | 14.046 | s | 越小越好 |
| q6/query_time | 9.166 | s | 越小越好 |
| q7/query_time | 9.175 | s | 越小越好 |
| q8/query_time | 9.342 | s | 越小越好 |
| q9/query_time | 12.143 | s | 越小越好 |
| q10/query_time | 11.807 | s | 越小越好 |
| q11/query_time | 19.548 | s | 越小越好 |
| q12/query_time | 8.524 | s | 越小越好 |
| q13/query_time | 8.27 | s | 越小越好 |
| q14a/query_time | 26.06 | s | 越小越好 |
| q14b/query_time | 23.368 | s | 越小越好 |
| q15/query_time | 8.057 | s | 越小越好 |
| q16/query_time | 17.21 | s | 越小越好 |
| q17/query_time | 12.854 | s | 越小越好 |
| q18/query_time | 10.179 | s | 越小越好 |
| q19/query_time | 8.329 | s | 越小越好 |
| q20/query_time | 8.653 | s | 越小越好 |
| q21/query_time | 8.805 | s | 越小越好 |
| q22/query_time | 15.232 | s | 越小越好 |
| q23a/query_time | 26.35 | s | 越小越好 |
| q23b/query_time | 29.339 | s | 越小越好 |
| q24a/query_time | 22.493 | s | 越小越好 |
| q24b/query_time | 22.547 | s | 越小越好 |
| q25/query_time | 11.676 | s | 越小越好 |
| q26/query_time | 8.502 | s | 越小越好 |
| q27/query_time | 8.645 | s | 越小越好 |
| q28/query_time | 17.764 | s | 越小越好 |
| q29/query_time | 14.643 | s | 越小越好 |
| q30/query_time | 11.97 | s | 越小越好 |
| q31/query_time | 11.532 | s | 越小越好 |
| q32/query_time | 3.916 | s | 越小越好 |
| q33/query_time | 9.439 | s | 越小越好 |
| q34/query_time | 9.064 | s | 越小越好 |
| q35/query_time | 12.296 | s | 越小越好 |
| q36/query_time | 9.413 | s | 越小越好 |
| q37/query_time | 9.17 | s | 越小越好 |
| q38/query_time | 14.816 | s | 越小越好 |
| q39a/query_time | 10.868 | s | 越小越好 |
| q39b/query_time | 10.867 | s | 越小越好 |
| q40/query_time | 11.205 | s | 越小越好 |
| q41/query_time | 7.488 | s | 越小越好 |
| q42/query_time | 7.578 | s | 越小越好 |
| q43/query_time | 8.387 | s | 越小越好 |
| q44/query_time | 10.196 | s | 越小越好 |
| q45/query_time | 8.568 | s | 越小越好 |
| q46/query_time | 9.168 | s | 越小越好 |
| q47/query_time | 12.476 | s | 越小越好 |
| q48/query_time | 7.887 | s | 越小越好 |
| q49/query_time | 13.561 | s | 越小越好 |
| q50/query_time | 15.524 | s | 越小越好 |
| q51/query_time | 16.037 | s | 越小越好 |
| q52/query_time | 7.761 | s | 越小越好 |
| q53/query_time | 9.131 | s | 越小越好 |
| q54/query_time | 10.481 | s | 越小越好 |
| q55/query_time | 8.001 | s | 越小越好 |
| q56/query_time | 9.539 | s | 越小越好 |
| q57/query_time | 12.921 | s | 越小越好 |
| q58/query_time | 11.044 | s | 越小越好 |
| q59/query_time | 13.277 | s | 越小越好 |
| q60/query_time | 9.845 | s | 越小越好 |
| q61/query_time | 8.395 | s | 越小越好 |
| q62/query_time | 10.097 | s | 越小越好 |
| q63/query_time | 8.92 | s | 越小越好 |
| q64/query_time | 22.992 | s | 越小越好 |
| q65/query_time | 12.894 | s | 越小越好 |
| q66/query_time | 11.826 | s | 越小越好 |
| q67/query_time | 22.031 | s | 越小越好 |
| q68/query_time | 8.743 | s | 越小越好 |
| q69/query_time | 11.467 | s | 越小越好 |
| q70/query_time | 11.317 | s | 越小越好 |
| q71/query_time | 10.197 | s | 越小越好 |
| q72/query_time | 24.317 | s | 越小越好 |
| q73/query_time | 8.534 | s | 越小越好 |
| q74/query_time | 17.81 | s | 越小越好 |
| q75/query_time | 24.895 | s | 越小越好 |
| q76/query_time | 11.62 | s | 越小越好 |
| q77/query_time | 11.486 | s | 越小越好 |
| q78/query_time | 26.598 | s | 越小越好 |
| q79/query_time | 8.684 | s | 越小越好 |
| q80/query_time | 16.056 | s | 越小越好 |
| q81/query_time | 11.365 | s | 越小越好 |
| q82/query_time | 9.866 | s | 越小越好 |
| q83/query_time | 10.748 | s | 越小越好 |
| q84/query_time | 7.367 | s | 越小越好 |
| q85/query_time | 12.02 | s | 越小越好 |
| q86/query_time | 9.006 | s | 越小越好 |
| q87/query_time | 15.03 | s | 越小越好 |
| q88/query_time | 14.897 | s | 越小越好 |
| q89/query_time | 8.727 | s | 越小越好 |
| q90/query_time | 9.627 | s | 越小越好 |
| q91/query_time | 8.638 | s | 越小越好 |
| q92/query_time | 8.595 | s | 越小越好 |
| q93/query_time | 16.865 | s | 越小越好 |
| q94/query_time | 15.65 | s | 越小越好 |
| q95/query_time | 21.76 | s | 越小越好 |
| q96/query_time | 8.744 | s | 越小越好 |
| q97/query_time | 12.942 | s | 越小越好 |
| q98/query_time | 9.907 | s | 越小越好 |
| q99/query_time | 10.409 | s | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
