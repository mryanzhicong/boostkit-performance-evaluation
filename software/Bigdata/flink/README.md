# Flink 1.16.3 性能测试

本用例在 x86_64 和 aarch64 的单台 Runner 上分别部署 Apache Flink 1.16.3
standalone session，使用原版 Nexmark V1 OA 查询做开箱对比。两架构使用相同的 Flink
发行包、Nexmark 源码提交、集群规模和负载参数，不安装 native/Omni 插件。

测试方法取自随用例提供的《Nexmark 在原生（Vanilla）Flink 上的编译、部署与运行手册》。默认
正式负载选用 **10M 事件 × 23 条查询**：附件的 50M 全量方案中 q7 在 54 分钟后仍未完成，
而 10M 方案覆盖全部 23 条。warmup 仍使用附件的 500K 事件，不计入性能报告。

## 软件与测试工具

| 项目 | 来源与版本 | 安装位置 |
|---|---|---|
| Flink | [Apache 历史归档](https://archive.apache.org/dist/flink/flink-1.16.3/)的 `flink-1.16.3-bin-scala_2.12.tgz` | `${PERF_WORK_DIR}/flink-1.16.3` |
| Nexmark | [上游仓库](https://github.com/nexmark/nexmark)，固定提交 `6b3646c3baec701f1fa74baf938d235f742e5d3c` | `${PERF_WORK_DIR}/nexmark-source`，部署副本在 `${PERF_WORK_DIR}/nexmark` |
| JDK | 毕昇 JDK `8u472-b11`，两架构使用对应的官方预编译包 | `${PERF_WORK_DIR}/bisheng-jdk/`；实际 `JAVA_HOME` 记录在 `${PERF_WORK_DIR}/java-home.txt` |
| Maven | openEuler `maven` | 系统 RPM；依赖下载到 `${PERF_WORK_DIR}/maven-repository` |

构建阶段通过 `dnf` 确保 Maven、curl、git、tar、gzip、unzip 已安装。毕昇 JDK
优先读取 `/home/runner/software/bishengjdk/bisheng-jdk-8u472-b11-linux-x64.tar.gz`
或 `bisheng-jdk-8u472-b11-linux-aarch64.tar.gz`，缺失时从
[毕昇 JDK 发布目录](https://repo.huaweicloud.com/kunpeng/archive/compiler/bisheng_jdk/)
下载对应架构的归档。脚本使用发布的 SHA-256 固定值校验后，仅解压到本次私有目录，
不切换系统 Java；`BISHENG_JDK_OFFLINE_DIR` 可更改离线包目录。
Flink 二进制包同样可离线提供：优先读取
`/home/runner/software/flink/flink-1.16.3-bin-scala_2.12.tgz`；不存在时下载到本次
任务目录。无论从哪里取包，均按 Apache 发布的 SHA-512 校验。`FLINK_ARCHIVE_DIR`
可更改离线包目录。Nexmark 使用固定提交从上游 Git 仓库获取，构建过程中 Maven
从仓库下载依赖；若工作流设置了 `PERF_PROXY`，脚本只在本次任务目录生成 Maven
代理配置，不修改用户或系统的 Maven 配置。

## 构建与部署

Framework 的 `build` 阶段只调用 `scripts/builders/dispatch.sh` 中的
`build_flink`。当 `PERF_VARIANT=base` 时，分发到 `scripts/builders/base.sh` 的
`build_flink_base`；选择 `optimized` 时调用 `scripts/builders/optimized.sh` 的
`build_flink_optimized`，在同一个 Flink/Nexmark 基础上使能鲲鹏 OmniStream
（见[调优版](#调优版optimized使能-omnistream-140)），调优构建失败不会退回基础版。
构建成功后写入 `build_variant.json`，供报告核对。基础版执行：

```bash
sha512sum flink-1.16.3-bin-scala_2.12.tgz
tar -xzf flink-1.16.3-bin-scala_2.12.tgz -C "${PERF_WORK_DIR}"

git init "${PERF_WORK_DIR}/nexmark-source"
git -C "${PERF_WORK_DIR}/nexmark-source" fetch --depth 1 origin \
  6b3646c3baec701f1fa74baf938d235f742e5d3c
git -C "${PERF_WORK_DIR}/nexmark-source" checkout --detach FETCH_HEAD

cd "${PERF_WORK_DIR}/nexmark-source"
mvn -B -Dflink.version=1.16.3 -Dmaven.test.skip=true \
  -pl nexmark-flink clean package
```

实际命令还指定私有 Maven 设置与依赖缓存路径。编出的
`nexmark-flink-0.3-SNAPSHOT.jar` 同时复制到 `${PERF_WORK_DIR}/nexmark/lib/`
和 `${PERF_WORK_DIR}/flink-1.16.3/lib/`；前者供 V1 runner 使用，后者供 Flink
SQL Client 和 TaskManager 加载 `nexmark` connector。Nexmark 的 `bin/`、`conf/`、
`queries/`、`queries-cep/` 直接来自固定提交的资源目录，不修改其 Java 源码。
脚本通过安装目录的 `bin/flink --version` 读取并核对实际版本，写入
`PERF_ACTUAL_VERSION_FILE`，不以请求版本代替产物版本。

## 调优版（optimized）：使能 OmniStream 1.4.0

调优版只改**构建与使能**，测试命令、数据、预热/正式轮次、场景集合、指标定义
和解析规则与基础版完全相同：同一个 Apache Flink 1.16.3、同一个 Nexmark 固定
提交、同样的 500K warmup + 10M × 23 条 OA 查询。差别只有执行引擎——optimized
把 OmniStream 的 native 执行库装进本次任务的私有 Flink，让 SQL 算子由 C++ 侧
执行。**只支持 aarch64**：OmniStream 1.4.0 只发布 aarch64 产物，其他架构返回
非零，不退化成基础版。

### 调优来源与校验

| 项目 | 来源 | SHA-256 |
|---|---|---|
| 运行时包 | `BoostKit-omniruntime-omnistream-1.4.0.zip`，Release `tag_BoostKit_26.2.RC1.B024`（[gitcode releases](https://gitcode.com/openeuler/OmniStream/releases)） | `09e695f047ba6174ff7e0dec06d7b5106eb23c4e0d9edbfea5afad98f34dea55` |
| 依赖库 | `Dependency_library_OmniStream.zip`（同 Release） | `960a7c6fb392a9d24b80cb095c7b15eb4a9a3cf1011ee53eece4c5be5fd58092` |
| Flink 运行期 jar | `json-20240303.jar`、`gson-2.11.0.jar`（Maven Central；补丁版 `TaskManagerRunner` 依赖 `org.json`/`gson`，缺了 TM 会在 native 初始化后抛 `NoClassDefFoundError` 退出） | `json` `3cf6cd6892e32e2b4c1c39e0f52f5248a2f5b37646fdfbb79a66b46b618414ed`、`gson` `57928d6e5a6edeb2abd3770a8f95ba44dce45f3b23b7a9dc2b309c581552a78b`（sha1 与上游发布一致） |

包里取 `openEuler24.03_JDK8/OmniStream_Default`：`libtnel.so`（JNI native 库）、
`flink-tnel-0.1-SNAPSHOT.jar`（adaptor，内置 `omni-flink-table-planner.jar`）、
`libboostkit-omniop-{codegen,operator,vector}-2.2.0-aarch64.so`、`libboundscheck.so`。
依赖库取 `openEuler24.03_JDK8/Dependency_library_Default`：`libLLVM-15.so`、
`libjemalloc.so.2`、`librocksdb.so.8`、`libsnappy.so.1`、`libxxhash.so.0`、
`libre2.so.11`、`librdkafka{++,}.so.1`。`version.txt` 必须同时是
`Product Version: 26.2.RC1` 和 `Component Version: 1.4.0`。

取包顺序是 `/home/runner/software/flink/`（`OMNI_OFFLINE_DIR`）→ 本次任务目录 →
上面的 Release 地址；前两条路径与下载结果都按同一个 SHA-256 校验，校验失败直接
返回 30。需要在 Runner 上离线预置时，把两个 zip 原名放进 `/home/runner/software/flink/`。

### 容器/宿主内的构建命令

调优构建在本次私有工作目录内完成，与基础版共用 JDK 和 Flink 解压步骤，然后：

```bash
# 1) 取包并校验（离线优先，缺失才下载）
sha256sum -c - <<<"09e695f047ba6174ff7e0dec06d7b5106eb23c4e0d9edbfea5afad98f34dea55  ${PERF_WORK_DIR}/BoostKit-omniruntime-omnistream-1.4.0.zip"
sha256sum -c - <<<"960a7c6fb392a9d24b80cb095c7b15eb4a9a3cf1011ee53eece4c5be5fd58092  ${PERF_WORK_DIR}/Dependency_library_OmniStream.zip"

# 2) 只解压 24.03/JDK8 变体到任务私有目录
unzip -q -o "${PERF_WORK_DIR}/BoostKit-omniruntime-omnistream-1.4.0.zip" \
  'openEuler24.03_JDK8/OmniStream_Default/*' -d "${PERF_WORK_DIR}/omnistream-stage"
mv "${PERF_WORK_DIR}/omnistream-stage/openEuler24.03_JDK8/OmniStream_Default" "${OMNI_DIR}"
unzip -q -o "${PERF_WORK_DIR}/Dependency_library_OmniStream.zip" \
  'openEuler24.03_JDK8/Dependency_library_Default/*' -d "${PERF_WORK_DIR}/omnistream-deps-stage"
mv "${PERF_WORK_DIR}/omnistream-deps-stage/openEuler24.03_JDK8/Dependency_library_Default" "${OMNI_DEPS_DIR}"

# 3) adaptor jar 进 Flink lib（client 与 TM 都可见；flink-dist 在 classpath 末尾，
#    补丁类因此生效）
cp -f "${OMNI_DIR}/flink-tnel-0.1-SNAPSHOT.jar" "${FLINK_HOME}/lib/"

# 4) 补丁版 TaskManagerRunner 需要的 json/gson（离线目录优先，其次 Maven Central、
#    华为镜像；都按 SHA-256 校验）
cp -f "${PERF_WORK_DIR}/json-20240303.jar" "${FLINK_HOME}/lib/"
cp -f "${PERF_WORK_DIR}/gson-2.11.0.jar" "${FLINK_HOME}/lib/"
```

`${OMNI_DIR}` 默认是 `${PERF_WORK_DIR}/omnistream`，`${OMNI_DEPS_DIR}` 是
`${PERF_WORK_DIR}/omnistream-deps`。

### 使能配置

`flink-conf.yaml` 在基础版配置之上追加两行，并把 mini-batch 与算子链都关掉：

```yaml
env.java.opts: -Djava.library.path=${OMNI_DIR}:${OMNI_DEPS_DIR}
omni.taskmanager.binaryfiles: ${OMNI_DIR}/libtnel.so
table.exec.mini-batch.enabled: false
pipeline.operator-chaining: false
```

注意键名是 `pipeline.operator-chaining`（Flink 1.16 `PipelineOptions`）；写成
`pipeline.operator-chaining.enabled` 是未知键，会被静默忽略。

optimized 侧还把 checkpoint 关掉：直接删除 `execution.checkpointing.*` 三行
（**不能**写 `interval: 0`，Flink 的 `CheckpointConfig` 要求间隔 ≥ 10 ms，0 会让
sql-client 启动即抛 `IllegalArgumentException`）。基础版保留
附件实测的 180 秒间隔，但开着 checkpoint 时 OmniStream 会对“没有受支持的状态算子
（`StreamGroupedReduceOperator` / `KeyedCoProcessOperator`）”的作业打
`will roll back to Original` 并整体回退，`q0`/`q1`/`q2` 这类无状态查询因此永远无法
native。调优版要求 **23 条 Nexmark 全部 native**：`test` 阶段若某条查询没有 native
证据就失败（`native_status.json` 的 `queries_without_native_tasks` 会列出它）。

关 chaining 是使能 native 的前提，不是性能开关：Nexmark 的 `datagen` source 与
`nexmark_qN` sink 都是自定义 Java 算子，不在 OmniStream 支持表里；chaining 打开时
它们与 `Calc`、`WatermarkAssigner` 被串成同一条 task（实测
`Source: datagen[1] -> Calc[2] -> WatermarkAssigner[3] -> Calc[4] -> Sink: nexmark_q1[5]`
8/8 子任务 `useOmniFlag is false`），整条 task 回退。

只写 `flink-conf.yaml` 不够：sql-client 会把该键读进 `GlobalConfiguration`，但作业
仍按链式部署（run `46833233274` 实测只部署了一条 5 算子 task）。因此调优构建还把
下面这条 SET 作为第一条语句写入**部署副本**的 `queries/ddl_gen.sql`（Nexmark 把 SQL
逐行喂给 `flink sql-client.sh embedded`，这是 sql-client 官方的会话配置开关）：

```sql
SET 'pipeline.operator-chaining' = 'false';
```

上游源码与基础版的 SQL 不改。关掉之后每个算子独立成 task，source/sink 各自回退，
中间的 `Calc`/`WatermarkAssigner`/聚合类算子仍可 native。代价是 task 数与网络交互
比基础版多，因此 optimized 结果不与 base 做同架构对照。

`start`、`test` 两个阶段在启动进程前导出同一份环境变量（TM 由 C++ 侧 `getenv`
读取，客户端由 `OmniGraphOverride` 读取，两者必须一致）：

```bash
export OMNI_HOME="${OMNI_DEPS_DIR}"
export FLINK_PERFORMANCE=false
export LD_LIBRARY_PATH="${OMNI_DIR}:${OMNI_DEPS_DIR}:${JAVA_HOME}/jre/lib/aarch64:${LD_LIBRARY_PATH}"
```

`FLINK_PERFORMANCE=false` 是关键：未设置时走官方精简白名单（默认只有 `Calc`、
`LookupJoin` 等少数算子参与判定），大量算子会“假回退”。本用例**不设置**
`WRITE_TO_FILE`：native 文件 sink 会把结果写到 `/tmp/flink_output.txt`，而 Nexmark
的结果由它自己的 metric sink 上报，设置该变量只会改变结果落点、不影响判定。

### 生效检查（失败即非零，不产出 optimized 结果）

| 阶段 | 检查 | 判据 |
|---|---|---|
| build | 包身份 | `readelf -h libtnel.so` 是 `AArch64`；`version.txt` = 26.2.RC1 / 1.4.0；adaptor jar 含 `TNELLibrary` 与打补丁的 `TaskManagerRunner` |
| build | 依赖完整性 | 带私有 `LD_LIBRARY_PATH` 的 `ldd libtnel.so` 无 `not found`，输出存 `${RESULTS_DIR}/omnistream-ldd.txt` |
| build | 运行期 jar 就位 | `$FLINK_HOME/lib/` 下有 `json-20240303.jar`、`gson-2.11.0.jar`，SHA-256 与上表一致 |
| start | TM 加载 native 库 | TaskManager 日志出现 `Loading Task Native Execution Library`（60 秒内有界等待） |
| test | 作业真的走 native | TM 日志出现 `welcome to native` 或 `Task name is ... and useOmniFlag is true` |
| test | 23 条全部 native | warmup 阶段逐条判定，任一查询没有 native 证据即失败，不跑 10M 正式负载 |
| test | 客户端不挂死 | warmup 180 秒 / bench 600 秒内既看不到作业也没有结果时，先杀客户端再按规则判失败 |

集群没有登记到预期槽位时，`start` 会把 `$FLINK_HOME/log/` 下每个日志的最后 30 行
直接打进流水线日志（每行前缀 `[flink-log]`），不需要等 artifact 就能看到
`UnsatisfiedLinkError`、`NoClassDefFoundError` 这类决定性证据。

最后两条由 `scripts/results/verify_native.py` 汇总成
`${RESULTS_DIR}/native_status.json`（`status` 为 `native` / `partial` / `fallback`，
并给出每条查询的 `useOmniFlag` 计数、native/回退 task 名和
`queries_with_native_tasks`、`queries_without_native_tasks`）。逐查询增量来自
`${RESULTS_DIR}/native_evidence.json`。基础版不生成这两个文件，也不做这项判定。

warmup 而不是前几条就要判定，是因为 OmniStream 自己的回退策略：开着 checkpoint
时，补丁版 `StreamingJobGraphGenerator` 会对“没有受支持的状态算子
（`StreamGroupedReduceOperator` / `KeyedCoProcessOperator`）”的作业打
`will roll back to Original` 并整体回退，而 `q0`/`q1`/`q2` 正是无状态投影/过滤
查询。所以每条查询是否 native 不同，报告要按 `native_status.json` 的 per-query
证据解读，不能假定 23 条全 native。

`build_variant.json` 的 `provenance` 记录 Release tag、两个包的 SHA-256、实际
`libtnel.so` 与 adaptor jar 的 SHA-256、依赖库清单、使能配置和探针列表。

### 已知限制

- 只有 aarch64：x86_64 上没有 OmniStream 产物，非 aarch64 直接返回 30，因此
  不会产生“x86_64 optimized”结果，也没有同架构 base→optimized 前后对照。
- native 覆盖以 task 为单位：一条 task 里只要有一个算子 NOT SUITABLE，整条回退。
  Nexmark 的 source/sink 是 Java connector，可能整条 task 回退，所以报告要结合
  `native_status.json` 的 per-query 证据解读，不能假定 23 条全部 native。
- OmniStream 的运行期判定只发生在 TaskManager 侧；用 `--mode original` 之类的
  客户端参数不能把已使能的集群退回 stock。
- UDF 翻译链路（UNT / AI4C / KSL）本用例不安装：只跑 Nexmark 内置 SQL 算子。

## 集群与测试

`start` 阶段在本次任务目录写入私有 `flink-conf.yaml`，启动 **1 个
JobManager + 2 个 TaskManager**，每个 TaskManager 8 槽，默认并行度 8。
端口由运行 ID 派生，不占用固定的 8081/9098。RocksDB、checkpoint 和 Flink
临时数据均放在 `${PERF_WORK_DIR}/data/`，不写 `/tmp`。配置保留附件实测的
RocksDB 后端、mini-batch `2s/50000`、checkpoint 间隔 **180 秒**，与附件的
10M 历史测试配置一致；不加载 native/Omni 插件。调优版只用 `optimized.sh`
追加使能目录与 native 加载配置、把 mini-batch 置为 `false`，其余集群参数与
基础版相同。

脚本启动 Nexmark 自带的 `CpuMetricSender`，并调用其原始
`SideInputGenerator --num 10000` 生成 q13 的输入。`CpuMetricSender` 原本用
`jps` 找 `TaskManagerRunner` 进程再按 PID 读 `/proc/<pid>` 的 CPU 计数；在本
Runner 上 `jps` 返回空列表（TM 进程实际存活，`stop` 仍能按 pid 停掉），sender
会直接报 `There is no Flink TaskManager is running.`。`start` 因此把
`${PERF_WORK_DIR}/tools/jps` 放在 `PATH` 最前面：这个 shim 只列出本任务私有 pid
文件登记、且 `/proc/<pid>/cmdline` 确实是 `TaskManagerRunner` 的进程，采集对象
仍是本任务的两个 TM，不会扫到全机 JVM。sender 启动后还要在 20 秒内出现
`Start to monitor process`，否则 `start` 失败并打印 shim 输出与 sender 日志。
随后 `test` 阶段按附件的
两阶段次序运行原始命令：

```bash
cd "${PERF_WORK_DIR}/nexmark"
bash bin/run_query.sh q0
bash bin/run_query.sh q1
# 依次至 q23，跳过 Nexmark 官方 OA 列表中没有的 q6
```

两阶段的 `nexmark.yaml` 参数为：

| 阶段 | `events.num` | `tps` | 结果用途 |
|---|---:|---:|---|
| warmup | 500,000 | 5,000 | 预热与作业完成检查，不作为指标 |
| bench | 10,000,000 | 1,000,000 | 23 条查询的正式指标 |

每条查询独占集群；下一条提交前，脚本等待无运行中作业且 16 个槽全部可用。
对附件指出的 V1 runner 卡在“等待 RUNNING”问题，测试编排会在作业已经
`FINISHED` 后结束仍未退出的 runner；正式阶段仍必须取得该查询的 Nexmark
结果行，否则该架构测试失败。查询和作业槽位恢复不再设固定耗时上限；
单架构任务的工作流超时设置为 7030 分钟（测试配置 7000 分钟，另加框架预留的
30 分钟），仍受 GitHub Actions 自托管 Runner 最长 5 天的硬限制。
原始查询输出由 `scripts/run_nexmark.py` 保存；随后
`scripts/results/parse_benchmark.py` 逐条校验 23 条正式结果行并生成指标 JSON。

## 指标与结果目录

报告按 `q0` 至 `q23`（不含 q6）分组，**完整列出** Nexmark 官方结果表的
`Events Num`、`Cores`、`Time(s)`、`Cores * Time(s)`、`Throughput`、
`Throughput/Cores`，共 **23 × 6 = 138 个数值字段**。其中 `Events Num`
必须为 10,000,000，仅展示；`Cores` 仅展示；`Time(s)`（s）与
`Cores * Time(s)`（core*s）越小越好；`Throughput`（events/s）与
`Throughput/Cores`（events/s/core）越大越好。

所有字段均直接解析官方结果行，`Cores * Time(s)` 不用四舍五入后的其他列重算。
附件指出 CPU 采样可能有噪声，因此 `Cores` 及其派生值虽然完整展示，
仍需结合原始日志审慎解读。必须产生 23 条有效的正式查询结果，
不能用缺失项或失败项的估计值填表。

| 文件 | 内容 |
|---|---|
| `${RESULTS_DIR}/warmup-qN.log` | 原始 warmup 输出 |
| `${RESULTS_DIR}/bench-qN.log` | 每条正式查询的原始输出 |
| `${RESULTS_DIR}/benchmark_flink_raw.log` | 顺序合并的两阶段原始日志 |
| `${RESULTS_DIR}/benchmark_flink.json` | 138 个结果字段、原始行及跨架构对齐用的固定负载参数 |
| `${RESULTS_DIR}/flink-logs/`、`${RESULTS_DIR}/nexmark-logs/` | 停止阶段复制的进程日志 |

`stop` 阶段只停止本任务私有 PID 目录管理的 Flink 进程和本任务的
`CpuMetricSender`，不按全机类名执行 `pkill`，也不操作别人的 Flink 集群。
Framework 分配的 `${PERF_WORK_DIR}` 由 Framework 清理；结果由 Framework
保存在 `${RESULTS_DIR}` 并生成单架构和跨架构报告。

## 独立运行

在 Runner 上可直接调用同一套构建、启动、测试和停止函数：

```bash
bash software/Bigdata/flink/flink_test.sh \
  --version 1.16.3 --variant base \
  --results-dir /home/runner/flink-results/1.16.3
```

独立入口还接受 `--keep-workdir`，用于保留本次私有构建目录排查问题。
不指定结果目录时，基础版结果放在
`software/Bigdata/flink/results/1.16.3/<run-id>/`，调优版放在
`software/Bigdata/flink/results/1.16.3/optimized/<run-id>/`。入口在成功或失败时
都执行 `stop`，生成 `results.json`、`status.json` 和 `report.md`，并只清理
由本次入口创建的工作目录。调优版用同一入口加 `--variant optimized` 运行：

```bash
bash software/Bigdata/flink/flink_test.sh \
  --version 1.16.3 --variant optimized \
  --results-dir /home/runner/flink-results/1.16.3/optimized
```

需要 `--variant optimized` 的 Runner 是 aarch64；其他架构返回 20/30 且不产生
`build_variant.json`。
