# MySQL 8.0.43 性能测试

本用例在 x86_64、aarch64 上部署 Oracle MySQL 官方 Linux Generic 二进制包，
在单个 8 CPU、32 GiB 的 openEuler 24.03 LTS SP4 容器中运行 MySQL，宿主机运行 Sysbench，
使用同一套单机 OLTP 参数进行开箱对比。MySQL 启动参数采用鲲鹏 BoostKit
《数据库参数调优》（`kunpengdbstune_05_0017`）给出的配置，并按 8U32G 容器缩放；
mysqld 与 Sysbench 分别绑定 NUMA node 3 上互不重叠的 CPU 集合。软件入口为 `mysql_test.sh`；
Framework 通过 `case.yaml` 分别调用构建、启动、测试和停止脚本，直接执行入口
脚本也使用这些阶段函数。

正式与开发工作流提供 `base`、`optimized` 下拉选项，默认 `base`。基础版调用
`scripts/builders/base.sh` 部署官方二进制包；调优版入口位于
`scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建阶段明确失败，
不会退回基础版。启动、测试和停止阶段共用 `scripts/stages/` 下的脚本。
`scripts/common.sh` 提供阶段间一致的私有路径、端口派发和服务管理函数，Sysbench
客户端构建脚本在 `scripts/prepare_sysbench.sh`，结果解析位于 `scripts/results/`。

## 软件与测试工具

| 项目 | 来源与版本 | 安装位置 |
|---|---|---|
| MySQL | Oracle MySQL 8.0.43 Linux Generic 二进制包 | `${PERF_WORK_DIR}/mysql` |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load` |
| Sysbench | [上游 Sysbench](https://github.com/akopytov/sysbench) 1.0.20，提交 `ebf1c90` | `${PERF_WORK_DIR}/sysbench-tools/sysbench-1.0.20` |
| LuaJIT | [上游 LuaJIT](https://github.com/LuaJIT/LuaJIT) v2.1，固定提交 `c6ffc141a8762b41703f9287d63d93622a13dd8f` | `${PERF_WORK_DIR}/sysbench-tools/luajit-<提交>`；编译前复制到 Sysbench 私有源码目录 |

Sysbench 在宿主机私有目录编译，不安装到系统目录，也不放进容器。脚本以 `src/lua/` 中的绝对路径
调用 OLTP 用例，并设置 `LUA_PATH` 供用例加载同目录的 `oltp_common.lua`；
开始准备数据前会验证三个用例都能加载。

## MySQL 获取、部署与启动

MySQL 包优先取 `/home/runner/software/mysql/` 中的对应架构离线包；没有时，
使用本任务目录的同名缓存包；仍没有则从
`https://dev.mysql.com/get/Downloads/MySQL-8.0/` 下载。

| 架构 | 包名 | 预期 MD5 |
|---|---|---|
| `x86_64` | `mysql-8.0.43-linux-glibc2.28-x86_64.tar.xz` | `9b6ef0d08e5506eab12fe2c1b619f664` |
| `aarch64` | `mysql-8.0.43-linux-glibc2.28-aarch64.tar.xz` | `c51923a9b540cd2f886734d3e0366e9a` |

`build_mysql` 使用下列命令形式部署，`archive_path` 为实际选中的包，
`PERF_WORK_DIR` 为 Framework 分配的本次任务目录：

```bash
curl -fSL --retry 3 --connect-timeout 30 \
  -o "${PERF_WORK_DIR}/${archive_name}" \
  "https://dev.mysql.com/get/Downloads/MySQL-8.0/${archive_name}" # 仅本地包和缓存都不存在时
md5sum "${archive_path}"  # 必须匹配上表；否则中止
tar -xJf "${archive_path}" -C "${PERF_WORK_DIR}"
mv "${PERF_WORK_DIR}/mysql-8.0.43-linux-glibc2.28-${EXPECTED_ARCH}" \
  "${PERF_WORK_DIR}/mysql"
"${PERF_WORK_DIR}/mysql/bin/mysqld" --version
```

实际脚本先检查本地包、校验 MD5，再解压并核对 `mysqld` 的实际版本；
不会编译 MySQL，也不会向 `/usr/local/mysql` 或系统目录安装。

`start_mysql_service` 创建单个容器，限制为 8 CPU 的总用量和 32 GiB 内存，
并设置容器内 `nofile` 软、硬限制均为 65535，避免默认文件描述符上限
压低 MySQL 的实际连接上限。
容器被限制在 NUMA node 3 上，并从该节点分配内存。启动前脚本读取 node 3 的
可用 CPU，把前 8 个交给 mysqld 容器，紧随其后的 8 个留给宿主机 Sysbench
客户端（见“Sysbench 绑核”），两套集合不重叠；node 3 可用 CPU 少于 8 个时
直接失败。CPU 编号按机器拓扑读取，不会写死为 `288-383`。这份 CPU 计划写入
`${PERF_WORK_DIR}/cpu-plan.json`，`start` 与 `test` 阶段读取同一份文件。
宿主机的 `${PERF_WORK_DIR}` 原路径挂载进容器，因此数据库文件
位于 `${PERF_WORK_DIR}/instances/1/data/`；容器使用宿主网络，任务端口由运行 ID 派生。
容器以当前 Runner 用户的 UID/GID 运行，避免数据文件归属 root。下面是
初始化与数据准备模式的命令形态：

Runner 必须能使用 Docker daemon。脚本先读取
`/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<架构>.tar.xz`，缺失时从上表的
官方目录下载对应架构的归档；SHA-256 文件也优先从本地同目录读取，缺失时
从官方目录下载。校验通过后执行 `docker load --input <归档>`，核对镜像架构及
容器内的 openEuler 版本，再使用归档加载出的镜像名；不访问 Docker Hub。
`MYSQL_IMAGE_ARCHIVE_DIR` 可指定离线归档目录。
容器内若缺少 MySQL 运行库，脚本在该容器中通过
`dnf` 安装 `libaio`、`numactl-libs`，不向宿主机安装这些运行库。
正式测试启用 `PERF_PROXY` 时，两台 Runner 还须提供
`/home/runner/software/anchors/` 中的代理 CA 证书。脚本将该目录只读挂载到
容器内的 `/etc/pki/ca-trust/source/anchors/`，以容器内的 root 用户执行
`update-ca-trust extract`；成功后才运行容器内的 `dnf`。不会执行宿主机上的
证书安装脚本，也不会修改宿主机的信任库。未启用 `PERF_PROXY` 时跳过此步骤。
`MYSQL_CA_ANCHORS_DIR` 可指定其他宿主机证书目录。
容器启动后还会修改容器内的 `/etc/yum.repos.d/openEuler.repo`：注释以 `meta`
开头的镜像元数据地址，并将 `repo.openeuler.org` 替换为
`repo.huaweicloud.com/openeuler`。此操作仅影响本次私有容器，并在安装
`libaio`、`numactl-libs` 之前执行。

下面是启用代理时的容器启动及证书安装命令形态：

```bash
docker run --detach --name "${MYSQL_CONTAINER_NAME}" \
  --label "boostkit.mysql.run-id=${PERF_RUN_ID}" \
  --cpus=8 --cpuset-cpus="${MYSQL_CPUSET}" --cpuset-mems="${MYSQL_NUMA_NODE}" \
  --memory=32g --network=host --user "$(id -u):$(id -g)" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  --mount type=bind,source=/home/runner/software/anchors,target=/etc/pki/ca-trust/source/anchors,readonly \
  "${MYSQL_CONTAINER_IMAGE}" sleep infinity

docker exec --user 0 "${MYSQL_CONTAINER_NAME}" update-ca-trust extract

docker exec --user 0 "${MYSQL_CONTAINER_NAME}" sed -i \
  -e '/^meta/ s/^\(.*\)$/#\1/g' \
  -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
  /etc/yum.repos.d/openEuler.repo
```

随后初始化并启动 MySQL：

```bash
docker exec "${MYSQL_CONTAINER_NAME}" "${MYSQLD_BIN}" \
  --no-defaults --initialize-insecure \
  --basedir="${MYSQL_BASE_DIR}" --datadir="${DATADIR}" \
  --log-error="${ERR_LOG}"

docker exec "${MYSQL_CONTAINER_NAME}" "${MYSQLD_BIN}" \
  --no-defaults --daemonize \
  --basedir="${MYSQL_BASE_DIR}" --datadir="${DATADIR}" \
  --tmpdir="${MYSQL_TMP_DIR}" \
  --socket="${SOCKET_PATH}" --pid-file="${PID_FILE}" \
  --port="${MYSQL_PORT}" --bind-address="${MYSQL_HOST}" \
  --log-error="${ERR_LOG}" \
  "${MYSQL_TUNING_OPTIONS[@]}" \
  --innodb-flush-log-at-trx-commit=0 --innodb-use-native-aio=OFF --skip-log-bin
```

初始化后，脚本经私有 socket 给 `root` 设置本次任务密码、创建 `sbtest`，
再通过 `127.0.0.1:<任务端口>` 执行 `SELECT 1` 验证连接。任务端口由运行 ID
派生，不固定占用 `3306`；已有实例占用该端口时会拒绝继续测试。

目录和容器名称均按实例编号生成。当前实例数固定为 **1**，因此只有
`instances/1/` 和 `boostkit-mysql-<架构>-<run-id>-1`；数据库 socket、PID、
错误日志和临时目录也位于 `instances/1/`，准备数据的快照在
`instances/1/snapshot/`。端口基数由运行 ID 生成（或使用 `MYSQL_PORT`），
实例 `i` 的端口为基数加 `i-1`。启动和停止阶段按实例编号执行；测试与报告
仍只支持一个实例，多实例数量尚未对外开放。

```bash
"${MYSQL_BIN}" --socket="${SOCKET_PATH}" -u root <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '${MYSQL_PASSWORD}';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED WITH mysql_native_password BY '${MYSQL_PASSWORD}';
ALTER USER 'root'@'%' IDENTIFIED WITH mysql_native_password BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
CREATE DATABASE IF NOT EXISTS sbtest;
FLUSH PRIVILEGES;
SQL

MYSQL_PWD="${MYSQL_PASSWORD}" "${MYSQL_BIN}" \
  -h"${MYSQL_HOST}" -P"${MYSQL_PORT}" -uroot -N -e 'SELECT 1'
```

数据准备完成后，脚本先用本任务 socket 正常停库、复制数据快照，再以相同的
私有目录和连接参数启动正式测试模式：

```bash
MYSQL_PWD="${MYSQL_PASSWORD}" "${MYSQLADMIN_BIN}" \
  --socket="${SOCKET_PATH}" -u root shutdown

docker exec "${MYSQL_CONTAINER_NAME}" "${MYSQLD_BIN}" \
  --no-defaults --daemonize \
  --basedir="${MYSQL_BASE_DIR}" --datadir="${DATADIR}" \
  --tmpdir="${MYSQL_TMP_DIR}" \
  --socket="${SOCKET_PATH}" --pid-file="${PID_FILE}" \
  --port="${MYSQL_PORT}" --bind-address="${MYSQL_HOST}" \
  --log-error="${ERR_LOG}" \
  "${MYSQL_TUNING_OPTIONS[@]}" \
  --innodb-flush-log-at-trx-commit=1 --innodb-use-native-aio=ON \
  --log-bin="${DATADIR}/mysql-bin"
```

每次启动后都会查询实际生效值并逐项核对（清单见“容器适配的调优参数”）：
预处理语句上限必须为 `1048576`，实际 `max_connections` 至少 2000，
buffer pool、实例数、redo 容量、`O_DIRECT`、IO 容量、`page_cleaners`、
`table_open_cache`、`performance_schema`、`have_ssl` 和 `sql_mode` 必须与
本次启动模式一致，并记录 `open_files_limit`。任一不一致时启动阶段立即失败，
不会带着错误配置继续测试。预处理语句上限只是并发语句数量的上限，
不会预先创建这么多语句。
测试结束后再次通过任务 socket 正常关闭 MySQL，停止并移除本任务容器，
然后清理私有数据目录。容器不安装 MySQL，也不修改宿主机的系统 MySQL。

## Sysbench 构建

Sysbench 从上游固定标签克隆、核对提交。构建前以固定提交的 LuaJIT v2.1
替换 Sysbench 自带的 LuaJIT，并将 `src/sysbench.c` 的
`THREAD_INIT_TIMEOUT` 从 30 秒改为 300 秒。两种架构使用相同源码和修改，
都只在本次任务的私有目录编译：

```bash
git clone --depth 1 --branch 1.0.20 https://github.com/akopytov/sysbench.git sysbench-1.0.20
git init -q luajit-v2.1
git -C luajit-v2.1 remote add origin https://github.com/LuaJIT/LuaJIT.git
git -C luajit-v2.1 fetch --depth 1 origin c6ffc141a8762b41703f9287d63d93622a13dd8f
git -C luajit-v2.1 checkout --detach FETCH_HEAD
mv sysbench-1.0.20/third_party/luajit/luajit sysbench-1.0.20/third_party/luajit/luajit-bak
mkdir sysbench-1.0.20/third_party/luajit/luajit
git -C luajit-v2.1 archive --format=tar HEAD |
  tar -xf - -C sysbench-1.0.20/third_party/luajit/luajit
sed -i 's/^#define THREAD_INIT_TIMEOUT 30$/#define THREAD_INIT_TIMEOUT 300/' \
  sysbench-1.0.20/src/sysbench.c
cd sysbench-1.0.20
./autogen.sh
PATH="<本次任务的 MySQL bin 目录>:$PATH" ./configure --with-mysql
make -j"$(getconf _NPROCESSORS_ONLN)"
```

脚本会核对两份源码提交和超时定义，并直接调用私有的 `src/sysbench`；
不运行 `make install`，也不改 `/etc/profile`。资料中的
`ulimit -SHn 1000000000` 需要相应的系统硬限制，且现有崩溃日志没有显示
文件描述符耗尽，因此不将其作为此用例的系统配置。

缺失的系统运行和编译依赖由脚本使用 `dnf` 安装；普通 Runner 用户使用
`sudo -n dnf install -y <缺失的包>`，例如 `libaio-devel`、`openssl-devel`、
`gcc`、`make`、`autoconf`、`automake`、`libtool`、`util-linux`（提供
`taskset`）。这些是宿主机客户端的
构建依赖；Sysbench 的 `prepare`、预热和正式测试命令均在宿主机执行，
通过容器共享的 `127.0.0.1:<任务端口>` 访问 MySQL。测试仅连接本任务启动、绑定
`127.0.0.1` 的 MySQL 实例，不会修改系统 `/etc/my.cnf` 或系统 MySQL。

## 数据与运行顺序

数据、临时文件和快照均在 `/home/runner/boostkit-perf/mysql/<本次任务>/` 下，
使用 Runner 的实际磁盘，不使用 `/tmp` 存放数据库。两种启动模式均使用
`--no-defaults`，只应用“容器适配的调优参数”中按容器缩放的参数，不读取或修改
系统 `/etc/my.cnf`。

1. 初始化私有实例并建库 `sbtest`。
2. 运行 Sysbench `oltp_read_write prepare`：64 张表，每张 10,000,000 行，
   256 个准备线程。即使 Sysbench 退出码为 0，只要工作线程输出 `FATAL`，
   或数据库中缺少任意一张 `sbtest1`～`sbtest64` 表，就立即失败，不制作快照。
3. 停止 MySQL，在私有目录复制一份已准备的数据快照，再按正式配置重启。
4. 按顺序测试 `read_only`、`read_write`、`write_only`。每个场景先用
   `oltp_read_only`、64 线程预热 300 秒，再运行一轮正式测试。读写场景开始前
   重启服务；只写场景开始前从准备数据快照恢复，然后重启服务。
5. 每个场景按 256、128、32、1 线程的顺序测试，每次持续 120 秒，记录每秒进度
   和完整 Sysbench 汇总；每次运行都由 `taskset` 绑定到 Sysbench CPU 集合。
   只有进入只写场景时恢复准备数据快照。

命令形态如下，`<连接参数>` 是本任务生成的主机、端口、账号和密码；
`SYSBENCH_LUA_DIR` 为 `${PERF_WORK_DIR}/sysbench-tools/sysbench-1.0.20/src/lua`：

```bash
LUA_PATH="${SYSBENCH_LUA_DIR}/?.lua;;" \
  taskset -c "${SYSBENCH_CPUSET}" \
  "${SYSBENCH_BIN}" --db-driver=mysql <连接参数> --mysql-db=sbtest \
  --table_size=10000000 --tables=64 --threads=256 \
  "${SYSBENCH_LUA_DIR}/oltp_read_write.lua" prepare

LUA_PATH="${SYSBENCH_LUA_DIR}/?.lua;;" \
  taskset -c "${SYSBENCH_CPUSET}" \
  "${SYSBENCH_BIN}" --db-driver=mysql <连接参数> --mysql-db=sbtest \
  --table_size=10000000 --tables=64 --threads=64 --time=300 \
  --percentile=95 --report-interval=1 \
  "${SYSBENCH_LUA_DIR}/oltp_read_only.lua" run

LUA_PATH="${SYSBENCH_LUA_DIR}/?.lua;;" \
  taskset -c "${SYSBENCH_CPUSET}" \
  "${SYSBENCH_BIN}" --db-driver=mysql <连接参数> --mysql-db=sbtest \
  --table_size=10000000 --tables=64 --threads=<线程数> --time=120 \
  --percentile=95 --report-interval=1 \
  "${SYSBENCH_LUA_DIR}/oltp_<场景>.lua" run
```

| 场景 | 线程数（一轮） |
|---|---|
| `read_only` | 256、128、32、1 |
| `read_write` | 256、128、32、1 |
| `write_only` | 256、128、32、1 |

合计 12 次正式运行，仅正式计时约 24 分钟；三次预热另需 15 分钟，
准备、复制数据和服务重启还会增加时间。64 × 1000 万行及快照需要大量磁盘
空间，脚本在复制快照前检查可用空间。两架构必须使用相同矩阵，才会形成对照。

## 容器适配的调优参数

MySQL 启动参数来自鲲鹏 BoostKit《MySQL 调优指南》的
[数据库参数调优](https://www.hikunpeng.com/document/detail/zh/kunpengdbs/ecosystemEnable/MySQL/kunpengdbstune_05_0017.html)
（`kunpengdbstune_05_0017`）。原 `my.cnf` 面向整机（230G buffer pool、64 个
buffer pool 实例、64G redo、30000 IOPS），本用例按 8 vCPU / 32 GiB 容器的
内存和 CPU 份额等比缩放，参数含义与文档给出的方向不变。完整列表是
`scripts/common.sh` 中的 `MYSQL_TUNING_OPTIONS` 数组，`launch_mysql_server`
以 `"${MYSQL_TUNING_OPTIONS[@]}"` 传给 `mysqld`：

| 参数 | 文档值 | 本用例值 | 适配理由 |
|---|---|---|---|
| `innodb_buffer_pool_size` | `230G` | `20G` | 32 GiB cgroup 的约 62.5%（文档注释按 60%、表格按 70%），给 2000 连接与日志缓冲留余量 |
| `innodb_buffer_pool_instances` | `64` | `8` | 文档表格建议 8～32，按 8 vCPU 取 |
| `innodb_redo_log_capacity` | `innodb_log_file_size=2048M` × `innodb_log_files_in_group=32`（64G） | `4G` | MySQL 8.0.30+ 已用 `innodb_redo_log_capacity` 取代这两个参数，按 1/8 缩放 |
| `innodb_log_buffer_size` | `2048M` | `256M` | 按 1/8 缩放 |
| `innodb_io_capacity` / `innodb_io_capacity_max` | `30000` / `40000` | `10000` / `20000` | 容器与其他任务共享宿主 NVMe，按 8U 份额取文档“磁盘 IOPS 的 75%”口径 |
| `innodb_read_io_threads` / `innodb_write_io_threads` / `innodb_purge_threads` | `16` / `24` / `32` | `8` / `8` / `8` | 文档要求按 CPU 核数与读写比例设置，8 vCPU 取 8 |
| `innodb_page_cleaners` | `16` | `8` | 文档要求与 `innodb_buffer_pool_instances` 相同 |
| `innodb_lru_scan_depth` | `9000` | `2000` | 随 buffer pool 与实例数缩放 |
| `max_connections` | `2000` | `2000` | 保持文档值；Sysbench 最高 256 线程 |
| `max_prepared_stmt_count` | `128000` | `1048576` | 文档值不足：64 表 × 256 线程、每线程按表准备语句，读写场景 256 线程会超过 128000 并报 1461，沿用本用例已验证的余量 |
| 其余参数 | `ssl=0`、`performance_schema=OFF`、`innodb_flush_method=O_DIRECT`、`sync_binlog=1`、`innodb_flush_neighbors=0`、`innodb_adaptive_hash_index=0`、`innodb_spin_wait_delay=20`、`innodb_sync_spin_loops=25`、`innodb_spin_wait_pause_multiplier=5`、`table_open_cache=30000`、`table_open_cache_instances=16`、`innodb_open_files=10000`、`thread_cache_size=2000`、`back_log=4000`、`default_time_zone=+8:00`、`sql_mode=...`、`innodb_file_per_table=ON` | 同左 | 与容器规格无关，原样采用 |

文档的 `max_prepared_stmt_count=128000` 在 64 表 × 256 线程的读写场景下不够：
Sysbench 每个线程按表准备语句，256 线程时超过 128000，报
`MySQL error: 1461 "Can't create more than max_prepared_stmt_count statements"`，
因此本用例保留 `1048576`。这是与文档唯一一处数值上的偏离。

`ssl=0` 还有一个连带要求：`caching_sha2_password` 在未加密的 TCP 连接上会拒绝
认证（`Authentication requires secure connection`），而 `--initialize-insecure`
创建的 `root@localhost` 正是该插件。文档虽然设置了
`default_authentication_plugin=mysql_native_password`，但该参数只影响之后新建的
账号，因此 `configure_benchmark_account` 用
`IDENTIFIED WITH mysql_native_password` 显式重建 `root@localhost`、`root@%`
（或 `MYSQL_DB_USER`）。这是本用例为落实 `ssl=0` 必须做的账号改动，
否则正式测试与结果查询都会在认证阶段失败。

文档表格里面向“非生产极限性能”的 `innodb_doublewrite=0` **未采用**：文档给出的
`my.cnf` 模板没有该项，关闭二次写会改变持久化语义并抬高数字，不适合作为两架构
对比基线。`innodb_flush_log_at_trx_commit=1`、`sync_binlog=1` 与 `log-bin` 按模板
保留；只有在不计时的数据准备模式才使用 `innodb_flush_log_at_trx_commit=0`、
`innodb_use_native_aio=OFF`、`skip_log_bin` 加速 64 × 1000 万行的初始导入。

下面是 `MYSQL_TUNING_OPTIONS` 展开后的完整基准测试模式启动命令，`start` 与
`test` 阶段执行的就是这一组参数（脚本在容器内以 Runner UID 运行，因此不加
`--user=root`；只有以 root 身份运行时才追加该选项）：

```bash
docker exec "${MYSQL_CONTAINER_NAME}" "${MYSQLD_BIN}" \
  --no-defaults --daemonize \
  --basedir="${MYSQL_BASE_DIR}" --datadir="${DATADIR}" \
  --tmpdir="${MYSQL_TMP_DIR}" --socket="${SOCKET_PATH}" \
  --pid-file="${PID_FILE}" --port="${MYSQL_PORT}" \
  --bind-address="${MYSQL_HOST}" --log-error="${ERR_LOG}" \
  --server-id=1 --max-connections=2000 --back-log=4000 \
  --max-prepared-stmt-count=1048576 --performance-schema=OFF --ssl=0 \
  --default-authentication-plugin=mysql_native_password \
  --innodb-file-per-table=ON --innodb-buffer-pool-size=20G \
  --innodb-buffer-pool-instances=8 --innodb-redo-log-capacity=4G \
  --innodb-log-buffer-size=256M --innodb-open-files=10000 \
  --innodb-flush-method=O_DIRECT --innodb-io-capacity=10000 \
  --innodb-io-capacity-max=20000 --innodb-lru-scan-depth=2000 \
  --innodb-page-cleaners=8 --innodb-read-io-threads=8 \
  --innodb-write-io-threads=8 --innodb-purge-threads=8 \
  --innodb-spin-wait-delay=20 --innodb-sync-spin-loops=25 \
  --innodb-spin-wait-pause-multiplier=5 --innodb-flush-neighbors=0 \
  --innodb-adaptive-hash-index=0 --table-open-cache=30000 \
  --table-open-cache-instances=16 --thread-cache-size=2000 \
  --sync-binlog=1 --default-time-zone=+8:00 \
  --sql-mode=STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION,NO_AUTO_VALUE_ON_ZERO,STRICT_ALL_TABLES \
  --innodb-flush-log-at-trx-commit=1 --innodb-use-native-aio=ON \
  --log-bin="${DATADIR}/mysql-bin"
```

启动就绪后脚本用一条 `SELECT` 读取实际生效值并逐项核对，不一致立即失败，
不会带着错误配置跑完整轮测试：

```sql
SELECT @@GLOBAL.max_prepared_stmt_count, @@GLOBAL.max_connections,
       @@GLOBAL.open_files_limit, @@GLOBAL.innodb_buffer_pool_size,
       @@GLOBAL.innodb_buffer_pool_instances, @@GLOBAL.innodb_redo_log_capacity,
       @@GLOBAL.innodb_flush_method, @@GLOBAL.innodb_io_capacity,
       @@GLOBAL.innodb_io_capacity_max, @@GLOBAL.innodb_page_cleaners,
       @@GLOBAL.table_open_cache, @@GLOBAL.innodb_open_files,
       @@GLOBAL.performance_schema, @@GLOBAL.have_ssl, @@GLOBAL.sql_mode,
       @@GLOBAL.log_bin, @@GLOBAL.innodb_flush_log_at_trx_commit,
       @@GLOBAL.innodb_use_native_aio;
```

核对项包括 buffer pool 字节数 `21474836480`、实例数 `8`、redo 容量
`4294967296`、`O_DIRECT`、IO 容量 `10000/20000`、`page_cleaners=8`、
`table_open_cache=30000`、`performance_schema=0`、`have_ssl=DISABLED`、
`sql_mode` 含四个模式，以及 `log_bin`、`innodb_flush_log_at_trx_commit`、
`innodb_use_native_aio` 与当前启动模式一致。基准测试模式下这些生效值与 CPU
绑定信息写入 `mysql-benchmark-config.log`，并追加到 `sysbench_raw.log`。

### Sysbench 绑核

Sysbench 客户端在宿主机运行，并通过 `taskset` 绑定到独立 CPU 集合：

```bash
taskset -c "${SYSBENCH_CPUSET}" \
  "${SYSBENCH_BIN}" --db-driver=mysql <连接参数> --mysql-db=sbtest \
  --table_size=10000000 --tables=64 --threads=256 --time=120 \
  --percentile=95 --report-interval=1 \
  "${SYSBENCH_LUA_DIR}/oltp_read_write.lua" run
```

`SYSBENCH_CPUSET` 和 `MYSQL_CPUSET` 来自同一份 CPU 计划
（`${PERF_WORK_DIR}/cpu-plan.json`）：mysqld 容器占 NUMA node 3 的前 8 个可用
CPU，Sysbench 占紧随其后的 8 个，两者不重叠；node 3 剩余不足 8 个时 Sysbench
绑定到剩余全部 CPU，一个不剩时与 mysqld 共用同一组 CPU，两种情况都会在日志中
告警。`test` 阶段用
`taskset -c <集合> bash -c 'awk "/^Cpus_allowed_list:/ {print \$2}" /proc/self/status'`
读取实际亲和性并与计划比对，同时核对容器 `HostConfig.CpusetCpus`；绑定结果写入
`${RESULTS_DIR}/cpu-binding.json`。

客户端同样只有 8 个核，256 线程时 Sysbench 自身可能成为瓶颈；该口径在两架构上
完全一致，因此仍可横向对比，但不能当作 MySQL 的极限吞吐。

## 指标与产物

每次正式运行取 Sysbench 原始汇总的三个字段，不把预热结果纳入报告：

| 指标 | Sysbench 来源 | 单位 | 方向 |
|---|---|---|---|
| TPS | `transactions: ... (X per sec.)` | transactions/s | 越大越好 |
| QPS | `queries: ... (X per sec.)` | queries/s | 越大越好 |
| P95 latency | `Latency (ms)` 下的 `95th percentile` | ms | 越小越好 |

总计 `12 × 3 = 36` 个指标。`results.json` 的 `parameters` 另外记录固定负载身份
（`server_profile`、`innodb_buffer_pool_size`、`innodb_redo_log_capacity`、
`mysqld_cpus`、`sysbench_binding`），两架构必须一致；机器相关的 CPU 编号只写入
`cpu-binding.json`，不进入 `parameters`。报告按场景分表，每行是线程数，列为
TPS、QPS、P95 latency。`sysbench_raw.log` 保存完整控制台输出，
`sysbench-runs/` 保存每次运行的独立原始输出，`results.json` 保存结构化结果
及原始文件名。解析器要求 12 次运行全部完成、每个字段恰好出现一次；缺失或
异常值会使测试失败，不会生成部分成功的比较报告。

脱离 Workflow 执行完整流程：

```bash
bash software/Database/mysql/mysql_test.sh \
  --version 8.0.43 \
  --variant base \
  --results-dir /home/runner/mysql-results/8.0.43
```

独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`；不指定时调优版
结果位于该版本下的 `optimized/` 子目录。目前调优版只验证入口与明确失败行为，
不执行性能测试；正式工作流中调优版归档到
`Database/mysql/8.0.43/optimized/<时间戳_Run ID>/`，且不会更新基础版的
`baseline.json`。构建阶段保存 `build_variant.json` 以标识实际选择。

`stop` 阶段正常关闭本任务的 MySQL，并清理其私有数据目录。独立运行时默认
清理整个私有工作目录；如需排错，可加 `--keep-workdir`。
