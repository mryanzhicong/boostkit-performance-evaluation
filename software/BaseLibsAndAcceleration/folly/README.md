# Folly 2022.11.14.00 性能测试

本用例在 x86_64 和 aarch64 上分别构建上游原版 Folly，并用私有
`AccLibBenchmark/fbthrift_folly_benchmark` 的 `press_server`、`press_client`
做单机 RPC 性能对比。测试工具测量的是由 Folly、Fizz、Wangle、fbthrift
共同实现的 RPC 链路，**不是 Folly 单个函数的微基准**。软件入口为
`folly_test.sh`；Framework 通过 `case.yaml` 分别调用构建、启动、测试和停止
脚本，直接执行入口脚本也使用这些阶段函数。

正式与开发工作流提供 `base`、`optimized` 下拉选项，默认 `base`。基础版调用
`scripts/builders/base.sh` 构建上游原版 Folly 栈与 AccLibBenchmark；调优版
入口位于 `scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建
阶段明确失败，不会退回基础版。启动、测试和停止阶段共用 `scripts/stages/`
下的脚本；`scripts/common.sh` 提供阶段间一致的私有路径与服务路径派生，
栈构建辅助脚本在 `scripts/build_acclib_stack.sh` 与 `scripts/prepare_acclib.py`，
RPC 矩阵执行与结果解析位于 `scripts/results/`。

## 测试工具与源码

两台 Runner 均须事先将私有仓库放在
`/home/runner/software/folly/AccLibBenchmark`。脚本只读取其中的
`fbthrift_folly_benchmark/` 和 `fb_folly_autobuild/run.py`，不要求 Runner
访问私有 Git 仓库，也不将私有源码提交到当前项目。原目录不会被修改。

| 组件 | 源码与版本 |
|---|---|
| Folly | `https://github.com/facebook/folly.git`，`v2022.11.14.00` |
| Fizz | `https://github.com/facebookincubator/fizz.git`，同日期标签 |
| Wangle | `https://github.com/facebook/wangle.git`，同日期标签 |
| fbthrift | `https://github.com/facebook/fbthrift.git`，同日期标签 |
| 测试工具 | Runner 本地 `AccLibBenchmark/fbthrift_folly_benchmark`，保留本地源码 SHA-256 |

所有源码、构建树和安装前缀都在本次任务的
`/home/runner/boostkit-perf/folly/<版本>/<架构>/<run-id>/` 下。系统缺少的编译工具
和开发包通过 `dnf` 安装；不会将上述四个库安装到系统目录。

## 构建

`build` 阶段按 Folly → Fizz → Wangle → fbthrift 的顺序构建并安装，每步使用
`Release`、共享库和任务私有 `CMAKE_INSTALL_PREFIX`。实际命令及完整输出保存在
`command-build.log`；关键命令形式为：

```bash
cmake -S "$WORK/folly-source" -B "$WORK/folly-build" \
  -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTS=OFF -DBUILD_BENCHMARKS=OFF \
  -DCMAKE_LIBRARY_ARCHITECTURE="$(gcc -dumpmachine)" \
  -DCMAKE_INSTALL_PREFIX="$WORK/install/folly"
cmake --build "$WORK/folly-build" --parallel "$(nproc)" # 脚本最多使用 32 路并行
cmake --install "$WORK/folly-build"

# Fizz、Wangle、fbthrift 也分别 cmake 配置、构建、安装到 $WORK/install/<组件>。
# 通过 CMAKE_PREFIX_PATH 关联刚安装的上游库。
```

Folly 此版本在 CMake 未识别出目标架构时默认启用 x86 SSE 源文件；显式传入
GCC 的目标架构可让 aarch64 构建跳过这些文件，无需修改上游源码。

然后将测试工程复制到 `$WORK/fbthrift_folly_benchmark`，用本次构建的
`$WORK/install/fbthrift/bin/thrift1 --gen mstch_cpp2 press.thrift` 生成协议代码，
再执行：

```bash
cmake -S "$WORK/fbthrift_folly_benchmark" \
  -B "$WORK/fbthrift_folly_benchmark/build" \
  -DCMAKE_PREFIX_PATH="$WORK/install/fbthrift:$WORK/install/wangle:$WORK/install/fizz:$WORK/install/folly"
cmake --build "$WORK/fbthrift_folly_benchmark/build" --parallel 32 \
  --target press_server press_client
```

测试工具原源码调用了定制 Folly 的 `IOBuf` 内存池接口，以及定制 RPC
的 io_uring 接口。脚本**仅在复制到本次工作目录的测试工具**中移除这些
接口调用，并规范化其中的 NUL 字符字面量；兼容修改记录在
`$WORK/acclib-compatibility.json`。四个上游库源码及 Runner 上的私有仓库原件
均不修改。两架构执行相同的兼容处理，测试时都使用 `--use_io_uring=false`。

## 测试与指标

`start` 阶段在本机 `127.0.0.1` 启动 `press_server`，设置 40 个 I/O 线程、
40 个 CPU 线程；`stop` 阶段关闭服务端。`test` 阶段读取原始
`AccLibBenchmark/fb_folly_autobuild/run.py` 中的 `DATA_SETUPS`、`CONN_SETUPS`、
`QD_SETUPS` 和固定客户端参数，逐项运行 `press_client`。唯一的运行环境替换是
本地可执行文件路径、`127.0.0.1`/本次端口、取消 NUMA 绑定，并在两架构关闭
`io_uring`。测试不绑核、不启用定制优化。

当前仓库的原始 `run.py` 实际定义 **14 种数据设置 × 4 种连接设置 × 2 种队列深度
= 112 个场景**；每个场景 90 秒，场景间隔 5 秒，纯测试约 2 小时 57 分钟，
另加源码构建时间。脚本不接受缺失字段、无成功请求或客户端非零退出；
出现 RPC 失败时保留该场景，并记录成功率和失败请求数。

每个场景从原始 `press_client` 输出保留八项指标，按数据设置分组展示：

| 指标 | 单位 | 方向 |
|---|---|---|
| Throughput | MB/s | 越大越好 |
| QPS | ops/s | 越大越好 |
| 成功率 | % | 越大越好 |
| 失败请求数 | requests | 参考值，不计算相对性能 |
| 平均延迟 | µs | 越小越好 |
| P99 延迟 | µs | 越小越好 |
| 客户端 CPU 使用率 | % | 参考值，不计算相对性能 |
| 服务端 CPU 使用率 | % | 参考值，不计算相对性能 |

完整客户端输出、实际命令及服务器输出分别保存在 `press_client_raw/`、
`press_client_raw/commands.json`、`press_server.log`；结构化结果是
`benchmark_folly.json`。每个指标名包含数据类型、payload 大小、CPU/I/O 线程数、
连接数和队列深度，确保跨架构只对齐参数完全相同的场景。

独立运行：

```bash
bash software/HPC/folly/folly_test.sh \
  --version 2022.11.14.00 \
  --variant base \
  --results-dir /home/runner/folly-results
```

独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`；不指定时调优版
结果位于该版本下的 `optimized/` 子目录。目前调优版只验证入口与明确失败行为，
不执行性能测试；正式工作流中调优版归档到
`HPC/folly/2022.11.14.00/optimized/<时间戳_Run ID>/`，且不会更新基础版的
`baseline.json`。构建阶段保存 `build_variant.json` 以标识实际选择。

`stop` 阶段停止本次任务私有的 `press_server`；独立运行默认清理自身创建的
私有工作目录，排查问题时可使用 `--keep-workdir`。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`43309743549-1`（结果目录时间 2026-11-13 08:52:04 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43309743549（attempt 1）
- 版本记录时间：`2026-11-12T21:43:58Z`
- 版本：请求 `2022.11.14.00` / 实际 `2022.11.14.00`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：AccLibBenchmark unknown、fbthrift 2022.11.14.00
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/folly/2022.11.14.00/2026-11-13-08-52-04_43309743549-1/aarch64/normalized_result.json）

指标总数：896 项（全部列出，无截断）

#### binary payload

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 150.32 | % | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 4289.68 | us | 越小越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 6071.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 117938.19 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 229.81 | % | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 28.79 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 151.2 | % | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 10249.47 | us | 越小越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 17073.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 122695.8 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 234.65 | % | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 29.96 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1574.1 | % | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 11463.08 | us | 越小越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 77332.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 436484.14 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2914.22 | % | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 106.56 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1676.46 | % | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 31975.09 | us | 越小越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 34520.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 391023.78 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 1936.33 | % | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 95.46 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 632.96 | % | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 63821.67 | us | 越小越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 120249.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 162173.67 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 1469.92 | % | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 39.59 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1335.19 | % | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 75445.07 | us | 越小越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 131270.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 344149.38 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3254.23 | % | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 84.02 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 954.0 | % | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 71115.86 | us | 越小越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 120511.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 145351.33 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 1399.56 | % | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 35.49 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2560.75 | % | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 71316.39 | us | 越小越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 133407.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 352950.63 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3142.42 | % | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 86.17 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 141.1 | % | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 5267.73 | us | 越小越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 13752.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 95918.41 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 368.13 | % | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 93.67 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 151.64 | % | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 23626.86 | us | 越小越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 38401.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 53219.31 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 184.66 | % | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 51.97 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1668.89 | % | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 2 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 13454.3 | us | 越小越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 14757.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 371846.01 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1794.43 | % | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 99.99999402381087 | % | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 363.13 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1643.55 | % | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 32694.67 | us | 越小越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 86854.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 391251.41 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 2025.69 | % | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 382.08 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 653.47 | % | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 64158.37 | us | 越小越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 120412.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 161050.29 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 1468.26 | % | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 157.28 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1501.1 | % | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 70209.86 | us | 越小越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 132928.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 367051.93 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3320.34 | % | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 358.45 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 875.73 | % | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 745 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 72155.66 | us | 越小越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 120197.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 142981.79 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 1284.56 | % | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 99.99421094208098 | % | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 139.63 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 1921.25 | % | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 84999.49 | us | 越小越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 131441.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 304620.9 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 2835.15 | % | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 297.48 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 140.08 | % | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 8180.34 | us | 越小越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 14032.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 61133.59 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 238.69 | % | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 238.8 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 141.23 | % | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 20691.27 | us | 越小越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 29256.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 60419.68 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 205.87 | % | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 236.01 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1750.4 | % | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 13491.45 | us | 越小越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 15531.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 370595.86 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1939.55 | % | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 1447.64 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1022.18 | % | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 36999.49 | us | 越小越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 126466.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 337955.63 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 3099.93 | % | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 1320.14 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 1088.7 | % | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 40044.51 | us | 越小越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 123020.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 249879.64 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 2266.53 | % | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 976.09 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 2042.22 | % | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 59521.88 | us | 越小越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 142232.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 420118.26 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3911.14 | % | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 1641.09 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1879.56 | % | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 40484.81 | us | 越小越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 120640.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 247391.59 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2212.07 | % | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 966.37 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2789.16 | % | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 68022.73 | us | 越小越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 132270.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 367552.82 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3286.04 | % | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 1435.75 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 139.94 | % | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 7373.38 | us | 越小越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 14313.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 67822.29 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 246.58 | % | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 529.86 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 138.57 | % | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 14794.63 | us | 越小越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 30370.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 84498.5 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 299.35 | % | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 660.14 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1760.7 | % | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 12441.24 | us | 越小越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 16550.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 401888.73 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2147.42 | % | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 3139.76 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1509.19 | % | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 29132.31 | us | 越小越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 111941.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 429108.89 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 3749.4 | % | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 3352.41 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 1025.0 | % | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 40810.43 | us | 越小越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 122682.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 245223.28 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 2221.96 | % | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 1915.81 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 2486.66 | % | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 54419.97 | us | 越小越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 143542.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 459596.63 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 4324.36 | % | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 3590.6 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 2012.02 | % | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 41080.26 | us | 越小越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 121163.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 243915.04 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2228.54 | % | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 1905.59 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2602.09 | % | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 73898.88 | us | 越小越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 132694.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 338222.82 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3221.83 | % | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 2642.37 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 129.95 | % | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 8897.77 | us | 越小越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 16571.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 56204.13 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 212.02 | % | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 878.19 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 128.33 | % | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 19237.46 | us | 越小越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 36598.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 64985.51 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 255.54 | % | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 1015.4 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1626.26 | % | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 11752.26 | us | 越小越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 22760.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 425445.12 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2948.65 | % | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 6647.58 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1477.67 | % | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 28614.45 | us | 越小越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 104064.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 436875.64 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 3411.19 | % | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 6826.18 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 1495.52 | % | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 36825.61 | us | 越小越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 122940.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 271572.93 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 2529.44 | % | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 4243.33 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 2692.27 | % | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 53667.57 | us | 越小越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 141334.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 465805.41 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 4557.45 | % | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 7278.21 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 2060.81 | % | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 41895.35 | us | 越小越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 122937.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 238769.22 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2232.58 | % | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 3730.77 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2964.92 | % | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 68483.21 | us | 越小越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 130601.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 364908.74 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3226.73 | % | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 5701.7 | MB/s | 越大越好 |

#### double

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 143.4 | % | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 5349.66 | us | 越小越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 13667.0 | us | 越小越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 94293.24 | ops/s | 越大越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 330.69 | % | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 46.04 | MB/s | 越大越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 146.68 | % | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 15764.48 | us | 越小越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 35590.0 | us | 越小越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 79628.22 | ops/s | 越大越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 258.16 | % | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 38.88 | MB/s | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1699.37 | % | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 11541.0 | us | 越小越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 15110.0 | us | 越小越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 433582.71 | ops/s | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2886.88 | % | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 211.71 | MB/s | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1684.89 | % | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 28954.28 | us | 越小越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 36915.0 | us | 越小越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 431851.78 | ops/s | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 2979.51 | % | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 210.87 | MB/s | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 613.06 | % | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 498 | requests | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 65243.4 | us | 越小越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 120321.0 | us | 越小越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 158829.62 | ops/s | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 1464.24 | % | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 99.99651630439497 | % | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 77.55 | MB/s | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1159.9 | % | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 79591.17 | us | 越小越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 131553.0 | us | 越小越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 325970.67 | ops/s | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3052.86 | % | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 159.17 | MB/s | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 871.37 | % | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 249 | requests | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 72337.79 | us | 越小越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 120218.0 | us | 越小越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 143264.83 | ops/s | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 1343.56 | % | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 99.99806888182208 | % | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 69.95 | MB/s | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 1798.06 | % | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 334 | requests | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 84029.68 | us | 越小越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 130676.0 | us | 越小越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 302639.69 | ops/s | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 2753.27 | % | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 99.99877376770446 | % | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 147.77 | MB/s | 越大越好 |

#### i32 int

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 145.49 | % | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 6722.53 | us | 越小越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 13853.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 75212.51 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 272.77 | % | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 146.9 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 145.01 | % | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 15806.67 | us | 越小越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 35569.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 79394.82 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 287.35 | % | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 155.07 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1690.94 | % | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 12655.54 | us | 越小越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 15490.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 395312.59 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2227.13 | % | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 772.09 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1686.9 | % | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 32877.14 | us | 越小越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 36990.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 380382.96 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 1977.77 | % | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 742.94 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 761.36 | % | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 60425.13 | us | 越小越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 120421.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 171055.28 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 1610.15 | % | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 334.09 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1595.01 | % | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 67652.76 | us | 越小越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 133896.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 374674.62 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3539.59 | % | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 731.79 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 976.46 | % | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 68376.08 | us | 越小越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 119834.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 151699.86 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 1358.24 | % | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 296.29 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2292.29 | % | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 78094.21 | us | 越小越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 131858.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 332809.64 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3101.5 | % | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 650.02 | MB/s | 越大越好 |

#### i64 long

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 144.46 | % | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 5109.14 | us | 越小越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 7913.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 98684.7 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 374.36 | % | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 96.37 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 145.9 | % | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 12920.81 | us | 越小越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 30753.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 97205.7 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 366.65 | % | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 94.93 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1619.08 | % | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 12660.8 | us | 越小越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 16055.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 395124.24 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2411.35 | % | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 385.86 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 907.47 | % | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 39716.87 | us | 越小越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 121042.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 314890.8 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 2821.83 | % | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 307.51 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 592.01 | % | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 65192.71 | us | 越小越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 120229.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 156378.62 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 1457.14 | % | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 152.71 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1138.33 | % | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 77457.11 | us | 越小越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 131331.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 334316.21 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3109.69 | % | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 326.48 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 895.21 | % | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 249 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 71159.48 | us | 越小越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 119863.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 145221.34 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 1353.92 | % | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 99.99809489853612 | % | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 141.82 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 1967.58 | % | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 624 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 82648.93 | us | 越小越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 131393.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 313631.26 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 2970.67 | % | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 99.99778938484567 | % | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 306.28 | MB/s | 越大越好 |

#### list<i32>

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 141.33 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 8331.14 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 14425.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 60023.57 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 220.94 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 234.47 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 144.92 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 23183.07 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 29573.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 53927.08 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 177.72 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 210.65 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1615.88 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 12303.16 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 18403.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 406399.83 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2970.64 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 1587.5 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1460.43 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 29874.39 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 113779.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 418701.87 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 3420.87 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 1635.55 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 1152.82 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 37196.06 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 121451.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 268948.42 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 2336.08 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 1050.58 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1842.95 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 63163.58 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 140168.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 395735.87 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3636.4 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 1545.84 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1722.57 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 43619.76 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 123219.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 229444.31 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2017.62 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 896.27 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2539.33 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 73239.33 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 133002.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 341450.08 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3243.23 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 1333.79 | MB/s | 越大越好 |

#### list<i64>

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 145.31 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 6412.16 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 14034.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 78747.8 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 306.86 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 153.8 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 144.92 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 14086.85 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 32882.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 89150.69 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 329.58 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 174.12 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1687.89 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 11592.73 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 16714.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 431611.86 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2599.08 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 842.99 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1510.76 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 27020.59 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 113686.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 462802.94 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 3313.53 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 903.91 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 1408.2 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 248 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 39393.14 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 118961.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 263105.2 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 2524.71 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 99.99895269014206 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 513.88 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1631.06 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 67485.31 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 133561.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 379247.98 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3586.81 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 740.72 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1000.26 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 68847.22 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 120224.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 150724.77 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 1422.79 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 294.38 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2285.24 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 78436.63 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 133860.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 329500.11 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3196.19 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 643.55 | MB/s | 越大越好 |

#### list<string>

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 126.22 | % | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 9103.32 | us | 越小越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 16822.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 54937.89 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 233.08 | % | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 858.4 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 127.63 | % | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 21884.43 | us | 越小越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 39013.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 57130.82 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 236.75 | % | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 892.67 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1753.58 | % | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 13566.36 | us | 越小越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 18573.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 368568.22 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2047.29 | % | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 5758.88 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1711.64 | % | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 34906.75 | us | 越小越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 45059.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 358148.13 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 1936.4 | % | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 5596.06 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 1437.81 | % | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 38319.81 | us | 越小越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 124036.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 261100.57 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 2477.23 | % | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 4079.7 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 2766.75 | % | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 54210.43 | us | 越小越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 144262.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 461301.7 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 4541.8 | % | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 7207.84 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1860.35 | % | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 40616.16 | us | 越小越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 122775.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 246607.16 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2363.91 | % | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 3853.24 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2432.85 | % | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 73923.9 | us | 越小越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 132361.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 338126.31 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3250.63 | % | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 5283.22 | MB/s | 越大越好 |

#### map<string, i64>

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 138.31 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 7152.72 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 13848.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 69908.77 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 290.81 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 273.08 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 141.03 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 18088.22 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 28946.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 69118.16 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 293.19 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 269.99 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1529.23 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 12621.23 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 95271.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 396153.91 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2837.11 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 1547.48 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1420.64 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 28786.08 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 116517.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 434510.02 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 3571.03 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 1697.3 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 1523.01 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 34232.41 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 122849.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 292330.61 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 2677.82 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 1141.92 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1973.92 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 61349.83 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 142318.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 407634.53 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3834.93 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 1592.32 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1829.56 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 42390.23 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 122070.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 236442.08 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2195.64 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 923.6 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2501.48 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 73005.22 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 132502.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 342551.66 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3263.76 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 1338.09 | MB/s | 越大越好 |

#### set<string>

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 128.1 | % | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 8541.76 | us | 越小越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 16141.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 58546.18 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 240.27 | % | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 914.78 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 130.75 | % | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 22810.64 | us | 越小越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 37800.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 54809.84 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 207.48 | % | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 856.4 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1777.49 | % | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 14039.13 | us | 越小越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 18645.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 356153.36 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1733.93 | % | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 5564.9 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1695.16 | % | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 29873.5 | us | 越小越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 46642.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 418471.23 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 2453.93 | % | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 6538.61 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 1389.08 | % | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 36986.26 | us | 越小越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 123184.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 270577.87 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 2553.73 | % | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 4227.78 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1794.76 | % | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 62736.44 | us | 越小越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 138383.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 398813.42 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3823.76 | % | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 6231.46 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1889.34 | % | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 44767.19 | us | 越小越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 123459.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 223705.42 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2174.56 | % | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 3495.4 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2727.21 | % | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 74063.37 | us | 越小越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 133190.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 337604.83 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3323.48 | % | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 5275.08 | MB/s | 越大越好 |

#### string

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 130.25 | % | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 7545.01 | us | 越小越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 14664.0 | us | 越小越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 66278.43 | ops/s | 越大越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 239.99 | % | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 517.8 | MB/s | 越大越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 137.88 | % | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 15324.02 | us | 越小越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 29211.0 | us | 越小越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 81577.27 | ops/s | 越大越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 238.33 | % | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 637.32 | MB/s | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1777.65 | % | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 13886.32 | us | 越小越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 16118.0 | us | 越小越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 360050.78 | ops/s | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1845.71 | % | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 2812.9 | MB/s | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1451.35 | % | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 29621.2 | us | 越小越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 109591.0 | us | 越小越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 422018.58 | ops/s | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 3597.31 | % | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 3297.02 | MB/s | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 1328.32 | % | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 37977.54 | us | 越小越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 123286.0 | us | 越小越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 263347.0 | ops/s | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 2434.34 | % | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 2057.4 | MB/s | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1910.49 | % | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 62019.57 | us | 越小越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 141329.0 | us | 越小越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 403311.42 | ops/s | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3804.28 | % | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 3150.87 | MB/s | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1655.74 | % | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 42910.75 | us | 越小越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 122554.0 | us | 越小越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 233144.32 | ops/s | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2174.86 | % | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 1821.44 | MB/s | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2689.62 | % | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 72703.23 | us | 越小越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 132727.0 | us | 越小越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 344055.82 | ops/s | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3338.59 | % | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 2687.94 | MB/s | 越大越好 |


### x86_64 · base 变体

- 运行：`43309743549-1`（结果目录时间 2026-11-13 08:52:04 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43309743549（attempt 1）
- 版本记录时间：`2026-11-12T21:43:46Z`
- 版本：请求 `2022.11.14.00` / 实际 `2022.11.14.00`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：AccLibBenchmark unknown、fbthrift 2022.11.14.00
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/folly/2022.11.14.00/2026-11-13-08-52-04_43309743549-1/x86_64/normalized_result.json）

指标总数：896 项（全部列出，无截断）

#### binary payload

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 138.94 | % | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 4076.1 | us | 越小越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 5772.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 124165.9 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 314.88 | % | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 30.31 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 145.42 | % | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 10451.86 | us | 越小越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 17400.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 120310.72 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 284.94 | % | 仅展示 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 29.37 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1659.57 | % | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 7535.39 | us | 越小越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 9821.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 663927.44 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 4880.21 | % | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 162.09 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1620.5 | % | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 1 | requests | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 19117.14 | us | 越小越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 23710.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 654033.31 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 4919.79 | % | 仅展示 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 99.9999983011399 | % | 越大越好 |
| binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 159.68 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 766.99 | % | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 254 | requests | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 42736.58 | us | 越小越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 117209.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 237270.18 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 1407.02 | % | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 99.9988105590513 | % | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 57.93 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1795.26 | % | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 45986.63 | us | 越小越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 126529.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 556092.82 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3303.11 | % | 仅展示 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 135.76 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1499.36 | % | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 43419.46 | us | 越小越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 117988.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 238116.06 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 1376.04 | % | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 58.13 | MB/s | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2741.74 | % | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 56189.6 | us | 越小越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 129208.0 | us | 越小越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 461012.41 | ops/s | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 2783.35 | % | 仅展示 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 112.55 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 143.53 | % | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 5613.91 | us | 越小越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 7794.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 90593.28 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 259.9 | % | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 88.47 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 146.09 | % | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 12019.79 | us | 越小越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 24206.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 104852.76 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 277.88 | % | 仅展示 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 102.4 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1649.0 | % | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 7817.74 | us | 越小越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 10038.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 640037.19 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 3330.88 | % | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 625.04 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1599.34 | % | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 18296.44 | us | 越小越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 24687.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 683424.23 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 3929.49 | % | 仅展示 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 667.41 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 556.67 | % | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 249 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 52178.53 | us | 越小越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 116484.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 199376.57 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 1113.92 | % | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 99.99861236035831 | % | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 194.7 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1281.67 | % | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 57538.71 | us | 越小越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 125242.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 449006.26 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 2543.46 | % | 仅展示 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 438.48 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1833.01 | % | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 35170.47 | us | 越小越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 117232.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 292736.46 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 1508.36 | % | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 285.88 | MB/s | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2863.83 | % | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 51548.06 | us | 越小越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 127248.0 | us | 越小越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 496405.46 | ops/s | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 2833.62 | % | 仅展示 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 484.77 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 134.53 | % | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 6102.93 | us | 越小越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 9874.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 81928.87 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 237.91 | % | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 320.03 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 140.35 | % | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 16548.56 | us | 越小越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 21832.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 75546.66 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 207.55 | % | 仅展示 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 295.1 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1733.53 | % | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 8594.62 | us | 越小越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 10642.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 581709.89 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1872.57 | % | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 2272.3 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1740.02 | % | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 20252.41 | us | 越小越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 25061.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 617181.81 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 2242.87 | % | 仅展示 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 2410.87 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 2156.13 | % | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 18190.44 | us | 越小越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 112774.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 549819.16 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 3410.25 | % | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 2147.73 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 2040.65 | % | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 43411.81 | us | 越小越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 130365.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 575750.97 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3436.02 | % | 仅展示 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 2249.03 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 3857.1 | % | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 20660.55 | us | 越小越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 116606.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 484416.76 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2862.26 | % | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 1892.25 | MB/s | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 3320.97 | % | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 45873.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 128222.0 | us | 越小越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 544978.6 | ops/s | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3158.78 | % | 仅展示 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 2128.82 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 135.04 | % | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 6871.81 | us | 越小越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 10992.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 72776.12 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 253.53 | % | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 568.56 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 128.03 | % | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 17974.44 | us | 越小越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 23830.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 69554.38 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 199.42 | % | 仅展示 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 543.39 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1747.35 | % | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 9708.15 | us | 越小越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 11931.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 515012.24 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1625.52 | % | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 4023.53 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1568.6 | % | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 25048.51 | us | 越小越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 74114.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 499092.44 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 2616.32 | % | 仅展示 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 3899.16 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 2657.41 | % | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 16639.54 | us | 越小越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 70161.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 600984.92 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 4995.07 | % | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 4695.19 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1794.94 | % | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 52660.93 | us | 越小越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 164821.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 474985.06 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 4019.7 | % | 仅展示 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 3710.82 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 4116.5 | % | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 20497.17 | us | 越小越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 115219.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 487796.86 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 3430.3 | % | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 3810.91 | MB/s | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 3491.64 | % | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 49626.4 | us | 越小越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 129384.0 | us | 越小越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 503953.77 | ops/s | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3389.2 | % | 仅展示 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 3937.14 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 133.07 | % | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 8647.15 | us | 越小越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 13780.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 57826.53 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 229.22 | % | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 903.54 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 146.11 | % | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 23133.21 | us | 越小越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 34846.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 54039.36 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 183.51 | % | 仅展示 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 844.36 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1797.75 | % | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 11460.81 | us | 越小越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 15525.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 436241.8 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1645.32 | % | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 6816.28 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1790.51 | % | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 28856.3 | us | 越小越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 37130.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 433210.18 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 1683.72 | % | 仅展示 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 6768.91 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 2927.77 | % | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 18739.96 | us | 越小越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 52630.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 533677.81 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 3173.97 | % | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 8338.72 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 3252.43 | % | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 36466.19 | us | 越小越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 110318.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 685929.93 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 5596.58 | % | 仅展示 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 10717.66 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 4512.34 | % | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 19115.06 | us | 越小越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 113599.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 523730.82 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 3996.3 | % | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 8183.29 | MB/s | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 3983.36 | % | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 46439.01 | us | 越小越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 136853.0 | us | 越小越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 538759.86 | ops/s | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 4426.99 | % | 仅展示 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 8418.12 | MB/s | 越大越好 |

#### double

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 139.74 | % | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 5006.7 | us | 越小越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 8372.0 | us | 越小越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 101027.47 | ops/s | 越大越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 228.05 | % | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 49.33 | MB/s | 越大越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 145.57 | % | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 11577.85 | us | 越小越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 23254.0 | us | 越小越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 108539.64 | ops/s | 越大越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 229.09 | % | 仅展示 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 53.0 | MB/s | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 799.18 | % | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 14787.59 | us | 越小越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 34517.0 | us | 越小越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 341607.07 | ops/s | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 4147.31 | % | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 166.8 | MB/s | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 645.67 | % | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 63 | requests | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 49179.87 | us | 越小越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 96304.0 | us | 越小越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 256816.84 | ops/s | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 4414.94 | % | 仅展示 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 99.99972743295186 | % | 越大越好 |
| double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 125.4 | MB/s | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 824.37 | % | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 39198.29 | us | 越小越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 81623.0 | us | 越小越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 257223.5 | ops/s | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 4392.4 | % | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 125.6 | MB/s | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 850.35 | % | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 95062.28 | us | 越小越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 193300.0 | us | 越小越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 265851.76 | ops/s | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 4443.43 | % | 仅展示 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 129.81 | MB/s | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1739.57 | % | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 39044.18 | us | 越小越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 117412.0 | us | 越小越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 264546.34 | ops/s | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 1833.04 | % | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 129.17 | MB/s | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2542.9 | % | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 53725.32 | us | 越小越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 140364.0 | us | 越小越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 469212.09 | ops/s | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 2971.38 | % | 仅展示 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 229.11 | MB/s | 越大越好 |

#### i32 int

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 139.81 | % | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 4402.01 | us | 越小越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 6297.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 115081.68 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 264.01 | % | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 224.77 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 146.81 | % | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 10466.62 | us | 越小越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 17319.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 120208.77 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 256.83 | % | 仅展示 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 234.78 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1700.67 | % | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 8637.44 | us | 越小越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 13607.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 579208.3 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1862.09 | % | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 1131.27 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1083.89 | % | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 107 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 31399.97 | us | 越小越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 95561.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 402287.72 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 3649.39 | % | 仅展示 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 99.99970446888888 | % | 越大越好 |
| i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 785.72 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 517.78 | % | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 54501.9 | us | 越小越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 116675.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 189330.36 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 1274.94 | % | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 369.79 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 2825.76 | % | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 35143.73 | us | 越小越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 127741.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 713847.18 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 4913.34 | % | 仅展示 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 1394.23 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 2979.56 | % | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 30673.73 | us | 越小越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 117533.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 335127.08 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 1825.98 | % | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 654.55 | MB/s | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2516.25 | % | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 624 | requests | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 55996.33 | us | 越小越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 129185.0 | us | 越小越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 461527.34 | ops/s | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 2755.0 | % | 仅展示 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 99.99849776416029 | % | 越大越好 |
| i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 901.42 | MB/s | 越大越好 |

#### i64 long

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 138.06 | % | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 4474.41 | us | 越小越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 8417.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 113171.29 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 277.15 | % | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 110.52 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 149.05 | % | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 10351.18 | us | 越小越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 17370.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 121708.46 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 230.58 | % | 仅展示 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 118.86 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1700.71 | % | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 8589.13 | us | 越小越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 10153.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 582577.61 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1559.48 | % | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 568.92 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1115.56 | % | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 24096.46 | us | 越小越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 114044.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 524053.27 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 3861.44 | % | 仅展示 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 511.77 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 1969.7 | % | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 20179.95 | us | 越小越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 114394.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 510135.57 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 3330.66 | % | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 498.18 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1927.34 | % | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 47032.02 | us | 越小越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 172283.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 537154.1 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 4532.97 | % | 仅展示 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 524.56 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1535.12 | % | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 249 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 37674.64 | us | 越小越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 116259.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 275360.97 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 3364.82 | % | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 99.99899526831905 | % | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 268.91 | MB/s | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 3141.1 | % | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 50321.89 | us | 越小越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 128704.0 | us | 越小越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 516676.32 | ops/s | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 2847.76 | % | 仅展示 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 504.57 | MB/s | 越大越好 |

#### list<i32>

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 132.53 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 5678.64 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 9071.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 88051.84 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 272.01 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 343.95 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 141.96 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 12478.47 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 16687.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 100180.36 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 243.26 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 391.33 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1791.13 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 9277.76 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 10765.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 538869.1 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1511.06 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 2104.96 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 705.73 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 47248.55 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 88849.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 264578.18 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 4486.43 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 1033.51 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 2389.39 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 17640.74 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 67892.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 566786.23 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 4965.5 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 2214.01 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 2288.58 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 42130.26 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 157700.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 593380.7 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 4747.09 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 2317.89 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 2162.29 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 28199.92 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 118807.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 354931.59 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2171.81 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 1386.45 | MB/s | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 2745.27 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 54726.68 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 127850.0 | us | 越小越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 457071.27 | ops/s | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 2842.67 | % | 仅展示 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 1785.43 | MB/s | 越大越好 |

#### list<i64>

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 141.71 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 4421.83 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 6102.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 114494.0 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 279.98 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 223.62 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 151.26 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 10740.01 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 17613.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 117344.66 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 255.21 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 229.19 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1720.1 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 9293.97 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 10421.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 538341.13 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1652.97 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 1051.45 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1704.11 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 20839.07 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 23148.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 600012.79 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 2144.39 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 1171.9 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 2985.43 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 13478.24 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 77508.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 751876.99 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 4835.19 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 1468.51 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 1645.08 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 50071.32 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 124621.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 510961.29 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3103.73 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 997.97 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 1469.29 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 41441.59 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 117193.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 247256.5 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 1406.46 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 482.92 | MB/s | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 3045.2 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 55523.71 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 128248.0 | us | 越小越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 459324.54 | ops/s | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 2725.67 | % | 仅展示 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 897.12 | MB/s | 越大越好 |

#### list<string>

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 138.79 | % | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 8580.57 | us | 越小越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 13477.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 58276.44 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 225.65 | % | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 910.57 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 151.7 | % | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 19841.54 | us | 越小越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 25635.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 63004.72 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 230.57 | % | 仅展示 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 984.45 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1786.22 | % | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 12611.91 | us | 越小越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 15125.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 396427.22 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1742.55 | % | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 6194.18 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1794.77 | % | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 31038.73 | us | 越小越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 37949.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 402749.14 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 1756.83 | % | 仅展示 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 6292.96 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 3212.04 | % | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 15658.65 | us | 越小越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 85323.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 638949.12 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 4895.18 | % | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 9983.58 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 3355.91 | % | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 36172.88 | us | 越小越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 103988.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 691223.72 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 5354.38 | % | 仅展示 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 10800.37 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 4764.38 | % | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 18932.57 | us | 越小越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 113253.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 528263.49 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 4240.22 | % | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 8254.12 | MB/s | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 5734.91 | % | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 38067.12 | us | 越小越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 121942.0 | us | 越小越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 657056.08 | ops/s | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 5714.57 | % | 仅展示 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 10266.5 | MB/s | 越大越好 |

#### map<string, i64>

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 144.99 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 5850.1 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 9419.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 85485.87 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 283.08 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 333.93 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 153.86 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 14109.04 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 19467.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 88598.01 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 273.48 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 346.09 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1761.48 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 8455.08 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 9863.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 591311.53 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2008.39 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 2309.81 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1745.35 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 23853.95 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 25753.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 523946.18 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 1808.18 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 2046.66 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 3045.17 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 13919.67 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 49915.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 718537.96 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 3930.01 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 2806.79 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 2023.81 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 43821.18 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 128302.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 570674.57 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3516.72 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 2229.2 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 2317.79 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 28915.75 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 119464.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 346137.12 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2105.71 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 1352.1 | MB/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 3222.09 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 48520.58 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 129175.0 | us | 越小越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 515422.68 | ops/s | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3203.59 | % | 仅展示 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 2013.37 | MB/s | 越大越好 |

#### set<string>

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 142.1 | % | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 8592.35 | us | 越小越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 13586.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 58201.01 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 223.71 | % | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 909.39 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 146.14 | % | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 20518.96 | us | 越小越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 25846.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 60926.92 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 197.14 | % | 仅展示 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 951.98 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1796.98 | % | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 12545.75 | us | 越小越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 14826.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 398519.7 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 1532.94 | % | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 6226.87 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1782.46 | % | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 28833.56 | us | 越小越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 34473.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 433491.99 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 1632.26 | % | 仅展示 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 6773.31 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 3485.94 | % | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 14677.12 | us | 越小越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 16268.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 681237.11 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 3385.5 | % | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 10644.33 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 3376.55 | % | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 39867.85 | us | 越小越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 41326.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 626961.96 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 2934.49 | % | 仅展示 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 9796.28 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 4778.89 | % | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 17808.02 | us | 越小越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 113071.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 562109.68 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 4075.88 | % | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 8782.96 | MB/s | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 5487.76 | % | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 36481.34 | us | 越小越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 121376.0 | us | 越小越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 685110.14 | ops/s | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 5258.9 | % | 仅展示 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 10704.85 | MB/s | 越大越好 |

#### string

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Client CPU (%) | 131.11 | % | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg | 7269.95 | us | 越小越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99 | 11759.0 | us | 越小越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / QPS | 68782.9 | ops/s | 越大越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Server CPU (%) | 259.35 | % | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput | 537.37 | MB/s | 越大越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Client CPU (%) | 139.72 | % | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg | 18161.38 | us | 越小越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99 | 24732.0 | us | 越小越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / QPS | 68835.99 | ops/s | 越大越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Server CPU (%) | 255.09 | % | 仅展示 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput | 537.78 | MB/s | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Client CPU (%) | 1797.09 | % | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg | 8802.73 | us | 越小越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99 | 10679.0 | us | 越小越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / QPS | 567977.9 | ops/s | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Server CPU (%) | 2195.28 | % | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput | 4437.33 | MB/s | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Client CPU (%) | 1767.43 | % | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg | 21750.8 | us | 越小越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99 | 26460.0 | us | 越小越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / QPS | 574689.48 | ops/s | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Server CPU (%) | 2218.73 | % | 仅展示 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput | 4489.76 | MB/s | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Client CPU (%) | 1188.95 | % | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg | 29609.76 | us | 越小越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99 | 115779.0 | us | 越小越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS | 338084.71 | ops/s | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Server CPU (%) | 2115.64 | % | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput | 2641.29 | MB/s | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Client CPU (%) | 2088.39 | % | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg | 44659.92 | us | 越小越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99 | 126467.0 | us | 越小越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS | 560068.26 | ops/s | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Server CPU (%) | 3657.71 | % | 仅展示 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput | 4375.53 | MB/s | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Client CPU (%) | 2638.44 | % | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg | 27176.7 | us | 越小越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99 | 119759.0 | us | 越小越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS | 368271.96 | ops/s | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Server CPU (%) | 2334.77 | % | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput | 2877.12 | MB/s | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Client CPU (%) | 3344.47 | % | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Failed Requests | 0 | requests | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg | 48945.79 | us | 越小越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99 | 126601.0 | us | 越小越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS | 510863.59 | ops/s | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Server CPU (%) | 3390.56 | % | 仅展示 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate | 100.0 | % | 越大越好 |
| string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput | 3991.12 | MB/s | 越大越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

