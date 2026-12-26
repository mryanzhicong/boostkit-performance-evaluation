# Hive 3.1.0 TPC-DS 100G 性能测试

本用例在 x86_64、aarch64 上使用同一套上游 Apache Hive `3.1.0` + Tez `0.10.0` + Hadoop `3.2.0` + ZooKeeper `3.6.2` 与 MariaDB。构建、服务启动、数据生成和 99 条查询都在本次任务的 openEuler 24.03 LTS SP4 私有容器内完成；容器规格固定为 64 vCPU、256 GiB 内存，按宿主拓扑绑定 NUMA（aarch64 绑 1 个 NUMA 节点，x86_64 绑 2 个 NUMA 节点），不启用特权模式，也不修改宿主机任何内核或系统参数。测试采用 `hive-testbench-hdp3` 的 TPC-DS SF=100（24 张 ORC 分区表，HDFS 1 副本）与 `sample-queries-tpcds/` 下的 99 条查询。

软件入口为 `hive_test.sh`；Framework 按 `case.yaml` 调用 `scripts/builders/dispatch.sh` 和 `scripts/stages/`。`base` 构建上游原版（不含 OmniOperator、AppCDS）；`optimized` 尚未实现，选择后以退出码 10 明确失败，不会回退到基础版，也不会写出 `build_variant.json`。

## 软件与测试工具

| 项目 | 来源与版本 | 位置 |
|---|---|---|
| Apache Hive | [Apache 归档](https://archive.apache.org/dist/hive/hive-3.1.0/apache-hive-3.1.0-bin.tar.gz) `3.1.0`，SHA-256 `f90b5988d4d81dafa97fa3059cfbb89ac6c8c1015b34b20f1e72902ddbb9927e` | `${PERF_WORK_DIR}/packages/hive/apache-hive-3.1.0-bin` |
| Apache Tez | [华为云镜像](https://repo.huaweicloud.com/apache/tez/0.10.0/apache-tez-0.10.0-bin.tar.gz)（备 `archive.apache.org`）`0.10.0`，SHA-512 `bfdd65d031bf92b078237e6653c3a918eec18641981b17461c7d1faeefcfae9c84ab3bee64622bc15f1e5c647e292e3aa0df004fd6da2cf1f85caad91b94755e` | `${PERF_WORK_DIR}/packages/tez/apache-tez-0.10.0-bin`；重打包后上传 HDFS `/apps/tez/tez.tar.gz` |
| Apache Hadoop | [Apache 归档](https://archive.apache.org/dist/hadoop/common/hadoop-3.2.0/hadoop-3.2.0.tar.gz) `3.2.0`，SHA-256 `226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64` | `${PERF_WORK_DIR}/packages/hadoop/hadoop-3.2.0` |
| Apache ZooKeeper | [华为云镜像](https://repo.huaweicloud.com/apache/zookeeper/zookeeper-3.6.2/apache-zookeeper-3.6.2-bin.tar.gz)（备 `archive.apache.org`）`3.6.2`，SHA-256 `476f6fce10f9528e3a4ad00e6cd1714563f602dd4924db78e506c0df28fea1e5` | `${PERF_WORK_DIR}/packages/zookeeper/apache-zookeeper-3.6.2-bin` |
| OpenJDK 8 | AdoptOpenJDK `8u252-b09`：`aarch64`（SHA-256 `536bf397d98174b376da9ed49d2f659d65c7310318d8211444f4b7ba7c15e453`）与 `x86_64`（SHA-256 `2b59b5282ff32bce7abba8ad6b9fde34c15a98f949ad8ae43e789bbd78fc8862`） | `${PERF_WORK_DIR}/packages/java/jdk8u252-b09` |
| JDBC / Snappy JNI | Maven Central `mysql-connector-java-5.1.49.jar`（SHA-1 `cf76d2e4c9c3782a85c15c87bec5772b34ffd0e5`）、`snappy-java-1.1.10.5.jar`（SHA-1 `ac605269f3598506196e469f1fb0d7ed5c55059e`） | 分别复制到 `$HIVE_HOME/lib/` 与重打包的 `tez.tar.gz` 根目录 |
| MariaDB | openEuler 24.03 源 `mariadb-server`、`mariadb` | 容器内 `dnf` 安装，实际版本写入 `versions.json` |
| hive-testbench | GitCode `helloxteen_/OmniOperatorDebugAgent` `tpcds` release：`hive-testbench-hdp3-arm.zip`（SHA-256 `11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de`）、`hive-testbench-hdp3-x86.zip`（SHA-256 `7248c0f9d3d4dfe8435cd6e8137c2023ed8008dcf9bc2d55ff7f2427699b81ee`） | `${PERF_WORK_DIR}/hive-testbench`（使用 `tpcds-gen`、`settings`、`ddl-tpcds`、`sample-queries-tpcds`、`tpcds-setup.sh`） |
| 容器镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取 `/home/runner/software/openEuler-24.03-LTS-SP4/`；缺失时下载到 `${PERF_WORK_DIR}` |

以上软件包均优先从本地缓存目录读取（依次检查 `${HIVE_OFFLINE_DIR}` 默认 `/home/runner/software/hive`、`${HIVE_OFFLINE_DIR}/packages`、`/home/runner/software/{zookeeper,hadoop,tez,jdk,tpcds}` 与 `/home/runner/software/spark/packages`），校验通过才命中，缺失时再从上游地址下载到 `${PERF_WORK_DIR}/downloads/` 并做摘要校验，全部来源与摘要记入 `${RESULTS_DIR}/sources.json`。

## 本地依赖（离线预置）

依赖目录是只读输入：`/home/runner/software/hive/`（根目录）与 `/home/runner/software/hive/packages/`
两处等价，命中判定为**文件名相同且发布摘要逐字相符**，只靠文件名不算命中；命中时打印
`[deps] reuse local <组件>: <绝对路径>`，缺失时打印下载地址并在失败时给出台账要求的预置路径与期望
摘要，`scripts/assets.py download` 以非零退出，`base.sh` 随之返回退出码 30。
Runner `121.37.54.42` 上一次预置即可（之后 build 全程不联网），按架构取对应文件：

| 项目 | 文件名 | 来源 URL | 算法·摘要 | 预置位置 |
|---|---|---|---|---|
| Apache Hadoop | `hadoop-3.2.0.tar.gz` | https://archive.apache.org/dist/hadoop/common/hadoop-3.2.0/hadoop-3.2.0.tar.gz | sha256 `226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64` | `/home/runner/software/hive/` |
| Apache Hive | `apache-hive-3.1.0-bin.tar.gz` | https://archive.apache.org/dist/hive/hive-3.1.0/apache-hive-3.1.0-bin.tar.gz | sha256 `f90b5988d4d81dafa97fa3059cfbb89ac6c8c1015b34b20f1e72902ddbb9927e` | 同上 |
| Apache Tez | `apache-tez-0.10.0-bin.tar.gz` | https://repo.huaweicloud.com/apache/tez/0.10.0/apache-tez-0.10.0-bin.tar.gz （备 `archive.apache.org`） | sha512 `bfdd65d031bf92b078237e6653c3a918eec18641981b17461c7d1faeefcfae9c84ab3bee64622bc15f1e5c647e292e3aa0df004fd6da2cf1f85caad91b94755e` | 同上 |
| Apache ZooKeeper | `apache-zookeeper-3.6.2-bin.tar.gz` | https://repo.huaweicloud.com/apache/zookeeper/zookeeper-3.6.2/apache-zookeeper-3.6.2-bin.tar.gz （备 `archive.apache.org`） | sha256 `476f6fce10f9528e3a4ad00e6cd1714563f602dd4924db78e506c0df28fea1e5` | 同上 |
| OpenJDK 8（aarch64） | `OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz` | https://github.com/AdoptOpenJDK/openjdk8-binaries/releases/download/jdk8u252-b09/OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz | sha256 `536bf397d98174b376da9ed49d2f659d65c7310318d8211444f4b7ba7c15e453` | `/home/runner/software/hive/`（或 `/home/runner/software/jdk/`） |
| OpenJDK 8（x86_64） | `OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz` | https://github.com/AdoptOpenJDK/openjdk8-binaries/releases/download/jdk8u252-b09/OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz | sha256 `2b59b5282ff32bce7abba8ad6b9fde34c15a98f949ad8ae43e789bbd78fc8862` | 同上 |
| MySQL Connector/J | `mysql-connector-java-5.1.49.jar` | https://repo1.maven.org/maven2/mysql/mysql-connector-java/5.1.49/mysql-connector-java-5.1.49.jar | sha1 `cf76d2e4c9c3782a85c15c87bec5772b34ffd0e5` | 同上 |
| snappy-java（Tez 跨架构） | `snappy-java-1.1.10.5.jar` | https://repo1.maven.org/maven2/org/xerial/snappy/snappy-java/1.1.10.5/snappy-java-1.1.10.5.jar | sha1 `ac605269f3598506196e469f1fb0d7ed5c55059e` | 同上 |
| hive-testbench（aarch64） | `hive-testbench-hdp3-arm.zip` | https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases/download/tpcds/hive-testbench-hdp3-arm.zip | sha256 `11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de` | `/home/runner/software/hive/`（或 `/home/runner/software/tpcds/`） |
| hive-testbench（x86_64） | `hive-testbench-hdp3-x86.zip` | https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases/download/tpcds/hive-testbench-hdp3-x86.zip | sha256 `7248c0f9d3d4dfe8435cd6e8137c2023ed8008dcf9bc2d55ff7f2427699b81ee` | 同上 |
| 容器基础镜像 | `openEuler-docker.<arch>.tar.xz` + 同名 `.sha256sum` | https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/ | 以随归档发布的 `.sha256sum` 为准 | `/home/runner/software/openEuler-24.03-LTS-SP4/` |
| Apache Spark | —（**非本用例依赖**） | 不下载 | — | 仅 `/home/runner/software/spark/packages` 作为同机共用缓存被探测 |

预置命令（宿主机执行一次；已存在则 `curl -f` 直接失败，不会截断既有文件）：

```bash
sudo install -d -m 0755 /home/runner/software/hive /home/runner/software/openEuler-24.03-LTS-SP4
cd /home/runner/software/hive

# 两个架构都预置，Runner 只取自己那份；也可只放对应架构
sudo curl -fSL --retry 3 -O https://archive.apache.org/dist/hadoop/common/hadoop-3.2.0/hadoop-3.2.0.tar.gz
sudo curl -fSL --retry 3 -O https://archive.apache.org/dist/hive/hive-3.1.0/apache-hive-3.1.0-bin.tar.gz
sudo curl -fSL --retry 3 -O https://repo.huaweicloud.com/apache/tez/0.10.0/apache-tez-0.10.0-bin.tar.gz
sudo curl -fSL --retry 3 -O https://repo.huaweicloud.com/apache/zookeeper/zookeeper-3.6.2/apache-zookeeper-3.6.2-bin.tar.gz
sudo curl -fSL --retry 3 -O https://repo1.maven.org/maven2/mysql/mysql-connector-java/5.1.49/mysql-connector-java-5.1.49.jar
sudo curl -fSL --retry 3 -O https://repo1.maven.org/maven2/org/xerial/snappy/snappy-java/1.1.10.5/snappy-java-1.1.10.5.jar
sudo curl -fSL --retry 3 -O https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases/download/tpcds/hive-testbench-hdp3-arm.zip
sudo curl -fSL --retry 3 -O https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases/download/tpcds/hive-testbench-hdp3-x86.zip
sudo curl -fSL --retry 3 -O https://github.com/AdoptOpenJDK/openjdk8-binaries/releases/download/jdk8u252-b09/OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz
sudo curl -fSL --retry 3 -O https://github.com/AdoptOpenJDK/openjdk8-binaries/releases/download/jdk8u252-b09/OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz

# 校验（算法与上表一致；任一行 FAILED 即中止预置）
sha256sum -c <<'EOF'
226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64  hadoop-3.2.0.tar.gz
f90b5988d4d81dafa97fa3059cfbb89ac6c8c1015b34b20f1e72902ddbb9927e  apache-hive-3.1.0-bin.tar.gz
476f6fce10f9528e3a4ad00e6cd1714563f602dd4924db78e506c0df28fea1e5  apache-zookeeper-3.6.2-bin.tar.gz
536bf397d98174b376da9ed49d2f659d65c7310318d8211444f4b7ba7c15e453  OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz
2b59b5282ff32bce7abba8ad6b9fde34c15a98f949ad8ae43e789bbd78fc8862  OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz
11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de  hive-testbench-hdp3-arm.zip
7248c0f9d3d4dfe8435cd6e8137c2023ed8008dcf9bc2d55ff7f2427699b81ee  hive-testbench-hdp3-x86.zip
EOF
sha512sum -c <<'EOF'
bfdd65d031bf92b078237e6653c3a918eec18641981b17461c7d1faeefcfae9c84ab3bee64622bc15f1e5c647e292e3aa0df004fd6da2cf1f85caad91b94755e  apache-tez-0.10.0-bin.tar.gz
EOF
sha1sum -c <<'EOF'
cf76d2e4c9c3782a85c15c87bec5772b34ffd0e5  mysql-connector-java-5.1.49.jar
ac605269f3598506196e469f1fb0d7ed5c55059e  snappy-java-1.1.10.5.jar
EOF

# 基础镜像：连同官方 .sha256sum 一起放到同一目录，再按文件名校验后 docker load
sudo curl -fSL -O https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/openEuler-docker.aarch64.tar.xz
sudo curl -fSL -O https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/openEuler-docker.aarch64.tar.xz.sha256sum
cd /home/runner/software/openEuler-24.03-LTS-SP4 && sha256sum -c openEuler-docker.aarch64.tar.xz.sha256sum
```

**联网点与离线替代**。整条流水线只有两处会出网：①`scripts/assets.py download` 访问上表 URL；
②容器内 `dnf install -y python3 mariadb-server mariadb procps-ng util-linux coreutils findutils tar
gzip unzip xz which hostname shadow iproute make gcc libaio openssl-libs zlib`（MariaDB 服务端与客户端
就在这里安装，`schematool -initSchema` 只是本地建表，不联网；源已换到 `repo.huaweicloud.com/openeuler`
或内网 `mirrors.tools.huawei.com`）。`docker load` 用本地归档，不出网。完全离线的两种做法：

1. **预装镜像（推荐）**：把上面 dnf 清单与 MariaDB 打进 Runner 自建镜像，并在镜像里用
   `createrepo_c` 生成 `file:///opt/rpm-repo` 本地仓库替换 `/etc/yum.repos.d/openEuler.repo`，
   这样 build 阶段的 `dnf install` 也不出网，脚本无需改动（镜像同样按 `.sha256sum` 预置到
   `/home/runner/software/openEuler-24.03-LTS-SP4/`）。
2. **本地 RPM 目录**：把同一批 RPM 预置到 `/home/runner/software/hive/rpms/`，容器起来后在
   `dnf install` 之前执行 `dnf -y --disablerepo='*' install /home/runner/software/hive/rpms/*.rpm`
   （依赖不全时退回 `rpm -Uvh --nodeps`）。当前 Hive 的 `base.sh` 只走 dnf、没有本地回退分支，
   该目录需要人工挂载并在 build 前执行；Celeborn 用例已实现同类回退，可作为后续对齐的模板。


## 构建与容器

构建前，`scripts/assets.py preflight` 在宿主机校验可用 CPU（≥ 64）、可用内存（≥ 256 GiB）和 `${PERF_WORK_DIR}` 可用磁盘（SF=100、1 副本要求 ≥ 200 GiB），并将结果写入 `preflight.json`。同时依据 `/sys/devices/system/node/node*/cpulist` 自动解析 NUMA 绑核方案：aarch64 默认取 1 个 NUMA 节点（`HIVE_NUMA_NODES=1`，如 Kunpeng 950 单节点 96 核/384 GiB 解析为 `--cpuset-cpus=0-63 --cpuset-mems=0`）；x86_64 默认取 2 个 NUMA 节点（`HIVE_NUMA_NODES=2`，如 EPYC 9654 每节点 48 核/192 GiB 在 node 0 与 node 1 各均分取前 32 核并设置 `--cpuset-mems=0-1`）。如需显式指定，可通过环境变量 `HIVE_CPUSET`、`HIVE_MEMSET` 覆盖。

脚本读取 `openEuler-docker.<架构>.tar.xz` 与 `.sha256sum`，校验 SHA-256 后执行 `docker load --input "${ARCHIVE}"`，再核对镜像架构与 `/etc/os-release` 确认为 openEuler 24.03 LTS SP4。容器名为 `boostkit-hive-<架构>-<运行 ID>`，采用 `--network bridge --hostname server1` 彻底隔离所有 Hadoop/YARN/ZooKeeper/MariaDB/Hive 端口；`${PERF_WORK_DIR}`、`${RESULTS_DIR}` 以原路径读写挂载，`${CASE_DIR}` 只读挂载；容器设置 `--cpus=64`、`--memory=256g`、`--memory-swap=256g`、`--ulimit nofile=655350:655350`、`--ulimit nproc=65535:65535`、`--ulimit memlock=-1:-1`，不启用特权模式，不修改宿主机任何配置。

如果工作流设置 `PERF_PROXY`，容器只读挂载 `${HIVE_CA_ANCHORS_DIR}`（默认 `/home/runner/software/anchors`）到 `/etc/pki/ca-trust/source/anchors`，注入 `http_proxy`/`https_proxy` 与 `NO_PROXY=localhost,127.0.0.1,server1`，运行 `update-ca-trust extract`，并在容器内 `dnf` 中传入 `--setopt=proxy=${PERF_PROXY}`。容器内的 `/etc/yum.repos.d/openEuler.repo` 换源到 `repo.huaweicloud.com/openeuler`（仅存在该文件时执行），不影响宿主机。

下面是存在代理证书时的容器启动命令形态；无代理时去掉证书目录的 `--mount`、代理环境变量和 `update-ca-trust extract`：

```bash
docker run --detach --name "${HIVE_CONTAINER_NAME}" \
  --hostname server1 \
  --network bridge \
  --label "boostkit.hive.run-id=${PERF_RUN_ID}" \
  --cpus="${HIVE_CONTAINER_CPUS}" \
  --memory="${HIVE_CONTAINER_MEMORY}" \
  --memory-swap="${HIVE_CONTAINER_MEMORY_SWAP}" \
  --cpuset-cpus="${HIVE_CPUSET}" \
  --cpuset-mems="${HIVE_MEMSET}" \
  --ulimit "nofile=${HIVE_NOFILE}:${HIVE_NOFILE}" \
  --ulimit "nproc=${HIVE_NPROC}:${HIVE_NPROC}" \
  --ulimit "memlock=-1:-1" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount "type=bind,source=${CASE_DIR},target=${CASE_DIR},readonly" \
  --mount "type=bind,source=${HIVE_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly" \
  -e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}" \
  -e "NO_PROXY=localhost,127.0.0.1,server1" -e "no_proxy=localhost,127.0.0.1,server1" \
  "${HIVE_IMAGE}" sleep infinity

docker exec "${HIVE_CONTAINER_NAME}" update-ca-trust extract
docker exec "${HIVE_CONTAINER_NAME}" sed -i \
  -e '/^meta/ s/^\(.*\)$/#\1/g' \
  -e 's,repo.openeuler.org,repo.huaweicloud.com/openeuler,g' \
  /etc/yum.repos.d/openEuler.repo
```

容器内由 `scripts/builders/base.sh` 安装依赖，再由 `scripts/runtime.py install` 完成解压、重编、配置和版本校验。容器内会创建与宿主机 Runner 同 UID/GID（`BENCH_UID:BENCH_GID`）的非 root 用户 `bench`，所有 ZooKeeper、Hadoop、Hive、Tez 与 TPC-DS 进程均通过 `runuser -u bench` 运行，MariaDB 以 `mysql` 用户运行；每个阶段（含异常退出）结束时都将 `${PERF_WORK_DIR}` 与 `${RESULTS_DIR}` 属主归还 Runner，并保持 `${PERF_WORK_DIR}/tmp` 权限为 `1777`。归还属主时排除 `${PERF_WORK_DIR}/runtime/mariadb`：该目录属于 `mysql` 用户，递归改成 Runner 会让 MariaDB 报 `errno 13`，随后 Metastore 重启失败并报 `Required table missing: GLOBAL_PRIVS`。

基础版在容器内执行的关键构建命令如下：

```bash
dnf install -y python3 mariadb-server mariadb procps-ng util-linux coreutils \
  findutils tar gzip unzip xz which hostname shadow iproute make gcc \
  libaio openssl-libs zlib

# 重编 hive-testbench 的 dsdgen（g_szCommandLine[201] -> 4096、空指针保护、-fcommon）
make -f makefile clean
make -f makefile dsdgen CC=gcc \
  CFLAGS="-D_FILE_OFFSET_BITS=64 -D_LARGEFILE_SOURCE -DYYDEBUG -DLINUX -fcommon -O2"
jar cf lib/dsdgen.jar tools
./dsdgen -dir "${PERF_WORK_DIR}/dsdgen-probe/..." -table call_center \
  -force Y -scale 100 -parallel 100 -child 1

# 安装 JDBC 与 Tez 客户端 jar（保持 HADOOP_CLASSPATH 未设置），并剥离 hive-exec 内嵌 Guava 19
cp mysql-connector-java-5.1.49.jar "${HIVE_HOME}/lib/"
cp "${TEZ_HOME}"/tez-*.jar "${TEZ_HOME}"/lib/tez-*.jar "${HIVE_HOME}/lib/"
# Python zipfile 过滤 hive-exec-*.jar 中 com/google/common/* 类并原子替换

java -version && hadoop version && hive --version && mariadb --version
```

配置写入时完整覆盖参考手册 §4.5–§4.7、§5.4（`dfs.datanode.max.transfer.threads=16384` 与 `replace-datanode-on-failure`）和 §5.5 的全部 29 项 Hive/Tez 服务端参数（包括 `hive.auto.convert.join.noconditionaltask.size=5798205849`、`hive.tez.auto.reducer.parallelism=true`、`hive.tez.cartesian-product.enabled=true`、`hive.optimize.index.filter=true`、`hive.tez.java.opts` G1GC+UseNUMA 等）；YARN 资源配额固定为 64 vCore / 230000 MB（`HIVE_YARN_MEMORY_MB` 可覆盖），`capacity-scheduler.xml` 将 `yarn.scheduler.capacity.maximum-am-resource-percent` 调整为 `0.5`，Timeline Server 使用 `MemoryTimelineStore` 规避 aarch64 缺失 `leveldbjni`。`tez-site.xml` 同步写入 `tez.am.resource.memory.mb` 与按容器 80% 计算的 `tez.am.launch.cmd-opts`（7168 MB 对应 `-Xmx5734m -XX:+UseG1GC -XX:+ExitOnOutOfMemoryError`），避免上游 Tez 0.10.0 默认 `-Xmx1024m` 导致复杂 DAG（如 `query14`）AM 堆耗尽；`hive-site.xml` 设置 `hive.server2.materializedviews.registry.impl=DUMMY`，防止每次 `hive` CLI 启动时后台物化视图注册线程额外泄漏一个空闲 Tez AM。

`start` 阶段复用同一个容器执行 `scripts/runtime.py start`，依次拉起并逐项等待真实就绪：ZooKeeper（`2181`）→ HDFS NameNode 格式化与 NameNode/DataNode 启动（`9000` + `hdfs dfsadmin -safemode wait`）→ YARN ResourceManager/NodeManager/TimelineServer（`8088` + REST API 确认存在 `RUNNING` 节点）→ MariaDB（`3306`，UTF-8、`max_connections=1000` 并创建 `hive` 库与容器内专用账号）→ `schematool -dbType mysql -initSchema` → Hive Metastore（`9083`）→ HiveServer2（`10000`）。随后解包 `$TEZ_HOME/share/tez.tar.gz`，移除旧版 `snappy-java-1.0.*.jar`，放入跨架构 `snappy-java-1.1.10.5.jar`，重打包上传至 HDFS `/apps/tez/tez.tar.gz`，创建并赋权 `/tmp`（`1777`）与 `/user/hive/warehouse`（`777`）。

Metastore 的 JDBC URL 设置 `useInformationSchema=true`，让 Connector/J 通过 MariaDB 的 `INFORMATION_SCHEMA.TABLES` 查找 `schematool` 已创建的 `SEQUENCE_TABLE`。服务就绪检查通过 `beeline` 在 `boostkit_hive_smoke` 库用三行数据执行 `INSERT OVERWRITE` 动态分区写入，校验两个普通分区、一个 NULL 默认分区和三行查询结果，再添加一组主键、外键并删除探测库。失败时在 `start` 阶段退出，日志写入 `${RESULTS_DIR}/start-logs/hive-tez-smoke.log`。

随后，`start` 在临时 `boostkit_tpcds_plan_check` 库创建 24 张空 ORC 表，应用正式造数使用的约束，并以正式查询的 Hive/Tez 会话参数对 99 个 SQL 文件中的 103 条语句执行 `EXPLAIN`。这一步只编译计划。SQL 编译或 CBO 约束列解析失败时，任务会在生成 SF=100 数据前退出。检查脚本为 `${PERF_WORK_DIR}/tpcds-plan-check.sql`，计划输出保存在 `${RESULTS_DIR}/start-logs/tpcds-plan-check.log`。探测成功后删除临时库。

执行结束后，`stop` 阶段先在容器内运行 `scripts/runtime.py collect` 保存脱敏后的有效配置、各组件日志、`ss -lnt` 和 `ps -ef` 到 `${RESULTS_DIR}/diagnostics/`，再核对 `boostkit.hive.run-id` 标签后执行 `docker stop --time 120` 与 `docker rm`。宿主机挂载的工作目录与结果目录不随容器删除。

## 数据准备与测试

`test` 阶段复用同一容器执行 `scripts/runtime.py test`。若 `${HIVE_DB_NAME}` 指定的数据库不存在，则在 `${PERF_WORK_DIR}/hive-testbench` 内执行：

```bash
HIVE_DB_NAME=tpcds_bin_partitioned_decimal_orc_100 DEBUG_SCRIPT=1 bash -e tpcds-setup.sh 100
```

构建阶段将两个架构的造数脚本接到同一个 `HIVE_DB_NAME`，并用 `hive --database "${HIVE_DB_NAME}" -f ddl-tpcds/bin_partitioned/add_constraints.sql --hivevar DB="${HIVE_DB_NAME}"` 在目标库应用约束。约束脚本先完成 14 项列类型变更，再添加原有的 145 项约束，防止键引用旧的列描述符。客户 ID 的唯一约束使用 `ADD CONSTRAINT … UNIQUE`，避免再次变更列定义。造数、装载或应用约束失败时，`test` 立即退出，详细输出保存在 `${RESULTS_DIR}/test-logs/data-generation.log`。

数据生成完成后，脚本逐表验证全部 24 张 TPC-DS 表齐全、`show create table` 的输入格式是 `org.apache.hadoop.hive.ql.io.orc.OrcInputFormat` 且 `select count(*)` 均大于 0，连同数据生成耗时和 `hdfs dfs -du -s -h` 结果一并写入 `${RESULTS_DIR}/dataset.json`。再次执行时，已有目标库需具备本次任务的 `dataset.json`，并重新通过逐表校验。

正式测试按单轮、不清宿主机页缓存（热缓存口径）执行 `sample-queries-tpcds/query1.sql` … `query99.sql` 共 99 条 SQL，单条超时默认 1800 秒（超时按进程组终止）。在上游 Hive 3.1.0 上直接套用 §5.6 / §7.3 有三类查询无法完成，脚本按下面的固定口径规避，保证 99 条查询用同一套参数跑完：

- **全局关闭动态分区裁剪**：`hive.tez.dynamic.partition.pruning=false`。开启时 `query14` 卡死在 DAG 初始化（AM 线程停在 `HiveSplitGenerator → DynamicPartitionPruner → LinkedBlockingQueue.take`，YARN 侧 0% 进度、只剩 AM 容器），关闭后同一 SQL 约 160 秒完成。
- **窗口函数查询统一调整 reducer 规模**：对 `query36`、`query44`、`query49`、`query51`、`query53`、`query63`、`query67`、`query70`、`query86` 追加 `hive.exec.reducers.bytes.per.reducer=4294967296`。默认参数下这些 PTF 查询的reducer 会分到空哈希分区，`PTFRowContainer.first()` 抛空指针（`query53` 在 CRC aarch64 Runner、`query63` 在 Blue aarch64 Runner 上先后复现）；减少 reducer 数量后各自约 34/27 秒完成，结果集不变。构建阶段会核对 SQL 集合中带 `over (` 的查询与 `PTF_QUERY_NAMES` 一致，不一致直接失败。
- **`query72` 单独重新开启 DPP**：`query72` 关闭 DPP 时会长时间停在 74.4%（64 vCore 下超过 35 分钟），开启 DPP 后同一 SQL 508 秒完成，因此该条在全局关闭 DPP 之后再单独覆盖为 `true`（后写的 `--hiveconf` 生效），`query14` 仍保持关闭。
- **单条超时覆盖**：`query64` 的 cross product 计划在冷缓存 64 vCore 上曾跑到 68 分钟仍停在 65.8%，单条预算放宽到 7200 秒（`QUERY_TIMEOUT_OVERRIDES`）；热缓存下实测 72 秒，预算只作兜底。`query72` 在容器栈上 DAG 初始化本身就要约 10 分钟（首个任务上报前），508 秒是 64 vCore 本地实测，单条预算放宽到 3600 秒。

客户端同时监视当前查询的 Tez 会话：若 YARN 显示进度一直低于 5% 且在 `HIVE_DAG_INIT_STALL_SECONDS`（默认 600 秒）内没有推进，判定为 DAG 初始化卡死；若进度在任意水平上连续 `HIVE_DAG_FLAT_STALL_SECONDS`（默认 1800 秒）没有推进，同样判定为卡死。卡死会杀掉该查询后按 `HIVE_QUERY_RETRIES`（默认 1）重试一次；除超时与卡死外，查询本身失败（非 0 返回码，例如 PTF 空分区 NPE 这类依赖调度结果的偶发失败）同样重试一次。`query72` 的 DAG 初始化在容器栈上会长时间停在 5% 以下（实测约 10 分钟），因此只有它关闭 5% 规则、只受 1800 秒冻结规则约束（`QUERY_INIT_STALL_OVERRIDES`）。`timings.jsonl` 的 `attempts` / `stalled` 字段记录实际重试次数。每条 SQL 的完整命令（含上述覆盖项）如下：

```bash
hive --database tpcds_bin_partitioned_decimal_orc_100 \
  --hiveconf hive.execution.engine=tez \
  --hiveconf hive.cbo.enable=true \
  --hiveconf hive.exec.compress.intermediate=true \
  --hiveconf hive.tez.container.size=7168 \
  --hiveconf tez.am.resource.memory.mb=7168 \
  --hiveconf tez.task.resource.memory.mb=7168 \
  --hiveconf tez.runtime.io.sort.mb=128 \
  --hiveconf tez.am.container.reuse.enabled=true \
  --hiveconf hive.merge.tezfiles=true \
  --hiveconf hive.exec.reducers.max=200 \
  --hiveconf hive.map.aggr=true \
  --hiveconf hive.vectorized.execution.enabled=true \
  --hiveconf hive.auto.convert.join=true \
  --hiveconf hive.auto.convert.join.noconditionaltask=true \
  --hiveconf hive.convert.join.bucket.mapjoin.tez=false \
  --hiveconf hive.cli.tez.session.async=false \
  --hiveconf hive.fetch.task.conversion=none \
  --hiveconf hive.tez.dynamic.partition.pruning=false \
  --hiveconf hive.session.id="${sqlname}" \
  -f "${PERF_WORK_DIR}/hive-testbench/sample-queries-tpcds/${sqlname}.sql"
```

每条查询以客户端墙钟耗时（`time.monotonic()` 毫秒精度）记录到 `summary.csv`，输出行数记入 `timings.jsonl`，完整 stderr 保存到 `sql-logs/${sqlname}.log`。查询返回非零、超时或日志出现致命错误时，脚本保存该条记录并立即退出。成功运行仍须由解析器校验全部 99 条查询。

### 与参考手册的差异

参考文档：`/root/hive/hive-container-100g-tpcds-test-guide.md`。

| 差异 | 当前做法与原因 |
|---|---|
| 镜像与部署 | 手册假设使用内网预构建镜像 `bdimg_64t256g`；本用例改为官方 openEuler 24.03 LTS SP4 镜像在容器内从零部署，并固定全部上游包校验值，保证两架构可复现。 |
| 容器网络与特权 | 手册使用 `--network host`、`--privileged` 和 root；本用例改为 `--network bridge --hostname server1`、无特权模式和非 root `bench` 用户，彻底隔离全部组件端口并满足仓库安全边界。 |
| 宿主机调优 | 手册要求改 BIOS、SELinux、swapoff、`sysctl`、`limits.conf`、firewalld；本用例全部不做，仅将宿主机现状只读记录到 `kernel-state.txt`。 |
| 容器 NUMA 绑核 | 手册要求 64U/256G 单 NUMA；实测 x86_64 Runner（EPYC 9654）每 NUMA 节点仅 48 核/192 GiB 无法容纳，改为 aarch64 绑 1 个 NUMA 节点（`mems=0`）、x86_64 绑 2 个 NUMA 节点（`mems=0-1`），各自在最小 NUMA 集合内绑定 64 核。 |
| HDFS 副本数 | 手册为 4 块 NVMe 配 3 副本；单机单盘目录下 3 副本无容灾意义且增加 2/3 空间与写入耗时，默认改为 `HIVE_REPLICATION=1`（支持环境变量覆盖）。 |
| 数据库名与 Schema | 手册与 x86_64 压缩包默认使用 `tpcds_bin_partitioned_varchar_orc_100`，aarch64 压缩包默认使用 `tpcds_bin_partitioned_decimal_orc_100`；两包的表定义及查询相同，本用例在两个架构上统一使用 `tpcds_bin_partitioned_decimal_orc_100`。 |
| 缓存与轮次 | 手册建议每轮前清宿主机 `drop_caches`；本用例不操作宿主机缓存，采用单轮热缓存口径，结果不可与冷缓存测试直接混比。 |
| Tez 与原生库 | 手册依赖内网 ARM 定制包及 `snappy-java-1.0.5`、`leveldbjni-1.8`；本用例使用官方 Apache Tez 0.10.0 重打 `share/tez.tar.gz` 替换跨架构 `snappy-java-1.1.10.5.jar`，Timeline Server 使用 `MemoryTimelineStore`，并容器内重编 `dsdgen` 修复长路径 201 字节缓冲段错误。 |
| 无法完成的查询 | 手册未给出 `query14` / `query53` / `query63` / `query72` 在 64 vCore 下的规避方式。本用例关闭 DPP（`query14`）、对 9 条窗口函数查询提高 `hive.exec.reducers.bytes.per.reducer`，并对 `query63` 额外固定单 reducer（PTF 空分区 NPE）、对 `query72` 单独开启 DPP、对 `query64` 放宽单条超时到 7200 秒，并增加 DAG 卡死检测与一次重试；参数与原因见「数据准备与测试」。 |
| MariaDB 与调优特性 | 手册写作 MariaDB 8.0.35（不存在），本用例改用 openEuler 24.03 源自带 MariaDB；手册中的 OmniOperator 与 AppCDS 属于调优项，本次 `base` 不启用。 |

## 结果与报告

| 结果 | 位置 | 用途 |
|---|---|---|
| 原始 CSV | `${RESULTS_DIR}/summary.csv` | 保留全部 99 行 `sql_name,elapsed_ms,return_code` |
| 原始日志 | `${RESULTS_DIR}/benchmark_hive_raw.log`、`sql-logs/`、`timings.jsonl` | 数据集摘要、逐条耗时与结果行数、每条 SQL 完整 stderr |
| 归一化指标 | `${RESULTS_DIR}/benchmark_hive.json` | 104 条指标与固定负载 `parameters`，供 Framework 单架构和跨架构报告读取 |
| 数据与环境证据 | `${RESULTS_DIR}/dataset.json`、`sources.json`、`preflight.json`、`versions.json`、`runtime-context.json` | 24 表校验与行数、包摘要、硬件预检、组件版本与 NUMA 上下文 |
| 停机诊断 | `${RESULTS_DIR}/diagnostics/` | 脱敏后的有效配置、服务日志及进程/端口快照 |

`scripts/results/parse_hive.py` 输出 **104 项 `lower_is_better` 指标**（单位均为 `s`）：5 项汇总指标（分组 `tpcds-99-total`：`total_time_s`、`avg_time_s`、`median_time_s`、`p95_time_s`、`max_time_s`）以及 99 项单 SQL 耗时（分组 `tpcds-q01` … `tpcds-q99`：`tpcds-qNN/duration_s`）。`sql_count`（99）、`scale_factor`、`replication`、`rounds`、`cache_policy` 等跨架构一致的固定参数写入 `parameters`（不作为常量指标稀释跨架构比值），架构相关的 NUMA 绑核信息写入 `runtime-context.json`。

解析器严格校验 `summary.csv` 表头、`query1` … `query99` 全部 99 条齐全且无重复、耗时为正有限值，**要求 99 条 SQL 全部 `return_code == 0` 且对应日志无 `FAILED:`、`OutOfMemoryError`、`SemanticException`、`ParseException`、`Execution Error` 等致命错误**；任一不满足即非零退出，不会把不完整结果标成成功。

ARM Runner 已完成容器构建、服务启动、99 条 SQL 计划预检、SF=100 造数、24 张表校验以及 `query1`–`query13` 执行。上一轮中 `query1` 因后台物化视图线程泄漏空闲 Tez AM 堵塞 YARN 队列耗时偏高，`query14` 因 Tez AM 默认 `-Xmx1024m` 堆不足超时；Tez AM 堆配额、禁用 CLI 后台物化视图注册线程以及超时 AM 诊断收集待下一次 CI 验证。

## 独立执行

在仓库根目录运行；Runner 需具备 Docker 权限，且满足 64 vCPU、256 GiB 可用内存及 ≥ 200 GiB 可用磁盘空间（全量 SF=100 耗时以小时计，`case.yaml` 超时为 720 分钟）：

```bash
bash software/Bigdata/hive/hive_test.sh \
  --version 3.1.0 --variant base \
  --results-dir /home/runner/hive-results
```

独立入口依次执行构建、启动、测试、停止容器，并在结果目录写出 `results.json`、`build_info.json` 和 `report.md`。工作目录默认位于 `/home/runner/boostkit-perf/hive/local-<运行 ID>/`；正常或异常结束后自动清理该私有目录。需要保留容器构建产物或中间数据排查问题时添加 `--keep-workdir`。Framework 分阶段调用时，工作目录由 Framework 分配，脚本不会清理 Framework 管理的目录。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`50423560023-1`（结果目录时间 2026-12-19 12:02:32 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/50423560023（attempt 1）
- 版本记录时间：`2026-12-19T01:14:05Z`
- 版本：请求 `3.1.0` / 实际 `3.1.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：container_cpus=64、container_memory=256g、database=tpcds_bin_partitioned_decimal_orc_100、hadoop=3.2.0、jdk=8u252、reducers_max=200、replication=1、scale_factor=100、tez=0.10.0、tez_container_mb=7168、variant=base、yarn_memory_mb=230000、zookeeper=3.6.2
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：hive-testbench hdp3 (TPC-DS 99 queries, ORC decimal partitioned)
- 数据出处：`normalized_result.json`（results 分支 performance-results：Bigdata/hive/3.1.0/2026-12-19-12-02-32_50423560023-1/aarch64/normalized_result.json）

指标总数：104 项（全部列出，无截断）

#### tpcds-99-total

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| tpcds-99-total/avg_time_s | 39.134 | s | 越小越好 |
| tpcds-99-total/max_time_s | 452.982 | s | 越小越好 |
| tpcds-99-total/median_time_s | 28.551 | s | 越小越好 |
| tpcds-99-total/p95_time_s | 89.018 | s | 越小越好 |
| tpcds-99-total/total_time_s | 3874.251 | s | 越小越好 |

#### 分组单项指标

| 指标 | 分组 | 数值 | 单位 | 优化方向 |
|---|---|---|---|---|
| tpcds-q01/duration_s | tpcds-q01 | 28.203 | s | 越小越好 |
| tpcds-q02/duration_s | tpcds-q02 | 31.834 | s | 越小越好 |
| tpcds-q03/duration_s | tpcds-q03 | 21.6 | s | 越小越好 |
| tpcds-q04/duration_s | tpcds-q04 | 61.63 | s | 越小越好 |
| tpcds-q05/duration_s | tpcds-q05 | 40.952 | s | 越小越好 |
| tpcds-q06/duration_s | tpcds-q06 | 25.047 | s | 越小越好 |
| tpcds-q07/duration_s | tpcds-q07 | 25.109 | s | 越小越好 |
| tpcds-q08/duration_s | tpcds-q08 | 31.077 | s | 越小越好 |
| tpcds-q09/duration_s | tpcds-q09 | 25.865 | s | 越小越好 |
| tpcds-q10/duration_s | tpcds-q10 | 29.908 | s | 越小越好 |
| tpcds-q11/duration_s | tpcds-q11 | 41.934 | s | 越小越好 |
| tpcds-q12/duration_s | tpcds-q12 | 21.421 | s | 越小越好 |
| tpcds-q13/duration_s | tpcds-q13 | 26.349 | s | 越小越好 |
| tpcds-q14/duration_s | tpcds-q14 | 110.027 | s | 越小越好 |
| tpcds-q15/duration_s | tpcds-q15 | 23.117 | s | 越小越好 |
| tpcds-q16/duration_s | tpcds-q16 | 35.948 | s | 越小越好 |
| tpcds-q17/duration_s | tpcds-q17 | 31.085 | s | 越小越好 |
| tpcds-q18/duration_s | tpcds-q18 | 27.056 | s | 越小越好 |
| tpcds-q19/duration_s | tpcds-q19 | 25.227 | s | 越小越好 |
| tpcds-q20/duration_s | tpcds-q20 | 22.532 | s | 越小越好 |
| tpcds-q21/duration_s | tpcds-q21 | 20.23 | s | 越小越好 |
| tpcds-q22/duration_s | tpcds-q22 | 93.995 | s | 越小越好 |
| tpcds-q23/duration_s | tpcds-q23 | 134.437 | s | 越小越好 |
| tpcds-q24/duration_s | tpcds-q24 | 43.457 | s | 越小越好 |
| tpcds-q25/duration_s | tpcds-q25 | 51.664 | s | 越小越好 |
| tpcds-q26/duration_s | tpcds-q26 | 22.995 | s | 越小越好 |
| tpcds-q27/duration_s | tpcds-q27 | 25.176 | s | 越小越好 |
| tpcds-q28/duration_s | tpcds-q28 | 28.176 | s | 越小越好 |
| tpcds-q29/duration_s | tpcds-q29 | 48.775 | s | 越小越好 |
| tpcds-q30/duration_s | tpcds-q30 | 25.524 | s | 越小越好 |
| tpcds-q31/duration_s | tpcds-q31 | 33.879 | s | 越小越好 |
| tpcds-q32/duration_s | tpcds-q32 | 24.25 | s | 越小越好 |
| tpcds-q33/duration_s | tpcds-q33 | 29.425 | s | 越小越好 |
| tpcds-q34/duration_s | tpcds-q34 | 22.522 | s | 越小越好 |
| tpcds-q35/duration_s | tpcds-q35 | 35.421 | s | 越小越好 |
| tpcds-q36/duration_s | tpcds-q36 | 24.781 | s | 越小越好 |
| tpcds-q37/duration_s | tpcds-q37 | 26.344 | s | 越小越好 |
| tpcds-q38/duration_s | tpcds-q38 | 33.576 | s | 越小越好 |
| tpcds-q39/duration_s | tpcds-q39 | 36.053 | s | 越小越好 |
| tpcds-q40/duration_s | tpcds-q40 | 35.767 | s | 越小越好 |
| tpcds-q41/duration_s | tpcds-q41 | 13.67 | s | 越小越好 |
| tpcds-q42/duration_s | tpcds-q42 | 21.357 | s | 越小越好 |
| tpcds-q43/duration_s | tpcds-q43 | 22.279 | s | 越小越好 |
| tpcds-q44/duration_s | tpcds-q44 | 27.485 | s | 越小越好 |
| tpcds-q45/duration_s | tpcds-q45 | 23.502 | s | 越小越好 |
| tpcds-q46/duration_s | tpcds-q46 | 27.307 | s | 越小越好 |
| tpcds-q47/duration_s | tpcds-q47 | 31.424 | s | 越小越好 |
| tpcds-q48/duration_s | tpcds-q48 | 25.814 | s | 越小越好 |
| tpcds-q49/duration_s | tpcds-q49 | 40.364 | s | 越小越好 |
| tpcds-q50/duration_s | tpcds-q50 | 41.046 | s | 越小越好 |
| tpcds-q51/duration_s | tpcds-q51 | 53.382 | s | 越小越好 |
| tpcds-q52/duration_s | tpcds-q52 | 22.007 | s | 越小越好 |
| tpcds-q53/duration_s | tpcds-q53 | 23.026 | s | 越小越好 |
| tpcds-q54/duration_s | tpcds-q54 | 40.849 | s | 越小越好 |
| tpcds-q55/duration_s | tpcds-q55 | 21.971 | s | 越小越好 |
| tpcds-q56/duration_s | tpcds-q56 | 29.325 | s | 越小越好 |
| tpcds-q57/duration_s | tpcds-q57 | 30.497 | s | 越小越好 |
| tpcds-q58/duration_s | tpcds-q58 | 37.432 | s | 越小越好 |
| tpcds-q59/duration_s | tpcds-q59 | 30.877 | s | 越小越好 |
| tpcds-q60/duration_s | tpcds-q60 | 29.614 | s | 越小越好 |
| tpcds-q61/duration_s | tpcds-q61 | 30.716 | s | 越小越好 |
| tpcds-q62/duration_s | tpcds-q62 | 22.157 | s | 越小越好 |
| tpcds-q63/duration_s | tpcds-q63 | 22.496 | s | 越小越好 |
| tpcds-q64/duration_s | tpcds-q64 | 59.54 | s | 越小越好 |
| tpcds-q65/duration_s | tpcds-q65 | 38.308 | s | 越小越好 |
| tpcds-q66/duration_s | tpcds-q66 | 29.251 | s | 越小越好 |
| tpcds-q67/duration_s | tpcds-q67 | 89.018 | s | 越小越好 |
| tpcds-q68/duration_s | tpcds-q68 | 27.459 | s | 越小越好 |
| tpcds-q69/duration_s | tpcds-q69 | 27.236 | s | 越小越好 |
| tpcds-q70/duration_s | tpcds-q70 | 32.101 | s | 越小越好 |
| tpcds-q71/duration_s | tpcds-q71 | 28.46 | s | 越小越好 |
| tpcds-q72/duration_s | tpcds-q72 | 452.982 | s | 越小越好 |
| tpcds-q73/duration_s | tpcds-q73 | 22.971 | s | 越小越好 |
| tpcds-q74/duration_s | tpcds-q74 | 38.783 | s | 越小越好 |
| tpcds-q75/duration_s | tpcds-q75 | 62.7 | s | 越小越好 |
| tpcds-q76/duration_s | tpcds-q76 | 28.551 | s | 越小越好 |
| tpcds-q77/duration_s | tpcds-q77 | 34.92 | s | 越小越好 |
| tpcds-q78/duration_s | tpcds-q78 | 92.033 | s | 越小越好 |
| tpcds-q79/duration_s | tpcds-q79 | 26.641 | s | 越小越好 |
| tpcds-q80/duration_s | tpcds-q80 | 70.494 | s | 越小越好 |
| tpcds-q81/duration_s | tpcds-q81 | 28.04 | s | 越小越好 |
| tpcds-q82/duration_s | tpcds-q82 | 28.799 | s | 越小越好 |
| tpcds-q83/duration_s | tpcds-q83 | 27.747 | s | 越小越好 |
| tpcds-q84/duration_s | tpcds-q84 | 22.74 | s | 越小越好 |
| tpcds-q85/duration_s | tpcds-q85 | 29.979 | s | 越小越好 |
| tpcds-q86/duration_s | tpcds-q86 | 21.9 | s | 越小越好 |
| tpcds-q87/duration_s | tpcds-q87 | 34.016 | s | 越小越好 |
| tpcds-q88/duration_s | tpcds-q88 | 23.828 | s | 越小越好 |
| tpcds-q89/duration_s | tpcds-q89 | 24.104 | s | 越小越好 |
| tpcds-q90/duration_s | tpcds-q90 | 21.392 | s | 越小越好 |
| tpcds-q91/duration_s | tpcds-q91 | 21.028 | s | 越小越好 |
| tpcds-q92/duration_s | tpcds-q92 | 24.014 | s | 越小越好 |
| tpcds-q93/duration_s | tpcds-q93 | 40.591 | s | 越小越好 |
| tpcds-q94/duration_s | tpcds-q94 | 33.117 | s | 越小越好 |
| tpcds-q95/duration_s | tpcds-q95 | 68.643 | s | 越小越好 |
| tpcds-q96/duration_s | tpcds-q96 | 21.396 | s | 越小越好 |
| tpcds-q97/duration_s | tpcds-q97 | 41.744 | s | 越小越好 |
| tpcds-q98/duration_s | tpcds-q98 | 25.685 | s | 越小越好 |
| tpcds-q99/duration_s | tpcds-q99 | 23.075 | s | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
