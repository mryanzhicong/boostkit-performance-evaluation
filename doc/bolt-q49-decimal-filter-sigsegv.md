# Bolt 流水线 test 阶段失败分析：nullable decimal 过滤触发 native SIGSEGV

> 文档版本：V1.0
> 分析日期：2026-12-11
> 关联运行：`boostkit-performance-evaluation` 的 Bigdata/bolt aarch64 用例，run `48595340351`
> 关联组件：Bolt（bytedance/bolt `main` @ `c5ebb5682a`，上游最新 `main` 为 `43d2008ce7`，详见第 2 章）、Gluten Spark 3.5 `gluten-spark3.5_2.12-1.0.0-SNAPSHOT-jar-with-dependencies.jar`、bisheng-jdk-17.0.16、Spark 3.5.2、TPC-DS SF=100（hive_testbench `5bd9edd86452ca27d9d2a34812f34d626168c449`）

---

## 1 摘要（TL;DR）

- 失败点**不在**流水线脚本、cache 数据、TPC-DS 数据生成或环境变量传递，而在 **Bolt 原生 ORC 读取器**：对**可空（nullable）decimal 列**做**过滤（filter pushdown）**时，native 侧发生 **SIGSEGV**，进程被系统杀掉，task 以 Exit 134 失败。
- TPC-DS 的 **q49 是第 1 条在 decimal 列上做谓词过滤的查询**（`ws_net_profit > 1`、`ws_net_paid > 0`、`wr_return_amt > 10000`），所以 q1–q48 全部通过，跑到 q49 warmup 时崩。
- YARN 日志里的 `Container killed by YARN for exceeding physical memory limits. 13.2 GB of 12 GB physical memory used` **是误导**：真实原因是 JVM 原生段错误后容器被杀，不是真实内存超限。
- 在 192.168.25.106（40111 端口对应容器）上已用**50 万行单列 nullable `decimal(7,2)` 表**把问题稳定复现为一条 1 分钟可验证的最小用例；与 ORC 编码（Spark 写 / Hive 写）、batch 大小、过滤下推开关均无关，只有 `spark.gluten.enabled=false`（完全不走 native）可绕过。
- 结论：**Bolt 引擎缺陷**，需要打补丁或按已知问题处置（见第 11 章）。

---

## 2 版本信息：本次使用的 Bolt 版本与上游最新提交

### 2.1 本次运行（run 48595340351）使用的组件版本

| 项目 | 版本 / 标识 | 记录位置 |
|---|---|---|
| Bolt | 1.0.0-SNAPSHOT，源码 `bytedance/bolt` @ **`c5ebb5682a9341337344b43056061cf5d81629d2`** | `bolt-source-build.json` 的 `commit`；`profile.json` 固定 `repository=https://github.com/bytedance/bolt.git`、`ref=main` |
| Bolt 构建 | clang 22.1.8、conan 2.35.0；`make conan_build BUILD_TYPE=Release`，`-o bolt/*:spark_compatible=True -o bolt/*:enable_jit=False -o bolt/*:enable_paimon=False`；构建窗口 2026-12-09T23:52:15Z → 2026-12-10T00:12:14Z（约 20 分钟） | `bolt-source-build.json` 的 `clang`/`conan`/`started`/`finished`/`artifacts` |
| Gluten | `gluten-spark3.5_2.12-1.0.0-SNAPSHOT-jar-with-dependencies.jar` | `profile.json` 的 `jar_filename`；bundle `bolt_arm/` |
| Spark | 3.5.2（Scala 2.12、Hadoop 3） | `profile.json` 的 `spark_version` |
| JDK | bisheng-jdk-17.0.16 | bundle `bolt_arm/`；`JAVA_HOME` 由 adapter 注入 |
| TPC-DS 负载 | hive_testbench `5bd9edd86452ca27d9d2a34812f34d626168c449`（release 2026-10-15），SF=100 | `case.yaml` 的 `test_tools.hive_testbench` |

> 版本口径说明：流水线**不锁定 Bolt 版本**。`profile.json` 把源码固定为 `bytedance/bolt` 的 `main` 分支，build 阶段执行 `git clone --depth 1 --branch main`，再用 `git rev-parse HEAD` 把实际 commit 写进 `bolt-source-build.json`（`case.yaml` 的 `outputs.source_build`，required）。因此同一个 `1.0.0-SNAPSHOT` 在不同日期构建出的二进制可能不同，**对比结果必须带 commit**。

### 2.2 上游最新提交（截至 2026-12-11 检查）

| commit | 日期（UTC） | 标题 | 与本次问题的关系 |
|---|---|---|---|
| `43d2008ce7` | 2026-12-10 | ci: add ARM64 native build and tests (#1213) | 只增加 ARM64 CI，未改 decimal/ORC 读取 |
| `b44321e3f6` | 2026-12-10 | Upgrade sonic-cpp version to fix jsonExtractTuple access out-of-bound memory (#1216) | 只动 sonic-cpp 依赖 |
| **`c5ebb5682a`** | **2026-12-09** | **perf: Optimize ORC batch varint decoding (#1206)** | **本次构建所用提交**；实测改动为 `bolt/dwio/common/IntDecoder.cpp` 与 `bolt/common/base/BitUtil.h`，未触及 `RLEv2.h` / `SelectiveDecimalColumnReader.cpp`，**不是它引入的** |
| `630540d353` | 2026-12-07 | fix(shuffle): avoid task pool allocations during CellShuffleWriter seal and finish (#1208) | shuffle 路径，无关 |
| `d83d4f579e` | 2026-12-04 | fix: shrink undersized Cell shuffle decode buffers in finishBatch (#1209) | shuffle 路径，无关 |
| `44e6746a60` | 2026-12-01 | feat: expose total root pool reservations (#1204) | 内存池观测，无关 |

结论：比本次构建新的两个上游提交（`b44321e3f6`、`43d2008ce7`，2026-12-10 合入）都不涉及本缺陷；`SelectiveDecimalColumnReader.cpp` 的历史只有 2025-12-05 的 initial commit（加 license 头），**该缺陷在 `main` 上仍然存在**。重跑流水线会得到比本次新两个提交的 Bolt，但不会因此变好。

### 2.3 现场版本核查命令

```bash
# 结果目录里查本次构建的真实 commit / 构建窗口 / 产物
cat "$RESULTS/bolt-source-build.json"

# 容器内确认运行时用的是哪套 Gluten + native 库
docker exec "$SPARK_CONTAINER" ls \
  "$BUNDLE/bolt_arm/gluten-spark3.5_2.12-1.0.0-SNAPSHOT-jar-with-dependencies.jar" \
  "$BUNDLE/bolt_arm/releases"

# 复现机上确认 hs_err 对应的 native 库版本
readelf -n /root/bolt-diag/bolt-bundle/bolt_arm/releases/libbolt_backend.so | grep -i build
```

---

## 3 现象

### 2.1 流水线表现

| 项目 | 内容 |
|---|---|
| 运行 | `48595340351` |
| 阶段 | `build` ✅ → `start` ✅ → **`test` ❌** |
| 失败任务 | TPC-DS warmup 轮 query 任务出现 `Exit code 134`（SIGABRT，由 SIGSEGV 引发），单 stage 内失败 task 数 9～21 个 |
| 报错文本 | Spark UI / YARN 侧显示 `Container killed by YARN for exceeding physical memory limits`（误导） |
| 结果目录 | `.perf-output/Bigdata/bolt/1.0.0-SNAPSHOT/aarch64/48595340351-1/` |
| 最后一条计时 | `timings.jsonl` 共 53 条（全部 `"phase": "warmup"`，覆盖 45 个不同 query 文件），最后一条 = **`q49.sql`** |
| 诊断文件 | `diagnostics/hs_err_executor_*.log`（3 份，栈完全一致） |

`start` 阶段本身是正常的，日志明确显示数据缓存命中：

```text
TPC-DS dataset reused from the host cache; tpcds-setup.sh skipped
```

`dataset.json` 正常生成（scale_factor=100，24 张表，ORC/decimal）。

### 2.2 关键症状归纳

1. **表现为“内存超限”，实际是 native 崩溃**：13.2 GB / 12 GB 只是崩溃瞬间容器内存统计，hs_err 证明是 SIGSEGV。
2. **稳定在同一查询** q49，且每次都在 warmup 轮。
3. **只影响“重”路径**：同样数据 `count(*)`、`sum(v)`、`v is null` 都没问题，一旦带值过滤就崩。
4. **可脱离 TPC-DS 数据复现**：与 cache、HDFS、数据生成无关。

---

## 4 现场证据

### 3.1 CI 侧 hs_err（`diagnostics/hs_err_executor_514306.log` 等 3 份）

```text
# Problematic frame:
# C  [libbolt_backend.so+0x8e0ae20]  void bytedance::bolt::dwrf::SelectiveDecimalColumnReader<long>::readHelper<false>(folly::Range<int const*> const&)+0x280

Native frames: (J=compiled Java code, A=aot compiled Java code, j=interpreted, Vv=VM code, C=native code)
C  [libbolt_backend.so+0x8e0ae20]  SelectiveDecimalColumnReader<long>::readHelper<false>(...)+0x280
C  [libbolt_backend.so+0x5b4d780]  SelectiveStructColumnReaderBase::read(long, folly::Range<int const*> const&, unsigned long const*)+0x220

siginfo: si_signo: 11 (SIGSEGV), si_code: 1 (SEGV_MAPERR), si_addr: 0x3
```

### 3.2 本机最小复现侧 hs_err

```text
# Problematic frame:
# C  [libbolt_backend.so+0x8e04368]  void bytedance::bolt::dwrf::RleDecoderV2<true>::readWithVisitor<
     true,
     bytedance::bolt::dwio::common::DirectRleColumnVisitor<
       long,
       bytedance::bolt::common::AlwaysTrue,
       bytedance::bolt::dwio::common::ExtractToReader<
         bytedance::bolt::dwrf::SelectiveDecimalColumnReader<long>>,
       true>>(unsigned long const*, ...)+0x168

Native frames:
C  [libbolt_backend.so+0x8e04368]  RleDecoderV2<true>::readWithVisitor<...>+0x168
C  [libbolt_backend.so+0x8e08e34]  SelectiveDecimalColumnReader<long>::readHelper<true>(...)+0x234
C  [libbolt_backend.so+0x5b4d780]  SelectiveStructColumnReaderBase::read(...)+0x220

siginfo: si_signo: 11 (SIGSEGV), si_code: 1 (SEGV_MAPERR), si_addr: 0x0
```

两处栈的共同点：都在 `SelectiveDecimalColumnReader<long>::readHelper<kDense>` 内部、都在处理 **decimal 的 scale 流（NANO_DATA/SECONDARY）** 的解码；`si_addr` 为 0x0 / 0x3 这种近空地址，属于**空指针/未初始化指针解引用**，不是野指针乱跳。

---

## 5 定位逻辑（按顺序执行的排查链）

> 这一章是本文档的核心：记录“从流水线失败 → 引擎 bug”的完整推理路径，便于下次同类问题复用。

### 第 1 步：确认失败阶段与最后执行点

- 看 job 状态：`build`、`start` 成功，`test` 失败 → 问题在测试执行侧。
- 看 `.perf-output/.../timings.jsonl`：只有 53 条（全部 warmup），最后一条是 `q49.sql` → **不是随机失败，不是全量跑完才失败**。
- 看 task 状态分布：大量 `Exit code 134`（= 128+6，SIGABRT，常见于 JVM 因 native 崩溃主动 abort）→ 指向 **native 崩溃**，而非 SQL 写错或超时。

### 第 2 步：区分“真 OOM”与“native crash”

- YARN 提示 `exceeding physical memory limits` 极具误导性。
- 抓 `diagnostics/` 目录：发现 `hs_err_executor_*.log`，内容为 `SIGSEGV` + `libbolt_backend.so` 栈 → **确定是 Bolt native 段错误**。
- 结论：内存提示是崩溃后的现象，不是原因。

### 第 3 步：用“查询特征”缩小范围

- q1–q48 通过、q49 崩 → 对比 q49 的 SQL：其中包含 3 个 **decimal 列上的谓词**（TPC-DS q49 参考文本）：

```sql
WHERE wr.wr_return_amt > 10000
  AND ws.ws_net_profit > 1
  AND ws.ws_net_paid  > 0
```

- 即“**decimal 列 + 过滤谓词**”是 q49 与之前所有查询的差异点。
- 结合 hs_err 栈只出现在 `SelectiveDecimalColumnReader` → 锁定 **decimal 读取器 + 过滤路径**。

### 第 4 步：排除数据/cache/env（避免误改流水线）

- `start` 日志：`TPC-DS dataset reused from the host cache`，`dataset.json` 正常 → 数据复用成功，不是 cache 损坏。
- `build` 日志：bolt 从 `main` 拉取并构建成功（`bolt-source-build.json` 记录 commit `c5ebb5682a`）→ 不是构建产物缺失。
- 环境变量传递修复（commit `9db98e490` / `26b51e2b5`）已在本次运行生效（`build`/`start` 全绿）→ 不是 env 问题。
- 结论：**改数据、改 cache、改脚本都不会解决**，必须验证引擎本身。

### 第 5 步：在 106 容器内搭本地复现环境（不依赖 HDFS/YARN）

- 环境：`/root/bolt-diag/` 中的 **bundle 自带 Gluten jar + bisheng-jdk-17 + Spark 3.5.2**，`--master local[8]`。
- 注意：该 Spark 的 `conf/spark-defaults.conf` 已全局启用 Gluten/Bolt；要跑“纯净 Spark”会话必须显式清空插件与 classpath：

```bash
--conf spark.plugins= --conf spark.shuffle.manager=sort \
--conf spark.driver.extraClassPath= --conf spark.executor.extraClassPath= \
--conf spark.driver.extraLibraryPath= --conf spark.executor.extraLibraryPath=
```

- 另外 JDK 17 跑 Gluten 必须补 `--add-opens`，否则会先报
  `java.lang.UnsupportedOperationException: sun.misc.Unsafe or java.nio.DirectByteBuffer.<init>(long, int) not available`（这一步是环境问题，不是本 bug）：

```text
--add-opens=java.base/java.nio=ALL-UNNAMED
--add-opens=java.base/sun.nio.ch=ALL-UNNAMED
--add-opens=java.base/java.lang=ALL-UNNAMED
--add-opens=java.base/java.util=ALL-UNNAMED
-Dio.netty.tryReflectionSetAccessible=true
```

### 第 6 步：先用真实数据切片复现，再做“减法”最小化

1. **真实数据复现**：从 cache 中取 `store_sales` 单个 ORC 文件（9,744,669 字节 / 242,831 行 / 23 列，每列约 1 万个 NULL）到 106，建外部表：

   ```sql
   select count(*) from probe.ss where ss_net_profit > 0;   -- Exit 134 + hs_err
   ```

   同一文件上去掉过滤的 `count(*)`、`sum(ss_net_profit)` 均正常。

2. **最小化**：不再依赖 TPC-DS 数据，直接用 Spark 造一张单列表：

   ```sql
   create table nt using orc location '/root/bolt-repro/nulltest'
   as select case when id % 20 = 0 then null
                  else cast((id % 1000) - 500 as decimal(7,2)) end as v
        from range(500000);

   select count(*) from nt where v > 0;   -- Exit 134 + hs_err（同样栈）
   ```

   至此复现成本降到 **1 分钟**。

3. **对照组（定位触发条件）**：
   - 去掉 NULL（同结构非空 decimal）→ **正常**；
   - 用 `spark.sql.orc.impl=hive`（模拟 Hive writer 写出的 ORC，换编码）→ **同样崩**；
   - 只读不算（`select v limit 3`）、只统计（`count(*)`、`sum(v)`）、只判空（`v is null`）→ **正常**；
   - `where v > 0`、`where v is not null` → **崩溃**。

   → 触发条件收敛为：**可空 decimal 列 + 需要读取列值的过滤谓词**。

### 第 7 步：确认与“编码/写法/开关”无关（避免走错修复路线）

| 变量 | 取值 | 结果 |
|---|---|---|
| ORC writer | Spark native writer（DIRECT_V2）/ Hive writer | 都崩 |
| 数据来源 | cache 真实切片 / 纯 Spark 生成 | 都崩 |
| 过滤下推 | `spark.gluten.sql.columnar.filter.enabled=false` | 仍崩 |
| batch 大小 | `spark.gluten.sql.columnar.maxBatchSize=1024` | 仍崩 |
| 扫描模式 | `spark.gluten.sql.columnar.backend.bolt.scanOnly=true` | 仍崩 |
| Spark 向量读 | `spark.sql.orc.enableVectorizedReader=false` | 仍崩 |
| 完全关闭 native | `spark.gluten.enabled=false` | 正常（性能不可比） |

结论：**Spark 写 ORC / Hive 写 ORC 没有区别，是 Bolt 读取器本身的问题**；靠调参无法绕过。

---

## 6 最小复现步骤（106 上可直接执行）

```bash
B=/root/bolt-diag
export JAVA_HOME=$B/bolt-bundle/bolt_arm/bisheng-jdk-17.0.16
export PATH=$JAVA_HOME/bin:$B/spark-3.5.2-bin-hadoop3/bin:$PATH
export LD_LIBRARY_PATH=$B/bolt-bundle/bolt_arm/releases:$LD_LIBRARY_PATH
SPARK=$B/spark-3.5.2-bin-hadoop3
D=/root/bolt-repro/nulltest
JV="--add-opens=java.base/java.nio=ALL-UNNAMED --add-opens=java.base/sun.nio.ch=ALL-UNNAMED \
--add-opens=java.base/java.lang=ALL-UNNAMED --add-opens=java.base/java.util=ALL-UNNAMED \
-Dio.netty.tryReflectionSetAccessible=true"

# 1) 造表（纯 Spark，关闭 Gluten）
"$SPARK/bin/spark-sql" --master 'local[8]' --driver-memory 6g \
  --conf spark.plugins= --conf spark.shuffle.manager=sort \
  --conf spark.sql.catalogImplementation=in-memory \
  --conf spark.driver.extraClassPath= --conf spark.executor.extraClassPath= \
  --conf spark.driver.extraLibraryPath= --conf spark.executor.extraLibraryPath= \
  -e "create table nt using orc location 'file://$D'
      as select case when id % 20 = 0 then null
                     else cast((id % 1000) - 500 as decimal(7,2)) end as v from range(500000);"

# 2) 用 Gluten/Bolt 读并过滤 → 期望 SIGSEGV（Exit 134）
"$SPARK/bin/spark-sql" --master 'local[4]' --driver-memory 4g --conf spark.ui.enabled=false \
  --conf spark.sql.catalogImplementation=in-memory \
  --conf "spark.driver.extraJavaOptions=$JV -XX:ErrorFile=/root/bolt-repro/hs_err_min_%p.log" \
  -e "create table nt (v decimal(7,2)) using orc location 'file://$D';
      select count(*) from nt where v > 0;"
```

106 上现成脚本：

| 文件 | 用途 |
|---|---|
| `/root/bolt-nulltest.sh` | nullable decimal 最小复现（建表 + 过滤） |
| `/root/bolt-char.sh` | 查询形态矩阵（count/sum/is null/is not null/过滤/投影） |
| `/root/bolt-configtest.sh`、`/root/bolt-configtest2.sh` | 配置绕过尝试（filter.enabled、maxBatchSize、scanOnly、向量读、gluten.enabled） |
| `/root/bolt-nullhive.sh` | Hive writer 编码对照 |
| `/root/bolt-probe.sh` | 真实 store_sales 切片复现 |
| `/root/bolt-repro/hs_err_nt_*.log`、`hs_err_min_*.log` | 本地崩溃现场 |

对照结果（同一张表）：

| 查询 | 结果 |
|---|---|
| `select count(*) from nt` | ✅ |
| `select sum(v) from nt` | ✅ |
| `select count(*) from nt where v is null` | ✅ |
| `select v from nt limit 3` | ✅ |
| `select count(*) from nt where v > 0` | ❌ Exit 134 |
| `select count(*) from nt where v is not null` | ❌ Exit 134 |

---

## 7 触发条件总结

| 条件 | 是否必需 | 说明 |
|---|---|---|
| decimal 列 | ✅ | 崩溃栈只在 `SelectiveDecimalColumnReader` |
| 列允许 NULL 且数据中存在 NULL | ✅ | 非空列同查询正常 |
| 带过滤谓词（需要读列值） | ✅ | `is null` 只读 null 位图，不崩；`> 0`、`is not null` 崩 |
| ORC 编码（DIRECT_V2 vs DIRECT） | ❌ | Spark/Hive 两种写法都崩 |
| batch 大小、过滤下推、扫描模式 | ❌ | 调整后仍崩 |

---

## 8 根因分析（代码层面）

相关文件（bytedance/bolt @ `c5ebb5682a`）：

- `bolt/dwio/dwrf/reader/SelectiveDecimalColumnReader.cpp`
- `bolt/dwio/common/SelectiveColumnReader.h`（`decodeWithVisitor`、`addNull`、`addValue`、`prepareRead`）
- `bolt/dwio/dwrf/common/RLEv2.h`（`RleDecoderV2::readWithVisitor`）
- `bolt/dwio/common/ColumnVisitors.h`（`DirectRleColumnVisitor`、`processNull`、`ExtractToReader`）

调用链（崩溃路径）：

```text
SelectiveStructColumnReaderBase::read
  └─ SelectiveDecimalColumnReader<int64_t>::read(offset, rows, incomingNulls)
       ├─ prepareRead<int64_t>(...)          // 分配 values_，设置 nullsInReadRange_
       └─ readHelper<kDense>(rows)
            ├─ decodeWithVisitor<RleDecoderV2<true>>(scaleDecoder_, visitor)   // ← 崩在这里
            │    └─ RleDecoderV2::readWithVisitor<hasNulls=true, ...>
            │         └─ DirectRleColumnVisitor<int64_t, AlwaysTrue, ExtractToReader<...>, kDense>
            │              ├─ processNull() ─ addNull()  // 走 null 值时
            │              └─ process(v)    ─ addResult(v)
            ├─ memcpy(scaleBuffer_, rawValues_, numValues_ * 8)
            └─ decodeWithVisitor<DirectDecoder<true>>(valueDecoder_, ...)
```

关键疑点（两处，均与 NULL 分支相关）：

1. **scale 解码前没有兜底输出缓冲**：`readHelper` 先解 scale 流（结果临时写进 `values_`/`rawValues_`），之后才 `ensureValuesCapacity<DataT>(numRows)`。无 NULL 时 `DirectRleColumnVisitor` 能走批量路径（内部会用 `reader_->mutableValues<T>(size)` 懒分配）；一旦 `hasNulls=true`，解码退化为逐值 `readValue()+process()`，`addValue()/addNull()` 只做裸写、不做分配，边界就暴露。
   - `addValue`：`reinterpret_cast<T*>(rawValues_)[numValues_] = value;`（`SelectiveColumnReader.h:350`）
   - `addNull`：`bits::setNull(rawResultNulls_, numValues_);`（`SelectiveColumnReader.h:332`）之后按“名义宽度”写默认值
2. **`resultNulls_` 的条件分配**：`SelectiveDecimalColumnReader::read()` 里只有在
   `!scanSpec_->keepValues() && scanSpec_->filter()` 时才分配 `resultNulls_`，注释原文是
   *“Make sure a dedicated resultNulls_ is allocated with enough capacity as RleDecoder always assumes it is available.”*
   —— 反过来说明：当 `keepValues()` 为真、或 `prepareOutputNulls` 因 `filterGuaranteesRawOutputNonNull()` 被跳过时，`rawResultNulls_` 可能为 `nullptr`，而 `addNull()` 仍会写它。

`si_addr = 0x0 / 0x3` 与“空指针 + 小偏移”一致，和上述任一指向未分配缓冲的写/读相符。**最终判定需要带调试符号的 Bolt 构建**（release 产物已 strip，无法 addr2line），这一点作为后续修复的验证手段。

---

## 9 已排除因素（避免重复排查）

| 怀疑点 | 结论 | 依据 |
|---|---|---|
| cache/数据损坏 | 排除 | `dataset.json` 正常；start 日志 `TPC-DS dataset reused from the host cache` |
| 数据生成脚本 | 排除 | start 阶段跳过 `tpcds-setup.sh`，且本 bug 与 TPC-DS 数据无关 |
| 环境变量/缓存路径未传入容器 | 排除 | 本次运行 build/start 全绿（修复 commit `9db98e490`、`26b51e2b5`） |
| TPC-DS query 写法/超时 | 排除 | 崩溃是 SIGSEGV；同 query 关 native 可跑过 |
| YARN 内存不足 | 排除 | 内存提示是崩溃后果；hs_err 为 SIGSEGV |
| ORC 编码（Spark writer） | 排除 | Hive writer 写的 ORC 同样崩 |
| 配置可绕过 | 排除 | 7 种开关组合均无效，仅 `spark.gluten.enabled=false` 生效（等于关闭 native） |

---

## 10 影响面

- **触发面**：任何“对可空 decimal 列做值过滤”的查询。
- **TPC-DS 中**：q49 是第一处（`ws_net_profit > 1`、`ws_net_paid > 0`、`wr_return_amt > 10000`）；其余查询在 SQL 里若出现同类谓词也会命中，需要在修复后回归确认。
- **对其他组件**：Hive/Spark 纯 Java 路径不受影响（已验证 `spark.gluten.enabled=false` 正常），说明是 Bolt native 读取器独立问题。

---

## 11 处置建议

| 方案 | 说明 | 代价 | 建议 |
|---|---|---|---|
| A. 修 Bolt 源码 | 我们有完整源码、pipeline 构建约 20–25 分钟；优先按第 8 章两处疑点打补丁（解码前 `ensureValuesCapacity`、nullable 时强制分配 `resultNulls_`），用第 6 章 1 分钟用例验证后再上流水线 | 中（需 1–2 轮构建验证） | ✅ 推荐 |
| B. 跳过 q49 | 把含 decimal 谓词的查询标记为 known-issue 跳过，让流水线先变绿 | 低，但 q49 指标缺失、结论不完整 | 仅作临时兜底 |
| C. 上游报 issue | 用本文最小复现 + hs_err 提交 bytedance/bolt | 低，但修复周期不可控 | 建议与 A 并行 |

> 修复验证闭环建议：带调试符号构建 → 在 106 用最小用例确认不再崩 → 跑 10 分钟真实切片回归 → 再触发一次完整流水线（build/start/test）。

**已落地的临时处置（2026-12-11 决策）**：q32、q49、q92 三条查询已从 spark 与 bolt 两个用例的 base / optimized 变体测量集中剔除，实现为 `software/Bigdata/spark/scripts/runtime.py` 的 `EXCLUDED_QUERIES` 常量；103 个 SQL 文件仍全量冻结校验，实际测量 100 个查询 ×（1 预热 + 3 测量）= 400 次执行，`benchmark_*.json` 的 `parameters` 会记录 `query_count: 100` 与 `excluded_queries`。方案 A 的根因修复完成后，删除该常量即可恢复全量。

---

## 附录 A 时间线（2026-12-10 ~ 12-11）

| 时间（北京时间） | 事件 |
|---|---|
| 12-10 21:03 | run `48595340351` build 启动（bolt `main` @ `c5ebb5682a`） |
| 12-11 00:12 | build 完成（约 20 分钟） |
| 12-11 02:55 前后 | start 阶段完成（cache 命中，约 10 分钟） |
| 12-11 03:05 | test 阶段开始跑 warmup |
| 12-11 03:30 | `timings.jsonl` 停在 `q49.sql`，出现 Exit 134 |
| 12-11 03:40 | 在 106 用 store_sales 切片首次复现 SIGSEGV |
| 12-11 04:30 | 最小化为“50 万行 nullable decimal(7,2)”用例，稳定复现 |
| 12-11 04:45 | 完成对照矩阵与配置绕过验证，结论收敛 |

## 附录 B 现场文件清单（106: `/root/bolt-repro/`）

- `ssdir/ss.orc`：cache 中 store_sales 单文件（242,831 行）；
- `nulltest/`：最小复现表（50 万行 nullable decimal）；
- `hs_err_nt_1969180.log`、`hs_err_min_*.log`：本地崩溃现场；
- `m-*.log`、`ch-*.log`、`c-*.log`、`c2-*.log`：各轮复现/对照日志；
- `/root/bolt-diag/bolt-bundle/`：本次复现使用的 Gluten jar + JDK17 + native lib（与 CI 同源构建产物）。
