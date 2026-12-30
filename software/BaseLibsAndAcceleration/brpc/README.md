# brpc 1.17.0 性能测试

软件入口为 `brpc_test.sh`；Framework 通过 `case.yaml` 分别调用构建、启动、测试和停止脚本。直接执行入口脚本也使用这些阶段函数。两架构均构建 [Apache brpc 1.17.0 原版源码](https://github.com/apache/brpc/tree/1.17.0)，运行其 `example/rdma_performance` 的原版 `server.cpp`、`client.cpp`，不修改待测 C++ 源码。

正式与开发工作流提供 `base`、`optimized` 下拉选项，默认 `base`。基础版调用
`scripts/builders/base.sh` 完整构建；调优版入口位于
`scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建阶段明确失败，
不会退回基础版。启动、测试和停止阶段共用 `scripts/stages/` 下的脚本。
`scripts/common.sh` 提供阶段间一致的私有路径约定与服务进程管理辅助函数，
结果解析位于 `scripts/results/`。

## 构建与安装

所有源码、构建产物和服务文件位于本次任务私有的 `PERF_WORK_DIR`，不安装系统级 brpc。缺少的命令及开发包由脚本通过 `dnf` 安装，包括 `rdma-core-devel`。原版示例即使以 TCP 模式运行，构建时也需要 `WITH_RDMA=ON` 及 ibverbs 开发库；运行时 `--use_rdma=false`，不使用 RDMA 设备。

```bash
git clone --branch 1.17.0 --depth 1 https://github.com/apache/brpc.git brpc-source
cmake -S brpc-source -B brpc-source/build \
  -DCMAKE_BUILD_TYPE=Release -DWITH_DEBUG_SYMBOLS=OFF \
  -DWITH_RDMA=ON -DBUILD_BRPC_TOOLS=OFF
cmake --build brpc-source/build -j "$(nproc)"

cmake -S brpc-source/example/rdma_performance \
  -B brpc-source/example/rdma_performance/build -DCMAKE_BUILD_TYPE=Release
cmake --build brpc-source/example/rdma_performance/build -j "$(nproc)" \
  --target client --target server
```

原示例的独立 CMake 文件针对较旧的 Protobuf/C++11 编写。脚本只在本次任务副本中调整其 CMake 配置：启用 C++17，补齐当前 Protobuf 的 Abseil 依赖以及 ibverbs、zlib 链接；不改原版 `server.cpp`、`client.cpp`、`test.proto`。产物是示例目录 `build/server` 和 `build/client`。

## 测试

`start` 阶段在本机启动服务端。`test` 阶段按照参考文档的消息大小执行 0 B、1 K、4 K、8 K、100 K、200 K、1 M、8 M 八个 TCP、`baidu_std` attachment 回显场景。每个场景重复 5 次，每次 20 秒；至少需要约 13 分 20 秒，另加构建和启动时间。以下以 1 K 为例：

```bash
./server \
  --use_rdma=false \
  --port=8003 \
  --bthread_concurrency=32

./client \
  --use_rdma=false \
  --protocol=baidu_std \
  --connection_type=single \
  --servers=127.0.0.1:8003 \
  --thread_num=32 \
  --queue_depth=32 \
  --bthread_concurrency=160 \
  --attachment_size=1024 \
  --echo_attachment=true \
  --test_seconds=20
```

原版 `server.cpp` 没有定义 `--server_num_threads`，因此不传该参数；服务端的 `--bthread_concurrency=32` 仍按要求设置。客户端的默认 dummy port 为 8001，脚本会在运行前检查 8001 和服务端 8003 端口是否可用。测试不绑核，不增加预热轮次；`stop` 阶段关闭服务端。

八种大小为 `0 1024 4096 8192 102400 204800 1048576 8388608` 字节。原示例的 32 线程、32 队列深度在大附件场景会积压过多请求并触发 `E1011`。因此按附件大小控制最多 32 MiB 请求附件同时在途；两架构使用同一参数：

| 附件大小 | `--thread_num` | `--queue_depth` |
|---:|---:|---:|
| 0、1024、4096、8192 B | 32 | 32 |
| 102400 B | 32 | 10 |
| 204800 B | 32 | 5 |
| 1048576 B | 32 | 1 |
| 8388608 B | 4 | 1 |

仍运行原版客户端和服务端，不修改 C++ 源码；每档实际参数写入客户端日志和结果 JSON。若任一场景仍出现 RPC 失败或客户端异常退出，测试直接失败，不用该次结果生成报告。

也可以独立运行完整流程：

```bash
bash software/Middleware/brpc/brpc_test.sh \
  --version 1.17.0 --variant base \
  --results-dir /home/runner/boostkit-perf/brpc/results/1.17.0
```

独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`。两种模式应使用不同的 `--results-dir`；不指定时，基础版保留现有结果路径，调优版位于该版本下的 `optimized/` 子目录。目前调优版只验证入口与明确失败行为，不执行性能测试。

正式工作流中基础版的 OBS 与 `performance-results` 路径不变；调优版归档到
`Middleware/brpc/1.17.0/optimized/<时间戳_Run ID>/`。两种模式的测试负载和
指标解析共用，构建阶段保存 `build_variant.json` 以标识实际选择。调优版不会
更新基础版的 `baseline.json`。

## 指标与结果

40 次原客户端输出保存在 `benchmark_client.log`。解析器核对每种大小恰有 5 次完整摘要，将各指标的 5 个原始数值及平均值写入 `benchmark_brpc.json`；报告按 attachment 大小分组。若客户端出现 RPC 失败、缺少摘要或场景参数不匹配，测试失败。

| 指标 | 原版输出字段 | 单位 | 优化方向 |
|---|---|---|---|
| `qps` | `QPS` | requests/s | 越大越好 |
| `throughput` | `Throughput` | MB/s | 越大越好 |
| `avg_latency` | `Avg-Latency` | us | 越小越好 |
| `p90_latency` | `90th-Latency` | us | 越小越好 |
| `p99_latency` | `99th-Latency` | us | 越小越好 |
| `p999_latency` | `99.9th-Latency` | us | 越小越好 |

原版客户端用整数 `k` 输出 QPS，8 M 等大消息的非零 QPS 可能显示为 `0k`。对于非零 attachment，解析器根据同一原始摘要的吞吐量计算 QPS（`MB/s × 1048576 ÷ attachment 字节数`）；0 B 场景按原客户端 QPS 的 `k` 单位乘以 1000。原始摘要及每次结果均保留。延迟来自客户端 `LatencyRecorder` 摘要。独立运行还保存 `results.log`、环境信息和单架构报告。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`43340642247-1`（结果目录时间 2026-11-13 09:08:34 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43340642247（attempt 1）
- 版本记录时间：`2026-11-13T00:54:33Z`
- 版本：请求 `1.17.0` / 实际 `1.17.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：example/rdma_performance 1.17.0
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/brpc/1.17.0/2026-11-13-09-08-34_43340642247-1/aarch64/normalized_result.json）

指标总数：48 项（全部列出，无截断）

#### 0B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_0B_avg_latency | 2396.0 | us | 越小越好 |
| attachment_0B_p90_latency | 2625.6 | us | 越小越好 |
| attachment_0B_p99_latency | 2805.2 | us | 越小越好 |
| attachment_0B_p999_latency | 3551.0 | us | 越小越好 |
| attachment_0B_qps | 456000.0 | requests/s | 越大越好 |
| attachment_0B_throughput | 0.0 | MB/s | 越大越好 |

#### 1024B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_1024B_avg_latency | 3202.8 | us | 越小越好 |
| attachment_1024B_p90_latency | 3392.4 | us | 越小越好 |
| attachment_1024B_p99_latency | 3581.2 | us | 越小越好 |
| attachment_1024B_p999_latency | 5989.0 | us | 越小越好 |
| attachment_1024B_qps | 317925.7856 | requests/s | 越大越好 |
| attachment_1024B_throughput | 310.4744 | MB/s | 越大越好 |

#### 4096B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_4096B_avg_latency | 5328.6 | us | 越小越好 |
| attachment_4096B_p90_latency | 5774.0 | us | 越小越好 |
| attachment_4096B_p99_latency | 5962.6 | us | 越小越好 |
| attachment_4096B_p999_latency | 6093.2 | us | 越小越好 |
| attachment_4096B_qps | 191897.90720000002 | requests/s | 越大越好 |
| attachment_4096B_throughput | 749.6012000000001 | MB/s | 越大越好 |

#### 8192B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_8192B_avg_latency | 6648.8 | us | 越小越好 |
| attachment_8192B_p90_latency | 8240.8 | us | 越小越好 |
| attachment_8192B_p99_latency | 8644.2 | us | 越小越好 |
| attachment_8192B_p999_latency | 9012.8 | us | 越小越好 |
| attachment_8192B_qps | 153145.34399999998 | requests/s | 越大越好 |
| attachment_8192B_throughput | 1196.4479999999999 | MB/s | 越大越好 |

#### 102400B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_102400B_avg_latency | 21111.6 | us | 越小越好 |
| attachment_102400B_p90_latency | 22929.6 | us | 越小越好 |
| attachment_102400B_p99_latency | 23619.4 | us | 越小越好 |
| attachment_102400B_p999_latency | 24666.2 | us | 越小越好 |
| attachment_102400B_qps | 14978.4576 | requests/s | 越大越好 |
| attachment_102400B_throughput | 1462.74 | MB/s | 越大越好 |

#### 204800B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_204800B_avg_latency | 21130.0 | us | 越小越好 |
| attachment_204800B_p90_latency | 22079.6 | us | 越小越好 |
| attachment_204800B_p99_latency | 22855.8 | us | 越小越好 |
| attachment_204800B_p999_latency | 26142.6 | us | 越小越好 |
| attachment_204800B_qps | 8129.648639999999 | requests/s | 越大越好 |
| attachment_204800B_throughput | 1587.8220000000001 | MB/s | 越大越好 |

#### 1048576B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_1048576B_avg_latency | 22168.2 | us | 越小越好 |
| attachment_1048576B_p90_latency | 26264.2 | us | 越小越好 |
| attachment_1048576B_p99_latency | 31278.4 | us | 越小越好 |
| attachment_1048576B_p999_latency | 35915.0 | us | 越小越好 |
| attachment_1048576B_qps | 1411.1559999999997 | requests/s | 越大越好 |
| attachment_1048576B_throughput | 1411.1559999999997 | MB/s | 越大越好 |

#### 8388608B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_8388608B_avg_latency | 22831.2 | us | 越小越好 |
| attachment_8388608B_p90_latency | 27766.6 | us | 越小越好 |
| attachment_8388608B_p99_latency | 34184.4 | us | 越小越好 |
| attachment_8388608B_p999_latency | 39985.6 | us | 越小越好 |
| attachment_8388608B_qps | 170.83300000000003 | requests/s | 越大越好 |
| attachment_8388608B_throughput | 1366.6640000000002 | MB/s | 越大越好 |


### x86_64 · base 变体

- 运行：`43340642247-1`（结果目录时间 2026-11-13 09:08:34 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43340642247（attempt 1）
- 版本记录时间：`2026-11-13T00:54:28Z`
- 版本：请求 `1.17.0` / 实际 `1.17.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：example/rdma_performance 1.17.0
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/brpc/1.17.0/2026-11-13-09-08-34_43340642247-1/x86_64/normalized_result.json）

指标总数：48 项（全部列出，无截断）

#### 0B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_0B_avg_latency | 1831.6 | us | 越小越好 |
| attachment_0B_p90_latency | 1981.0 | us | 越小越好 |
| attachment_0B_p99_latency | 2098.8 | us | 越小越好 |
| attachment_0B_p999_latency | 2389.6 | us | 越小越好 |
| attachment_0B_qps | 562600.0 | requests/s | 越大越好 |
| attachment_0B_throughput | 0.0 | MB/s | 越大越好 |

#### 1024B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_1024B_avg_latency | 3426.0 | us | 越小越好 |
| attachment_1024B_p90_latency | 3685.8 | us | 越小越好 |
| attachment_1024B_p99_latency | 3814.8 | us | 越小越好 |
| attachment_1024B_p999_latency | 3906.6 | us | 越小越好 |
| attachment_1024B_qps | 302569.47199999995 | requests/s | 越大越好 |
| attachment_1024B_throughput | 295.47799999999995 | MB/s | 越大越好 |

#### 4096B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_4096B_avg_latency | 7464.2 | us | 越小越好 |
| attachment_4096B_p90_latency | 8230.6 | us | 越小越好 |
| attachment_4096B_p99_latency | 8538.6 | us | 越小越好 |
| attachment_4096B_p999_latency | 8945.8 | us | 越小越好 |
| attachment_4096B_qps | 136410.2656 | requests/s | 越大越好 |
| attachment_4096B_throughput | 532.8526 | MB/s | 越大越好 |

#### 8192B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_8192B_avg_latency | 13364.8 | us | 越小越好 |
| attachment_8192B_p90_latency | 14182.6 | us | 越小越好 |
| attachment_8192B_p99_latency | 14432.2 | us | 越小越好 |
| attachment_8192B_p999_latency | 14601.8 | us | 越小越好 |
| attachment_8192B_qps | 77152.84479999999 | requests/s | 越大越好 |
| attachment_8192B_throughput | 602.7565999999999 | MB/s | 越大越好 |

#### 102400B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_102400B_avg_latency | 28759.0 | us | 越小越好 |
| attachment_102400B_p90_latency | 30481.8 | us | 越小越好 |
| attachment_102400B_p99_latency | 33833.6 | us | 越小越好 |
| attachment_102400B_p999_latency | 39529.4 | us | 越小越好 |
| attachment_102400B_qps | 11551.758335999999 | requests/s | 越大越好 |
| attachment_102400B_throughput | 1128.1014 | MB/s | 越大越好 |

#### 204800B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_204800B_avg_latency | 31772.6 | us | 越小越好 |
| attachment_204800B_p90_latency | 34677.2 | us | 越小越好 |
| attachment_204800B_p99_latency | 36820.0 | us | 越小越好 |
| attachment_204800B_p999_latency | 37741.0 | us | 越小越好 |
| attachment_204800B_qps | 5102.3872 | requests/s | 越大越好 |
| attachment_204800B_throughput | 996.5600000000001 | MB/s | 越大越好 |

#### 1048576B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_1048576B_avg_latency | 24814.0 | us | 越小越好 |
| attachment_1048576B_p90_latency | 27264.2 | us | 越小越好 |
| attachment_1048576B_p99_latency | 30658.6 | us | 越小越好 |
| attachment_1048576B_p999_latency | 34987.2 | us | 越小越好 |
| attachment_1048576B_qps | 1293.178 | requests/s | 越大越好 |
| attachment_1048576B_throughput | 1293.178 | MB/s | 越大越好 |

#### 8388608B attachment

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| attachment_8388608B_avg_latency | 27310.6 | us | 越小越好 |
| attachment_8388608B_p90_latency | 31820.6 | us | 越小越好 |
| attachment_8388608B_p99_latency | 35606.4 | us | 越小越好 |
| attachment_8388608B_p999_latency | 38750.8 | us | 越小越好 |
| attachment_8388608B_qps | 144.75225 | requests/s | 越大越好 |
| attachment_8388608B_throughput | 1158.018 | MB/s | 越大越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

