# Flink 1.16.3 性能测试

本用例在 x86_64 和 aarch64 的单台 Runner 上分别部署 Apache Flink 1.16.3
standalone session，使用原版 Nexmark V1 OA 查询做开箱对比。两架构使用相同的 Flink
发行包、Nexmark 源码提交、集群规模和负载参数，不安装 native/Omni 插件。

测试方法取自随用例提供的《Nexmark 在原生（Vanilla）Flink 上的编译、部署与运行手册》。默认
正式负载选用 **10M 事件 × 23 条查询**：附件的 50M 全量方案中 q7 在 54 分钟后仍未完成，
而 10M 方案覆盖全部 23 条。warmup 仍使用附件的 500K 事件，不计入性能报告。

## 软件与测试工具

| 项目 | 来源与版本 | 安装位置 |
|---|---|---|
| Flink | [Apache 历史归档](https://archive.apache.org/dist/flink/flink-1.16.3/)的 `flink-1.16.3-bin-scala_2.12.tgz` | `${PERF_WORK_DIR}/flink-1.16.3` |
| Nexmark | [上游仓库](https://github.com/nexmark/nexmark)，固定提交 `6b3646c3baec701f1fa74baf938d235f742e5d3c` | `${PERF_WORK_DIR}/nexmark-source`，部署副本在 `${PERF_WORK_DIR}/nexmark` |
| JDK | 毕昇 JDK `8u472-b11`，两架构使用对应的官方预编译包 | `${PERF_WORK_DIR}/bisheng-jdk/`；实际 `JAVA_HOME` 记录在 `${PERF_WORK_DIR}/java-home.txt` |
| Maven | openEuler `maven` | 系统 RPM；依赖下载到 `${PERF_WORK_DIR}/maven-repository` |

构建阶段通过 `dnf` 确保 Maven、curl、git、tar、gzip、unzip 已安装。毕昇 JDK
优先读取 `/home/runner/software/bishengjdk/bisheng-jdk-8u472-b11-linux-x64.tar.gz`
或 `bisheng-jdk-8u472-b11-linux-aarch64.tar.gz`，缺失时从
[毕昇 JDK 发布目录](https://repo.huaweicloud.com/kunpeng/archive/compiler/bisheng_jdk/)
下载对应架构的归档。脚本使用发布的 SHA-256 固定值校验后，仅解压到本次私有目录，
不切换系统 Java；`BISHENG_JDK_OFFLINE_DIR` 可更改离线包目录。
Flink 二进制包同样可离线提供：优先读取
`/home/runner/software/flink/flink-1.16.3-bin-scala_2.12.tgz`；不存在时下载到本次
任务目录。无论从哪里取包，均按 Apache 发布的 SHA-512 校验。`FLINK_ARCHIVE_DIR`
可更改离线包目录。Nexmark 使用固定提交从上游 Git 仓库获取，构建过程中 Maven
从仓库下载依赖；若工作流设置了 `PERF_PROXY`，脚本只在本次任务目录生成 Maven
代理配置，不修改用户或系统的 Maven 配置。

## 构建与部署

Framework 的 `build` 阶段只调用 `scripts/builders/dispatch.sh` 中的
`build_flink`，由它按 `PERF_VARIANT` 分流。当 `PERF_VARIANT=base` 时，分发到
`scripts/builders/base.sh` 的 `build_flink_base`。构建成功后写入
`build_variant.json`，供报告核对。基础版执行：

```bash
sha512sum flink-1.16.3-bin-scala_2.12.tgz
tar -xzf flink-1.16.3-bin-scala_2.12.tgz -C "${PERF_WORK_DIR}"

git init "${PERF_WORK_DIR}/nexmark-source"
git -C "${PERF_WORK_DIR}/nexmark-source" fetch --depth 1 origin \
  6b3646c3baec701f1fa74baf938d235f742e5d3c
git -C "${PERF_WORK_DIR}/nexmark-source" checkout --detach FETCH_HEAD

cd "${PERF_WORK_DIR}/nexmark-source"
mvn -B -Dflink.version=1.16.3 -Dmaven.test.skip=true \
  -pl nexmark-flink clean package
```

实际命令还指定私有 Maven 设置与依赖缓存路径。编出的
`nexmark-flink-0.3-SNAPSHOT.jar` 同时复制到 `${PERF_WORK_DIR}/nexmark/lib/`
和 `${PERF_WORK_DIR}/flink-1.16.3/lib/`；前者供 V1 runner 使用，后者供 Flink
SQL Client 和 TaskManager 加载 `nexmark` connector。Nexmark 的 `bin/`、`conf/`、
`queries/`、`queries-cep/` 直接来自固定提交的资源目录，不修改其 Java 源码。
脚本通过安装目录的 `bin/flink --version` 读取并核对实际版本，写入
`PERF_ACTUAL_VERSION_FILE`，不以请求版本代替产物版本。

调优版（`optimized`）的来源、构建与生效检查见 [README.optimize.md](README.optimize.md)。

## 集群与测试

`start` 阶段在本次任务目录写入私有 `flink-conf.yaml`，启动 **1 个
JobManager + 2 个 TaskManager**，每个 TaskManager 8 槽，默认并行度 8。
端口由运行 ID 派生，不占用固定的 8081/9098。RocksDB、checkpoint 和 Flink
临时数据均放在 `${PERF_WORK_DIR}/data/`，不写 `/tmp`。配置保留附件实测的
RocksDB 后端、mini-batch `2s/50000`、checkpoint 间隔 **180 秒**，与附件的
10M 历史测试配置一致；不加载 native/Omni 插件。

脚本启动 Nexmark 自带的 `CpuMetricSender`，并调用其原始
`SideInputGenerator --num 10000` 生成 q13 的输入。`CpuMetricSender` 原本用
`jps` 找 `TaskManagerRunner` 进程再按 PID 读 `/proc/<pid>` 的 CPU 计数；在本
Runner 上 `jps` 返回空列表（TM 进程实际存活，`stop` 仍能按 pid 停掉），sender
会直接报 `There is no Flink TaskManager is running.`。`start` 因此把
`${PERF_WORK_DIR}/tools/jps` 放在 `PATH` 最前面：这个 shim 只列出本任务私有 pid
文件登记、且 `/proc/<pid>/cmdline` 确实是 `TaskManagerRunner` 的进程，采集对象
仍是本任务的两个 TM，不会扫到全机 JVM。sender 启动后还要在 20 秒内出现
`Start to monitor process`，否则 `start` 失败并打印 shim 输出与 sender 日志。
随后 `test` 阶段按附件的
两阶段次序运行原始命令：

```bash
cd "${PERF_WORK_DIR}/nexmark"
bash bin/run_query.sh q0
bash bin/run_query.sh q1
# 依次至 q23，跳过 Nexmark 官方 OA 列表中没有的 q6
```

两阶段的 `nexmark.yaml` 参数为：

| 阶段 | `events.num` | `tps` | 结果用途 |
|---|---:|---:|---|
| warmup | 500,000 | 5,000 | 预热与作业完成检查，不作为指标 |
| bench | 10,000,000 | 1,000,000 | 23 条查询的正式指标 |

每条查询独占集群；下一条提交前，脚本等待无运行中作业且 16 个槽全部可用。
对附件指出的 V1 runner 卡在“等待 RUNNING”问题，测试编排会在作业已经
`FINISHED` 后结束仍未退出的 runner；正式阶段仍必须取得该查询的 Nexmark
结果行，否则该架构测试失败。查询和作业槽位恢复不再设固定耗时上限；
单架构任务的工作流超时设置为 7030 分钟（测试配置 7000 分钟，另加框架预留的
30 分钟），仍受 GitHub Actions 自托管 Runner 最长 5 天的硬限制。
原始查询输出由 `scripts/run_nexmark.py` 保存；随后
`scripts/results/parse_benchmark.py` 逐条校验 23 条正式结果行并生成指标 JSON。

## 指标与结果目录

报告按 `q0` 至 `q23`（不含 q6）分组，**完整列出** Nexmark 官方结果表的
`Events Num`、`Cores`、`Time(s)`、`Cores * Time(s)`、`Throughput`、
`Throughput/Cores`，共 **23 × 6 = 138 个数值字段**。其中 `Events Num`
必须为 10,000,000，仅展示；`Cores` 仅展示；`Time(s)`（s）与
`Cores * Time(s)`（core*s）越小越好；`Throughput`（events/s）与
`Throughput/Cores`（events/s/core）越大越好。

所有字段均直接解析官方结果行，`Cores * Time(s)` 不用四舍五入后的其他列重算。
附件指出 CPU 采样可能有噪声，因此 `Cores` 及其派生值虽然完整展示，
仍需结合原始日志审慎解读。必须产生 23 条有效的正式查询结果，
不能用缺失项或失败项的估计值填表。

| 文件 | 内容 |
|---|---|
| `${RESULTS_DIR}/warmup-qN.log` | 原始 warmup 输出 |
| `${RESULTS_DIR}/bench-qN.log` | 每条正式查询的原始输出 |
| `${RESULTS_DIR}/benchmark_flink_raw.log` | 顺序合并的两阶段原始日志 |
| `${RESULTS_DIR}/benchmark_flink.json` | 138 个结果字段、原始行及跨架构对齐用的固定负载参数 |
| `${RESULTS_DIR}/flink-logs/`、`${RESULTS_DIR}/nexmark-logs/` | 停止阶段复制的进程日志 |

`stop` 阶段只停止本任务私有 PID 目录管理的 Flink 进程和本任务的
`CpuMetricSender`，不按全机类名执行 `pkill`，也不操作别人的 Flink 集群。
Framework 分配的 `${PERF_WORK_DIR}` 由 Framework 清理；结果由 Framework
保存在 `${RESULTS_DIR}` 并生成单架构和跨架构报告。

## 独立运行

在 Runner 上可直接调用同一套构建、启动、测试和停止函数：

```bash
bash software/Bigdata/flink/flink_test.sh \
  --version 1.16.3 --variant base \
  --results-dir /home/runner/flink-results/1.16.3
```

独立入口还接受 `--keep-workdir`，用于保留本次私有构建目录排查问题。
不指定结果目录时，基础版结果放在
`software/Bigdata/flink/results/1.16.3/<run-id>/`；同一入口用 `--variant optimized`
运行时，结果落在 `software/Bigdata/flink/results/1.16.3/optimized/<run-id>/`。
入口在成功或失败时都执行 `stop`，生成 `results.json`、`status.json` 和
`report.md`，并只清理由本次入口创建的工作目录。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`42788774281-1`（结果目录时间 2026-11-11 09:27:16 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42788774281（attempt 1）
- 版本记录时间：`2026-11-10T09:40:27Z`
- 版本：请求 `1.16.3` / 实际 `1.16.3`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：nexmark 0.3-SNAPSHOT
- 数据出处：`normalized_result.json`（results 分支 performance-results：Bigdata/flink/1.16.3/2026-11-11-09-27-16_42788774281-1/aarch64/normalized_result.json）

指标总数：138 项（全部列出，无截断）

#### q0

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q0/core_seconds | 69.902 | core*s | 越小越好 |
| q0/cores | 11.36 | cores | 仅展示 |
| q0/events | 10000000 | events | 仅展示 |
| q0/throughput | 1620000.0 | events/s | 越大越好 |
| q0/throughput_per_core | 143060.0 | events/s/core | 越大越好 |
| q0/time | 6.155 | s | 越小越好 |

#### q1

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q1/core_seconds | 70.548 | core*s | 越小越好 |
| q1/cores | 11.43 | cores | 仅展示 |
| q1/events | 10000000 | events | 仅展示 |
| q1/throughput | 1620000.0 | events/s | 越大越好 |
| q1/throughput_per_core | 141750.0 | events/s/core | 越大越好 |
| q1/time | 6.172 | s | 越小越好 |

#### q2

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q2/core_seconds | 115.37 | core*s | 越小越好 |
| q2/cores | 19.32 | cores | 仅展示 |
| q2/events | 10000000 | events | 仅展示 |
| q2/throughput | 1670000.0 | events/s | 越大越好 |
| q2/throughput_per_core | 86680.0 | events/s/core | 越大越好 |
| q2/time | 5.971 | s | 越小越好 |

#### q3

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q3/core_seconds | 73.647 | core*s | 越小越好 |
| q3/cores | 11.04 | cores | 仅展示 |
| q3/events | 10000000 | events | 仅展示 |
| q3/throughput | 1500000.0 | events/s | 越大越好 |
| q3/throughput_per_core | 135780.0 | events/s/core | 越大越好 |
| q3/time | 6.668 | s | 越小越好 |

#### q4

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q4/core_seconds | 325.22 | core*s | 越小越好 |
| q4/cores | 8.49 | cores | 仅展示 |
| q4/events | 10000000 | events | 仅展示 |
| q4/throughput | 261019.99999999997 | events/s | 越大越好 |
| q4/throughput_per_core | 30750.0 | events/s/core | 越大越好 |
| q4/time | 38.311 | s | 越小越好 |

#### q5

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q5/core_seconds | 173.311 | core*s | 越小越好 |
| q5/cores | 7.96 | cores | 仅展示 |
| q5/events | 10000000 | events | 仅展示 |
| q5/throughput | 459220.0 | events/s | 越大越好 |
| q5/throughput_per_core | 57700.0 | events/s/core | 越大越好 |
| q5/time | 21.776 | s | 越小越好 |

#### q7

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q7/core_seconds | 1568.106 | core*s | 越小越好 |
| q7/cores | 2.92 | cores | 仅展示 |
| q7/events | 10000000 | events | 仅展示 |
| q7/throughput | 18610.0 | events/s | 越大越好 |
| q7/throughput_per_core | 6380.0 | events/s/core | 越大越好 |
| q7/time | 537.476 | s | 越小越好 |

#### q8

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q8/core_seconds | 81.54 | core*s | 越小越好 |
| q8/cores | 11.24 | cores | 仅展示 |
| q8/events | 10000000 | events | 仅展示 |
| q8/throughput | 1380000.0 | events/s | 越大越好 |
| q8/throughput_per_core | 122640.0 | events/s/core | 越大越好 |
| q8/time | 7.254 | s | 越小越好 |

#### q9

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q9/core_seconds | 662.836 | core*s | 越小越好 |
| q9/cores | 2.74 | cores | 仅展示 |
| q9/events | 10000000 | events | 仅展示 |
| q9/throughput | 41350.0 | events/s | 越大越好 |
| q9/throughput_per_core | 15090.0 | events/s/core | 越大越好 |
| q9/time | 241.852 | s | 越小越好 |

#### q10

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q10/core_seconds | 180.737 | core*s | 越小越好 |
| q10/cores | 11.86 | cores | 仅展示 |
| q10/events | 10000000 | events | 仅展示 |
| q10/throughput | 656340.0 | events/s | 越大越好 |
| q10/throughput_per_core | 55330.0 | events/s/core | 越大越好 |
| q10/time | 15.236 | s | 越小越好 |

#### q11

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q11/core_seconds | 266.825 | core*s | 越小越好 |
| q11/cores | 14.45 | cores | 仅展示 |
| q11/events | 10000000 | events | 仅展示 |
| q11/throughput | 541510.0 | events/s | 越大越好 |
| q11/throughput_per_core | 37480.0 | events/s/core | 越大越好 |
| q11/time | 18.467 | s | 越小越好 |

#### q12

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q12/core_seconds | 90.894 | core*s | 越小越好 |
| q12/cores | 13.67 | cores | 仅展示 |
| q12/events | 10000000 | events | 仅展示 |
| q12/throughput | 1500000.0 | events/s | 越大越好 |
| q12/throughput_per_core | 110020.0 | events/s/core | 越大越好 |
| q12/time | 6.649 | s | 越小越好 |

#### q13

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q13/core_seconds | 95.679 | core*s | 越小越好 |
| q13/cores | 12.49 | cores | 仅展示 |
| q13/events | 10000000 | events | 仅展示 |
| q13/throughput | 1310000.0 | events/s | 越大越好 |
| q13/throughput_per_core | 104520.0 | events/s/core | 越大越好 |
| q13/time | 7.661 | s | 越小越好 |

#### q14

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q14/core_seconds | 64.927 | core*s | 越小越好 |
| q14/cores | 10.92 | cores | 仅展示 |
| q14/events | 10000000 | events | 仅展示 |
| q14/throughput | 1680000.0 | events/s | 越大越好 |
| q14/throughput_per_core | 154020.0 | events/s/core | 越大越好 |
| q14/time | 5.944 | s | 越小越好 |

#### q15

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q15/core_seconds | 152.337 | core*s | 越小越好 |
| q15/cores | 11.11 | cores | 仅展示 |
| q15/events | 10000000 | events | 仅展示 |
| q15/throughput | 729550.0 | events/s | 越大越好 |
| q15/throughput_per_core | 65640.0 | events/s/core | 越大越好 |
| q15/time | 13.707 | s | 越小越好 |

#### q16

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q16/core_seconds | 4063.226 | core*s | 越小越好 |
| q16/cores | 59.65 | cores | 仅展示 |
| q16/events | 10000000 | events | 仅展示 |
| q16/throughput | 146810.0 | events/s | 越大越好 |
| q16/throughput_per_core | 2460.0 | events/s/core | 越大越好 |
| q16/time | 68.114 | s | 越小越好 |

#### q17

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q17/core_seconds | 122.177 | core*s | 越小越好 |
| q17/cores | 15.15 | cores | 仅展示 |
| q17/events | 10000000 | events | 仅展示 |
| q17/throughput | 1240000.0 | events/s | 越大越好 |
| q17/throughput_per_core | 81850.0 | events/s/core | 越大越好 |
| q17/time | 8.064 | s | 越小越好 |

#### q18

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q18/core_seconds | 427.511 | core*s | 越小越好 |
| q18/cores | 26.29 | cores | 仅展示 |
| q18/events | 10000000 | events | 仅展示 |
| q18/throughput | 614970.0 | events/s | 越大越好 |
| q18/throughput_per_core | 23390.0 | events/s/core | 越大越好 |
| q18/time | 16.261 | s | 越小越好 |

#### q19

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q19/core_seconds | 161.615 | core*s | 越小越好 |
| q19/cores | 11.2 | cores | 仅展示 |
| q19/events | 10000000 | events | 仅展示 |
| q19/throughput | 692900.0 | events/s | 越大越好 |
| q19/throughput_per_core | 61880.0 | events/s/core | 越大越好 |
| q19/time | 14.432 | s | 越小越好 |

#### q20

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q20/core_seconds | 322.447 | core*s | 越小越好 |
| q20/cores | 8.96 | cores | 仅展示 |
| q20/events | 10000000 | events | 仅展示 |
| q20/throughput | 277850.0 | events/s | 越大越好 |
| q20/throughput_per_core | 31010.0 | events/s/core | 越大越好 |
| q20/time | 35.991 | s | 越小越好 |

#### q21

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q21/core_seconds | 96.87 | core*s | 越小越好 |
| q21/cores | 10.11 | cores | 仅展示 |
| q21/events | 10000000 | events | 仅展示 |
| q21/throughput | 1040000.0 | events/s | 越大越好 |
| q21/throughput_per_core | 103230.0 | events/s/core | 越大越好 |
| q21/time | 9.582 | s | 越小越好 |

#### q22

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q22/core_seconds | 88.848 | core*s | 越小越好 |
| q22/cores | 10.36 | cores | 仅展示 |
| q22/events | 10000000 | events | 仅展示 |
| q22/throughput | 1170000.0 | events/s | 越大越好 |
| q22/throughput_per_core | 112550.0 | events/s/core | 越大越好 |
| q22/time | 8.576 | s | 越小越好 |

#### q23

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q23/core_seconds | 4136.268 | core*s | 越小越好 |
| q23/cores | 1.81 | cores | 仅展示 |
| q23/events | 10000000 | events | 仅展示 |
| q23/throughput | 4370.0 | events/s | 越大越好 |
| q23/throughput_per_core | 2420.0 | events/s/core | 越大越好 |
| q23/time | 2287.754 | s | 越小越好 |


### x86_64 · base 变体

- 运行：`47892447454-1`（结果目录时间 2026-12-08 03:34:16 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47892447454（attempt 1）
- 版本记录时间：`2026-12-07T18:37:12Z`
- 版本：请求 `1.16.3` / 实际 `1.16.3`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.x86_64
- 测试工具：nexmark 0.3-SNAPSHOT
- 数据出处：`normalized_result.json`（results 分支 performance-results：Bigdata/flink/1.16.3/2026-12-08-03-34-16_47892447454-1/x86_64/normalized_result.json）

指标总数：138 项（全部列出，无截断）

#### q0

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q0/core_seconds | 48.424 | core*s | 越小越好 |
| q0/cores | 9.28 | cores | 仅展示 |
| q0/events | 10000000 | events | 仅展示 |
| q0/throughput | 1920000.0 | events/s | 越大越好 |
| q0/throughput_per_core | 206510.0 | events/s/core | 越大越好 |
| q0/time | 5.216 | s | 越小越好 |

#### q1

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q1/core_seconds | 52.135 | core*s | 越小越好 |
| q1/cores | 11.08 | cores | 仅展示 |
| q1/events | 10000000 | events | 仅展示 |
| q1/throughput | 2130000.0 | events/s | 越大越好 |
| q1/throughput_per_core | 191810.0 | events/s/core | 越大越好 |
| q1/time | 4.704 | s | 越小越好 |

#### q2

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q2/core_seconds | 57.122 | core*s | 越小越好 |
| q2/cores | 11.62 | cores | 仅展示 |
| q2/events | 10000000 | events | 仅展示 |
| q2/throughput | 2029999.9999999998 | events/s | 越大越好 |
| q2/throughput_per_core | 175060.0 | events/s/core | 越大越好 |
| q2/time | 4.917 | s | 越小越好 |

#### q3

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q3/core_seconds | 54.733 | core*s | 越小越好 |
| q3/cores | 10.93 | cores | 仅展示 |
| q3/events | 10000000 | events | 仅展示 |
| q3/throughput | 2000000.0 | events/s | 越大越好 |
| q3/throughput_per_core | 182710.0 | events/s/core | 越大越好 |
| q3/time | 5.008 | s | 越小越好 |

#### q4

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q4/core_seconds | 244.189 | core*s | 越小越好 |
| q4/cores | 9.66 | cores | 仅展示 |
| q4/events | 10000000 | events | 仅展示 |
| q4/throughput | 395520.0 | events/s | 越大越好 |
| q4/throughput_per_core | 40950.0 | events/s/core | 越大越好 |
| q4/time | 25.283 | s | 越小越好 |

#### q5

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q5/core_seconds | 129.477 | core*s | 越小越好 |
| q5/cores | 8.0 | cores | 仅展示 |
| q5/events | 10000000 | events | 仅展示 |
| q5/throughput | 617970.0 | events/s | 越大越好 |
| q5/throughput_per_core | 77230.0 | events/s/core | 越大越好 |
| q5/time | 16.182 | s | 越小越好 |

#### q7

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q7/core_seconds | 467.759 | core*s | 越小越好 |
| q7/cores | 2.34 | cores | 仅展示 |
| q7/events | 10000000 | events | 仅展示 |
| q7/throughput | 50030.0 | events/s | 越大越好 |
| q7/throughput_per_core | 21380.0 | events/s/core | 越大越好 |
| q7/time | 199.883 | s | 越小越好 |

#### q8

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q8/core_seconds | 54.362 | core*s | 越小越好 |
| q8/cores | 8.64 | cores | 仅展示 |
| q8/events | 10000000 | events | 仅展示 |
| q8/throughput | 1590000.0 | events/s | 越大越好 |
| q8/throughput_per_core | 183950.0 | events/s/core | 越大越好 |
| q8/time | 6.29 | s | 越小越好 |

#### q9

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q9/core_seconds | 609.385 | core*s | 越小越好 |
| q9/cores | 2.52 | cores | 仅展示 |
| q9/events | 10000000 | events | 仅展示 |
| q9/throughput | 41300.0 | events/s | 越大越好 |
| q9/throughput_per_core | 16410.0 | events/s/core | 越大越好 |
| q9/time | 242.101 | s | 越小越好 |

#### q10

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q10/core_seconds | 156.107 | core*s | 越小越好 |
| q10/cores | 10.89 | cores | 仅展示 |
| q10/events | 10000000 | events | 仅展示 |
| q10/throughput | 697300.0 | events/s | 越大越好 |
| q10/throughput_per_core | 64060.0 | events/s/core | 越大越好 |
| q10/time | 14.341 | s | 越小越好 |

#### q11

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q11/core_seconds | 181.921 | core*s | 越小越好 |
| q11/cores | 11.81 | cores | 仅展示 |
| q11/events | 10000000 | events | 仅展示 |
| q11/throughput | 649220.0 | events/s | 越大越好 |
| q11/throughput_per_core | 54970.0 | events/s/core | 越大越好 |
| q11/time | 15.403 | s | 越小越好 |

#### q12

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q12/core_seconds | 79.384 | core*s | 越小越好 |
| q12/cores | 14.49 | cores | 仅展示 |
| q12/events | 10000000 | events | 仅展示 |
| q12/throughput | 1820000.0 | events/s | 越大越好 |
| q12/throughput_per_core | 125970.0 | events/s/core | 越大越好 |
| q12/time | 5.48 | s | 越小越好 |

#### q13

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q13/core_seconds | 69.919 | core*s | 越小越好 |
| q13/cores | 12.03 | cores | 仅展示 |
| q13/events | 10000000 | events | 仅展示 |
| q13/throughput | 1720000.0 | events/s | 越大越好 |
| q13/throughput_per_core | 143020.0 | events/s/core | 越大越好 |
| q13/time | 5.814 | s | 越小越好 |

#### q14

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q14/core_seconds | 54.974 | core*s | 越小越好 |
| q14/cores | 11.0 | cores | 仅展示 |
| q14/events | 10000000 | events | 仅展示 |
| q14/throughput | 2000000.0 | events/s | 越大越好 |
| q14/throughput_per_core | 181910.0 | events/s/core | 越大越好 |
| q14/time | 4.999 | s | 越小越好 |

#### q15

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q15/core_seconds | 122.483 | core*s | 越小越好 |
| q15/cores | 11.14 | cores | 仅展示 |
| q15/events | 10000000 | events | 仅展示 |
| q15/throughput | 909840.0 | events/s | 越大越好 |
| q15/throughput_per_core | 81640.0 | events/s/core | 越大越好 |
| q15/time | 10.991 | s | 越小越好 |

#### q16

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q16/core_seconds | 1882.711 | core*s | 越小越好 |
| q16/cores | 41.14 | cores | 仅展示 |
| q16/events | 10000000 | events | 仅展示 |
| q16/throughput | 218540.0 | events/s | 越大越好 |
| q16/throughput_per_core | 5310.0 | events/s/core | 越大越好 |
| q16/time | 45.759 | s | 越小越好 |

#### q17

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q17/core_seconds | 112.99 | core*s | 越小越好 |
| q17/cores | 16.83 | cores | 仅展示 |
| q17/events | 10000000 | events | 仅展示 |
| q17/throughput | 1490000.0 | events/s | 越大越好 |
| q17/throughput_per_core | 88500.0 | events/s/core | 越大越好 |
| q17/time | 6.713 | s | 越小越好 |

#### q18

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q18/core_seconds | 153.863 | core*s | 越小越好 |
| q18/cores | 12.3 | cores | 仅展示 |
| q18/events | 10000000 | events | 仅展示 |
| q18/throughput | 799170.0 | events/s | 越大越好 |
| q18/throughput_per_core | 64989.99999999999 | events/s/core | 越大越好 |
| q18/time | 12.513 | s | 越小越好 |

#### q19

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q19/core_seconds | 93.866 | core*s | 越小越好 |
| q19/cores | 8.05 | cores | 仅展示 |
| q19/events | 10000000 | events | 仅展示 |
| q19/throughput | 857490.0 | events/s | 越大越好 |
| q19/throughput_per_core | 106530.0 | events/s/core | 越大越好 |
| q19/time | 11.662 | s | 越小越好 |

#### q20

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q20/core_seconds | 240.707 | core*s | 越小越好 |
| q20/cores | 10.05 | cores | 仅展示 |
| q20/events | 10000000 | events | 仅展示 |
| q20/throughput | 417340.0 | events/s | 越大越好 |
| q20/throughput_per_core | 41540.0 | events/s/core | 越大越好 |
| q20/time | 23.961 | s | 越小越好 |

#### q21

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q21/core_seconds | 82.49 | core*s | 越小越好 |
| q21/cores | 10.52 | cores | 仅展示 |
| q21/events | 10000000 | events | 仅展示 |
| q21/throughput | 1280000.0 | events/s | 越大越好 |
| q21/throughput_per_core | 121230.0 | events/s/core | 越大越好 |
| q21/time | 7.842 | s | 越小越好 |

#### q22

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q22/core_seconds | 71.403 | core*s | 越小越好 |
| q22/cores | 11.11 | cores | 仅展示 |
| q22/events | 10000000 | events | 仅展示 |
| q22/throughput | 1560000.0 | events/s | 越大越好 |
| q22/throughput_per_core | 140050.0 | events/s/core | 越大越好 |
| q22/time | 6.424 | s | 越小越好 |

#### q23

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| q23/core_seconds | 5714.069 | core*s | 越小越好 |
| q23/cores | 2.48 | cores | 仅展示 |
| q23/events | 10000000 | events | 仅展示 |
| q23/throughput | 4350.0 | events/s | 越大越好 |
| q23/throughput_per_core | 1750.0 | events/s/core | 越大越好 |
| q23/time | 2300.0 | s | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
