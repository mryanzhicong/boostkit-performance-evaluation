# OceanBase 4.2.5.6 调优版（optimized，aarch64 鲲鹏补丁 observer）

本文件只描述 `optimized` 变体：从上游 `v4.2.5_CE_BP6` 源码应用仓库内四个
BoostKit 补丁后编译 `observer`，再用与基础版完全相同的 `obd demo` 参数部署同一套
私有单机集群，并在创建 `test` 租户前把部署内的 `observer` 替换为补丁构建。基础版
（`base`）的安装、部署、数据与指标见主 [README.md](README.md)；两个变体共用同一套
测试命令、数据、场景、预热/采样、指标与解析器，`start`、`test`、`stop` 三个阶段
不做变体分支，差异只在构建。

OceanBase 属于部署服务型软件，本用例不使用 Docker：observer 直接部署在 Runner 上，
源码、工具链和构建目录都放在本次任务的 `PERF_WORK_DIR` 内，因此下面的构建命令是
Runner 上的实际命令，不是 `docker exec` 形态。

变体入口由 `scripts/builders/dispatch.sh` 的 `build_oceanbase` 按 `PERF_VARIANT`
派发：`base` 调用 `scripts/builders/base.sh` 的 `build_oceanbase_base`，`optimized`
调用 `scripts/builders/optimized.sh` 的 `build_oceanbase_optimized`；非法变体返回 10。
`dispatch.sh` 在构建函数没有写 `build_variant.json` 时补写一个只含变体的最小文件。

## 调优输入与来源

| 项目 | 值 |
|---|---|
| 上游仓库 | <https://github.com/oceanbase/oceanbase.git> |
| 源码 tag | `v4.2.5_CE_BP6`（该 tag 的 `rpm/oceanbase.spec` 为 `Version: 4.2.5.6`） |
| 源码提交 | `69711158c2c965d735f9513257aaccab8b921834` |
| 补丁目录 | `software/Database/oceanbase/patches/` |
| 补丁清单 | `patches/SHA256SUMS`，构建脚本用 `sha256sum -c` 校验 |
| 源码落点 | `${PERF_WORK_DIR}/src/oceanbase-4.2.5.6`（本次任务私有副本） |
| 构建产物 | `${PERF_WORK_DIR}/optimized/observer` |
| 适用架构 | 补丁面向鲲鹏 aarch64；构建阶段要求 runner 架构等于 `EXPECTED_ARCH` |

源码以 `git clone --quiet --depth 1 --branch v4.2.5_CE_BP6` 获取，失败重试 3 次、
间隔 10 秒；克隆后核对 `git rev-parse HEAD` 等于上表提交，不一致立即返回 30。
本变体不替换任何依赖版本：OceanBase `4.2.5.6`、OBProxy `4.3.6.1`、Sysbench
`1.0.20`、OBD `4.6.0` 与基础版相同；也没有离线目录，源码和工具链在构建时从官方源
拉取。

四个补丁按 `patches/SHA256SUMS` 的顺序应用；任一文件缺失、校验不符或不能干净应用
时立即失败，不会回退基础版：

| 顺序 | 补丁文件 | SHA-256 | 特性 |
|---|---|---|---|
| 1 | `0001-update-arm64-tx-data-processing.patch` | `6c78eb95c3e93af42dd755d0152ce1f4782df74c5d940777f700fb7e698c0870` | UPDATE 快速路径与 ARM64 tx-data 处理 |
| 2 | `0002-arm-atomic-reference-micro-block-cache.patch` | `6e6ad18e6af5f19e63ab62472439e756599ded1c54ce4574f1b94f9cfdae8750` | ARM 原子引用与微块缓存复用 |
| 3 | `0003-add-log-apply-thread-factor.patch` | `d031b6a93a15f79e4b9fde18b493e0343114e257958a157b44ae457158225eb5` | ApplySrv 租户参数 `log_apply_thread_factor` |
| 4 | `0004-memtable-keybtree-rightmost-leaf-contention.patch` | `adea82994174ffa54f80e4a4791c8449df3fce000d558d4042c34134843af6eb` | keybtree 最右叶子节点写锁竞争 |

来源核实方式：补丁随仓库提供，`patches/SHA256SUMS` 是唯一清单；构建脚本按清单顺序
逐个 `git apply`，并把应用后的 `git diff --stat` 与源码提交写入结果目录，可回溯到
具体提交与补丁。

## 构建（Runner 上实际命令）

`build_oceanbase_optimized` 的顺序是：`initialize_runtime`（派生本次任务私有路径与
端口）、架构校验、补丁校验、构建空间检查、构建依赖安装、源码获取与提交校验、补丁
应用、构建辅助脚本适配、`observer` 编译、产物暂存与版本校验、回收 `build_rpm`；
之后复用基础版的 `check_deployment_disk_space`、`install_oceanbase_dependencies`、
`prepare_sysbench`、`prepare_oceanbase_packages`、`deploy_oceanbase_demo` 部署集群，
再替换 observer、建租户、设置租户参数并写构建记录。

构建依赖逐项检查 `git`、`wget`、`tar`、`gzip`、`cpio`、`rpm2cpio`、`which`、
`patch`、`sha256sum`、`python3`、`make`、`gcc`、`g++`、`ar`、`ld`，并追加
`glibc-devel`、`glibc-headers`、`libstdc++-devel`、`binutils`、`libatomic`、
`libaio`、`numactl`；缺失时用 `dnf` 安装（root 直接执行，否则 `sudo -n dnf`），
配置了 `PERF_PROXY` 时加 `--setopt=proxy=...`，安装失败返回 30。

构建前检查工作目录可用空间：基础版固定的 `256G` 数据文件、`128G` 日志盘和 `32G`
余量（合计 416 GiB）之外，再为私有源码树、工具链和 `build_rpm` 额外要求 96 GiB，
即 `(256 + 128 + 32) GiB + 96 GiB = 512 GiB`；不足时在编译前失败并打印实际可用
字节，返回 40。

源码获取、补丁应用与编译的实际命令为：

```bash
git clone --quiet --depth 1 --branch v4.2.5_CE_BP6 \
  https://github.com/oceanbase/oceanbase.git \
  "${PERF_WORK_DIR}/src/oceanbase-4.2.5.6"
git -C "${PERF_WORK_DIR}/src/oceanbase-4.2.5.6" rev-parse HEAD   # 69711158...
( cd "${CASE_DIR}/patches" && sha256sum -c SHA256SUMS )
cd "${PERF_WORK_DIR}/src/oceanbase-4.2.5.6"
for patch in <按 SHA256SUMS 顺序的四个补丁>; do
  git apply --check "${CASE_DIR}/patches/${patch}"
  git apply --whitespace=nowarn "${CASE_DIR}/patches/${patch}"
done
bash build.sh rpm --init --make
```

`--init` 调用 `deps/init/dep_create.sh`，从 OceanBase 官方源下载 cmake、clang/ld.lld
等工具链和第三方依赖到 `deps/3rd`；`rpm` 模式的编译选项为 RelWithDebInfo、ThinLTO
和 auto FDO，与官方发布包一致。完整日志写入 `${PERF_WORK_DIR}/observer-build.log`：
成功时取末尾 400 行存为 `compile-summary.log`，失败时取末尾 20000 行存为
`compile-failure.log` 并返回 30。

`cmake/script/bitcode_to_elfobj` 使用 Python 2 shebang 和文本模式 `subprocess`。
构建前只在该私有源码副本中把 shebang 改为 `#!/usr/bin/env python3`、为 `Popen`
增加 `universal_newlines=True`，并把 EOF 判断改为空字符串；该修改只作用于构建辅助
脚本，不改动被测源码和编译选项。

产物为 `build_rpm/src/observer/observer`，脚本复制到
`${PERF_WORK_DIR}/optimized/observer`（0755）后执行 `observer -V`，确认版本包含
`4.2.5.6`，并把 `-V` 输出与二进制 SHA-256 写入结果目录的
`optimized-observer-version.txt`、`optimized-observer.sha256`（工作目录同时保留
`optimized/observer.sha256`）；版本不符返回 30。产物复制完成后删除 `build_rpm`
以释放部署所需空间，保留源码树和 `deps/3rd`。

构建阶段复用基础版的 `obd demo` 参数（同一版本、同一内存与磁盘额度、同一端口派生）
部署同一套私有集群，然后在创建 `test` 租户前替换 observer：

```bash
obd cluster stop demo
cp -f "${PERF_WORK_DIR}/optimized/observer" \
  "${OB_DEPLOY_HOME}/oceanbase-ce/bin/observer"
chmod 0755 "${OB_DEPLOY_HOME}/oceanbase-ce/bin/observer"
obd cluster start demo
```

构建记录：`build_variant.json` 的 `parameters` 只包含 `variant`，保证两个架构的工作
负载参数可以配对；`provenance` 记录源码仓库/tag/提交、四个补丁及 SHA-256、编译命令、
`observer` 的 SHA-256 与 `-V` 输出，以及测试租户的 `log_apply_thread_factor`。补丁
应用后的 `git diff --stat`、源码提交和编译摘要分别保存在
`optimized-source-diffstat.txt`、`optimized-source-commit.txt` 和
`compile-summary.log`；编译失败时保存 `compile-failure.log`。

失败返回码：`PERF_VARIANT` 非法为 10（`dispatch.sh` 的 `validate_variant`）；架构
不符或端口/路径派发非法为 20；补丁校验、源码获取、依赖安装、编译、产物校验或构建
记录失败为 30；构建空间/部署空间、集群启停、租户创建或租户参数设置失败为 40。任一
步失败都不会写成功的 `build_variant.json`，也不回退基础版。

## 生效检查

编译成功不等于生效。构建阶段在运行中的 observer 上做以下检查，任一项失败返回 40；前
三项失败时不进入建租户，最后一项失败时不写构建记录：

1. 核对部署内 `${OB_DEPLOY_HOME}/oceanbase-ce/bin/observer` 的 SHA-256 与构建产物
   一致；`obd cluster start demo` 之后再核对一次，二进制在重启后被改动同样失败；
2. 通过 observer 直连执行 `SELECT version()`，仍须为 `4.2.5.6`；
3. 在 sys 租户执行 `SHOW PARAMETERS LIKE 'log_apply_thread_factor'`；该参数只由
   ApplySrv 补丁提供，返回结果里出现该参数才证明运行中的是补丁构建；
4. 创建 `test` 租户后，按 ApplySrv 特性指南的场景建议值执行
   `ALTER SYSTEM SET log_apply_thread_factor = 1 TENANT = 'test'`，再用
   `SHOW PARAMETERS LIKE 'log_apply_thread_factor' TENANT = 'test'` 核对。基础版
   保持上游默认值 `0`。

第 3、4 项检查的原始输出分别保存在 `optimized-activation-probe.txt` 和
`optimized-tenant-parameter.txt`，与 `optimized-observer.sha256` 一起作为可判定的
生效证据；只看编译成功或 `build_rpm` 里有产物不算生效。

## 运行

```bash
bash software/Database/oceanbase/oceanbase_test.sh \
  --version 4.2.5.6 \
  --variant optimized \
  --results-dir /home/runner/boostkit-perf/oceanbase/results/4.2.5.6/optimized
```

独立运行时 `--variant optimized` 走与基础版相同的 build、start、test、stop 流程；
不指定 `--results-dir` 时结果落在
`software/Database/oceanbase/results/4.2.5.6/optimized/<run-id>/`。正式工作流在
`variant=optimized` 下运行同一套用例，结果归档到
`Database/oceanbase/4.2.5.6/optimized/<时间戳_Run ID>/<架构>/`；`update_baseline`
必须为 `false`，工作流会拒绝 optimized 更新基础版的 `baseline.json`。

结果不与基础版混合：`optimized` 只与同样标为 `optimized` 的结果配对，
`build_variant.json` 的 `parameters` 只含 `variant`，两个架构的调优版结果可以配对，
不会与 `base` 的结果混在一起。

## 结果与比较口径

- 指标定义与解析器与主 [README.md](README.md) 相同：TPS、QPS、平均延迟、P95 延迟，
  4 个场景 × 3 个并发档位共 48 个指标，按场景分表、指标名带线程数。
- 只比较 x86_64 与 aarch64 两个架构的 `optimized` 结果；不生成同架构 base→optimized
  的前后对照，也不把 `base` 与 `optimized` 放进同一张比较表。
- 结果目录除基础版的 `sysbench_raw.log`、`sysbench-runs/`、`results.json` 外，还包含
  构建与激活证据：`optimized-observer-version.txt`、`optimized-observer.sha256`、
  `optimized-activation-probe.txt`、`optimized-tenant-parameter.txt`、
  `optimized-source-diffstat.txt`、`optimized-source-commit.txt`、
  `compile-summary.log` 和 `build_variant.json`；编译失败时为 `compile-failure.log`。
- 部署与测试失败的诊断日志（`obd-trace.log`、`obshell-diagnostic.log`、
  `oceanbase-ce-diagnostic.log`、`obproxy-ce-diagnostic.log`）与基础版规则一致。

## x86_64（及其他非 aarch64）上的行为

`build_oceanbase_optimized` 在架构校验之后判断：runner 与 `EXPECTED_ARCH` 不是
`aarch64`/`arm64` 时打印一条 `NOTICE`，不校验补丁、不克隆源码、不编译 observer、
也不启用 `log_apply_thread_factor`，直接调用基础版构建函数
`build_oceanbase_base`，部署官方 oceanbase-ce 同一版本，然后写入：

```json
{
  "variant": "optimized",
  "source": {"mode": "upstream-stock"},
  "optimization": {
    "kind": "none-on-this-architecture",
    "tuned_paths_effective": false,
    "reason": "the four BoostKit Kunpeng OceanBase patches are AArch64-only; x86_64 deploys the official upstream oceanbase-ce build"
  }
}
```

start/test/stop 阶段与基础版共用，因此 x86_64 的 Sysbench 场景、并发档位、预热与
采样口径不变。x86_64 标为 `optimized` 的结果只是上游原版 OceanBase 的测量值，
不能解读为四补丁的调优收益。

## 与基础版的差异 / 不变项

差异只在构建与激活：

- observer 来源不同：基础版用官方 `oceanbase-ce` RPM，调优版用补丁源码编译的
  `observer`，部署后替换部署内二进制；
- 构建阶段额外要求 96 GiB 空间、额外的编译依赖，并对 `bitcode_to_elfobj` 做 Python 3
  适配；
- `test` 租户额外设置 `log_apply_thread_factor=1`；
- 结果目录多出上述构建与激活证据文件。

不变项：

- `obd demo` 参数、OceanBase/OBProxy/OBD/Sysbench 版本、资源额度（observer 64 GiB、
  系统预留 8 GiB、`sys` 16 GiB、`test` 32 GiB、OBProxy 8 GiB）、数据文件 256G、
  日志盘 128G、端口派生与私有 `OBD_HOME`；
- 场景矩阵（`read_only`、`insert`、`read_write`、`write_only` × 1/64/256 线程 ×
  300 秒）、每次 `prepare` 500,000 行、场景间 60 秒等待、Sysbench 命令与错误码过滤；
- `start`、`test`、`stop` 阶段无变体分支，解析器、指标定义、诊断日志与停止清理一致。

## 已知限制

- 补丁面向鲲鹏 aarch64：本用例的调优结果以 aarch64 验收。x86_64 不再失败，而是由
  优化构建器部署同一版本的上游原版 OceanBase CE，并在 `build_variant.json` 标记
  `tuned_paths_effective=false`；该侧数字不代表补丁收益。
- 构建时间和空间显著高于基础版（RPM 模式全量编译），首次构建需要基础版部署空间之外
  的 96 GiB 余量。
- 指南中的 `admin` 用户、资源 limits、THP/swap/SELinux 和防火墙调整属于宿主机预置，
  本用例不执行；基础版和调优版使用同一 Runner 默认环境，因此与整机直跑的特性指南
  存在差异。
- 不使用 `tools/deploy` 的 YAML 和 `--with-local-obproxy`，而是沿用基础版的
  `obd demo` 加官方 OBProxy RPM，部署后替换 observer 二进制；也不设置指南示例中的
  `net_thread_count` 等集群参数。
- 调优版与基础版的构建方式不同，二者结果不能直接当作前后对照比较，也不能混入同一张
  跨架构比较表。

## 参考

- [基础版说明 README.md](README.md)
- [上游 OceanBase 仓库](https://github.com/oceanbase/oceanbase.git)，tag `v4.2.5_CE_BP6`
- [补丁清单 patches/SHA256SUMS](patches/SHA256SUMS)
- [OBD `demo` 说明](https://en.oceanbase.com/docs/community-obd-en-10000000002136401)
- [OBD 租户创建说明](https://www.oceanbase.com/docs/common-obd-cn-1000000006717719)
