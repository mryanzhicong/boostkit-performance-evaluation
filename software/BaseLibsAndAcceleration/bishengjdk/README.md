# 毕昇 JDK 21 性能测试

本用例从毕昇 JDK 21.0.9 GA 源码构建 JDK，性能测试运行该源码自带的
`FloatingScalarVectorAbsDiff` JMH 微基准，报告四个方法的平均耗时
（`ns/op`，越低越好）。测试不绑核或绑定 NUMA 内存。

软件入口为 `bishengjdk_test.sh`；Framework 通过 `case.yaml` 分别调用构建、启动、测试和停止脚本。直接执行入口脚本也使用这些阶段函数。

正式与开发工作流提供 `base`、`optimized` 下拉选项，默认 `base`。基础版调用
`scripts/builders/base.sh` 完整构建；调优版入口位于
`scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建阶段明确失败，
不会退回基础版。启动、测试和停止阶段共用 `scripts/stages/` 下的脚本。
`scripts/common.sh` 提供阶段间一致的私有路径约定，结果解析位于 `scripts/results/`。

## 文件、来源和目录

脚本优先读取 `/home/runner/software/bishengjdk/` 的离线包；没有时下载。
所有解包、构建和测试文件位于本次任务的私有 `${PERF_WORK_DIR}`，不会安装到系统 JDK。

| 用途 | 离线文件 | 网络来源 | 本次任务内的位置 |
|---|---|---|---|
| 毕昇 JDK 源码 | `bishengjdk-21-jdk-21.0.9-ga-b011.tar.gz` | `https://github.com/openeuler-mirror/bishengjdk-21/archive/refs/tags/jdk-21.0.9-ga-b011.tar.gz` | `bishengjdk-source/` |
| Boot JDK，x86_64 | `OpenJDK21U-jdk_x64_linux_hotspot_21.0.9_10.tar.gz` | `https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.9%2B10/` | `boot-jdk/` |
| Boot JDK，aarch64 | `OpenJDK21U-jdk_aarch64_linux_hotspot_21.0.9_10.tar.gz` | 同上 | `boot-jdk/` |
| JMH 1.37 及依赖（共四个 JAR） | 无单独离线包 | `make/devkit/createJMHBundle.sh` 从 Maven 仓库下载 | `bishengjdk-source/build/jmh/jars/` |

源码的主仓库为 [openEuler/bishengjdk-21](https://gitee.com/openeuler/bishengjdk-21)，
下载地址是它的 GitHub 镜像，固定标签为 `jdk-21.0.9-ga-b011`。
Boot JDK 只用于编译，测试使用本次源码构建的 JDK。
如已有解压后的 Boot JDK，可通过 `BISHENGJDK_BOOT_JDK_HOME` 指向其根目录；
脚本检查 `java`、`javac` 和版本 `21.0.9`。

源码和 Boot JDK 下载后分别记录 SHA-256 或校验实际版本。
JMH 下载脚本的 Maven 地址可用 `BISHENGJDK_MAVEN_MIRROR` 指定；默认是
`https://repo.maven.apache.org/maven2`。四个 JAR 必须全部存在且非空。

## 构建

脚本先通过 `dnf` 补齐缺少的 JDK 构建依赖，包括 ALSA、CUPS、字体和 X11
开发头文件；不使用第三方 RPM 仓库。然后在源码根目录执行：

```bash
cd "${PERF_WORK_DIR}/bishengjdk-source"
sh make/devkit/createJMHBundle.sh
bash configure \
  --with-boot-jdk="${PERF_WORK_DIR}/boot-jdk" \
  --with-jmh=build/jmh/jars \
  --with-debug-level=release \
  --with-jvm-variants=server \
  --prefix="${PERF_WORK_DIR}/jdk" \
  --disable-warnings-as-errors \
  --disable-precompiled-headers
make images
```

构建配置为 `build/linux-x86_64-server-release/` 或
`build/linux-aarch64-server-release/`。生成的 `images/jdk` 保留在构建树内，
`${PERF_WORK_DIR}/jdk` 是指向它的链接，因此后续 `make test` 仍能找到 JDK image。
脚本通过 `jdk/bin/java -version` 验证实际源码构建版本为 `21.0.9-internal`。

## 测试

源码中必须存在
`test/micro/org/openjdk/bench/vm/compiler/FloatingScalarVectorAbsDiff.java`。
脚本先将上游的 `FloatingScalarVectorAbsDiff.java` 原样复制到本次任务的
`${PERF_WORK_DIR}/jmh-source/org/openjdk/bench/vm/compiler/`。这只是 JMH
编译输入的私有副本，不修改上游源码或被测 JDK。随后在源码根目录执行；
`CONF` 按实际架构取对应的构建配置名：

```bash
cd "${PERF_WORK_DIR}/bishengjdk-source"
make test CONF="${CONF}" \
  MICROBENCHMARK_SRC="${PERF_WORK_DIR}/jmh-source" \
  TEST="micro:org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff" \
  MICRO="FORK=3;WARMUP_ITER=4;WARMUP_TIME=2;ITER=4;TIME=2;RESULTS_FORMAT=json;OPTIONS=-t 1 -p count=1024"
```

每个方法使用 1 个 JMH 工作线程、3 个 fork；每个 fork 预热 4 次、测量 4 次，
每次 2 秒。四个方法为：

| 方法 | 数据类型 | 计算形式 |
|---|---|---|
| `testVectorAbsDiffFloat` | float | 数组循环 |
| `testVectorAbsDiffDouble` | double | 数组循环 |
| `testScalarAbsDiffFloat` | float | 标量依赖链 |
| `testScalarAbsDiffDouble` | double | 标量依赖链 |

脚本不执行 `numactl`，不设置 `CPU_SET` 或 `NUMA_NODE`。两种架构使用相同的
JMH 参数和完整方法名对齐，但 CPU 调度由各自系统决定。

## 指标和输出

从 JMH 原始 JSON 中逐项读取 `primaryMetric.score`。四项结果必须齐全，
且均为 `AverageTime`、`ns/op`、`count=1024`，否则测试失败。

| 输出 | 内容 |
|---|---|
| `jmh-output.log` | `make test` 的原始控制台输出。 |
| `jmh-result.json` | JMH 原始 JSON 数组，保留 Score、误差和运行参数；由测试脚本逐项校验。 |
| `benchmark_bishengjdk.json` | 四项规范化指标及实际测试命令。 |

## 独立执行

```bash
bash software/Toolchain/bishengjdk/bishengjdk_test.sh --version 21.0.9 --variant base
```

可用 `--results-dir <目录>` 指定持久结果目录，或用 `--keep-workdir` 保留构建树。独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`；不指定时调优版结果位于该版本下的 `optimized/` 子目录。目前调优版只验证入口与明确失败行为，不执行性能测试；正式工作流中调优版归档到 `Toolchain/bishengjdk/21.0.9/optimized/<时间戳_Run ID>/`，且不会更新基础版的 `baseline.json`。构建阶段保存 `build_variant.json` 以标识实际选择。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`43261442723-1`（结果目录时间 2026-11-13 04:16:04 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43261442723（attempt 1）
- 版本记录时间：`2026-11-12T20:11:32Z`
- 版本：请求 `21.0.9` / 实际 `21.0.9`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：JMH 1.37
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/bishengjdk/21.0.9/2026-11-13-04-16-04_43261442723-1/aarch64/normalized_result.json）

指标总数：4 项（全部列出，无截断）

#### 其他指标

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testScalarAbsDiffDouble | 1619.373740390983 | ns/op | 越小越好 |
| org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testScalarAbsDiffFloat | 1593.9571054113842 | ns/op | 越小越好 |
| org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testVectorAbsDiffDouble | 166.2937573242744 | ns/op | 越小越好 |
| org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testVectorAbsDiffFloat | 90.69546714358528 | ns/op | 越小越好 |


### x86_64 · base 变体

- 运行：`43261442723-1`（结果目录时间 2026-11-13 04:16:04 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43261442723（attempt 1）
- 版本记录时间：`2026-11-12T20:11:20Z`
- 版本：请求 `21.0.9` / 实际 `21.0.9`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：JMH 1.37
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/bishengjdk/21.0.9/2026-11-13-04-16-04_43261442723-1/x86_64/normalized_result.json）

指标总数：4 项（全部列出，无截断）

#### 其他指标

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testScalarAbsDiffDouble | 2220.6610403956824 | ns/op | 越小越好 |
| org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testScalarAbsDiffFloat | 2192.7669959700042 | ns/op | 越小越好 |
| org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testVectorAbsDiffDouble | 167.41023232445755 | ns/op | 越小越好 |
| org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testVectorAbsDiffFloat | 91.41739177664522 | ns/op | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

