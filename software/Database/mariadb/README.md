# MariaDB 11.8.10 性能测试

本用例在 x86_64、aarch64 上使用同一份官方 MariaDB `11.8.10` LTS 源码包，在本次任务的 8 CPU、32 GiB（NUMA node 3）openEuler 24.03 LTS SP4 私有容器内编译并运行单节点 MariaDB，宿主机运行 Sysbench `1.0.20` 通过 `127.0.0.1:<任务端口>` 执行单机 OLTP 开箱对比（复刻仓库内 `software/Database/mysql` 的宿主机客户端拓扑例外，两架构采用完全相同的隔离拓扑与计时口径）。被测负载是上游 Sysbench 官方 `oltp_*.lua`，不是自研 harness。

软件入口为 `mariadb_test.sh`；Framework 按 `case.yaml` 调用 `scripts/builders/dispatch.sh` 和 `scripts/stages/{start,test,stop}.sh`，独立入口与 Framework 共用同一批 shell 函数。`base` 构建上游原版；`optimized` 尚未实现，选择后会在构建阶段明确失败，不会回退到基础版，也不会写出 `build_variant.json`。容器在 `build` 阶段创建，`start`/`test`/`stop` 三个阶段复用同一个容器，由 `boostkit.mariadb.run-id=${PERF_RUN_ID}` 标签与运行 ID 派生名保证归属。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| MariaDB 源码与安装 | [官方 MariaDB 11.8.10 LTS 源码包](https://archive.mariadb.org/mariadb-11.8.10/source/mariadb-11.8.10.tar.gz)（官方 SHA-256 `77d62a86477d5b836da960f5228eb4e13458692ab775f2ad95d55fd4a4d3b117`） | 优先读取公共离线目录 `/home/runner/software/mariadb/mariadb-11.8.10.tar.gz`，缺失时下载到 `${PERF_WORK_DIR}`；解压到 `${PERF_WORK_DIR}/mariadb-11.8.10`，编译安装到 `${PERF_WORK_DIR}/mariadb` |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/)（`openEuler-docker.aarch64.tar.xz` / `openEuler-docker.x86_64.tar.xz`） | 优先读取公共离线目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load` 为 `openeuler-24.03-lts-sp4:latest` |
| Sysbench | [上游 Sysbench](https://github.com/akopytov/sysbench) 1.0.20 源码包（`sysbench-1.0.20.tar.gz`，SHA-256 `e8ee79b1f399b2d167e6a90de52ccc90e52408f7ade1b9b7135727efe181347f`；git 提交 `ebf1c90`） | 优先读取 `/home/runner/software/mariadb/sysbench-1.0.20.tar.gz`，缺失时按 `MARIADB_SYSBENCH_URL`（默认 gh-proxy 镜像）下载，两条路径都做 SHA-256 校验；**在宿主机**编译到 `${PERF_WORK_DIR}/sysbench-tools/sysbench-1.0.20`，不进容器 |
| LuaJIT | [上游 LuaJIT](https://github.com/LuaJIT/LuaJIT) v2.1 源码包（`luajit-c6ffc141.tar.gz`，SHA-256 `6e5fec07750add912e7c3eae0c194d24cd6d023714e1f04a0298a5b4819e4457`），固定提交 `c6ffc141a8762b41703f9287d63d93622a13dd8f` | 优先读取 `/home/runner/software/mariadb/luajit-c6ffc141.tar.gz`，缺失时按 `MARIADB_LUAJIT_URL` 下载并校验 SHA-256；解压到 `${PERF_WORK_DIR}/sysbench-tools/luajit-<提交>`，编译前替换 Sysbench 内置 LuaJIT（宿主机侧） |

> **容器外拓扑例外说明（经明确确认，与 `software/Database/mysql` 一致）**：MariaDB 服务端在 8U32G（NUMA node 3）私有容器内编译与运行，Sysbench 客户端在宿主机私有目录编译并执行，经 `--network=host` 共享的 `127.0.0.1:<任务端口>` 访问容器内 `mariadbd`。计时完全由宿主机 Sysbench 在正式 `run` 阶段统计，两架构拓扑与计时边界一致；`stop` 阶段关闭 `mariadbd`、删除带本任务标签的容器并清理 `${PERF_WORK_DIR}/instances`。

**宿主机职责边界**：宿主机只承担「下载/校验归档、编译 Sysbench 客户端、计时与解析」三件事，不安装被测软件、不改软件源、不改信任库、不改内核参数或系统限额、不向系统目录安装任何文件；Sysbench 与 LuaJIT 全部落在 `${PERF_WORK_DIR}` 私有目录。宿主机侧步骤固定为：

1. 校验 `mariadb-11.8.10.tar.gz` 的 SHA-256，`docker load` 校验过的 openEuler 镜像归档；
2. 用 `docker log`/`ss` 确认任务端口未被占用，创建并复用本任务容器（命令见下节）；
3. 在 `${PERF_WORK_DIR}/sysbench-tools` 内解压并编译 Sysbench 1.0.20 与固定提交的 LuaJIT；
4. 用 `${PERF_WORK_DIR}/sysbench-tools/sysbench-1.0.20/src/sysbench` 连接 `127.0.0.1:${MARIADB_PORT}` 计时；
5. 解析原始日志、写 `results.json`，由 Framework 归一化。

宿主机缺少客户端编译依赖时，脚本按缺失清单执行 `sudo -n dnf install -y <包>`（`gcc`、`gcc-c++`、`make`、`autoconf`、`automake`、`libtool`、`pkgconf-pkg-config`、`openssl-devel`、`zlib-devel`），只装构建依赖，不改 `dnf` 源配置。

## MariaDB 获取、构建与容器启动

**获取顺序**（每一步都校验 SHA-256，任何一步失败都直接退出，不做静默降级）：

1. 公共离线目录：`/home/runner/software/mariadb/mariadb-11.8.10.tar.gz`；
2. 本任务缓存：`${PERF_WORK_DIR}/mariadb-11.8.10.tar.gz`（上次运行或手工预置）；
3. 官网下载：`https://archive.mariadb.org/mariadb-11.8.10/source/mariadb-11.8.10.tar.gz`。

两架构使用同一个源码包，包名与校验值相同：

| 架构 | 文件 | SHA-256 |
|---|---|---|
| x86_64 / aarch64 | `mariadb-11.8.10.tar.gz` | `77d62a86477d5b836da960f5228eb4e13458692ab775f2ad95d55fd4a4d3b117` |
| x86_64 / aarch64 | `openEuler-docker.x86_64.tar.xz` / `openEuler-docker.aarch64.tar.xz` | 读取归档目录内的 `.sha256sum` 逐字节校验 |
| x86_64 / aarch64 | `sysbench-1.0.20.tar.gz` | `e8ee79b1f399b2d167e6a90de52ccc90e52408f7ade1b9b7135727efe181347f` |
| x86_64 / aarch64 | `luajit-c6ffc141.tar.gz` | `6e5fec07750add912e7c3eae0c194d24cd6d023714e1f04a0298a5b4819e4457` |

脚本通过 `scripts/common.sh` 接收 Framework 传入的 `SOFTWARE_VERSION`（固定 `11.8.10`）、`PERF_VARIANT`（默认 `base`）、`EXPECTED_ARCH`（`x86_64` 或 `aarch64`）、`PERF_RUN_ID`、`PERF_WORK_DIR`、`RESULTS_DIR`、`PERF_ACTUAL_VERSION_FILE`（仅独立运行时补默认值），并派生唯一容器名 `boostkit-mariadb-${EXPECTED_ARCH}-${PERF_RUN_ID}-1`（标签 `boostkit.mariadb.run-id=${PERF_RUN_ID}`）、任务独占端口 `20000 + cksum(PERF_RUN_ID) % 20000` 及私有目录 `${PERF_WORK_DIR}/{home,mariadb-11.8.10,build,mariadb,instances/1,sysbench-tools}`。

`build` 阶段先检查 `docker info` 并拒绝覆盖同名容器，校验并加载 openEuler 24.03 LTS SP4 官方离线镜像（`x86_64 → amd64`、`aarch64 → arm64`），动态读取本机 NUMA node 3 上全部可用 CPU（核对至少 8 个可用 CPU，不写死 `288-383` 之类区间），再启动 8U32G 容器。以下是实际命令形态：

```bash
# 校验并加载基础镜像（本地归档优先，缺失时才下载）
sha256sum -c "${IMAGE_ARCHIVE_DIR}/openEuler-docker.${ARCH_TAG}.tar.xz.sha256sum"
xz -dc "${IMAGE_ARCHIVE_DIR}/openEuler-docker.${ARCH_TAG}.tar.xz" | docker load

# 读取 NUMA node 3 上可用 CPU，并启动本任务独占容器
CPU_SET="$(lscpu -p=CPU,NODE | awk -F, '$2 == 3 { print $1 }' | paste -sd, -)"
docker run --detach --name "${MARIADB_CONTAINER_NAME}" \
  --label "boostkit.mariadb.run-id=${PERF_RUN_ID}" \
  --cpus=8 --cpuset-cpus="${CPU_SET}" --cpuset-mems=3 \
  --memory=32g --ulimit nofile=65535:65535 \
  --network=host --user "$(id -u):$(id -g)" \
  -e "HOME=${PERF_WORK_DIR}/home" \
  -e "XDG_CACHE_HOME=${PERF_WORK_DIR}/home/.cache" \
  -e "TMPDIR=${PERF_WORK_DIR}/instances/1/tmp" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  --mount "type=bind,source=${MARIADB_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly" \
  --mount type=bind,source=/home/runner/.gitconfig,target=/home/runner/.gitconfig,readonly \
  --mount "type=bind,source=${MARIADB_OFFLINE_DIR},target=${MARIADB_OFFLINE_DIR},readonly" \
  "${MARIADB_CONTAINER_IMAGE}" sleep infinity

# 仅设置 PERF_PROXY 时执行（容器内 root，把宿主机 CA 锚点写进容器信任库）
docker exec --user 0 "${MARIADB_CONTAINER_NAME}" update-ca-trust extract

# 仅容器内存在 /etc/yum.repos.d/openEuler.repo 时执行（只改本次容器，且必须在装包之前）
docker exec --user 0 "${MARIADB_CONTAINER_NAME}" sed -i \
  -e '/^meta/ s/^\(.*\)$/#\1/g' \
  -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
  /etc/yum.repos.d/openEuler.repo
```

容器内准备与源码构建（以下均在容器内执行，安装依赖用容器内 root，编译用 Runner UID/GID）：

```bash
# 容器内以 root 安装编译与运行依赖（设置 PERF_PROXY 时追加 --setopt=proxy="${PERF_PROXY}"）
dnf install -y gcc gcc-c++ make cmake ninja-build bison \
  ncurses-devel openssl-devel zlib-devel libaio libaio-devel \
  pcre2-devel fmt-devel libxml2-devel numactl-libs numactl-devel \
  hostname findutils perl perl-Getopt-Long curl tar gzip xz

# 以下均在容器内以 Runner UID/GID 执行：
tar -xzf "${PERF_WORK_DIR}/mariadb-11.8.10.tar.gz" -C "${PERF_WORK_DIR}"

cmake -S "${PERF_WORK_DIR}/mariadb-11.8.10" -B "${PERF_WORK_DIR}/build" -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DENABLE_DTRACE=OFF \
  -DWITHOUT_ABI_CHECK=ON \
  -DCMAKE_INSTALL_PREFIX="${PERF_WORK_DIR}/mariadb" \
  -DINSTALL_LIBDIR=lib \
  -DINSTALL_SBINDIR=bin \
  -DINSTALL_SCRIPTDIR=bin \
  -DWITH_SSL=system \
  -DWITH_ZLIB=system \
  -DWITH_PCRE=system \
  -DWITH_MYSQLCOMPAT=ON \
  -DWITH_UNIT_TESTS=OFF \
  -DINSTALL_MYSQLTESTDIR= \
  -DPLUGIN_TOKUDB=NO \
  -DPLUGIN_MROONGA=NO \
  -DPLUGIN_ROCKSDB=NO \
  -DPLUGIN_SPIDER=NO \
  -DPLUGIN_CONNECT=NO \
  -DPLUGIN_OQGRAPH=NO \
  -DPLUGIN_SPHINX=NO \
  -DPLUGIN_COLUMNSTORE=NO \
  -DPLUGIN_S3=NO

# MariaDB 11.8 的 Ninja 图里有少量与生成头文件相关的边（DTrace 探针、ABI 头比较）
# 在并行构建下可能丢失先后关系；Ninja 能从上次成功的边继续，因此构建最多重试 3 次。
ninja -C "${PERF_WORK_DIR}/build" -j 8
ninja -C "${PERF_WORK_DIR}/build" install

ldd "${PERF_WORK_DIR}/mariadb/bin/mariadbd"
"${PERF_WORK_DIR}/mariadb/bin/mariadbd" --version
```

`-DENABLE_DTRACE=OFF` 与 `-DWITHOUT_ABI_CHECK=ON` 的原因：openEuler 镜像自带 `dtrace` 桩程序，会让 MariaDB 启用 DTrace 探针路径并要求链接一个 Ninja 图不生成的 `probes_mysql.o`；上游 ABI 头比较在容器内属无关校验且会受生成头时序影响。两者与 OLTP 指标无关，显式关闭后在 README 与脚本中保持同一组参数。

脚本检查 `mariadbd`、`mariadb`、`mariadb-admin`、`mariadb-install-db`、`mariadb_config` 均存在、`ldd` 无缺失库，并从 `mariadbd --version` 提取实际版本 `11.8.10` 写入 `${PERF_ACTUAL_VERSION_FILE}`；随后 `dispatch.sh` 写出 `${RESULTS_DIR}/build_variant.json`（`base`）。

- **脚本出处**：`scripts/builders/{dispatch,base,optimized}.sh`、`scripts/common.sh`

## 数据与运行顺序

`start` 阶段先校验容器 `State.Running == true` 且 `boostkit.mariadb.run-id` 与本次 `PERF_RUN_ID` 一致，检查任务端口未被占用，再执行数据库初始化与 `prepare` 模式启动：

```bash
# 1. 初始化实例（实例目录 ${PERF_WORK_DIR}/instances/1，root 免认证便于本地压测）
docker exec "${MARIADB_CONTAINER_NAME}" \
  "${PERF_WORK_DIR}/mariadb/bin/mariadb-install-db" --no-defaults \
  --basedir="${PERF_WORK_DIR}/mariadb" \
  --datadir="${PERF_WORK_DIR}/instances/1/data" \
  --auth-root-authentication-method=normal \
  --skip-test-db

# 2. 以 prepare 模式后台启动 mariadbd，并轮询 mariadb-admin ping
docker exec -d "${MARIADB_CONTAINER_NAME}" \
  "${PERF_WORK_DIR}/mariadb/bin/mariadbd" --no-defaults \
  --basedir="${PERF_WORK_DIR}/mariadb" \
  --datadir="${PERF_WORK_DIR}/instances/1/data" \
  --tmpdir="${PERF_WORK_DIR}/instances/1/tmp" \
  --socket="${PERF_WORK_DIR}/instances/1/mariadb.sock" \
  --pid-file="${PERF_WORK_DIR}/instances/1/mariadb.pid" \
  --port="${MARIADB_PORT}" --bind-address=127.0.0.1 \
  --max-connections=2048 --max-prepared-stmt-count=1048576 \
  --log-error="${PERF_WORK_DIR}/instances/1/mariadb.err" \
  --innodb-flush-log-at-trx-commit=0 --innodb-use-native-aio=OFF --skip-log-bin

# 3. 核验生效配置，并建库 sbtest
mariadb-admin --socket="${PERF_WORK_DIR}/instances/1/mariadb.sock" status
```

`prepare` 模式下核验 `max_connections >= 2048`、`max_prepared_stmt_count = 1048576`、`open_files_limit` 正常，然后配置 `root` 密码并 `CREATE DATABASE sbtest`。

`test` 阶段首先在宿主机构建固定提交的 Sysbench（`1.0.20` + `ebf1c90`，LuaJIT `c6ffc141a8762b41703f9287d63d93622a13dd8f`，并把 `THREAD_INIT_TIMEOUT` 由 30 秒改到 300 秒以适配 256 线程），链接私有 `${PERF_WORK_DIR}/mariadb` 头文件与 `libmariadb`（`-Wl,-rpath,${PERF_WORK_DIR}/mariadb/lib`），并校验 `oltp_read_write.lua`、`oltp_read_only.lua`、`oltp_write_only.lua` 可加载：

```bash
# 宿主机私有目录内构建 Sysbench（源码包已做 SHA-256 校验，解压时 --strip-components=1）
./autogen.sh
PATH="${PERF_WORK_DIR}/mariadb/bin:${PATH}" \
LDFLAGS="-Wl,-rpath,${PERF_WORK_DIR}/mariadb/lib" \
  ./configure --with-mysql
make -j"$(getconf _NPROCESSORS_ONLN)"
```

随后按编号顺序执行数据准备、快照与正式压测：

1. 数据准备：`oltp_read_write prepare`，16 张表 × 1,000,000 行，16 线程；检查日志无 `FATAL:`，并在 `information_schema.tables` 中确认 `sbtest1`～`sbtest16` 全部齐全（缺表即失败，不补零）。
2. 快照：`mariadb-admin shutdown` 正常停库，检查磁盘余量 ≥ 快照尺寸 + 5 GiB，用 `cp -a --reflink=never` 把 `${DATADIR}` 复制到 `${PERF_WORK_DIR}/instances/1/snapshot`。
3. 切到正式模式：以 `benchmark` 模式重启 `mariadbd`（`--innodb-flush-log-at-trx-commit=1 --innodb-use-native-aio=ON --log-bin=${DATADIR}/mariadb-bin`），并把 5 项生效配置写入 `${RESULTS_DIR}/mariadb-benchmark-config.log`。
4. 正式压测：按 `read_only` → `read_write`（重启后）→ `write_only`（从快照恢复并重启后）顺序，每个场景静置 10 秒，先以 `oltp_read_only`、64 线程预热 **60 秒**（不计入指标），再按 **256、128、32、1** 线程顺序各运行 **60 秒**正式测试；每轮原始输出单独落 `${RESULTS_DIR}/sysbench-runs/`。
5. 收尾：`stop` 阶段保存 `mariadb.err` 与 `docker logs` 到 `${RESULTS_DIR}/service-logs/`，正常关闭 `mariadbd`，核对标签后停止并删除本任务容器，最后清理 `${PERF_WORK_DIR}/instances`（不触碰 `${RESULTS_DIR}` 与公共离线目录）；失败时保留 `${PERF_WORK_DIR}` 全量与 `results/` 供排障。

正式测试与预热的实际命令形态（`--threads=` 由矩阵替换，`<场景>` ∈ `read_only|read_write|write_only`）：

```bash
LUA_PATH="${SYSBENCH_LUA_DIR}/?.lua;;" LD_LIBRARY_PATH="${PERF_WORK_DIR}/mariadb/lib" \
  "${SYSBENCH_BIN}" --db-driver=mysql \
  --mysql-host=127.0.0.1 --mysql-port="${MARIADB_PORT}" \
  --mysql-user=root --mysql-password="${MARIADB_PASSWORD}" \
  --mysql-db=sbtest --table_size=1000000 --tables=16 --threads=256 --time=60 \
  --percentile=95 --report-interval=1 \
  "${SYSBENCH_LUA_DIR}/oltp_<场景>.lua" run
```

负载矩阵（两架构完全相同；每场景合计 60 秒预热 + 4 × 60 秒正式）：

| 场景 | Lua 脚本 | 并发（正式） | 预热 | 正式时长 | 数据规模 | 实测耗时/磁盘 |
|---|---|---|---|---|---|---|
| `read_only` | `oltp_read_only.lua` | 256 / 128 / 32 / 1 | 64 线程 60 秒 | 每档 60 秒 | 16 表 × 1,000,000 行 | 单场景约 5 分钟 |
| `read_write` | `oltp_read_write.lua` | 256 / 128 / 32 / 1 | 64 线程 60 秒 | 每档 60 秒 | 同上 | 单场景约 5 分钟（含重启） |
| `write_only` | `oltp_write_only.lua` | 256 / 128 / 32 / 1 | 64 线程 60 秒 | 每档 60 秒 | 同上 | 单场景约 6 分钟（含快照恢复） |

数据目录约 5 GiB、快照约 4 GiB，`${PERF_WORK_DIR}` 实测峰值约 12 GiB；aarch64 Runner 上 `build` 约 4 分钟、`start` 约 5 秒、`test` 约 17 分钟，四阶段合计约 22 分钟（`case.yaml` 的 `timeout_minutes: 360` 留足编译与重试余量）。

- **脚本出处**：`scripts/stages/{start,test,stop}.sh`、`scripts/prepare_sysbench.sh`

## 指标与产物

指标全部来自正式 `run` 轮次（预热轮不纳入），由 `${RESULTS_DIR}/results.json` 的 `results` 对象提供，每项带 `scenario`、`threads`、`source_field` 三个分组字段：

| 指标 | 来源 | 单位 | 方向 |
|---|---|---|---|
| `TPS` | `sysbench` 汇总段 `transactions: ... (X per sec.)` | `transactions/s` | 越大越好（`higher_is_better`） |
| `QPS` | 同一汇总段 `queries: ... (X per sec.)` | `queries/s` | 越大越好（`higher_is_better`） |
| `P95 latency` | 同一汇总段 `95th percentile:` | `ms` | 越小越好（`lower_is_better`） |

指标总数为 **36 项**：3 个场景 × 4 个并发档（256/128/32/1）× 3 个指标。报告按二维矩阵分组：行是 `threads`（`row_label` = 线程数，顺序 256/128/32/1），列是 `TPS`/`QPS`/`P95 latency`（`column_order`），每个场景一组（`read_only`/`read_write`/`write_only`）；单档位场景才使用 `single_note` 文案「TPS、QPS 越大越好；P95 延迟越小越好」。

产物清单：

| 产物 | 内容 | 生成方 |
|---|---|---|
| `${RESULTS_DIR}/build_variant.json` | 构建变体 `base` | Framework 阶段 |
| `${RESULTS_DIR}/source-checksum.txt`、`binary-version.txt`、`toolchain-versions.txt` | 源码 SHA-256、实际 `mariadbd` 版本、容器内工具链版本 | Framework 阶段 |
| `${RESULTS_DIR}/cmake-configure.log`、`ninja-build.log`、`mariadb-install-db.log` | 编译与初始化原始日志 | Framework 阶段 |
| `${RESULTS_DIR}/sysbench_raw.log` | 全部预热与 12 次正式运行的完整 stdout | Framework 阶段 |
| `${RESULTS_DIR}/sysbench-runs/` | 每轮独立原始日志（`warmup-<场景>.log`、`run-<场景>-threads<N>.log`） | Framework 阶段 |
| `${RESULTS_DIR}/mariadb-benchmark-config.log`、`service-logs/` | 正式模式生效 SQL 参数、`mariadb.err`、`docker logs` | Framework 阶段 |
| `${RESULTS_DIR}/results.json` | 36 项指标（含 `scenario`/`threads`/`source_field`） | 解析器 `scripts/results/collect_sysbench.py` |
| 运行目录下 `results.json`、`status.json`、`report.md` | Framework 归一化结果、阶段状态、Markdown 报告 | Framework `finalize`；独立入口另写一份到 `--results-dir` |

解析严格性：`collect_sysbench.py` 用正则要求每个日志文件恰好出现 1 次 `transactions`/`queries`/`95th percentile` 汇总，缺失或多值即失败；出现 `FATAL:` 立即失败；矩阵缺任一轮（3 × 4 = 12 轮）即失败；数值必须有限且 `> 0`。任何情况都不补零、不静默降级。

- **脚本出处**：`scripts/results/collect_sysbench.py`、`scripts/results/standalone_runtime.py`

## 独立运行

在仓库根目录运行（Runner 需具备 Docker 权限、至少 4 个 NUMA 节点且 node 3 至少 8 核可用）：

```bash
bash software/Database/mariadb/mariadb_test.sh \
  --version 11.8.10 --variant base \
  --results-dir /home/runner/mariadb-results/11.8.10
```

独立入口依次执行构建、启动、压测与停止（失败或中断时通过 `EXIT` trap 调用 `stop` 收口），并在结果目录写出 `results.json`、`status.json` 和 `report.md`；默认仅清理本次自行创建的 `/home/runner/boostkit-perf/mariadb/local-*` 目录（添加 `--keep-workdir` 可保留排障）。`--variant optimized` 会在构建阶段明确失败并返回非零，不会写出 `build_variant.json`，也不会回退到 `base`；独立入口写出的 `results.json` 不带 baseline 标记，只有 Framework/Blue 流程在有基线时才会写入 `update_baseline` 相关字段（本用例派发时固定 `update_baseline=false`）。

- **脚本出处**：`mariadb_test.sh`、`scripts/results/standalone_runtime.py`

## 与参考材料的关系

本用例改编自仓库内 `software/Database/mysql` 的容器化参考实现（同一台 8C32G 容器 + 宿主机 Sysbench 客户端拓扑），差异如下：

| 差异 | 当前做法与原因 |
|---|---|
| 软件包来源与构建 | MySQL 官方同时提供 x86_64/aarch64 二进制包；MariaDB 官方 `bintar` 仅提供 x86_64，无 aarch64。本用例两架构都用官方 `mariadb-11.8.10.tar.gz` 源码包，在 8U32G 私有容器内用相同 CMake + Ninja 参数编译安装。 |
| 容器生命周期起点 | MySQL 在 `start` 阶段才创建容器；本用例按仓库规范在 `build` 阶段创建容器并在 `start`/`test`/`stop` 全程复用同一容器（阶段间靠运行 ID 派生名与标签找回）。 |
| 数据库初始化与启停 | 使用 `mariadb-install-db --auth-root-authentication-method=normal` 替代 MySQL 的 `--initialize-insecure`；用 `docker exec -d mariadbd` 替代 `--daemonize`。 |
| 离线可用性 | Runner 无法直连 `github.com`，Sysbench/LuaJIT 改为「离线归档 + SHA-256 固定」优先、`gh-proxy` 镜像兜底、`git clone` 仅在能直连时使用；MariaDB 源码走 `archive.mariadb.org` 或预置归档。 |
| OLTP 负载规模 | 按确认口径为 16 表 × 1,000,000 行、预热 60 秒、正式 60 秒，保持 3 场景 × 4 并发 36 项矩阵。 |

## 已知限制

- `optimized` 变体未实现：选择后构建阶段明确失败，不退回 `base`，不写 `build_variant.json`。
- 容器固定使用 NUMA node 3 且要求该节点至少 8 个可用 CPU（宿主为 4 节点，本机 CPU 由 `lscpu` 读取）；NUMA 节点数不足的机器无法执行，本机 WSL（单 NUMA 节点）只做静态校验，正式证据来自 aarch64 Runner。
- x86_64 分支目前只有静态校验（`pytest`、`catalog.py validate`），未在 x86_64 目标机执行完整四阶段；两架构共用同一脚本与同一负载矩阵。
- 宿主机 Sysbench 客户端需要编译依赖，缺失时脚本会 `sudo -n dnf install`（只装 `gcc`/`make`/`autoconf` 一类构建包，不改软件源与信任库）；若 Runner 无免密 `sudo`，需预置这些包。
- MariaDB 11.8 的 Ninja 图在并行构建下存在少量生成头/DTrace/ABI 检查时序问题：脚本显式关闭 DTrace 与 ABI 头比较，并对 `ninja` 做最多 3 次续跑重试，最终以版本探测与 `ldd` 校验判定成功。
- 单节点单实例：不做主从、复制或并行查询扩展，指标只反映单实例 OLTP 能力。
- `--innodb-flush-log-at-trx-commit=0` 只用于数据准备，正式测试固定为 `1`（保持可复现的持久化口径）。
- `read_write` 场景在 32 线程及以上会出现 Sysbench 报告的少量事务错误（`err/s` 约 1%，成因是并发更新下的锁冲突/死锁重试），指标只取 Sysbench 汇总的成功事务与 P95，原始错误计数保留在 `sysbench-runs/` 与 `sysbench_raw.log` 中；未启用 `--mysql-ignore-errors`，以保持与 `software/Database/mysql` 相同口径。

## 实测结果

aarch64 Blue 运行 [`46229456034`](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46229456034)（`architecture=aarch64`、`variant=base`、`update_baseline=false`）**success**，`status.json` 为 `status=passed`、`cleanup_status=passed`，36 项指标全部解析成功。运行在 8 CPU / 32 GiB、NUMA node 3 的 openEuler 24.03 LTS SP4 容器内，宿主机为 Kunpeng 950 7592C（384 vCPU，4 NUMA 节点），客户端为宿主机 Sysbench 1.0.20：

| 场景 | 线程 | TPS | QPS | P95 延迟 (ms) |
|---|---|---|---|---|
| `read_only` | 256 | 5,366.18 | 85,858.90 | 97.55 |
| `read_only` | 128 | 5,924.62 | 94,793.96 | 87.56 |
| `read_only` | 32 | 9,549.88 | 152,798.16 | 3.02 |
| `read_only` | 1 | 737.55 | 11,800.85 | 1.79 |
| `read_write` | 256 | 1,453.06 | 29,313.13 | 530.08 |
| `read_write` | 128 | 2,786.30 | 55,958.96 | 173.58 |
| `read_write` | 32 | 6,131.98 | 122,757.49 | 8.43 |
| `read_write` | 1 | 356.71 | 7,134.26 | 4.41 |
| `write_only` | 256 | 3,140.10 | 18,840.58 | 235.74 |
| `write_only` | 128 | 4,051.76 | 24,310.58 | 121.08 |
| `write_only` | 32 | 7,721.99 | 46,331.94 | 9.73 |
| `write_only` | 1 | 923.51 | 5,541.08 | 2.35 |

读数说明：

- 每个场景先跑 1 次 60 秒预热（不计入指标），随后每档并发跑 1 次 60 秒正式测试；表内数值就是该轮 Sysbench 汇总行，不做多轮中位数或裁剪。
- 容器只有 8 个 CPU 配额，`read_only` 在 32 线程已饱和，128/256 线程 TPS 反而下降属排队与上下文切换开销。
- `read_write` 在 32/128/256 线程有约 1% 事务失败（`err/s` 最高约 33，Sysbench 自己统计的重试/死锁错误），TPS 只计成功事务；原始 `sysbench_runs/run-read_write-threads*.log` 与 `sysbench_raw.log` 保留了每一秒的 `err/s`，本用例不隐藏、不补零，也不把失败事务折算进指标。

> **当前验证状态（2026-11-29）**：aarch64 Blue 运行 [`46229456034`](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46229456034) **success**，`status.json` 为 `status=passed`、`cleanup_status=passed`；四阶段耗时为 `build` 约 4 分钟、`start` 约 5 秒、`test` 约 17 分钟、`stop` 清理成功，36 项指标全部解析。本节数值取自该 run（head `b506ec87`，与最终 head 只差本 README 的数值段落，用例脚本一致），PR 的正式证据段引用最终 head 上的复核 run（同一矩阵复跑，数值存在正常波动）；x86_64 只做静态校验（`pytest`、`catalog.py validate`），本机 WSL 单 NUMA 节点无法满足「node 3 至少 8 核」的固定拓扑。
