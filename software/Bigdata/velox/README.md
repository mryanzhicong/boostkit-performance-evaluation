# Gluten 1.3.0（Velox 后端）on Spark 3.5.2 单节点 TPC-DS 性能测试

本用例在单台 aarch64（鲲鹏）服务器上，用 openEuler 24.03 LTS SP4 官方容器镜像启动**一个私有容器**，
在容器内构建完整的单机大数据栈——ZooKeeper 3.4.6、HDFS/YARN（Hadoop 3.2.0）、MariaDB、Hive 3.1.0
（Metastore + HiveServer2）、Tez 0.10.0 与 Spark 3.5.2——先用 Hive-on-Tez 生成 TPC-DS SF100 的
24 张 ORC 表，再让**加载了 Gluten 1.3.0（Velox 后端）插件的 Spark**（YARN client 模式）直接在这 24 张
ORC 表上执行 TPC-DS SF100 的 103 个查询：`spark.plugins=org.apache.gluten.GlutenPlugin`，
`spark.shuffle.manager=ColumnarShuffleManager`，列式缓冲放在 35g off-heap 里。容器**不设置 CPU、
内存或 NUMA 配额**（不传 `--cpus`/`--cpuset-cpus`/`--cpuset-mems`/`--memory`，也不做绑核），宿主机只提供
Docker、Python 3、curl 与校验命令，不向宿主机安装任何大数据服务、不修改宿主机配置。
同一批阶段函数既是 Framework 六阶段（`prepare/build/start/test/stop/finalize`）的实现，也是独立入口
`velox_test.sh` 的实现；两条路径产出同一份结果目录（Framework 下为
`.perf-output/Bigdata/velox/1.3.0/aarch64/<run-id>/`）。用例支持 `base` 与 `optimized` 两个变体：
`--variant base` 是默认路径，`optimized` 由 `scripts/builders/dispatch.sh` 分流到
`scripts/builders/optimized.sh`——在 aarch64 上现场编译 pinned 的 Velox/Gluten 分支，在 x86_64 上复用基础版
bundle 并记录等价关系。调优版的来源、构建与生效检查见 [README.optimize.md](README.optimize.md)。
本次在 aarch64 与 x86_64 上都实测通过；x86_64 走同一套脚本与同一套逻辑，差异只在包映射、原生库来源与
扫描是否原生（见<a href="#x86_64-适配">x86_64 适配</a>与「已知限制」），实测结论以「实测结果」一节的运行记录为准。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| 被测软件 | Gluten 1.3.0 Velox 后端（`gluten-velox-bundle-spark3.5_2.12-openEuler_24.03_aarch_64-1.3.0.jar`，内含 `linux/aarch64/libgluten.so` 与 `libvelox.so`）+ Spark 3.5.2（`spark-3.5.2-bin-hadoop3`，配 Hadoop 3.2.0、Hive 3.1.0、Tez 0.10.0、ZooKeeper 3.4.6、MariaDB（openEuler 24.03 发行源版本）、OpenJDK 8u252-b09） | 全部安装在同一私有容器内；bundle 落到 `/opt/velox/` 并另存一份进 `$SPARK_HOME/jars/`；`libgluten.so`/`libvelox.so` 解包到 `/opt/velox/` 由 `ldconfig` 登记；随包的第三方 native 库落到 `/usr/lib64`；aarch64 侧把 `libvelox.so` 需要的 Boost 1.84 七个库在容器内现场编译后装入 `/usr/lib64`，x86_64 侧改装发行版 Boost 1.83 与 libdwarf 0.9，并在 `/opt/velox/deps` 现编 glog 0.6、gflags 2.2.2、re2 2022-06 三个 soname；版本与 RPM 清单写入 `versions.json`、`rpm-packages.txt`，库清单写入 `velox-libraries.json` |
| 测试工具 | TPC-DS 工具包 `hive-testbench-hdp3-arm.zip`（OmniOperatorDebugAgent `tpcds` release，提交 `5bd9edd86452ca27d9d2a34812f34d626168c449`，sha256 `11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de`）；用其中的 `tpcds-gen/target/`（`dsdgen`/`dsqgen`）、`settings/`、`ddl-tpcds/`、`tpcds-setup.sh` 与 `spark-queries-tpcds/`；计时由自研 `runtime.py` 读取 `spark-sql` 的 `Time taken:` 行完成 | 103 份 SQL 的 SHA-256 冻结在 `scripts/reference/queries.sha256.json`，安装与测量前各校验一次；工具包解包到 `${PERF_WORK_DIR}/packages`，`spark-sql` 在容器内调用 |
| 测试数据集 | TPC-DS SF100（100 GB 级），24 张表：ORC + 分区表，库名随随包 DDL 风格而定（aarch64 为 `tpcds_bin_partitioned_decimal_orc_100`，x86_64 为 `tpcds_bin_partitioned_varchar_orc_100`；由 `tpcds-setup.sh 100` 现场生成，与同机 Spark/Hudi/Iceberg 用例同一份负载定义） | HDFS 内的 `tpcds-data` 与结果目录的 `dataset.json`、`ddl/`、`table-counts/`、`data-files.log` |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz` 与其 `.sha256sum`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load`，并在 `docker run` 前核对发行版与镜像架构 |

> 内网加速地址 `https://mirrors.tools.huawei.com/openeuler/openEuler-24.03-LTS-SP4/docker_img/` 与官方
> `repo.openeuler.org` 目录结构一致。容器内的 openEuler 源在装包前改写为
> `repo.huaweicloud.com/openeuler`（并注释 `meta` 元数据地址），只影响本次容器；装包命令带
> `--setopt=retries=5 --setopt=timeout=60 --setopt=minrate=1000` 并在失败时重试 5 次（每次间隔 15 秒）。

## Gluten/Velox 获取、构建与容器启动

### 1. 获取顺序与校验

四段式：公共离线目录 `/home/runner/software/velox/packages/`（同机 Spark 用例的
`/home/runner/software/spark/packages/` 作为 Apache 包的命中点）→ runner 自有缓存
`/home/runner/software/velox/cache/` → 本任务 `${PERF_WORK_DIR}/downloads/` → 官方发布地址。
命中缓存的判定标准是**发布校验值逐字相符**，不只看文件名。按架构的包与校验值：

| 组件 | 归档 | 校验算法与发布校验值 | 获取方式 |
|---|---|---|---|
| Gluten/Velox bundle（aarch64） | `gluten-velox-bundle-spark3.5_2.12-openEuler_24.03_aarch_64-1.3.0.jar` | sha256 `35ad42f5b083a26686eda730a02e0fde8d71c316a146e0ebbd54fc7e891f625c` | 华为 onebox 内部件，离线 runner 不可下载，由运维预置到上述公共目录，构建时只做校验与复制 |
| Velox 第三方 native 库（aarch64） | `velox-deps-aarch64-openEuler_24.03.tar.gz` | sha256 `a06feba02e39190c0911576056f23513c2d5680b0d4e6b88d2c5fa90f4a28597` | 同上（onebox `lib64/` 目录，238 个 soname） |
| Boost 1.84.0 源码（只在 aarch64 用；x86_64 走发行版 1.83） | `boost-1.84.0.tar.gz` | sha256 `4d27e9efed0f6f152dc28db6430b9d3dfb40c0345da7342eaa5a987dde57bd95` | `github.com/boostorg/boost` 1.84.0 release；命中公共目录缓存时直接复制，容器内只编 `atomic/thread/system/regex/program_options/filesystem/context` 七个库 |
| gflags 2.2.2 源码（只在 x86_64 用，补 `libgflags.so.2.2`） | `v2.2.2.tar.gz` | sha256 `34af2f15cf7367513b352bdcd2493ab14ce43692d2dcd9dfc499492966c64dcf` | `github.com/gflags/gflags` v2.2.2 tag 归档；容器内 `cmake` 现编后装进 `/opt/velox/deps` |
| glog 0.6.0 源码（只在 x86_64 用，补 `libglog.so.1`） | `v0.6.0.tar.gz` | sha256 `8a83bf982f37bb70825df71a9709fa90ea9f4447fb3c099e1d720a439d88bad6` | `github.com/google/glog` v0.6.0 tag 归档；同上（`-DWITH_GFLAGS=OFF`，不引入 gflags 依赖） |
| re2 2022-06-01 源码（只在 x86_64 用，补 `libre2.so.9`） | `2022-06-01.tar.gz` | sha256 `f89c61410a072e5cbcf8c27e3a778da7d6fd2f2b5b1445cd4f4508bee946ab0f` | `github.com/google/re2` 2022-06-01 tag 归档；发行版只发 `libre2.so.11`，因此按 bundle 的 soname 定版现编 |
| Gluten/Velox bundle（x86_64） | `gluten-velox-bundle-spark3.5_2.12-centos_7_x86_64-1.3.0.jar` | sha256 `e7d87a17670286cb4821e077fd46774c2fb68cece2ea323949cec41e9e5aa2dc` | 运维构建产物，放在流水线构建机 `121.37.54.238:8700:/home/build/gluten/package/target/`；已镜像到仓库 release `perf-assets`，离线 runner 直连 GitHub 下载，校验值不符即失败 |
| Spark | `spark-3.5.2-bin-hadoop3.tgz` | sha512 `ae243483c2d07dc0feade02ac681956e9577e22935e32bb4ffca4fce02243682ca71dadeff9e6566153e132b0a71c518ded2dc58d08a124679843bffd3237539` | `archive.apache.org/dist/spark/spark-3.5.2/` |
| Hadoop | `hadoop-3.2.0.tar.gz` | sha256 `226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64` | `archive.apache.org/dist/hadoop/common/hadoop-3.2.0/` |
| Hive | `apache-hive-3.1.0-bin.tar.gz` | sha256 `f90b5988d4d81dafa97fa3059cfbb89ac6c8c1015b34b20f1e72902ddbb9927e` | `archive.apache.org/dist/hive/hive-3.1.0/` |
| Tez | `apache-tez-0.10.0-bin.tar.gz` | sha512 `bfdd65d031bf92b078237e6653c3a918eec18641981b17461c7d1faeefcfae9c84ab3bee64622bc15f1e5c647e292e3aa0df004fd6da2cf1f85caad91b94755e` | `archive.apache.org/dist/tez/0.10.0/` |
| ZooKeeper | `zookeeper-3.4.6.tar.gz` | sha1 `2a9e53f5990dfe0965834a525fbcad226bf93474` | `archive.apache.org/dist/zookeeper/zookeeper-3.4.6/` |
| JDBC | `mysql-connector-java-5.1.49.jar` | sha1 `cf76d2e4c9c3782a85c15c87bec5772b34ffd0e5` | Maven Central |
| JDK（aarch64） | `OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz` | sha256 `536bf397d98174b376da9ed49d2f659d65c7310318d8211444f4b7ba7c15e453` | AdoptOpenJDK `jdk8u252-b09` release |
| JDK（x86_64） | `OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz` | sha256 `2b59b5282ff32bce7abba8ad6b9fde34c15a98f949ad8ae43e789bbd78fc8862` | 同上（x64 构建） |
| TPC-DS（aarch64） | `hive-testbench-hdp3-arm.zip` | sha256 `11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de` | gitcode `helloxteen_/OmniOperatorDebugAgent` release |
| TPC-DS（x86_64） | `hive-testbench-hdp3-x86.zip` | sha256 `7248c0f9d3d4dfe8435cd6e8137c2023ed8008dcf9bc2d55ff7f2427699b81ee` | 同上（x86_64 变体，仅消费其中的 DDL 与查询文本） |

ZooKeeper 3.4.6 与 MySQL Connector/J 5.1.49 的上游只发布 SHA-1，这里保留该事实并在 `sources.json`
里记录算法，其余包使用 SHA-256/SHA-512。Gluten/Velox 的两个内部件优先命中公共目录缓存；缺失时先尝试本机镜像目录
（`VELOX_STAGED_SOURCE_DIRS`，默认 `/home/build/gluten/package/target`），再回落到仓库 release
`perf-assets` 下载，校验值不符即失败，不会退化到公共 x86_64 包。
Boost 1.84.0、gflags 2.2.2、glog 0.6.0、re2 2022-06-01 都是公开归档，但离线 runner 直连 GitHub 只有几十 KB/s，
因此同样预置在上述公共目录；缓存缺失时才会回落到各自的 GitHub 归档下载路径。前三个归档与 TPC-DS、
JDK 一样只在对应架构的容器内编译或解包，x86_64 只编 gflags/glog/re2，aarch64 只编 Boost 1.84。
以下是实际命令形态（`${PERF_WORK_DIR}` 由 `PERF_WORK_DIR` 环境变量或默认值
`/home/runner/boostkit-perf/velox/local-<run-id>` 给出）：

```bash
# 1) 资源预检：CPU、可用内存、剩余磁盘任一不足即失败（不改 SF、不降资源）
python3 software/Bigdata/velox/scripts/assets.py preflight      # 写 preflight.json

# 2) 校验并按需下载/复制（缓存命中时只做校验，不联网）
python3 software/Bigdata/velox/scripts/assets.py download       # 写 sources.json
sha256sum "${PERF_WORK_DIR}/downloads/gluten-velox-bundle-spark3.5_2.12-openEuler_24.03_aarch_64-1.3.0.jar"
sha256sum "${PERF_WORK_DIR}/downloads/velox-deps-aarch64-openEuler_24.03.tar.gz"

# 3) 校验基础镜像归档后再 docker load
sha256sum "/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.${ARCH}.tar.xz"
docker load --input "/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.${ARCH}.tar.xz"
docker image inspect --format '{{.Architecture}}' "${IMAGE}"    # 必须是 arm64
docker run --rm --network=none "${IMAGE}" cat /etc/os-release   # 必须是 24.03 LTS SP4
```

### 本地依赖（离线预置）

依赖解析严格按「运维预置 → runner 自有缓存 → 本次运行缓存 → 下载」的顺序，任一步校验通过就不再联网：

1. **本地预置** `/home/runner/software/velox/packages/`（Apache 包同时查
   `/home/runner/software/spark/packages/`）：文件存在且摘要与下表逐字相符才算命中。该目录是 runner 的
   只读输入，脚本不会写入。
2. **runner 自有缓存** `/home/runner/software/velox/cache/`（可用 `VELOX_CACHE_DIR` 覆盖）：本用例唯一会写
   的目录。命中后按**硬链接**取进本次运行目录，既不复制 474 MB 的第三方归档也不联网；调优版的
   `velox_3rdparty_rely.tar.gz` 也落在这里。
3. **本次运行缓存** `${PERF_WORK_DIR}/downloads/`：本轮已经校验过的副本，摘要仍相符就直接复用。
4. **下载**：只有前三处都没有合格副本时才访问官方地址，成功后**自动写回第 2 步的缓存**，所以同一个文件
   只会下载一次。onebox 的 Gluten/Velox 包没有公开下载地址，第 4 步对它们不存在，缺件只能预置或来自
   构建服务器 / release 镜像。

每个文件的命中或下载都会以 `[deps] using pre-downloaded …` / `[deps] downloading …` 记录；缺件、下载失败或
摘要不符时，`[deps] ERROR:` 行给出**本地绝对路径与期望摘要**（摘要不符时同时给出实际值），构建阶段以
rc 30 失败。

| 文件（预置目录下） | 架构 | 校验值 | 来源 |
|---|---|---|---|
| `gluten-velox-bundle-spark3.5_2.12-openEuler_24.03_aarch_64-1.3.0.jar` | aarch64 | sha256 `35ad42f5b083a26686eda730a02e0fde8d71c316a146e0ebbd54fc7e891f625c` | 华为 onebox，**仅预置，无公开 URL** |
| `gluten-velox-bundle-spark3.5_2.12-centos_7_x86_64-1.3.0.jar` | x86_64 | sha256 `e7d87a17670286cb4821e077fd46774c2fb68cece2ea323949cec41e9e5aa2dc` | 华为 onebox 构建产物，已镜像到仓库 release `perf-assets` |
| `velox-deps-aarch64-openEuler_24.03.tar.gz` | aarch64 | sha256 `a06feba02e39190c0911576056f23513c2d5680b0d4e6b88d2c5fa90f4a28597` | 华为 onebox，**仅预置，无公开 URL** |
| `boost-1.84.0.tar.gz` | aarch64 | sha256 `4d27e9efed0f6f152dc28db6430b9d3dfb40c0345da7342eaa5a987dde57bd95` | `github.com/boostorg/boost` 1.84.0 release |
| `v2.2.2.tar.gz` | x86_64 | sha256 `34af2f15cf7367513b352bdcd2493ab14ce43692d2dcd9dfc499492966c64dcf` | `github.com/gflags/gflags` v2.2.2 归档 |
| `v0.6.0.tar.gz` | x86_64 | sha256 `8a83bf982f37bb70825df71a9709fa90ea9f4447fb3c099e1d720a439d88bad6` | `github.com/google/glog` v0.6.0 归档 |
| `2022-06-01.tar.gz` | x86_64 | sha256 `f89c61410a072e5cbcf8c27e3a778da7d6fd2f2b5b1445cd4f4508bee946ab0f` | `github.com/google/re2` 2022-06-01 归档 |
| `spark-3.5.2-bin-hadoop3.tgz` | 共用 | sha512 `ae243483c2d07dc0feade02ac681956e9577e22935e32bb4ffca4fce02243682ca71dadeff9e6566153e132b0a71c518ded2dc58d08a124679843bffd3237539` | `archive.apache.org` |
| `hadoop-3.2.0.tar.gz` | 共用 | sha256 `226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64` | `archive.apache.org` |
| `apache-hive-3.1.0-bin.tar.gz` | 共用 | sha256 `f90b5988d4d81dafa97fa3059cfbb89ac6c8c1015b34b20f1e72902ddbb9927e` | `archive.apache.org` |
| `apache-tez-0.10.0-bin.tar.gz` | 共用 | sha512 `bfdd65d031bf92b078237e6653c3a918eec18641981b17461c7d1faeefcfae9c84ab3bee64622bc15f1e5c647e292e3aa0df004fd6da2cf1f85caad91b94755e` | `archive.apache.org` |
| `zookeeper-3.4.6.tar.gz` | 共用 | sha1 `2a9e53f5990dfe0965834a525fbcad226bf93474` | `archive.apache.org` |
| `mysql-connector-java-5.1.49.jar` | 共用 | sha1 `cf76d2e4c9c3782a85c15c87bec5772b34ffd0e5` | Maven Central |
| `OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz` | aarch64 | sha256 `536bf397d98174b376da9ed49d2f659d65c7310318d8211444f4b7ba7c15e453` | AdoptOpenJDK `jdk8u252-b09` |
| `OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz` | x86_64 | sha256 `2b59b5282ff32bce7abba8ad6b9fde34c15a98f949ad8ae43e789bbd78fc8862` | AdoptOpenJDK `jdk8u252-b09` |
| `hive-testbench-hdp3-arm.zip` | aarch64 | sha256 `11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de` | gitcode release |
| `hive-testbench-hdp3-x86.zip` | x86_64 | sha256 `7248c0f9d3d4dfe8435cd6e8137c2023ed8008dcf9bc2d55ff7f2427699b81ee` | gitcode release |

> **onebox 预置件**：两个 bundle jar 与 `velox-deps` 归档只通过华为 onebox 文件服务分发，**没有公开下载
> 地址，必须预置**。`check_staged_deps.py` 报缺时脚本不会也不能替运维补件。

**x86_64 现状**：包映射、bundle 解包与 ELF 校验都已具备，但尚未实测通过——run
[`48623446658`](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/48623446658)
在 checkout 阶段就失败，没有进入构建；同时 x86_64 的 bundle jar 在预置目录中缺失，属于**预置缺件**，
不是脚本回退到公共包。补件后先跑下面的检查脚本，再重跑该架构。

#### 在 121.37.54.42 上预置

在可访问 onebox 的内网机 `121.37.54.42` 上，把文件放进 runner 读取的共享目录（目录属主需与 runner 用户
一致；不要在该目录里解包或改名）：

```bash
install -d /home/runner/software/velox/packages
cd /path/to/onebox-download
cp gluten-velox-bundle-spark3.5_2.12-openEuler_24.03_aarch_64-1.3.0.jar \
   velox-deps-aarch64-openEuler_24.03.tar.gz \
   /home/runner/software/velox/packages/
# x86_64 bundle 当前仍缺；拿到后放同一目录：
# cp gluten-velox-bundle-spark3.5_2.12-centos_7_x86_64-1.3.0.jar \
#    /home/runner/software/velox/packages/
```

公共包（Boost/Spark/Hadoop/Hive/Tez/ZooKeeper/JDBC/JDK/TPC-DS）也可以提前放到同一目录，命中后构建不再
联网。预置完在 runner 上核对：

```bash
cd software/Bigdata/velox
python3 scripts/check_staged_deps.py                  # 两架构 + 公共件，逐文件打印摘要
python3 scripts/check_staged_deps.py --arch aarch64   # 只查本次运行真正需要的集合
python3 scripts/check_staged_deps.py --variant optimized  # 调优版：把第三方归档一并算进必需件
python3 scripts/check_staged_deps.py --json           # 机器可读，便于运维脚本消费
python3 scripts/check_staged_deps.py --packages-dir /path/to/packages  # 校验别处的副本
```

脚本只读，不复制、不下载、不修复；任何缺件或摘要不符都以退出码 1 结束，并给出文件绝对路径与期望/实际
摘要。默认 `--arch both` 会把 aarch64 与 x86_64 两套都查出来，便于提前发现预置缺口；aarch64 运行实际需要
aarch64 bundle + `velox-deps`（外加 Boost 1.84 源码），x86_64 运行只需要 x86_64 bundle（外加 gflags/glog/re2 三个源码包）。
`--variant optimized` 额外要求 `velox_3rdparty_rely.tar.gz`，缺了它调优构建会在 gflags 阶段回落到 github.com。

没有预置也不影响正确性：**运行期下载成功的文件会自动写回 runner 缓存**，因此同一个文件只会下载一次；第二次
运行起 `download` 直接从缓存硬链接取用，不再联网。缓存目录 `/home/runner/software/velox/cache` 可用
`VELOX_CACHE_DIR` 覆盖，共享目录不可写时退回 `~/.cache/boostkit-perf/velox`。预置目录本身仍保持只读，脚本不会写入。

预置是运维动作，不随代码发布：把上面列出的文件按**原文件名**放进 `/home/runner/software/velox/packages/`，
用 `check_staged_deps.py` 确认摘要逐字相符即可；脚本只认文件名 + 摘要，不关心文件是怎么送进去的。

#### 容器镜像归档的 `.sha256sum`

`prepare_velox_container_image` 优先使用
`/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`；缺失时把归档与
`.sha256sum` 一起下载到 `${PERF_WORK_DIR}/`。**`.sha256sum` 必须与归档同目录**，校验在归档所在目录执行
`sha256sum -c`：`.sha256sum` 存在但摘要不符 → rc 30；上游没有发布 `.sha256sum` 时保留 WARNING，并在日志里
明确写出「未校验」的归档绝对路径，不再静默跳过。

#### 代理与 CA（PERF_PROXY）

runner 只能经代理出网时设置 `PERF_PROXY=http://<host>:<port>`：

- 宿主侧的 `assets.py download` 与镜像归档 `curl` 自动带 `http_proxy`/`https_proxy`
  （`no_proxy=localhost,127.0.0.1,::1`）。
- 创建容器时把 `${VELOX_CA_ANCHORS_DIR}`（默认 `/home/runner/software/anchors`）只读挂到
  `/etc/pki/ca-trust/source/anchors`，随后在容器内执行 `update-ca-trust extract`；把代理 CA 以 `*.crt`
  放进该目录。
- 代理模式下 anchors 目录缺失，构建以 rc 30 失败，不会静默退回直连。

### 2. 容器创建与容器内安装

容器只跑本用例的服务栈，`--hostname server1` 是 HDFS/YARN/Hive 互相寻址的唯一名字；
工作目录、结果目录按相同绝对路径挂进容器，用例自身目录只读挂载：

```bash
docker run --detach --name "boostkit-velox-${EXPECTED_ARCH}-${PERF_RUN_ID}" \
  --hostname server1 --network bridge \
  --label "boostkit.velox.run-id=${PERF_RUN_ID}" \
  --ulimit "nofile=1048576:1048576" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount "type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR},readonly" \
  "${IMAGE}" sleep infinity

docker exec "boostkit-velox-${EXPECTED_ARCH}-${PERF_RUN_ID}" sed -i \
  -e '/^meta/ s/^/#/' -e 's,repo.openeuler.org,repo.huaweicloud.com/openeuler,g' \
  /etc/yum.repos.d/openEuler.repo
docker exec "boostkit-velox-${EXPECTED_ARCH}-${PERF_RUN_ID}" dnf install -y \
  --setopt=retries=5 --setopt=timeout=60 --setopt=minrate=1000 \
  python3 mariadb-server mariadb procps-ng util-linux coreutils findutils tar gzip unzip \
  hostname shadow libaio openssl-libs zlib snappy which make gcc gcc-c++ \
  abseil-cpp libicu libsodium double-conversion
docker exec -e PERF_WORK_DIR -e RESULTS_DIR -e BENCH_UID="$(id -u)" -e BENCH_GID="$(id -g)" \
  "boostkit-velox-${EXPECTED_ARCH}-${PERF_RUN_ID}" \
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
- 容器内 `install` 做十件事：按上面表格解包并逐项核对版本；把 Tez 客户端 jar（仅 `tez-*.jar`）
  与 `tez-site.xml` 放进 Hive 目录（`HADOOP_CLASSPATH` 保持不设，否则会顶掉 Hive 启动脚本自建的
  classpath）；从 `hive-exec-3.1.0.jar` 里删掉它自带打包的 `com/google/common/**`（原因见下）；用容器
  自带的 gcc 重编 `dsdgen` 并重打 `tpcds-gen/target/lib/dsdgen.jar`（原因见下）；把 bundle 复制到
  `/opt/velox/` 并另存一份进 `$SPARK_HOME/jars/`（Spark 替换的 shuffle manager 在插件启动前就要解析，
  只给 `extraClassPath` 太晚）；从 bundle 的 `linux/aarch64/`（x86_64 侧为 `linux/x86_64/`）解出
  `libgluten.so`、`libvelox.so` **以及它们链接的第三方 soname**（按版本化 soname 原样落地，容器已有的同名
  soname 跳过）到 `/opt/velox/`，写 `/etc/ld.so.conf.d/velox.conf`（含 `/opt/velox/deps/lib{,64}`）并执行
  `ldconfig`；aarch64 侧再把 `velox-deps` 归档里 **容器缺失的** 238 个 native soname 复制进 `/usr/lib64`
  （已存在同名库一律跳过，绝不覆盖发行版库），并用容器自带 gcc 现编 Boost 1.84 七库装进 `/usr/lib64`；
  x86_64 侧由镜像里的发行版补 Boost 1.83 与 libdwarf 0.9，再用容器自带 cmake 现编 gflags 2.2.2、
  glog 0.6.0、re2 2022-06-01 装进 `/opt/velox/deps`（原因见下）；写 `core-site.xml`、
  `hdfs-site.xml`、`yarn-site.xml`、`hive-site.xml`、`tez-site.xml`、`spark-defaults.conf`；写
  `runtime-context.json`（含 `velox_conf` 与库名 `tpcds_bin_partitioned_decimal_orc_100`）。
- Gluten/Velox 的加载方式：bundle 里带 `linux/aarch64/libgluten.so`（28 MB）与 `libvelox.so`（177 MB），
  文档的 onebox 部署就是把这两个 `.so` 解到 `/opt/velox/`、用 `loadLibFromJar=false` 从目录加载；
  本用例照此执行（`ldconfig` 里登记 `/opt/velox`），不依赖 `java.library.path`。
- **为什么要按架构现编 native 依赖**：两个 bundle 的 `DT_NEEDED` 截然不同。aarch64 的 `libvelox.so`
  要 `libboost_{atomic,thread,system,regex,program_options,filesystem,context}.so.1.84.0`，而 openEuler
  24.03 SP4 只发 Boost 1.83（`dnf list boost` = 1.83.0-8.oe2403sp4），改名软链属于拿 ABI 做赌注，于是按
  `assets.py` 固定的 `boost-1.84.0.tar.gz` 在容器内 `bootstrap.sh` + `b2 --with-... link=shared` 编这七个库
  装进 `/usr/lib64`（约 2 分钟，日志 `boost-bootstrap.log`/`boost-build.log`）。x86_64 的 centos_7 bundle
  则要 1.83 的 soname（发行版正好提供，`dnf install boost` 即可），并对 `libdwarf.so.0`（发行版 `libdwarf`
  0.9.1）、`libglog.so.1`、`libgflags.so.2.2`、`libre2.so.9` 有需求，而 SP4 里 glog/gflags 根本不打包、
  re2 只发 `libre2.so.11`——所以这三个按 `assets.py` 固定的源码包用容器自带 cmake 编到 `/opt/velox/deps`，
  与发行版库并存、靠 `ld.so.conf` 顺序解析。谁编谁不编由 `EXPECTED_ARCH` 决定，缺一份都不会静默通过
  （见下一条的 ldd 闸门）。
- **为什么要显式声明 `spark.gluten.loadLibOS`**：onebox 的 aarch64 bundle 是在 openEuler 上编的，而上游
  Gluten 1.3.0 的加载器只认 Ubuntu/CentOS/Debian/Oracle/阿里/Anolis/TencentOS/RedHat 的白名单，碰到
  `openEuler` 直接抛 `Found unsupported OS(...)`；官方留了 `spark.gluten.loadLibOS` /
  `spark.gluten.loadLibOSVersion` 两个开关，本用例声明 ABI 兼容的 `CentOS Linux` / `8`。这两个开关只决定
  加载器走哪张库清单，不改变算子实现；证据是同一 bundle 在声明前后报的是加载器的 OS 白名单错误，声明后
  `libvelox.so` 正常加载、`select 1` 与 ORC 聚合都走 Velox（见"验证"一节的真机日志）。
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
- 删除容器前必须核对 `boostkit.velox.run-id` 标签与本次 `PERF_RUN_ID` 相等，不等则拒绝清理（退出码 70）。

- **脚本出处**：`scripts/assets.py`、`scripts/builders/base.sh`、`scripts/runtime.py`

## x86_64 适配

x86_64 与 aarch64 共用同一套脚本、同一套阶段函数、同一套 Spark/YARN/Hive 配置与同一份负载定义，
架构差异全部收敛在 `scripts/assets.py` 的包映射与 `scripts/runtime.py` 的三张表里，不引入架构分支的
另一条执行路径：

| 适配点 | aarch64 | x86_64 | 代码位置 |
|---|---|---|---|
| Gluten/Velox bundle | `...openEuler_24.03_aarch_64-1.3.0.jar` | `...centos_7_x86_64-1.3.0.jar`（上游 centos_7 构建） | `assets.py` `ARCH_STAGED` |
| 第三方 native 库 | bundle 内随包 + `velox-deps-aarch64-openEuler_24.03.tar.gz`（238 个 soname，补齐容器缺的） | 没有独立归档：centos_7 bundle 只带两个 native，缺的 soname 由发行版 `boost`/`libdwarf` 与容器内现编的 glog/gflags/re2 补（`/opt/velox/deps`） | `runtime.py` `unpack_natives` / `build_dependency` / `missing_native_dependencies` |
| bundle 内原生库 | `linux/aarch64/` 下 `libgluten.so`、`libvelox.so` 与版本化 soname（`libglog.so.1` 等） | `linux/x86_64/`（同时接受 `linux/amd64/`），同一套解包规则：解到 `/opt/velox` 并 `ldconfig`，容器已有同名 soname 跳过 | `runtime.py` `NATIVE_DIRS` + `unpack_natives` |
| native 依赖编译 | 容器内 `bootstrap.sh` + `b2` 现编 Boost 1.84 七库，装进 `/usr/lib64` | 容器内 `cmake` 现编 gflags 2.2.2 / glog 0.6.0 / re2 2022-06-01，装进 `/opt/velox/deps` | `runtime.py` install / `build_dependency` |
| TPC-DS 生成器 ELF 校验 | `e_machine = 183` | `e_machine = 62` | `runtime.py` `ELF_MACHINE` |
| JDK / TPC-DS 工具包 | `OpenJDK8U-jdk_aarch64_...` / `hive-testbench-hdp3-arm.zip` | `OpenJDK8U-jdk_x64_...` / `hive-testbench-hdp3-x86.zip` | `assets.py` `ARCH_SOURCES` |

- **加载器声明两架构一致**：`spark.gluten.loadLibOS="CentOS Linux"` + `loadLibOSVersion=8`。aarch64 侧是因为
  onebox 的 bundle 在 openEuler 上构建、上游白名单没有 openEuler；x86_64 侧上游只发布 centos_7 的包、
  没有 CentOS 7 清单，因此两端都落在同一条 ABI 兼容的加载器清单上，声明的取值不随架构变化。
- **原生库来源不对称，解包规则必须一致**：aarch64 的 onebox 包把第三方 soname 另外拆成 `velox-deps`
  归档，x86_64 的 centos_7 包则只有 `libgluten.so`/`libvelox.so` 两个文件。早先的解包只认以 `.so` 结尾的
  条目，恰好漏掉按 soname 命名的 `libglog.so.1`/`libre2.so.11`，于是 x86_64 的 JVM 在加载 `libgluten.so`
  时报 `UnsatisfiedLinkError: libglog.so.1`（aarch64 因为另有 `velox-deps` 补库而看不出来）。现在
  `unpack_natives` 接受 `\.so(\.|$)`，两架构都从 bundle 里把 `DT_NEEDED` 需要的 soname 全部落地，
  `velox_deps` 只作为 aarch64 的额外补齐；`velox-libraries.json` 的 `bundle_libraries`、
  `system_libraries`、`missing_sonames`、`dependency_libraries` 与 `external_deps` 分别记录取自 bundle、
  跳过（发行版已有）、仍缺、现编补齐与外部归档。
- **x86_64 的 glog/gflags/re2 只能按 soname 定版**：发行版 re2 是 `libre2.so.11`、glog 与 gflags 在 SP4 源里
  没有，所以这三个依赖不能用 `dnf` 糊过去，只能按 `assets.py` 固定的 tag 现编——版本由 `DT_NEEDED` 反推
  （glog 0.6.0 → `libglog.so.1`、gflags 2.2.2 → `libgflags.so.2.2`、re2 2022-06-01 → `libre2.so.9`），
  偏移一个版本号就等于换 ABI。
- **构建期就把缺库判死**：`install` 末尾对 `libgluten.so`/`libvelox.so` 各跑一次 `ldd`，把输出写进
  `native-dependencies.log`，任何 `not found` 都让 build 失败并列出完整 soname 清单——否则要等到 YARN 起来、
  SF100 数据生成完、进入测量阶段才会由 JVM 一次报一个库，白跑数小时。
- **数据集库名按随包 DDL 风格自适应**：aarch64 的 testbench 用 decimal DDL 建
  `tpcds_bin_partitioned_decimal_orc_100`，x86_64 的用 varchar DDL 建 `tpcds_bin_partitioned_varchar_orc_100`；
  `start` 探测后写进 `runtime-context.json`/`dataset.json`，`test` 从 `runtime-context.json` 读回（不再用常量），
  两条记录不一致时直接报错。
- **bundle 结构不匹配时给出可诊断的错误**：解不出 `linux/<arch>/*.so` 时报错会列出 jar 里实际存在的
  `linux/*/` 目录，而不是一句 "no native libraries"，避免下一个 arch 只能靠猜。
- **容器镜像与宿主要求两架构相同**：`openEuler-docker.${arch}.tar.xz` 从官方路径下载并校验 SHA-256、
  加载后校验镜像架构与 24.03 发行版；`preflight` 的 64 vcore / 416 GiB 可用内存 / ~287 GB 可用磁盘与
  200 executor × 8 core 的资源档位不随架构变化。磁盘下限由负载推导而不是取整数：SF100 原始文本集约
  110 GB、24 张 ORC 表实测 23.3 GB × HDFS 默认 3 副本、Tez 装载溢写与日志各留 40/30 GB 余量，合计
  ×1.15 安全系数；`preflight.json` 里的 `largest_under_work_dir` 会记录工作目录下最占空间的子目录。

## 数据与运行顺序

1. **启动服务栈**：容器内依次启动 ZooKeeper（2181）、HDFS（NameNode/DataNode/SecondaryNameNode/
   JournalNode，9000 与 50070）、YARN（ResourceManager/NodeManager/TimelineServer，8088）、MariaDB（3306）、
   Hive Metastore（9083）与 HiveServer2（10000），每个服务都等到可连接才继续；NodeManager 注册进
   ResourceManager 后把 `yarn node -list` 的等价快照写进 `yarn-ready.json`。
   日志与 `services/` 快照留在结果目录。
2. **生成 TPC-DS SF100 数据**：在容器内的工具包目录执行 `bash tpcds-setup.sh 100`，由 `dsdgen` 生成并
   转换成 ORC，落到私有 HDFS 的 `tpcds_bin_partitioned_<flavour>_orc_100` 库（`<flavour>` 由随包 DDL 决定：
   aarch64 为 `decimal`，x86_64 为 `varchar`；`start` 探测后回写 `runtime-context.json`）；
   随后校验 24 张表齐全、格式为 ORC、每张表行数非零，并把 DDL、文件清单、行数写入结果目录。
   数据生成上限 12 小时，超时失败。
3. **补齐 q30 依赖的列**：该工具包把 v2.13 的 DDL 与 v2.4 的查询集配在一起——DDL 里 `customer` 的最后
   一列叫 `c_last_review_date_sk`，而 q30 取的是 `c_last_review_date`。为不改动 103 份已冻结校验值的
   SQL，数据集侧给 `customer` 补出该列并用 `date_dim` 回填真实日期，再用改名把新表换回原表名；
   其余 102 份查询的列名与该 DDL 逐列比对一致。
4. **确认 Gluten/Velox 已就绪**：`install` 后 `/opt/velox/<bundle>.jar` 存在且 SHA-256 与 `sources.json`
   一致，`velox-libraries.json` 记录本次新增的 soname 清单（已存在的一律跳过），`ldconfig -p` 能查到
   `libvelox` 依赖的 arrow/absl 等库；这三项缺任何一项即判失败，绝不带病测量。`install` 已用 `ldd`
   把两个 native 的未解析 soname 全部拦在构建期（见「x86_64 适配」），到这一步只剩确认。
5. **执行查询**：4 轮全部查询，第 0 轮预热（不计入指标），第 1–3 轮测量；每轮按自然顺序执行
   `q1 … q99`（其中 q14/q23/q24/q39 各有 a/b 两个文件，共 103 个），单查询上限 30 分钟。
   数据表直接是第 2 步的 24 张 ORC 表，不做任何数据湖迁移/改写。
6. **采样与计时**：每份 SQL 单独起一个 `spark-sql` 进程，读取 CLI 的 `Time taken: N seconds` 作为该次
   查询耗时（含规划、执行与结果获取），同时记录返回行数与 YARN 分配采样。
7. **快照与清理**：停止服务前收集 `services/`、`effective-config/`、`spark-events/`（HDFS 上的事件日志），
   把工作目录与结果目录归还 runner 属主，然后停止并删除本 run-id 的容器；Framework 随后清理工作目录，
   独立入口在清理成功后同样删除工作目录。

实际执行形态（单查询，全部在容器内，客户端就是容器里的 `spark-sql` 进程；配置来自被参考的
测试文档第 10.2 节，数据库为 `runtime-context.json` 记录的 SF100 ORC 库，下面以 aarch64 的 decimal 库为例）：

```bash
docker exec -e JAVA_HOME -e HADOOP_CONF_DIR -e HIVE_CONF_DIR -e TEZ_CONF_DIR \
  -e HADOOP_CLASSPATH -e SPARK_HOME "boostkit-velox-${EXPECTED_ARCH}-${PERF_RUN_ID}" \
  "${SPARK_HOME}/bin/spark-sql" --master yarn --deploy-mode client \
  --driver-cores 8 --driver-memory 20G \
  --num-executors 200 --executor-cores 8 --executor-memory 5g \
  --conf spark.executor.extraJavaOptions='-XX:+UseG1GC -XX:ActiveProcessorCount=8' \
  --conf spark.task.cpus=1 --conf spark.sql.orc.impl=native \
  --conf spark.sql.autoBroadcastJoinThreshold=100M \
  --conf spark.default.parallelism=960 --conf spark.sql.shuffle.partitions=960 \
  --conf spark.sql.adaptive.enabled=true --conf spark.sql.adaptive.join.enabled=true \
  --conf spark.sql.adaptive.skewedJoin.enabled=true \
  --conf spark.sql.adaptive.coalescePartitions.initialPartitionNum=400 \
  --conf spark.serializer=org.apache.spark.serializer.KryoSerializer \
  --conf spark.network.timeout=600 --conf spark.sql.broadcastTimeout=600 \
  --conf spark.locality.wait=0 \
  --conf spark.sql.sources.parallelPartitionDiscovery.parallelism=60 \
  --conf spark.memory.offHeap.enabled=true --conf spark.memory.offHeap.size=35g \
  --conf spark.plugins=org.apache.gluten.GlutenPlugin \
  --conf spark.shuffle.manager=org.apache.spark.shuffle.sort.ColumnarShuffleManager \
  --conf spark.gluten.loadLibFromJar=false \
  --conf spark.gluten.loadLibOS="CentOS Linux" --conf spark.gluten.loadLibOSVersion=8 \
  --conf spark.gluten.sql.columnar.backend.lib=velox \
  --conf spark.gluten.sql.columnar.maxBatchSize=8192 \
  --conf spark.gluten.sql.columnar.physicalJoinOptimizeEnable=true \
  --conf spark.gluten.sql.columnar.physicalJoinOptimizationLevel=19 \
  --conf spark.gluten.sql.orc.charType.scan.fallback.enabled=false \
  --conf spark.sql.sources.useV1SourceList=avro \
  --conf spark.sql.optimizer.runtime.bloomFilter.enabled=true \
  --conf spark.driver.extraClassPath=/opt/velox/gluten-velox-bundle-spark3.5_2.12-openEuler_24.03_aarch_64-1.3.0.jar \
  --conf spark.executor.extraClassPath=/opt/velox/gluten-velox-bundle-spark3.5_2.12-openEuler_24.03_aarch_64-1.3.0.jar \
  --database tpcds_bin_partitioned_decimal_orc_100 -f q1.sql   # x86_64 为 ..._varchar_orc_100
```

| 项目 | 取值（保留文档配置，不自动缩减） |
|---|---|
| YARN CPU / 内存 | 64 vcore / 371200 MB |
| driver | 8 核、20G |
| executor 请求 | 200 个，每个 8 核、5g 堆 + 35g off-heap（单机 64 vcore 不可能同时满足，保留原参数并记录实际获配） |
| 并行度 / shuffle partitions | 960 / 960（`spark.sql.adaptive.coalescePartitions.initialPartitionNum=400`） |
| 列式算子 | `GlutenPlugin` + Velox 后端，`maxBatchSize=8192`，`ColumnarShuffleManager`，ORC char 扫描不回退 |

## 指标与产物

| 指标 | 单位 | 方向 | 含义 |
|---|---|---|---|
| `q<N>[a|b]/query_time`（103 项） | s | `lower_is_better` | 单条 TPC-DS 查询的 `spark-sql` 墙钟耗时（`Time taken:` 行），取第 1–3 轮中位数 |

- 指标：103 项 `q<N>[a|b]/query_time`，单位秒，方向 `lower_is_better`，`group` 为
  `TPC-DS SF100 / Spark 3.5.2 + Gluten 1.3.0 (Velox) / ORC`；每项为第 1–3 轮的中位数，样本全部保留，
  预热轮（第 0 轮）单独记录不参与中位数。解析器严格：缺轮次、重复执行、退出码非零、日志里出现
  错误关键字、`Time taken` 行数不为 1 都直接失败，绝不补零。错误特征只在**该查询完成之前**的输出现判：
  查询结果与 `Time taken` 行之后、Spark 关闭阶段偶发的 `Could not find CoarseGrainedScheduler`
  （YARN 晚到的 `RemoveExecutor` 消息，退出码仍为 0）不属于测量，原样保留在 `queries/` 日志里但不计为
  失败；查询完成之前出现同样特征仍判失败。
- 与整机直跑的差异：本用例的客户端（`spark-sql`）与被测服务端（YARN/DataNode/Hive/Spark executor）
  全部在同一个容器内，不限制 CPU 与内存；因此指标是**整机资源下的容器内单机结果**，与裸机直跑的差异
  只来自容器（bridge 网络、文件描述符上限），不来自配额或跨机网络。
- 产物（结果目录内）：`preflight.json`、`sources.json`、`versions.json`、`rpm-packages.txt`、
  `velox-libraries.json`、`bundle-entries.txt`（bundle 条目清单）、`native-dependencies.log`（ldd 结果）、
  `gflags|glog|re2-{configure,build,install}.log`（x86_64 依赖编译日志）、
  `container-image.json`、`build_variant.json`、`runtime-context.json`、
  `dataset.json`、`timings.jsonl`（412 条执行记录）、
  `benchmark_velox_raw.log`（全部原始输出）、`benchmark_velox.json`（规范化结果）、`queries/round-*/`、
  `ddl/`、`table-counts/`、`services/`、`effective-config/`、`spark-events/`。

## 独立运行

```bash
cd software/Bigdata/velox
bash velox_test.sh --version 1.3.0 --variant base --results-dir /tmp/velox-results

# 1) 构建：预检 + 下载/复制校验 + docker load + docker run + 容器内 install（见「获取、构建与容器启动」）
# 2) 启动：容器内起 ZooKeeper/HDFS/YARN/MariaDB/Hive/Tez，并做服务自检
# 3) 数据：bash tpcds-setup.sh 100，校验 24 张表
# 4) 就绪：核对 /opt/velox 下的 bundle 与 native 库清单
# 5) 测量：4 轮 × 103 查询，逐条 spark-sql；详见上节命令
# 6) 解析：python3 scripts/results/parse_benchmark.py <结果目录>
# 7) 收尾：python3 scripts/results/standalone_runtime.py 生成 results.json / report.md
```

## 与参考材料的关系

- 被测对象（Spark 3.5.2 + Gluten 1.3.0 Velox 后端）、栈版本与 Velox 相关 `--conf`
  （`spark.plugins`、`spark.shuffle.manager`、`spark.memory.offHeap.*`、`spark.gluten.*`、
  `spark.sql.adaptive.coalescePartitions.initialPartitionNum`、`spark.sql.optimizer.runtime.bloomFilter.enabled`
  等）均按被参考的测试文档第 10.2 节执行；数据库换成与本机其它用例同一份 SF100 decimal ORC 负载。
- **有意偏差**：
  1. 文档的 bundle 与 `.so` 包只在内网 onebox 文件服务上分发，离线 runner 不可达；本用例由运维预置到
     `/home/runner/software/velox/packages/`，构建时按 SHA-256 校验后硬链接（跨文件系统时复制）进本轮目录，
     任何一项缺失即失败（公共 Maven/Apache 归档里只有 x86_64 的 bundle）。
  2. 加载方式按文档：`spark.gluten.loadLibFromJar=false`，`libgluten.so`/`libvelox.so` 解到 `/opt/velox/`
     并由 `ldconfig` 登记；与文档的唯一差别是 bundle 另存一份进 `$SPARK_HOME/jars/`——Spark 的
     `ColumnarShuffleManager` 在插件初始化之前就要被解析，只配 `extraClassPath` 会先报
     `ClassNotFoundException`（本机实测过），`extraClassPath` 仍保留给 executor。
  3. 文档第 10.2 节还给了 `spark.executorEnv.LIBHDFS3_CONF=/opt/gluten-velox/hdfs-client.xml`；onebox 包里
     不含该配置文件，本用例省略该变量，HDFS 访问沿用 Spark 容器内的 `core-site.xml`/`hdfs-site.xml`
     （`fs.defaultFS=hdfs://server1:9000`）。
  4. 文档示例的数据集是 `tpcds_bin_partitioned_varchar_orc_1000`（varchar、SF1000）；本用例统一用与同机
     Spark/Hudi/Iceberg 用例相同的 SF100 ORC 布局与 24 张表。schema 风格来自随包 testbench：aarch64 的
     工具包是 decimal DDL（`tpcds_bin_partitioned_decimal_orc_100`），x86_64 的工具包是 varchar DDL
     （`tpcds_bin_partitioned_varchar_orc_100`），两架构的库名不硬编码，由 `start` 探测后交给 `test`。
  5. 文档给 `--num-executors 2`；单机 64 vcore 下 2×8 核只有 16 vcore，4 轮 ×103 查询会超出用例 24 小时
     上限，因此保留文档的每-executor 形状（8 核 / 5g 堆 + 35g off-heap / 并行度 960），只把 executor
     **请求数**提到 200——与 Spark 用例同一口径，实际获配由 YARN 决定并记录在 `runtime-context.json`。
  6. native 依赖由容器内现场编译（文档没提到这一步，因为其 onebox 机器上预装了这套库）：aarch64 的
     `libvelox.so` 写死 Boost 1.84 的 soname，而 openEuler 24.03 SP4 只发 1.83；x86_64 的 bundle 反过来
     要 1.83（发行版提供）以及 SP4 没按这个 soname 打包的 glog/gflags/re2。源码包全部来自公开归档
     （SHA-256 见 `sources.json`），只编 velox 实际链接的那几个库。
  7. 显式声明 `spark.gluten.loadLibOS="CentOS Linux"` + `spark.gluten.loadLibOSVersion=8`：onebox 的
     aarch64 bundle 在 openEuler 上构建，但上游 Gluten 1.3.0 的加载器白名单没有 openEuler，不声明就抛
     `Found unsupported OS(...)`；两个开关只选加载器清单，不改变算子实现，详见上文"为什么要显式声明"。

## 已知限制

- aarch64 与 x86_64 都是 openEuler 24.03 LTS SP4 容器内的单机闭环，脚本与配置同一套；两架构只有包映射、原生库来源、ELF 校验表与随包 DDL 风格（库名 decimal/varchar）不同（见「x86_64 适配」）。
- **x86_64 的扫描是回退的**：本用例的 centos_7 x86_64 bundle 里 `libvelox.so` 没有注册 HDFS 文件系统，Gluten 的
  `VeloxBackendSettings.validateScanExec` 调 `VeloxFileSystemValidationJniWrapper.allSupportedByRegisteredFileSystems`
  对 `hdfs://server1:9000/...` 返回 false，于是 ORC 扫描回退成 Spark 扫描（计划里是 `Scan ... +- ColumnarToRow
  +- RowToVeloxColumnar`，原始日志 8704 条 `Scheme of [List(hdfs://...)] is not supported by registered file systems`），
  Velox 只承担 join/agg 等算子。aarch64 的 bundle 不受影响（计划里是原生 `FileScanTransformer`）。因此 x86_64 指标是
  「Spark ORC 扫描 + Velox 算子」，不能与 aarch64 的全原生数字直接对比；要口径对等需要上游提供带 HDFS 支持的 x86_64
  构建。
- 数据集只用 Hive-on-Tez 生成（不测量 Tez 性能）；103 个查询全部由 Spark + Gluten/Velox 执行，不经 Hive。
- 负载定义是"同一份 SF100 ORC 表 + 同一批冻结 SQL + 同一套 Gluten 配置"，不随优化目标变化；如果要评估
  不同的 batch size、off-heap 比例或拆分 `GlutenPlugin` 的子开关，应作为另一个用例或优化变体。
- 不评估 Velox 的增量读、物化视图与多引擎混跑；这些属于后续优化变体的范围。

## 实测结果

以下数值来自 aarch64 单容器 Blue 运行 `46699206571`（base 变体）：24 张 decimal ORC 表（SF100）上的 Spark 3.5.2 + Gluten 1.3.0（Velox 后端）执行被冻结的 103 个 TPC-DS 查询（1 轮预热 + 3 轮测量）。回填本节后在同一棵代码树上重跑一次 Blue 作为 PR 正式证据，提交与运行一一对应。

x86_64 同口径在 Blue 运行 `49209753193`（base 变体，AMD EPYC 9654，varchar ORC 表）上跑通：`build` 1m47s（含容器里
现编 gflags/glog/re2）、`start` 28m32s（复用缓存数据）、`test` 5h44m21s，103 个查询全部成功、`row_counts` 三/四轮一致，
中位数合计 **1462.9 s**（最快 `q12` 8.30 s，最慢 `q4` 60.94 s）。它比 aarch64 的中位数合计 1966.4 s 低 19%，但这个对比
受「已知限制」里 x86_64 扫描回退的影响，不作为跨架构结论；x86_64 的完整逐查询表在运行产物
`benchmark_velox.json` / 报告里。

| 项目 | 结果 |
|---|---|
| 运行 | [`46699206571`](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46699206571)，aarch64，单容器 |
| 负载 | 24 张 decimal ORC 表（SF100，`tpcds_bin_partitioned_decimal_orc_100`，959,037,905 行） |
| 数据生成 | Hive-on-Tez 生成 24 张 decimal ORC 表（SF100），合计 959,037,905 行 |
| 原生库 | onebox bundle 的 `libgluten.so` / `libvelox.so` 解包到 `/opt/velox`，`spark.gluten.loadLibFromJar=false` 从目录加载；`ldd` 检查 0 个未解析依赖 |
| 加载器声明 | `spark.gluten.loadLibOS="CentOS Linux"` + `spark.gluten.loadLibOSVersion=8`（上游白名单无 openEuler） |
| 执行 | 412 次 `spark-sql` 进程，全部退出码 0 且各含唯一 `Time taken:` |
| 测量阶段墙钟 | 2026-12-01 23:21 – 2026-12-02 05:50 UTC，约 6.5 h |
| 预热轮（第 0 轮） | 合计 1988.9 s，单查询 3.97–163.68 s |
| 测量轮（第 1–3 轮） | 每轮合计 1974.6 / 1953.6 / 1966.8 s；103 项中位数合计 1966.4 s |
| 单查询中位数 | 最快 `q32` 3.95 s，最慢 `q4` 142.24 s，中位数 13.56 s |

| 查询 | 中位数 (s) | 预热 (s) | 3 轮样本 (s) | 返回行数（预热/3 轮测量） |
|---|---|---|---|---|
| `q1` | 11.94 | 12.89 | 12.12/11.94/11.68 | 100/100/100/100 |
| `q2` | 17.77 | 19.76 | 18.70/17.22/17.77 | 2513/2513/2513/2513 |
| `q3` | 9.25 | 8.83 | 9.27/8.35/9.25 | 100/100/100/100 |
| `q4` | 142.24 | 163.68 | 141.88/142.24/142.34 | 100/100/100/100 |
| `q5` | 17.20 | 18.89 | 17.92/17.20/17.20 | 100/100/100/100 |
| `q6` | 9.16 | 8.72 | 9.16/9.30/9.03 | 52/52/52/52 |
| `q7` | 11.89 | 12.44 | 11.89/11.55/11.90 | 100/100/100/100 |
| `q8` | 9.14 | 9.20 | 9.12/9.71/9.14 | 10/10/10/10 |
| `q9` | 14.95 | 15.01 | 14.40/14.95/15.18 | 1/1/1/1 |
| `q10` | 14.07 | 13.28 | 14.07/14.09/13.56 | 100/100/100/100 |
| `q11` | 91.16 | 90.55 | 91.52/91.16/91.14 | 100/100/100/100 |
| `q12` | 8.07 | 7.85 | 8.08/7.60/8.07 | 100/100/100/100 |
| `q13` | 11.90 | 11.85 | 11.80/12.17/11.90 | 1/1/1/1 |
| `q14a` | 46.62 | 44.83 | 45.79/46.62/47.82 | 100/100/100/100 |
| `q14b` | 40.59 | 41.72 | 41.21/39.73/40.59 | 100/100/100/100 |
| `q15` | 8.79 | 9.08 | 8.79/8.80/8.77 | 100/100/100/100 |
| `q16` | 18.58 | 18.19 | 18.58/19.20/18.36 | 1/1/1/1 |
| `q17` | 16.89 | 16.52 | 16.49/16.89/17.12 | 37/37/37/37 |
| `q18` | 18.06 | 17.70 | 17.69/18.19/18.06 | 100/100/100/100 |
| `q19` | 8.97 | 9.67 | 8.96/8.97/9.12 | 100/100/100/100 |
| `q20` | 7.97 | 8.34 | 7.97/7.77/8.34 | 100/100/100/100 |
| `q21` | 7.33 | 7.44 | 7.24/7.33/7.84 | 100/100/100/100 |
| `q22` | 15.33 | 15.15 | 15.44/15.33/15.06 | 100/100/100/100 |
| `q23a` | 41.72 | 39.49 | 41.77/41.72/41.40 | 1/1/1/1 |
| `q23b` | 44.22 | 42.48 | 44.94/44.22/42.63 | 100/100/100/100 |
| `q24a` | 44.10 | 43.92 | 44.10/44.02/44.51 | 187/187/187/187 |
| `q24b` | 43.50 | 43.51 | 43.50/43.50/44.00 | 30/30/30/30 |
| `q25` | 16.07 | 16.60 | 16.07/16.07/16.47 | 14/14/14/14 |
| `q26` | 11.34 | 11.38 | 11.23/11.34/11.47 | 100/100/100/100 |
| `q27` | 12.08 | 12.18 | 11.79/12.59/12.08 | 100/100/100/100 |
| `q28` | 19.83 | 20.44 | 19.83/19.76/20.35 | 1/1/1/1 |
| `q29` | 20.00 | 19.74 | 19.70/20.00/20.07 | 62/62/62/62 |
| `q30` | 17.55 | 16.78 | 17.94/17.09/17.55 | 100/100/100/100 |
| `q31` | 16.49 | 16.66 | 17.14/16.49/16.15 | 275/275/275/275 |
| `q32` | 3.95 | 3.97 | 3.95/3.96/3.88 | 0/0/0/0 |
| `q33` | 10.43 | 10.27 | 10.49/10.43/10.18 | 100/100/100/100 |
| `q34` | 13.56 | 13.43 | 13.79/13.42/13.56 | 2900/2900/2900/2900 |
| `q35` | 16.99 | 16.70 | 17.19/16.13/16.99 | 100/100/100/100 |
| `q36` | 11.15 | 11.20 | 11.29/10.93/11.15 | 100/100/100/100 |
| `q37` | 11.29 | 11.92 | 11.29/10.62/11.83 | 3/3/3/3 |
| `q38` | 33.11 | 32.65 | 33.32/33.11/32.76 | 1/1/1/1 |
| `q39a` | 11.88 | 11.46 | 11.74/12.12/11.88 | 7367/7367/7367/7367 |
| `q39b` | 11.13 | 11.52 | 12.24/11.13/11.10 | 297/297/297/297 |
| `q40` | 13.86 | 13.32 | 14.20/12.67/13.86 | 100/100/100/100 |
| `q41` | 6.41 | 6.95 | 5.49/6.67/6.41 | 100/100/100/100 |
| `q42` | 7.00 | 7.38 | 7.00/6.85/7.15 | 11/11/11/11 |
| `q43` | 9.95 | 9.55 | 9.95/10.16/9.50 | 100/100/100/100 |
| `q44` | 12.65 | 12.67 | 12.66/12.65/12.45 | 10/10/10/10 |
| `q45` | 9.50 | 9.37 | 9.74/9.49/9.50 | 100/100/100/100 |
| `q46` | 13.46 | 13.43 | 13.46/13.79/13.11 | 100/100/100/100 |
| `q47` | 16.69 | 16.32 | 16.83/16.20/16.69 | 100/100/100/100 |
| `q48` | 11.11 | 11.25 | 11.11/10.85/11.27 | 1/1/1/1 |
| `q49` | 16.61 | 15.94 | 17.21/16.61/16.54 | 100/100/100/100 |
| `q50` | 14.89 | 15.54 | 14.89/14.81/15.79 | 100/100/100/100 |
| `q51` | 17.18 | 17.30 | 18.20/16.93/17.18 | 100/100/100/100 |
| `q52` | 7.13 | 7.51 | 7.36/7.13/7.12 | 100/100/100/100 |
| `q53` | 10.70 | 10.95 | 10.61/10.70/10.70 | 100/100/100/100 |
| `q54` | 14.57 | 14.94 | 13.76/15.16/14.57 | 100/100/100/100 |
| `q55` | 7.28 | 7.14 | 7.35/6.88/7.28 | 100/100/100/100 |
| `q56` | 9.90 | 9.78 | 9.90/10.10/9.53 | 100/100/100/100 |
| `q57` | 16.25 | 16.20 | 16.25/16.70/16.01 | 100/100/100/100 |
| `q58` | 10.01 | 10.12 | 10.10/10.01/9.82 | 100/100/100/100 |
| `q59` | 14.26 | 14.77 | 13.90/14.66/14.26 | 100/100/100/100 |
| `q60` | 10.88 | 11.00 | 11.49/10.88/10.84 | 100/100/100/100 |
| `q61` | 11.47 | 11.19 | 12.28/11.47/11.19 | 1/1/1/1 |
| `q62` | 13.68 | 14.19 | 13.68/13.48/14.20 | 100/100/100/100 |
| `q63` | 10.79 | 10.72 | 10.85/10.53/10.79 | 100/100/100/100 |
| `q64` | 46.17 | 45.45 | 46.17/44.74/48.40 | 466/466/466/466 |
| `q65` | 16.87 | 16.87 | 17.14/16.87/16.23 | 100/100/100/100 |
| `q66` | 15.16 | 14.31 | 15.33/15.03/15.16 | 15/15/15/15 |
| `q67` | 23.10 | 22.73 | 23.24/23.10/22.59 | 100/100/100/100 |
| `q68` | 9.94 | 9.85 | 9.89/9.94/10.16 | 100/100/100/100 |
| `q69` | 12.17 | 12.89 | 12.49/11.80/12.17 | 100/100/100/100 |
| `q70` | 15.29 | 15.96 | 15.29/16.09/14.82 | 20/20/20/20 |
| `q71` | 12.74 | 13.78 | 14.28/12.13/12.74 | 59606/59606/59606/59606 |
| `q72` | 32.46 | 31.94 | 32.46/33.09/32.12 | 100/100/100/100 |
| `q73` | 11.24 | 11.94 | 11.24/11.02/11.30 | 58/58/58/58 |
| `q74` | 51.66 | 51.77 | 51.58/51.82/51.66 | 100/100/100/100 |
| `q75` | 48.34 | 47.25 | 48.54/43.64/48.34 | 100/100/100/100 |
| `q76` | 23.78 | 25.43 | 24.07/22.98/23.78 | 100/100/100/100 |
| `q77` | 13.06 | 13.18 | 13.11/12.85/13.06 | 100/100/100/100 |
| `q78` | 28.02 | 28.34 | 28.78/26.66/28.02 | 1/1/1/1 |
| `q79` | 10.53 | 10.80 | 10.80/10.24/10.53 | 100/100/100/100 |
| `q80` | 23.96 | 23.83 | 23.99/23.96/23.62 | 100/100/100/100 |
| `q81` | 16.43 | 16.20 | 16.65/16.42/16.43 | 100/100/100/100 |
| `q82` | 11.65 | 11.65 | 11.65/10.92/11.76 | 14/14/14/14 |
| `q83` | 10.22 | 10.96 | 10.40/10.22/10.17 | 100/100/100/100 |
| `q84` | 8.00 | 8.63 | 8.40/7.71/8.00 | 100/100/100/100 |
| `q85` | 22.36 | 22.61 | 22.05/22.42/22.36 | 50/50/50/50 |
| `q86` | 10.88 | 9.93 | 10.88/11.41/10.40 | 100/100/100/100 |
| `q87` | 32.86 | 32.23 | 32.87/32.57/32.86 | 1/1/1/1 |
| `q88` | 36.23 | 37.08 | 35.39/36.23/36.73 | 1/1/1/1 |
| `q89` | 11.51 | 11.58 | 11.36/11.54/11.51 | 100/100/100/100 |
| `q90` | 16.07 | 16.05 | 16.09/16.07/15.66 | 1/1/1/1 |
| `q91` | 10.71 | 10.69 | 10.60/11.24/10.71 | 30/30/30/30 |
| `q92` | 8.42 | 8.20 | 8.38/8.42/8.59 | 1/1/1/1 |
| `q93` | 16.15 | 15.69 | 16.14/16.36/16.15 | 100/100/100/100 |
| `q94` | 24.14 | 23.92 | 24.14/24.20/24.02 | 1/1/1/1 |
| `q95` | 33.92 | 33.30 | 33.01/34.62/33.92 | 1/1/1/1 |
| `q96` | 11.52 | 11.50 | 11.52/11.11/11.60 | 1/1/1/1 |
| `q97` | 13.16 | 13.68 | 13.31/13.16/13.02 | 1/1/1/1 |
| `q98` | 9.95 | 9.69 | 10.09/9.40/9.95 | 30579/30579/30579/30579 |
| `q99` | 13.25 | 13.58 | 13.61/13.25/13.25 | 100/100/100/100 |
