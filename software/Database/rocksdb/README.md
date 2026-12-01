# RocksDB 6.26.1 性能测试

本用例在 x86_64、aarch64 的 openEuler 24.03 LTS SP4 宿主机上编译上游原版
RocksDB JNI 和 YCSB 绑定，在单个 2 CPU、8 GiB 的同版本 openEuler 容器内运行
YCSB。RocksDB 是嵌入式库，不启动独立服务；YCSB 与 RocksDB 在同一容器内执行。
两架构使用相同的数据准备流程和 workload A–F 参数，分别比较六项吞吐量。
软件入口为 `rocksdb_test.sh`；Framework 通过 `case.yaml` 分别调用构建、启动、
测试和停止脚本，独立入口也使用这些阶段函数。

正式与开发工作流提供 `base`、`optimized` 下拉选项，默认 `base`。基础版调用
`scripts/builders/base.sh` 构建上游原版；调优版调用
`scripts/builders/optimized.sh`，在上游 `v6.26.1` 上按顺序合入鲲鹏五特性补丁
（详见[调优版构建](#调优版构建鲲鹏五特性补丁)）。两个变体共用
`scripts/stages/` 下的启动、测试和停止脚本，测试命令、数据、指标与解析器完全一致。
私有路径和容器管理位于 `scripts/common.sh`，Maven 私有配置由
`scripts/write_maven_settings.py` 生成，YCSB 执行与结果解析位于 `scripts/results/`。

## 软件与测试工具

| 项目 | 来源与版本 | 安装位置 |
|---|---|---|
| RocksDB | [上游 RocksDB](https://github.com/facebook/rocksdb) 标签 `v6.26.1` | `${PERF_WORK_DIR}/rocksdb-source`，宿主机编译 JNI JAR |
| YCSB | [上游 YCSB](https://github.com/brianfrankcooper/YCSB) 提交 `19e885f7cb780fdded0547853f7810a150554caf`，构建版本 `0.18.0-SNAPSHOT` | `${PERF_WORK_DIR}/ycsb-source` 和 `ycsb-dist` |
| JDK | openEuler 软件源的 JDK 11 | 宿主机用于构建；容器内安装 Java 11 运行环境 |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`；缺失时下载到 `${PERF_WORK_DIR}`，校验 SHA-256 后 `docker load` |

Runner 需要可访问的 Docker daemon。缺失的宿主机依赖由脚本通过 `dnf` 安装；
普通 Runner 用户使用 `sudo -n dnf`。RocksDB、YCSB、JNI JAR、Maven 仓库和
数据库文件均位于 `/home/runner/boostkit-perf/rocksdb/<本次任务>/` 下，不覆盖
用户的 `~/.m2`，也不向系统目录安装 RocksDB。

## RocksDB 构建、容器部署与启动

`build_rocksdb` 在宿主机克隆并编译原版 RocksDB JNI，再把生成的
`rocksdbjni-6.26.1-linux64.jar` 安装到本次任务的私有 Maven 仓库。
随后从固定提交构建原版 YCSB RocksDB 绑定，并核对发行包中使用的 JNI JAR
与刚编译的文件完全一致。关键命令形态为：

```bash
git clone --branch v6.26.1 --depth 1 \
  https://github.com/facebook/rocksdb.git "$WORK/rocksdb-source"
cd "$WORK/rocksdb-source"
PORTABLE=1 DEBUG_LEVEL=0 make rocksdbjava -j"$(nproc)" \
  DISABLE_WARNING_AS_ERROR=1 DISABLE_JEMALLOC=1

mvn -B -s "$WORK/maven-settings.xml" install:install-file \
  -Dfile="$WORK/rocksdb-source/java/target/rocksdbjni-6.26.1-linux64.jar" \
  -DgroupId=org.rocksdb -DartifactId=rocksdbjni \
  -Dversion=6.26.1 -Dpackaging=jar -DgeneratePom=true

git clone --filter=blob:none https://github.com/brianfrankcooper/YCSB.git \
  "$WORK/ycsb-source"
git -C "$WORK/ycsb-source" checkout --detach \
  19e885f7cb780fdded0547853f7810a150554caf
cd "$WORK/ycsb-source"
mvn -B -s "$WORK/maven-settings.xml" \
  -pl site.ycsb:rocksdb-binding -am clean package -DskipTests \
  -Drocksdb.version=6.26.1
```

`MAVEN_OPTS` 指向 `$WORK/maven-repository`，所以 YCSB 使用本次构建的
RocksDB 6.26.1 JNI JAR。`$WORK` 为 `${PERF_WORK_DIR}`。构建产物不在容器内
重新编译，而是通过本次任务目录挂载供容器使用。

容器镜像按架构选取 `openEuler-docker.x86_64.tar.xz` 或
`openEuler-docker.aarch64.tar.xz`。脚本优先读取上表离线目录中的归档及同名
`.sha256sum`，缺失时从官方目录下载；校验 SHA-256、镜像架构和容器内的
openEuler 版本后使用。`ROCKSDB_IMAGE_ARCHIVE_DIR` 可指定其他离线归档目录。

`start` 阶段创建单个容器，CPU 总用量限制为 2，内存限制为 8 GiB。
容器可在 NUMA node 3 的所有可用 CPU 上调度，并从该节点分配内存；脚本要求
该节点至少有 2 个可用 CPU。CPU 编号由运行机器实时读取，不写死架构专用编号；
`ROCKSDB_NUMA_NODE` 可选择其他节点。容器名按架构和运行 ID 生成，
挂载本次任务目录及结果目录；正式测试启用 `PERF_PROXY` 时，还将宿主机
`/home/runner/software/anchors/` 中的代理 CA 证书只读挂载到容器的
`/etc/pki/ca-trust/source/anchors/`。`ROCKSDB_CA_ANCHORS_DIR` 可指定其他宿主机
证书目录；设置代理但目录不存在时，启动阶段直接失败。不使用 `--privileged`。
启动命令形态为：

```bash
docker run --detach --name "${ROCKSDB_CONTAINER_NAME}" \
  --label "boostkit.rocksdb.run-id=${PERF_RUN_ID}" \
  --cpus=2 --cpuset-cpus="${CPU_SET}" --cpuset-mems="${ROCKSDB_NUMA_NODE}" \
  --memory=8g --network=host --user "$(id -u):$(id -g)" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount "type=bind,source=/home/runner/software/anchors,target=/etc/pki/ca-trust/source/anchors,readonly" \
  "${ROCKSDB_CONTAINER_IMAGE}" sleep infinity
```

证书挂载参数仅在 `PERF_PROXY` 非空时加入；若结果目录已在工作目录内，脚本也不重复
挂载它。容器启动后，启用代理时先以 root 执行 `update-ca-trust extract`。随后在本任务
容器内注释 `/etc/yum.repos.d/openEuler.repo` 中以 `meta` 开头的地址，并将
`repo.openeuler.org` 替换为 `repo.huaweicloud.com/openeuler`。最后通过 `dnf`
安装 Java 11、Python 3 和 RocksDB/JNI 运行库，并校验运行环境。容器内的
`dnf` 在启用代理时使用 `--setopt=proxy=${PERF_PROXY}`；这些证书和软件源操作
都不修改宿主机配置。

## 调优版构建（鲲鹏五特性补丁）

调优版与基础版的唯一差别是构建输入：在同一个上游 `v6.26.1` 源码副本上按顺序应用
[boostkit/rocksdb 的 6.26.1 feature-patches](https://gitcode.com/boostkit/rocksdb/tree/master/src/rocksdb-6.26.1/feature-patches)，
之后仍使用基础版相同的 `make rocksdbjava` 命令编译。测试命令、YCSB 版本、数据规模、
预热、指标和解析器都不变，因此两个变体的结果口径可以直接比较。

| 顺序 | 补丁 | SHA-256 | 作用 |
|---|---|---|---|
| 1 | `0001_prefetch_opt.patch` | `870ad9f673b8f5a96dd2cc0d5a31211a5984de9317b7676852522e4acf6fbc4a` | aarch64 `prfm pldl1keep` 预取 InlineSkipList 与 Block 读路径 |
| 2 | `0002_crc32c_opt.patch` | `235438978773216e17ea62f39b0e07824ea4e2df1e69466a465d433965b72030` | SVE2 CRC32C 汇编，≥1 KiB 数据走 SVE2 路径 |
| 3 | `0003_bloomfilter_opt.patch` | `9511b4ce4d7528f8e671d8dcd5540af619763db5ea36c4e97d43589c9c047f34` | BloomFilter 探测位置 SVE2 向量化 |
| 4 | `0004_dynamic_capacity_opt.patch` | `d0167b84af4e850afb236cbe995f5d1a53dc4816c71037db1c9644aa90b34dd5` | 新增 `autumn_c` 选项，动态调整层间容量比 |
| 5 | `0005_fix_hashsearch_problem.patch` | `f1f0bd2e3dd0b90719dae957bde140900b50652daa3ca02dc80e5db0493eb2e9` | HashSearch 前缀配置匹配、元数据加载与 block 解析优化 |

补丁获取顺序为：预置目录
`/home/runner/software/rocksdb/rocksdb-6.26.1-feature-patches/`（可用
`ROCKSDB_OPTIMIZATION_OFFLINE_DIR` 指定其他父目录）→ 稀疏克隆
`https://gitcode.com/boostkit/rocksdb.git` 并固定提交
`b849747f2cd865fe86ac7591170d8ab750b634d2`。固定提交不在浅克隆中时会显式
`git fetch` 该提交；仍然拿不到时回退到分支 tip，并逐个补丁按上表 SHA-256 校验内容，
校验不一致直接构建失败，不会带病继续。每个补丁先 `git apply --check` 再应用，
随后用源码标记逐项确认确实生效：

| 补丁 | 生效标记 |
|---|---|
| 0001 | `memtable/inlineskiplist.h` 中出现 `prfm pldl1keep` |
| 0002 | `util/crc32c.cc` 中出现 `HAVE_ARMCRC_SVE2`，且 `util/crc32c_p8c10.S` 已加入 `src.mk` |
| 0003 | `util/bloom_impl.h` 中出现 `sve2_available` |
| 0004 | `include/rocksdb/advanced_options.h` 中出现 `autumn_c` |
| 0005 | `table/block_based/hash_index_reader.cc` 中出现 `table_prefix_extractor` |

构建命令与基础版一致，只额外打开 `V=1`，把完整编译命令行写入
`${RESULTS_DIR}/optimized-build.log`：

```bash
cd "$WORK/rocksdb-source"
PORTABLE=1 DEBUG_LEVEL=0 make rocksdbjava -j"$(nproc)" V=1 \
  DISABLE_WARNING_AS_ERROR=1 DISABLE_JEMALLOC=1
```

`$WORK` 为 `${PERF_WORK_DIR}`。aarch64 上构建器会检查日志中同时出现
`crc32c_p8c10.S` 和 `sve2-aes`：说明编译器接受 SVE2 选项、补丁的汇编目标确实
被编进 `librocksdbjni-linux64.so`，否则构建失败。随后执行运行时探针：从新 JAR
中解出 `librocksdbjni-linux64.so`，用 JDK 11 编译并运行 `RocksdbOptimizedProbe`，
写入/回读 2000 条 4 KiB 记录并 flush，覆盖 WAL 与 SST 的 CRC32C 路径；探针通过
才继续安装 JAR、构建 YCSB 绑定，避免把加载即崩溃的库带进正式测试。

调优来源、请求/实际提交、补丁清单与 SHA-256、编译器版本和探针结果写入
`${RESULTS_DIR}/build_provenance.json`。`build_variant.json` 仍由
`dispatch.sh` 统一写成 `{"variant":"optimized",...}`。

调优版的启用边界需要说明：

- 0002 和 0003 在运行时通过 `HWCAP2` 位判断 SVE2，非 SVE2 CPU 自动回退到原实现，
  不会产生非法指令；鲲鹏 950 具备 SVE2，正式测试会走到新路径。
- 0003、0004 和 HashSearch 的加速效果依赖表选项。基础版 YCSB 使用默认
  `ColumnFamilyOptions`（无 BloomFilter、无 prefix extractor、`autumn_c=1.0`），
  这三个特性在正式测试中处于"已编译、负载未触发"状态。为保证两架构、两变体口径
  一致，调优版**不**向 YCSB 传 `rocksdb.optionsfile`，也不改 workload 参数。
- [GCC PGO 指南](https://gitcode.com/boostkit/rocksdb/blob/master/docs/zh/rocksdb_6.26.1_gcc_optimization_feature_guide.md)
  需要一次插桩编译和一轮 YCSB 采样，会改变构建耗时与采样口径，未纳入本调优版。

调优版单独运行：

```bash
bash software/Database/rocksdb/rocksdb_test.sh \
  --version 6.26.1 \
  --variant optimized \
  --results-dir /home/runner/rocksdb-results/6.26.1/optimized
```

## 数据与运行顺序

数据库和快照分别位于 `$WORK/data/workload_data` 和
`$WORK/data/warmup_workload_data`。全部数据留在 Runner 的持久磁盘，不使用
`/tmp` 存放数据库。`test` 阶段在容器内调用原版 YCSB，按以下顺序执行：

| 阶段 | YCSB 用例 | 线程数 | 用途 |
|---|---|---:|---|
| 加载 | `load rocksdb -P workloads/workloada` | 5 | 建立 1,000 万条记录 |
| 预热 1 | `run rocksdb -P workloads/workloadc` | 3 | 只读预热 500 万次，随后复制数据库快照 |
| 恢复与预热 2 | 恢复快照，再运行 `workloadc` | 3 | 只读预热 500 万次，准备正式测试 |
| 正式 A | `run rocksdb -P workloads/workloada` | 5 | 读写混合 |
| 正式 B | `run rocksdb -P workloads/workloadb` | 5 | 以读取为主的读写混合 |
| 正式 C | `run rocksdb -P workloads/workloadc` | 5 | 只读 |
| 正式 D | `run rocksdb -P workloads/workloadd` | 5 | 读最新记录与插入 |
| 正式 E | `run rocksdb -P workloads/workloade` | 5 | 范围扫描与插入 |
| 正式 F | `run rocksdb -P workloads/workloadf` | 5 | 读—改—写 |

各次 YCSB 调用都传入相同的数据量和字段参数：

```bash
-s -p rocksdb.dir="$WORK/data/workload_data" \
  -p recordcount=10000000 -p operationcount=5000000 \
  -p fieldlength=256 -p fieldcount=1
```

不设置 `target`，即不限制请求速率。YCSB 使用原版 RocksDB binding 的默认
初始化逻辑，不传入 `rocksdb.optionsfile`，不打优化补丁、不改 YCSB 源码，
也不执行 `drop_caches` 或系统参数调优。两架构使用相同的容器资源限制和用例参数。
六项正式测试各执行 500 万次操作，按 A–F 顺序运行，不在场景之间恢复快照。
测试作业上限为 24 小时；实际耗时需在两台 Runner 上验证。

## 指标与产物

正式 workload A–F 各取一次 YCSB 的 `[OVERALL], Throughput(ops/sec)`：

| 场景 | 指标来源 | 单位 | 方向 |
|---|---|---|---|
| workload A | `[OVERALL], Throughput(ops/sec)` | ops/sec | 越大越好 |
| workload B | `[OVERALL], Throughput(ops/sec)` | ops/sec | 越大越好 |
| workload C | `[OVERALL], Throughput(ops/sec)` | ops/sec | 越大越好 |
| workload D | `[OVERALL], Throughput(ops/sec)` | ops/sec | 越大越好 |
| workload E | `[OVERALL], Throughput(ops/sec)` | ops/sec | 越大越好 |
| workload F | `[OVERALL], Throughput(ops/sec)` | ops/sec | 越大越好 |

加载和预热吞吐量仅保留在 `ycsb_raw.log`，不计入成绩。`results.json` 保存
六项正式指标、负载参数、容器规格及运行环境信息。任一阶段失败、YCSB 报告失败
操作，或缺少唯一且为正数的吞吐量，测试即失败。

脱离 Workflow 执行完整流程：

```bash
bash software/Database/rocksdb/rocksdb_test.sh \
  --version 6.26.1 \
  --variant base \
  --results-dir /home/runner/rocksdb-results/6.26.1
```

`stop` 阶段停止并删除带有本次运行 ID 标签的容器，再清理本次任务的数据目录；
独立运行默认还清理构建工作目录，需要排障时可加 `--keep-workdir`。
正式工作流中，调优版结果归档到
`Database/rocksdb/6.26.1/optimized/<时间戳_Run ID>/`，不更新基础版的
`baseline.json`。
