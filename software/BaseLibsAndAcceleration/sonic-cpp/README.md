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
