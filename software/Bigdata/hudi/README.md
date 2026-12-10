# Hudi 0.15.0 on Spark 3.5.2 单节点 TPC-DS 性能测试

本用例在单台 aarch64（鲲鹏）或 x86_64 服务器上，用 openEuler 24.03 LTS SP4 官方容器镜像启动**一个私有容器**，
在容器内构建完整的单机大数据栈——ZooKeeper 3.4.6、HDFS/YARN（Hadoop 3.2.0）、MariaDB、Hive 3.1.0
（Metastore + HiveServer2）、Tez 0.10.0、Spark 3.5.2 与 **Hudi 0.15.0**——先用 Hive-on-Tez 生成
TPC-DS SF100 的 24 张 ORC 表，再把这 24 张表逐张改写成 Hudi 表（未分区 COW），最后由 Spark（YARN
client 模式）在 Hudi 表上执行 TPC-DS SF100 的 103 个查询。容器**不设置 CPU、内存或 NUMA 配额**
（不传 `--cpus`/`--cpuset-cpus`/`--cpuset-mems`/`--memory`，也不做绑核），宿主机只提供 Docker、
Python 3、curl 与校验命令，不向宿主机安装任何大数据服务、不修改宿主机配置。
同一批阶段函数既是 Framework 六阶段（`prepare/build/start/test/stop/finalize`）的实现，也是独立入口
`hudi_test.sh` 的实现；两条路径产出同一份结果目录（Framework 下为
`.perf-output/Bigdata/hudi/0.15.0/<arch>/<run-id>/`，`<arch>` 取 `EXPECTED_ARCH`）。用例不区分 `base/optimized` 变体：`--variant base`
是默认路径，`optimized` 入口位于 `scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建阶段
（创建容器之前）以退出码 10 明确失败，不会退回基础版，也不会有任何指标落盘。aarch64 与 x86_64 走同一套
阶段函数、同一份镜像映射与同一份查询锁，差异只有运行器标签带来的 `EXPECTED_ARCH`、JDK/TPC-DS 工具包和
`dsdgen` 的本机重编：架构判定见「x86_64 适配」。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| 被测软件 | Hudi 0.15.0（`hudi-spark3.5-bundle_2.12-0.15.0.jar`，Spark 3.5.2 的 Hudi 数据湖插件）+ Spark 3.5.2（`spark-3.5.2-bin-hadoop3`，原生引擎、未加载 Gluten/Velox/Bolt/OmniOperator/Celeborn），配 Hadoop 3.2.0、Hive 3.1.0、Tez 0.10.0、ZooKeeper 3.4.6、MariaDB（openEuler 24.03 发行源版本）、OpenJDK 8u252-b09 | 全部安装在同一私有容器内，Hudi bundle 落到 `$SPARK_HOME/jars`，其余解包到 `${PERF_WORK_DIR}/packages/<发行目录>`；版本与 RPM 清单写入 `versions.json`、`rpm-packages.txt` |
| 测试工具 | TPC-DS 工具包 `hive-testbench-hdp3-arm.zip`（OmniOperatorDebugAgent `tpcds` release，提交 `5bd9edd86452ca27d9d2a34812f34d626168c449`，sha256 `11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de`）；用其中的 `tpcds-gen/target/`（`dsdgen`/`dsqgen`）、`settings/`、`ddl-tpcds/`、`tpcds-setup.sh` 与 `spark-queries-tpcds/`；计时由自研 `runtime.py` 读取 `spark-sql` 的 `Time taken:` 行完成 | 103 份 SQL 的 SHA-256 冻结在 `scripts/reference/queries.sha256.json`，安装与测量前各校验一次；工具包解包到 `${PERF_WORK_DIR}/packages`，`spark-sql` 在容器内调用 |
| 测试数据集 | TPC-DS SF100（100 GB 级），24 张表：源表为 ORC + decimal + 分区表，库名 `tpcds_bin_partitioned_decimal_orc_100`（由 `tpcds-setup.sh 100` 现场生成）；被测表为同 24 张表的 Hudi 未分区 COW 副本，库名 `tpcds_hudi_orc_100` | HDFS 内的 `tpcds-data` 与结果目录的 `dataset.json`、`hudi-migration.json`、`ddl/`、`table-counts/`、`data-files.log` |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz` 与其 `.sha256sum`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load`，并在 `docker run` 前核对发行版与镜像架构 |

> 内网加速地址 `https://mirrors.tools.huawei.com/openeuler/openEuler-24.03-LTS-SP4/docker_img/` 与官方
> `repo.openeuler.org` 目录结构一致。容器内的 openEuler 源在装包前改写为
> `repo.huaweicloud.com/openeuler`（并注释 `meta` 元数据地址），只影响本次容器。

## Hudi 获取、构建与容器启动

### 1. 获取顺序与校验

三段式：公共离线目录 `/home/runner/software/hudi/packages/`（同机 Spark 用例的
`/home/runner/software/spark/packages/` 作为第二命中点）→ 本任务 `${PERF_WORK_DIR}/downloads/`
→ 官方发布地址。命中缓存的判定标准是**发布校验值逐字相符**，不只看文件名。按架构的包与校验值：

| 组件 | 归档 | 校验算法与发布校验值 | 下载源 |
|---|---|---|---|
| Hudi | `hudi-spark3.5-bundle_2.12-0.15.0.jar` | sha256 `aab6ecdb5c65fcd20406b980b31ccec294fae95693de947d5778f0b3fb4e302a` | `mirrors.huaweicloud.com/repository/maven/org/apache/hudi/` |
| Spark | `spark-3.5.2-bin-hadoop3.tgz` | sha512 `ae243483c2d07dc0feade02ac681956e9577e22935e32bb4ffca4fce02243682ca71dadeff9e6566153e132b0a71c518ded2dc58d08a124679843bffd3237539` | `archive.apache.org/dist/spark/spark-3.5.2/` |
| Hadoop | `hadoop-3.2.0.tar.gz` | sha256 `226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64` | `archive.apache.org/dist/hadoop/common/hadoop-3.2.0/` |
| Hive | `apache-hive-3.1.0-bin.tar.gz` | sha256 `f90b5988d4d81dafa97fa3059cfbb89ac6c8c1015b34b20f1e72902ddbb9927e` | `archive.apache.org/dist/hive/hive-3.1.0/` |
| Tez | `apache-tez-0.10.0-bin.tar.gz` | sha512 `bfdd65d031bf92b078237e6653c3a918eec18641981b17461c7d1faeefcfae9c84ab3bee64622bc15f1e5c647e292e3aa0df004fd6da2cf1f85caad91b94755e` | `archive.apache.org/dist/tez/0.10.0/` |
| ZooKeeper | `zookeeper-3.4.6.tar.gz` | sha1 `2a9e53f5990dfe0965834a525fbcad226bf93474` | `archive.apache.org/dist/zookeeper/zookeeper-3.4.6/` |
| JDBC | `mysql-connector-java-5.1.49.jar` | sha1 `cf76d2e4c9c3782a85c15c87bec5772b34ffd0e5` | Maven Central |
| JDK（aarch64） | `OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz` | sha256 `536bf397d98174b376da9ed49d2f659d65c7310318d8211444f4b7ba7c15e453` | AdoptOpenJDK `jdk8u252-b09` release |
| JDK（x86_64） | `OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz` | sha256 `2b59b5282ff32bce7abba8ad6b9fde34c15a98f949ad8ae43e789bbd78fc8862` | 同上 |
| TPC-DS（aarch64） | `hive-testbench-hdp3-arm.zip` | sha256 `11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de` | gitcode `helloxteen_/OmniOperatorDebugAgent` release |
| TPC-DS（x86_64） | `hive-testbench-hdp3-x86.zip` | sha256 `7248c0f9d3d4dfe8435cd6e8137c2023ed8008dcf9bc2d55ff7f2427699b81ee` | 同上 |

ZooKeeper 3.4.6 与 MySQL Connector/J 5.1.49 的上游只发布 SHA-1，这里保留该事实并在 `sources.json`
里记录算法，其余包使用 SHA-256/SHA-512。以下是实际命令形态（`${PERF_WORK_DIR}` 由
`PERF_WORK_DIR` 环境变量或默认值 `/home/runner/boostkit-perf/hudi/local-<run-id>` 给出）：

```bash
# 1) 资源预检：CPU、可用内存、剩余磁盘任一不足即失败（不改 SF、不降资源）
python3 software/Bigdata/hudi/scripts/assets.py preflight      # 写 preflight.json

# 2) 校验并按需下载（缓存命中时只做校验，不联网）
python3 software/Bigdata/hudi/scripts/assets.py download       # 写 sources.json
sha256sum "${PERF_WORK_DIR}/downloads/hudi-spark3.5-bundle_2.12-0.15.0.jar"
sha512sum "${PERF_WORK_DIR}/downloads/spark-3.5.2-bin-hadoop3.tgz"

# 3) 校验基础镜像归档后再 docker load
sha256sum "/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.${ARCH}.tar.xz"
docker load --input "/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.${ARCH}.tar.xz"
docker image inspect --format '{{.Architecture}}' "${IMAGE}"    # 必须与 EXPECTED_ARCH 一致（arm64/amd64）
docker run --rm --network=none "${IMAGE}" cat /etc/os-release   # 必须是 24.03 LTS SP4
```

### 2. 容器创建与容器内安装

容器只跑本用例的服务栈，`--hostname server1` 是 HDFS/YARN/Hive 互相寻址的唯一名字；
工作目录、结果目录按相同绝对路径挂进容器，用例自身目录只读挂载：

```bash
docker run --detach --name "boostkit-hudi-${EXPECTED_ARCH}-${PERF_RUN_ID}" \
  --hostname server1 --network bridge \
  --label "boostkit.hudi.run-id=${PERF_RUN_ID}" \
  --ulimit "nofile=1048576:1048576" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount "type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR},readonly" \
  "${IMAGE}" sleep infinity

docker exec "boostkit-hudi-${EXPECTED_ARCH}-${PERF_RUN_ID}" sed -i \
  -e '/^meta/ s/^/#/' -e 's,repo.openeuler.org,repo.huaweicloud.com/openeuler,g' \
  /etc/yum.repos.d/openEuler.repo
docker exec "boostkit-hudi-${EXPECTED_ARCH}-${PERF_RUN_ID}" dnf install -y \
  python3 mariadb-server mariadb procps-ng util-linux coreutils findutils tar gzip unzip \
  hostname shadow libaio openssl-libs zlib snappy which make gcc
docker exec -e PERF_WORK_DIR -e RESULTS_DIR -e BENCH_UID="$(id -u)" -e BENCH_GID="$(id -g)" \
  "boostkit-hudi-${EXPECTED_ARCH}-${PERF_RUN_ID}" \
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
- 容器内 `install` 做七件事：按上面表格解包并逐项核对版本；把 Tez 客户端 jar（仅 `tez-*.jar`）
  与 `tez-site.xml` 放进 Hive 目录（`HADOOP_CLASSPATH` 保持不设，否则会顶掉 Hive 启动脚本自建的
  classpath）；从 `hive-exec-3.1.0.jar` 里删掉它自带打包的 `com/google/common/**`（原因见下）；用容器
  自带的 gcc 重编 `dsdgen` 并重打 `tpcds-gen/target/lib/dsdgen.jar`（原因见下）；把
  `hudi-spark3.5-bundle_2.12-0.15.0.jar` 放进 `$SPARK_HOME/jars`；写
  `core-site.xml`、`hdfs-site.xml`、`yarn-site.xml`、`hive-site.xml`、`tez-site.xml`、
  `spark-defaults.conf`；写 `runtime-context.json`（含 `hudi_conf` 与 Hudi 库名）。
- 三处 guava 处理都是为容器内的 Tez 链路服务的（两种架构同样需要，且都不能省）：Hive 自带的 guava-19 与 Hadoop 的
  guava-11 互相不替换（Hadoop 3.2 仍随包 guava-11，Hive 3.1 的 Calcite 1.16 需要 guava-19，替换会让
  Calcite 报 `ImmutableSortedMap` 的 `IncompatibleClassChangeError`）；`hive-exec` 里打包的 guava-19 必须
  删掉，因为 YARN 把该 jar 放进 Tez AM 的 `$PWD/*`，排在 Tez 归档之前，会让 AM 里的 Hadoop 3.2 报
  `NoSuchMethodError: Preconditions.checkArgument`；删掉后 HiveServer2 仍从 `$HIVE_HOME/lib` 取 guava-19，
  AM 改从 Tez 归档取 guava-27。
- 上传到 HDFS 的 `/apps/tez/tez.tar.gz` 由 Tez 随包的 `share/tez.tar.gz` 重打包：该归档的根目录必须直接放
  `tez-*.jar`（AM 的 classpath 是 `tezlib/*`），并且要把 Spark 自带的 `snappy-java-1.1.10.5.jar` 放到归档根目录
  覆盖 Tez 自带的 `lib/snappy-java-1.0.5.jar`——后者不含 aarch64/x86_64 native，`DAGAppMaster` 会在
  `TezUtils.createByteStringFromConf` 处报 `FAILED_TO_LOAD_NATIVE_LIBRARY`。
- TPC-DS 的 `dsdgen` 把整条命令行重建进 201 字节的静态缓冲，参数累计超过 200 字节就报
  `QERR_CMDLINE_TOO_LONG`，而负责打印的函数又直接解引用当时为空的 `pCurrentFile`，于是生成任务不是
  打印错误而是段错误——表现为每个 map 任务都以退出码 139 失败。容器里的 YARN 任务目录
  （`.../usercache/bench/appcache/application_*/container_*`）经 `-dir` 拼进命令行后必然超过 200 字节，
  因此 `install` 把该缓冲放大到 4096 字节、给报错函数补上空指针保护，然后用容器自带的 gcc 按工具包里的
  `makefile` 重编 `dsdgen`（本机架构直接编译，无交叉编译），再用重编后的 `tools/` 重打
  `tpcds-gen/target/lib/dsdgen.jar`：`GenTable` 正是把这个 jar 作为分布式缓存发给 map 任务，任务解包后
  执行的就是其中的 `dsdgen`。重编后会以与真实任务等长的 `-dir` 跑一次 `call_center` 生成作为自检。
- 删除容器前必须核对 `boostkit.hudi.run-id` 标签与本次 `PERF_RUN_ID` 相等，不等则拒绝清理（退出码 70）。

- **脚本出处**：`scripts/assets.py`、`scripts/builders/base.sh`、`scripts/runtime.py`

## 数据与运行顺序

1. **启动服务栈**：容器内依次启动 ZooKeeper（2181）、HDFS（NameNode/DataNode/SecondaryNameNode/
   JournalNode，9000 与 50070）、YARN（ResourceManager/NodeManager/TimelineServer，8088）、MariaDB（3306）、
   Hive Metastore（9083）与 HiveServer2（10000），每个服务都等到可连接才继续；NodeManager 注册进
   ResourceManager 后把 `yarn node -list` 的等价快照写进 `yarn-ready.json`。
   日志与 `services/` 快照留在结果目录。
2. **生成 TPC-DS SF100 数据**：在容器内的工具包目录执行 `bash tpcds-setup.sh 100`，由 `dsdgen` 生成并
   转换成 ORC（decimal schema），落到私有 HDFS 的 `tpcds_bin_partitioned_decimal_orc_100` 库；
   随后校验 24 张表齐全、格式为 ORC、每张表行数非零，并把 DDL、文件清单、行数写入结果目录。
   数据生成上限 12 小时，超时失败。
3. **补齐 q30 依赖的列**：该工具包把 v2.13 的 DDL 与 v2.4 的查询集配在一起——DDL 里 `customer` 的最后
   一列叫 `c_last_review_date_sk`，而 q30 取的是 `c_last_review_date`。为不改动 103 份已冻结校验值的
   SQL，数据集侧给 `customer` 补出该列并用 `date_dim` 回填真实日期，再用改名把新表换回原表名；
   其余 102 份查询的列名与该 DDL 逐列比对一致。
4. **迁移到 Hudi**：`hive` 建库 `tpcds_hudi_orc_100`，然后对 24 张表逐张执行
   `CREATE TABLE tpcds_hudi_orc_100.<表> USING hudi TBLPROPERTIES(type='cow', primaryKey='_rowkey',
   'hoodie.metadata.enable'='false') AS SELECT *, monotonically_increasing_id() AS _rowkey FROM
   tpcds_bin_partitioned_decimal_orc_100.<表>`。每张表迁移后立即用 Spark 统计行数，要求与 ORC 源表
   **逐表相等**（否则判失败，绝不带病测量），并核对 HDFS 上的 `.hoodie` 元数据目录存在；结果写入
   `hudi-migration.json`、`hudi-migration/<表>.log` 与 `hudi-size.log`。
5. **执行查询**：4 轮全部查询，第 0 轮预热（不计入指标），第 1–3 轮测量；每轮按自然顺序执行
   `q1 … q99`（其中 q14/q23/q24/q39 各有 a/b 两个文件，共 103 个），单查询上限 30 分钟。
6. **采样与计时**：每份 SQL 单独起一个 `spark-sql` 进程，读取 CLI 的 `Time taken: N seconds` 作为该次
   查询耗时（含规划、执行与结果获取），同时记录返回行数与 YARN 分配采样。
7. **快照与清理**：停止服务前收集 `services/`、`effective-config/`、`spark-events/`（HDFS 上的事件日志），
   把工作目录与结果目录归还 runner 属主，然后停止并删除本 run-id 的容器；Framework 随后清理工作目录，
   独立入口在清理成功后同样删除工作目录。

实际执行形态（单查询，全部在容器内，客户端就是容器里的 `spark-sql` 进程；Hudi 配置来自被参考的
测试命令第 10.4 节，数据库换成 `tpcds_hudi_orc_100`）：

```bash
docker exec -e JAVA_HOME -e HADOOP_CONF_DIR -e HIVE_CONF_DIR -e TEZ_CONF_DIR \
  -e HADOOP_CLASSPATH -e SPARK_HOME "boostkit-hudi-${EXPECTED_ARCH}-${PERF_RUN_ID}" \
  "${SPARK_HOME}/bin/spark-sql" --master yarn --deploy-mode client \
  --driver-cores 8 --driver-memory 20G \
  --num-executors 200 --executor-cores 8 --executor-memory 32g \
  --conf spark.executor.extraJavaOptions='-XX:+UseG1GC -XX:ActiveProcessorCount=8' \
  --conf spark.task.cpus=1 --conf spark.sql.orc.impl=native \
  --conf spark.sql.autoBroadcastJoinThreshold=100M \
  --conf spark.default.parallelism=100 --conf spark.sql.shuffle.partitions=100 \
  --conf spark.sql.adaptive.enabled=true --conf spark.sql.adaptive.join.enabled=true \
  --conf spark.sql.adaptive.skewedJoin.enabled=true \
  --conf spark.serializer=org.apache.spark.serializer.KryoSerializer \
  --conf spark.network.timeout=600 --conf spark.sql.broadcastTimeout=600 \
  --conf spark.locality.wait=0 \
  --conf spark.sql.sources.parallelPartitionDiscovery.parallelism=60 \
  --conf spark.sql.extensions=org.apache.spark.sql.hudi.HoodieSparkSessionExtension \
  --conf spark.sql.catalog.spark_catalog=org.apache.spark.sql.hudi.catalog.HoodieCatalog \
  --conf spark.hadoop.hoodie.metadata.enable=false \
  --conf hoodie.datasource.write.partitionpath.urlencode=true \
  --conf hoodie.datasource.write.hive_style_partitioning=true \
  --conf spark.sql.hive.convertMetastoreOrc=false \
  --conf spark.sql.hive.convertMetastoreParquet=false \
  --conf spark.sql.parquet.datetimeRebaseModeInRead=LEGACY \
  --conf spark.sql.parquet.datetimeRebaseModeInWrite=LEGACY \
  --conf spark.sql.parquet.int96RebaseModeInRead=LEGACY \
  --conf spark.sql.parquet.int96RebaseModeInWrite=LEGACY \
  --database tpcds_hudi_orc_100 -f q1.sql
```

| 项目 | 取值（保留文档配置，不自动缩减） |
|---|---|
| YARN CPU / 内存 | 64 vcore / 371200 MB |
| driver | 8 核、20G |
| executor 请求 | 200 个，每个 8 核、32g（单机 64 vcore 不可能同时满足，保留原参数并记录实际获配） |
| 并行度 / shuffle partitions | 100 / 100 |
| Hudi 表 | 未分区 COW，`_rowkey` 为合成主键，`hoodie.metadata.enable=false` |

## 指标与产物

| 指标 | 单位 | 方向 | 含义 |
|---|---|---|---|
| `q<N>[a|b]/query_time`（103 项） | s | `lower_is_better` | 单条 TPC-DS 查询的 `spark-sql` 墙钟耗时（`Time taken:` 行），取第 1–3 轮中位数 |

- 指标：103 项 `q<N>[a|b]/query_time`，单位秒，方向 `lower_is_better`，`group` 为
  `TPC-DS SF100 / Hudi 0.15.0 files / unpartitioned COW`；每项为第 1–3 轮的中位数，样本全部保留，
  预热轮（第 0 轮）单独记录不参与中位数。解析器严格：缺轮次、重复执行、退出码非零、日志里出现
  错误关键字、`Time taken` 行数不为 1 都直接失败，绝不补零。错误特征只在**该查询完成之前**的输出现判：
  查询结果与 `Time taken` 行之后、Spark 关闭阶段偶发的 `Could not find CoarseGrainedScheduler`
  （YARN 晚到的 `RemoveExecutor` 消息，退出码仍为 0）不属于测量，原样保留在 `queries/` 日志里但不计为
  失败；查询完成之前出现同样特征仍判失败。
- 与整机直跑的差异：本用例的客户端（`spark-sql`）与被测服务端（YARN/DataNode/Hive/Spark executor）
  全部在同一个容器内，不限制 CPU 与内存；因此指标是**整机资源下的容器内单机结果**，与裸机直跑的差异
  只来自容器（bridge 网络、文件描述符上限），不来自配额或跨机网络。
- 产物（结果目录内）：`preflight.json`、`sources.json`、`versions.json`、`rpm-packages.txt`、
  `container-image.json`、`build_variant.json`、`runtime-context.json`、`dataset.json`、
  `hudi-migration.json`、`hudi-size.log`、`timings.jsonl`（412 条执行记录）、
  `benchmark_hudi_raw.log`（全部原始输出）、`benchmark_hudi.json`（规范化结果）、`queries/round-*/`、
  `ddl/`、`table-counts/`、`hudi-migration/`、`services/`、`effective-config/`、`spark-events/`。

## 独立运行

```bash
cd software/Bigdata/hudi
bash hudi_test.sh --version 0.15.0 --variant base --results-dir /tmp/hudi-results

# 1) 构建：预检 + 下载校验 + docker load + docker run + 容器内 install（见「获取、构建与容器启动」）
# 2) 启动：容器内起 ZooKeeper/HDFS/YARN/MariaDB/Hive/Tez，并做服务自检
# 3) 数据：bash tpcds-setup.sh 100，校验 24 张表
# 4) 迁移：24 张 ORC 表改写成 Hudi 表，逐表核对行数与 .hoodie
# 5) 测量：4 轮 × 103 查询，逐条 spark-sql；详见上节命令
# 6) 解析：python3 scripts/results/parse_benchmark.py <结果目录>
# 7) 收尾：python3 scripts/results/standalone_runtime.py 生成 results.json / report.md
```

## 与参考材料的关系

- 被测对象、栈版本、Hudi jar 版本、Hudi 相关 `--conf` 与 `--jars`、库名 `tpcds_hudi_orc_100` 均按被参考的
  测试文档执行；Hudi jar 取 Maven 归档（文档给的是内网文件服务地址，离线 runner 不可达）。
- **两处有意偏差**：
  1. 迁移脚本 `hivespark2hudi.sh` 只在内网文件服务上分发，改为等价的 Spark SQL CTAS
     （`USING hudi` + `TBLPROPERTIES`，逐表迁移、逐表核对行数），表结构与行数都与 ORC 源表一一对应；
     合成主键 `_rowkey` 保证 Hudi 写路径不去重。文档示例把库名写成 `tpcds_hudi_orc_1000`/`varchar`，
     本用例统一用与被测 Spark 用例相同的 SF100 decimal ORC 源表，库名 `tpcds_hudi_orc_100`。
  2. 文档第 10.4 节给 `--num-executors 2`；单机 64 vcore 下 2×8 核只有 16 vcore，4 轮 ×103 查询会超出
     用例 24 小时上限，因此保留文档的每-executor 形状（8 核 / 32g / 并行度 100），只把 executor **请求数**
     提到 200——与 Spark 用例同一口径，实际获配由 YARN 决定并记录在 `runtime-context.json`。
- 文档里的“将 orc 表迁移到 iceberg 数据湖”是笔误，本用例按 Hudi 数据湖实现。

## 已知限制

- 只用 openEuler 24.03 LTS SP4 容器；aarch64 与 x86_64 共用同一套阶段函数，架构由运行器标签决定
  （x86_64 的接入方式见「x86_64 适配」）。
- Hudi 表未分区、COW、单一合成主键：这是**固定负载定义**，不随优化目标变化；如果要评估 MoR/分区/聚簇，
  应作为另一个用例或变体，不能在本用例里改。
- 数据集只用 Hive-on-Tez 生成（不测量 Tez 性能）；103 个查询全部由 Spark on Hudi 执行，不经 Hive。
- 参考文档中的 Iceberg 迁移不在本用例范围；也不评估 Hudi 的增量视图、时间旅行或 MOR 读放大。

## x86_64 适配

两种架构执行同一份阶段函数与同一份 `document-config.json`，适配差异只有下面几处，全部由运行器标签传入的
`EXPECTED_ARCH`（`aarch64`/`arm64`、`x86_64`/`amd64` 两种写法均可，内部归一到 `aarch64`/`x86_64`）驱动：

| 环节 | aarch64 | x86_64 |
|---|---|---|
| 运行器架构门 | `EXPECTED_ARCH=aarch64` 才放行 | `EXPECTED_ARCH=x86_64` 才放行；与宿主不一致时 `configure_runtime_paths` 以退出码 20 拒绝，不落任何容器 |
| 容器镜像架构 | `arm64`（`validate_image_architecture`） | `amd64`（同一函数按 `EXPECTED_ARCH` 期望值校验） |
| JDK / TPC-DS 工具包 | `OpenJDK8U-jdk_aarch64_…` + `hive-testbench-hdp3-arm.zip` | `OpenJDK8U-jdk_x64_…` + `hive-testbench-hdp3-x86.zip`（sha256 见上表） |
| `dsdgen` 编译 | 容器内 `gcc` 本机重编（无交叉编译） | 同样容器内 `gcc` 本机重编，无需额外参数 |
| Hive 原生库校验 | `ELF machine == 183` | `ELF machine == 62`（`runtime.py` 按 `EXPECTED_ARCH` 取 62/183，非 64 位 ELF 视为非原生） |

独立运行示例（x86_64 机器上）：

```bash
EXPECTED_ARCH=x86_64 PERF_VARIANT=base PERF_RUN_ID=<unique-run-id> \
  ./software/Bigdata/hudi/hudi_test.sh prepare build start test stop finalize
```

Blue 里由 `architecture: x86_64` 的私有运行器触发，框架据此设置 `EXPECTED_ARCH=x86_64`；`aarch64` 的既有结果
不受影响，两架构的结果目录按 `<arch>` 分开。

## 实测结果

以下数值来自 aarch64 单容器 Blue 运行 `46423448129`（base 变体）：24 张 ORC（SF100）先迁移为 24 张 Hudi COW 表，再由 Spark 3.5.2 + Hudi 0.15.0 执行被冻结的 103 个 TPC-DS 查询（1 轮预热 + 3 轮测量）。回填本节后在同一棵代码树上重跑一次 Blue 作为 PR 正式证据，提交与运行一一对应。

| 项目 | 结果 |
|---|---|
| 运行 | `46423448129`，aarch64，单容器，24 张 Hudi COW 表（SF100，由 24 张 ORC 表迁移） |
| 数据迁移 | 24 张表，`type=cow`、不分区、记录键 `_rowkey`（`monotonically_increasing_id`）；逐表行数与 ORC 源表相等，合计 959,037,905 行 |
| 执行 | 412 次 `spark-sql` 进程，全部退出码 0 且各含唯一 `Time taken:` |
| 测量阶段墙钟 | 2026-11-30 14:09 – 2026-11-30 20:21 UTC，约 6.2 h（含 412 次进程启动/结束与每次 YARN 申请） |
| 预热轮（第 0 轮） | 合计 1911.6 s，单查询 5.43–60.05 s |
| 测量轮（第 1–3 轮） | 每轮合计 1880.0 / 1901.2 / 1880.5 s；103 项中位数合计 1881.5 s |
| 单查询中位数 | 最快 `q32` 5.23 s，最慢 `q72` 49.26 s，中位数 16.71 s |

| 查询 | 中位数 (s) | 预热 (s) | 3 轮样本 (s) | 返回行数（预热/3 轮测量） |
|---|---|---|---|---|
| `q1` | 14.72 | 15.41 | 14.30/14.78/14.72 | 100/100/100/100 |
| `q2` | 15.48 | 15.56 | 15.48/15.63/15.12 | 2513/2513/2513/2513 |
| `q3` | 12.20 | 12.94 | 12.22/10.89/12.20 | 100/100/100/100 |
| `q4` | 32.46 | 31.22 | 31.97/32.52/32.46 | 100/100/100/100 |
| `q5` | 23.63 | 25.23 | 23.63/25.89/22.09 | 100/100/100/100 |
| `q6` | 15.57 | 14.90 | 15.54/16.26/15.57 | 52/52/52/52 |
| `q7` | 15.45 | 15.03 | 15.93/15.45/15.26 | 100/100/100/100 |
| `q8` | 14.94 | 15.64 | 15.66/14.94/14.88 | 10/10/10/10 |
| `q9` | 15.54 | 15.50 | 15.54/15.83/15.36 | 1/1/1/1 |
| `q10` | 19.16 | 18.93 | 19.16/19.25/17.57 | 100/100/100/100 |
| `q11` | 22.43 | 22.37 | 22.43/24.08/21.75 | 100/100/100/100 |
| `q12` | 14.06 | 13.11 | 13.77/14.06/14.29 | 100/100/100/100 |
| `q13` | 16.26 | 15.36 | 16.64/14.64/16.26 | 1/1/1/1 |
| `q14a` | 29.18 | 31.25 | 30.26/28.89/29.18 | 100/100/100/100 |
| `q14b` | 27.54 | 28.02 | 27.54/29.98/27.40 | 100/100/100/100 |
| `q15` | 14.09 | 14.27 | 14.09/14.23/13.52 | 100/100/100/100 |
| `q16` | 21.41 | 21.14 | 21.41/24.30/21.28 | 1/1/1/1 |
| `q17` | 20.22 | 20.73 | 18.03/21.52/20.22 | 37/37/37/37 |
| `q18` | 15.58 | 16.65 | 15.57/17.81/15.58 | 100/100/100/100 |
| `q19` | 14.30 | 16.09 | 14.17/14.51/14.30 | 100/100/100/100 |
| `q20` | 13.42 | 14.13 | 13.42/14.50/13.14 | 100/100/100/100 |
| `q21` | 13.27 | 14.09 | 14.65/12.57/13.27 | 100/100/100/100 |
| `q22` | 18.32 | 20.11 | 17.17/20.70/18.32 | 100/100/100/100 |
| `q23a` | 30.91 | 33.15 | 30.33/30.91/31.83 | 1/1/1/1 |
| `q23b` | 32.92 | 32.16 | 31.38/32.92/33.93 | 100/100/100/100 |
| `q24a` | 24.08 | 24.21 | 23.34/24.08/24.62 | 187/187/187/187 |
| `q24b` | 22.76 | 24.95 | 23.61/22.76/22.53 | 30/30/30/30 |
| `q25` | 18.46 | 18.88 | 18.21/18.46/18.65 | 14/14/14/14 |
| `q26` | 14.15 | 14.97 | 15.35/13.18/14.15 | 100/100/100/100 |
| `q27` | 15.03 | 15.94 | 14.33/16.65/15.03 | 100/100/100/100 |
| `q28` | 17.13 | 17.33 | 17.13/17.02/17.70 | 1/1/1/1 |
| `q29` | 22.61 | 22.37 | 23.68/22.61/22.11 | 62/62/62/62 |
| `q30` | 16.05 | 15.88 | 16.05/17.11/15.35 | 100/100/100/100 |
| `q31` | 18.81 | 19.14 | 19.41/18.04/18.81 | 275/275/275/275 |
| `q32` | 5.23 | 5.43 | 5.26/5.23/3.24 | 0/0/0/0 |
| `q33` | 18.30 | 18.53 | 17.81/19.73/18.30 | 100/100/100/100 |
| `q34` | 14.40 | 14.53 | 14.22/14.68/14.40 | 2900/2900/2900/2900 |
| `q35` | 17.74 | 17.57 | 19.59/17.74/17.59 | 100/100/100/100 |
| `q36` | 15.01 | 14.68 | 14.79/15.34/15.01 | 100/100/100/100 |
| `q37` | 12.66 | 13.64 | 12.58/13.09/12.66 | 3/3/3/3 |
| `q38` | 19.54 | 19.90 | 19.91/19.54/19.46 | 1/1/1/1 |
| `q39a` | 15.15 | 16.81 | 15.38/15.15/15.01 | 7367/7367/7367/7367 |
| `q39b` | 15.40 | 14.90 | 15.00/16.83/15.40 | 297/297/297/297 |
| `q40` | 18.13 | 16.87 | 18.13/18.24/17.14 | 100/100/100/100 |
| `q41` | 10.56 | 9.73 | 9.42/10.62/10.56 | 100/100/100/100 |
| `q42` | 12.35 | 12.21 | 12.35/13.22/12.16 | 11/11/11/11 |
| `q43` | 13.24 | 12.52 | 13.37/12.50/13.24 | 100/100/100/100 |
| `q44` | 13.08 | 13.39 | 12.57/13.46/13.08 | 10/10/10/10 |
| `q45` | 14.13 | 14.18 | 14.13/13.20/15.53 | 100/100/100/100 |
| `q46` | 16.34 | 17.81 | 16.51/15.43/16.34 | 100/100/100/100 |
| `q47` | 17.32 | 17.44 | 17.61/17.10/17.32 | 100/100/100/100 |
| `q48` | 15.39 | 14.68 | 15.39/15.61/14.23 | 1/1/1/1 |
| `q49` | 25.44 | 26.46 | 25.34/26.63/25.44 | 100/100/100/100 |
| `q50` | 22.89 | 21.20 | 22.89/23.97/22.52 | 100/100/100/100 |
| `q51` | 19.02 | 19.77 | 18.40/19.44/19.02 | 100/100/100/100 |
| `q52` | 12.27 | 12.85 | 12.27/12.24/12.65 | 100/100/100/100 |
| `q53` | 14.88 | 14.82 | 15.65/14.88/12.92 | 100/100/100/100 |
| `q54` | 20.13 | 20.07 | 18.70/21.07/20.13 | 100/100/100/100 |
| `q55` | 12.79 | 12.15 | 13.54/12.79/11.95 | 100/100/100/100 |
| `q56` | 18.08 | 16.07 | 17.99/18.99/18.08 | 100/100/100/100 |
| `q57` | 16.15 | 17.63 | 16.15/15.81/17.43 | 100/100/100/100 |
| `q58` | 16.93 | 15.82 | 16.93/16.31/17.05 | 100/100/100/100 |
| `q59` | 16.72 | 16.25 | 16.72/15.71/16.82 | 100/100/100/100 |
| `q60` | 18.42 | 18.37 | 18.50/18.42/16.45 | 100/100/100/100 |
| `q61` | 17.40 | 17.58 | 17.66/17.40/17.10 | 1/1/1/1 |
| `q62` | 14.28 | 14.90 | 14.28/15.53/13.94 | 100/100/100/100 |
| `q63` | 14.11 | 14.84 | 13.69/14.54/14.11 | 100/100/100/100 |
| `q64` | 31.06 | 29.65 | 30.98/31.06/32.88 | 466/466/466/466 |
| `q65` | 16.71 | 15.69 | 16.71/16.43/17.58 | 100/100/100/100 |
| `q66` | 19.20 | 18.41 | 17.80/19.20/19.23 | 15/15/15/15 |
| `q67` | 31.02 | 31.30 | 31.02/30.93/32.14 | 100/100/100/100 |
| `q68` | 15.79 | 15.42 | 15.79/16.61/15.28 | 100/100/100/100 |
| `q69` | 18.28 | 17.64 | 17.73/18.28/18.66 | 100/100/100/100 |
| `q70` | 16.52 | 16.97 | 16.52/14.96/16.65 | 20/20/20/20 |
| `q71` | 18.22 | 16.71 | 18.22/17.45/19.34 | 59606/59606/59606/59606 |
| `q72` | 49.26 | 60.05 | 49.26/48.91/51.04 | 100/100/100/100 |
| `q73` | 14.47 | 14.84 | 14.47/15.17/14.37 | 58/58/58/58 |
| `q74` | 21.66 | 20.72 | 21.66/20.56/22.09 | 100/100/100/100 |
| `q75` | 26.72 | 28.03 | 28.74/26.39/26.72 | 100/100/100/100 |
| `q76` | 16.91 | 16.41 | 16.91/16.99/15.30 | 100/100/100/100 |
| `q77` | 22.90 | 22.57 | 22.33/22.90/24.42 | 100/100/100/100 |
| `q78` | 32.33 | 32.67 | 33.09/32.33/31.37 | 1/1/1/1 |
| `q79` | 14.02 | 14.41 | 15.61/14.02/13.81 | 100/100/100/100 |
| `q80` | 30.09 | 30.82 | 30.77/30.09/29.44 | 100/100/100/100 |
| `q81` | 15.91 | 16.46 | 17.00/15.85/15.91 | 100/100/100/100 |
| `q82` | 13.83 | 15.12 | 16.29/13.75/13.83 | 14/14/14/14 |
| `q83` | 17.07 | 17.32 | 17.79/17.07/16.70 | 100/100/100/100 |
| `q84` | 13.17 | 14.12 | 13.17/13.35/12.43 | 100/100/100/100 |
| `q85` | 17.02 | 17.26 | 17.10/16.29/17.02 | 50/50/50/50 |
| `q86` | 12.76 | 14.42 | 12.71/13.66/12.76 | 100/100/100/100 |
| `q87` | 19.53 | 18.68 | 18.16/20.74/19.53 | 1/1/1/1 |
| `q88` | 19.91 | 20.51 | 18.61/21.05/19.91 | 1/1/1/1 |
| `q89` | 13.98 | 14.89 | 13.03/13.98/14.46 | 100/100/100/100 |
| `q90` | 13.66 | 13.60 | 13.66/13.75/13.43 | 1/1/1/1 |
| `q91` | 15.47 | 15.46 | 15.47/14.29/17.26 | 30/30/30/30 |
| `q92` | 13.37 | 13.95 | 11.39/13.53/13.37 | 1/1/1/1 |
| `q93` | 22.26 | 22.61 | 22.26/23.64/21.94 | 100/100/100/100 |
| `q94` | 16.97 | 17.93 | 16.03/16.97/17.15 | 1/1/1/1 |
| `q95` | 26.26 | 27.41 | 26.26/24.49/29.54 | 1/1/1/1 |
| `q96` | 11.96 | 13.47 | 11.96/11.79/12.35 | 1/1/1/1 |
| `q97` | 16.82 | 15.61 | 16.70/16.82/17.04 | 1/1/1/1 |
| `q98` | 15.06 | 15.31 | 14.99/15.07/15.06 | 30579/30579/30579/30579 |
| `q99` | 15.68 | 14.81 | 15.68/15.39/15.70 | 100/100/100/100 |
