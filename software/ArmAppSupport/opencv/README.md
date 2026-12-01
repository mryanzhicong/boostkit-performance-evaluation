# opencv 4.10.0 基础版与 aarch64 优化版性能用例

本用例在**私有 openEuler 24.03 LTS SP4 容器内原生运行**，用 OpenCV 4.10.0 的 Python 绑定
做 1920x1080 灰度帧 L1 范数（`cv2.norm(gray, cv2.NORM_L1)`）的单次调用时延作为性能指标。
测试素材与场景来自 boostkit 开箱测试材料 `Test/opencv`（bench.py / build_install.sh / run_bench.sh），
移植时**只去掉绑核与绑内存**，其余（输入切片、构建参数、工作负载、金标准校验、计时方式）逐项保持一致。

用例有两个构建变体，测量契约完全相同，只改变编译进 `cv2` 的源码：

| 变体 | 源码 | 线程后端 | 用途 |
| --- | --- | --- | --- |
| `base` | 开源 OpenCV 4.10.0，无补丁 | 全部关闭（`Parallel framework: none`） | 基础版数据 |
| `optimized` | OpenCV 4.10.0 + BoostKit 鲲鹏补丁（3 个） | `WITH_OPENMP=ON`，运行时强制 `KCV_NORM_T=1` | aarch64 优化版数据 |

## 与参考材料的关系（base 变体）

| 项目 | 参考材料 | 本用例 base |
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
fixtures/0001-…patch               优化版补丁 1：core（含 cv::norm 的 NEON 实现）
fixtures/0002-…patch               优化版补丁 2：imgproc
fixtures/0003-…patch               优化版补丁 3：core + imgproc 的其余优化
scripts/common.sh                  公共配置 + 生成式容器运行时块
scripts/builders/{dispatch,base,optimized}.sh   构建阶段（base / optimized）
scripts/stages/{start,test,stop}.sh             运行/测试/清理阶段
scripts/harness/bench_norm.py      范数场景计时器（容器内执行，需要 numpy）
scripts/harness/check_optimized.py 优化版激活探针（符号 + 构建信息 + 函数行为）
scripts/results/parse_benchmark.py 严格结果校验与 benchmark_opencv.json 生成
tests/test_container_lifecycle.py  离线契约测试（无 Docker、无素材也能跑）
```

## 优化版来源与补丁

优化版 = 同一份 OpenCV 4.10.0 官方源码包 + BoostKit 鲲鹏补丁。补丁已**随仓库提交**在
`fixtures/`，构建前逐个校验字节数和 sha256，不依赖运行机上的 gitcode 克隆：

| 补丁文件 | 字节 | sha256 |
| --- | ---: | --- |
| `0001-opencv_4.10.0-optimize-core-v1.0.1.patch` | 86613 | `c63fc717844a9121ef20d180e86d6bf1877ee2af141fdaf1011ee8c4d53eb2a9` |
| `0002-opencv_4.10.0-optimize-imgproc-v1.0.1.patch` | 13954 | `3973c515c545468ba7bf21f06e25ce86dacb98a5ce346fa50384ed2370d8a43e` |
| `0003-opencv_4.10.0-optimize-v1.0.0.patch` | 152760 | `23be693c4d58c0ae073fbb8b542f7e87e783c3d191fa77c42f94c1fd4f2c67db` |

来源仓库：<https://gitcode.com/boostkit/opencv>，固定提交
`d67805242f5e3709f86afaf54dc9c9d0354f125f`。源码包仍与 base 相同：

- URL：`https://codeload.github.com/opencv/opencv/tar.gz/refs/tags/4.10.0`
- sha256：`b2171af5be6b26f7a06b1229948bbb2bdaa74fcf5cd097e0af6378fce50a6eb9`
- 字节数：`94993429`

补丁使用 NEON intrinsics，**只能在 aarch64 构建**；在 x86_64 上 `optimized` 以退出码 30
显式失败，不回退到 base，也不写成功变体记录。

## 构建方式

两个变体都在私有容器内从源码构建，宿主只负责下载/校验素材和镜像；不复用对方的构建目录或安装前缀：

- base：`/home/runner/boostkit-perf/opencv/<run>/opencv-4.10.0/`
- optimized：`/home/runner/boostkit-perf/opencv/<run>/opencv-4.10.0-optimized/`

优化版容器内执行的关键步骤（与 `scripts/builders/optimized.sh` 一致）：

```bash
# 1) 解包到独立的优化目录
mkdir -p /home/runner/boostkit-perf/opencv/<run>/opencv-4.10.0-optimized
tar -xzf /home/runner/boostkit-perf/opencv/<run>/downloads/opencv-4.10.0.tar.gz \
    --strip-components=1 -C /home/runner/boostkit-perf/opencv/<run>/opencv-4.10.0-optimized

# 2) 按文件名顺序打补丁（补丁路径为容器内只读挂载的用例目录）
cd /home/runner/boostkit-perf/opencv/<run>/opencv-4.10.0-optimized
patch -p1 --batch --forward --input <case>/fixtures/0001-opencv_4.10.0-optimize-core-v1.0.1.patch
patch -p1 --batch --forward --input <case>/fixtures/0002-opencv_4.10.0-optimize-imgproc-v1.0.1.patch
patch -p1 --batch --forward --input <case>/fixtures/0003-opencv_4.10.0-optimize-v1.0.0.patch

# 3) 配置：除 WITH_OPENMP 外与 base 相同
cmake -S . -B build-bench-python \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=opencv_install \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_C_FLAGS="-O3 -ffp-contract=off -march=armv8-a" \
    -DCMAKE_CXX_FLAGS="-O3 -ffp-contract=off -march=armv8-a" \
    -DBUILD_SHARED_LIBS=ON \
    -DBUILD_LIST=core,imgproc,python3 \
    -DBUILD_opencv_python3=ON -DBUILD_opencv_python2=OFF \
    -DOPENCV_SKIP_PYTHON_LOADER=ON \
    -DWITH_IPP=OFF -DWITH_OPENCL=OFF -DWITH_OPENVX=OFF -DWITH_LAPACK=OFF -DWITH_EIGEN=OFF \
    -DWITH_HALIDE=OFF -DWITH_CAROTENE=OFF -DWITH_TBB=OFF -DWITH_PTHREADS_PF=OFF \
    -DWITH_OPENMP=ON -DWITH_ITT=OFF -DWITH_VA=OFF -DWITH_VA_INTEL=OFF \
    -DBUILD_TESTS=OFF -DBUILD_PERF_TESTS=OFF -DBUILD_EXAMPLES=OFF -DBUILD_DOCS=OFF \
    -DBUILD_JAVA=OFF -DCMAKE_POLICY_VERSION_MINIMUM=3.5

# 4) 编译安装
cmake --build build-bench-python --parallel "$(nproc)"
cmake --install build-bench-python
```

（`<case>` 与 `<run>` 是占位符，真实路径由 `common.sh` 的 `SCRIPT_DIR` / `PERF_WORK_DIR` 生成；
脚本中不拼接省略号。）

## 容器与运行环境

- 镜像：`/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`，
  校验后 `docker load`；容器内 `/etc/os-release` 必须是 openEuler 24.03 LTS SP4。
- 容器名：`boostkit-opencv-<arch>-<run-id>`，标签 `boostkit.opencv.run-id=<run-id>`；
  启动前会清掉其它 run-id 的同前缀容器，并拒绝复用同名容器。
- 网络：`--network=host`；用户：宿主 `$(id -u):$(id -g)`；`nofile=1048576:1048576`。
- 挂载：`PERF_WORK_DIR`、`RESULTS_DIR`、用例目录 `SCRIPT_DIR`（结果在用例目录内时可写，
  否则只读）、`/etc/passwd`、`/etc/group`，素材目录只读挂载到 `/media-input`。
- 容器内包：`gcc gcc-c++ make cmake tar curl git pkg-config python3-devel python3-numpy`；
  优化版额外安装 `patch binutils`（`patch` 打补丁，`nm` 读导出符号）。
- 仓库源切换为 `repo.huaweicloud.com/openeuler`。

## 运行方式

Framework（本地六阶段，指定变体）：

```bash
python3 framework/run_case.py --case software/Media/opencv/case.yaml --version 4.10.0 \
    --architecture aarch64 --variant optimized --run-id "$PERF_RUN_ID"
```

基础版把 `--variant optimized` 换成 `--variant base`（或省略）。

Blue 流水线（正式入口，一次只跑一个架构一个变体）：

```bash
gh workflow run performance-test-blue.yml --ref adapt-opencv-4.10.0-optimized \
    -f software=opencv -f version=4.10.0 -f architecture=aarch64 \
    -f variant=optimized -f update_baseline=false
```

优化版**不更新 baseline**；正式对比只在同变体之间做（x86_64 optimized vs aarch64 optimized）。
本分支只声明并验证 aarch64 optimized；x86_64 optimized 因补丁不可编译而不会产出数据。

工作站复现：

```bash
# 基础版
OPENCV_SAMPLES=5 ./opencv_test.sh --variant base --keep-workdir

# aarch64 优化版（需要 aarch64 + Docker）
OPENCV_SAMPLES=5 ./opencv_test.sh --variant optimized --keep-workdir
```

独立入口的清理逻辑只允许删除 `/home/runner/boostkit-perf/opencv/local-*`，其它工作目录保留。

## 激活与效果验证（optimized）

构建成功不等于优化版生效，构建阶段按顺序检查：

1. `nm -D --defined-only opencv_install/lib/libopencv_core.so` 中存在 `getenvT` 导出符号；
2. `libopencv_core.so` 中包含 `KCV_NORM_T` 字符串；
3. `scripts/harness/check_optimized.py` 导入私有前缀的 `cv2`，要求
   `getBuildInformation()` 含 `-fopenmp` 且 `Parallel framework: OpenMP`，IPP 关闭；
4. 同一探针验证 `cv2.norm(gray, cv2.NORM_L1) == gray.sum(dtype=np.uint64)`；
5. 同一探针对**非连续** CV_8U 矩阵调用 `cv2.norm`，补丁版 `kcv_norm_L1` 的
   `CV_Assert(src.isContinuous())` 必须抛 `cv2.error`；stock 版会正常计算，因此该异常是补丁
   真正被加载并执行的功能指纹。该矩阵用 `as_strided` 构造为 1080x1920、行跨度 3840 的带填充
   视图：Python 绑定会把普通 numpy 切片复制成连续内存，只有这种“末轴步长为 1、行跨度大于列宽”
   的视图才会被原样包装成非连续 `Mat`；
6. 探针输出 `OPENCV_OPTIMIZED_ACTIVE`，完整输出存 `build/activation.log`。

启动阶段会再次执行同一探针；测试阶段还会要求 evidence 中 `source_mode=patched`、
`norm_threads=1`、构建信息为 OpenMP。

### 单线程约束

补丁把 CV_8U 的 `cv::norm` 改成 `#pragma omp parallel num_threads(getenvT("KCV_NORM_T", 16))`，
默认 16 线程会破坏本用例“单线程测量”的契约。测试 harness 在 import `cv2` 前导出
`KCV_NORM_T=1`，并在 evidence / 解析器里校验 `norm_threads=1`，因此上报的是单线程时延，
不是补丁默认的 16 线程并行时延。

## 结果路径

- base：`software/Media/opencv/results/4.10.0/<run-id>/`
- optimized：`software/Media/opencv/results/4.10.0/optimized/<run-id>/`

两者产物相同：`build_variant.json`、`benchmark_norm.txt`、`result_bench-opencv.csv`、
`evidence.json`、`benchmark_opencv.json`、`runs/<scenario>/rep<i>.json`；
优化版另有 `build/configure.log`、`build/build.log`、`build/activation.log`。
`build_variant.json` 额外记录源码包 sha256、补丁仓库/提交、三个补丁的 sha256 与字节数、
编译器/CMake 版本、OpenMP 开关和 `norm_threads`。

## 采样契约

- 每个场景 5 次预热调用、至少 5 次采样（默认 20 次 × 500 次调用）；
- 采样值必须有限且为正，解析器不接受补零、缺样本或与 CSV 不一致的样本；
- 3 个场景必须齐全且顺序/名称与清单一致，缺一个就整体失败；
- 解析器同时校验：CSV `status` 全为 `OK`、`iterations == 500 × 20`、
  `evidence.cpu_pinning=none`、`memory_pinning=none`、输入与 RGB 摘要与清单一致；
- base 要求 `source_mode=unpatched`、无 `-fopenmp`、`Parallel framework: none`；
- optimized 要求 `source_mode=patched`、含 `-fopenmp`、`Parallel framework: OpenMP`、
  `norm_threads=1`；
- 解析器把 `build_variant.json` 原样嵌入 `benchmark_opencv.json` 的
  `parameters.build_variant`；optimized 缺少该记录或记录中的 variant 不是 optimized 时直接失败，
  避免流水线的永久历史步骤事后才报 “build variant does not match”。

## 产物

| 文件 | 说明 |
| --- | --- |
| `build_variant.json` | 构建变体、源码包摘要、容器镜像；优化版含补丁溯源 |
| `benchmark_norm.txt` | 容器内完整原始输出（含 `OPENCV_BENCH_COMPLETE` 完成标记） |
| `result_bench-opencv.csv` | 参考格式 CSV（3 行，`scenario,iterations,ms_per_call,status`） |
| `evidence.json` | 每个场景的全部样本、CPU 集合、构建信息、输入摘要、无绑核声明 |
| `benchmark_opencv.json` | Framework 归一化结果（3 个指标） |
| `runs/<scenario>/rep<i>.json` | 每次采样一条记录（不覆盖、不丢弃） |
| `build/configure.log`、`build/build.log`、`build/activation.log` | 优化版构建与激活证据 |

## 约束与限制

- 单分支单提交，PR 不合并；正式数据只从 `performance-test-blue.yml` 产生；
- 全流程禁止 `taskset`、`numactl`、`sched_setaffinity`、`membind` 等绑核绑内存手段；
- base 只用开源版源码与默认构建参数，不做任何补丁或调优；
- optimized 只改变构建（源码补丁 + OpenMP），测量命令、数据、场景、采样数、解析器均不变；
- 补丁来自 BoostKit 仓库而非 OpenCV 官方，固定提交 `d6780524…`；升级 OpenCV 或补丁版本
  必须重新核对 sha256 并更新本文档；
- 补丁的 `KCV_NORM_T` 默认 16 线程，本用例强制为 1；因此本用例**不衡量**补丁的多线程收益，
  只衡量单线程契约下的函数实现差异；
- aarch64 optimized 已实现并在 Blue 上验证；x86_64 optimized 不可编译（NEON），
  跨架构 optimized 对比表在 x86_64 侧没有数据之前视为不完整。
