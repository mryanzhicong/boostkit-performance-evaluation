# opencv 4.10.0 开箱（open-box）性能用例

本用例在**私有 openEuler 24.03 LTS SP4 容器内原生运行**，用开源版 OpenCV 4.10.0 的
Python 绑定做 1920x1080 灰度帧 L1 范数（`cv2.norm(gray, cv2.NORM_L1)`）的单次调用时延作为性能指标。
测试素材与场景来自 boostkit 开箱测试材料 `Test/opencv`（bench.py / build_install.sh / run_bench.sh），
移植时**只去掉绑核与绑内存**，其余（输入切片、构建参数、工作负载、金标准校验、计时方式）逐项保持一致。

## 与参考材料的关系

| 项目 | 参考材料 | 本用例 |
| --- | --- | --- |
| 源码 | opencv 4.10.0（sha256 `b2171af5…`），禁止打补丁 | 相同，构建阶段强校验 |
| 编译 | `-O3 -ffp-contract=off`，aarch64 追加 `-march=armv8-a`，共享库，只编 `core,imgproc,python3` | 相同 |
| 后端 | IPP/OpenCL/OpenVX/LAPACK/Eigen/Halide/Carotene/TBB/OpenMP 全关，`OPENCV_SKIP_PYTHON_LOADER=ON` | 相同 |
| 输入 | 3 段 1080p 视频首帧 → 灰度平面（BQTerrace / Film2012 / messi） | 相同，帧 0 与 RGB 转换摘要全部锁定 |
| 工作负载 | `cv2.norm(gray, cv2.NORM_L1)`，每次采样 500 次调用 | 相同 |
| 正确性 | 结果与 `gray.sum(dtype=np.uint64)` 相等，前后复核 | 相同，并校验输入/转换摘要 |
| 计时 | 5 次预热 + 20 次采样，每次采样 median | 相同（5 + 20 × 500），上报中位数，均值另存 evidence.json |
| 线程 | `cv2.setNumThreads(1)`、`OMP_NUM_THREADS=1`、OpenCL 关闭 | 相同（库级设置，不是 CPU 亲和性） |
| CPU/内存 | `os.sched_setaffinity(0, {88})` + `numactl --membind` 绑 NUMA 节点 | **完全不绑**，容器内进程可用全部 CPU 与 NUMA 节点 |
| 运行位置 | 宿主机 `/home/test/Test` | 私有容器，素材只读挂载 `/media-input` |

因为不绑核，本用例的绝对值与参考材料里绑核的 0.412–0.968 ms/call 不可直接对比；
跨平台对比请看同架构下本用例自己的结果。

## 指标

3 个场景，单位 ms（每次 `cv2.norm` 调用），方向 lower_is_better：

| 场景 | 分组 | 说明 |
| --- | --- | --- |
| `BQTerrace_norm_l1_gray8` | 图像处理 / BQTerrace | 1920x1080 灰度帧 L1 范数 |
| `Film2012_norm_l1_gray8` | 图像处理 / Film2012 | 同上 |
| `messi_norm_l1_gray8` | 图像处理 / messi | 同上 |

每个场景 5 次预热调用 + 20 次采样（每次 500 次调用，`OPENCV_SAMPLES`/`OPENCV_CALLS_PER_SAMPLE` 可覆盖，
样本数最少 5），上报中位数，全部原始样本落盘 `runs/<scenario>/rep<i>.json`；
参考材料的 `iterations` 列（`500 × 20 = 10000`）保持原样。

## 目录结构

```
opencv_test.sh                     独立运行入口（四个阶段一次跑完）
case.yaml                          Framework 用例描述（阶段、超时、产物、指标）
fixtures/media.json                测试素材与 3 个场景清单（文件名/字节数/sha256/API）
scripts/common.sh                  公共配置 + 生成式容器运行时块
scripts/builders/{dispatch,base,optimized}.sh   构建阶段（base 为唯一实现）
scripts/stages/{start,test,stop}.sh             运行/测试/清理阶段
scripts/harness/bench_norm.py      范数场景计时器（容器内执行，需要 numpy）
scripts/results/parse_benchmark.py 严格结果校验与 benchmark_opencv.json 生成
tests/test_container_lifecycle.py  离线契约测试（无 Docker、无素材也能跑）
```

## 运行方式

CI（Framework 六阶段）：

```bash
python3 framework/run_case.py --case software/Media/opencv/case.yaml --version 4.10.0 \
    --architecture x86_64 --run-id "$PERF_RUN_ID"
```

工作站复现：

```bash
OPENCV_SAMPLES=5 ./opencv_test.sh --keep-workdir
```

## 素材

镜像里不含测试素材。运行机需在下列任一位置提供三段 YUV：

| 文件 | 字节 |
| --- | --- |
| `BQTerrace_1920x1080_60.yuv` | 1,866,240,000 |
| `Film2012_1920x1080_25_8bit_8Mbps.yuv` | 4,665,600,000 |
| `messi_1920x1080_25_1000.yuv` | 3,110,400,000 |

查找顺序：`OPENCV_MEDIA_DIR` > `/home/runner/software/media/video` > `/home/test/Test/video`。
素材在测试阶段只读挂载进容器 `/media-input`，仓库里只提交 `fixtures/media.json` 中的摘要。

## 构建产物

源码包优先取运行机持久目录 `/home/runner/software/opencv/downloads/opencv-4.10.0.tar.gz`，
缺失时才用 codeload 兜底下载，拿到后按 sha256 校验。
容器内安装 `libopencv_core.so`、`libopencv_imgproc.so` 与 `python3` 绑定，
`import cv2` 必须来自私有前缀并报告 4.10.0；构建信息必须满足：无 `-fopenmp`、
`Parallel framework: none`、IPP 关闭。

## 采样契约

- 每个场景 5 次预热调用、至少 5 次采样（默认 20 次 × 500 次调用）；
- 采样值必须有限且为正，解析器不接受补零、缺样本或与 CSV 不一致的样本；
- 3 个场景必须齐全且顺序/名称与清单一致，缺一个就整体失败；
- 解析器同时校验：CSV `status` 全为 `OK`、`iterations == 500 × 20`、
  `evidence.cpu_pinning=none`、`source_mode=unpatched`、输入与 RGB 摘要与清单一致、
  构建信息里的并行框架为 `none`。

## 产物

| 文件 | 说明 |
| --- | --- |
| `build_variant.json` | 构建变体、源码包摘要、容器镜像 |
| `benchmark_norm.txt` | 容器内完整原始输出（含 `OPENCV_BENCH_COMPLETE` 完成标记） |
| `result_bench-opencv.csv` | 参考格式 CSV（3 行，`scenario,iterations,ms_per_call,status`） |
| `evidence.json` | 每个场景的全部样本、CPU 集合、构建信息、输入摘要、无绑核声明 |
| `benchmark_opencv.json` | Framework 归一化结果（3 个指标） |
| `runs/<scenario>/rep<i>.json` | 每次采样一条记录（不覆盖、不丢弃） |

## 约束

- 单分支单提交，PR 不合并；
- 全流程禁止 `taskset`、`numactl`、`sched_setaffinity`、`membind` 等绑核绑内存手段；
- 只用开源版源码与默认构建参数，不做任何补丁或调优；
- `optimized` 变体未实现，显式失败，避免把 baseline 数据挂在优化版本名下。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`46585165844-1`（结果目录时间 2026-12-01 13:50:38 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46585165844（attempt 1）
- 版本记录时间：`2026-12-01T05:48:19Z`
- 版本：请求 `4.10.0` / 实际 `4.10.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：opencv 与被测软件版本一致
- 数据出处：`normalized_result.json`（results 分支 performance-results：ArmAppSupport/opencv/4.10.0/2026-12-01-13-50-38_46585165844-1/aarch64/normalized_result.json）

指标总数：3 项（全部列出，无截断）

#### 图像处理

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BQTerrace_norm_l1_gray8 | 0.080593422 | ms | 越小越好 |
| Film2012_norm_l1_gray8 | 0.08453052 | ms | 越小越好 |
| messi_norm_l1_gray8 | 0.080467332 | ms | 越小越好 |


### x86_64 · base 变体

- 运行：`42220652856-1`（结果目录时间 2026-11-06 20:56:50 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42220652856（attempt 1）
- 版本记录时间：`2026-11-06T12:52:19Z`
- 版本：请求 `4.10.0` / 实际 `4.10.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：opencv 与被测软件版本一致
- 数据出处：`normalized_result.json`（results 分支 performance-results：ArmAppSupport/opencv/4.10.0/2026-11-06-20-56-50_42220652856-1/x86_64/normalized_result.json）

指标总数：3 项（全部列出，无截断）

#### 图像处理

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| BQTerrace_norm_l1_gray8 | 0.1505086 | ms | 越小越好 |
| Film2012_norm_l1_gray8 | 0.150574232 | ms | 越小越好 |
| messi_norm_l1_gray8 | 0.15074593 | ms | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

