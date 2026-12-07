# Hive 3.1.0 TPC-DS 100G 性能测试（基础版）

本用例在 x86_64、aarch64 上于本次任务的 openEuler 24.03 LTS SP4 私有容器内从零部署
Hive 3.1.0 + Tez 0.10.0 + Hadoop 3.2.0 + MariaDB + ZooKeeper 3.6.2，执行 TPC-DS SF=100 的
99 条查询，按墙钟时间统计成功率与耗时分布。容器不启用 `--privileged`，不修改任何宿主参数。

结构参考 `software/AI/lance/`。`base` 为上游原版、开箱配置；`optimized` 尚未实现，选择后明确
失败，不回退基础版。

## 软件与来源

| 组件 | 来源 | 说明 |
|---|---|---|
| JDK 8u252 | AdoptOpenJDK：`aarch64` / `x64` 两个包 | `JAVA_HOME` 指向解压目录 |
| Hadoop 3.2.0 | Apache 官方 `hadoop-3.2.0.tar.gz` | **两架构共用一份**；ARM 上 native 库加载失败时 Hadoop 自动回退 Java 实现 |
| Tez 0.10.0 | aarch64 用鲲鹏包，x86 用 Apache 包 | ARM 侧替换 `snappy-java-1.0.5.jar`、`leveldbjni-all-1.8.jar` 为 ARM 版本 |
| Hive 3.1.0 | Apache `apache-hive-3.1.0-bin.tar.gz` | 两架构共用 |
| ZooKeeper 3.6.2 | Apache `apache-zookeeper-3.6.2-bin.tar.gz` | 两架构共用 |
| MariaDB | openEuler dnf（`mariadb-server`） | 版本随发行版，非手册写的 8.0.35（该版本不存在） |
| JDBC 驱动 | MySQL Connector/J 5.1.49（Maven Central） | 放入 `apache-hive-3.1.0-bin/lib` |
| hive-testbench | **预置包**：`/home/runner/software/hive/` 下按架构命名 | ARM 含 `arm`/`aarch64`，x86 含 `x86`/`amd64`；缺失即失败 |
| TPCDS 数据 | 由预置 hive-testbench 生成（`tpcds-gen`） | 不在用例内编译 |

预置目录中的同名包优先，缺失时才从上面列出的上游地址下载；只有 hive-testbench 必须预置。

## 容器与宿主

- 容器名 `boostkit-hive-<arch>-<PERF_RUN_ID>`，label `boostkit.hive.run-id`；
- `--network host`、`--ulimit nofile=655350`、`--ulimit nproc=65535`、`--cpus=64`、`--memory=256g`
  （`HIVE_CONTAINER_CPUS`、`HIVE_CONTAINER_MEMORY` 可覆盖），以 Runner UID/GID 运行；
- **不使用 `--privileged`，不修改宿主任何内核/系统参数**（`sysctl`、swap、SELinux、firewalld、
  limits.conf 均不动）；
- 端口按 run ID 派生：HDFS `N`、NameNode HTTP `N+1`、YARN `N+2`、ZooKeeper `N+3`、
  Metastore `N+4`、HiveServer2 `N+5`、MariaDB `N+6`；
- 所有数据落在 `${PERF_WORK_DIR}/runtime/`：`hdfs/nn`、`hdfs/dn1..3`（3 副本）、`yarn/`、
  `mariadb/`、`zookeeper/`、`tmp/`、`logs/`。

## 部署与执行

`start` 阶段依次：写 Hadoop/Tez/Hive/ZooKeeper 配置 → 初始化并启动 MariaDB → 启动 ZooKeeper →
格式化（仅首次）并启动 HDFS（NN+DN）→ 启动 YARN（RM+NM）→ 在 `${TEZ_HOME}` 内打包
`tez.tar.gz` 上传 `/apps/tez/` → `schematool -initSchema` → 启动 Metastore 与 HiveServer2 →
等待端口就绪。

`test` 阶段：确认数据库 `tpcds_bin_partitioned_varchar_orc_100` 存在 → 逐条执行
`sample-queries-tpcds*` 下的 99 条 SQL（16 个 `--hiveconf`，与手册 7.3 一致）→ 写
`summary.csv`（`sql_name,elapsed_ms,return_code`）→ 解析指标。单条 SQL 失败不中断整轮。

```bash
hive --database tpcds_bin_partitioned_varchar_orc_100 \
  --hiveconf hive.execution.engine=tez \
  --hiveconf hive.tez.container.size=7168 \
  --hiveconf tez.am.resource.memory.mb=7168 \
  --hiveconf tez.task.resource.memory.mb=7168 \
  --hiveconf hive.exec.reducers.max=200 \
  ... -f sample-queries-tpcds/query1.sql
```

## 与手册的差异

| 项目 | 手册 | 本用例 | 原因 |
|---|---|---|---|
| 镜像 | 预构建 `bdimg_64t256g` | openEuler 24.03 LTS SP4 官方镜像 + 容器内从零部署 | 预构建镜像无公开来源 |
| 特权 | `--privileged` | 不启用 | 仓库规范禁止；不需要特权即可运行 |
| 宿主调优 | BIOS、`sysctl`、swapoff、limits.conf、SELinux、firewalld | 全部不做 | 只允许必要的宿主改动，Hive 不依赖这些参数 |
| 缓存 | 每轮 `drop_caches` | **不清缓存**（热缓存口径） | 用户指定；结果不可与手册冷缓存直接比较 |
| 磁盘 | 4 块 NVMe 挂载 `/data/data1..4` | 单目录下 `dn1..3`，仍为 3 副本 | Runner 磁盘布局未知；副本数保持 3 |
| Hadoop 包 | `hadoop-3.2.0-aarch64.tar.gz`（无地址） | Apache `hadoop-3.2.0.tar.gz`，两架构共用 | 手册未给来源；Apache 包 Java 部分跨架构 |
| Tez 包 | 手册 4.6.1 的 ARM/x86 两个地址 | 相同 | — |
| 数据生成 | 预编译 ARM 包或源码编译 | 预置包（你提供，两架构各一份） | 源码编译依赖失效的 dsgen 下载源 |
| MariaDB | 8.0.35 | openEuler 自带版本 | MariaDB 无 8.0.x 版本 |
| JDBC | “放入 JDBC 驱动” | Connector/J 5.1.49 | 手册未指定版本 |

## 结果与产物

| 产物 | 说明 |
|---|---|
| `summary.csv` | 99 条 SQL 的墙钟耗时与返回码 |
| `benchmark_hive.json` | 7 项指标：SQL 总数、成功率、总耗时、平均、中位数、P95、最大单条 |
| `sql-logs/` | 每条 SQL 的 stderr 日志 |
| `diagnostics/` | 停止前收集的进程、端口与各服务日志 |

解析器要求：表头正确、SQL 名唯一、耗时为正、至少一条成功；缺项或异常直接非零退出。

## 独立执行

全量只在 Runner 上执行（生成 100G 数据 + 99 条 SQL，以小时计）：

```bash
bash software/Bigdata/hive/hive_test.sh --version 3.1.0 --variant base \
  --results-dir /home/runner/hive-results
```

不要在本地运行。首次执行前需确认预置目录中已有 hive-testbench 包（两架构各一份）。
