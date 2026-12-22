# MySQL 8.0.43 调优版（optimized，aarch64 A-FOT 反馈编译；x86_64 上游原版）

调优版（`--variant optimized`）在 **aarch64** 上用
[A-FOT](https://gitcode.com/openeuler/A-FOT) 的 AutoCFGO 流程从源码构建
Percona Server 8.0.43-34：先做一次普通构建，用真实 Sysbench OLTP 负载采样，
再用采样得到的 profile 生成 CFGO-PGO 构建和上下文敏感 CFGO 构建，最后用
LLVM-BOLT 做二进制布局优化。安装结果位于与基础版相同的
`${MYSQL_BASE_DIR}`（`${PERF_WORK_DIR}/mysql`）。

此前的调优版直接解包 BoostKit 发布的 `BoostDB-Percona-8.0.43-34.aarch64.rpm`；
该包对应的源码补丁已无法使能，因此改为按《Percona-Server-8.0.43-A-FOT-新手指南》
在本流水线内完成反馈编译，并把来源、编译器和 profile 证据记录到构建产物中。

调优版与基础版**只在构建阶段不同**：容器启动参数、挂载、数据目录、mysqld
服务器参数、Sysbench 命令、数据规模、场景顺序、线程矩阵、预热与采样、指标定义
和结果解析器都与基础版一致，同架构下的测量口径不变。基础版的完整说明（容器、
构建、数据、测试命令、指标、产物、独立运行）见 [README.md](README.md)。

## 调优输入与来源

| 项目 | 值 |
|---|---|
| 被测源码 | [percona/percona-server](https://github.com/percona/percona-server) tag `Percona-Server-8.0.43-34` |
| 源码归档 | `percona-server-Percona-Server-8.0.43-34.tar.gz`，构建时记录 sha256 |
| 编译器 | `gcc-12.3.1-2025.06-aarch64-linux`，来自华为云 Kunpeng GCC 归档，构建时记录 sha256 |
| Boost | `boost_1_77_0.tar.gz`（`archives.boost.io`，回退 SourceForge），构建时记录 sha256 |
| 反馈编译工具 | [A-FOT](https://gitcode.com/openeuler/A-FOT) `master`，构建时记录实际 commit |
| BOLT | 宿主机 `llvm-bolt`（`dnf install llvm-bolt`，openEuler 24.03 LTS SP4） |
| 适用架构 | `aarch64` 走 A-FOT 源码构建；`x86_64` 回退上游原版（见「x86_64 上的行为」） |
| 部署位置 | `${PERF_WORK_DIR}/mysql`（`make install` 的 `CMAKE_INSTALL_PREFIX`） |
| 构建工作目录 | `${PERF_WORK_DIR}/afot/`：源码、GCC、Boost、A-FOT、脚本、profile 数据和 `work/` |
| 取点形态 | Percona tag + 构建记录中的 A-FOT commit、编译器/Boost 归档 sha256、最终 mysqld sha256 |

A-FOT 的实际 commit 在每次构建时从 clone 结果读取并写入
`${PERF_WORK_DIR}/mysql-source.txt` 与 `build_variant.json`；Percona 用 tag 固定，
GCC/Boost 归档没有对外的校验值，因此记录实际 sha256 并在 start/test 阶段复核
mysqld 的 sha256。上游 tag 或 A-FOT 分支移动时，记录会随之变化，不会静默复用旧产物。

## 与基础版的差异

- 只在 `build` 阶段分流：`scripts/builders/dispatch.sh` 按 `PERF_VARIANT` 调
  `build_mysql_optimized`，不触碰 `scripts/builders/base.sh`。
- 构建在 Runner 宿主机、本任务私有目录内执行（与基础版解包官方 tar 的边界一致）；
  正式测试仍在 8U32G 容器内运行，容器参数与基础版相同。
- 仅 aarch64 生效；x86_64 的 `optimized` 按上游原版 tar 部署，并在
  `build_variant.json` 的 `optimization.kind` 写明 `none-on-this-architecture`。
- 测试命令、数据（64 张表 × 10,000,000 行）、场景、线程矩阵、预热、采样次数、
  指标定义和解析器全部与基础版相同；`sysbench` 仍是同一个固定 commit 的客户端。

## 构建（实际命令）

构建分五步，全部由 `scripts/builders/optimized.sh` 执行（其中第 4 步含一次额外的
数据集引导构建），日志在
`${RESULTS_DIR}/build/`。下面是与脚本一致的命令形态。

### 1. 平台与工具

```bash
[[ "${EXPECTED_ARCH}" == aarch64 ]] || { echo "A-FOT build is aarch64 only"; return 30; }
[[ "${SOFTWARE_VERSION}" == 8.0.43 ]] || return 30
```

宿主机需要 `cmake make gcc g++ bison perl python3 git curl tar xz patch
llvm-bolt taskset timeout nproc` 以及 MySQL 编译所需开发包
（`ncurses-devel openssl-devel libtirpc-devel rpcgen libaio-devel
libcurl-devel readline-devel zlib-devel gmp-devel mpfr-devel libmpc-devel
openldap-devel` 等）。缺失时逐个用 `dnf install -y --setopt=install_weak_deps=False <包>` 安装
（单个包在当前 openEuler 版本不可用时只告警，不阻塞其他包），普通 Runner 用户通过
`sudo -n`；安装后逐项复查命令，仍缺失返回 30。已有工具链的 Runner 不会被重复安装；
本次实测该 Runner 只缺 `llvm-bolt` 与 `perf`。

A-FOT 还会检查 GCC 本身支持 `-fcfgo-profile-generate`（构建前执行
`gcc -fcfgo-profile-generate -E -x c /dev/null`），不支持时同样返回 30。

A-FOT 在 `${compiler_path}/bin/` 下查找 `llvm-bolt` 并要求它支持 `-Om`，而 RPM 只装
`/usr/bin/llvm-bolt`；因此把系统 `llvm-bolt` 复制到
`${PERF_WORK_DIR}/afot/gcc-12.3.1-2025.06-aarch64-linux/bin/`，并在长编译前执行
`llvm-bolt --help | grep -q -- -Om`：不支持时返回 30 并提示升级，避免在多次编译之后
才失败。AutoCFGO 的 BOLT 用 `llvm-bolt --instrument` 自己采样，不依赖 perf 采样权限，
只要求 `perf` 命令存在（A-FOT 的通用依赖检查）。

### 2. 获取源码与工具链

```bash
# 主地址：GitHub archive；备用：Percona 官方源码包。两个都失败时退回浅克隆。
curl -fSL --http1.1 --connect-timeout 30 --retry 10 --retry-delay 10 \
  --retry-all-errors --speed-limit 10240 --speed-time 180 -C - \
  -o percona.tar.gz.part \
  https://github.com/percona/percona-server/archive/refs/tags/Percona-Server-8.0.43-34.tar.gz \
  https://downloads.percona.com/downloads/Percona-Server-8.0/Percona-Server-8.0.43-34/source/tarball/percona-server-8.0.43-34.tar.gz
tar -xzf percona.tar.gz -C "${PERF_WORK_DIR}/afot"
grep -qx 'MYSQL_VERSION_PATCH=43' "${PERF_WORK_DIR}/afot/percona-server/MYSQL_VERSION"
git clone --depth 1 --branch Percona-Server-8.0.43-34 \
  https://github.com/percona/percona-server.git "${PERF_WORK_DIR}/afot/percona-server"  # 归档失败时

curl -fSL --http1.1 --retry 10 --retry-all-errors --speed-limit 10240 --speed-time 180 \
  -o gcc-12.3.1-2025.06-aarch64-linux.tar.gz \
  https://mirrors.huaweicloud.com/kunpeng/archive/compiler/kunpeng_gcc/gcc-12.3.1-2025.06-aarch64-linux.tar.gz
tar -xzf gcc-12.3.1-2025.06-aarch64-linux.tar.gz -C "${PERF_WORK_DIR}/afot"

curl -fSL --http1.1 --retry 10 --retry-all-errors --speed-limit 10240 --speed-time 180 \
  -o boost_1_77_0.tar.gz \
  https://archives.boost.io/release/1.77.0/source/boost_1_77_0.tar.gz
tar -xzf boost_1_77_0.tar.gz -C "${PERF_WORK_DIR}/afot"

git clone --depth 1 --branch master https://gitcode.com/openeuler/A-FOT.git \
  "${PERF_WORK_DIR}/afot/A-FOT"
```

GitHub codeload 在该 Runner 上会长时间 0 字节或中途断流（实测一次 18 分钟下载成功、
下一次 90 秒后 `curl: (56)`），因此下载先写 `.part`、断点续传，超过 180 秒低于
10 KB/s 就主动断开重试；两个归档地址都失败才退回 `git clone --depth 1`。
`PERF_PROXY` 存在时所有下载和 git 都走任务代理。

`a-fot` 没有 `--help`，解析到未知选项会直接以 1 退出，因此这里只静态检查
`a-fot` 与 `auto_cfgo.sh` 是否存在，不调用 `--help`。

### 3. 构建脚本

`scripts/afot/build-percona.sh` 被复制到 `${PERF_WORK_DIR}/afot/`，由 A-FOT
作为 `build_script` 反复调用；`MYSQL_WITH_LTO`、安装路径、Boost 路径和编译器
库路径来自同目录的 `afot-env.sh`。实际 CMake 命令：

```bash
cd "${MYSQL_SOURCE_PATH}/gcc_build"
cmake .. \
  -DWITH_BOOST="${BOOST_PATH}" \
  -DWITH_COREDUMPER=OFF -DWITH_EMBEDDED_SERVER=OFF -DWITH_UNIT_TESTS=OFF \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_INSTALL_PREFIX="${MYSQL_INSTALL_PATH}" \
  -DCMAKE_INSTALL_RPATH="${MYSQL_COMPILER_LIB_DIR}" \
  -DWITH_LTO=1 \
  -DWITH_TOKUDB=OFF -DWITH_ROCKSDB=OFF -DWITH_AUTHENTICATION_LDAP=OFF \
  -DENABLE_DOWNLOADS=1 -DWITH_COMPONENT_KEYRING_KMIP=OFF
make -j"$(nproc)"
make install -j"$(nproc)"
```

与 A-FOT 自带 `demo/mysql_scripts/build.sh` 的两处差异：

| 原命令 | 实际命令 | 理由 |
|---|---|---|
| 沿用示例的 CMake 选项 | 增加 `-DWITH_TOKUDB=OFF -DWITH_ROCKSDB=OFF -DWITH_AUTHENTICATION_LDAP=OFF -DENABLE_DOWNLOADS=1 -DWITH_COMPONENT_KEYRING_KMIP=OFF` | 附件指南对 Percona 8.0.43 的构建要求 |
| 无 rpath | 增加 `-DCMAKE_INSTALL_RPATH="${MYSQL_COMPILER_LIB_DIR}"` | gcc 12.3.1 的 libstdc++/libgcc 不在容器内，用安装树内的固定绝对路径在宿主机和容器里都能解析 |

A-FOT 的 CFGO/BOLT 阶段通过 `CC`/`CXX`/`PATH` 注入编译器 wrapper，构建脚本因此
不写死编译器。

### 4. 采样脚本与数据

`scripts/afot/run-percona.sh` 是 A-FOT 的 `run_script`，读取与正式测试同一份
`scripts/config/mysql-8.0.cnf`（启动时复制进采样目录），模式差异只在命令行覆盖
（`innodb_flush_log_at_trx_commit=1`、native AIO、binlog），并用 `taskset`
固定到正式测试容器绑定的同一组 8 个 CPU：

```bash
taskset -c "${MEASURE_CPUS}" "${MYSQL_INSTALL_PATH}/bin/mysqld" \
  "--defaults-file=${MYSQL_CONFIG_FILE}" --daemonize \
  --basedir=... --datadir=... --tmpdir=... --socket=... --pid-file=... \
  --port=... --bind-address=127.0.0.1 --max-connections=2048 \
  --max-prepared-stmt-count=1048576 --log-error=... \
  --innodb-flush-log-at-trx-commit=1 --innodb-use-native-aio=ON \
  --log-bin="${DATADIR}/mysql-bin"
```

采样数据是独立的 20 张表 × 1,000,000 行（不是正式测试的 64 × 10,000,000）。
采样前先执行一次 `run-percona.sh --prepare`：用第 01 步产出的 mysqld 初始化数据
目录、建 `sbtest`、`sysbench oltp_read_write prepare`，校验表数后停机，快照到
`${PERF_WORK_DIR}/afot/sysbench-baseline`。每个采样窗口开始时恢复快照，避免上一轮
写入影响下一轮。采样的 Sysbench 命令：

```bash
taskset -c "${SYSBENCH_CPUS}" sysbench --db-driver=mysql \
  --mysql-host=127.0.0.1 --mysql-port=... --mysql-user=root --mysql-password=... \
  --mysql-db=sbtest --table_size=1000000 --tables=20 --threads=<64|256|512> \
  --time=<300|180> --report-interval=10 <oltp_read_only|oltp_read_write|oltp_write_only>.lua run
```

四轮共约 14 分钟：`read_only` 300s@64、`read_only` 180s@64、`read_write`
180s@256、`write_only` 180s@512。采样的 Sysbench 与正式测试一样固定到 NUMA
node 3 上不与 mysqld 重叠的 8 个 CPU（`SYSBENCH_CPUS`），客户端不抢占服务端核。

### 5. A-FOT 配置与执行

`${PERF_WORK_DIR}/afot/percona-cfgo.ini` 的实际内容：

```ini
opt_mode=AutoCFGO
work_path=${PERF_WORK_DIR}/afot/work
run_script=${PERF_WORK_DIR}/afot/run-percona.sh
compiler=gcc
compiler_path=${PERF_WORK_DIR}/afot/gcc-12.3.1-2025.06-aarch64-linux
application_name=mysqld
bin_file=${PERF_WORK_DIR}/mysql/bin/mysqld
stable_root=${PERF_WORK_DIR}/
start_substage=01-build-raw
build_script=${PERF_WORK_DIR}/afot/build-percona.sh
max_waiting_time=2400
perf_time=0
check_success=1
build_mode=Wrapper
```

A-FOT 的 `start_substage` 只有在存在上一次 A-FOT 运行目录（`--last_time`）时才允许
从中间子阶段续跑，所以这里让 A-FOT 完整执行 `01`~`09`。数据集必须早于 `02-run-raw`
存在，因此构建脚本先用同一份 `build-percona.sh` 编译一个 **不启用 LTO** 的引导服务器
（`afot/bootstrap-mysql`），只用来执行 `run-percona.sh --prepare` 建好 20×1,000,000 行
数据，随后删除该服务器：

```bash
AFOT_ENV_FILE="${PERF_WORK_DIR}/afot/bootstrap-env.sh"   CC="${COMPILER}/bin/gcc" CXX="${COMPILER}/bin/g++"   PATH="${COMPILER}/bin:${PATH}" bash "${PERF_WORK_DIR}/afot/build-percona.sh"
AFOT_ENV_FILE="${PERF_WORK_DIR}/afot/bootstrap-env.sh"   bash "${PERF_WORK_DIR}/afot/run-percona.sh" --prepare
rm -rf "${PERF_WORK_DIR}/afot/bootstrap-mysql"
```

然后执行完整反馈编译流程：

```bash
cd "${PERF_WORK_DIR}/afot/A-FOT"
./a-fot --config_file "${PERF_WORK_DIR}/afot/percona-cfgo.ini"
```

`a-fot` 没有 `--help`/`--version`，未知选项会直接以 1 退出；构建脚本改为静态检查
`a-fot` 与 `auto_cfgo.sh` 是否齐全。`perf_time=0` 表示采样持续到目标进程退出；
`run_script` 在 Sysbench 结束后正常关闭 mysqld，因此 profile 只覆盖基准负载。
`max_waiting_time=2400` 是 A-FOT 等待 `mysqld` 出现和退出的上限，必须大于一轮采样
（约 16 分钟）。整条流程共编译 6 次 Percona（引导 + 01、03、05、07、09），这是本用例
`timeout_minutes: 1200` 的原因。

## 生效检查

构建阶段返回 0 只说明 A-FOT 跑完，不等于后续实测的仍是反馈编译产物；以下证据
同时成立才算调优版生效：

- `build_variant.json` 的 `artifact.kind=source-build`、`artifact.install=a-fot-autocfgo`、
  `source.tag=Percona-Server-8.0.43-34`、`source.a_fot.commit` 非空、
  `optimization.tuned_paths_effective=true`。
- `mysql-source.txt` 记录 `variant=optimized`、`source=a-fot-autocfgo`、
  `percona_tag`、`afot_commit`、`compiler`/`compiler_sha256`、`boost_sha256`、
  `profile_workload`、`profile_cpus`、`mysqld_sha256`、`mysqld_banner`。
- `RESULTS_DIR/build/` 保留 `raw-build.log`、`profile-dataset.log`、`afot.log`、
  `opt.log` 和 `afot-evidence.txt`；证据文件列出命中的子阶段、profile 文件数和
  BOLT 产物数，缺少 `opt.log`、profile 或 BOLT 记录都会返回 40。
- 最终 `${MYSQL_BIN}` 的 `--version` 为 `8.0.43`，且 `ldd` 无未解析库；
  start 与 test 阶段都调用 `mysql_verify_installed_artifact` 重新计算
  `${MYSQLD_BIN}` 的 sha256，必须等于记录值（不一致返回 30）。
- 测试阶段把 `# measured artifact: <name> (A-FOT AutoCFGO, percona tag ...,
  a-fot <commit>) mysqld_sha256=... release=8.0.43-34` 追加到 `sysbench_raw.log`
  和 `mysql-benchmark-config.log`，并把 `artifact.name`、`artifact.sha256`、
  `artifact.release`、`artifact.source_url` 写入 `results.json` 顶层。

## 离线依赖预取

Blue 流水线会在构建阶段之前执行 `scripts/prefetch.sh`，把下列依赖提前写入
`${MYSQL_OFFLINE_DIR}`（默认 `/home/runner/software/mysql`）。构建阶段优先读取该目录，
只有缺失时才回退到网络下载：

| 依赖 | 预取形态 |
|---|---|
| Percona 源码归档 | `percona-server-Percona-Server-8.0.43-34.tar.gz` |
| GCC 12.3.1 | `gcc-12.3.1-2025.06-aarch64-linux.tar.gz` |
| Boost 1.77 | `boost_1_77_0.tar.gz` |
| A-FOT | `A-FOT/` 检出目录与 `A-FOT.bundle` |
| Sysbench 1.0.20 | `sysbench-1.0.20.bundle` |
| LuaJIT v2.1 | `luajit-v2.1.bundle` |
| 容器运行时 RPM | `rpm/libaio-*.rpm`、`rpm/numactl-libs-*.rpm`（从 openEuler 24.03 LTS SP4 容器镜像仓库下载） |

预取脚本是幂等的：已有且校验通过的归档/bundle 不重复下载，损坏或过期的会被替换。
它只在 aarch64 上执行，其他架构直接成功返回。可单独运行：

```bash
bash software/Database/mysql/scripts/prefetch.sh
```

在 GitHub Actions 中可用 `prefetch_only=true` 只跑预取（跳过 build/start/test、
结果上传与报告）：

```bash
gh workflow run performance-test-blue.yml \
  -f software=mysql -f version=8.0.43 -f architecture=aarch64 \
  -f variant=optimized -f prefetch_only=true --ref mysql_op
```

预取完成后，用相同参数但不带 `prefetch_only` 再触发一次即可运行优化版测量。

## 运行

Framework 的构建阶段保存 `build_variant.json` 并标识 `optimized`；start、test、
stop 与基础版共用同一组阶段脚本。stop 阶段还会清理宿主机上残留的采样 mysqld
（只按本任务的 pid 文件、且命令行匹配本任务 `${MYSQLD_BIN}` 时才终止）。

脱离 Workflow 的独立入口：

```bash
bash software/Database/mysql/mysql_test.sh \
  --version 8.0.43 \
  --variant optimized \
  --results-dir /home/runner/mysql-results/8.0.43-optimized
```

`MYSQL_AFOT_BUILD_JOBS` 可覆盖 `make -j` 的并发度（默认取 `nproc`，上限 64，
避免 LTO 编译在多核 Runner 上耗尽内存），`PERF_PROXY` 可指定下载与 git 使用的
代理。

## 已知限制

- 仅 aarch64 有 A-FOT 构建；x86_64 的 `optimized` 是上游原版回退，结果中的
  `optimization.kind` 为 `none-on-this-architecture`，不能当成调优结果比较。
- 构建需要 Runner 能访问 GitHub、gitcode、华为云镜像和 Boost 下载站；任一不可达
  都会在构建阶段明确失败，不会回退基础版。首次运行前应先执行预取
  （`prefetch_only=true`），预取完成后构建阶段不再需要这些网络访问。
- A-FOT 的 BOLT 子阶段依赖 openEuler 提供的 `llvm-bolt` 及该 Runner 的 profile
  采集权限；缺失或权限不足时在 07~09 子阶段失败并保留日志，不写成功的
  `build_variant.json`。
- 单次构建耗时以小时计（6 次 Percona 编译 + 4 轮采样），`timeout_minutes`
  已调到 1200；仍超时会失败而不是降级。
- 构建结束后会回收 `percona-server/gcc_build`、采样数据等临时目录（保留安装树、
  编译器运行时、来源记录和 `RESULTS_DIR/build/` 日志），为正式测试的 64 ×
  10,000,000 行数据腾出磁盘；回收失败只提示不失败。
- 采样数据是 20 × 1,000,000 行，小于正式测试的 64 × 10,000,000 行，只为收集
  代表性 profile；正式指标只来自与基础版相同的正式矩阵。
- 调优版只与调优版比较（x86_64 optimized 对 aarch64 optimized）；不生成同架构
  base→optimized 前后对照，也不更新基础版 `baseline.json`。
