# x264 开箱编码性能测试

测试版本为 `0.165.3223`。入口是 `x264_test.sh`，四阶段函数由 `case.yaml` 声明。测试场景参考[开箱测试方案](https://atomgit.com/weixin_51237760/tasks/tree/main/2026/0924-x264%E3%80%81x265%E5%BC%80%E7%AE%B1)。

正式与开发工作流提供 `base`、`optimized` 下拉选项，默认 `base`。基础版调用
`scripts/builders/base.sh` 从固定提交的源码压缩包编译；调优版入口位于
`scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建阶段明确失败，
不会退回基础版。启动、测试和停止阶段共用 `scripts/stages/` 下的脚本；
`scripts/common.sh` 提供阶段间一致的私有路径与运行时初始化，独立运行环境收集
位于 `scripts/results/`。未修改的参考脚本 `fps-encode-x264.sh`、`score-x264.sh`
保留在 `scripts/` 原位，由 Media 级测试锁定逐字节原版。

## 构建与安装

源码固定为 VideoLAN x264 的 `0480cb05` 提交（版本 `0.165.3223`）。
脚本参考 openEuler x264 Dockerfile，从
[GitHub 镜像](https://github.com/mirror/x264/archive/0480cb05.tar.gz)获取源码压缩包，
不访问需要人机验证的 VideoLAN Git 仓库。下载后校验 SHA-256：
`d0967a1348c85dfde363bb52610403be898171493100561efa0dd05d5fd1ae50`。

Runner 已有 `/home/runner/software/x264/x264-0480cb05.tar.gz` 时优先使用该离线包，
同样必须通过校验；不存在时联网下载。缺少构建命令时用 `dnf` 安装，
x86_64 还需要 NASM；`PERF_PROXY` 非空时作为 dnf 代理。

关键命令（在本次私有工作目录 `PERF_WORK_DIR` 下执行）：

```bash
cd "$PERF_WORK_DIR"
INSTALL_DIR="$PERF_WORK_DIR/x264/x264_install"
curl -fSL --connect-timeout 30 --retry 3 \
  -o x264-0480cb05.tar.gz https://github.com/mirror/x264/archive/0480cb05.tar.gz
echo 'd0967a1348c85dfde363bb52610403be898171493100561efa0dd05d5fd1ae50  x264-0480cb05.tar.gz' | sha256sum -c -
mkdir x264
tar -xzf x264-0480cb05.tar.gz -C x264 --strip-components=1
cd x264
mkdir x264_build x264_install
cd x264_build
../configure --enable-shared --enable-pic --prefix="$INSTALL_DIR"
make -j"$(nproc)" && make install
export LD_LIBRARY_PATH="$INSTALL_DIR/lib:${LD_LIBRARY_PATH:-}"
export PATH="$INSTALL_DIR/bin:$PATH"
x264 --version
```

源码与安装目录均在本次 `PERF_WORK_DIR` 内，不覆盖系统编码器。
源码压缩包没有 `.git` 历史，x264 自带的 `version.sh` 因此可能使二进制的
`--version` 显示 `0.165.x`。构建阶段只在归档 SHA-256 已匹配上述固定源码、
且二进制显示 `0.165.x` 时接受这一形式；结果仍记录已校验的源码版本
`0.165.3223`。其他版本不匹配仍会失败。

## 视频素材

将下列视频中需要测试的非空子集放在 Runner 持久目录
`/home/runner/software/x264/video/`，文件名以 `.yuv` 结尾。视频必须是未经压缩的
1920×1080、8 位 I420，且不能包含不完整帧。当前若只提供 3 个视频，就运行
3 个视频 × 4 个码率，共 12 个场景；不要求凑齐 13 个。

x86_64 和 aarch64 必须提供**相同文件名、相同内容**的视频。结果会记录各文件的
SHA-256、长度和使用帧数；跨架构汇总会校验这些参数一致。x265 也可使用
非空子集，但使用自己的 `/home/runner/software/x265/video/` 目录。

```text
Dota2_1920x1080_60.yuv
xihuanni_1920x1080_30_1000.yuv
showSingText_1920x1080_40.yuv
1_Yuanshen_1920x1080_60_8bit_12M.yuv
BQTerrace_1920x1080_60.yuv
Film2012_1920x1080_25_8bit_8Mbps.yuv
BQTerrace_1920x1080_60-dianbo.yuv
messi_1920x1080_25_1000.yuv
BasketballDrive_1920x1080_50.yuv
BQTerrace_1920x1080_60-biaozhun.yuv
Cactus_1920x1080_50.yuv
Kimono_1920x1080_24.yuv
ParkScene_1920x1080_24.yuv
```

## 测试与指标

测试阶段直接执行未修改的参考脚本 [fps-encode-x264.sh](scripts/fps-encode-x264.sh) 和 [score-x264.sh](scripts/score-x264.sh)。脚本需要的 `TEST_HOME/video` 是指向上述 Runner 持久目录的符号链接，`TEST_HOME` 为本次私有工作目录。

每个架构依次执行单路与整机两组测试，整机路数按原文使用 `nproc / 8`：

```bash
# aarch64
bash fps-encode-x264.sh 8core 920 1
bash fps-encode-x264.sh 8core 920 $(($(nproc) / 8))

# x86_64
bash fps-encode-x264.sh 8core x86 1
bash fps-encode-x264.sh 8core x86 $(($(nproc) / 8))

bash score-x264.sh
```

原脚本将两组码流和日志分别写入 `outputfiles-x264-8core-<路数>/`，汇总为对应的 `video_fps_summary_x264-8core-<路数>.csv`。每个视频测试 `2000`、`4000`、`6000`、`8000` kb/s，固定传入 `--frames 9999`。CPU 绑定、线程选择及编码参数均由原脚本决定；x86 的 CPU 偏移量保留原脚本的 `192`。

参考命令形态（实际值随视频变化）：

```bash
taskset -c <本路 CPU 列表> "$INSTALL_DIR/bin/x264" \
  --preset faster --input-res 1920x1080 --fps 60 --frames 9999 \
  --keyint 120 --min-keyint 60 --bframes 0 \
  --bitrate 2000 --vbv-maxrate 2000 --vbv-bufsize 2000 \
  --rc-lookahead 1 --lookahead-threads 3 \
  -o <本次任务的私有码流路径> /home/runner/software/x264/video/Dota2_1920x1080_60.yuv
```

报告指标分别取单路和整机 CSV 中的 `Total FPS`，单位 `fps`，越高越好。报告先分“单路”和“整机”，再以视频名为下级标题，每个视频下面展示四个码率的 FPS；原始指标名保留在结果 JSON 中。整机 `Total FPS` 是各路 FPS 之和，实际路数记录在原始结果 JSON 中。结果转换程序校验每一路日志、码流文件与 CSV，再生成 `benchmark_x264.json` 供框架读取，不执行编码。原始日志合并到 `benchmark_encode.txt`；码流文件留在本次私有工作目录，独立运行结束时由现有清理流程处理。

独立运行：

```bash
bash software/Media/x264/x264_test.sh --version 0.165.3223 \
  --variant base \
  --results-dir /home/runner/x264-results
```

独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`；不指定时调优版
结果位于该版本下的 `optimized/` 子目录。目前调优版只验证入口与明确失败行为，
不执行性能测试；正式工作流中调优版归档到
`Media/x264/0.165.3223/optimized/<时间戳_Run ID>/`，且不会更新基础版的
`baseline.json`。构建阶段保存 `build_variant.json` 以标识实际选择。

`stop` 阶段无后台服务需要停止；独立运行默认清理自身创建的私有工作目录，
排查问题时可使用 `--keep-workdir`。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`43244690165-1`（结果目录时间 2026-11-13 00:14:21 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43244690165（attempt 1）
- 版本记录时间：`2026-11-12T15:43:00Z`
- 版本：请求 `0.165.3223` / 实际 `0.165.3223`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：x264 0.165.3223
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/x264/0.165.3223/2026-11-13-00-14-21_43244690165-1/aarch64/normalized_result.json）

指标总数：24 项（全部列出，无截断）

#### 单路

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| single/BQTerrace_1920x1080_60-dianbo/2000k/total_fps | 23.62 | fps | 越大越好 |
| single/BQTerrace_1920x1080_60-dianbo/4000k/total_fps | 21.0 | fps | 越大越好 |
| single/BQTerrace_1920x1080_60-dianbo/6000k/total_fps | 19.12 | fps | 越大越好 |
| single/BQTerrace_1920x1080_60-dianbo/8000k/total_fps | 17.59 | fps | 越大越好 |
| single/Film2012_1920x1080_25_8bit_8Mbps/2000k/total_fps | 17.95 | fps | 越大越好 |
| single/Film2012_1920x1080_25_8bit_8Mbps/4000k/total_fps | 15.12 | fps | 越大越好 |
| single/Film2012_1920x1080_25_8bit_8Mbps/6000k/total_fps | 13.28 | fps | 越大越好 |
| single/Film2012_1920x1080_25_8bit_8Mbps/8000k/total_fps | 12.11 | fps | 越大越好 |
| single/messi_1920x1080_25_1000/2000k/total_fps | 22.46 | fps | 越大越好 |
| single/messi_1920x1080_25_1000/4000k/total_fps | 18.84 | fps | 越大越好 |
| single/messi_1920x1080_25_1000/6000k/total_fps | 16.9 | fps | 越大越好 |
| single/messi_1920x1080_25_1000/8000k/total_fps | 15.73 | fps | 越大越好 |

#### 整机

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| whole_machine/BQTerrace_1920x1080_60-dianbo/2000k/total_fps | 929.22 | fps | 越大越好 |
| whole_machine/BQTerrace_1920x1080_60-dianbo/4000k/total_fps | 815.64 | fps | 越大越好 |
| whole_machine/BQTerrace_1920x1080_60-dianbo/6000k/total_fps | 736.22 | fps | 越大越好 |
| whole_machine/BQTerrace_1920x1080_60-dianbo/8000k/total_fps | 671.07 | fps | 越大越好 |
| whole_machine/Film2012_1920x1080_25_8bit_8Mbps/2000k/total_fps | 678.21 | fps | 越大越好 |
| whole_machine/Film2012_1920x1080_25_8bit_8Mbps/4000k/total_fps | 565.28 | fps | 越大越好 |
| whole_machine/Film2012_1920x1080_25_8bit_8Mbps/6000k/total_fps | 498.16 | fps | 越大越好 |
| whole_machine/Film2012_1920x1080_25_8bit_8Mbps/8000k/total_fps | 453.22 | fps | 越大越好 |
| whole_machine/messi_1920x1080_25_1000/2000k/total_fps | 850.02 | fps | 越大越好 |
| whole_machine/messi_1920x1080_25_1000/4000k/total_fps | 708.55 | fps | 越大越好 |
| whole_machine/messi_1920x1080_25_1000/6000k/total_fps | 639.48 | fps | 越大越好 |
| whole_machine/messi_1920x1080_25_1000/8000k/total_fps | 594.25 | fps | 越大越好 |


### x86_64 · base 变体

- 运行：`43244690165-1`（结果目录时间 2026-11-13 00:14:21 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43244690165（attempt 1）
- 版本记录时间：`2026-11-12T15:43:00Z`
- 版本：请求 `0.165.3223` / 实际 `0.165.3223`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：x264 0.165.3223
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/x264/0.165.3223/2026-11-13-00-14-21_43244690165-1/x86_64/normalized_result.json）

指标总数：24 项（全部列出，无截断）

#### 单路

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| single/BQTerrace_1920x1080_60-dianbo/2000k/total_fps | 29.69 | fps | 越大越好 |
| single/BQTerrace_1920x1080_60-dianbo/4000k/total_fps | 26.55 | fps | 越大越好 |
| single/BQTerrace_1920x1080_60-dianbo/6000k/total_fps | 24.39 | fps | 越大越好 |
| single/BQTerrace_1920x1080_60-dianbo/8000k/total_fps | 22.52 | fps | 越大越好 |
| single/Film2012_1920x1080_25_8bit_8Mbps/2000k/total_fps | 23.3 | fps | 越大越好 |
| single/Film2012_1920x1080_25_8bit_8Mbps/4000k/total_fps | 19.57 | fps | 越大越好 |
| single/Film2012_1920x1080_25_8bit_8Mbps/6000k/total_fps | 17.19 | fps | 越大越好 |
| single/Film2012_1920x1080_25_8bit_8Mbps/8000k/total_fps | 15.65 | fps | 越大越好 |
| single/messi_1920x1080_25_1000/2000k/total_fps | 28.82 | fps | 越大越好 |
| single/messi_1920x1080_25_1000/4000k/total_fps | 24.24 | fps | 越大越好 |
| single/messi_1920x1080_25_1000/6000k/total_fps | 21.93 | fps | 越大越好 |
| single/messi_1920x1080_25_1000/8000k/total_fps | 20.42 | fps | 越大越好 |

#### 整机

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| whole_machine/BQTerrace_1920x1080_60-dianbo/2000k/total_fps | 1153.22 | fps | 越大越好 |
| whole_machine/BQTerrace_1920x1080_60-dianbo/4000k/total_fps | 1016.86 | fps | 越大越好 |
| whole_machine/BQTerrace_1920x1080_60-dianbo/6000k/total_fps | 918.42 | fps | 越大越好 |
| whole_machine/BQTerrace_1920x1080_60-dianbo/8000k/total_fps | 839.92 | fps | 越大越好 |
| whole_machine/Film2012_1920x1080_25_8bit_8Mbps/2000k/total_fps | 853.79 | fps | 越大越好 |
| whole_machine/Film2012_1920x1080_25_8bit_8Mbps/4000k/total_fps | 724.77 | fps | 越大越好 |
| whole_machine/Film2012_1920x1080_25_8bit_8Mbps/6000k/total_fps | 628.6 | fps | 越大越好 |
| whole_machine/Film2012_1920x1080_25_8bit_8Mbps/8000k/total_fps | 573.91 | fps | 越大越好 |
| whole_machine/messi_1920x1080_25_1000/2000k/total_fps | 1073.13 | fps | 越大越好 |
| whole_machine/messi_1920x1080_25_1000/4000k/total_fps | 896.0 | fps | 越大越好 |
| whole_machine/messi_1920x1080_25_1000/6000k/total_fps | 806.14 | fps | 越大越好 |
| whole_machine/messi_1920x1080_25_1000/8000k/total_fps | 748.04 | fps | 越大越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

