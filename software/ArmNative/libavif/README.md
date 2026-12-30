# libavif 0.9.3 开箱（open-box）性能用例

本用例在**私有 openEuler 24.03 LTS SP4 容器内原生运行**，用开源版 libavif 0.9.3
（编码器 AOM 3.2.0）的 AV1 编码时延作为性能指标。测试素材与场景来自 boostkit 开箱测试材料
`Test/libavif`（`bench.py` / `build_install.sh` / `run_bench.sh`），对齐上游
`6c69c13d`（"Simplify benchmark deployment and runtime checks"）的最新口径：
**不绑核、不绑 NUMA、1 次预热 + N 次计时后上报均值**，预热摘要仅记录不逐轮比对，
也不观测/断言编码线程数。

本文档只描述 `base`（默认）变体：独立入口 `libavif_test.sh` 用 `--variant base|optimized` 选择变体，Framework 流水线经 `PERF_VARIANT` 环境变量传入同一个值；两个变体共用同一套素材、编码参数、场景、预热/采样与解析器，差异只在构建，调优版（`optimized`）的来源、构建与生效检查见 [README.optimize.md](README.optimize.md)，其结果写入版本目录下的 `optimized/`，只与同变体结果比较。

`base` 在 `x86_64` 与 `aarch64` 上都可构建运行，默认结果目录为
`results/0.9.3/<run-id>`（`results/` 在组件目录下，运行时创建）。

## 与参考材料的关系

| 项目 | 参考材料（上游当前版本） | 本用例 |
| --- | --- | --- |
| 源码 | libavif 0.9.3（sha256 `bcd9a1f5…`）+ AOM 3.2.0（sha256 `34132ae8…`），禁止修改源码 | 相同，构建阶段强校验源码包并断言源码为原始未修改的上游版本 |
| 编译 | AOM `-Ofast -ffp-contract=off -fPIC`（aom / aom_static / aom_pc 三个 target），libavif `-O3 -ffp-contract=off`，共享库，仅 AOM 后端 | 相同 |
| 输入 | 3 段 1080p 视频首帧 → PNG；只校验文件大小 ≥ 1920×1080×3/2 | 相同，尺寸校验；**不再校验素材与 PNG 的 sha256** |
| 编码 | `avifenc --codec aom --yuv 420 --speed 8 --jobs 8 --min QP --max QP --tilerowslog2 0 --tilecolslog2 2`，QP 20/32 | 相同（原生 8 线程，仅声明不观测） |
| 正确性 | 预热编码/解码各一次并记录摘要；之后不再逐轮比对摘要 | 相同（`encoded_sha256` / `decoded_yuv_sha256` 仅作 evidence） |
| CPU/内存 | 不设置 CPU 亲和性、不绑 NUMA（`NODE=None`） | 相同，**完全不绑**，容器内可用全部 CPU 与 NUMA 节点 |
| 统计量 | 1 次预热 + 20 次计时，上报**均值** | 相同：1 + 20，CSV 与结果 JSON 的 `value` 均为均值 |
| 运行位置 | 宿主机 `/home/test/Test`（脚本自动装依赖、下载源码） | **私有容器**（差异 1），依赖 dnf 容器内安装、源码包本地缓存 |
| 素材路径 | `/home/test/Test/video` | 运行机目录只读挂载到 `/media-input`（差异 2） |
| 素材文件名 | `BQTerrace_1920x1080_60-dianbo.yuv` | 主名相同，另接受 `BQTerrace_1920x1080_60.yuv`（runner 存档旧名，差异 3） |

因此本用例与上游参考材料只保留 **容器内运行、路径映射、素材文件名别名** 三项差异；
其余采样、计时、统计与输入校验口径完全一致。参考材料的绝对值可作参考，但跨平台对比
请使用同架构下本用例自己的结果。

## 指标

6 个场景，单位 ms，方向 lower_is_better，`value` 为 20 次计时的均值：

| 场景 | 分组 | 说明 |
| --- | --- | --- |
| `BQTerrace_qp20_c8` / `BQTerrace_qp32_c8` | AV1编码 / BQTerrace | QP20 / QP32 |
| `Film2012_qp20_c8` / `Film2012_qp32_c8` | AV1编码 / Film2012 | QP20 / QP32 |
| `messi_qp20_c8` / `messi_qp32_c8` | AV1编码 / messi | QP20 / QP32 |

每个场景 1 次预热 + 20 次采样（`LIBAVIF_SAMPLES` 可覆盖，最少 5），上报均值，
全部原始样本落盘 `runs/<scenario>/rep<i>.json`；`mean_ms` 与 `value` 一致。

## 目录结构

```
libavif_test.sh                    独立运行入口（四个阶段一次跑完）
case.yaml                          Framework 用例描述（阶段、超时、产物、指标）
fixtures/media.json                测试素材与 6 个场景清单（文件名/别名/字节数/编码参数）
scripts/common.sh                  公共配置 + 生成式容器运行时块
scripts/builders/dispatch.sh       构建阶段入口：按变体分发到具体构建实现
scripts/builders/base.sh           本文档描述的开源版构建
scripts/stages/{start,test,stop}.sh             运行/测试/清理阶段
scripts/harness/bench_encode.py    编码场景计时器（容器内执行）
scripts/results/parse_benchmark.py 严格结果校验与 benchmark_libavif.json 生成
tests/test_container_lifecycle.py  离线契约测试（无 Docker、无素材也能跑）
```

## 运行方式

CI（Framework 六阶段）：

```bash
python3 framework/run_case.py --case software/Media/libavif/case.yaml --version 0.9.3 \
    --architecture x86_64 --run-id "$PERF_RUN_ID"
```

工作站复现：

```bash
LIBAVIF_SAMPLES=5 ./libavif_test.sh --keep-workdir
```

<a id="素材"></a>
## 本地依赖（离线预置）

镜像里不含测试素材，`fixtures/media.json` 只登记文件名、字节数与摘要。**素材是团队归档，
没有公开 URL，本用例不提供下载**（这是"不联网"的唯一例外）：运行机必须先把三段 YUV
预置到本地目录，流水线只做"先查本地 → 缺一件就失败"，不做任何素材下载。

### 查找顺序

1. 环境变量 `LIBAVIF_MEDIA_DIR`（非空时优先；目录本身不存在也算缺失，不再回退）；
2. `/home/runner/software/libavif/media`（本组件约定位置）；
3. `/home/runner/software/libavif/video`；
4. `/home/runner/software/media/video`（历史共享目录）；
5. `/home/test/Test/video`（素材机历史位置）。

候选目录不仅要存在，还必须**同时包含下表三件套**（BQTerrace 主名或别名任一即可），
否则视为缺失。解析成功后该目录只读挂载进容器 `/media-input`；harness 按
`filename` → `alternate_filenames` 顺序再解析一次，与宿主校验口径一致。

### 三件套（合计约 9.0 GiB，9,642,240,000 字节）

| 文件（运行机归档名） | 别名（同字节、同 sha256） | 字节 | sha256 |
| --- | --- | --- | --- |
| `BQTerrace_1920x1080_60.yuv` | `BQTerrace_1920x1080_60-dianbo.yuv` | 1,866,240,000 | `5677e7ef3806d99d899d80157d69a1b875d99b089ce62a781c4f2ac6ea4d07a7` |
| `Film2012_1920x1080_25_8bit_8Mbps.yuv` | — | 4,665,600,000 | `27d9bc94719516e6224efa0a46abbd64c53c610b7a802ef83b045260d006a1fc` |
| `messi_1920x1080_25_1000.yuv` | — | 3,110,400,000 | `1097fcd4c6590e9affa93be5ed0b679f4d8c1366bdfa29381fa594f54b253c1b` |

两个 BQTerrace 名字是同一份字节（1866240000 B 恰好是 600 帧 1080p I420），
`fixtures/media.json` 里主名取上游的 `-dianbo` 名、别名取运行机旧名，两者都接受。

### 预置命令（在 121.37.54.42 上执行）

```bash
# 素材源：从素材机已有副本复制（x264/video 与 media/video 都可能有）
ASSET_SRC=/home/runner/software/x264/video

sudo mkdir -p /home/runner/software/libavif/media
sudo install -m0644 "${ASSET_SRC}/BQTerrace_1920x1080_60.yuv" \
    /home/runner/software/libavif/media/BQTerrace_1920x1080_60.yuv
sudo install -m0644 "${ASSET_SRC}/Film2012_1920x1080_25_8bit_8Mbps.yuv" \
    /home/runner/software/libavif/media/Film2012_1920x1080_25_8bit_8Mbps.yuv
sudo install -m0644 "${ASSET_SRC}/messi_1920x1080_25_1000.yuv" \
    /home/runner/software/libavif/media/messi_1920x1080_25_1000.yuv

# BQTerrace 用上游名同样可以（同字节），例如素材机只归档了 -dianbo 名时：
# sudo install -m0644 "${ASSET_SRC}/BQTerrace_1920x1080_60-dianbo.yuv" \
#     /home/runner/software/libavif/media/BQTerrace_1920x1080_60-dianbo.yuv

# 或直接软链到约定目录（宿主校验用 -f，软链可用）
sudo ln -sf "${ASSET_SRC}/messi_1920x1080_25_1000.yuv" \
    /home/runner/software/libavif/media/messi_1920x1080_25_1000.yuv

# 预置后比对摘要（上表三行）
sha256sum /home/runner/software/libavif/media/*.yuv
```

### 缺失行为

构建（`build`）、启动（`start`）、测试（`test`）三个阶段共用同一个解析函数：目录或三件套
缺任何一件都以**退出码 40** 失败，日志带 `[deps]` 前缀逐条列出缺失文件、应放路径
（`/home/runner/software/libavif/media/`）、逐个 `sudo install -m0644 ...` 命令，并指向
本文档（`README.md#素材`）。本用例不会联网下载素材。

源码包与容器镜像同样先查本地：`/home/runner/software/libavif/downloads/`（libavif/AOM
两个源码包，见「构建产物」）和 `/home/runner/software/openEuler-24.03-LTS-SP4/`
（容器镜像），本地缺失时才走网络。

## 构建产物

两个源码包优先取运行机持久目录 `/home/runner/software/libavif/downloads/`，
缺失时才从 `https://gitcode.com/boostkit/libavif.git` 浅克隆取包（两包都在该仓库根目录），
取到后仍按 sha256 校验。容器内安装 `avifenc` / `avifdec`，只校验两个二进制存在且
`--version` 报告 0.9.3（与上游当前 `build_install.sh` 一致）；上游已移除的动态链接检查
不再保留。

## 采样契约

- 每个场景至少 1 次预热、至少 5 次有效采样（默认 1 + 20，与参考材料一致）；
- 预热：编码一次并记录编码结果 sha256，解码一次并记录 Y4M sha256，写入 evidence，
  之后**不再与任何一轮结果比较**；
- 计时：纯 `avifenc` 调用，包含命令启动、PNG 读取与文件写入；每次采样写一条
  `runs/<scenario>/rep<i>.json`；
- 统计量固定为**均值**（CSV `ms_per_image`、结果 JSON `value`、`mean_ms` 三处一致）；
- 采样值必须有限且为正，解析器不接受补零、缺样本或与 CSV 不一致的样本；
- 6 个场景必须齐全且顺序/名称与清单一致，缺一个就整体失败；
- 解析器同时校验：CSV `status` 全为 `OK`、`iterations` 等于请求样本数、
  `evidence.statistic="mean"`、`cpu_pinning=none`、`memory_pinning=none`、
  `affinity="unbound"`、两个摘要字段为合法 sha256 格式（仅格式，不比内容）；
  不再断言编码线程数，也不再逐轮比较固定摘要。

## 产物

| 文件 | 说明 |
| --- | --- |
| `build_variant.json` | 构建变体、两个源码包摘要、容器镜像 |
| `benchmark_encode.txt` | 容器内完整原始输出（含 `LIBAVIF_BENCH_COMPLETE` 完成标记） |
| `result_bench-libavif.csv` | 参考格式 CSV（6 行，`scenario,iterations,ms_per_image,status`，值为均值） |
| `evidence.json` | `cpus_allowed`（可用 CPU 数）、`cpu_pinning="none"`、`memory_pinning="none"`、`affinity="unbound"`、声明的 `native_threads`、`warmups`、`samples`、`statistic="mean"`、`source_mode="unpatched"`；每个场景的 `group/subgroup/qp`、`samples_ms`、`mean_ms`、预热 `encoded_sha256` / `decoded_yuv_sha256` |
| `benchmark_libavif.json` | Framework 归一化结果（6 个指标，`value` 为均值） |
| `runs/<scenario>/rep<i>.json` | 每次采样一条记录（不覆盖、不丢弃） |

## 约束

- 单分支单提交，PR 不合并；
- 全流程禁止 `taskset`、`numactl`、`sched_setaffinity`、`membind` 等绑核绑内存手段；
- 只用开源版源码与默认构建参数，构建阶段断言源码为原始未修改的上游版本，不修改源码；
- `base` 变体在 `x86_64` 与 `aarch64` 上都按同一份源码与同一套 cmake 参数构建。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`46586043936-1`（结果目录时间 2026-12-01 13:56:03 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46586043936（attempt 1）
- 版本记录时间：`2026-12-01T05:53:25Z`
- 版本：请求 `0.9.3` / 实际 `0.9.3`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：aom 3.2.0、libavif 与被测软件版本一致
- 数据出处：`normalized_result.json`（results 分支 performance-results：ArmNative/libavif/0.9.3/2026-12-01-13-56-03_46586043936-1/aarch64/normalized_result.json）

指标总数：6 项（全部列出，无截断）

#### AV1编码

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BQTerrace_qp20_c8 | 179.38769165 | ms | 越小越好 |
| BQTerrace_qp32_c8 | 151.38200895 | ms | 越小越好 |
| Film2012_qp20_c8 | 116.470776 | ms | 越小越好 |
| Film2012_qp32_c8 | 98.25511655 | ms | 越小越好 |
| messi_qp20_c8 | 164.71850225 | ms | 越小越好 |
| messi_qp32_c8 | 144.58580145 | ms | 越小越好 |


### x86_64 · base 变体

- 运行：`42938650263-1`（结果目录时间 2026-11-11 09:28:08 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42938650263（attempt 1）
- 版本记录时间：`2026-11-11T01:25:39Z`
- 版本：请求 `0.9.3` / 实际 `0.9.3`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：aom 3.2.0、libavif 与被测软件版本一致
- 数据出处：`normalized_result.json`（results 分支 performance-results：ArmNative/libavif/0.9.3/2026-11-11-09-28-08_42938650263-1/x86_64/normalized_result.json）

指标总数：6 项（全部列出，无截断）

#### AV1编码

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BQTerrace_qp20_c8 | 168.8523026 | ms | 越小越好 |
| BQTerrace_qp32_c8 | 144.34203395 | ms | 越小越好 |
| Film2012_qp20_c8 | 110.2230269 | ms | 越小越好 |
| Film2012_qp32_c8 | 94.32966475 | ms | 越小越好 |
| messi_qp20_c8 | 157.06405815 | ms | 越小越好 |
| messi_qp32_c8 | 138.01789865 | ms | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
