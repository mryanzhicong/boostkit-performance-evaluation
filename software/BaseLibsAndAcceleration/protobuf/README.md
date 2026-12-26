# Protobuf 33.0 性能测试

Framework 按 `case.yaml` 调用 `scripts/builders/dispatch.sh` 构建，再调用 `scripts/stages/` 中的启动、测试和停止函数。基础版完整构建在 `scripts/builders/base.sh`；调优版构建入口 `scripts/builders/optimized.sh` 目前留空，选择后会明确失败，不会回退基础版。两种模式共用测试与 `scripts/results/` 中的结果处理脚本。独立运行入口为 `protobuf_test.sh`，可用 `--variant base|optimized` 选择构建；基础版结果路径不变，调优版默认写入版本目录下的 `optimized/`。

两架构均从 [Protobuf 上游仓库](https://github.com/protocolbuffers/protobuf)构建未打补丁的 `v33.0`，运行 [AccLibBenchmark 的 protobuf-benchmark](https://gitcode.com/boostkit/AccLibBenchmark/tree/master/protobuf-benchmark) 原 C++ 测试用例，测试源码固定在提交 `01d083c6633babb2fb1307d93f596f10dda36778`。

## 源码与构建

所有源码、构建目录和安装目录都位于本次任务的 `PERF_WORK_DIR`；不会替换系统中的 Protobuf。脚本先以 CMake Release 配置构建、安装 Protobuf，并校验私有 `protoc --version`：

```bash
git clone --branch v33.0 --depth 1 https://github.com/protocolbuffers/protobuf.git protobuf-source
cmake -S protobuf-source -B build -DCMAKE_BUILD_TYPE=Release \
  -Dprotobuf_BUILD_TESTS=OFF -Dprotobuf_BUILD_SHARED_LIBS=OFF \
  -Dprotobuf_FORCE_FETCH_DEPENDENCIES=ON \
  -DCMAKE_INSTALL_PREFIX=<本次任务的 install 目录>
cmake --build build --parallel "$(nproc)"
cmake --install build
<本次任务的 install 目录>/bin/protoc --version
```

`protobuf_FORCE_FETCH_DEPENDENCIES=ON` 使 Protobuf 使用上游 v33.0 锁定的 Abseil 20250512.1，而非 Runner 上可能存在的旧版 Abseil。依赖通过上游 CMake 下载、构建，并随 Protobuf 安装到本次任务私有目录；需要能访问 GitHub。

测试源码优先从 `/home/runner/software/protobuf/AccLibBenchmark` 读取；也可通过脚本环境变量 `PROTOBUF_BENCHMARK_REPO` 指定已有 Git 仓库。缺失时从 GitCode 克隆，随后检出上述固定提交。私有构建还从 [Google Benchmark](https://github.com/google/benchmark) 获取 `v1.8.3` 并安装在本次任务目录。

原测试仓库的 CMake 文件固定了 ARM SVE2 指令并手写 Abseil 库清单。为适配两种架构，脚本使用 `scripts/benchmark_project/CMakeLists.txt` 编译原仓库的 `.proto` 和 `benchmark_*.cpp`，通过两套私有安装的 CMake package 链接 Protobuf 与 Google Benchmark；不为任一架构强制专用指令。产物为本次任务 `benchmark-build/bm`。

构建前，`scripts/fix_fixtures.py` 只修改本次任务复制的测试工具头文件 `benchmark_common.h`：18 个随机生成器按数据类型和元素数独立使用固定种子；原已固定种子 42 的 String、Bytes 保持不变。改动不涉及 Protobuf 源码，也不改变原 168 个用例及测量循环。实际测试源码差异保存在 `benchmark_source.diff`。

## 测试与指标

原 `bm` 共注册 168 个带参数用例，覆盖 Scalar、Repeated、String、Bytes 的序列化和反序列化。每项分别使用大小 `10`、`100`、`1000`、`10000`。脚本先列出并核对 168 个用例，再运行：

```bash
./bm --benchmark_min_time=1s --benchmark_repetitions=5 \
  --benchmark_display_aggregates_only=true \
  --benchmark_out=<RESULTS_DIR>/benchmark_google.json \
  --benchmark_out_format=json
```

测试前用同一生成器生成 84 份不同类型及大小的输入，再生成一遍核对本机可重复性；SHA-256 清单保存为 `fixture_sha256.txt`。两架构跑完后，先对比清单：

```bash
diff -u <x86_64 结果目录>/fixture_sha256.txt \
  <aarch64 结果目录>/fixture_sha256.txt
```

清单不同表示两边输入字节不一致，不应解读跨架构性能差异。该清单覆盖每个原始用例所调用的数据生成函数；同一函数每次按类型及大小重新播种，因此编码、解码及五次重复不受执行顺序影响。

原始 JSON、控制台日志和用例清单都保留在 `RESULTS_DIR`。`scripts/results/parse_google_benchmark.py` 检查每项都有 5 次有效测量，取 `cpu_time` 的中位数并统一换算为 `ns/op`，生成 `benchmark_protobuf.json`。报告将 168 项分为六张表：Scalar 非 packed、Repeated packed、String 与 Bytes 各自区分序列化和反序列化。每行保留原始用例名和参数大小；同名用例跨架构对齐，数值越低越好，不跨类别求总分。测试不绑核。

固定一组输入有助于排除输入差异，但不代表所有业务数据分布；细小差距仍须结合测量波动判断。

独立运行：

```bash
bash software/HPC/protobuf/protobuf_test.sh --version 33.0 \
  --results-dir /home/runner/protobuf-results
```

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`43302797137-1`（结果目录时间 2026-11-13 05:07:45 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43302797137（attempt 1）
- 版本记录时间：`2026-11-12T20:46:14Z`
- 版本：请求 `33.0` / 实际 `33.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：AccLibBenchmark/protobuf-benchmark 01d083c6633babb2fb1307d93f596f10dda36778、google-benchmark 1.8.3
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/protobuf/33.0/2026-11-13-05-07-45_43302797137-1/aarch64/normalized_result.json）

指标总数：168 项（全部列出，无截断）

#### 反序列化 / Repeated（packed）

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Deserialize_Repeated_Double/10/cpu_time_median | 31.78151210279956 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Double/100/cpu_time_median | 45.94270293764326 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Double/1000/cpu_time_median | 154.61542139484706 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Double/10000/cpu_time_median | 1110.3695824208282 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Float/10/cpu_time_median | 31.25815973499342 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Float/100/cpu_time_median | 41.717325181563396 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Float/1000/cpu_time_median | 81.46040504552748 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Float/10000/cpu_time_median | 426.4614237107417 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int32/10/cpu_time_median | 76.91638136239226 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int32/100/cpu_time_median | 440.91834812659016 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int32/1000/cpu_time_median | 4374.117781385676 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int32/10000/cpu_time_median | 60876.46127701309 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int64/10/cpu_time_median | 99.7207963084604 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int64/100/cpu_time_median | 542.6933498965157 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int64/1000/cpu_time_median | 6101.161055584778 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int64/10000/cpu_time_median | 73675.21018254521 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt32/10/cpu_time_median | 87.43718941268628 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt32/100/cpu_time_median | 454.2645430559215 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt32/1000/cpu_time_median | 5074.019743225438 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt32/10000/cpu_time_median | 59311.7797521661 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt64/10/cpu_time_median | 105.86850691406894 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt64/100/cpu_time_median | 659.2122050684785 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt64/1000/cpu_time_median | 6826.097523925353 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt64/10000/cpu_time_median | 80564.11170564446 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt32/10/cpu_time_median | 73.62943821660552 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt32/100/cpu_time_median | 446.8501471331143 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt32/1000/cpu_time_median | 4434.404812310036 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt32/10000/cpu_time_median | 56290.132296458 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt64/10/cpu_time_median | 107.40269152796891 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt64/100/cpu_time_median | 580.6370254087655 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt64/1000/cpu_time_median | 6034.698020785391 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt64/10000/cpu_time_median | 73225.19473805603 | ns/op | 越小越好 |

#### 反序列化 / Scalar（非 packed）

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Deserialize_Scalar_Bool/10/cpu_time_median | 89.90174243670477 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Bool/100/cpu_time_median | 370.65870143174544 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Bool/1000/cpu_time_median | 3160.2656808085117 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Bool/10000/cpu_time_median | 30161.541033766087 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Double/10/cpu_time_median | 86.77988468236153 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Double/100/cpu_time_median | 427.17903193071174 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Double/1000/cpu_time_median | 3364.598525355949 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Double/10000/cpu_time_median | 35402.75196929806 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Enum/10/cpu_time_median | 88.04954997231707 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Enum/100/cpu_time_median | 447.3104252441227 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Enum/1000/cpu_time_median | 3593.4265491676492 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Enum/10000/cpu_time_median | 37319.29187377212 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Float/10/cpu_time_median | 66.81715342271315 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Float/100/cpu_time_median | 427.8305463832181 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Float/1000/cpu_time_median | 3496.286872750906 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Float/10000/cpu_time_median | 35451.27534833973 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int32/10/cpu_time_median | 94.61795625993635 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int32/100/cpu_time_median | 440.10716964154153 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int32/1000/cpu_time_median | 3494.0563435380877 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int32/10000/cpu_time_median | 51055.133864437936 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int64/10/cpu_time_median | 114.28387967585147 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int64/100/cpu_time_median | 569.8089165999936 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int64/1000/cpu_time_median | 5767.31491364148 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int64/10000/cpu_time_median | 75788.98291480218 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt32/10/cpu_time_median | 91.85738486115322 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt32/100/cpu_time_median | 451.3503540254563 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt32/1000/cpu_time_median | 4129.853178737129 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt32/10000/cpu_time_median | 51295.21792021413 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt64/10/cpu_time_median | 139.90726298162403 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt64/100/cpu_time_median | 645.0936438731832 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt64/1000/cpu_time_median | 6278.7288245724185 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt64/10000/cpu_time_median | 81435.94160760596 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt32/10/cpu_time_median | 93.06290778695212 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt32/100/cpu_time_median | 431.9650448529505 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt32/1000/cpu_time_median | 3448.533655886585 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt32/10000/cpu_time_median | 48921.840335400724 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt64/10/cpu_time_median | 134.0311088532022 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt64/100/cpu_time_median | 596.0442522278113 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt64/1000/cpu_time_median | 5827.354473012613 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt64/10000/cpu_time_median | 73456.97020893086 | ns/op | 越小越好 |

#### 反序列化 / String 与 Bytes

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Deserialize_Bytes/10/cpu_time_median | 37.18249389664252 | ns/op | 越小越好 |
| BM_Deserialize_Bytes/100/cpu_time_median | 50.28609231211514 | ns/op | 越小越好 |
| BM_Deserialize_Bytes/1000/cpu_time_median | 64.82757261053517 | ns/op | 越小越好 |
| BM_Deserialize_Bytes/10000/cpu_time_median | 244.44807906677693 | ns/op | 越小越好 |
| BM_Deserialize_String_ASCII/10/cpu_time_median | 40.57196319679358 | ns/op | 越小越好 |
| BM_Deserialize_String_ASCII/100/cpu_time_median | 61.29999014297695 | ns/op | 越小越好 |
| BM_Deserialize_String_ASCII/1000/cpu_time_median | 146.79871966436127 | ns/op | 越小越好 |
| BM_Deserialize_String_ASCII/10000/cpu_time_median | 809.9850931183743 | ns/op | 越小越好 |
| BM_Deserialize_String_Chinese/10/cpu_time_median | 45.59140769751143 | ns/op | 越小越好 |
| BM_Deserialize_String_Chinese/100/cpu_time_median | 78.69427003666104 | ns/op | 越小越好 |
| BM_Deserialize_String_Chinese/1000/cpu_time_median | 248.85152423955225 | ns/op | 越小越好 |
| BM_Deserialize_String_Chinese/10000/cpu_time_median | 1966.1588337931253 | ns/op | 越小越好 |

#### 序列化 / Repeated（packed）

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Serialize_Repeated_Double/10/cpu_time_median | 9.239053745587752 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Double/100/cpu_time_median | 18.127114287081366 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Double/1000/cpu_time_median | 111.95267330162255 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Double/10000/cpu_time_median | 1054.067738933767 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Float/10/cpu_time_median | 8.661947600635273 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Float/100/cpu_time_median | 11.89318343337863 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Float/1000/cpu_time_median | 55.40796812127678 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Float/10000/cpu_time_median | 339.78518475903 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int32/10/cpu_time_median | 39.38251461331728 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int32/100/cpu_time_median | 360.35279464373997 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int32/1000/cpu_time_median | 4157.454263648252 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int32/10000/cpu_time_median | 61259.185076350186 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int64/10/cpu_time_median | 59.171500800994835 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int64/100/cpu_time_median | 492.2194821469418 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int64/1000/cpu_time_median | 5598.036788085419 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int64/10000/cpu_time_median | 82603.30778003216 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt32/10/cpu_time_median | 42.656470672671034 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt32/100/cpu_time_median | 318.2666470659131 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt32/1000/cpu_time_median | 3755.4113217018044 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt32/10000/cpu_time_median | 58076.17342577506 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt64/10/cpu_time_median | 67.33601834231794 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt64/100/cpu_time_median | 623.6495398706913 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt64/1000/cpu_time_median | 6328.242028466933 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt64/10000/cpu_time_median | 100496.50670912777 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt32/10/cpu_time_median | 32.259370296071054 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt32/100/cpu_time_median | 269.7190768694785 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt32/1000/cpu_time_median | 2956.819399836412 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt32/10000/cpu_time_median | 48861.12664397874 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt64/10/cpu_time_median | 47.91546872427045 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt64/100/cpu_time_median | 539.6267487572259 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt64/1000/cpu_time_median | 5664.989969909904 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt64/10000/cpu_time_median | 91648.87483085475 | ns/op | 越小越好 |

#### 序列化 / Scalar（非 packed）

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Serialize_Scalar_Bool/10/cpu_time_median | 17.7567098040368 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Bool/100/cpu_time_median | 128.5663114126108 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Bool/1000/cpu_time_median | 1169.9958465826662 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Bool/10000/cpu_time_median | 11569.263121364622 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Double/10/cpu_time_median | 14.896875624652463 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Double/100/cpu_time_median | 90.1904984456603 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Double/1000/cpu_time_median | 849.3230868319896 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Double/10000/cpu_time_median | 8122.637736614808 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Enum/10/cpu_time_median | 32.529039099220256 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Enum/100/cpu_time_median | 256.94481130666117 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Enum/1000/cpu_time_median | 2659.766627171116 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Enum/10000/cpu_time_median | 24879.977265057365 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Float/10/cpu_time_median | 14.50402617332576 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Float/100/cpu_time_median | 89.81503528506708 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Float/1000/cpu_time_median | 803.3003722707473 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Float/10000/cpu_time_median | 7712.810794136849 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int32/10/cpu_time_median | 45.31065946483661 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int32/100/cpu_time_median | 396.95443826259276 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int32/1000/cpu_time_median | 4163.646537970886 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int32/10000/cpu_time_median | 91165.47212165088 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int64/10/cpu_time_median | 44.37655967770242 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int64/100/cpu_time_median | 506.54860137156146 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int64/1000/cpu_time_median | 5600.975381450851 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int64/10000/cpu_time_median | 103544.90294351612 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt32/10/cpu_time_median | 38.65345887901271 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt32/100/cpu_time_median | 307.4066560839663 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt32/1000/cpu_time_median | 3544.558695963708 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt32/10000/cpu_time_median | 89692.98476407901 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt64/10/cpu_time_median | 62.34998218323527 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt64/100/cpu_time_median | 558.1721438636348 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt64/1000/cpu_time_median | 6323.858871097698 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt64/10000/cpu_time_median | 120815.34031882502 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt32/10/cpu_time_median | 35.1150023929224 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt32/100/cpu_time_median | 256.12541335251314 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt32/1000/cpu_time_median | 2936.602345811169 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt32/10000/cpu_time_median | 68587.65156070596 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt64/10/cpu_time_median | 51.592347194414366 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt64/100/cpu_time_median | 521.275685782683 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt64/1000/cpu_time_median | 5751.638998815781 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt64/10000/cpu_time_median | 121330.50810416935 | ns/op | 越小越好 |

#### 序列化 / String 与 Bytes

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Serialize_Bytes/10/cpu_time_median | 10.781229311815487 | ns/op | 越小越好 |
| BM_Serialize_Bytes/100/cpu_time_median | 11.162652607597382 | ns/op | 越小越好 |
| BM_Serialize_Bytes/1000/cpu_time_median | 21.44649580785351 | ns/op | 越小越好 |
| BM_Serialize_Bytes/10000/cpu_time_median | 133.05594355219884 | ns/op | 越小越好 |
| BM_Serialize_String_ASCII/10/cpu_time_median | 13.476364888350298 | ns/op | 越小越好 |
| BM_Serialize_String_ASCII/100/cpu_time_median | 19.77302141021845 | ns/op | 越小越好 |
| BM_Serialize_String_ASCII/1000/cpu_time_median | 88.5692388080281 | ns/op | 越小越好 |
| BM_Serialize_String_ASCII/10000/cpu_time_median | 684.8520932386626 | ns/op | 越小越好 |
| BM_Serialize_String_Chinese/10/cpu_time_median | 17.948812157007655 | ns/op | 越小越好 |
| BM_Serialize_String_Chinese/100/cpu_time_median | 30.72274123569304 | ns/op | 越小越好 |
| BM_Serialize_String_Chinese/1000/cpu_time_median | 195.2116944509343 | ns/op | 越小越好 |
| BM_Serialize_String_Chinese/10000/cpu_time_median | 1851.691974142113 | ns/op | 越小越好 |


### x86_64 · base 变体

- 运行：`43302797137-1`（结果目录时间 2026-11-13 05:07:45 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43302797137（attempt 1）
- 版本记录时间：`2026-11-12T20:46:00Z`
- 版本：请求 `33.0` / 实际 `33.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：AccLibBenchmark/protobuf-benchmark 01d083c6633babb2fb1307d93f596f10dda36778、google-benchmark 1.8.3
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/protobuf/33.0/2026-11-13-05-07-45_43302797137-1/x86_64/normalized_result.json）

指标总数：168 项（全部列出，无截断）

#### 反序列化 / Repeated（packed）

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Deserialize_Repeated_Double/10/cpu_time_median | 29.21486222566337 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Double/100/cpu_time_median | 32.92321258721364 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Double/1000/cpu_time_median | 108.5139737806763 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Double/10000/cpu_time_median | 1480.5877339571182 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Float/10/cpu_time_median | 28.402950979553893 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Float/100/cpu_time_median | 31.06578895121879 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Float/1000/cpu_time_median | 77.4910840900174 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Float/10000/cpu_time_median | 782.5720019341118 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int32/10/cpu_time_median | 65.47022797743142 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int32/100/cpu_time_median | 287.6332944614111 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int32/1000/cpu_time_median | 3043.2284659174065 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int32/10000/cpu_time_median | 29738.47294167754 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int64/10/cpu_time_median | 78.58591066451815 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int64/100/cpu_time_median | 406.4860632230043 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int64/1000/cpu_time_median | 4325.0200684072415 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_Int64/10000/cpu_time_median | 43440.69920238313 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt32/10/cpu_time_median | 68.44954730121108 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt32/100/cpu_time_median | 285.36709829852873 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt32/1000/cpu_time_median | 3331.922849942975 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt32/10000/cpu_time_median | 33897.704901341815 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt64/10/cpu_time_median | 82.07331826096572 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt64/100/cpu_time_median | 463.48054016414665 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt64/1000/cpu_time_median | 4624.050758238177 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_SInt64/10000/cpu_time_median | 46784.765275459504 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt32/10/cpu_time_median | 67.06851561950783 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt32/100/cpu_time_median | 296.1937308659166 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt32/1000/cpu_time_median | 3021.831229711933 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt32/10000/cpu_time_median | 29828.506430472127 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt64/10/cpu_time_median | 84.82924918584251 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt64/100/cpu_time_median | 436.6506731595321 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt64/1000/cpu_time_median | 4384.641991511515 | ns/op | 越小越好 |
| BM_Deserialize_Repeated_UInt64/10000/cpu_time_median | 44734.70910824944 | ns/op | 越小越好 |

#### 反序列化 / Scalar（非 packed）

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Deserialize_Scalar_Bool/10/cpu_time_median | 59.018824016492715 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Bool/100/cpu_time_median | 218.03113461419343 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Bool/1000/cpu_time_median | 1501.1032261453809 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Bool/10000/cpu_time_median | 13985.849517768474 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Double/10/cpu_time_median | 73.85433751820032 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Double/100/cpu_time_median | 201.64607012439785 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Double/1000/cpu_time_median | 1342.6153105286662 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Double/10000/cpu_time_median | 13393.013359381717 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Enum/10/cpu_time_median | 58.35178406255245 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Enum/100/cpu_time_median | 216.01298390756193 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Enum/1000/cpu_time_median | 1301.6408619957467 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Enum/10000/cpu_time_median | 12159.303750173778 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Float/10/cpu_time_median | 53.280528888519086 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Float/100/cpu_time_median | 172.65104572446933 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Float/1000/cpu_time_median | 1098.1122709057672 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Float/10000/cpu_time_median | 10407.06603127373 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int32/10/cpu_time_median | 63.74334747920981 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int32/100/cpu_time_median | 295.2613854248758 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int32/1000/cpu_time_median | 2637.331716967951 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int32/10000/cpu_time_median | 26462.243483188526 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int64/10/cpu_time_median | 83.09363597933213 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int64/100/cpu_time_median | 375.0125317485839 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int64/1000/cpu_time_median | 3108.122580990196 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_Int64/10000/cpu_time_median | 31925.785242562048 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt32/10/cpu_time_median | 67.5910775989474 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt32/100/cpu_time_median | 320.6580013781835 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt32/1000/cpu_time_median | 2634.4367111465417 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt32/10000/cpu_time_median | 27628.117034930754 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt64/10/cpu_time_median | 81.97116287613733 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt64/100/cpu_time_median | 367.0832333308598 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt64/1000/cpu_time_median | 3035.3053014187003 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_SInt64/10000/cpu_time_median | 29984.340326040634 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt32/10/cpu_time_median | 63.4725097226504 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt32/100/cpu_time_median | 281.05877532467144 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt32/1000/cpu_time_median | 2480.1768810652707 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt32/10000/cpu_time_median | 24385.485377465477 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt64/10/cpu_time_median | 87.56555518353419 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt64/100/cpu_time_median | 378.31205998699033 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt64/1000/cpu_time_median | 3289.990345925958 | ns/op | 越小越好 |
| BM_Deserialize_Scalar_UInt64/10000/cpu_time_median | 32468.65962198131 | ns/op | 越小越好 |

#### 反序列化 / String 与 Bytes

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Deserialize_Bytes/10/cpu_time_median | 37.60346518575909 | ns/op | 越小越好 |
| BM_Deserialize_Bytes/100/cpu_time_median | 47.348574675241956 | ns/op | 越小越好 |
| BM_Deserialize_Bytes/1000/cpu_time_median | 52.29119170246734 | ns/op | 越小越好 |
| BM_Deserialize_Bytes/10000/cpu_time_median | 226.70990294707332 | ns/op | 越小越好 |
| BM_Deserialize_String_ASCII/10/cpu_time_median | 43.818453955271636 | ns/op | 越小越好 |
| BM_Deserialize_String_ASCII/100/cpu_time_median | 56.00874559336884 | ns/op | 越小越好 |
| BM_Deserialize_String_ASCII/1000/cpu_time_median | 109.73513341283689 | ns/op | 越小越好 |
| BM_Deserialize_String_ASCII/10000/cpu_time_median | 786.9414302342091 | ns/op | 越小越好 |
| BM_Deserialize_String_Chinese/10/cpu_time_median | 47.61525557757113 | ns/op | 越小越好 |
| BM_Deserialize_String_Chinese/100/cpu_time_median | 63.91623839040926 | ns/op | 越小越好 |
| BM_Deserialize_String_Chinese/1000/cpu_time_median | 217.51746888528191 | ns/op | 越小越好 |
| BM_Deserialize_String_Chinese/10000/cpu_time_median | 1775.9148066904522 | ns/op | 越小越好 |

#### 序列化 / Repeated（packed）

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Serialize_Repeated_Double/10/cpu_time_median | 10.27680422748561 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Double/100/cpu_time_median | 15.82926993286324 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Double/1000/cpu_time_median | 80.22919379446411 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Double/10000/cpu_time_median | 1429.8928338383682 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Float/10/cpu_time_median | 10.81769817427718 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Float/100/cpu_time_median | 12.473237750541914 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Float/1000/cpu_time_median | 44.36755058418953 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Float/10000/cpu_time_median | 735.9363483653391 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int32/10/cpu_time_median | 33.75672125258447 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int32/100/cpu_time_median | 322.2589933722347 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int32/1000/cpu_time_median | 3637.5730551469946 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int32/10000/cpu_time_median | 36755.70218184624 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int64/10/cpu_time_median | 47.36480385452188 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int64/100/cpu_time_median | 359.9762012033217 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int64/1000/cpu_time_median | 4101.766076412872 | ns/op | 越小越好 |
| BM_Serialize_Repeated_Int64/10000/cpu_time_median | 41148.84381885457 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt32/10/cpu_time_median | 43.01137240680826 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt32/100/cpu_time_median | 335.34837419322963 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt32/1000/cpu_time_median | 3823.7691470096274 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt32/10000/cpu_time_median | 38232.7889707885 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt64/10/cpu_time_median | 54.01974645006604 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt64/100/cpu_time_median | 461.2055069801849 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt64/1000/cpu_time_median | 4776.912597256597 | ns/op | 越小越好 |
| BM_Serialize_Repeated_SInt64/10000/cpu_time_median | 54310.49562218931 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt32/10/cpu_time_median | 34.10341304215223 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt32/100/cpu_time_median | 299.34381737785515 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt32/1000/cpu_time_median | 3391.2215582809313 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt32/10000/cpu_time_median | 34179.583943745085 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt64/10/cpu_time_median | 40.90052702269646 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt64/100/cpu_time_median | 385.676695291904 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt64/1000/cpu_time_median | 4221.837935069806 | ns/op | 越小越好 |
| BM_Serialize_Repeated_UInt64/10000/cpu_time_median | 41810.99070155737 | ns/op | 越小越好 |

#### 序列化 / Scalar（非 packed）

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Serialize_Scalar_Bool/10/cpu_time_median | 13.522174117150948 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Bool/100/cpu_time_median | 63.01519819292613 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Bool/1000/cpu_time_median | 555.8165486749151 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Bool/10000/cpu_time_median | 5434.243933494696 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Double/10/cpu_time_median | 16.206047749998742 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Double/100/cpu_time_median | 113.59246694827182 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Double/1000/cpu_time_median | 1094.6285056831452 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Double/10000/cpu_time_median | 10830.30451197606 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Enum/10/cpu_time_median | 32.52866251463951 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Enum/100/cpu_time_median | 260.0232088525624 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Enum/1000/cpu_time_median | 2413.3365391410084 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Enum/10000/cpu_time_median | 25414.086538809424 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Float/10/cpu_time_median | 15.4033120539479 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Float/100/cpu_time_median | 112.77945483532353 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Float/1000/cpu_time_median | 1093.5372031563265 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Float/10000/cpu_time_median | 10829.700516018534 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int32/10/cpu_time_median | 39.68776521406976 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int32/100/cpu_time_median | 345.6840802420392 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int32/1000/cpu_time_median | 3478.0538954978438 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int32/10000/cpu_time_median | 36214.69050573991 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int64/10/cpu_time_median | 39.72093812475858 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int64/100/cpu_time_median | 413.0595337397939 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int64/1000/cpu_time_median | 4306.446124921485 | ns/op | 越小越好 |
| BM_Serialize_Scalar_Int64/10000/cpu_time_median | 41936.90268425922 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt32/10/cpu_time_median | 44.20980458686294 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt32/100/cpu_time_median | 405.7894067248716 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt32/1000/cpu_time_median | 4521.95485653359 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt32/10000/cpu_time_median | 45456.36260025374 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt64/10/cpu_time_median | 52.90557580468924 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt64/100/cpu_time_median | 483.91872171198764 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt64/1000/cpu_time_median | 4829.76579903926 | ns/op | 越小越好 |
| BM_Serialize_Scalar_SInt64/10000/cpu_time_median | 47850.6556484348 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt32/10/cpu_time_median | 37.436138194844546 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt32/100/cpu_time_median | 316.744020493215 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt32/1000/cpu_time_median | 3630.073636368354 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt32/10000/cpu_time_median | 36708.63679270016 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt64/10/cpu_time_median | 51.35525674919405 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt64/100/cpu_time_median | 462.6980588234493 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt64/1000/cpu_time_median | 5175.302359009899 | ns/op | 越小越好 |
| BM_Serialize_Scalar_UInt64/10000/cpu_time_median | 51154.76145045136 | ns/op | 越小越好 |

#### 序列化 / String 与 Bytes

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BM_Serialize_Bytes/10/cpu_time_median | 12.440496169963929 | ns/op | 越小越好 |
| BM_Serialize_Bytes/100/cpu_time_median | 12.710947409489693 | ns/op | 越小越好 |
| BM_Serialize_Bytes/1000/cpu_time_median | 19.89491206416238 | ns/op | 越小越好 |
| BM_Serialize_Bytes/10000/cpu_time_median | 95.7889748628937 | ns/op | 越小越好 |
| BM_Serialize_String_ASCII/10/cpu_time_median | 16.227340057262 | ns/op | 越小越好 |
| BM_Serialize_String_ASCII/100/cpu_time_median | 18.391670297088606 | ns/op | 越小越好 |
| BM_Serialize_String_ASCII/1000/cpu_time_median | 74.71127395051695 | ns/op | 越小越好 |
| BM_Serialize_String_ASCII/10000/cpu_time_median | 650.5681723980758 | ns/op | 越小越好 |
| BM_Serialize_String_Chinese/10/cpu_time_median | 17.580085655980497 | ns/op | 越小越好 |
| BM_Serialize_String_Chinese/100/cpu_time_median | 29.63354728832159 | ns/op | 越小越好 |
| BM_Serialize_String_Chinese/1000/cpu_time_median | 177.63559581653342 | ns/op | 越小越好 |
| BM_Serialize_String_Chinese/10000/cpu_time_median | 1634.5509872662665 | ns/op | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

