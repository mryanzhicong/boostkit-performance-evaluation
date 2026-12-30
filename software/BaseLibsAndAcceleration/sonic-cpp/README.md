# sonic-cpp 性能测试

源码固定为上游提交 `69deb02c099361139dd387eb6c7034a4836ce9b3`（简称 `69deb02`）。构建和测试参考
[BoostKit 快速入门](https://atomgit.com/boostkit/sonic-cpp/blob/master/docs/zh/quick_start.md)，
使用 sonic-cpp 自带的 `benchmark/bench`。软件入口为 `sonic_cpp_test.sh`；Framework 通过
`case.yaml` 分别调用构建、启动、测试和停止脚本。直接执行入口脚本也使用这些阶段函数。

正式与开发工作流提供 `base`、`optimized` 下拉选项，默认 `base`。基础版由
`scripts/builders/base.sh` 构建上游原版；启动、测试和停止阶段共用 `scripts/stages/` 下的脚本，
`scripts/common.sh` 提供阶段间一致的私有路径约定，结果解析位于 `scripts/results/`。
调优版（`optimized`）的来源、构建与生效检查见 [README.optimize.md](README.optimize.md)。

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
aarch64 上使用同一提交、同一构建选项（aarch64 为 `-march=armv8-a`），不追加额外架构选项。

## 测试与指标

`test` 阶段在源码目录下运行参考文档的 Sonic 场景（`bench` 按相对工作目录加载 `testdata/`），
最短测量时间为每项 3 秒，不绑核。脚本额外要求 Google Benchmark 写出 JSON，供 Framework 收集和
校验：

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

独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`；两种模式应使用不同的
`--results-dir`。不指定时，基础版结果落在 `<软件目录>/results/69deb02/<run_id>/`，调优版位于该
版本下的 `optimized/` 子目录；`--keep-workdir` 可保留本次任务的私有构建目录以便排查。

正式工作流中基础版的 OBS 与 `performance-results` 路径不变；构建阶段保存 `build_variant.json`
以标识实际选择。

与整机直跑的差异：本用例直接在 Runner 上构建和运行（不额外起容器），源码、构建和临时文件都在
`/home/runner/boostkit-perf/sonic-cpp/<run_id>` 下，测试结束由全局清理回收；构建期需要联网拉取
外部依赖（Google Benchmark、simdjson、yyjson、cJSON、jsoncpp）。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`43343305031-1`（结果目录时间 2026-11-13 09:26:09 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43343305031（attempt 1）
- 版本记录时间：`2026-11-13T01:21:15Z`
- 版本：请求 `69deb02` / 实际 `69deb02`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：bench 69deb02
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/sonic-cpp/69deb02/2026-11-13-09-26-09_43343305031-1/aarch64/normalized_result.json）

指标总数：47 项（全部列出，无截断）

#### 其他指标

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| book/Decode_SonicDyn | 610.7506081666031 | ns | 越小越好 |
| book/Encode_SonicDyn | 455.2051289496073 | ns | 越小越好 |
| book/Find_SonicDyn | 199.49383385863982 | ns | 越小越好 |
| book/Stat_SonicDyn | 92.16815142906285 | ns | 越小越好 |
| canada/Decode_SonicDyn | 3743005.641711229 | ns | 越小越好 |
| canada/Encode_SonicDyn | 4297888.741043998 | ns | 越小越好 |
| canada/Find_SonicDyn | 378052.72371464164 | ns | 越小越好 |
| canada/Stat_SonicDyn | 470916.61842252954 | ns | 越小越好 |
| citm_catalog/Decode_SonicDyn | 1123131.7170366393 | ns | 越小越好 |
| citm_catalog/Encode_SonicDyn | 408014.29029749165 | ns | 越小越好 |
| citm_catalog/Find_SonicDyn | 248201.2762062236 | ns | 越小越好 |
| citm_catalog/SonicOnDemand_Fronter | 16967.51897508322 | ns | 越小越好 |
| citm_catalog/Stat_SonicDyn | 147550.97698119804 | ns | 越小越好 |
| fgo/Decode_SonicDyn | 58118064.925373115 | ns | 越小越好 |
| fgo/Encode_SonicDyn | 42654630.10309279 | ns | 越小越好 |
| fgo/Find_SonicDyn | 28165485.033557065 | ns | 越小越好 |
| fgo/Stat_SonicDyn | 12351357.859237542 | ns | 越小越好 |
| github_events/Decode_SonicDyn | 41998.91208077172 | ns | 越小越好 |
| github_events/Encode_SonicDyn | 16266.767861015569 | ns | 越小越好 |
| github_events/Find_SonicDyn | 13362.288038496781 | ns | 越小越好 |
| github_events/Stat_SonicDyn | 4301.538459175845 | ns | 越小越好 |
| gsoc-2018/Decode_SonicDyn | 1124858.0819716055 | ns | 越小越好 |
| gsoc-2018/Encode_SonicDyn | 587112.8154929575 | ns | 越小越好 |
| gsoc-2018/Find_SonicDyn | 1419324.979702301 | ns | 越小越好 |
| gsoc-2018/Stat_SonicDyn | 62260.2048201707 | ns | 越小越好 |
| lottie/Decode_SonicDyn | 571212.9975362715 | ns | 越小越好 |
| lottie/Encode_SonicDyn | 581556.4479354911 | ns | 越小越好 |
| lottie/Find_SonicDyn | 266150.4377296328 | ns | 越小越好 |
| lottie/Stat_SonicDyn | 163252.4308277386 | ns | 越小越好 |
| otfcc/Decode_SonicDyn | 121351398.12500006 | ns | 越小越好 |
| otfcc/Encode_SonicDyn | 95149725.9090908 | ns | 越小越好 |
| otfcc/Find_SonicDyn | 985582092.4999961 | ns | 越小越好 |
| otfcc/Stat_SonicDyn | 41546917.20000017 | ns | 越小越好 |
| poet/Decode_SonicDyn | 1531397.0573201897 | ns | 越小越好 |
| poet/Encode_SonicDyn | 628103.8848057606 | ns | 越小越好 |
| poet/Find_SonicDyn | 232606.69077361445 | ns | 越小越好 |
| poet/Stat_SonicDyn | 101157.01311491178 | ns | 越小越好 |
| twitter/Decode_SonicDyn | 178759.74725087374 | ns | 越小越好 |
| twitter/Encode_SonicDyn | 67563.12042323944 | ns | 越小越好 |
| twitter/Find_SonicDyn | 71603.73871346172 | ns | 越小越好 |
| twitter/SonicOnDemand_Normal | 31782.848221373762 | ns | 越小越好 |
| twitter/SonicOnDemand_NotFound | 31446.391229630517 | ns | 越小越好 |
| twitter/Stat_SonicDyn | 19123.3071163778 | ns | 越小越好 |
| twitterescaped/Decode_SonicDyn | 388164.4226498891 | ns | 越小越好 |
| twitterescaped/Encode_SonicDyn | 167911.44664664642 | ns | 越小越好 |
| twitterescaped/Find_SonicDyn | 190328.7025187202 | ns | 越小越好 |
| twitterescaped/Stat_SonicDyn | 50879.58413106173 | ns | 越小越好 |


### x86_64 · base 变体

- 运行：`43343305031-1`（结果目录时间 2026-11-13 09:26:09 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43343305031（attempt 1）
- 版本记录时间：`2026-11-13T01:16:37Z`
- 版本：请求 `69deb02` / 实际 `69deb02`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：bench 69deb02
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/sonic-cpp/69deb02/2026-11-13-09-26-09_43343305031-1/x86_64/normalized_result.json）

指标总数：47 项（全部列出，无截断）

#### 其他指标

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| book/Decode_SonicDyn | 485.56552921499906 | ns | 越小越好 |
| book/Encode_SonicDyn | 349.382480986864 | ns | 越小越好 |
| book/Find_SonicDyn | 167.9052165975578 | ns | 越小越好 |
| book/Stat_SonicDyn | 88.08969348769782 | ns | 越小越好 |
| canada/Decode_SonicDyn | 2040248.7786407743 | ns | 越小越好 |
| canada/Encode_SonicDyn | 3716374.2753759488 | ns | 越小越好 |
| canada/Find_SonicDyn | 486942.66063558124 | ns | 越小越好 |
| canada/Stat_SonicDyn | 538793.7111139313 | ns | 越小越好 |
| citm_catalog/Decode_SonicDyn | 579636.7489285218 | ns | 越小越好 |
| citm_catalog/Encode_SonicDyn | 275517.4736186661 | ns | 越小越好 |
| citm_catalog/Find_SonicDyn | 200597.09176537773 | ns | 越小越好 |
| citm_catalog/SonicOnDemand_Fronter | 9323.90881816708 | ns | 越小越好 |
| citm_catalog/Stat_SonicDyn | 135870.6686647971 | ns | 越小越好 |
| fgo/Decode_SonicDyn | 40719686.12790697 | ns | 越小越好 |
| fgo/Encode_SonicDyn | 33230285.95200003 | ns | 越小越好 |
| fgo/Find_SonicDyn | 22905567.737704907 | ns | 越小越好 |
| fgo/Stat_SonicDyn | 12395048.805309748 | ns | 越小越好 |
| github_events/Decode_SonicDyn | 21904.598037170654 | ns | 越小越好 |
| github_events/Encode_SonicDyn | 11984.693147972925 | ns | 越小越好 |
| github_events/Find_SonicDyn | 9126.695729660554 | ns | 越小越好 |
| github_events/Stat_SonicDyn | 4801.321402324736 | ns | 越小越好 |
| gsoc-2018/Decode_SonicDyn | 579535.2338274004 | ns | 越小越好 |
| gsoc-2018/Encode_SonicDyn | 297895.03694440477 | ns | 越小越好 |
| gsoc-2018/Find_SonicDyn | 1014090.4047731587 | ns | 越小越好 |
| gsoc-2018/Stat_SonicDyn | 57636.01935138572 | ns | 越小越好 |
| lottie/Decode_SonicDyn | 415844.17607446987 | ns | 越小越好 |
| lottie/Encode_SonicDyn | 480387.42174352123 | ns | 越小越好 |
| lottie/Find_SonicDyn | 225844.14016331878 | ns | 越小越好 |
| lottie/Stat_SonicDyn | 158052.61023297612 | ns | 越小越好 |
| otfcc/Decode_SonicDyn | 93726531.74358976 | ns | 越小越好 |
| otfcc/Encode_SonicDyn | 83505512.44000001 | ns | 越小越好 |
| otfcc/Find_SonicDyn | 666921878.4999961 | ns | 越小越好 |
| otfcc/Stat_SonicDyn | 53223891.48101243 | ns | 越小越好 |
| poet/Decode_SonicDyn | 783010.8014171172 | ns | 越小越好 |
| poet/Encode_SonicDyn | 457711.43875326903 | ns | 越小越好 |
| poet/Find_SonicDyn | 174660.43835787434 | ns | 越小越好 |
| poet/Stat_SonicDyn | 100163.76952612631 | ns | 越小越好 |
| twitter/Decode_SonicDyn | 94366.47701949865 | ns | 越小越好 |
| twitter/Encode_SonicDyn | 51622.004256491135 | ns | 越小越好 |
| twitter/Find_SonicDyn | 51689.58186188866 | ns | 越小越好 |
| twitter/SonicOnDemand_Normal | 15901.417383017106 | ns | 越小越好 |
| twitter/SonicOnDemand_NotFound | 15780.113875634046 | ns | 越小越好 |
| twitter/Stat_SonicDyn | 17162.72301549679 | ns | 越小越好 |
| twitterescaped/Decode_SonicDyn | 254698.3271357093 | ns | 越小越好 |
| twitterescaped/Encode_SonicDyn | 134821.4846361534 | ns | 越小越好 |
| twitterescaped/Find_SonicDyn | 138608.24580046936 | ns | 越小越好 |
| twitterescaped/Stat_SonicDyn | 44918.68383102465 | ns | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
