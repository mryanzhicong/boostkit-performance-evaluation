# Flink 1.16.3 调优版（optimized，使能鲲鹏 OmniStream 1.4.0）

本文件只描述 `optimized` 变体。它和基础版（`base`）共用同一个 Apache Flink
1.16.3、同一个 Nexmark 固定提交 `6b3646c3baec701f1fa74baf938d235f742e5d3c`、
同一套测试命令、数据、500K warmup + 10M × 23 条 OA 查询、预热/正式轮次、指标定义
和解析规则；**唯一差异是构建与激活**——optimized 把 OmniStream 1.4.0 的 native
执行库装进本次任务的私有 Flink，让 SQL 算子由 C++ 侧执行。基础版的 Runner 依赖、
构建、数据、测试与指标见主 [README.md](README.md)；本文件不再重复，只描述差异部分。

OmniStream 1.4.0 只发布 aarch64 产物，因此调优版**只支持 aarch64**：`EXPECTED_ARCH`
或 Runner 不是 aarch64 时构建直接失败，不会退化成基础版。

## 调优输入与来源

本用例不含仓库内补丁文件（没有 `patches/` 目录）。调优输入是厂商发布包本身：
包内的 `flink-tnel-0.1-SNAPSHOT.jar` 是内置了补丁版
`org.apache.flink.runtime.taskexecutor.TaskManagerRunner` 的 adaptor，这也是要额外
补 `json`/`gson` 两个 jar 的原因。

| 项目 | 来源 | SHA-256 |
|---|---|---|
| 运行时包 | `BoostKit-omniruntime-omnistream-1.4.0.zip`，Release `tag_BoostKit_26.2.RC1.B024`（[gitcode releases](https://gitcode.com/openeuler/OmniStream/releases)） | `09e695f047ba6174ff7e0dec06d7b5106eb23c4e0d9edbfea5afad98f34dea55` |
| 依赖库 | `Dependency_library_OmniStream.zip`（同一 Release） | `960a7c6fb392a9d24b80cb095c7b15eb4a9a3cf1011ee53eece4c5be5fd58092` |
| Flink 运行期 jar | `json-20240303.jar`、`gson-2.11.0.jar`（Maven Central / 华为镜像；补丁版 `TaskManagerRunner` 依赖 `org.json`、`gson`，缺了 TM 会在 native 初始化后抛 `NoClassDefFoundError` 退出，集群只剩 0 槽位） | `json` `3cf6cd6892e32e2b4c1c39e0f52f5248a2f5b37646fdfbb79a66b46b618414ed`、`gson` `57928d6e5a6edeb2abd3770a8f95ba44dce45f3b23b7a9dc2b309c581552a78b`（与上游发布的 sha1 逐位一致） |

> **最新 release 核对（2026-12-05）**：releases 上最新的是 `26.2.RC1 / 1.4.0`
> （`tag_BoostKit_26.2.RC1.B024`，2026-09-29）。`master` 文档里出现的 1.5.0
> （`boostkit-omniadaptor-flink-1.5.0.jar` / `libboostkit-omnistream.so.1.5.0`）**还没有
> 发布资产**。构建阶段按包内实际内容识别 `.so` 与 adaptor 名（两套命名都支持），
> 所以 1.5.0 发布后只需把 `scripts/common.sh` 的 `OMNI_VERSION`/`OMNI_RELEASE_TAG`/
> 两个 SHA-256 常量换掉即可，脚本无需改结构。

包里只取 `openEuler24.03_JDK8/OmniStream_Default`：`libtnel.so`（JNI native 库）、
`flink-tnel-0.1-SNAPSHOT.jar`（adaptor，内置 `omni-flink-table-planner.jar`）、
`libboostkit-omniop-{codegen,operator,vector}-2.2.0-aarch64.so`、`libboundscheck.so`。
依赖库只取 `openEuler24.03_JDK8/Dependency_library_Default`：`libLLVM-15.so`、
`libjemalloc.so.2`、`librocksdb.so.8`、`libsnappy.so.1`、`libxxhash.so.0`、
`libre2.so.11`、`librdkafka{++,}.so.1`。

取包顺序固定为 `/home/runner/software/flink/`（`OMNI_OFFLINE_DIR`）→ 本次任务目录
（`${PERF_WORK_DIR}`）→ 上面的 Release 地址（`OMNI_BASE_URL`）；两条本地路径和下载
结果都按同一个 SHA-256 校验，校验失败返回 30。要在 Runner 上离线预置，把两个 zip
按原名放进 `/home/runner/software/flink/` 即可。

来源核实方式（全部由 `build_flink_optimized` 执行，失败即非零）：

- 归档本身：`sha256sum -c` 比对常量（`common.sh` 的 `OMNI_PACKAGE_SHA256` /
  `OMNI_DEPS_SHA256`）；
- 包身份：`version.txt` 必须同时是 `Product Version: 26.2.RC1` 与
  `Component Version: 1.4.0`；`readelf -h libtnel.so` 的 `Machine` 必须是 `AArch64`；
- adaptor 内容：jar listing 必须含 `com/huawei/omniruntime/flink/TNELLibrary.class`
  与 `org/apache/flink/runtime/taskexecutor/TaskManagerRunner`。

以上常量与最终产物的实际 SHA-256、Release tag、依赖库清单一起写进
`${RESULTS_DIR}/build_variant.json` 的 `provenance` 字段，供报告核对。

## 构建（Runner 内实际命令，本用例无容器任务镜像）

本用例没有容器任务镜像：`case.yaml` 是 `execution.type: shell-functions`，构建在
aarch64 Runner 上、本次任务私有目录内直接执行，依赖用 `dnf`/`rpm` 补齐（`maven`、
`curl`、`git`、`tar`、`gzip`、`unzip`；`readelf` 缺失时补装 `binutils`）。所以
`docker exec` 形态不适用，实际命令就是下面这些。

`build_flink_optimized` 的顺序是：`initialize_runtime` → 架构闸门 →
`install_build_dependencies` → 校验工具 → `prepare_bisheng_jdk` →
`prepare_flink_release` → `prepare_nexmark` → 取两个 zip → 解压 →
装 adaptor jar → 装 json/gson → 包身份校验 → `ldd` 自检 → 打开 planner 证据日志 →
改 `flink-conf.yaml` → 写 `build_variant.json`。它复用 `base.sh` 的 JDK/Flink/Nexmark
准备函数（同一个毕昇 JDK 8u472-b11、同一个 Flink tar、同一次 `mvn` 构建），
**不调用** `build_flink_base`。

```bash
# 0) 架构闸门：非 aarch64 直接 30，不退化
#    EXPECTED_ARCH != aarch64 或 uname -m 不是 aarch64 → 返回 30

# 1) 取包并校验（离线目录优先，缺失才下载；两条本地路径同样按 SHA-256 校验）
sha256sum -c - <<<"09e695f047ba6174ff7e0dec06d7b5106eb23c4e0d9edbfea5afad98f34dea55  ${PERF_WORK_DIR}/BoostKit-omniruntime-omnistream-1.4.0.zip"
sha256sum -c - <<<"960a7c6fb392a9d24b80cb095c7b15eb4a9a3cf1011ee53eece4c5be5fd58092  ${PERF_WORK_DIR}/Dependency_library_OmniStream.zip"

# 2) 只解压 openEuler24.03_JDK8 变体到任务私有目录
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

`${OMNI_DIR}` 是 `${PERF_WORK_DIR}/omnistream`，`${OMNI_DEPS_DIR}` 是
`${PERF_WORK_DIR}/omnistream-deps`。解压后还会 `chmod -R u+rwX,go+rX` 并清掉 stage
目录（脚本实现，上面省略）。

随后改 `flink-conf.yaml`：在基础版配置之上置 `table.exec.mini-batch.enabled` 为
`false`、删掉三行 checkpoint 键、追加两行 native 加载配置，并做写后回读校验：

```bash
sed -i -e 's/^table\.exec\.mini-batch\.enabled:.*/table.exec.mini-batch.enabled: false/' \
       -e '/^execution\.checkpointing\.interval:/d' \
       -e '/^execution\.checkpointing\.mode:/d' \
       -e '/^execution\.checkpointing\.checkpoints-after-tasks-finish\.enabled:/d' \
       "${FLINK_HOME}/conf/flink-conf.yaml"

cat >> "${FLINK_HOME}/conf/flink-conf.yaml" <<EOF
env.java.opts: -Djava.library.path=${OMNI_DIR}:${OMNI_DEPS_DIR}
omni.taskmanager.binaryfiles: ${OMNI_DIR}/libtnel.so
EOF

# 回读校验：checkpoint 键必须已被删除，binaryfiles 必须逐字匹配，否则返回 30
grep -q '^execution.checkpointing.interval:' "${FLINK_HOME}/conf/flink-conf.yaml" && return 30
grep -q "^omni.taskmanager.binaryfiles: ${OMNI_DIR}/libtnel.so$" "${FLINK_HOME}/conf/flink-conf.yaml" || return 30
```

几个已核对的细节：

- mini-batch 必须关：发行包默认值会让计划插入 `MiniBatchAssigner`，使 `Calc` 链
  必回退。
- checkpoint 是**删键**关掉的，不能写 `interval: 0`——Flink 的 `CheckpointConfig`
  要求间隔 ≥ 10 ms，0 会让 sql-client 启动即抛 `IllegalArgumentException`。
- 算子链**不动**：现行实现（以及 `tests/test_optimized_variant.py`）都断言
  `optimized.sh` 里没有 `pipeline.operator-chaining`，调优版沿用 Flink 默认链；
  基础版 `flink-conf.yaml` 里那行 `pipeline.operator-chaining.enabled: true` 是
  Flink 1.16 的未知键（会被静默忽略），调优版不继承也不依赖它。
- 只改 `flink-conf.yaml` 与 log4j，不碰查询 SQL、结果表定义和 Nexmark 的
  `bin/`、`conf/`、`queries/`。

构建阶段还会给 `conf/log4j*.properties` 追加
`logger.omnistream_graph.name = com.huawei.omniruntime.flink.streaming.api.graph` /
`level = DEBUG`，让每个算子的 native suitability 判定留在 TM 日志里，作为后面
逐查询取证的来源。

**失败语义**：架构不符、任一 SHA-256 不符、下载失败、解压失败、包身份不符、
`ldd` 有 `not found`、`flink-conf.yaml` 写后校验不通过，全部返回 **30**；
Nexmark 侧失败返回 **40**；`EXPECTED_ARCH` 与 `uname -m` 不一致返回 **20**；
非法 variant 返回 **10**。`dispatch.sh` 对非零结果直接 `|| return $?`，因此失败时
**不写兜底的 `build_variant.json`**，也不会回退成基础版。

## 生效检查

编译/解压成功不算生效，必须同时满足下表所有可判定证据；任一失败即非零，不产出
optimized 结果。

| 阶段 | 检查 | 判据 |
|---|---|---|
| build | 包身份 | `readelf -h libtnel.so` 是 `AArch64`；`version.txt` = 26.2.RC1 / 1.4.0；adaptor jar 含 `TNELLibrary` 与打补丁的 `TaskManagerRunner` |
| build | 依赖完整性 | 带私有 `LD_LIBRARY_PATH` 的 `ldd libtnel.so` 无 `not found`，输出存 `${RESULTS_DIR}/omnistream-ldd.txt` |
| build | 运行期 jar 就位 | `$FLINK_HOME/lib/` 下有 `json-20240303.jar`、`gson-2.11.0.jar`，SHA-256 与上表一致 |
| start | TM 加载 native 库 | TaskManager 日志出现 `Loading Task Native Execution Library`（30 次 × 2 秒的有界等待，超时返回 40） |
| test | 作业真的走 native | TM 日志出现 `welcome to native` 或 `Task name is ... and useOmniFlag is true` |
| test | 23 条全部 native | warmup 阶段逐条判定，任一查询没有 native 证据即失败，10M 正式负载不启动 |
| test | 客户端不挂死 | warmup 180 秒 / bench 600 秒内既看不到作业也没有结果时，先杀客户端再按规则判失败 |

集群没有登记到预期槽位时，`start` 会把 `$FLINK_HOME/log/` 下每个日志的最后 30 行
直接打进流水线日志（每行前缀 `[flink-log]`），不需要等 artifact 就能看到
`UnsatisfiedLinkError`、`NoClassDefFoundError` 这类决定性证据。

证据汇总由 `scripts/results/verify_native.py` 完成，产物是
`${RESULTS_DIR}/native_status.json`：`status` 取 `native` / `partial` / `fallback`，
并给出 `useOmniFlag` 的 true/false 计数、native/回退 task 名，以及
`queries_with_native_tasks`、`queries_without_native_tasks`。逐查询增量来自
`${RESULTS_DIR}/native_evidence.json`（按查询消费 TM 日志的增量，不重复计数整个
历史）。`test` 阶段以 `--require-native --require-all-queries-native` 调用它：
脚本返回 1 时 `run_flink_benchmark` 返回 50，明确拒绝把基础版性能标成 optimized。
基础版不生成这两个文件，也不做这项判定。

为什么要求 23 条全部 native 而不是抽查前几条：OmniStream 的回退策略是整条作业级
的，开着 checkpoint 时补丁版 `StreamingJobGraphGenerator` 会对“没有受支持的状态
算子（`StreamGroupedReduceOperator` / `KeyedCoProcessOperator`）”的作业打
`will roll back to Original` 并整体回退，而 `q0`/`q1`/`q2` 正是无状态投影/过滤
查询。所以调优版先关 checkpoint，再在 warmup 跑完 23 条时统一判定：任何一条没有
native 证据就立刻失败，不必等 10M 正式轮次跑完才发现“整体回退”。即便如此，报告
仍要按 `native_status.json` 的 per-query 证据解读，不能仅凭“构建成功 + 集群起来了”
假定 native 生效。

## 运行

调优构建由 `PERF_VARIANT=optimized` 触发（Framework/流水线以该环境变量派发，
`common.sh` 未设置时默认 `base`；独立入口则是 `--variant optimized`），
`dispatch.sh` 据此走到 `build_flink_optimized`。`start` / `test` / `stop` 仍用
同一套函数。`start`、`test` 两个阶段在启动进程前导出同一份环境变量（TM 由 C++ 侧
`getenv` 读取，客户端由 `OmniGraphOverride` 读取，两者必须一致）：

```bash
export OMNI_HOME="${OMNI_DEPS_DIR}"
export FLINK_PERFORMANCE=false
export LD_LIBRARY_PATH="${OMNI_DIR}:${OMNI_DEPS_DIR}:${JAVA_HOME}/jre/lib/aarch64:${LD_LIBRARY_PATH}"
```

`FLINK_PERFORMANCE=false` 是关键：未设置时走官方精简白名单（默认只有 `Calc`、
`LookupJoin` 等少数算子参与判定），大量算子会“假回退”。本用例**不设置**
`WRITE_TO_FILE`：native 文件 sink 会把结果写到 `/tmp/flink_output.txt`，而 Nexmark
的结果由它自己的 metric sink 上报，设置该变量只会改变结果落点、不影响判定。

独立入口（Runner 上）：

```bash
bash software/Bigdata/flink/flink_test.sh \
  --version 1.16.3 --variant optimized \
  --results-dir /home/runner/flink-results/1.16.3/optimized
```

不指定 `--results-dir` 时，结果落在
`software/Bigdata/flink/results/1.16.3/optimized/<run-id>/`，不会写进基础版目录。
入口在成功或失败时都执行 `stop`，生成 `results.json`、`status.json`、`report.md`。
需要 `--variant optimized` 的 Runner 是 aarch64；其他架构返回 20/30 且不产生
`build_variant.json`。

运行负载与基础版完全一致：standalone 集群（1 JM + 2 TM × 8 槽，并行度 8，端口由
运行 ID 派生），Nexmark 的 datagen 源在内存里生成数据，用 `bin/run_query.sh <query>`
逐条提交 q0–q23（跳过官方 OA 列表里没有的 q6），两阶段为 500K 事件 / 5,000 tps 的
warmup 与 10M 事件 / 1,000,000 tps 的正式轮次。没有 CSV 源/结果表，也不改任何查询
SQL 或结果表定义。

## 结果与比较口径

- 指标定义、解析器和结果目录与主 [README.md](README.md) 完全相同：q0–q23（不含
  q6）共 23 × 6 = 138 个字段，`benchmark_flink.json` 由
  `scripts/results/parse_benchmark.py` 逐条校验后生成，缺失或失败项不允许估算填充。
- 调优版的额外产物只有 `native_status.json` 与 `native_evidence.json`；它们描述
  native 覆盖，不改变任何指标数值，也不进入指标口径。
- aarch64 侧是 OmniStream native 引擎；x86_64 侧是同一版本的上游 Apache Flink
  原版（`optimization.tuned_paths_effective=false`）。两侧都标为 `optimized` 时可以
  按同名指标做跨架构对照，但 x86_64 一侧是 JVM 引擎，差异不能归因于 native 调优。
- 不生成同架构 base→optimized 的前后对照/加速比：两个变体的执行引擎不同，直接相减
  不是同一口径。若确实需要对照，只能作为引擎差异说明单独呈现，不能混入基础版报告
  或基线。
- 框架层同样拒绝把调优结果当基线：`framework/prepare_result_history.py` 在
  `variant == "optimized"` 且 `update_baseline=True` 时直接抛
  `ValueError`，调优结果只会写进版本目录下的 `optimized/`。

## x86_64（及其他非 aarch64）上的行为

`build_flink_optimized` 在 `initialize_runtime` 之后判断
`flink_optimized_native_enabled`：`PERF_VARIANT=optimized` 但 `EXPECTED_ARCH` 不是
`aarch64` 时打印一条 `NOTICE`，不下载 OmniStream 发布包、不部署 adaptor jar、不改
`flink-conf.yaml`，直接调用基础版构建函数 `build_flink_base`，构建同一份 Apache
Flink 1.16.3 + Nexmark，然后写入：

```json
{
  "variant": "optimized",
  "source": {"mode": "upstream-stock"},
  "optimization": {
    "kind": "none-on-this-architecture",
    "tuned_paths_effective": false,
    "reason": "OmniStream 1.4.0 publishes aarch64 JNI/OmniOperator artifacts only; x86_64 builds and runs the stock Apache Flink distribution"
  },
  "parameters": {"variant": "optimized", "engine": "jvm", "omnistream": false}
}
```

`start`/`test` 共用 `flink_optimized_native_enabled`：x86_64 不导出
`OMNI_HOME`/`FLINK_PERFORMANCE`，不等待 TM 的 native 加载日志，不传
`--native-log-dir/--native-evidence`，也不执行 `verify_native.py --require-native`。
测试命令、Nexmark 场景、warmup/正式轮次、解析器与指标仍与基础版一致；x86_64 的
`optimized` 数字只代表 stock Flink 的 JVM 性能，不代表 OmniStream 收益。

## 与基础版的差异 / 不变项

| 维度 | 差异（只有构建与激活） |
|---|---|
| 输入 | 增加两个 OmniStream 发布包与 `json`/`gson` 两个 jar，均按 SHA-256 固定 |
| Flink lib | 多一个 `flink-tnel-0.1-SNAPSHOT.jar`、`json-20240303.jar`、`gson-2.11.0.jar` |
| `flink-conf.yaml` | 追加 `env.java.opts` / `omni.taskmanager.binaryfiles`；`table.exec.mini-batch.enabled: false`；删除 `execution.checkpointing.*` 三行 |
| 进程环境 | `start`/`test` 导出 `OMNI_HOME`、`FLINK_PERFORMANCE=false`、扩展 `LD_LIBRARY_PATH` |
| 判定 | 新增 `verify_native.py`：warmup 逐条取证 + 23 条全 native 的硬性要求 |
| 集群规模/端口/stop | 不变：1 JM + 2 TM × 8 槽、并行度 8、端口由运行 ID 派生、只停本任务私有进程 |

不变项：Apache Flink 1.16.3 发行包与 SHA-512 校验、毕昇 JDK 8u472-b11、Nexmark
固定提交与 `mvn` 构建、测试命令（`bin/run_query.sh` 逐条提交）、数据生成方式、
场景集合（q0–q23 去 q6）、warmup/正式轮次的 events 与 tps、指标定义与解析器、
`jps` shim 与 `CpuMetricSender` 的启动方式。

## 预置自建原生产物（可选，用于补足发布包支持表）

若手上有用 OmniStream 源码 HEAD 构建的 `libtnel.so` / adaptor（支持表比发布包宽，
能把 Nexmark 的 datagen 源与结果表判为可用），把它们放到 Runner 的离线目录即可，
构建会自动优先使用，无需改脚本：

```text
/home/runner/software/flink/omnistream-native-1.4.0-aarch64/
├── libtnel.so                          # 或 libboostkit-omnistream.so*
├── flink-tnel-0.1-SNAPSHOT.jar         # 或 boostkit-omniadaptor-flink-*.jar
└── SHA256SUMS                          # 可选：存在则逐个 sha256sum -c 校验
```

目录名取自 `OMNI_PREBUILT_DIR`（默认 `<离线目录>/omnistream-native-${OMNI_VERSION}-aarch64`）。
生效顺序：解压发布包 → 部署 adaptor → **用预置产物覆盖 .so 与 jar** → 写部署清单 →
校验。只有这两个文件被覆盖，`omniop-*` 等运行库与 `Dependency_library` 仍取发布包。

构建会把实际使用的文件名写进 `${PERF_WORK_DIR}/omnistream-deployment.env`，`start`
/`test` 阶段据此定位库与 jar（发布包与自建产物的命名不同，不能写死）；同时
`build_variant.json` 的 provenance 记录：

```json
{"native_source": "prebuilt", "deployed_library": "libtnel.so", "deployed_adaptor": "flink-tnel-0.1-SNAPSHOT.jar"}
```

没有该目录时 `native_source` 为 `release`，行为与之前完全一致。

## 已知限制

- OmniStream 只有 aarch64：x86_64 走优化构建器的上游原版回退，产生的是 JVM 引擎
  的 Flink 结果，`native_status.json` 不生成；仍不生成同架构 base→optimized 前后对照。
- native 覆盖以 task 为单位：一条 task 里只要有一个算子 NOT SUITABLE，整条回退。
  Nexmark 的 source/sink 是 Java connector，可能整条 task 回退，所以报告要结合
  `native_status.json` 的 per-query 证据解读。

  **发布包 26.2.RC1 / 1.4.0 实测就是整条回退**（run `47520493727`，开链标准形态 =
  内存 datagen + `bin/run_query.sh` + 默认算子链 + checkpoint 关闭）。规划器
  `OmniGraphOverride` 的 DEBUG 判定是：

  ```text
  the operator Source: datagen[1] is NOT SUITABLE for OmniTask
  the operator Sink: nexmark_q23[15] is NOT SUITABLE for OmniTask
  unsupported serializer for State Key in typeSerializersIn of Join[8]
  ```

  即 datagen 源、blackhole 结果表、以及 Join 的 state-key 序列化器都不在该构建的
  支持表内；关链/开链、开/关 checkpoint 四种组合均实测 0/23 native。支持表编译在
  Java 规划器里（包里没有任何可改的配置文件），**换配置绕不过去，只能换构建**。
  因此本用例提供了下面的"预置自建原生产物"入口。
- OmniStream 的运行期判定只发生在 TaskManager 侧；用 `--mode original` 之类的
  客户端参数不能把已使能的集群退回 stock。
- UDF 翻译链路（UNT / AI4C / KSL）本用例不安装：只跑 Nexmark 内置 SQL 算子。
- 调优版依赖厂商发布包，包版本/内容变化时必须同步更新 `common.sh` 里的常量，
  否则校验会在构建阶段直接失败（这是有意的硬失败，不是缺陷）。

## 参考

- 基础版文档：[README.md](README.md)
- OmniStream 发布包：<https://gitcode.com/openeuler/OmniStream/releases>
  （本用例固定 `tag_BoostKit_26.2.RC1.B024`）
- 构建实现：`scripts/builders/optimized.sh`、`scripts/builders/dispatch.sh`、
  `scripts/common.sh`
- 生效检查实现：`scripts/results/verify_native.py`、`scripts/stages/test.sh`
- 规划器支持表判定（实测证据）：run `47520493727` 的 `flink-runner-sql-client-*.log`
  中 `OmniGraphOverride` 的 DEBUG 行
