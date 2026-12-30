# RocksDB 6.26.1 调优版（optimized，鲲鹏五特性补丁）

本文件只描述 `optimized` 变体。调优版与基础版使用同一个上游 RocksDB `v6.26.1`
源码、同一个 YCSB 提交和同一套测试流程，唯一差别是构建输入：在本次任务私有的
源码副本上按顺序应用鲲鹏五特性补丁后再编译。基础版（`base`）的容器、构建、数据、
测试命令与指标见主 [README.md](README.md)；两个变体共用 `scripts/stages/` 下的
启动、测试、停止脚本和 `scripts/results/` 中的执行与解析代码，测试命令、数据、
workload A–F、预热/采样、解析器与指标定义完全一致，因此两架构的调优版结果按同一
口径可比。

调优版仍测 RocksDB `6.26.1`：补丁不改变版本号，构建后按
`include/rocksdb/version.h` 校验 `major.minor.patch` 必须等于 `6.26.1`。

## 调优输入与来源

调优输入是 [boostkit/rocksdb 的 6.26.1 feature-patches](https://gitcode.com/boostkit/rocksdb/tree/master/src/rocksdb-6.26.1/feature-patches)：
在上游 `v6.26.1` 源码上按顺序应用下列五个补丁，之后仍使用基础版相同的
`make rocksdbjava` 命令编译。

| 项目 | 取值 |
|---|---|
| 上游源码 | [facebook/rocksdb](https://github.com/facebook/rocksdb) 标签 `v6.26.1`，`--depth 1` 克隆；实际提交由 `git rev-parse HEAD` 记录 |
| 补丁仓库 | `https://gitcode.com/boostkit/rocksdb.git`（`ROCKSDB_OPTIMIZATION_REPOSITORY` 可覆盖） |
| 固定提交 | `b849747f2cd865fe86ac7591170d8ab750b634d2`（`ROCKSDB_OPTIMIZATION_COMMIT` 可覆盖） |
| 补丁子目录 | `src/rocksdb-6.26.1/feature-patches`（`ROCKSDB_OPTIMIZATION_PATCH_SUBDIR` 可覆盖） |
| 离线预置目录 | `/home/runner/software/rocksdb/rocksdb-6.26.1-feature-patches/`（父目录可用 `ROCKSDB_OPTIMIZATION_OFFLINE_DIR` 覆盖，默认 `/home/runner/software/rocksdb`） |
| 适用架构 | 鲲鹏 aarch64（SVE2 与预取补丁）；构建流程两架构相同，SVE2 编译日志闸门只在 aarch64 执行 |

| 顺序 | 补丁 | SHA-256 | 作用 |
|---|---|---|---|
| 1 | `0001_prefetch_opt.patch` | `870ad9f673b8f5a96dd2cc0d5a31211a5984de9317b7676852522e4acf6fbc4a` | aarch64 `prfm pldl1keep` 预取 InlineSkipList 与 Block 读路径 |
| 2 | `0002_crc32c_opt.patch` | `235438978773216e17ea62f39b0e07824ea4e2df1e69466a465d433965b72030` | SVE2 CRC32C 汇编，≥1 KiB 数据走 SVE2 路径 |
| 3 | `0003_bloomfilter_opt.patch` | `9511b4ce4d7528f8e671d8dcd5540af619763db5ea36c4e97d43589c9c047f34` | BloomFilter 探测位置 SVE2 向量化 |
| 4 | `0004_dynamic_capacity_opt.patch` | `d0167b84af4e850afb236cbe995f5d1a53dc4816c71037db1c9644aa90b34dd5` | 新增 `autumn_c` 选项，动态调整层间容量比 |
| 5 | `0005_fix_hashsearch_problem.patch` | `f1f0bd2e3dd0b90719dae957bde140900b50652daa3ca02dc80e5db0493eb2e9` | HashSearch 前缀配置匹配、元数据加载与 block 解析优化 |

补丁获取顺序（`rocksdb_optimized_fetch_patches`）：

1. 预置目录存在则直接复制，逐个校验 SHA-256，来源提交记为 `preseeded`；
2. 否则做稀疏浅克隆（`--depth 1 --filter=blob:none --sparse`）并
   `sparse-checkout set src/rocksdb-6.26.1/feature-patches`；
3. 固定提交不在浅克隆中时显式 `git fetch --depth 1 origin <commit>`；
4. 仍取不到时记录 WARNING，改用分支 tip，但五个补丁依旧逐个按上表 SHA-256 校验，
   不一致立即构建失败（返回 40），不会带病继续。

补丁在本次任务目录内保留私有副本 `${PERF_WORK_DIR}/optimization-patches/`，
并写 `SHA256SUMS` 后再应用。来源核实方式是
`${RESULTS_DIR}/build_provenance.json`：记录请求提交、`pinned_commit_verified`、
实际 `resolved_commit`、补丁清单与 SHA-256、上游仓库/tag/commit、编译器与 JVM
版本、架构，以及补丁标记、SVE2 与运行时探针的验证结论。

## 构建（宿主机实际命令）

与“在容器内编译”的软件不同，本用例的 RocksDB JNI 与 YCSB 绑定都在 Runner
宿主机上编译，容器只负责运行测试（容器、镜像与挂载见主 [README.md](README.md)），
因此构建命令是宿主机命令，没有 `docker exec` 形态。

`scripts/builders/dispatch.sh` 按 `--variant` 分派：`optimized` 调用
`scripts/builders/optimized.sh` 的 `build_rocksdb_optimized`，该脚本 `source`
`base.sh` 复用依赖安装与 Maven 私有配置等函数。实际步骤与命令：

1. `initialize_runtime`、`install_rocksdb_dependencies`（缺失时经 `dnf` 安装
   git/gcc/make/mvn/python3/flex 及 rocksdb 开发库），再解析 JDK 11：`javac`
   不是 11 时回退 `rpm -ql java-11-openjdk-devel`，仍不满足返回 40；随后写
   `java-home.txt`，导出 `JAVA_HOME`、`PATH` 与指向本次任务
   `maven-repository` 的 `MAVEN_OPTS`，由
   `scripts/write_maven_settings.py` 生成 `maven-settings.xml`（失败返回 30）。
2. 取补丁（见上），清空并重新克隆上游源码：
   ```bash
   git clone --branch v6.26.1 --depth 1 \
     https://github.com/facebook/rocksdb.git "$WORK/rocksdb-source"
   ```
3. 在私有源码副本上按顺序应用补丁，每个先 `git apply --check --whitespace=nowarn`
   再 `git apply --whitespace=nowarn`；不适用或应用失败返回 40。
4. 编译（比基础版多 `V=1`，完整命令行写入
   `${RESULTS_DIR}/optimized-build.log`）：
   ```bash
   cd "$WORK/rocksdb-source"
   PORTABLE=1 DEBUG_LEVEL=0 make rocksdbjava -j"$(nproc)" V=1 \
     DISABLE_WARNING_AS_ERROR=1 DISABLE_JEMALLOC=1
   ```
5. 校验实际版本与产物：从 `include/rocksdb/version.h` 读出
   `major.minor.patch`，必须等于 `6.26.1`；`java/target/rocksdbjni-6.26.1-linux64.jar`
   必须存在。
6. 运行时探针通过后，才把打过补丁的 JAR 装进本次任务的私有 Maven 仓库：
   ```bash
   mvn -B -s "$WORK/maven-settings.xml" install:install-file \
     -Dfile="$WORK/rocksdb-source/java/target/rocksdbjni-6.26.1-linux64.jar" \
     -DgroupId=org.rocksdb -DartifactId=rocksdbjni \
     -Dversion=6.26.1 -Dpackaging=jar -DgeneratePom=true
   ```
7. 克隆**未打补丁**的 YCSB 并检出
   `19e885f7cb780fdded0547853f7810a150554caf`，校验 `rev-parse HEAD`，用打补丁
   的 JAR 构建绑定：
   ```bash
   cd "$WORK/ycsb-source"
   mvn -B -s "$WORK/maven-settings.xml" \
     -pl site.ycsb:rocksdb-binding -am clean package -DskipTests \
     -Drocksdb.version=6.26.1
   ```
   解包 `rocksdb/target/ycsb-rocksdb-binding-0.18.0-SNAPSHOT.tar.gz` 到
   `${PERF_WORK_DIR}/ycsb-dist` 后，要求 `bin/ycsb` 与
   `lib/rocksdbjni-6.26.1.jar` 存在，且该 JAR 与刚编译的补丁 JAR 逐字节一致
   （`cmp -s`）。
8. 写 `${RESULTS_DIR}/build_provenance.json` 与 `actual-version.txt`。

`$WORK` 为 `${PERF_WORK_DIR}`（默认
`/home/runner/boostkit-perf/rocksdb/local-<run-id>`）。

失败语义：补丁缺失、SHA-256 不一致、`git apply` 不适用、编译失败、aarch64 编译
日志缺少 SVE2 证据、版本不符、JAR 缺失、运行时探针失败、YCSB 构建或 JAR 比对
失败均返回 40；依赖安装、Maven 私有配置失败返回 30（JDK 11 不可用返回 40）；
路径/架构校验失败返回 20。任何失败都**不会**写 `build_variant.json`（该文件只由
`dispatch.sh` 在构建成功后统一写成 `variant=optimized` 的 JSON），也不会自动回退
到基础版。

## 生效检查

编译成功本身不算生效。脚本用“源码标记 + 编译日志 + 运行时探针”三层证据判断补丁
是否真的进入了本次构建产物。

**补丁标记**（`rocksdb_optimized_verify_patches_applied`，缺任一项返回 40）：

| 补丁 | 源码标记 |
|---|---|
| 0001 | `memtable/inlineskiplist.h` 中出现 `prfm pldl1keep` |
| 0002 | `util/crc32c.cc` 中出现 `HAVE_ARMCRC_SVE2`，且 `util/crc32c_p8c10.S` 已加入 `src.mk` |
| 0003 | `util/bloom_impl.h` 中出现 `sve2_available` |
| 0004 | `include/rocksdb/advanced_options.h` 中出现 `autumn_c` |
| 0005 | `table/block_based/hash_index_reader.cc` 中出现 `table_prefix_extractor` |

**SVE2 汇编被编进库**（仅 `EXPECTED_ARCH == aarch64`）：编译日志必须同时出现
`crc32c_p8c10.S` 和 `sve2-aes`，否则返回 40。它证明编译器接受了 SVE2 选项、
补丁的汇编目标确实进入 `librocksdbjni-linux64.so`。

**运行时探针**（`rocksdb_optimized_probe_runtime`）：从新 JAR 中解出
`librocksdbjni-linux64.so` 到 `${PERF_WORK_DIR}/optimized-probe/`，用 JDK 11
编译并运行 `RocksdbOptimizedProbe`——写入 2000 条 4 KiB 记录、
`setWaitForFlush(true)` 后 flush，按 97 步长抽样回读并逐字节比对，覆盖 WAL 与
SST 的 CRC32C 路径；输出 `rocksdb-optimized-probe: ok` 才继续安装 JAR。探针失败
返回 40，避免把加载即崩溃的库带进正式测试。

**SVE2 符号**：在解出的 `.so` 中查找 `crc32c_sve_vector_length_asm`；命中记为
`present`，读不到只记 `not-readable` 并告警（保留编译日志证据），不单独作为失败
条件。上述结论写入 `build_provenance.json` 的 `verification`：
`patch_markers`、`sve2_object_compiled`、`sve2_symbol_probe`、`runtime_probe`。

## 运行

Framework 与开发工作流把 `variant` 选为 `optimized`（默认 `base`）。`build`、
`start`、`test`、`stop` 四个阶段与基础版是同一套 `scripts/stages/` 函数；`test`
阶段在容器内通过 `scripts/results/run_ycsb.py` 执行与基础版完全相同的
load/预热/A–F 流程，不向 YCSB 传 `rocksdb.optionsfile`，也不改 workload 参数。

独立入口：

```bash
bash software/Database/rocksdb/rocksdb_test.sh \
  --version 6.26.1 \
  --variant optimized \
  --results-dir /home/runner/rocksdb-results/6.26.1/optimized
```

省略 `--results-dir` 时，调优版默认写入
`software/Database/rocksdb/results/6.26.1/optimized/<run-id>/`（基础版为
`results/6.26.1/<run-id>/`）；构建工作目录默认
`/home/runner/boostkit-perf/rocksdb/local-<run-id>`。

不要把 base 与 optimized 放进同一个结果目录：`build_variant.json` 与
`results.json` 都带变体字段，归档脚本 `framework/prepare_result_history.py`
会校验结果里记录的 `variant` 与请求一致。调优版结果不更新基础版
`baseline.json`：`update_baseline` 必须为 `false`，流水线在输入校验与归档前两处
都会拒绝 `variant=optimized` + `update_baseline=true`。

## 结果与比较口径

- 正式工作流（`variant=optimized`）把结果归档到
  `Database/rocksdb/6.26.1/optimized/<时间戳_Run ID>/<架构>/`；基础版仍在
  `Database/rocksdb/6.26.1/<时间戳_Run ID>/<架构>/`，两套历史互不覆盖。
- 只比较 **x86_64 optimized 与 aarch64 optimized**；不生成同架构 base→optimized
  前后对照（两变体结果分区存放、构建来源不同，直接相减没有统一口径）。
- 指标定义与主 [README.md](README.md) 完全相同：workload A–F 各取一次
  `[OVERALL], Throughput(ops/sec)`，单位 ops/sec，越大越好。`results.json` 中
  `source_name` 为 `<workload> throughput`，`group` 为 workload；加载与预热吞吐量
  只保留在 `ycsb_raw.log`，不计入成绩。
- 判定规则同基础版：任一阶段失败、YCSB 报告失败操作，或缺少唯一且为正数的吞吐量，
  测试即失败。
- 本文件不给出实测收益数字；调优效果以流水线归档的 `optimized` 结果为准。

## 与基础版的差异 / 不变项

差异只在构建与激活：

| 项 | 基础版 | 调优版 |
|---|---|---|
| 构建输入 | 上游 `v6.26.1` 原版 | 同一上游源码 + 五个 feature-patches |
| 编译命令 | `make rocksdbjava` | 相同命令，额外 `V=1`，日志写 `optimized-build.log` |
| aarch64 附加闸门 | 无 | SVE2 编译日志检查 + 运行时探针 + `build_provenance.json` |
| 构建阶段镜像 | `build_rocksdb_base` 内调用 `prepare_rocksdb_container_image` | 构建不调用；镜像由 `start` 阶段（`start.sh` 同样调用该函数）准备 |
| 结果位置 | `.../<version>/<run-id>/` | `.../<version>/optimized/<run-id>/` |

不变项（与基础版完全一致）：上游 RocksDB `v6.26.1`、YCSB 提交
`19e885f7cb780fdded0547853f7810a150554caf`、JDK 11、私有 Maven 仓库布局、
容器 2 CPU / 8 GiB / NUMA node 3 调度、1000 万条记录、预热 500 万次 × 2、
workload A–F 参数与线程数、正式测试 500 万次操作、解析器与指标。两个变体都不向
YCSB 传 `rocksdb.optionsfile`，都不改 YCSB 源码，也都不执行 `drop_caches`
或系统参数调优。

## 已知限制

- 补丁面向鲲鹏 aarch64：0001 使用 `prfm pldl1keep` 预取，0002/0003 使用 SVE2。
  0002/0003 在运行时通过 `HWCAP2` 位判断 SVE2，非 SVE2 CPU 自动回退原实现，不会
  产生非法指令；鲲鹏 950 具备 SVE2，正式测试会走到新路径。SVE2 编译日志闸门只在
  aarch64 执行，x86_64 构建没有这条闸门，相关收益不适用于 x86_64。
- 0003、0004 和 HashSearch 的加速效果依赖表选项。基础版 YCSB 使用默认
  `ColumnFamilyOptions`（无 BloomFilter、无 prefix extractor、`autumn_c=1.0`），
  这三个特性在正式测试中处于“已编译、负载未触发”状态。为保证两架构、两变体口径
  一致，调优版**不**向 YCSB 传 `rocksdb.optionsfile`，也不改 workload 参数。
- [GCC PGO 指南](https://gitcode.com/boostkit/rocksdb/blob/master/docs/zh/rocksdb_6.26.1_gcc_optimization_feature_guide.md)
  需要一次插桩编译和一轮 YCSB 采样，会改变构建耗时与采样口径，未纳入本调优版。
- 命中预置目录时来源提交记为 `preseeded`、`pinned_commit_verified` 为 `false`，
  此时只有五个补丁的 SHA-256 能证明输入一致。
- 调优版结果只能与同为 `optimized` 的结果比较，不能直接与基础版结果相减。
- 本文件不含两架构实测数据；补丁收益与 x86_64 上的构建/运行表现以流水线结果为准。

## 参考

- 基础版文档：[README.md](README.md)
- 上游 RocksDB `v6.26.1`：[facebook/rocksdb](https://github.com/facebook/rocksdb)
- 补丁来源：[boostkit/rocksdb 6.26.1 feature-patches](https://gitcode.com/boostkit/rocksdb/tree/master/src/rocksdb-6.26.1/feature-patches)
- 构建脚本：[`scripts/builders/optimized.sh`](scripts/builders/optimized.sh)、[`scripts/builders/dispatch.sh`](scripts/builders/dispatch.sh)、[`scripts/common.sh`](scripts/common.sh)
- YCSB：[brianfrankcooper/YCSB](https://github.com/brianfrankcooper/YCSB) 提交 `19e885f7cb780fdded0547853f7810a150554caf`
- GCC PGO 指南（未纳入）：[rocksdb_6.26.1_gcc_optimization_feature_guide.md](https://gitcode.com/boostkit/rocksdb/blob/master/docs/zh/rocksdb_6.26.1_gcc_optimization_feature_guide.md)
