# sonic-cpp 69deb02 调优版（optimized，aarch64 鲲鹏 950 SVE2-256）

本文件只描述 `optimized` 变体。基础版（`base`）的构建、测试、指标、产物与独立运行见主
[README.md](README.md)。

调优版与基础版的上游提交、测试负载和指标解析完全相同，**唯一差异在构建**：在同一个上游提交
`69deb02` 的任务私有克隆上应用 BoostKit 鲲鹏 950 的 `950-sve2-256.patch`，再以
`-DENABLE_SVE2_256=ON` 重新编译同一个 `benchmark/bench`，使 `bench` 带上
`-march=armv8-a+sve+crc+sve2 -msve-vector-bits=256`。测试命令
（`--benchmark_filter=Sonic --benchmark_min_time=3s`，不绑核）、数据（源码目录下的 `testdata/`）、
场景集合、预热/采样方式，以及 `scripts/results/parse_benchmark.py` 的解析与指标定义（每项
`cpu_time` 换算为 ns、逐项比较、越低越好）全部与基础版共用。

本用例不起容器：构建与测试都直接在 Runner 上执行，源码、构建和临时文件都位于本次任务的私有
`PERF_WORK_DIR` 下（见主 README 的“与整机直跑的差异”）。因此下文命令是 `scripts/builders/optimized.sh`
在 Runner 上实际执行的形态，没有 `docker exec` 包装。

## 调优输入与来源

| 项 | 值 |
|---|---|
| 调优输入 | `950-sve2-256.patch`，46,559 字节，SHA-256 `b02e9eae17410ca41e9b1f936862a075b1ff40dfc8caa6dfb1de32d9921badba` |
| 补丁来源 | `https://gitcode.com/boostkit/sonic-cpp` 的 `master` 分支（commit `35fc90beb089f6ce3218ea6bdc5f44a8941d6d91`，tree `ffe62bd7b367b8afd35190fd8e07b1aff04d1103`）；官方下载地址 `https://raw.gitcode.com/boostkit/sonic-cpp/raw/master/950-sve2-256.patch` |
| 仓库内副本 | `fixtures/950-sve2-256.patch`（只读随用例入库，构建时按上面的字节数与 SHA-256 校验；不从网络现取） |
| 基线源码 | 上游 `69deb02`（与基础版同一提交），`https://github.com/bytedance/sonic-cpp.git` |
| 打补丁后的源码树 | `473b2e1a25113793873218c41c83f70928ad171f`（等于 BoostKit `dev_sve2-256` 分支的源码树，已逐文件比对一致） |
| 构建选项 | 在基础版的基础上追加 `-DENABLE_SVE2_256=ON` |
| 适用架构 | 调优仅 aarch64（且需要支持 256 位 SVE2 的鲲鹏 950）生效；`x86_64` 构建上游 stock 并标记 `tuned_paths_effective=false` |
| 生效隔离 | 补丁只作用于本次任务的私有克隆；基础版源码树保持上游原样 |

补丁内容（按补丁文件逐条核对）：在 `include/sonic/internal/arch/` 下新增 `sve2-256/` 内核
（`base.h`、`itoa.h`、`quote.h`、`simd.h`、`skip.h`、`str2int.h`）；改写 `simd_dispatch.h` 的派发
（新增 `SONIC_HAVE_SVE2_256` → `sve2_256::` 分支）与 `sonic_cpu_feature.h` 的特性判定
（`__ARM_FEATURE_SVE2` 且 `__ARM_FEATURE_SVE_BITS == 256` 时定义 `SONIC_HAVE_SVE2_256`）；给
`cmake/set_arch_flags.cmake` 的 `set_arch_flags` 增加 `ENABLE_SVE2_256` 分支；另涉及
`include/sonic/dom/parser.h`、`include/sonic/internal/arch/common/arm_common/quote.h` 与
`include/sonic/internal/ftoa.h`。这些改动只影响编译期选中的内核，测试工具、数据集、场景和指标
解析全部沿用基础版。

## 构建（Runner 上的实际命令）

```bash
# 0) 优化逻辑隔离：非 aarch64 直接回退到基础版构建上游原版，并写出带
#    tuned_paths_effective=false 的 build_variant.json（不再返回 30）；
#    缺失的基础命令用 dnf 安装（root 直接执行，否则 sudo -n）
#    git/python3/cmake/make/c++/tee；校验另需 sha256sum(coreutils) 与 objdump(binutils)
#    PERF_PROXY 非空时作为 dnf 代理

# 1) 补丁校验（在任何克隆之前，避免带着坏补丁跑完整构建）
wc -c < "${SCRIPT_DIR}/fixtures/950-sve2-256.patch"        # 必须等于 46559
sha256sum "${SCRIPT_DIR}/fixtures/950-sve2-256.patch" | awk '{print $1}'
#   必须等于 b02e9eae17410ca41e9b1f936862a075b1ff40dfc8caa6dfb1de32d9921badba

# 2) 私有源码副本（每个任务一份，不复用、不安装到系统）
git clone "${SONIC_CPP_SOURCE_URL}" "${SOURCE_DIR}"
git -C "${SOURCE_DIR}" checkout --detach "${SONIC_CPP_REVISION}"   # 69deb02c...

# 3) 打补丁（只在私有副本上）
git -C "${SOURCE_DIR}" apply --check "${SCRIPT_DIR}/fixtures/950-sve2-256.patch"
git -C "${SOURCE_DIR}" apply "${SCRIPT_DIR}/fixtures/950-sve2-256.patch"
git -C "${SOURCE_DIR}" apply --reverse --check "${SCRIPT_DIR}/fixtures/950-sve2-256.patch"

# 4) 源码树校验：69deb02 + 补丁 必须与 BoostKit 发布的树逐字节一致
git -C "${SOURCE_DIR}" add -A
git -C "${SOURCE_DIR}" write-tree     # 必须等于 473b2e1a25113793873218c41c83f70928ad171f

# 5) 构建（与基础版同一目标，仅多一个开关）
cmake -S "${SOURCE_DIR}" -B "${BUILD_DIR}" -DBUILD_BENCH=ON -DENABLE_SVE2_256=ON
cmake --build "${BUILD_DIR}" --target bench -j      # 输出 tee 到 ${RESULTS_DIR}/build/build.log
```

其中 `SCRIPT_DIR` 是 `software/BaseLibsAndAcceleration/sonic-cpp`，`SOURCE_DIR` 为
`${PERF_WORK_DIR}/sonic-cpp-source`，`BUILD_DIR` 为 `${PERF_WORK_DIR}/build`，最终产物仍是
`${BUILD_DIR}/benchmark/bench`。`-DENABLE_SVE2_256=ON` 使 `bench` 目标带上
`-march=armv8-a+sve+crc+sve2 -msve-vector-bits=256`（见
`${BUILD_DIR}/benchmark/CMakeFiles/bench.dir/flags.make`）。

aarch64 调优路径上任一检查或构建失败都返回非零，也不会写出“成功”的调优 `build_variant.json`
（该文件只在全部生效检查通过后才写入）；非 aarch64 走 stock 回退，返回 0 并写入显式标记。
实际返回码与脚本一致：

| 失败点 | 返回码 |
|---|---|
| `PERF_VARIANT` 不是 `base`/`optimized`（`validate_variant`） | 10 |
| 请求版本不是 `69deb02` | 10 |
| 期望架构或 Runner 不是 aarch64（`sonic_cpp_optimized_is_aarch64` 为假） | 0（构建上游 stock，写 `tuned_paths_effective=false`） |
| `EXPECTED_ARCH` 与 Runner 实际架构不一致（`check_architecture`） | 20 |
| 基础命令或 `sha256sum`/`objdump` 缺失且无法安装 | 30 |
| `SOURCE_DIR`/`BUILD_DIR` 已存在（工作目录不干净） | 20 |
| 补丁缺失、字节数或 SHA-256 不符 | 30 |
| `git clone`/`checkout` 失败 | 30 |
| `git apply --check`、`git apply`、`git apply --reverse --check` 失败 | 40 |
| `git write-tree` 不等于 `473b2e1a…` | 40 |
| `git rev-parse HEAD` 不等于 `69deb02`（`report_actual_version`） | 40 |
| CMake 配置/编译失败，或 `bench` 未产出 | 40 |
| `flags.make` 缺少 `-msve-vector-bits=256` 或 `+sve2` | 40 |
| `objdump` 中 SVE2 指令数为 0 | 40 |
| SVE2-256 运行探针失败 | 40 |
| 写 `build_variant.json` 失败 | 40 |

构建日志与探针日志分别写入 `${RESULTS_DIR}/build/build.log` 与
`${RESULTS_DIR}/build/sve2-probe.log`。

## 生效检查

构建阶段在写 `build_variant.json` 之前依次验证以下五项，全部通过才算生效：

1. **补丁身份**：文件存在且非空，`wc -c` 等于 46,559 字节，`sha256sum` 等于 `b02e9eae…`。
2. **补丁完整应用**：`git apply --check` 通过；应用后 `git apply --reverse --check` 仍通过
   （排除半应用或冲突残留）；`git write-tree` 得到 `473b2e1a25113793873218c41c83f70928ad171f`，
   证明私有源码树与 BoostKit 发布的完全一致。
3. **编译参数**：`grep -q -- "-msve-vector-bits=256"` 与 `grep -q -- "+sve2"` 同时命中
   `${BUILD_DIR}/benchmark/CMakeFiles/bench.dir/flags.make`。
4. **产物里有 SVE2 指令**：`objdump -d "${BENCHMARK_BIN}" | grep -cE '\b(nmatch|match|histcnt|bdep)\b'`
   结果 ≥ 1，与 BoostKit 快速入门的判定方式一致（`objdump -d ./example | grep z0 | grep match`）。
   计数会写入 `build_variant.json` 的 `verification.sve2_match_instructions`。
5. **硬件真的能执行**：在 `SOURCE_DIR` 下用正式 benchmark 过滤器跑一次极短探针

   ```bash
   cd "${SOURCE_DIR}"
   "${BENCHMARK_BIN}" --benchmark_filter=Sonic --benchmark_min_time=0.05s
   ```

   探针必须退出 0 且输出中含 `Sonic`；SIGILL 会在这里暴露，而不是等到测试阶段。

编译成功、甚至 `flags.make` 里有开关都不算生效：第 4、5 项分别证明内核被编进产物、这颗 CPU 能
执行它。全部通过后写出的 `build_variant.json` 记录补丁名称/字节数/SHA-256、补丁仓库/分支/
commit/tree、基线提交、打补丁后的源码树、CMake 选项、编译参数、编译器路径与版本，以及上述生效
检查结果。实际版本仍由 `git rev-parse HEAD` 得到并等于请求版本 `69deb02`（补丁不改变上游提交号），
并写入 `actual-version.txt`。

## 运行

正式工作流：

```bash
gh workflow run performance-test-blue.yml --ref <分支> \
  -f software=sonic-cpp -f version=69deb02 \
  -f architecture=aarch64 -f variant=optimized -f update_baseline=false
```

`architecture` 可选 `all`：x86_64 一路构建上游 stock、aarch64 一路构建 SVE2-256 调优产物，两者分别落在各自架构目录；`update_baseline` 保持 `false`。

独立运行：

```bash
bash software/BaseLibsAndAcceleration/sonic-cpp/sonic_cpp_test.sh \
  --version 69deb02 --variant optimized \
  --results-dir /home/runner/boostkit-perf/sonic-cpp/results/69deb02/optimized
```

调优版结果独立存放：正式归档位于
`/home/runner/boostkit-perf-result/HPC/sonic-cpp/69deb02/optimized/<时间戳_Run ID>/<架构>/`；
独立运行不指定 `--results-dir` 时默认落在
`<软件目录>/results/69deb02/optimized/<run_id>/`（`scripts/common.sh` 的路径约定）。独立运行时
私有构建目录默认为 `/home/runner/boostkit-perf/sonic-cpp/local-<run_id>`，`--keep-workdir` 可保留。

调优版不与基础版混合：结果只与同样标记为 `optimized` 的结果配对，不写入也不更新基础版的
`baseline.json`。`dispatch.sh` 在构建成功后不会覆盖 builder 已写好的 `build_variant.json`，因此
调优版的补丁与源码树溯源信息得以保留。

## 结果与比较口径

- 指标定义与主 README 完全相同：`scripts/results/parse_benchmark.py` 把 Google Benchmark JSON 中
  每项 Sonic 的 `cpu_time` 换算为 ns，保留原始场景名称、数值与单位，写入
  `benchmark_sonic_cpp.json`；报告逐项比较耗时（越低越好），不计算合成总分，`benchmark.json` 与
  `benchmark_sonic_cpp.json` 都是必需产物。
- 调优版结果与基础版结果分组保存，路径上带 `optimized/`，不覆盖基础版结果，也不生成同架构
  base→optimized 前后对照。
- `x86_64` 的 optimized 运行是上游 stock（`tuned_paths_effective=false`），不能与 aarch64 的
  SVE2-256 结果配对比较调优收益。要评估调优效果，需在同一台鲲鹏 950 上分别运行 `base` 与
  `optimized` 两个变体后对比。

## 与基础版的差异 / 不变项

差异（只涉及构建与激活）：

- 构建入口：`scripts/builders/dispatch.sh` 在 `variant=optimized` 时调用
  `scripts/builders/optimized.sh`（基础版调用 `base.sh`）。
- 源码状态：私有克隆上多应用一次 `950-sve2-256.patch`，`git write-tree` 变为 `473b2e1a…`。
- 构建选项：多一个 `-DENABLE_SVE2_256=ON`，`bench` 的编译参数变为
  `-march=armv8-a+sve+crc+sve2 -msve-vector-bits=256`。
- 架构隔离：调优仅 aarch64；其他架构由 optimized 入口回退到上游 stock，并在 `build_variant.json`
  标记 `tuned_paths_effective=false`。
- 构建阶段的附加校验：补丁字节数/SHA-256、反向应用检查、源码树、`flags.make`、`objdump`、
  运行探针；基础版没有这些步骤。
- 产物元数据：`build_variant.json` 由 builder 写全量溯源信息；基础版由 `dispatch.sh` 补一份最小
  标识。
- 结果落点：`optimized/` 子目录。

不变项：上游提交 `69deb02`、`benchmark/bench` 目标、测试命令与过滤器、`--benchmark_min_time=3s`、
不绑核、数据与场景集合、`start`/`stop` 阶段（`start` 只校验 `bench` 可执行，`stop` 无后台服务）、
`parse_benchmark.py` 解析与指标单位/方向、独立入口 `sonic_cpp_test.sh` 的阶段接线。

## 已知限制

- **仅 aarch64 且需鲲鹏 950**：补丁通过
  `-march=armv8-a+sve+crc+sve2 -msve-vector-bits=256` 在编译期静态选用 SVE2-256 内核，不是运行时
  派发，因此只在支持 256 位 SVE2 的处理器上可用；不支持时会 SIGILL，不会退化成基础版。
  `EXPECTED_ARCH` 或 Runner 不是 aarch64 时不再报错，而是构建上游 stock（优化未生效）；
  aarch64 但硬件不支持 256 位 SVE2 时，构建阶段的功能探针失败（返回 40）。
- **测试口径不变**：仍为 `--benchmark_filter=Sonic --benchmark_min_time=3s`、不绑核、不改变数据
  与场景集合，因此两个变体的差异只来自构建产物。
- **不提供同架构前后对照**：本用例不生成 base→optimized 对比报告；要看调优效果需分别运行两个
  变体或对比两架构各自的结果。
- **构建依赖联网**：外部依赖（Google Benchmark、simdjson、yyjson、cJSON、jsoncpp）与基础版相同，
  在构建阶段联网拉取；另外校验步骤需要 `sha256sum`（coreutils）与 `objdump`（binutils）。
- **与整机直跑一致**：不额外起容器，构建与测试共用 Runner 的资源与调度，结果会受 Runner 负载
  影响；两种变体都不绑核。

## 参考

- 主文档（基础版）：[README.md](README.md)
- BoostKit 快速入门：
  [sonic-cpp quick_start](https://atomgit.com/boostkit/sonic-cpp/blob/master/docs/zh/quick_start.md)
- 补丁仓库：`https://gitcode.com/boostkit/sonic-cpp`（`master`，commit
  `35fc90beb089f6ce3218ea6bdc5f44a8941d6d91`）
- 官方补丁下载：`https://raw.gitcode.com/boostkit/sonic-cpp/raw/master/950-sve2-256.patch`
- 上游源码：`https://github.com/bytedance/sonic-cpp`（提交 `69deb02`）
