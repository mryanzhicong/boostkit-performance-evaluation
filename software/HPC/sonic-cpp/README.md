# sonic-cpp 性能测试

源码固定为上游提交 `69deb02c099361139dd387eb6c7034a4836ce9b3`（简称 `69deb02`）。构建和测试参考
[BoostKit 快速入门](https://atomgit.com/boostkit/sonic-cpp/blob/master/docs/zh/quick_start.md)，
使用 sonic-cpp 自带的 `benchmark/bench`。软件入口为 `sonic_cpp_test.sh`；Framework 通过
`case.yaml` 分别调用构建、启动、测试和停止脚本。直接执行入口脚本也使用这些阶段函数。

正式与开发工作流提供 `base`、`optimized` 下拉选项，默认 `base`。基础版由
`scripts/builders/base.sh` 构建上游原版；调优版由 `scripts/builders/optimized.sh` 在同一个上游
提交上应用 BoostKit 鲲鹏 950 的 `950-sve2-256.patch`，并以 `-DENABLE_SVE2_256=ON` 重新编译同一个
`benchmark/bench`。启动、测试和停止阶段共用 `scripts/stages/` 下的脚本，两个变体的测试命令、数据、
场景和指标解析完全相同，只有构建产物不同。`scripts/common.sh` 提供阶段间一致的私有路径约定，结果
解析位于 `scripts/results/`。

当前清单仅声明 `69deb02` 一个版本，且上游以提交号为准；新增版本时必须确认上游提交存在，并保持
两种架构使用相同的上游源码提交。

## 构建

脚本将源码克隆到本次任务的私有 `PERF_WORK_DIR/sonic-cpp-source`，检出并核验 `69deb02`，然后构建
benchmark；不会安装或修改系统中的 sonic-cpp。缺少基础构建命令（`git`/`python3`/`cmake`/`make`/
`c++`/`tee`）时使用 `dnf` 安装，`PERF_PROXY` 非空时作为 `dnf` 代理。

```bash
git clone https://github.com/bytedance/sonic-cpp.git sonic-cpp-source
git -C sonic-cpp-source checkout --detach 69deb02
cmake -S sonic-cpp-source -B build -DBUILD_BENCH=ON
cmake --build build --target bench -j
```

产物是 `build/benchmark/bench`。以上路径由脚本放在本次任务的私有工作目录下。基础版在 x86_64 与
aarch64 上使用同一提交、同一构建选项（aarch64 为 `-march=armv8-a`），不打补丁、不启用
`ENABLE_SVE2_256`。

## 调优版（`optimized`，仅 aarch64）

调优内容就是 BoostKit 官网发布的鲲鹏 950 SVE2-256 补丁：它在 `include/sonic/internal/arch/`
下新增 `sve2-256/` 内核，改写 `simd_dispatch.h` 的派发与 `sonic_cpu_feature.h` 的特性判定，
并给 `set_arch_flags` 增加 `ENABLE_SVE2_256` 分支；测试工具、数据集、场景和指标解析全部沿用基础版。

| 项 | 值 |
|---|---|
| 调优输入 | `950-sve2-256.patch`，46,559 字节，SHA-256 `b02e9eae17410ca41e9b1f936862a075b1ff40dfc8caa6dfb1de32d9921badba` |
| 补丁来源 | `https://gitcode.com/boostkit/sonic-cpp` 的 `master` 分支（commit `35fc90beb089f6ce3218ea6bdc5f44a8941d6d91`，tree `ffe62bd7b367b8afd35190fd8e07b1aff04d1103`）；官方下载地址 `https://raw.gitcode.com/boostkit/sonic-cpp/raw/master/950-sve2-256.patch` |
| 仓库内副本 | `fixtures/950-sve2-256.patch`（只读随用例入库，构建时按上面的字节数与 SHA-256 校验；不从网络现取） |
| 基线源码 | 上游 `69deb02`（与基础版同一提交） |
| 打补丁后的源码树 | `473b2e1a25113793873218c41c83f70928ad171f`（等于 BoostKit `dev_sve2-256` 分支的源码树，已逐文件比对一致） |
| 构建选项 | 在基础版的基础上追加 `-DENABLE_SVE2_256=ON` |
| 生效隔离 | 补丁只作用于本次任务的私有克隆；基础版源码树保持上游原样 |

补丁、应用与构建的实际命令形态：

```bash
git clone https://github.com/bytedance/sonic-cpp.git sonic-cpp-source
git -C sonic-cpp-source checkout --detach 69deb02
sha256sum "${SCRIPT_DIR}/fixtures/950-sve2-256.patch"   # 必须等于 b02e9eae...
git -C "${SOURCE_DIR}" apply --check "${SCRIPT_DIR}/fixtures/950-sve2-256.patch"
git -C "${SOURCE_DIR}" apply "${SCRIPT_DIR}/fixtures/950-sve2-256.patch"
git -C "${SOURCE_DIR}" apply --reverse --check "${SCRIPT_DIR}/fixtures/950-sve2-256.patch"
git -C sonic-cpp-source add -A && git -C sonic-cpp-source write-tree   # 必须等于 473b2e1a...
cmake -S sonic-cpp-source -B build -DBUILD_BENCH=ON -DENABLE_SVE2_256=ON
cmake --build build --target bench -j
```

`-DENABLE_SVE2_256=ON` 使 `bench` 目标带上
`-march=armv8-a+sve+crc+sve2 -msve-vector-bits=256`（见
`build/benchmark/CMakeFiles/bench.dir/flags.make`）。

### 生效检查

构建在写 `build_variant.json` 之前依次验证，任一步失败都返回非零、不回退基础版：

1. 补丁字节数与 SHA-256 等于上表固定值；`git apply --check` 通过，应用后
   `git apply --reverse --check` 仍通过（排除半应用）。
2. `git write-tree` 得到 `473b2e1a25113793873218c41c83f70928ad171f`，证明源码树与 BoostKit
   发布的完全一致。
3. `build/benchmark/CMakeFiles/bench.dir/flags.make` 含 `-msve-vector-bits=256` 与 `+sve2`。
4. `objdump -d build/benchmark/bench` 中 SVE2 的 `match`/`histcnt` 指令数大于 0——与 BoostKit
   快速入门给出的判定方式一致（`objdump -d ./example | grep z0 | grep match`）。
5. 用正式 benchmark 过滤器跑一次极短探针（`--benchmark_filter=Sonic --benchmark_min_time=0.05s`），
   确认这颗 CPU 真的能执行 SVE2-256 代码（SIGILL 会在构建阶段暴露）。

构建日志与探针输出写入结果目录的 `build/build.log`、`build/sve2-probe.log`；
`build_variant.json` 记录补丁名称/大小/SHA-256、补丁所在分支与 commit/tree、打补丁后的源码树、
CMake 选项、编译参数、编译器版本与生效检查结果。实际版本仍由 `git rev-parse HEAD` 得到并等于请求
版本 `69deb02`（补丁不改变上游提交号）。

### 运行

```bash
gh workflow run performance-test-blue.yml --ref <分支> \
  -f software=sonic-cpp -f version=69deb02 \
  -f architecture=aarch64 -f variant=optimized -f update_baseline=false
```

独立运行：

```bash
bash software/HPC/sonic-cpp/sonic_cpp_test.sh \
  --version 69deb02 --variant optimized \
  --results-dir /home/runner/boostkit-perf/sonic-cpp/results/69deb02/optimized
```

调优版结果独立存放：正式归档位于
`/home/runner/boostkit-perf-result/HPC/sonic-cpp/69deb02/optimized/<时间戳_Run ID>/<架构>/`，
独立运行默认落在 `<软件目录>/results/69deb02/optimized/<run_id>/`。调优版只与 `optimized` 的
另一架构结果配对，不更新基础版 `baseline.json`，也不生成同架构 base→optimized 前后对照。

### 已知限制

- **仅 aarch64 且需鲲鹏 950**：补丁通过 `-march=armv8-a+sve+crc+sve2 -msve-vector-bits=256`
  静态选用 SVE2-256 内核，只在支持 256 位 SVE2 的处理器上可用。`EXPECTED_ARCH` 不是 aarch64 时
  构建返回 30；aarch64 但硬件不支持 256 位 SVE2 时，构建阶段的功能探针会失败（返回 40），不会
  退化成基础版，也不会写出“成功”的变体。
- **测试口径不变**：仍然 `--benchmark_filter=Sonic --benchmark_min_time=3s`、不绑核、不改变数据
  与场景集合，因此调优差异只来自构建产物。
- **不打补丁的对照**：本用例不提供同架构 base→optimized 对比报告；要看调优效果需分别运行两个
  变体或对比两架构各自的 `optimized` 结果。

## 测试与指标

`test` 阶段在源码目录运行参考文档的 Sonic 场景，最短测量时间为每项 3 秒，不绑核。脚本额外要求
Google Benchmark 写出 JSON，供 Framework 收集和校验：

```bash
build/benchmark/bench \
  --benchmark_filter=Sonic \
  --benchmark_min_time=3s \
  --benchmark_out_format=json \
  --benchmark_out=<结果目录>/benchmark.json
```

`scripts/results/parse_benchmark.py` 将 JSON 中每项 Sonic 测量的 `cpu_time` 统一换算为 ns，保留
原始场景名称、数值和单位，写入 `benchmark_sonic_cpp.json`。报告逐项比较耗时（越低越好），不计算
合成总分。若没有 Sonic 测量、出现重复场景或混入非 Sonic 场景，测试失败。两个 JSON 都是必需产物。

`start` 阶段只校验 `build/benchmark/bench` 存在且可执行（sonic-cpp 是 header-only 库，没有常驻
服务）；`stop` 阶段没有后台服务需要停止，只做结果保留。

## 独立运行与差异说明

可以脱离 Workflow 执行完整流程；脚本会依次执行 build、start、test、stop 并保存相同的产物。例如：

```bash
bash software/HPC/sonic-cpp/sonic_cpp_test.sh \
  --version 69deb02 --variant base \
  --results-dir /home/runner/boostkit-perf/sonic-cpp/results/69deb02
```

独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`。两种模式应使用不同的
`--results-dir`；不指定时，基础版保留现有结果路径，调优版位于该版本下的 `optimized/` 子目录。

正式工作流中基础版的 OBS 与 `performance-results` 路径不变；调优版归档到
`HPC/sonic-cpp/69deb02/optimized/<时间戳_Run ID>/`。两种模式的测试负载和指标解析共用，构建阶段
保存 `build_variant.json` 以标识实际选择。调优版不会更新基础版的 `baseline.json`。

与整机直跑的差异：本用例直接在 Runner 上构建和运行（不额外起容器），源码、构建和临时文件都在
`/home/runner/boostkit-perf/sonic-cpp/<run_id>` 下，测试结束由全局清理回收；构建期的外部依赖
（Google Benchmark、simdjson、yyjson、cJSON、jsoncpp）与基础版完全相同，都会在构建阶段联网拉取。
