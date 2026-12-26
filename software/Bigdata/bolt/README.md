# bolt 1.0.0-SNAPSHOT：Spark 3.5.2 单机 TPC-DS 容器适配

本适配参考 `大数据单机环境部署+tpcds+bolt.docx`，原文 SHA-256 见 profile.json，组件章节摘录见 reference/document-excerpt.txt。当前交付仅代码和 PR：**未运行 Action、未在服务器执行，未获得性能指标**。

## Bolt 源码编译（本轮新增验证）

本轮把 Bolt 的获取方式从"只解压预编译包"扩展为"从上游源码编译"：

- 构建阶段在任务容器内执行 [scripts/build_native.sh](scripts/build_native.sh)：按容器架构安装 Clang 22（LLVM 22.1.8 官方二进制：aarch64 用 ARM64、x86_64 用 X64）、Conan 2、cmake/ninja，克隆 `https://github.com/bytedance/bolt.git`（上游默认分支是 `main`，仓库没有 `master`；可在 profile.json 的 `source.ref` 调整），再执行 `make conan_build BUILD_TYPE=Release CONAN_OPTIONS="-o bolt/*:spark_compatible=True -o bolt/*:enable_jit=False"`。
- 关闭 JIT 是为了不额外拉取 llvm-core 依赖；Spark 兼容模式保持打开。
- 产物与证据写入 `bolt-source-build.json`（仓库、commit、Clang/Conan 版本、起止时间、原生库列表）。
- 本轮 TPC-DS 仍使用 assets.json 固定的 Gluten 包：Spark 需要 Gluten jar + libgluten.so，只换 Bolt 原生库无法被 Spark 加载；把 TPC-DS 切到源码产物（bolt master + apache/gluten main）是后续步骤。
- 首次构建会从源码编译 Folly/Arrow 等依赖，耗时可达数小时；失败时保留 `bolt-source-build.log` 供定位。

## 固定负载及版本

- openEuler 24.03 LTS-SP4；基础栈沿用 [Spark 手册](../spark/README.md)：OpenJDK 8u252-b09、ZooKeeper 3.4.6、Hadoop 3.2.0、Tez 0.10.0、Hive 3.1.0、MySQL JDBC 5.1.49；MariaDB 记录发行源实际版本。
- Spark 固定 3.5.2；本组件固定 1.0.0-SNAPSHOT。依赖来源、固定校验值见 [assets.json](assets.json)，不会下载 latest 或替换旧 Spark。
- 默认 **SF100**。按本轮要求从原文生成示例 SF10000 缩小为 SF100；查询库名和迁移目标随规模同步变化。实际源库为 `tpcds_bin_partitioned_decimal_orc_100`，不能将 decimal schema 称为 varchar。
- 24 张 ORC 表；冻结基础附件全部 103 个 SQL 文件（99 模板及四组 a/b），沿用 Spark 的 queries.sha256.json；执行时剔除 q32、q49、q92（q49 会触发 Spark 的 ORC decimal reader 崩溃），自然顺序串行执行实际 100 个查询，1 轮预热 + 3 轮测量，共 400 次 SQL 文件执行。
- driver 8 核/20G；申请 200 个 executor，每个 8 核/23g；YARN 64 vcore/371200MB。其他参数完整列于 [profile.json](profile.json)，不自动缩减。

## 准备与执行（当前不要启动）

本次只执行本地静态和单元检查，以下命令留待另行授权后在 **Linux aarch64 / x86_64** 使用。两个架构各自固定自己的 Gluten/Bolt 包与 Clang 工具链，运行时按容器架构选择；不会把 ARM 包用到 x86 上。

1. 安装宿主 Docker、Python 3.9+、curl、GNU coreutils、Bash 4+；不得替换宿主 Java/Hadoop/Hive。
2. 按 [本地依赖（离线预置）](#本地依赖离线预置) 把离线文件放到 `/home/runner/software/bolt/packages` 与 `/home/runner/software/spark/packages`（Spark 公共包），或通过 `PERF_ASSET_DIR` / `PERF_SPARK_PACKAGES` 指向同样布局的只读来源目录。具备公开地址的资产（两个架构的 `bolt_*.zip`、Clang、tzdata/tzcode、Spark 公共包）自动下载并核验；无公开地址的资产（`conan-sources/`、`native/libhdfs.so.0.0.0`）必须提前预置。runner 上的 `/home/runner/software` 会以只读方式挂进构建容器，因此预置文件在容器内同样可见，构建会直接复用并按固定 sha256 校验，不再重复下载。
3. 原始附件来源为当前任务提供的 `大数据/` 目录；不要提交 JAR/so 或 SF100 数据到 Git。离线文件并非可选项：逐文件清单、预置命令、校验脚本见[本地依赖（离线预置）](#本地依赖离线预置)与[Spark 侧离线包](#spark-侧离线包)。
4. CPU/内存预检仍要求 ≥64 可用 CPU、≥416GiB 可用内存。磁盘仅记录工作目录和结果目录所在文件系统的剩余空间，不设置最低容量、不因空间偏少拦截。实际写入出现磁盘不足时本阶段失败，停止后续测试并尽力保留已有日志和清理资源。

```bash
export PERF_ASSET_DIR=/home/runner/software/bolt/packages
bash software/Bigdata/bolt/bolt_test.sh \
  --version 1.0.0-SNAPSHOT --variant base \
  --results-dir /home/runner/boostkit-results/bolt/run-001
```

独立入口设置 24 小时总超时；单查询 30 分钟，超时、失败、样本不足即停止。只创建本任务私有容器与网络，服务数据在 `/home/runner/boostkit-perf/bolt/` 内；结果必须在工作目录外。终止与正常退出均收集证据、停止并删除容器和网络；工作目录清理后保留结果目录。

## 本地依赖（离线预置）

流水线失败常因缺少离线依赖，因此所有依赖获取都遵循同一顺序：**先确认本地是否已有
依赖，没有才下载**。两个目录是只读输入，脚本只读不写（校验通过的文件复制到
`${PERF_WORK_DIR}/downloads` 或本次的 Conan 缓存）：

| 目录 | 内容 | 覆盖方式 |
|---|---|---|
| `/home/runner/software/bolt/packages` | 本组件离线包（LLVM、Conan 源码、libhdfs、tzdata/tzcode、`bolt_arm.zip`） | `PERF_ASSET_DIR`，默认值已写入脚本 |
| `/home/runner/software/spark/packages` | Spark 侧公共包（Spark/Hadoop/Hive/Tez/ZooKeeper/JDBC/JDK/TPC-DS） | `PERF_SPARK_PACKAGES`，默认 `/home/runner/software/spark/packages` |

判定与失败约定：

1. **本地命中**：文件存在，且按该资产既有算法（sha256 / sha512 / sha1，逐字一致）校验通过；
   直接使用，不联网。日志：`[deps] using pre-downloaded <name> from <path>`。
2. **本地缺失**：下载到 `${PERF_WORK_DIR}/downloads`（Conan 用 `PERF_WORK_DIR/conan-home`），
   校验后使用。日志：`[deps] downloading <name> from <url>`。
3. **本地存在但摘要不符**：打印带绝对路径与期望摘要的 `[deps] WARNING`，回落到下载；
   不静默使用错误内容，也不改写共享目录。
4. **下载或校验仍失败**：退出码 **30**，`[deps] ERROR` 给出"应预置的绝对路径 + 期望摘要"，
   例如 `stage a verified copy at /home/runner/software/spark/packages/<file> with sha256 <digest>`。

目录一次建好，之后可设为只读（`sudo chmod -R a-w`）。在 121.37.54.42 上预置的示例
（以 Spark 公共包的 Hadoop 为例；其余文件同理，算法换成对应 `sha512sum` / `sha1sum`）：

```bash
sudo install -d -m 0755 /home/runner/software/bolt/packages /home/runner/software/spark/packages
sudo curl -fSL --retry 3 --connect-timeout 20 \
  -o /home/runner/software/spark/packages/hadoop-3.2.0.tar.gz \
  https://archive.apache.org/dist/hadoop/common/hadoop-3.2.0/hadoop-3.2.0.tar.gz
echo "226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64  /home/runner/software/spark/packages/hadoop-3.2.0.tar.gz" \
  | sudo sha256sum -c -
```

本组件离线包（`/home/runner/software/bolt/packages`，按架构各取所需）：

| 文件 | 架构 | 来源 | 校验 |
|---|---|---|---|
| `llvm/LLVM-22.1.8-Linux-ARM64.tar.xz` | aarch64 | [llvm-project releases](https://github.com/llvm/llvm-project/releases/download/llvmorg-22.1.8/LLVM-22.1.8-Linux-ARM64.tar.xz) | sha256 `805efad2bb91cb4967fa569e0881d10c0f69c04461cf671cccbae19f547acc34` |
| `llvm/LLVM-22.1.8-Linux-X64.tar.xz` | x86_64 | [llvm-project releases](https://github.com/llvm/llvm-project/releases/download/llvmorg-22.1.8/LLVM-22.1.8-Linux-X64.tar.xz) | sha256 `df0e1ecf16caf3489a272a5eea4eec9b0d82878f6477fa309504f918a0006384` |
| `conan-sources/<sha256>` | 两架构共用 | 成功构建后 `scripts/export_conan_sources.sh <conan-home> <dest>` 导出；文件名即 Conan 期望的源包 sha256（源码包与架构无关） | 文件名与内容 sha256 一致 |
| `native/libhdfs.so.0.0.0` | 两架构共用 | openEuler `libhdfs` RPM（`/usr/lib64/libhdfs.so.0.0.0`，各架构自装）或自建 Hadoop 的 `lib/native` | 仅检查存在性 |
| `bolt_arm.zip` | aarch64 | [gitcode bolt release](https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases/download/bolt/bolt_arm.zip) | sha256 `5e960a81a86ed3fc365e5d518b2248fc97edff984f67dbad60972533fab4c349` |
| `bolt_x86.zip` | x86_64 | [gitcode bolt release](https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases/download/bolt/bolt_x86.zip) | sha256 `9963daef76b8597236b1808c2fc19908f77484e924edcfe8c5df89764febd168` |
| `tzdata2025b.tar.gz` | 两架构共用 | [IANA](https://ftp.iana.org/tz/releases/tzdata2025b.tar.gz) | sha256 `11810413345fc7805017e27ea9fa4885fd74cd61b2911711ad038f5d28d71474` |
| `tzcode2025b.tar.gz` | 两架构共用 | [IANA](https://ftp.iana.org/tz/releases/tzcode2025b.tar.gz) | sha256 `05f8fedb3525ee70d49c87d3fae78a8a0dbae4fe87aa565c65cda9948ae135ec` |

`assets.json` 的 `bundle` 按架构分组（`aarch64` / `x86_64`），运行时按容器架构取包并校验，缺项直接失败，不会跨架构替换。

`scripts/build_native.sh` 另外优先使用 `${PERF_ASSET_DIR}/conan-center-index.git`（裸仓库，或含
`.git` 的目录）：存在且含目标 ref 时用 `file://` 本地克隆替代上游 GitHub 克隆，否则保留原在线行为。
必须走 `file://`——纯本地路径克隆会硬链接对象，后面的 libiberty 补丁会写穿只读资产目录。

批量核对（无网机器上先跑这一条；退出码 0 表示全部就绪，1 表示仍有缺失/不符）：

```bash
python3 software/Bigdata/bolt/scripts/check_offline_assets.py                # 本机架构
python3 software/Bigdata/bolt/scripts/check_offline_assets.py --arch x86_64  # 只检查 x86_64 需要的文件
python3 software/Bigdata/bolt/scripts/check_offline_assets.py --json         # CI 消费
```

脚本逐个打印 `ok / missing / mismatch / skipped`，每个问题附一行 `[deps] fix: stage …（绝对路径，期望摘要，来源 URL）`。
路径可用 `--asset-dir` / `--spark-packages` 或 `PERF_ASSET_DIR` / `PERF_SPARK_PACKAGES` 覆盖。

### Spark 侧离线包

Spark 侧公共包位于 `/home/runner/software/spark/packages`（`PERF_SPARK_PACKAGES` 可改），
由 `spark/scripts/assets.py` 的 `SOURCES` / `ARCH_SOURCES` 固定来源与摘要；命中时打印
`[deps] using pre-downloaded <name> from <path>`，不联网。Bolt 适配只用 aarch64 行，
x86_64 行供 Spark 公共包的其他适配使用。

| 文件 | 架构 | 来源 | 校验 |
|---|---|---|---|
| `spark-3.5.2-bin-hadoop3.tgz` | 公共 | [archive.apache.org spark 3.5.2](https://archive.apache.org/dist/spark/spark-3.5.2/spark-3.5.2-bin-hadoop3.tgz) | sha512 `ae243483c2d07dc0feade02ac681956e9577e22935e32bb4ffca4fce02243682ca71dadeff9e6566153e132b0a71c518ded2dc58d08a124679843bffd3237539` |
| `hadoop-3.2.0.tar.gz` | 公共 | [archive.apache.org hadoop 3.2.0](https://archive.apache.org/dist/hadoop/common/hadoop-3.2.0/hadoop-3.2.0.tar.gz) | sha256 `226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64` |
| `apache-hive-3.1.0-bin.tar.gz` | 公共 | [archive.apache.org hive 3.1.0](https://archive.apache.org/dist/hive/hive-3.1.0/apache-hive-3.1.0-bin.tar.gz) | sha256 `f90b5988d4d81dafa97fa3059cfbb89ac6c8c1015b34b20f1e72902ddbb9927e` |
| `apache-tez-0.10.0-bin.tar.gz` | 公共 | [archive.apache.org tez 0.10.0](https://archive.apache.org/dist/tez/0.10.0/apache-tez-0.10.0-bin.tar.gz) | sha512 `bfdd65d031bf92b078237e6653c3a918eec18641981b17461c7d1faeefcfae9c84ab3bee64622bc15f1e5c647e292e3aa0df004fd6da2cf1f85caad91b94755e` |
| `zookeeper-3.4.6.tar.gz` | 公共 | [archive.apache.org zookeeper 3.4.6](https://archive.apache.org/dist/zookeeper/zookeeper-3.4.6/zookeeper-3.4.6.tar.gz) | sha1 `2a9e53f5990dfe0965834a525fbcad226bf93474` |
| `mysql-connector-java-5.1.49.jar` | 公共 | [Maven Central](https://repo.maven.apache.org/maven2/mysql/mysql-connector-java/5.1.49/mysql-connector-java-5.1.49.jar) | sha1 `cf76d2e4c9c3782a85c15c87bec5772b34ffd0e5` |
| `OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz` | aarch64 | [AdoptOpenJDK jdk8u252-b09](https://github.com/AdoptOpenJDK/openjdk8-binaries/releases/download/jdk8u252-b09/OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz) | sha256 `536bf397d98174b376da9ed49d2f659d65c7310318d8211444f4b7ba7c15e453` |
| `OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz` | x86_64 | [AdoptOpenJDK jdk8u252-b09](https://github.com/AdoptOpenJDK/openjdk8-binaries/releases/download/jdk8u252-b09/OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz) | sha256 `2b59b5282ff32bce7abba8ad6b9fde34c15a98f949ad8ae43e789bbd78fc8862` |
| `hive-testbench-hdp3-arm.zip` | aarch64 | [gitcode tpcds release](https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases/download/tpcds/hive-testbench-hdp3-arm.zip) | sha256 `11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de` |
| `hive-testbench-hdp3-x86.zip` | x86_64 | [gitcode tpcds release](https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases/download/tpcds/hive-testbench-hdp3-x86.zip) | sha256 `7248c0f9d3d4dfe8435cd6e8137c2023ed8008dcf9bc2d55ff7f2427699b81ee` |

ZooKeeper 3.4.6 与 JDBC 5.1.49 的上游只发布 SHA-1，沿用原校验算法、不改写摘要。
把文件放齐后，用上面的 `check_offline_assets.py` 一次性核对两个目录。

如需连已编译的 Conan 依赖包一起复用，把 `BOLT_CONAN_HOME` 指向 runner 上的持久目录；
默认仍在本次工作目录内，随工作目录清理。预置文件只影响构建耗时，不改变任何测量口径。

## 文档差异与组件核验

Gluten 版本来自文档指定快照 JAR，并非声称 Bolt 内核有独立 1.0.0 正式版本。仅 Spark driver、AM、executor 使用随包 JDK 17.0.16，Hadoop/Hive/Tez 仍使用 JDK 8。IANA 2025b 只在容器安装。保留 `fs.defaultFS=file:///`，但仓库及 Metastore 已生成的数据位置使用完整 HDFS URI，避免读成本地路径。

服务原来的宿主绝对路径映射至私有目录，不修改宿主防火墙、主机名、系统 Java 或服务。配置里的 `server1` 仅用于容器内部；不发布宿主端口，不设置额外 CPU、内存或 NUMA 限额。资源不足不会自动回退。请求资源和 YARN 实际分配数分别记录。

## 结果与指标

- `benchmark_bolt.json`：100 项 SQL 耗时三轮中位数，单位秒，越低越好；不是官方 TPC-DS 分数。
- `timings.jsonl`：全部执行命令、轮次、退出码、SQL 原始耗时、墙钟时间、行数和分配采样。安装、数据生成与迁移耗时不混入指标。
- `versions.json`、`sources.json`、`extension-sources.json`、`extension-installed.json`：实际版本、来源、摘要、已安装 JAR 和原生库清单。
- `preflight.json`：启动时的剩余磁盘信息；`disk-usage.jsonl`：安装、启动/生成/迁移、查询和收集阶段每 10 秒采样，以及阶段结束采样。数据是文件系统整体占用，可能包含其他进程，不等同于本组件数据大小；不会按采样值强制停止。
- `dataset.json`、`ddl/`、`table-counts/`、`data-files.log`；湖表另含 migration/ 和 migration-validation/。
- `effective-config/`、`services/`、`spark-events/` 与逐查询日志；不会归档完整数据集。
- 独立入口另输出 results.json、status.json、report.md。框架入口沿用仓库通用报告合同。

## 故障排查与验证边界

原生计划自检：Gluten 的列式规则按 AQE 阶段注入，开着 `spark.sql.adaptive.enabled=true` 时 `EXPLAIN FORMATTED` 打出来的仍是 vanilla 计划，但执行确实走 Bolt。引擎自检因此对这条冒烟查询单独关闭 AQE（`--conf spark.sql.adaptive.enabled=false`），让打印出的计划能作为原生证据；参与计时的查询仍按文档保持 AQE 开启。

YARN staging 时间戳：`spark.yarn.stagingDir` 固定为 `hdfs://server1:9000/tmp/.sparkStaging`（`/tmp` 在启动阶段已被 chmod 1777）。Spark 客户端按文档使用随包 JDK 17，而 YARN NodeManager 使用文档固定的 OpenJDK 8u252，后者 `java.io.File.lastModified()` 只有秒级精度；staging 留在本地 `file://` 时 `FSDownload.verifyAndCopy` 会因毫秒/秒差异报 `Resource ... changed on src filesystem`，AM 以 -1000 退出。staging 放到 HDFS 后时间戳由 NameNode 统一给出，与客户端和 NM 的 JDK 精度无关。

失败现场留档：driver/executor 的 JVM 崩溃日志（`-XX:ErrorFile`）与最近几个 YARN 容器的 `stderr` 会收集到 `results/diagnostics/`，native abort（如 `exit 134`）可直接看 `hs_err_*.log`，不用再从现象反推。

校验失败：按清单重新取得**同一构建**，不要改摘要绕过。native architecture/ldd 失败：核对 ARM 原生依赖与容器 ABI，不换成旧包或静默关闭插件。Hive 客户端冲突：检查 Spark 显式 Hive 3.1.0 隔离依赖。迁移行数或格式不符：查看逐表 DDL/计数，不继续查询。缺原生计划或 Celeborn 证据：视为失败，不能把原生 Spark 结果记为组件成绩。

本地检查：Shell/Python 静态检查、框架目录与矩阵、资源配置、校验失败、迁移缺表/行数变化、结果缺计时/样本不足和容器所有权清理测试。macOS 不执行 Linux Docker 服务链路；完整 ARM 安装、ABI、数据生成与 400 次查询仍待以后授权验证。

## 上游参考

- [Spark 3.5.2 配置](https://spark.apache.org/docs/3.5.2/configuration.html)
- [OmniOperatorDebugAgent 发行包](https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases)
- [Celeborn 0.5.3 发行归档](https://archive.apache.org/dist/celeborn/celeborn-0.5.3/)
- [Gluten 1.3.0 Celeborn 管理器源码](https://github.com/apache/incubator-gluten/blob/v1.3.0/gluten-celeborn/src-celeborn/main/java/org/apache/spark/shuffle/gluten/celeborn/CelebornShuffleManager.java)
- [Hudi 0.15.0 文档](https://hudi.apache.org/docs/0.15.0/overview/)、[Iceberg 1.5.0 Spark 配置](https://iceberg.apache.org/docs/1.5.0/spark-configuration/)

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`48990656162-1`（结果目录时间 2026-12-13 04:59:43 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/48990656162（attempt 1）
- 版本记录时间：`2026-12-12T15:46:27Z`
- 版本：请求 `1.0.0-SNAPSHOT` / 实际 `1.0.0-SNAPSHOT`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：hive_testbench tpcds release 2026-10-15
- 数据出处：`normalized_result.json`（results 分支 performance-results：Bigdata/bolt/1.0.0-SNAPSHOT/2026-12-13-04-59-43_48990656162-1/aarch64/normalized_result.json）

指标总数：100 项（全部列出，无截断）

#### TPC-DS SF100 / bolt / ORC

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q1/query_time | 5.254 | s | 越小越好 |
| q2/query_time | 7.16 | s | 越小越好 |
| q3/query_time | 4.843 | s | 越小越好 |
| q4/query_time | 22.731 | s | 越小越好 |
| q5/query_time | 8.613 | s | 越小越好 |
| q6/query_time | 5.875 | s | 越小越好 |
| q7/query_time | 5.856 | s | 越小越好 |
| q8/query_time | 5.952 | s | 越小越好 |
| q9/query_time | 7.505 | s | 越小越好 |
| q10/query_time | 6.574 | s | 越小越好 |
| q11/query_time | 16.295 | s | 越小越好 |
| q12/query_time | 5.133 | s | 越小越好 |
| q13/query_time | 5.591 | s | 越小越好 |
| q14a/query_time | 12.281 | s | 越小越好 |
| q14b/query_time | 11.286 | s | 越小越好 |
| q15/query_time | 5.479 | s | 越小越好 |
| q16/query_time | 9.57 | s | 越小越好 |
| q17/query_time | 6.967 | s | 越小越好 |
| q18/query_time | 6.73 | s | 越小越好 |
| q19/query_time | 6.108 | s | 越小越好 |
| q20/query_time | 5.287 | s | 越小越好 |
| q21/query_time | 4.978 | s | 越小越好 |
| q22/query_time | 7.599 | s | 越小越好 |
| q23a/query_time | 12.851 | s | 越小越好 |
| q23b/query_time | 13.467 | s | 越小越好 |
| q24a/query_time | 9.181 | s | 越小越好 |
| q24b/query_time | 9.288 | s | 越小越好 |
| q25/query_time | 7.493 | s | 越小越好 |
| q26/query_time | 5.534 | s | 越小越好 |
| q27/query_time | 5.498 | s | 越小越好 |
| q28/query_time | 6.345 | s | 越小越好 |
| q29/query_time | 7.705 | s | 越小越好 |
| q30/query_time | 7.015 | s | 越小越好 |
| q31/query_time | 8.782 | s | 越小越好 |
| q33/query_time | 6.414 | s | 越小越好 |
| q34/query_time | 6.238 | s | 越小越好 |
| q35/query_time | 6.657 | s | 越小越好 |
| q36/query_time | 5.637 | s | 越小越好 |
| q37/query_time | 4.779 | s | 越小越好 |
| q38/query_time | 9.859 | s | 越小越好 |
| q39a/query_time | 6.296 | s | 越小越好 |
| q39b/query_time | 5.709 | s | 越小越好 |
| q40/query_time | 5.903 | s | 越小越好 |
| q41/query_time | 5.124 | s | 越小越好 |
| q42/query_time | 4.832 | s | 越小越好 |
| q43/query_time | 5.327 | s | 越小越好 |
| q44/query_time | 4.824 | s | 越小越好 |
| q45/query_time | 5.873 | s | 越小越好 |
| q46/query_time | 6.442 | s | 越小越好 |
| q47/query_time | 7.372 | s | 越小越好 |
| q48/query_time | 5.814 | s | 越小越好 |
| q50/query_time | 6.885 | s | 越小越好 |
| q51/query_time | 7.137 | s | 越小越好 |
| q52/query_time | 4.753 | s | 越小越好 |
| q53/query_time | 5.526 | s | 越小越好 |
| q54/query_time | 7.45 | s | 越小越好 |
| q55/query_time | 4.544 | s | 越小越好 |
| q56/query_time | 6.291 | s | 越小越好 |
| q57/query_time | 6.826 | s | 越小越好 |
| q58/query_time | 6.354 | s | 越小越好 |
| q59/query_time | 6.696 | s | 越小越好 |
| q60/query_time | 6.578 | s | 越小越好 |
| q61/query_time | 7.207 | s | 越小越好 |
| q62/query_time | 5.173 | s | 越小越好 |
| q63/query_time | 5.082 | s | 越小越好 |
| q64/query_time | 19.337 | s | 越小越好 |
| q65/query_time | 6.876 | s | 越小越好 |
| q66/query_time | 6.248 | s | 越小越好 |
| q67/query_time | 16.592 | s | 越小越好 |
| q68/query_time | 6.412 | s | 越小越好 |
| q69/query_time | 6.431 | s | 越小越好 |
| q70/query_time | 7.045 | s | 越小越好 |
| q71/query_time | 6.379 | s | 越小越好 |
| q72/query_time | 120.455 | s | 越小越好 |
| q73/query_time | 5.794 | s | 越小越好 |
| q74/query_time | 11.447 | s | 越小越好 |
| q75/query_time | 14.327 | s | 越小越好 |
| q76/query_time | 5.822 | s | 越小越好 |
| q77/query_time | 6.55 | s | 越小越好 |
| q78/query_time | 15.315 | s | 越小越好 |
| q79/query_time | 5.781 | s | 越小越好 |
| q80/query_time | 12.049 | s | 越小越好 |
| q81/query_time | 7.188 | s | 越小越好 |
| q82/query_time | 4.838 | s | 越小越好 |
| q83/query_time | 6.673 | s | 越小越好 |
| q84/query_time | 5.792 | s | 越小越好 |
| q85/query_time | 6.308 | s | 越小越好 |
| q86/query_time | 5.299 | s | 越小越好 |
| q87/query_time | 9.913 | s | 越小越好 |
| q88/query_time | 7.328 | s | 越小越好 |
| q89/query_time | 5.329 | s | 越小越好 |
| q90/query_time | 5.102 | s | 越小越好 |
| q91/query_time | 5.859 | s | 越小越好 |
| q93/query_time | 6.801 | s | 越小越好 |
| q94/query_time | 7.28 | s | 越小越好 |
| q95/query_time | 8.315 | s | 越小越好 |
| q96/query_time | 4.642 | s | 越小越好 |
| q97/query_time | 5.883 | s | 越小越好 |
| q98/query_time | 6.318 | s | 越小越好 |
| q99/query_time | 5.107 | s | 越小越好 |


### x86_64 · base 变体

- 运行：`49896816159-1`（结果目录时间 2026-12-17 10:12:55 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49896816159（attempt 1）
- 版本记录时间：`2026-12-16T20:55:19Z`
- 版本：请求 `1.0.0-SNAPSHOT` / 实际 `1.0.0-SNAPSHOT`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.x86_64
- 测试工具：hive_testbench tpcds release 2026-10-15
- 数据出处：`normalized_result.json`（results 分支 performance-results：Bigdata/bolt/1.0.0-SNAPSHOT/2026-12-17-10-12-55_49896816159-1/x86_64/normalized_result.json）

指标总数：100 项（全部列出，无截断）

#### TPC-DS SF100 / bolt / ORC

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q1/query_time | 6.26 | s | 越小越好 |
| q2/query_time | 8.155 | s | 越小越好 |
| q3/query_time | 5.053 | s | 越小越好 |
| q4/query_time | 24.265 | s | 越小越好 |
| q5/query_time | 8.265 | s | 越小越好 |
| q6/query_time | 5.789 | s | 越小越好 |
| q7/query_time | 6.013 | s | 越小越好 |
| q8/query_time | 6.171 | s | 越小越好 |
| q9/query_time | 9.389 | s | 越小越好 |
| q10/query_time | 7.675 | s | 越小越好 |
| q11/query_time | 17.65 | s | 越小越好 |
| q12/query_time | 5.111 | s | 越小越好 |
| q13/query_time | 6.179 | s | 越小越好 |
| q14a/query_time | 15.988 | s | 越小越好 |
| q14b/query_time | 13.943 | s | 越小越好 |
| q15/query_time | 5.963 | s | 越小越好 |
| q16/query_time | 7.877 | s | 越小越好 |
| q17/query_time | 7.188 | s | 越小越好 |
| q18/query_time | 7.141 | s | 越小越好 |
| q19/query_time | 6.011 | s | 越小越好 |
| q20/query_time | 5.158 | s | 越小越好 |
| q21/query_time | 4.543 | s | 越小越好 |
| q22/query_time | 10.217 | s | 越小越好 |
| q23a/query_time | 13.227 | s | 越小越好 |
| q23b/query_time | 13.773 | s | 越小越好 |
| q24a/query_time | 11.135 | s | 越小越好 |
| q24b/query_time | 11.117 | s | 越小越好 |
| q25/query_time | 7.452 | s | 越小越好 |
| q26/query_time | 5.798 | s | 越小越好 |
| q27/query_time | 5.997 | s | 越小越好 |
| q28/query_time | 8.547 | s | 越小越好 |
| q29/query_time | 7.637 | s | 越小越好 |
| q30/query_time | 8.35 | s | 越小越好 |
| q31/query_time | 8.808 | s | 越小越好 |
| q33/query_time | 6.76 | s | 越小越好 |
| q34/query_time | 6.807 | s | 越小越好 |
| q35/query_time | 7.745 | s | 越小越好 |
| q36/query_time | 5.869 | s | 越小越好 |
| q37/query_time | 4.509 | s | 越小越好 |
| q38/query_time | 11.141 | s | 越小越好 |
| q39a/query_time | 5.623 | s | 越小越好 |
| q39b/query_time | 5.59 | s | 越小越好 |
| q40/query_time | 6.263 | s | 越小越好 |
| q41/query_time | 3.788 | s | 越小越好 |
| q42/query_time | 4.727 | s | 越小越好 |
| q43/query_time | 5.512 | s | 越小越好 |
| q44/query_time | 6.625 | s | 越小越好 |
| q45/query_time | 6.21 | s | 越小越好 |
| q46/query_time | 6.572 | s | 越小越好 |
| q47/query_time | 7.649 | s | 越小越好 |
| q48/query_time | 5.994 | s | 越小越好 |
| q50/query_time | 7.429 | s | 越小越好 |
| q51/query_time | 7.583 | s | 越小越好 |
| q52/query_time | 4.751 | s | 越小越好 |
| q53/query_time | 5.426 | s | 越小越好 |
| q54/query_time | 7.39 | s | 越小越好 |
| q55/query_time | 4.779 | s | 越小越好 |
| q56/query_time | 6.539 | s | 越小越好 |
| q57/query_time | 7.256 | s | 越小越好 |
| q58/query_time | 6.855 | s | 越小越好 |
| q59/query_time | 6.98 | s | 越小越好 |
| q60/query_time | 6.586 | s | 越小越好 |
| q61/query_time | 6.714 | s | 越小越好 |
| q62/query_time | 6.198 | s | 越小越好 |
| q63/query_time | 5.439 | s | 越小越好 |
| q64/query_time | 18.823 | s | 越小越好 |
| q65/query_time | 7.219 | s | 越小越好 |
| q66/query_time | 7.151 | s | 越小越好 |
| q67/query_time | 13.896 | s | 越小越好 |
| q68/query_time | 6.281 | s | 越小越好 |
| q69/query_time | 7.56 | s | 越小越好 |
| q70/query_time | 7.044 | s | 越小越好 |
| q71/query_time | 6.885 | s | 越小越好 |
| q72/query_time | 22.506 | s | 越小越好 |
| q73/query_time | 6.56 | s | 越小越好 |
| q74/query_time | 13.044 | s | 越小越好 |
| q75/query_time | 10.572 | s | 越小越好 |
| q76/query_time | 8.538 | s | 越小越好 |
| q77/query_time | 8.235 | s | 越小越好 |
| q78/query_time | 10.662 | s | 越小越好 |
| q79/query_time | 6.058 | s | 越小越好 |
| q80/query_time | 8.93 | s | 越小越好 |
| q81/query_time | 8.356 | s | 越小越好 |
| q82/query_time | 4.88 | s | 越小越好 |
| q83/query_time | 6.964 | s | 越小越好 |
| q84/query_time | 5.593 | s | 越小越好 |
| q85/query_time | 7.184 | s | 越小越好 |
| q86/query_time | 5.574 | s | 越小越好 |
| q87/query_time | 10.769 | s | 越小越好 |
| q88/query_time | 11.224 | s | 越小越好 |
| q89/query_time | 5.704 | s | 越小越好 |
| q90/query_time | 6.793 | s | 越小越好 |
| q91/query_time | 6.224 | s | 越小越好 |
| q93/query_time | 6.592 | s | 越小越好 |
| q94/query_time | 7.565 | s | 越小越好 |
| q95/query_time | 8.899 | s | 越小越好 |
| q96/query_time | 6.138 | s | 越小越好 |
| q97/query_time | 6.589 | s | 越小越好 |
| q98/query_time | 5.811 | s | 越小越好 |
| q99/query_time | 6.099 | s | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
