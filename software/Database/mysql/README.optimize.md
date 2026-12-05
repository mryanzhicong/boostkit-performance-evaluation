# MySQL 8.0.43 调优版（optimized，aarch64 BoostDB；x86_64 上游原版）

调优版（`--variant optimized`）部署 BoostKit 发布的 BoostDB-Percona 8.0.43-34
二进制包（发布版本 `26.2`，仅 aarch64），把 RPM 的 payload 解包到与基础版相同的
`${MYSQL_BASE_DIR}`。它与基础版只在构建阶段不同：容器启动参数、挂载、数据目录、
mysqld 服务器参数、Sysbench 命令、数据规模、场景顺序、线程矩阵、预热与采样、
指标定义和结果解析器都与基础版一致，同架构下的测量口径不变。
基础版的完整说明（容器、构建、数据、测试命令、指标、产物、独立运行）见
[README.md](README.md)。

## 调优输入与来源

| 项目 | 值 |
|---|---|
| 发布 | [BoostKit BoostDB-Percona 8.0.43-34](https://gitcode.com/boostkit/boostdb/releases/download/26.2/BoostDB-Percona-8.0.43-34.aarch64.rpm) |
| 发布 tag | `26.2` |
| 包名 | `BoostDB-Percona-8.0.43-34.aarch64.rpm` |
| SHA-256 | `3ce5a3ca119b6237cdb9ee0628dab7ba41aa49feba847de14f84562415306faa` |
| RPM 元数据 | `BoostDB-Percona 8.0.43 34 aarch64` |
| 适用架构 | `aarch64` 使用 BoostDB 包；`x86_64` 走上游原版回退（见「x86_64 上的行为」） |
| 安装体积 | 约 1.83 GiB（29435 个文件，payload 全部位于 `/usr/local/mysql` 下） |
| 部署位置 | `${PERF_WORK_DIR}/mysql`（payload 前缀 `usr/local/mysql`） |
| 取点形态 | 发布 tag `26.2` 下的固定包；厂商不发布 MySQL 源码，版本与补丁级以包名、tag 和包 SHA-256 固定 |
| 离线目录 | `/home/runner/software/mysql/<包名>` 优先，其次 `${PERF_WORK_DIR}/<包名>` |

包身份在 `scripts/common.sh` 中定义。`MYSQL_OPTIMIZED_RELEASE`、
`MYSQL_OPTIMIZED_SHA256`、`MYSQL_OPTIMIZED_URL` 可由同名环境变量覆盖
（见 `mysql_test.sh --help`）；版本号、release 号、架构和包名是脚本内的固定常量：

```bash
MYSQL_OPTIMIZED_RELEASE=26.2
MYSQL_OPTIMIZED_VERSION=8.0.43
MYSQL_OPTIMIZED_RELEASE_NUMBER=34
MYSQL_OPTIMIZED_ARCH=aarch64
MYSQL_OPTIMIZED_ARTIFACT="BoostDB-Percona-8.0.43-34.aarch64.rpm"
MYSQL_OPTIMIZED_SHA256="3ce5a3ca119b6237cdb9ee0628dab7ba41aa49feba847de14f84562415306faa"
MYSQL_OPTIMIZED_URL="https://gitcode.com/boostkit/boostdb/releases/download/26.2/BoostDB-Percona-8.0.43-34.aarch64.rpm"
```

包名由版本号 `8.0.43`、release 号 `34` 和架构 `aarch64` 拼出，不能单独覆盖。
只改发布版本而不改 SHA-256 会在构建阶段校验失败。

来源核实分三层：包文件用 `sha256sum` 和 `rpm -qp` 的
`NAME VERSION RELEASE ARCH` 双重校验；解包后的 `mysqld` 记录 banner 与
SHA-256；start 与 test 阶段再按记录复核，产物被替换会直接失败。

## 构建（实际命令）

构建在宿主机执行：厂商只发布 RPM 二进制，不提供源码，容器只用于运行。
下面的命令形态与 `scripts/builders/optimized.sh` 一致。

先检查平台和版本门槛，不满足时返回 30，明确失败且不回退基础版：

```bash
[[ "${EXPECTED_ARCH}" == "aarch64" ]] || {
  echo "no optimized MySQL package for ${EXPECTED_ARCH}" >&2; return 30; }
[[ "${SOFTWARE_VERSION}" == "8.0.43" ]] || return 30
```

解包 RPM 需要宿主机工具 `rpm`、`rpm2cpio`、`cpio`、`xz`、`sha256sum`；
缺失时脚本用 `dnf` 安装，普通 Runner 用户通过 `sudo -n dnf install -y <包>`，
安装后逐项复查，仍缺失则返回 30。

取包顺序是本地离线包、任务目录缓存、发布地址；下载先写 `.part`，成功后改名：

```bash
if [[ -s "/home/runner/software/mysql/${MYSQL_OPTIMIZED_ARTIFACT}" ]]; then
  artifact_path="/home/runner/software/mysql/${MYSQL_OPTIMIZED_ARTIFACT}"
elif [[ -s "${PERF_WORK_DIR}/${MYSQL_OPTIMIZED_ARTIFACT}" ]]; then
  artifact_path="${PERF_WORK_DIR}/${MYSQL_OPTIMIZED_ARTIFACT}"
else
  artifact_path="${PERF_WORK_DIR}/${MYSQL_OPTIMIZED_ARTIFACT}"
  curl -fSL --retry 3 --connect-timeout 30 \
    -o "${artifact_path}.part" "${MYSQL_OPTIMIZED_URL}"
  mv -f "${artifact_path}.part" "${artifact_path}"
fi
```

校验包身份；SHA-256 不匹配时删除任务目录里的缓存副本，返回 30：

```bash
sha256sum "${artifact_path}"   # 必须等于 3ce5a3ca...15306faa
rpm -qp --qf '%{NAME} %{VERSION} %{RELEASE} %{ARCH}' "${artifact_path}"
# 必须输出 "BoostDB-Percona 8.0.43 34 aarch64"
```

解包到私有暂存目录，再把 payload 整体移动到基础版使用的同一路径；
暂存目录不残留，也不需要把 RPM 安装进系统：

```bash
stage_dir="${PERF_WORK_DIR}/mysql-optimized-stage"
rm -rf "${stage_dir}" && mkdir -p "${stage_dir}"
( cd "${stage_dir}" && rpm2cpio "${artifact_path}" | cpio -idm --quiet )

rm -rf "${MYSQL_BASE_DIR}"
mv "${stage_dir}/usr/local/mysql" "${MYSQL_BASE_DIR}"
rm -rf "${stage_dir}"
```

最后核对解包结果并写来源记录：

```bash
ldd "${MYSQLD_BIN}" | grep '=> not found'      # libaio 缺失时返回 40
"${MYSQLD_BIN}" --version                       # 解析 Ver x.y.z，必须为 8.0.43
sha256sum "${MYSQLD_BIN}"
```

构建阶段写两份记录：`${PERF_WORK_DIR}/mysql-source.txt` 记录
`variant`、`artifact`、`artifact_sha256`、`artifact_version`、
`artifact_release`、`release`、`architecture`、`source_url`、`install`、
`payload_prefix`、`mysqld_sha256`、`mysqld_banner`、`run_id`、`recorded_at`；
`${RESULTS_DIR}/build_variant.json` 记录 `artifact.name`、
`artifact.sha256`、`artifact.release`、`artifact.release_number`、
`artifact.source_url`、`artifact.installed_from` 与 `mysqld.sha256`、
`mysqld.banner`。`dispatch.sh` 只确认该文件存在，不存在时返回 40。

构建的失败返回码：

| 返回码 | 触发条件 |
|---|---|
| 10 | 变体名不是 `base`/`optimized` |
| 20 | 构建目录不干净（`${MYSQL_BASE_DIR}/bin/mysqld` 已存在），不覆盖 |
| 30 | 架构或版本不匹配、下载失败、SHA-256 不符、RPM 元数据不符、工具安装失败 |
| 40 | payload 缺 `usr/local/mysql`、二进制缺失、`mysqld --version` 或版本不符 |

任何一步失败都不会写成功的 `build_variant.json`，也不会回退到基础版。

## 生效检查

构建阶段返回 0 只说明包校验、解包和版本检查通过，不等于后续实测的仍是包内二进制；
以下证据同时成立才算调优版生效：

- 构建记录：`mysql-source.txt` 的 `variant=optimized`，`artifact`、
  `artifact_sha256`、`architecture`、`release` 与 `common.sh` 中的固定值一致；
  `build_variant.json` 的 `mysqld.sha256` 与解包时记录一致。
- 部署校验：start 与 test 阶段都执行 `mysql_verify_installed_artifact`，
  重新计算 `${MYSQLD_BIN}` 的 SHA-256，必须等于来源记录里的 `mysqld_sha256`
  （不一致返回 30），并复核 `--version` 的 `Ver` 为 `8.0.43`（不一致返回 40）。
  启动时会打印 `measured server: BoostDB-Percona-8.0.43-34.aarch64.rpm (<banner>)`。
- 容器内可运行：首次启动时若 `${MYSQLD_BIN} --version` 失败，脚本在容器内
  `ldd` 找出 `=> not found` 的 soname，以 capability 形式（如
  `libldap.so.2()(64bit)`）交给容器内 `dnf` 安装，再执行 `ldconfig` 并重试；
  `ldd` 报告不到缺失 soname 但二进制仍不能运行时返回 40。
- 测试记录：test 阶段把 `# measured artifact: <包名> sha256=<值> release=26.2`
  追加到 `sysbench_raw.log` 与 `mysql-benchmark-config.log`，并把
  `artifact.name`、`artifact.sha256`、`artifact.release`、`artifact.source_url`
  写入 `results.json` 顶层的 `artifact` 字段。

## 运行

Framework 的构建阶段保存 `build_variant.json` 并标识 `optimized`；start、test、
stop 与基础版共用同一组阶段脚本，没有任何调优版专属步骤。

脱离 Workflow 的独立入口：

```bash
bash software/Database/mysql/mysql_test.sh \
  --version 8.0.43 \
  --variant optimized \
  --results-dir /home/runner/mysql-results/8.0.43-optimized
```

不指定 `--results-dir` 时，默认结果目录是
`software/Database/mysql/results/8.0.43/optimized/<run-id>/`，与基础版的
`results/8.0.43/<run-id>/` 分开。选择 `optimized` 不会更新基础版的
`baseline.json`，两个变体的结果不能写入同一结果集。

Sysbench 在 test 阶段按本次部署的服务器重新编译：调优版的客户端库是
`libperconaserverclient.so.21`（基础版是 `libmysqlclient.so.21`），
`prepare_sysbench.sh` 从 `mysql_config` 推导 `${MYSQL_BASE_DIR}/lib`，写入
链接搜索路径和 `rpath`；`run_sysbench` 另外导出同一目录的 `LD_LIBRARY_PATH`
作为兜底。Sysbench 版本、编译选项和运行参数与基础版相同。

## 结果与比较口径

- 指标定义与主 README 相同：每次正式运行取 TPS、QPS、P95 latency 三个字段，
  共 12 次运行、36 个指标；预热结果不计入报告，解析器仍要求 12 次运行全部完成。
- aarch64 侧是 BoostDB 调优包；x86_64 侧是同一版本的上游原版 tarball
  （`optimization.tuned_paths_effective=false`）。两侧都标为 `optimized` 时仍可做
  跨架构数值对照，但 x86_64 一侧不代表厂商调优收益；调优前后对照仍不生成。
- 不生成同架构 base→optimized 的前后对照报告：两个变体的结果分别归档，
  报告只呈现本变体的数字。基础版与调优版的数据规模、场景顺序、线程矩阵、
  预热时长和 Sysbench 参数一致，需要并排时可人工按同一指标口径对照。
- `results.json` 的 `parameters` 不记录包身份，包身份在顶层 `artifact` 字段，
  报告据此指出被测包，而不是只看运行 ID。

## x86_64（及其他非 aarch64）上的行为

`build_mysql_optimized` 在 `initialize_runtime` 之后判断 `EXPECTED_ARCH`：不是
`aarch64` 时打印一条 `NOTICE`，不下载、不解包 BoostDB RPM，直接调用基础版构建函数
`build_mysql_base`，部署官方 MySQL 8.0.43 Linux Generic tarball，然后写入：

```json
{
  "variant": "optimized",
  "artifact": {"kind": "tarball", "install": "upstream-official-tarball"},
  "source": {"mode": "upstream-stock"},
  "optimization": {
    "kind": "none-on-this-architecture",
    "tuned_paths_effective": false,
    "reason": "the BoostDB optimized MySQL package is published for aarch64 only; x86_64 deploys the official upstream tarball"
  }
}
```

`scripts/common.sh` 的 `mysql_load_expected_artifact` 与
`mysql_verify_installed_artifact` 在非 aarch64 上按官方 tarball 校验，不再要求
`mysql-source.txt` 或 BoostDB 包身份；`scripts/stages/test.sh` 记录
`measured artifact: ... (upstream stock tarball)`。容器、mysqld 参数、Sysbench
数据、场景、线程矩阵、预热/采样与解析器与基础版完全一致。

## 与基础版的差异与不变项

差异只在构建、产物身份和运行库准备：

| 项目 | 基础版 | 调优版 |
|---|---|---|
| 被测二进制 | Oracle MySQL 8.0.43 Linux Generic 二进制包 | BoostKit BoostDB-Percona 8.0.43-34 RPM payload |
| 构建脚本 | `scripts/builders/base.sh` | `scripts/builders/optimized.sh` |
| 校验方式 | 官方包 MD5 | 包 SHA-256 + `rpm -qp` 的 NAME/VERSION/RELEASE/ARCH |
| 部署方式 | `tar -xJf` 解压 | `rpm2cpio \| cpio` 解包到同一 `${MYSQL_BASE_DIR}` |
| 客户端库 | `libmysqlclient.so.21` | `libperconaserverclient.so.21`（Sysbench 重新链接） |
| 容器首次运行 | `dnf` 安装 `libaio`、`numactl-libs` | `ldd` 缺失 soname → `dnf` capability 安装 + `ldconfig` |
| 来源记录 | 无 `mysql-source.txt` | `mysql-source.txt`、`build_variant.json` 的 `artifact`、`results.json` 的 `artifact` |
| 运行阶段校验 | `mysqld --version` | `mysqld --version` + 部署二进制的 SHA-256 |

不变项：8 CPU / 32 GiB 的 openEuler 24.03 LTS SP4 容器、NUMA node 3 的 CPU
集合、宿主网络与按运行 ID 派生的端口、Runner UID/GID、挂载和目录结构；
mysqld 的 `--no-defaults` 启动参数（`max-connections=2048`、
`max-prepared-stmt-count=1048576` 以及两种启动模式的 InnoDB 选项）；
Sysbench 1.0.20（`ebf1c90`）、LuaJIT v2.1（`c6ffc141...`）和 300 秒线程初始化
超时；64 张表 × 10,000,000 行、三个场景、256/128/32/1 线程矩阵、300 秒预热、
120 秒正式运行；解析器与指标；stop 阶段清理私有数据目录。

## 已知限制

- 厂商调优包只支持 aarch64：BoostKit 26.2 只发布 aarch64 RPM。x86_64 不再以
  “no optimized MySQL package for x86_64” 失败，而是由优化构建器部署同一版本的
  官方上游 tarball，并在 `build_variant.json` 标记 `tuned_paths_effective=false`；
  x86_64 的 `optimized` 数字不能解读为 BoostDB 调优收益。
- 取点无法固定源码 commit：厂商不发布 MySQL 源码，只能固定发布 tag、包名和
  SHA-256；换用其它发布版本或重新发布的包时，必须同时设置
  `MYSQL_OPTIMIZED_RELEASE` 与 `MYSQL_OPTIMIZED_SHA256`。
- 未采用任何 OS/BIOS 调优：不写 `sysctl`、`/proc/sys`、`/sys`，不改 CPU
  governor、THP、hugepage、tuned 或 MSR/BIOS；容器不使用 `--privileged`、
  `--cap-add`，也不做 `taskset`、`numactl` 绑核。包内自带的 container aware
  与线程池特性属于二进制本身的行为，随被测程序生效。
- 构建需要访问 `gitcode.com`（或提前把 RPM 放到 `/home/runner/software/mysql/`），
  否则构建阶段报下载失败；可用 `MYSQL_OPTIMIZED_URL` 指向内网镜像。
- 包内 `mysqld` 的 `GLIBCXX` 需求为 3.4.30，openEuler 24.03 容器自带 gcc 12.3.1
  满足要求；换用更旧的镜像时需要在容器内提供更新的 `libstdc++`。
- 同一任务目录只能部署一个变体：`${MYSQL_BASE_DIR}/bin/mysqld` 已存在时构建
  返回 20，不会覆盖；切换变体需要新的任务目录。
- x86_64 侧是上游原版，不能与 aarch64 BoostDB 的数值直接归因于调优；两个变体的
  结果仍不能混在同一结果集或同一基线里。
- 容器首次运行可能需要通过 `dnf` 安装缺失运行库；离线环境需提前把这些库
  预置到镜像或仓库中。

## 参考

- 基础版文档：[README.md](README.md)
- BoostDB 发布包：[BoostDB-Percona-8.0.43-34.aarch64.rpm（tag 26.2）](https://gitcode.com/boostkit/boostdb/releases/download/26.2/BoostDB-Percona-8.0.43-34.aarch64.rpm)
- 上游 Sysbench：[akopytov/sysbench](https://github.com/akopytov/sysbench) 1.0.20，提交 `ebf1c90`
- LuaJIT：[LuaJIT/LuaJIT](https://github.com/LuaJIT/LuaJIT) v2.1，固定提交 `c6ffc141a8762b41703f9287d63d93622a13dd8f`
