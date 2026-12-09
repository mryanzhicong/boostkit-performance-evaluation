# PostgreSQL 18.7 性能测试

本用例在 openEuler 24.03 LTS SP4 私有容器（8 CPU / 32 GiB，优先绑定 NUMA node 3）内构建未经修改的上游 PostgreSQL 18.7 服务端，
并由宿主机上同样由上游源码编译的 `pgbench` 18.7 客户端通过 `127.0.0.1:<端口>` 施加 TPC-B 风格 OLTP 负载：`select-only`（只读）、
`tpcb-like`（读写混合）、`simple-update`（写为主）三个场景，各取 256/128/32/1 四档客户端并发。被测软件支持 aarch64 与 x86_64，
两个架构使用完全相同的容器配额、数据集与并发矩阵。

- **入口脚本**：`software/Database/postgresql/postgresql_test.sh`（独立入口）与 Framework 六阶段调用同一批阶段函数
  `build_postgresql` / `start_postgresql_service` / `run_postgresql_benchmarks` / `stop_postgresql_service`，两条路径的构建、启动、测量、
  清理行为一致。
- **容器规格**：`--cpus=8 --memory=32g`，CPU 与 NUMA 由脚本按拓扑读取（优先 `node3`，该节点可用 CPU 少于 8 个时退回可用 CPU 最多的节点），
  服务端进程、数据目录与日志全部在该容器内。
- **客户端位置**：`pgbench` 在宿主机编译并运行（只编 `libpq` 与 `pgbench`，不把客户端塞进 8 CPU 容器与服务器抢配额），
  通过 `--network=host` 的环回地址访问容器内服务端。
- **变体**：`base` 为上游默认构建。调优版入口位于 `scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建阶段明确失败
  （退出码 30），不会退回基础版，也不会写出 `build_variant.json`。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| 被测软件 PostgreSQL | 上游源码归档 [postgresql-18.7.tar.bz2](https://ftp.postgresql.org/pub/source/v18.7/postgresql-18.7.tar.bz2)，SHA-256 `441dfae4280cae3e0425e5f876f80559fb0731c140f1aae22b3e5a54d0411bfd`（与官方 `postgresql-18.7.tar.bz2.sha256` 逐字节一致）；容器内 `./configure --prefix=… && make -j 8 && make install` | 源码树 `${PERF_WORK_DIR}/postgresql-18.7/`，安装前缀 `${PERF_WORK_DIR}/postgresql/` |
| 测试工具 pgbench | 与服务器同一份官方源码归档，宿主机侧编译（关闭 readline/zlib/ICU/LLVM/LZ4/Zstd/OpenSSL 等可选依赖，只构建 `src/interfaces/libpq`、`src/common`、`src/port`、`src/bin/pgbench`） | 可执行 `${PERF_WORK_DIR}/pgbench-client/bin/pgbench`，库 `${PERF_WORK_DIR}/pgbench-client/lib/libpq.so*` |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/)（按架构取 `openEuler-docker.<arch>.tar.xz`） | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load`，并核对镜像架构与容器内 `/etc/os-release` |

`pgbench` 由 PostgreSQL 项目随源码发布，是本用例唯一使用的压测工具，不存在自研 harness；三个场景全部使用其内置脚本
（`-b select-only`、`-b tpcb-like`、`-b simple-update`），不加载外部 SQL 文件。

## PostgreSQL 获取、构建与容器启动

### 1. 获取顺序与校验

获取顺序固定为：公共离线目录 `/home/runner/software/postgresql/` → 本任务缓存 `${PERF_WORK_DIR}` → 镜像下载
（优先 `mirrors.aliyun.com`，失败或校验不符时退回 `ftp.postgresql.org`）。归档与架构无关，只有一种包名与一个校验值：

| 文件 | 适用架构 | 大小 | SHA-256 |
|---|---|---|---|
| `postgresql-18.7.tar.bz2` | x86_64、aarch64 共用 | 23,155,657 字节 | `441dfae4280cae3e0425e5f876f80559fb0731c140f1aae22b3e5a54d0411bfd` |

以下是实际命令形态（`${PERF_SOURCE_URL}` 为上面两个镜像之一，`${PERF_SOURCE_SHA256}` 为上表校验值）：

```bash
# 离线目录优先：命中即校验并复制到本任务缓存，不再访问网络
sha256sum /home/runner/software/postgresql/postgresql-18.7.tar.bz2
curl -fSL --retry 2 --connect-timeout 30 -o "${PERF_WORK_DIR}/postgresql-18.7.tar.bz2.part" "${PERF_SOURCE_URL}"
sha256sum "${PERF_WORK_DIR}/postgresql-18.7.tar.bz2.part"   # 必须等于 ${PERF_SOURCE_SHA256}
mv "${PERF_WORK_DIR}/postgresql-18.7.tar.bz2.part" "${PERF_WORK_DIR}/postgresql-18.7.tar.bz2"
```

校验不通过时删除临时文件并尝试下一个来源，全部失败即以退出码 30 结束；校验通过后把 `archive=…` 与 `sha256=…` 写入
`${RESULTS_DIR}/source-checksum.txt` 作为证据。

### 2. 容器创建

容器名 `boostkit-postgresql-<arch>-<runid>-<instance>`，标签 `boostkit.postgresql.run-id=<PERF_RUN_ID>`，清理时按标签核对后
才 `docker stop`/`docker rm`。服务端口 `PG_PORT` 由运行 ID 派生（`20000 + cksum(PERF_RUN_ID) % 20000`），不与固定端口冲突。
以下是实际命令形态：

```bash
docker run --detach --name "${PG_CONTAINER_NAME}" \
  --label "boostkit.postgresql.run-id=${PERF_RUN_ID}" \
  --cpus=8 --cpuset-cpus="${PG_CPU_SET}" --cpuset-mems="${PG_NUMA_NODE}" \
  --memory=32g --ulimit nofile=65535:65535 --network=host --user "$(id -u):$(id -g)" \
  -e "HOME=${PG_HOME_DIR}" -e "XDG_CACHE_HOME=${PG_HOME_DIR}/.cache" -e "TMPDIR=${PG_TMP_DIR}" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  "${PG_CONTAINER_IMAGE}" sleep infinity
```

`${PG_CPU_SET}` 与 `${PG_NUMA_NODE}` 由容器内 Python 读取 `os.sched_getaffinity(0)` 与
`/sys/devices/system/cpu/cpu<N>/node<M>` 生成，优先 `node3`（该节点可用 CPU 至少 8 个时使用），否则取可用 CPU 最多的节点，
不写死 CPU 编号区间。镜像来源只有官方归档，不访问 Docker Hub；`docker load` 后先核对 `.Architecture` 与容器内
`/etc/os-release` 的 `VERSION=24.03 (LTS-SP4)`。

### 3. 容器内准备

镜像自带的软件源先切到华为云镜像（只改本次容器，不改宿主机），再安装构建与运行依赖；`PERF_PROXY` 启用时把宿主机 CA 锚点
只读挂到 `/etc/pki/ca-trust/source/anchors/` 并在容器内以 root 执行 `update-ca-trust extract`，`dnf` 通过 `--setopt=proxy=${PERF_PROXY}`
走同一个代理。以下是实际命令形态：

```bash
docker exec --user 0 "${PG_CONTAINER_NAME}" sed -i \
  -e '/^meta/ s/^\(.*\)$/#\1/g' -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
  /etc/yum.repos.d/openEuler.repo
docker exec --user 0 "${PG_CONTAINER_NAME}" dnf install -y gcc make tar bzip2 xz findutils which perl curl diffutils \
  glibc-langpack-en glibc-devel kernel-headers
docker exec "${PG_CONTAINER_NAME}" sh -c 'gcc --version && make --version && tar --version && bzip2 --version' \
  > "${RESULTS_DIR}/toolchain-versions.txt"
```

### 4. 构建与安装

在容器内解包后直接原地构建（`--prefix` 指向容器与宿主机同路径的 `${PERF_BASE_DIR}`），关闭全部可选依赖以避免引入与本负载
无关的开发包；构建日志、配置日志、二进制版本与依赖检查结果全部落到结果目录。以下是实际命令形态：

```bash
docker exec "${PG_CONTAINER_NAME}" mkdir -p "${PG_SOURCE_DIR}"
docker exec "${PG_CONTAINER_NAME}" tar -xjf "${PERF_WORK_DIR}/postgresql-18.7.tar.bz2" -C "${PG_SOURCE_DIR}" --strip-components=1
docker exec "${PG_CONTAINER_NAME}" sh -c 'cd "$1" && ./configure --prefix="$2" \
  --without-readline --without-zlib --without-icu --without-llvm --without-lz4 --without-zstd \
  --without-openssl --without-gssapi --without-ldap --without-pam --without-systemd --without-selinux' \
  sh "${PG_SOURCE_DIR}" "${PG_BASE_DIR}"
docker exec "${PG_CONTAINER_NAME}" sh -c 'cd "$1" && make -j 8'   sh "${PG_SOURCE_DIR}"
docker exec "${PG_CONTAINER_NAME}" sh -c 'cd "$1" && make install' sh "${PG_SOURCE_DIR}"
docker exec "${PG_CONTAINER_NAME}" ldd "${PG_BASE_DIR}/bin/postgres"        # 不允许出现 "not found"
docker exec "${PG_CONTAINER_NAME}" "${PG_BASE_DIR}/bin/postgres" --version  # 必须报告 18.7
```

`postgres --version` 的解析结果写入 `${PERF_ACTUAL_VERSION_FILE}`（默认 `${RESULTS_DIR}/actual-version.txt`），Framework 与独立
入口都据此校验「请求版本 = 实际构建版本」，不一致即失败。

### 5. 宿主机上的 pgbench 客户端

同一份归档在宿主机再解包一次，只编译 `libpq` 与 `pgbench`；不向宿主机安装任何 PostgreSQL 包，也不改宿主机的软件源或信任库。
以下是实际命令形态：

```bash
tar -xjf "${PERF_WORK_DIR}/postgresql-18.7.tar.bz2" -C "${PG_CLIENT_SOURCE_DIR}" --strip-components=1
cd "${PG_CLIENT_SOURCE_DIR}" && ./configure --prefix="${PG_CLIENT_PREFIX}" \
  --without-readline --without-zlib --without-icu --without-llvm --without-lz4 --without-zstd \
  --without-openssl --without-gssapi --without-ldap --without-pam --without-systemd --without-selinux
make -C src/interfaces/libpq -j "$(nproc)"
make -C src/common -j "$(nproc)"
make -C src/port -j "$(nproc)"
make -C src/bin/pgbench -j "$(nproc)"
install -m 0755 src/bin/pgbench/pgbench "${PG_CLIENT_PREFIX}/bin/pgbench"
LD_LIBRARY_PATH="${PG_CLIENT_PREFIX}/lib" "${PG_CLIENT_PREFIX}/bin/pgbench" --version
```

- **脚本出处**：`software/Database/postgresql/scripts/common.sh`（获取、容器、配置与客户端调用）、
  `scripts/builders/base.sh`（容器内依赖、configure、make、install 与版本核对）、
  `scripts/prepare_pgbench.sh`（宿主机客户端构建）。

## 数据与运行顺序

服务端与测量都在同一份固定矩阵下执行，x86_64 与 aarch64 的容器配额、数据集大小、并发档位、时长完全一致。

1. **初始化实例**：`initdb` 建立数据目录，`--auth-local=trust --auth-host=trust` 只允许环回连接、不设口令；建库 `pgbench`，
   以 `fsync=off synchronous_commit=off full_page_writes=off` 的 `prepare` 模式启动，缩短造数时间。

   ```bash
   docker exec --user "${PG_SERVER_UID}:${PG_SERVER_GID}" "${PG_CONTAINER_NAME}" \
     "${PG_BASE_DIR}/bin/initdb" -D "${PGDATA}" -U postgres \
     --auth-local=trust --auth-host=trust --encoding=UTF8 --locale=C --no-sync
   docker exec -d --user "${PG_SERVER_UID}:${PG_SERVER_GID}" "${PG_CONTAINER_NAME}" \
     "${PG_BASE_DIR}/bin/postgres" -D "${PGDATA}" -c config_file="${PG_CONFIG_FILE}" \
     -c fsync=off -c synchronous_commit=off -c full_page_writes=off
   docker exec "${PG_CONTAINER_NAME}" "${PG_BASE_DIR}/bin/psql" -h 127.0.0.1 -p "${PG_PORT}" -U postgres -c 'CREATE DATABASE pgbench'
   ```

2. **造数**：容器内用同一版 `pgbench -i -s 100` 建立 100 个 scale 的 TPC-B 数据集，随后 `VACUUM (ANALYZE)`，并用行数校验数据完整性
   （`pgbench_accounts` 必须为 10,000,000 行、`pgbench_branches` 100 行、`pgbench_tellers` 1,000 行）。

   ```bash
   docker exec "${PG_CONTAINER_NAME}" "${PG_BASE_DIR}/bin/pgbench" -i -s 100 \
     -h 127.0.0.1 -p "${PG_PORT}" -U postgres pgbench
   docker exec "${PG_CONTAINER_NAME}" "${PG_BASE_DIR}/bin/psql" -h 127.0.0.1 -p "${PG_PORT}" -U postgres \
     -d pgbench -c 'VACUUM (ANALYZE)'
   docker exec "${PG_CONTAINER_NAME}" "${PG_BASE_DIR}/bin/psql" -h 127.0.0.1 -p "${PG_PORT}" -U postgres \
     -d pgbench -At -c 'SELECT count(*) FROM pgbench_accounts'
   ```

3. **打快照**：停库后检查磁盘（快照体积 + 5 GiB 余量），用 `cp -a --reflink=never` 复制整个 `PGDATA` 到 `${PG_SNAPSHOT_DIR}`；
   两个写场景开始前都用这份快照覆盖数据目录，保证写场景从同一初始状态起跑。

   ```bash
   docker exec "${PG_CONTAINER_NAME}" "${PG_BASE_DIR}/bin/pg_ctl" -D "${PGDATA}" -m fast -w stop
   dsync_bytes=$(du -sb "${PGDATA}" | awk '{print $1}')   # 与 df -B1 --output=avail "${PERF_WORK_DIR}" 比较
   cp -a --reflink=never "${PGDATA}" "${PG_SNAPSHOT_DIR}"
   rm -rf -- "${PGDATA}" && cp -a --reflink=never "${PG_SNAPSHOT_DIR}" "${PGDATA}"   # 写场景前恢复
   ```

4. **按 benchmark 模式重启**：`fsync=on synchronous_commit=on full_page_writes=on`，`shared_buffers=8GB`、
   `effective_cache_size=24GB`、`work_mem=64MB`、`maintenance_work_mem=1GB`、`max_wal_size=8GB`、`max_connections=2048`；
   启动后先 `pg_isready` 轮询，再读回 `max_connections/shared_buffers/fsync/synchronous_commit` 核对生效值，写入
   `${RESULTS_DIR}/postgresql-settings.log`。

   ```bash
   docker exec -d "${PG_CONTAINER_NAME}" "${PG_BASE_DIR}/bin/postgres" -D "${PGDATA}" \
     -c config_file="${PG_CONFIG_FILE}" -c fsync=on -c synchronous_commit=on -c full_page_writes=on
   docker exec "${PG_CONTAINER_NAME}" "${PG_BASE_DIR}/bin/psql" -h 127.0.0.1 -p "${PG_PORT}" -U postgres -d postgres -At \
     -c "SELECT current_setting('max_connections'), current_setting('shared_buffers'), current_setting('fsync'), current_setting('synchronous_commit')"
   ```

5. **预热与正式测量**：每个场景先跑 1 次 64 客户端、60 秒的预热（不计入指标），随后按 256 → 128 → 32 → 1 的顺序各跑 1 次 60 秒正式测试；
   每轮之间 `sleep 10`，让 WAL 与后台进程回稳。写场景在预热前恢复快照。以下是实际命令形态：

   ```bash
   # 预热（select-only 场景示例）
   LD_LIBRARY_PATH="${PG_CLIENT_PREFIX}/lib" "${PG_CLIENT_PREFIX}/bin/pgbench" -n \
     -h 127.0.0.1 -p "${PG_PORT}" -U postgres -b select-only -c 64 -j 64 -T 60 --no-vacuum
   # 正式轮次（tpcb-like、256 客户端示例）
   LD_LIBRARY_PATH="${PG_CLIENT_PREFIX}/lib" "${PG_CLIENT_PREFIX}/bin/pgbench" -n \
     -h 127.0.0.1 -p "${PG_PORT}" -U postgres -b tpcb-like -c 256 -j 256 -T 60 --no-vacuum \
     > "${RESULTS_DIR}/pgbench-runs/run-read_write-clients256.log" 2>&1
   ```

6. **解析与清理**：`pgbench` 每轮输出单独落 `${RESULTS_DIR}/pgbench-runs/`，解析器只读这些原始文件；随后停库、
   按标签删除容器、删除私有工作目录（`--keep-workdir` 时保留）。

各场景与档位（两个架构相同）：

| 场景 | `pgbench` 内置脚本 | 客户端并发 | 单轮时长 | 预热 | 数据集 | 预计耗时 |
|---|---|---|---|---|---|---|
| `read_only`（只读） | `select-only` | 256 / 128 / 32 / 1 | 60 s | 64 客户端 60 s | scale 100（`pgbench_accounts` 10,000,000 行，约 1.5 GB） | 约 5 分钟 |
| `read_write`（读写混合） | `tpcb-like` | 256 / 128 / 32 / 1 | 60 s | 64 客户端 60 s | 同上，含快照恢复 | 约 6 分钟 |
| `write_only`（写为主） | `simple-update` | 256 / 128 / 32 / 1 | 60 s | 64 客户端 60 s | 同上，含快照恢复 | 约 6 分钟 |

一次完整运行合计 3 场景 ×（1 次预热 + 4 次正式）× 60 秒 ≈ 15 分钟测量时间，加造数、快照与构建约 30–40 分钟；
磁盘需要约 6 GB（数据目录 + 快照 + WAL）。

- **脚本出处**：`scripts/stages/start.sh`（initdb、配置生成、启动与生效值核对）、`scripts/stages/test.sh`
  （造数、校验、快照、场景循环与解析调用）、`scripts/stages/stop.sh`（停库、日志归档、容器与私有目录清理）。

## 指标与产物

每个（场景 × 并发档）取 `pgbench` 汇总输出中的三个字段，共 3 × 4 × 3 = **36 项指标**；分组规则为
`scenario`（`read_only`/`read_write`/`write_only`）× `threads`（客户端并发 256/128/32/1），列固定为
`TPS`、`latency average`、`initial connection time`，与 `case.yaml` 的 `metrics.collection` 和 `column_order` 一致。`pgbench` 只在客户端数
大于 1 时输出 `latency stddev`，为保证 256/128/32/1 四档矩阵口径统一，该字段不进入指标集，但仍完整保留在原始日志中。

| 场景 | 指标 | 来源（原始输出字段） | 单位 | 方向 |
|---|---|---|---|---|
| 三个场景各自 4 档并发 | TPS | `tps = … (without initial connection time)` | transactions/s | 越大越好 |
| 三个场景各自 4 档并发 | latency average | `latency average = … ms` | ms | 越小越好 |
| 三个场景各自 4 档并发 | initial connection time | `initial connection time = … ms` | ms | 越小越好 |

解析严格性：每轮日志中三个字段必须**各出现且仅出现一次**、数值有限且大于 0；`number of transactions actually processed`
必须恰好出现一次且大于 0；`number of failed transactions` 出现时必须为 0；日志中一旦出现 `pgbench: error`、`pgbench: fatal`
或 `FATAL:` 直接判失败。缺样本、多样本、重名样本都失败并打印文件名，**绝不补零、不降级、不重测**。

产物清单（`${RESULTS_DIR}` 下）：

| 产物 | 内容 | 生成方 |
|---|---|---|
| `pgbench_raw.log` | 全部预热与正式轮次的 `pgbench` 原始输出拼接 | 阶段脚本 |
| `pgbench-runs/run-<scenario>-clients<N>.log` | 单轮原始输出，解析器唯一输入 | 阶段脚本 |
| `build_variant.json` | 变体与关键参数（`variant=base`） | Framework |
| `results.json` | 36 项指标 + 软件/版本/架构/参数 | 阶段脚本（`collect_pgbench.py`），Framework 归一化 |
| `postgresql-settings.log` | 启动后读回的关键 GUC 生效值 | 阶段脚本 |
| `toolchain-versions.txt`、`configure.log`、`make-build.log`、`binary-version.txt` | 容器内工具链、配置、构建与版本证据 | 阶段脚本 |
| `source-checksum.txt`、`initdb.log`、`service-logs/postgresql-1.log` | 源码校验值、初始化日志、服务端日志 | 阶段脚本 |
| `report.md`、`status.json`、`system_info.json`、`build_info.json` | 独立入口生成的可读报告、状态与机器信息 | 独立入口 |

- **脚本出处**：`scripts/results/collect_pgbench.py`（严格解析并生成 36 项指标）、`scripts/results/standalone_runtime.py`
  （系统信息、构建信息、最终报告与 `status.json`）。

## 独立运行

```bash
bash software/Database/postgresql/postgresql_test.sh \
  --version 18.7 --variant base \
  --results-dir /home/runner/postgresql-results/18.7
```

`--variant optimized` 会在构建阶段以退出码 30 失败；`--keep-workdir` 保留 `${PERF_WORK_DIR}` 便于排查；结果目录不存在时新建，
已存在时按运行 ID 追加，不覆盖历史结果。入口内部实际执行的操作与前面各节一致，按顺序展开为：拉取并校验归档 →
创建容器并装依赖 → `configure`/`make`/`make install` → 宿主机编译 `pgbench` → `initdb` 与建库 → `pgbench -i -s 100` 与行数校验 →
打快照 → benchmark 模式重启 → 三场景预热与四档正式测量 → `collect_pgbench.py` 解析 → 停库、删除容器、清理私有目录。

## 与参考材料的关系

- 负载直接使用 PostgreSQL 官方随源码发布的 `pgbench` 内置脚本（TPC-B 的只读、读写混合与简单更新三种变体），没有改写 SQL，
  也没有引入 `pg_stat_statements`、`pg_prewarm` 等附加组件。
- 用例结构与同目录的 `mysql`、`mariadb` 保持一致：服务端在私有容器内、压测客户端在宿主机、指标矩阵按「场景 × 并发档 × 字段」展开。
- 与上游文档的差异只在部署方式：`shared_buffers`/`effective_cache_size` 等 GUC 按 8 CPU / 32 GiB 容器给定值，不使用上游示例中的
  裸机参数，也没有启用连接池或只读副本。

## 已知限制

- **`optimized` 未实现**：`scripts/builders/optimized.sh` 直接返回 30，不会退回 `base`，也不会写出变体产物。
- **NUMA 选择**：容器优先绑定 NUMA node 3（与该目录其他数据库用例一致）；若当前机器没有 `node3` 或该节点可用 CPU 少于 8 个，
  则退回可用 CPU 最多的节点并在启动日志中记录实际节点，因此 x86_64 单节点开发机也能本地验证，但两架构的 NUMA 归属可能不同。
- **单次采样**：每档并发只跑 1 次 60 秒正式轮次（每个场景 1 次预热），与 `mysql`/`mariadb` 用例的采样策略一致；
  256 客户端的高并发写场景在不同运行之间会有几十个百分点的波动，本用例不隐藏波动，也不做多次取中位数。
- **端口**：服务端监听 `127.0.0.1:${PG_PORT}`，端口由运行 ID 派生（20000–39999），不接受外部连接，也不与固定端口冲突。
- **依赖**：需要可用的 Docker daemon（缺失时 `require_postgresql_container` 返回 30）与宿主机 C 编译器（编译 `pgbench` 客户端）；
  容器不访问 Docker Hub，只用本地离线镜像归档。
- **不设 root 依赖**：Blue runner 以非 root 运行，容器 `--user` 与其一致；本地在 root 环境下运行时，服务端进程会在容器内降到
  uid 1000 的专用身份，`initdb`/`postgres` 不接受 root 运行的限制因此不会触发。

## 实测结果

aarch64 Blue 运行 [`46242584385`](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46242584385)
（`architecture=aarch64`、`variant=base`、`update_baseline=false`，head `a86f130`）**success**，`status.json` 为 `status=passed`、
`cleanup_status=passed`、`service_stop_status=passed`，36 项指标全部解析成功。运行在 8 CPU / 32 GiB、NUMA node 3 的
openEuler 24.03 LTS SP4 容器内，宿主机为 Kunpeng 950 7592C（384 vCPU，4 NUMA 节点，openEuler 24.03 LTS-SP3，gcc 12.3.1），
客户端为宿主机私有目录编译的 `pgbench` 18.7：

| 场景 | 客户端并发 | TPS | latency average (ms) | initial connection time (ms) |
|---|---|---|---|---|
| `read_only` | 256 | 152,033.52 | 1.684 | 136.724 |
| `read_only` | 128 | 165,471.19 | 0.774 | 105.964 |
| `read_only` | 32 | 300,146.13 | 0.107 | 6.343 |
| `read_only` | 1 | 32,517.29 | 0.031 | 2.581 |
| `read_write` | 256 | 15,044.49 | 17.016 | 174.423 |
| `read_write` | 128 | 16,832.52 | 7.604 | 101.908 |
| `read_write` | 32 | 36,103.44 | 0.886 | 6.059 |
| `read_write` | 1 | 3,815.23 | 0.262 | 2.548 |
| `write_only` | 256 | 27,450.48 | 9.326 | 164.329 |
| `write_only` | 128 | 28,197.81 | 4.539 | 95.432 |
| `write_only` | 32 | 56,426.74 | 0.567 | 6.013 |
| `write_only` | 1 | 5,527.08 | 0.181 | 2.620 |

读数说明：

- 每个场景先跑 1 次 64 客户端 60 秒预热（不计入指标），随后 256/128/32/1 四档各跑 1 次 60 秒正式测试；表内数值就是该轮 `pgbench`
  汇总行，不做多轮中位数或裁剪。
- 容器只有 8 个 CPU 配额，`read_only` 在 32 并发即饱和（30.0 万 TPS、平均延迟 0.107 ms）；128/256 并发因排队与上下文切换 TPS 反而下降，
  `initial connection time` 同时从 6.3 ms 升到 106/137 ms，说明瓶颈已从数据库转到客户端连接建立与调度。
- `read_write`（`tpcb-like`，每事务 1 次 UPDATE + 3 次 SELECT/UPDATE）与 `write_only`（`simple-update`）受 `fsync=on`、
  `synchronous_commit=on` 的 WAL 刷盘限制：单并发 3,815 / 5,527 TPS，32 并发到峰值 36,103 / 56,427 TPS，之后随并发继续升高而回落。
- 三个场景 12 次正式运行与 3 次预热的 `pgbench` 原始输出全部保留在 `pgbench-runs/`，`failed transactions` 均为 0；
  本用例不隐藏波动，也不做多次取中位数。

> **当前验证状态（2026-11-29）**：aarch64 Blue 运行 [`46242584385`](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46242584385)
> 在 head `a86f130` 上 **success**，`status=passed`、`cleanup_status=passed`、`service_stop_status=passed`，36 项指标全部解析；
> 四阶段耗时约为 `build` 3 分 30 秒、`start` 40 秒、`test` 20 分钟、`stop` 30 秒。本节数值取自该 run（其 head 与本 README 段落落库后的最终
> head 只差本文档本身，用例脚本一致），PR 的正式证据段引用最终 head 上的复核 run（同一矩阵复跑，数值存在正常波动）。
> x86_64 侧已用同一套脚本在 WSL（20 vCPU、单 NUMA 节点、Docker 29.1.3）跑通六阶段：`build`/`start`/`test`/`stop`/`finalize`
> 全部退出码 0，36 项指标解析成功，容器按「node3 优先、该节点可用 CPU 少于 8 个时退回可用 CPU 最多的节点」规则绑定。
