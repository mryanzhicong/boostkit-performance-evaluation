# GNU MPFR 4.2.2 性能用例

## 1. 软件与版本

- 软件：GNU MPFR（Multiple Precision Floating-Point Reliable Library），基于 GMP 的多精度浮点库。
- 版本：**4.2.2**（`SOFTWARE_VERSION=4.2.2`）。
- 上游项目：<https://www.mpfr.org/>，发布归档来自 GNU 主站 `https://ftp.gnu.org/gnu/mpfr/`。
- 依赖：**GMP 6.3.0**（固定版本，构建到本用例自己的私有前缀，与 GMP 用例互不共享）。
- 实测对象：固定口径 MPFR harness（`scripts/bench/mpfr_bench.c`），只调用 MPFR 公共 API。

## 2. 上游制品与校验

| 制品 | 文件名 | SHA-256（固定） |
|---|---|---|
| MPFR 源码 | `mpfr-4.2.2.tar.xz` | `b67ba0383ef7e8a8563734e2e889ef5ec3c3b898a01d00fa0a6869ad81c6ce01` |
| GMP 依赖源码 | `gmp-6.3.0.tar.xz` | `a3c2b80201b89e68616f4ad30bc66aee4927c3ce50e33929ca819d5c43538898` |

下载顺序（每个来源都必须匹配同一 SHA-256）：

1. 预置离线目录：`${PERF_MPFR_OFFLINE_DIR:-/home/runner/software/mpfr}`（GMP 归档还会查 `${PERF_GMP_OFFLINE_DIR:-/home/runner/software/gmp}`）；
2. 国内镜像 `mirrors.tuna.tsinghua.edu.cn/gnu/{mpfr,gmp}/`、`mirrors.huaweicloud.com/gnu/{mpfr,gmp}/`；
3. 官方 `ftp.gnu.org/gnu/...`、`ftpmirror.gnu.org/...`。

全部来源失败时 `build` 退出 **30**，并逐个打印尝试过的 URL 与失败原因。

## 容器化执行

本用例的构建、启动、测试与清理全部在每次任务专属的 openEuler 24.03 LTS SP4 私有容器内
完成，与 `software/Database/mysql`、`software/Bigdata/ray`、`software/Others/unixbench`
使用同一套容器契约。宿主机只需要 Docker、下载/校验工具与 Framework，不再需要编译器与
`dnf` 包。

- 基础镜像：openEuler 24.03 LTS SP4 官方 Docker 归档，优先读取
  `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz` 与同名
  `.sha256sum`，缺失时从
  `https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/<arch>/` 下载；加载后校验
  归档 SHA-256、镜像架构与镜像内 `/etc/os-release`。
- 容器：名字 `boostkit-mpfr-<arch>-<运行ID>`，标签 `boostkit.mpfr.run-id=<运行ID>`，使用宿主
  网络；读写挂载 `${PERF_WORK_DIR}` 与 `${RESULTS_DIR}`，只读挂载用例目录（独立运行时例外），
  容器内路径与宿主完全相同，`${PERF_WORK_DIR}/home` 作为容器内 `HOME`。
- 容器内：`dnf` 安装 `gcc`、`gcc-c++`、`make`、`m4`、`tar`、`xz`、`diffutils`、
  `findutils`、`coreutils`、`sed`、`gawk`、`grep`、`util-linux`、`file`、`binutils`、
  `glibc-devel` 与 `python3`；GMP/MPFR 的解包、`configure`、`make`、`make install`、
  `mpfr_bench` 编译、版本探测与计时包装（`scripts/run_timed.py`）全部在容器内执行。
- 宿主机：只负责下载并校验源码包（优先 `/home/runner/software/mpfr/` 与
  `/home/runner/software/gmp/`）、读取容器内产生的头文件版本、严格解析
  `benchmark_mpfr.json` 与清理本任务的容器。结果解析器不进入容器。
- 测量：每条样本由容器内进程直接派生，`docker exec` 的管理开销不进入计时窗口。
- 清理：`stop` 阶段幂等删除本任务容器（标签不符拒绝删除）；取消任务遗留的同软件容器会在
  下一次 build 时按名字前缀清理。

独立运行同样需要 Docker 与可访问的 Docker daemon；不满足时 build 阶段返回 30 并给出提示。

## 3. 安装与构建

全程在 `PERF_WORK_DIR` 内，**互不共享**私有前缀：

```text
${PERF_WORK_DIR}/src/gmp-6.3.0/      GMP 依赖源码
${PERF_WORK_DIR}/gmp-prefix/         GMP 私有前缀
${PERF_WORK_DIR}/src/mpfr-4.2.2/     MPFR 源码
${PERF_WORK_DIR}/mpfr-prefix/        MPFR 私有前缀
${PERF_WORK_DIR}/bin/mpfr_bench      固定口径基准程序
```

步骤（`scripts/builders/base.sh`）：

1. 校验并解压 GMP 6.3.0，`./configure --prefix=.../gmp-prefix --disable-shared --enable-static`、`make -j4`、`make install`；
2. 校验并解压 MPFR 4.2.2，`./configure --prefix=.../mpfr-prefix --with-gmp=.../gmp-prefix --disable-shared`、`make -j4`、`make install`；
3. 用 `mpfr-prefix/include/mpfr.h` 的 `MPFR_VERSION_STRING` 核对版本（≠4.2.2 → 30），写入 `PERF_ACTUAL_VERSION_FILE`；
4. `gcc -O2` 编译 `scripts/bench/mpfr_bench.c`，静态链接私有前缀的 `libmpfr`/`libgmp`；
5. 冒烟运行一次 harness，确认链接到的 MPFR 版本。

构建依赖（`dnf`/`apt` 双分支 + 安装后逐个 `command -v` 自检）：`gcc`、`make`、`tar`、`xz`、`curl`、`coreutils`。

## 4. 完整测试口径

### 4.1 场景矩阵（8 个）

每个场景一次进程只测一个 routine + 一个精度；操作数为固定种子的 8 组随机值（`[0,1)`），先校准到 ≥50 ms CPU 时间的迭代数，再测一次并报 `ops/s`。

| 场景 | routine | 精度（bit） | 说明 |
|---|---|---|---|
| `mpfr_mul_256` | `mpfr_mul` | 256 | 小精度乘法 |
| `mpfr_mul_1024` | `mpfr_mul` | 1024 | 中精度乘法 |
| `mpfr_mul_4096` | `mpfr_mul` | 4096 | 大精度乘法 |
| `mpfr_div_1024` | `mpfr_div` | 1024 | 除法 |
| `mpfr_sqrt_256` | `mpfr_sqrt` | 256 | 小精度平方根 |
| `mpfr_sqrt_1024` | `mpfr_sqrt` | 1024 | 中精度平方根 |
| `mpfr_exp_256` | `mpfr_exp` | 256 | 小精度指数 |
| `mpfr_exp_1024` | `mpfr_exp` | 1024 | 中精度指数 |

### 4.2 上游 tools/bench 的对应关系

MPFR 自带 `tools/bench/mpfrbench`（`make bench` 构建）。它**不支持选择算子/精度**，一次运行会跑完所有算子与多档精度，README 标注约 12 分钟，无法支撑"每场景 1 预热 + 5 次独立测量"。因此本用例用同口径 harness：

- 同样的随机操作数、同样的 CPU 时间度量（`CLOCK_PROCESS_CPUTIME_ID`）、同样以 ops/s 为单位；
- 区别只有"可选择一个 routine + 一个精度"和"单次运行时间有界（约 50 ms 校准 + 一次测量）"；
- harness 只调用公共 API（`mpfr_mul`/`mpfr_div`/`mpfr_sqrt`/`mpfr_exp`），不放宽被测代码路径。

### 4.3 预热与测量

- 每场景 **1 次预热** + **≥5 次独立测量**（`PERF_REPS`，默认 5），每次测量都是独立进程；
- `scripts/run_timed.py` 记录墙钟与子进程峰值 RSS，原始输出全文写入 `runs/<scenario>/rep<i>.log`；
- 测量阶段**离线**：制品在 build 阶段下载并校验，test 阶段不访问网络。

### 4.4 严格解析

`scripts/results/parse_benchmark.py` 要求：预热与全部重复样本存在；`exit_code == 0` 且未超时；日志中**恰好一行** `RESULT`，其 routine/precision 必须等于场景声明；`iterations ≥ 1`、`cpu_seconds > 0`、`ops_per_second` 为正有限数且 < 1e12。任一条件不满足 → `test` 退出 **50**，并打印对应日志尾部 40 行；不补零、不插值、不估算。

### 4.5 原始证据

```text
runs/<scenario>/warmup1.log    harness 原始输出（含 VERSION 行与 RESULT 行）
runs/<scenario>/warmup1.json   墙钟与峰值 RSS
runs/<scenario>/rep<i>.log     第 i 次测量原始输出
runs/<scenario>/rep<i>.json    第 i 次测量的墙钟与峰值 RSS
raw-output.log                 全部场景×全部样本的合并原始输出
benchmark_mpfr.json            聚合结果（每指标含全部样本与统计量）
```

## 5. 指标（8 场景 × 4 = 32 个）

| 指标 | 单位 | 方向 | 含义 |
|---|---|---|---|
| `<scenario>.ops_per_second` | ops/s | 越高越好 | harness 测得的每秒操作数（中位数） |
| `<scenario>.ns_per_op` | ns/op | 越低越好 | `1e9 / ops_per_second`（中位数） |
| `<scenario>.wall_seconds` | s | 越低越好 | 进程墙钟（含启动、随机数生成、校准） |
| `<scenario>.peak_rss_mib` | MiB | 越低越好 | 进程峰值 RSS |

每个指标保留全部样本与 `min/max/mean/median/stdev`，报告值为中位数；`iterations` 与 `cpu_seconds_samples` 也记录在 `benchmark_mpfr.json` 中便于核对测量窗口。

## 6. 架构与证据边界

- 支持 `x86_64`/`aarch64`：GMP/MPFR 的 `configure` 原生检测 CPU；`EXPECTED_ARCH` 与实际 `uname -m` 不一致时 `build` 退出 **20**。
- 本机（WSL Ubuntu-22.04 x86_64）数字仅代表该机器；Runner 结果以 Actions 产物为准。
- 测量的是 MPFR 单线程算术吞吐，CPU 绑定/频率策略会影响绝对值；`ops/s` 来自进程 CPU 时间（不受调度等待影响），`wall_seconds` 才包含调度等待。
- 精度和操作数已固定，但不同 GMP 版本会显著影响 MPFR 的底层性能；本用例固定 GMP 6.3.0。

## 7. 运行方式

### 7.1 框架六阶段

```bash
SOFTWARE_VERSION=4.2.2 PERF_REPS=5 python3 framework/run_case.py \
  --case software/Toolchain/mpfr/case.yaml \
  --version 4.2.2 --architecture x86_64 --run-id local-mpfr --stage prepare
```

### 7.2 独立运行

```bash
software/Toolchain/mpfr/mpfr_test.sh --version 4.2.2 --variant base --results-dir /tmp/mpfr-results
```

### 7.3 环境变量

| 变量 | 说明 |
|---|---|
| `SOFTWARE_VERSION` | 只支持 `4.2.2` |
| `PERF_REPS` | 测量重复次数，默认 5（≥5 才满足口径） |
| `PERF_MPFR_JOBS` | 构建并行度，默认 4 |
| `PERF_MPFR_OFFLINE_DIR` | MPFR 离线目录，默认 `/home/runner/software/mpfr` |
| `PERF_GMP_OFFLINE_DIR` | GMP 依赖离线目录，默认 `/home/runner/software/gmp` |
| `PERF_VARIANT` | `base`（唯一实现）或 `optimized`（显式失败） |

### 7.4 负向验证

`PERF_VARIANT=optimized` 时 `optimized.sh` 只打印错误并 `return 30`，**不**写 `build_variant.json`。

## 8. 故障排查

| 现象 | 处理 |
|---|---|
| `cannot obtain mpfr-4.2.2.tar.xz` | 检查网络/代理；放进 `${PERF_MPFR_OFFLINE_DIR}`；日志列出全部尝试 URL |
| `cannot obtain gmp-6.3.0.tar.xz` | 同上，GMP 归档查找顺序为 MPFR 离线目录 → GMP 离线目录 → 镜像 → 官方 |
| `SHA-256 mismatch` | 下载截断或镜像被改写；删除 `.part` 重试或换离线目录 |
| `configuring MPFR ... failed` | 看 `logs/configure.log` 尾部 40 行；常见原因是 GMP 前缀不完整（先确认 `logs/gmp-*.log`） |
| `compiling the MPFR benchmark harness failed` | 看 `logs/bench-build.log`；检查 `mpfr-prefix/include/mpfr.h` 与 `libmpfr.a` 是否存在 |
| `built MPFR reports X, requested 4.2.2` | 归档不是 4.2.2，或 `--with-gmp` 指向了错误前缀 |
| `must contain exactly one RESULT line` | harness 输出被截断/被额外输出污染；看 `runs/<scenario>/rep1.log` |

## 9. 许可证

MPFR 使用 GNU LGPL v3+；GMP 使用 GNU LGPL v3（部分 GPL v2/v3）。本用例只下载并构建上游归档，不分发其二进制。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`43591972860-1`（结果目录时间 2026-11-14 19:55:39 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43591972860（attempt 1）
- 版本记录时间：`2026-11-14T11:54:10Z`
- 版本：请求 `4.2.2` / 实际 `4.2.2`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：gmp 6.3.0 (pinned private dependency)、mpfr-bench fixed-workload harness following upstream tools/bench methodology
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/mpfr/4.2.2/2026-11-14-19-55-39_43591972860-1/aarch64/normalized_result.json）

指标总数：32 项（全部列出，无截断）

#### mpfr_div_1024

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_div_1024.ns_per_op | 447.618942261 | ns/op | 越小越好 |
| mpfr_div_1024.ops_per_second | 2234043.079029 | ops/s | 越大越好 |
| mpfr_div_1024.peak_rss_mib | 11.758 | MiB | 越小越好 |
| mpfr_div_1024.wall_seconds | 0.213847 | s | 越小越好 |

#### mpfr_exp_256

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_exp_256.ns_per_op | 1925.328674315 | ns/op | 越小越好 |
| mpfr_exp_256.ops_per_second | 519391.838568 | ops/s | 越大越好 |
| mpfr_exp_256.peak_rss_mib | 11.762 | MiB | 越小越好 |
| mpfr_exp_256.wall_seconds | 0.213845 | s | 越小越好 |

#### mpfr_exp_1024

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_exp_1024.ns_per_op | 9866.370849589 | ns/op | 越小越好 |
| mpfr_exp_1024.ops_per_second | 101354.390104 | ops/s | 越大越好 |
| mpfr_exp_1024.peak_rss_mib | 11.758 | MiB | 越小越好 |
| mpfr_exp_1024.wall_seconds | 0.263903 | s | 越小越好 |

#### mpfr_mul_256

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_mul_256.ns_per_op | 39.823417664 | ns/op | 越小越好 |
| mpfr_mul_256.ops_per_second | 25110853.328761 | ops/s | 越大越好 |
| mpfr_mul_256.peak_rss_mib | 11.762 | MiB | 越小越好 |
| mpfr_mul_256.wall_seconds | 0.263907 | s | 越小越好 |

#### mpfr_mul_1024

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_mul_1024.ns_per_op | 207.78793335 | ns/op | 越小越好 |
| mpfr_mul_1024.ops_per_second | 4812598.998795 | ops/s | 越大越好 |
| mpfr_mul_1024.peak_rss_mib | 11.758 | MiB | 越小越好 |
| mpfr_mul_1024.wall_seconds | 0.213845 | s | 越小越好 |

#### mpfr_mul_4096

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_mul_4096.ns_per_op | 1602.758789063 | ns/op | 越小越好 |
| mpfr_mul_4096.ops_per_second | 623924.202958 | ops/s | 越大越好 |
| mpfr_mul_4096.peak_rss_mib | 11.758 | MiB | 越小越好 |
| mpfr_mul_4096.wall_seconds | 0.163784 | s | 越小越好 |

#### mpfr_sqrt_256

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_sqrt_256.ns_per_op | 147.595005035 | ns/op | 越小越好 |
| mpfr_sqrt_256.ops_per_second | 6775297.035019 | ops/s | 越大越好 |
| mpfr_sqrt_256.peak_rss_mib | 11.758 | MiB | 越小越好 |
| mpfr_sqrt_256.wall_seconds | 0.263904 | s | 越小越好 |

#### mpfr_sqrt_1024

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_sqrt_1024.ns_per_op | 413.773117066 | ns/op | 越小越好 |
| mpfr_sqrt_1024.ops_per_second | 2416783.398332 | ops/s | 越大越好 |
| mpfr_sqrt_1024.peak_rss_mib | 11.758 | MiB | 越小越好 |
| mpfr_sqrt_1024.wall_seconds | 0.213839 | s | 越小越好 |


### x86_64 · base 变体

- 运行：`42521957848-1`（结果目录时间 2026-11-09 04:51:56 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42521957848（attempt 1）
- 版本记录时间：`2026-11-08T20:49:46Z`
- 版本：请求 `4.2.2` / 实际 `4.2.2`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：gmp 6.3.0 (pinned private dependency)、mpfr-bench fixed-workload harness following upstream tools/bench methodology
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/mpfr/4.2.2/2026-11-09-04-51-56_42521957848-1/x86_64/normalized_result.json）

指标总数：32 项（全部列出，无截断）

#### mpfr_div_1024

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_div_1024.ns_per_op | 216.079036713 | ns/op | 越小越好 |
| mpfr_div_1024.ops_per_second | 4627936.218217 | ops/s | 越大越好 |
| mpfr_div_1024.peak_rss_mib | 12.465 | MiB | 越小越好 |
| mpfr_div_1024.wall_seconds | 0.214126 | s | 越小越好 |

#### mpfr_exp_256

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_exp_256.ns_per_op | 1629.489807129 | ns/op | 越小越好 |
| mpfr_exp_256.ops_per_second | 613689.018259 | ops/s | 越大越好 |
| mpfr_exp_256.peak_rss_mib | 12.602 | MiB | 越小越好 |
| mpfr_exp_256.wall_seconds | 0.163999 | s | 越小越好 |

#### mpfr_exp_1024

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_exp_1024.ns_per_op | 7081.893798808 | ns/op | 越小越好 |
| mpfr_exp_1024.ops_per_second | 141205.167489 | ops/s | 越大越好 |
| mpfr_exp_1024.peak_rss_mib | 12.473 | MiB | 越小越好 |
| mpfr_exp_1024.wall_seconds | 0.214129 | s | 越小越好 |

#### mpfr_mul_256

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_mul_256.ns_per_op | 22.713375092 | ns/op | 越小越好 |
| mpfr_mul_256.ops_per_second | 44026922.285623 | ops/s | 越大越好 |
| mpfr_mul_256.peak_rss_mib | 12.52 | MiB | 越小越好 |
| mpfr_mul_256.wall_seconds | 0.314337 | s | 越小越好 |

#### mpfr_mul_1024

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_mul_1024.ns_per_op | 114.848052979 | ns/op | 越小越好 |
| mpfr_mul_1024.ops_per_second | 8707156.752471 | ops/s | 越大越好 |
| mpfr_mul_1024.peak_rss_mib | 12.574 | MiB | 越小越好 |
| mpfr_mul_1024.wall_seconds | 0.214124 | s | 越小越好 |

#### mpfr_mul_4096

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_mul_4096.ns_per_op | 972.853164673 | ns/op | 越小越好 |
| mpfr_mul_4096.ops_per_second | 1027904.350125 | ops/s | 越大越好 |
| mpfr_mul_4096.peak_rss_mib | 12.578 | MiB | 越小越好 |
| mpfr_mul_4096.wall_seconds | 0.214126 | s | 越小越好 |

#### mpfr_sqrt_256

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_sqrt_256.ns_per_op | 119.949907303 | ns/op | 越小越好 |
| mpfr_sqrt_256.ops_per_second | 8336813.445592 | ops/s | 越大越好 |
| mpfr_sqrt_256.peak_rss_mib | 12.605 | MiB | 越小越好 |
| mpfr_sqrt_256.wall_seconds | 0.214087 | s | 越小越好 |

#### mpfr_sqrt_1024

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| mpfr_sqrt_1024.ns_per_op | 321.332107544 | ns/op | 越小越好 |
| mpfr_sqrt_1024.ops_per_second | 3112045.066531 | ops/s | 越大越好 |
| mpfr_sqrt_1024.peak_rss_mib | 12.52 | MiB | 越小越好 |
| mpfr_sqrt_1024.wall_seconds | 0.264185 | s | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

