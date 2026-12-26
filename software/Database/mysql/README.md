# MySQL 8.0.43 性能测试

本用例在 x86_64、aarch64 上部署 Oracle MySQL 官方 Linux Generic 二进制包，
在单个 8 CPU、32 GiB 的 openEuler 24.03 LTS SP4 容器中运行 MySQL，宿主机运行 Sysbench，
使用同一套单机 OLTP 参数进行开箱对比。软件入口为 `mysql_test.sh`；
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
容器可在 NUMA node 3 的全部可用 CPU 上调度，并从该节点分配内存；启动前会
核对 node 3 至少有 8 个可用 CPU，否则失败。CPU 编号按机器拓扑读取，
不会写死为 `288-383`。宿主机的 `${PERF_WORK_DIR}` 原路径挂载进容器，因此数据库文件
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
  --cpus=8 --cpuset-cpus="${CPU_SET}" --cpuset-mems="${NUMA_NODE}" \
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
  --max-connections=2048 --max-prepared-stmt-count=1048576 \
  --log-error="${ERR_LOG}" \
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
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_PASSWORD}';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
ALTER USER 'root'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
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
  --max-connections=2048 --max-prepared-stmt-count=1048576 \
  --log-error="${ERR_LOG}" \
  --innodb-flush-log-at-trx-commit=1 --innodb-use-native-aio=ON \
  --log-bin="${DATADIR}/mysql-bin"
```

正式测试前会查询并保存 `innodb_flush_log_at_trx_commit`、
`innodb_use_native_aio`、`log_bin`、`max_connections` 和
`max_prepared_stmt_count` 的实际生效值。两种启动模式均校验预处理语句上限为
`1048576`，同时校验实际 `max_connections` 至少为 2048，并记录
`open_files_limit`。如果 MySQL 因容器限制调低连接上限，启动阶段立即失败。
预处理语句上限只是并发语句
数量的上限，不会预先创建这么多语句。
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
`gcc`、`make`、`autoconf`、`automake`、`libtool`。这些是宿主机客户端的
构建依赖；Sysbench 的 `prepare`、预热和正式测试命令均在宿主机执行，
通过容器共享的 `127.0.0.1:<任务端口>` 访问 MySQL。测试仅连接本任务启动、绑定
`127.0.0.1` 的 MySQL 实例，不会修改系统 `/etc/my.cnf` 或系统 MySQL。

## 数据与运行顺序

数据、临时文件和快照均在 `/home/runner/boostkit-perf/mysql/<本次任务>/` 下，
使用 Runner 的实际磁盘，不使用 `/tmp` 存放数据库。两种启动模式均使用
`--no-defaults`，不应用参考配置中的 230G buffer pool 等特定硬件调优参数。

1. 初始化私有实例并建库 `sbtest`。
2. 运行 Sysbench `oltp_read_write prepare`：64 张表，每张 10,000,000 行，
   256 个准备线程。即使 Sysbench 退出码为 0，只要工作线程输出 `FATAL`，
   或数据库中缺少任意一张 `sbtest1`～`sbtest64` 表，就立即失败，不制作快照。
3. 停止 MySQL，在私有目录复制一份已准备的数据快照，再按正式配置重启。
4. 按顺序测试 `read_only`、`read_write`、`write_only`。每个场景先用
   `oltp_read_only`、64 线程预热 300 秒，再运行一轮正式测试。读写场景开始前
   重启服务；只写场景开始前从准备数据快照恢复，然后重启服务。
5. 每个场景按 256、128、32、1 线程的顺序测试，每次持续 120 秒，记录每秒进度
   和完整 Sysbench 汇总。只有进入
   只写场景时恢复准备数据快照。

命令形态如下，`<连接参数>` 是本任务生成的主机、端口、账号和密码；
`SYSBENCH_LUA_DIR` 为 `${PERF_WORK_DIR}/sysbench-tools/sysbench-1.0.20/src/lua`：

```bash
LUA_PATH="${SYSBENCH_LUA_DIR}/?.lua;;" \
  "${SYSBENCH_BIN}" --db-driver=mysql <连接参数> --mysql-db=sbtest \
  --table_size=10000000 --tables=64 --threads=256 \
  "${SYSBENCH_LUA_DIR}/oltp_read_write.lua" prepare

LUA_PATH="${SYSBENCH_LUA_DIR}/?.lua;;" \
  "${SYSBENCH_BIN}" --db-driver=mysql <连接参数> --mysql-db=sbtest \
  --table_size=10000000 --tables=64 --threads=64 --time=300 \
  --percentile=95 --report-interval=1 \
  "${SYSBENCH_LUA_DIR}/oltp_read_only.lua" run

LUA_PATH="${SYSBENCH_LUA_DIR}/?.lua;;" \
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

## 指标与产物

每次正式运行取 Sysbench 原始汇总的三个字段，不把预热结果纳入报告：

| 指标 | Sysbench 来源 | 单位 | 方向 |
|---|---|---|---|
| TPS | `transactions: ... (X per sec.)` | transactions/s | 越大越好 |
| QPS | `queries: ... (X per sec.)` | queries/s | 越大越好 |
| P95 latency | `Latency (ms)` 下的 `95th percentile` | ms | 越小越好 |

总计 `12 × 3 = 36` 个指标。报告按场景分表，每行是线程数，列为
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

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`49192191463-1`（结果目录时间 2026-12-14 11:32:53 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49192191463（attempt 1）
- 版本记录时间：`2026-12-14T01:33:33Z`
- 版本：请求 `8.0.43` / 实际 `8.0.43`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：mysql_base 8.0.43、mysql_optimized 8.0.43-34、sysbench 1.0.20
- 数据出处：`normalized_result.json`（results 分支 performance-results：Database/mysql/8.0.43/2026-12-14-11-32-53_49192191463-1/aarch64/normalized_result.json）

指标总数：36 项（全部列出，无截断）

#### read_only

| 线程数 | TPS（transactions/s） | QPS（queries/s） | P95 latency（ms） |
|---|---|---|---|
| 1 | 570.64 | 9130.27 | 2.26 |
| 32 | 4662.84 | 74605.46 | 9.91 |
| 128 | 4410.07 | 70561.12 | 41.1 |
| 256 | 4237.35 | 67797.67 | 78.6 |

> TPS、QPS 越大越好；P95 延迟越小越好。

#### read_write

| 线程数 | TPS（transactions/s） | QPS（queries/s） | P95 latency（ms） |
|---|---|---|---|
| 1 | 273.36 | 5467.14 | 6.43 |
| 32 | 2377.64 | 47552.7 | 20.0 |
| 128 | 2648.85 | 52976.93 | 62.19 |
| 256 | 2365.25 | 47305.05 | 139.85 |

> TPS、QPS 越大越好；P95 延迟越小越好。

#### write_only

| 线程数 | TPS（transactions/s） | QPS（queries/s） | P95 latency（ms） |
|---|---|---|---|
| 1 | 981.35 | 5888.08 | 2.03 |
| 32 | 8346.95 | 50081.72 | 5.99 |
| 128 | 10255.16 | 61530.95 | 18.61 |
| 256 | 7794.94 | 46769.63 | 66.84 |

> TPS、QPS 越大越好；P95 延迟越小越好。


### x86_64 · base 变体

- 运行：`49192191463-1`（结果目录时间 2026-12-14 11:32:53 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49192191463（attempt 1）
- 版本记录时间：`2026-12-14T01:33:27Z`
- 版本：请求 `8.0.43` / 实际 `8.0.43`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.x86_64
- 测试工具：mysql_base 8.0.43、mysql_optimized 8.0.43-34、sysbench 1.0.20
- 数据出处：`normalized_result.json`（results 分支 performance-results：Database/mysql/8.0.43/2026-12-14-11-32-53_49192191463-1/x86_64/normalized_result.json）

指标总数：36 项（全部列出，无截断）

#### read_only

| 线程数 | TPS（transactions/s） | QPS（queries/s） | P95 latency（ms） |
|---|---|---|---|
| 1 | 474.08 | 7585.25 | 3.07 |
| 32 | 6082.81 | 97324.89 | 8.74 |
| 128 | 6313.37 | 101013.88 | 36.24 |
| 256 | 6181.21 | 98899.28 | 89.16 |

> TPS、QPS 越大越好；P95 延迟越小越好。

#### read_write

| 线程数 | TPS（transactions/s） | QPS（queries/s） | P95 latency（ms） |
|---|---|---|---|
| 1 | 63.03 | 1260.51 | 26.68 |
| 32 | 933.61 | 18672.28 | 55.82 |
| 128 | 1157.87 | 23157.48 | 183.21 |
| 256 | 1097.28 | 21945.51 | 419.45 |

> TPS、QPS 越大越好；P95 延迟越小越好。

#### write_only

| 线程数 | TPS（transactions/s） | QPS（queries/s） | P95 latency（ms） |
|---|---|---|---|
| 1 | 115.53 | 693.16 | 17.32 |
| 32 | 1484.8 | 8908.81 | 41.85 |
| 128 | 1653.99 | 9923.95 | 147.61 |
| 256 | 682.43 | 4094.59 | 383.33 |

> TPS、QPS 越大越好；P95 延迟越小越好。


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
