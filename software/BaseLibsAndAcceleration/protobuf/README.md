# Protobuf 33.0 性能测试

Framework 按 `case.yaml` 调用 `scripts/builders/dispatch.sh` 构建，再调用 `scripts/stages/` 中的启动、测试和停止函数。基础版完整构建在 `scripts/builders/base.sh`，从上游 `v33.0` 源码开箱构建；调优版构建在 `scripts/builders/optimized.sh`：aarch64 鲲鹏 950 上构建 BoostKit 鲲鹏优化源码；非 aarch64（如 x86_64）按“优化逻辑隔离”构建上游 stock 源码，并在 `build_variant.json` 里标记调优未生效（`optimization.tuned_paths_effective=false`），保证两架构都能编译出被测产物。aarch64 上若 CPU 不是鲲鹏 950 仍以返回码 30 明确失败。两种模式共用测试与 `scripts/results/` 中的结果处理脚本。独立运行入口为 `protobuf_test.sh`，可用 `--variant base|optimized` 选择构建；基础版结果路径不变，调优版默认写入版本目录下的 `optimized/`。

基础版两架构均从 [Protobuf 上游仓库](https://github.com/protocolbuffers/protobuf)构建未打补丁的 `v33.0`，运行 [AccLibBenchmark 的 protobuf-benchmark](https://gitcode.com/boostkit/AccLibBenchmark/tree/master/protobuf-benchmark) 原 C++ 测试用例，测试源码固定在提交 `01d083c6633babb2fb1307d93f596f10dda36778`。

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

原测试仓库的 CMake 文件固定了 ARM SVE2 指令并手写 Abseil 库清单。为适配两种架构，基础版使用 `scripts/benchmark_project/CMakeLists.txt` 编译原仓库的 `.proto` 和 `benchmark_*.cpp`，通过两套私有安装的 CMake package 链接 Protobuf 与 Google Benchmark；不为任一架构强制专用指令。产物为本次任务 `benchmark-build/bm`。

构建前，`scripts/fix_fixtures.py` 只修改本次任务复制的测试工具头文件 `benchmark_common.h`：18 个随机生成器按数据类型和元素数独立使用固定种子；原已固定种子 42 的 String、Bytes 保持不变。改动不涉及 Protobuf 源码，也不改变原 168 个用例及测量循环。实际测试源码差异保存在 `benchmark_source.diff`。

## 调优版（aarch64 / 鲲鹏 950）

### 来源与版本

| 项目 | 值 |
|---|---|
| 仓库 | `https://gitcode.com/boostkit/protobuf.git` |
| 分支 | `dev_forJD_v33.0` |
| 固定 commit | `2b761929aca4026945905074658eac222e17307d` |
| 固定 tree | `f5dfc8a07086cbfd4ee8df96c9192d999bde8c02` |
| 发布版本 | BoostKit Protobuf `V1.0.1`（2026-06-18 提交，含 V1.0.0 varint 优化与 V1.0.1 Map/StringBlock 优化） |
| 上游基线 | Protobuf `v33.0`，commit `a79f2d2e9fadd75e94f3fe40a0399bf0a5d90551` |
| 相对上游改动 | 12 个文件，+772 / -4；全部是 `__aarch64__` 或 `__ARM_FEATURE_SVE2` 保护的新增路径 |
| 适用架构 | 调优内容仅 `aarch64` 鲲鹏 950（`CPU implementer 0x48`、`CPU part 0xd06`、`Features` 含 `sve2`）生效；x86_64 构建上游 stock 源码并标记调优未生效 |

调优内容（逐文件）：

| 文件 | 改动 |
|---|---|
| `src/google/protobuf/io/coded_stream.h` | packed varint 编码的 SVE2 内核（UInt32/SInt32/UInt64/SInt64；Int32 仍走通用 64 位路径） |
| `src/google/protobuf/parse_context.h` | packed varint 解码的 SVE2 内核 + aarch64 解码路径快路径 |
| `src/google/protobuf/generated_message_tctable_lite.cc` | map 与 repeated string 解析的 lookahead 预分配、`AppendString` 取代 `ReadString`、预取 |
| `src/google/protobuf/string_block.h` | 每线程 StringBlock 缓存 |
| `src/google/protobuf/map.h` | 跳过重复扩容检查的插入路径 |
| `src/google/protobuf/arena.h` | aarch64 分配对齐上限 16 字节 |
| `src/google/protobuf/message_lite.cc` | C++23 `std::string::resize_and_overwrite` 序列化路径 |

### 构建（实际命令）

参数取自 BoostKit 安装指南的 SVE2 调优配置；`-DCMAKE_CXX_STANDARD=23` 用于启用 `resize_and_overwrite`：

```bash
git init protobuf-source
git -C protobuf-source remote add origin https://gitcode.com/boostkit/protobuf.git
git -C protobuf-source fetch --depth 1 origin 2b761929aca4026945905074658eac222e17307d \
  || git -C protobuf-source fetch --depth 1 origin refs/heads/dev_forJD_v33.0
git -C protobuf-source checkout --detach FETCH_HEAD
test "$(git -C protobuf-source rev-parse HEAD)" = 2b761929aca4026945905074658eac222e17307d
test "$(git -C protobuf-source rev-parse 'HEAD^{tree}')" = f5dfc8a07086cbfd4ee8df96c9192d999bde8c02

cmake -S protobuf-source -B build -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_CXX_STANDARD=23 \
  -DCMAKE_CXX_FLAGS="-O3 -march=armv8.5-a+crc+sve+sve2+sve2-bitperm" \
  -Dprotobuf_BUILD_TESTS=OFF -Dprotobuf_BUILD_SHARED_LIBS=OFF \
  -Dprotobuf_FORCE_FETCH_DEPENDENCIES=ON \
  -DCMAKE_INSTALL_PREFIX=<本次任务的 install 目录>
cmake --build build --parallel "$(nproc)"
cmake --install build
<本次任务的 install 目录>/bin/protoc --version   # libprotoc 33.0
```

同一组 ISA 参数还传给 benchmark 工程：

```bash
cmake -S scripts/benchmark_project -B benchmark-build -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_CXX_FLAGS="-O3 -march=armv8.5-a+crc+sve+sve2+sve2-bitperm" \
  -DBENCHMARK_SOURCE_DIR=<本次任务的 AccLibBenchmark/protobuf-benchmark> \
  -DCMAKE_PREFIX_PATH="<install 目录>;<google-benchmark install 目录>"
cmake --build benchmark-build --parallel "$(nproc)"
```

原因：packed varint 的 SVE2 内核是 `coded_stream.h` / `parse_context.h` 中的内联代码，由生成的 `.pb.cc` 实例化。若只构建调优库、benchmark 仍用默认 `-march`，被测的生成代码会走非 SVE2 回退路径，库虽然调优但用例测不到。基础版不传这组参数，口径不变。

### 生效检查

构建阶段按顺序执行，任一不通过即返回 40（平台不支持返回 30），不会生成结果：

1. 平台门禁：`/proc/cpuinfo` 必须报 `CPU implementer: 0x48`、`CPU part: 0xd06`，且 `Features` 含 `sve2`；其他主机直接返回 30（可用 `PROTOBUF_OPTIMIZED_CPUINFO` 指向别的 cpuinfo 复现该分支）。
2. 源码固定：HEAD、tree 与上表一致，工作树干净，且五个调优标记（`AppendString`、`varint_encode32_sve`、`InsertNodeWithoutResizeCheck`、`SafeTlsBlockCache`、`resize_and_overwrite`）都在。
3. 编译参数：Protobuf 与 benchmark 两个 `CMakeCache.txt` 都包含 `-march=armv8.5-a+crc+sve+sve2+sve2-bitperm`。
4. SVE2 实际编入：`repeated_uint32/sint32/uint64/sint64.pb.cc.o` 反汇编合计必须出现 SVE 的 `z` 寄存器指令（这四个类型才有 SVE2 编码内核，`int32` 没有）；`libprotobuf.a` 反汇编必须出现 aarch64 预取 `prfm`。
5. 功能探针：`scripts/tuned_probe/` 用同一组编译参数、用调优后的 `protoc` 生成代码，对 10/100/1000/10000 四档做 packed int32/uint32/sint32/uint64、repeated string、`map<string,string>`、ASCII/中文 string 的序列化-反序列化往返，逐元素比对，并要求截断缓冲区必须解析失败；探针输出 `__ARM_FEATURE_SVE2=1` 与 `PROBE OK`。

证据文件：`optimized_evidence.txt`（来源、参数、反汇编计数）、`optimized_sve2_disassembly.txt`（命中的 SVE2 指令行）、`optimized_probe.txt`（探针完整输出）。`build_variant.json` 记录来源 commit/tree、上游基线、编译参数、已覆盖与未覆盖的调优路径：

```json
{
  "variant": "optimized",
  "software_version": "33.0",
  "architecture": "aarch64",
  "cpu": "implementer=0x48 part=0xd06 sve2",
  "source": {
    "repository": "https://gitcode.com/boostkit/protobuf.git",
    "ref": "dev_forJD_v33.0",
    "commit": "2b761929aca4026945905074658eac222e17307d",
    "tree": "f5dfc8a07086cbfd4ee8df96c9192d999bde8c02",
    "release": "V1.0.1",
    "upstream_base": {"tag": "v33.0", "commit": "a79f2d2e9fadd75e94f3fe40a0399bf0a5d90551"}
  },
  "optimization": {
    "kind": "kunpeng-aarch64-source-and-sve2",
    "cxx_standard": "23",
    "cxx_flags": ["-O3", "-march=armv8.5-a+crc+sve+sve2+sve2-bitperm"]
  }
}
```

`PROTOBUF_OPTIMIZED_SOURCE` 可指向 Runner 上预置的 git 仓库或 bundle 作为离线输入；仍然校验 HEAD、tree 和调优标记。

### 本用例覆盖到的调优路径

168 个用例只包含 Scalar、Repeated、String、Bytes，没有 map 字段，也没有 repeated string 字段：

| 调优路径 | 被测用例是否执行 | 依据 |
|---|---|---|
| SVE2 packed varint 编解码 | 部分：Repeated packed 共 64 项，其中序列化 16 项（`UInt32/SInt32/UInt64/SInt64` × 4 档）走 SVE2 编码，反序列化 32 项走 SVE2 解码；`Repeated_Int32` 序列化仍走通用路径 | 反汇编 + 探针 |
| aarch64 arena 对齐 | 是：所有用例都经过 Arena | 源码路径 |
| map 插入 / repeated string lookahead / StringBlock 缓存 | 否（无对应字段类型）；仅探针验证正确性 | 探针 |
| `resize_and_overwrite` | 否：用例调用 `SerializeToArray`，不经 `AppendPartialToString`；探针用 `SerializeToString` 覆盖 | 探针 |

因此调优版与基础版的差异主要体现在 packed 数值编解码；报告不应把 map/repeated string 的优化算作本套用例的收益。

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

## 与测试指导的对应关系

对照 `protobuf-benchmark-testing-guide.md`：

| 指导条目 | 本用例实现 | 差异 |
|---|---|---|
| §2.1 待测 Protobuf 安装前缀 | 私有目录安装，校验 `protoc --version`、头文件与运行时库同源 | 无 |
| §2.2 Google Benchmark v1.8.3 | 同一版本、同一 Release 配置构建 | 无 |
| §2.3 架构选项 | 基础版不强制 `-march`；调优版按厂商指导启用 SVE2，并在构建阶段校验 CPU | 基础版刻意不继承原仓库的 `-march=armv8.5-a+sve+sve2` |
| §3.2 依赖链接适配 | benchmark 工程用 `find_package(Protobuf CONFIG)` + `benchmark::benchmark` 目标 | 无 |
| §4 冒烟与正确性 | 列出 168 个用例；84 份 fixture 哈希；调优版另有往返探针与截断拒绝检查 | 未构建/运行 protobuf 自身单元测试（`protobuf_BUILD_TESTS=OFF`） |
| §5.2 正式测试参数 | `--benchmark_min_time=1s --benchmark_repetitions=5 --benchmark_display_aggregates_only=true`，保存 JSON | 未用 `taskset` 绑核 |
| §5.3 独立进程重复 | 未实现 | 只有同一进程内 5 次重复，没有多进程轮次 |
| §6.1 固定输入 | 18 个生成器按（类型、元素数）固定种子，String/Bytes 沿用种子 42，并落盘 84 份 fixture 哈希 | 无 |
| §6.2 条件一致 | 两架构同一构建脚本、同一依赖版本、同一测量参数；两侧分别构建 | 不做 A→B/B→A 交替（一次运行只构建一个变体） |
| §7 指标 | 取 `cpu_time` 中位数转 `ns/op`，方向 `lower_is_better`，按六类分组，排除 aggregate 行 | 无 |
| §8 上游脚本边界 | 不使用 `run.sh`/`extract_result.sh`，直接调用 `bm` 并保存 JSON | 与指导推荐一致 |

## 已知限制

- **调优版只在鲲鹏 950 上可用**：x86_64 或非 `0xd06` 的 aarch64 主机在构建阶段返回 30，不回退基础版；调优报告只比较同变体，不更新基础版基线。
- **调优路径覆盖不全**：见上表，map、repeated string、`resize_and_overwrite` 不由 168 个用例测量。
- **不绑核**：与仓库其他用例一致；绝对值不能与指导中 `taskset` 绑核的数字直接比较，跨架构只配对同名同参数指标。
- **单进程重复**：`--benchmark_repetitions=5` 不能替代独立进程重复；跨进程波动未在本用例中量化。

独立运行：

```bash
bash software/HPC/protobuf/protobuf_test.sh --version 33.0 \
  --results-dir /home/runner/protobuf-results

bash software/BaseLibsAndAcceleration/protobuf/protobuf_test.sh --version 33.0 --variant optimized \
  --results-dir /home/runner/protobuf-results/optimized
```
