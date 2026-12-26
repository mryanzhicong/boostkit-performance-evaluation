# Zstd 1.5.7 测试说明

本用例在 x86_64 和 aarch64 上使用同一份 Silesia 数据、同一组 lzbench 参数，
测试 Zstd 1.5.7 的 5 级压缩和解压性能。Framework 根据 `case.yaml` 调用
`scripts/builders/dispatch.sh` 构建，再调用 `scripts/stages/` 中的启动、测试和停止函数。

基础版完整构建位于 `scripts/builders/base.sh`，默认使用该版本。`optimized` 构建
入口位于 `scripts/builders/optimized.sh`，目前留空并在构建阶段明确失败，不会回退
基础版。独立运行可传 `--variant base|optimized`；基础版结果路径不变，调优版结果
位于版本目录下的 `optimized/`。两种模式共用测试命令，结果处理脚本位于
`scripts/results/`。

## 构建和安装

脚本缺少依赖时通过 `dnf` 安装；非 root 用户使用 `sudo -n dnf`。源码和构建
结果只存于本次运行的 `/home/runner/boostkit-perf/zstd/` 子目录，不安装到系统路径。

```bash
git clone --branch v1.5.7 --depth 1 https://github.com/facebook/zstd.git zstd-source
git clone --branch v2.2 --depth 1 https://github.com/inikep/lzbench.git lzbench-source
diff -qr zstd-source/lib lzbench-source/lz/zstd/lib
make -C lzbench-source -j4 BUILD_STATIC=0 DONT_BUILD_DENSITY=1
```

lzbench v2.2 自带 Zstd 1.5.7 源码。构建前必须确认其 `lib` 目录与官方
v1.5.7 源码逐文件一致；随后 lzbench 编译这份源码。`DONT_BUILD_DENSITY=1`
只跳过与本测试无关的 Rust Density 编解码器。

## 数据与测试

脚本优先读取 `/home/runner/software/zstd/silesia.tar`。若不存在，则从
`https://wanos.co/assets/silesia.tar` 下载到本次私有工作目录。测试前核验
SHA-256：`ea122ed051dc7a6c58d2bb56bb05b34d9f1537c4dc9e71519142e2ca8cd6338d`。

测试命令沿用 [lzbench 使用示例](https://atomgit.com/boostkit/snappy/blob/master/docs/zh/quick_start.md#%E4%BD%BF%E7%94%A8%E7%A4%BA%E4%BE%8B%E4%BD%BF%E7%94%A8lzbench%E8%BF%9B%E8%A1%8C%E6%80%A7%E8%83%BD%E6%B5%8B%E8%AF%95)
的块大小、时长和数据集，只将编解码器选项换为 Zstd 5 级：

```bash
./lzbench -ezstd,5 -b4 -t20u20 silesia.tar
```

`-b4` 指定 4 KiB 数据块；`-t20u20` 分别给压缩和解压约 20 秒测量时间。
Zstd 不启动后台服务。可在仓库根目录独立运行完整流程：

```bash
bash software/HPC/zstd/zstd_test.sh \
  --version 1.5.7 \
  --results-dir /home/runner/boostkit-perf/zstd/results/1.5.7
```

## 指标与输出

`benchmark_lzbench.txt` 保存完整原始输出，`benchmark_zstd.json` 保存解析后的
数值、实际命令和数据校验值。报告只列出这一条命令的三项结果：

| 指标 | lzbench 原始列 | 单位 | 优化方向 |
|---|---|---|---|
| 压缩吞吐 | `Compress.` | MB/s | 越大越好 |
| 解压吞吐 | `Decompress.` | MB/s | 越大越好 |
| 压缩后大小比例 | `Ratio` | % | 越小越好 |

只有完整的 Zstd 1.5.7 5 级结果且运行参数一致时才生成结构化指标。独立运行
另会生成环境、构建、状态和报告文件；Framework 负责跨架构结果汇总。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`43299239650-1`（结果目录时间 2026-11-13 04:40:44 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43299239650（attempt 1）
- 版本记录时间：`2026-11-12T20:31:03Z`
- 版本：请求 `1.5.7` / 实际 `1.5.7`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：lzbench 2.2
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/zstd/1.5.7/2026-11-13-04-40-44_43299239650-1/aarch64/normalized_result.json）

指标总数：3 项（全部列出，无截断）

#### 其他指标

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| compressed_size_ratio | 41.41 | % | 越小越好 |
| compression_throughput | 98.4 | MB/s | 越大越好 |
| decompression_throughput | 606.0 | MB/s | 越大越好 |


### x86_64 · base 变体

- 运行：`43299239650-1`（结果目录时间 2026-11-13 04:40:44 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43299239650（attempt 1）
- 版本记录时间：`2026-11-12T20:30:49Z`
- 版本：请求 `1.5.7` / 实际 `1.5.7`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：lzbench 2.2
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/zstd/1.5.7/2026-11-13-04-40-44_43299239650-1/x86_64/normalized_result.json）

指标总数：3 项（全部列出，无截断）

#### 其他指标

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| compressed_size_ratio | 41.41 | % | 越小越好 |
| compression_throughput | 109.0 | MB/s | 越大越好 |
| decompression_throughput | 816.0 | MB/s | 越大越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

