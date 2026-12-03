# opencv 4.10.0 基础版（base）性能用例

本用例在**私有 openEuler 24.03 LTS SP4 容器内原生运行**，用开源版 OpenCV 4.10.0 的
Python 绑定做 1920x1080 灰度帧 L1 范数（`cv2.norm(gray, cv2.NORM_L1)`）的单次调用时延作为性能指标。
测试素材与场景来自 boostkit 开箱测试材料 `Test/opencv`（bench.py / build_install.sh / run_bench.sh），
移植时**只去掉绑核与绑内存**，其余（输入切片、构建参数、工作负载、金标准校验、计时方式）逐项保持一致。

用例有两个构建变体，测量命令、数据、场景、预热/采样、指标与解析器完全相同，差异只在构建进 `cv2`
的源码；本文件只描述基础版。调优版（`optimized`）的来源、构建与生效检查见 [README.optimize.md](README.optimize.md)。
独立运行入口 `opencv_test.sh` 用 `--variant base|optimized` 选择变体（默认 `base`）；
基础版默认把结果写在版本目录下，调优版默认写入其下的 `optimized/` 子目录，两者不混放。

## 与参考材料的关系（base 变体）

| 项目 | 参考材料 | 本用例 base |
| --- | --- | --- |
| 源码 | opencv 4.10.0（sha256 `b2171af5…`），只用官方原样源码 | 相同，构建阶段强校验 |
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
scripts/builders/dispatch.sh       构建阶段入口（按 PERF_VARIANT 分派）
scripts/builders/base.sh           基础版构建实现
scripts/stages/{start,test,stop}.sh             运行/测试/清理阶段
scripts/harness/bench_norm.py      范数场景计时器（容器内执行，需要 numpy）
scripts/results/parse_benchmark.py 严格结果校验与 benchmark_opencv.json 生成
tests/test_container_lifecycle.py  离线契约测试（无 Docker、无素材也能跑）
```

## 容器与运行环境

- 镜像：`/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`；
  缺失时从 `repo.openeuler.org` 下载到 `PERF_WORK_DIR`。有 `.sha256sum` 时先校验，再 `docker load`；
  加载后的镜像架构必须是 `amd64`/`arm64`，容器内 `/etc/os-release` 必须是 openEuler 24.03 LTS SP4。
- 容器名：`boostkit-opencv-<arch>-<run-id>`，标签 `boostkit.opencv.run-id=<run-id>`；
  启动前会清掉其它 run-id 的同前缀容器，并拒绝复用同名容器。
- 网络：`--network=host`；用户：宿主 `$(id -u):$(id -g)`；`nofile=1048576:1048576`。
- 挂载：`PERF_WORK_DIR`、`RESULTS_DIR`、用例目录 `SCRIPT_DIR`（结果在用例目录内时可写，
  否则只读）、`/etc/passwd`、`/etc/group`，素材目录只读挂载到 `/media-input`。
- 容器内包：`gcc gcc-c++ make cmake tar curl git pkg-config python3-devel python3-numpy`。
- 仓库源切换为 `repo.huaweicloud.com/openeuler`；配置了 `PERF_PROXY` 时额外挂载 CA 锚点并
  `update-ca-trust extract`。

## 构建（base）

宿主只负责下载/校验源码包与容器镜像，解包、配置、编译、安装与载荷校验都在私有容器内完成。
基础版只用 `PERF_WORK_DIR/opencv-4.10.0/` 这一棵源码树：构建目录 `build-bench-python/`，
安装前缀 `opencv_install/`，不复用别的变体的源码树或安装前缀。

1. 取源码包：优先复用 `PERF_WORK_DIR/downloads/opencv-4.10.0.tar.gz`；否则从
   `OPENCV_SOURCE_ARCHIVE_DIR`（默认 `/home/runner/software/opencv/downloads`）复制；都没有时从
   `https://codeload.github.com/opencv/opencv/tar.gz/refs/tags/4.10.0` 下载。
   随后校验字节数 `94993429` 与 sha256
   `b2171af5be6b26f7a06b1229948bbb2bdaa74fcf5cd097e0af6378fce50a6eb9`，不符返回 30。
   宿主缺少 `docker`/`curl`/`sha256sum`/`tar` 时返回 30。
2. 启动容器，用 `dnf` 安装上面那组容器内包（失败返回 30），把源码包解包到容器内源码目录
   （失败返回 40），并在容器内探测本次使用的 python3 解释器、`Python.h`、numpy 头文件与
   libpython 路径（失败返回 40）。
3. `cmake` 配置。`<arch_flags>` 在 aarch64 上是 `-march=armv8-a`，其它架构为空：

   ```bash
   cmake -S <run>/opencv-4.10.0 -B <run>/opencv-4.10.0/build-bench-python \
       -DCMAKE_BUILD_TYPE=Release \
       -DCMAKE_INSTALL_PREFIX=<run>/opencv-4.10.0/opencv_install \
       -DCMAKE_INSTALL_LIBDIR=lib \
       -DCMAKE_C_FLAGS="-O3 -ffp-contract=off <arch_flags>" \
       -DCMAKE_CXX_FLAGS="-O3 -ffp-contract=off <arch_flags>" \
       -DBUILD_SHARED_LIBS=ON \
       -DBUILD_LIST=core,imgproc,python3 \
       -DBUILD_opencv_python3=ON -DBUILD_opencv_python2=OFF \
       -DPYTHON3_EXECUTABLE=<容器内 python3> \
       -DPYTHON3_INCLUDE_DIR=<Python.h 目录> \
       -DPYTHON3_INCLUDE_PATH=<Python.h 目录> \
       -DPYTHON3_NUMPY_INCLUDE_DIRS=<numpy 头文件目录> \
       -DPYTHON3_LIBRARY=<libpython> \
       -DPYTHON3_PACKAGES_PATH=<run>/opencv-4.10.0/opencv_install/python \
       -DOPENCV_PYTHON3_INSTALL_PATH=<run>/opencv-4.10.0/opencv_install/python \
       -DOPENCV_SKIP_PYTHON_LOADER=ON \
       -DWITH_IPP=OFF -DWITH_OPENCL=OFF -DWITH_OPENVX=OFF -DWITH_LAPACK=OFF -DWITH_EIGEN=OFF \
       -DWITH_HALIDE=OFF -DWITH_CAROTENE=OFF -DWITH_TBB=OFF -DWITH_PTHREADS_PF=OFF -DWITH_OPENMP=OFF \
       -DWITH_ITT=OFF -DWITH_VA=OFF -DWITH_VA_INTEL=OFF \
       -DBUILD_TESTS=OFF -DBUILD_PERF_TESTS=OFF -DBUILD_EXAMPLES=OFF -DBUILD_DOCS=OFF \
       -DBUILD_JAVA=OFF -DCMAKE_POLICY_VERSION_MINIMUM=3.5
   ```

   `<run>` 是 `PERF_WORK_DIR` 的简写。配置失败返回 40；配置后还要校验 `CMakeCache.txt`
   里出现 `opencv_python3`，否则返回 40。
4. `cmake --build build-bench-python --parallel "${OPENCV_BUILD_JOBS}"` 与
   `cmake --install build-bench-python`（失败返回 40）。
5. 校验安装载荷：`opencv_install/lib/libopencv_core.so` 与 `opencv_install/python/cv2*.so`
   必须存在，容器内 `import cv2` 必须来自私有前缀并报告 4.10.0，否则返回 30。
6. 写 `actual-version.txt` 与 `build_variant.json`（失败返回 30）。基础版构建不写 `build/`
   下的构建/激活日志。

基础版的构建信息必须满足：无 `-fopenmp`、`Parallel framework: none`、IPP 关闭。

## 素材

镜像里不含测试素材。运行机需在下列任一位置提供三段 YUV：

| 文件 | 字节 |
| --- | --- |
| `BQTerrace_1920x1080_60.yuv` | 1,866,240,000 |
| `Film2012_1920x1080_25_8bit_8Mbps.yuv` | 4,665,600,000 |
| `messi_1920x1080_25_1000.yuv` | 3,110,400,000 |

查找顺序：`OPENCV_MEDIA_DIR` > `/home/runner/software/media/video` > `/home/test/Test/video`；
都没有时构建阶段返回 40。素材在测试阶段只读挂载进容器 `/media-input`，
仓库里只提交 `fixtures/media.json` 中的摘要（整文件 sha256、首帧、RGB 转换与三个场景定义）。

## 运行方式

Framework 按阶段执行（`prepare` → `build` → `start` → `test` → `stop` → `finalize`），
变体由 `PERF_VARIANT` 环境变量选择（`base` 为默认）：

```bash
for stage in prepare build start test stop finalize; do
    PERF_VARIANT=base python3 framework/run_case.py \
        --case software/Media/opencv/case.yaml --version 4.10.0 \
        --architecture aarch64 --run-id "$PERF_RUN_ID" --stage "$stage" || break
done
```

Blue 流水线（正式入口，一次只跑一个架构一个变体；`variant` 默认 `base`）：

```bash
gh workflow run performance-test-blue.yml \
    -f software=opencv -f version=4.10.0 -f architecture=all \
    -f variant=base -f update_baseline=true
```

`architecture=all` 会同时跑 x86_64 与 aarch64；`update_baseline=true` 只允许在
`architecture=all` 且 `variant=base` 时使用。

工作站复现（独立入口把四个阶段一次跑完）：

```bash
OPENCV_SAMPLES=5 ./opencv_test.sh --variant base --keep-workdir
```

独立入口的清理逻辑只允许删除 `/home/runner/boostkit-perf/opencv/local-*`，其它工作目录保留。

## 结果路径

- 独立入口默认：`software/Media/opencv/results/4.10.0/<run-id>/`
- Framework：由框架传入的 `RESULTS_DIR`（本次运行的输出目录）决定，产物都写在该目录内。

两种入口产物相同：`build_variant.json`、`benchmark_norm.txt`、`result_bench-opencv.csv`、
`evidence.json`、`benchmark_opencv.json`、`runs/<scenario>/rep<i>.json`、`actual-version.txt`；
独立入口另有 `results.log`。

## 采样契约

- 每个场景 5 次预热调用、至少 5 次采样（默认 20 次 × 500 次调用）；
- 采样值必须有限且为正，解析器不接受补零、缺样本或与 CSV 不一致的样本；
- 3 个场景必须齐全且顺序/名称与清单一致，缺一个就整体失败；
- 解析器同时校验：CSV `status` 全为 `OK`、`iterations == 500 × 20`、
  `evidence.cpu_pinning=none`、`memory_pinning=none`、`source_mode=unpatched`、
  输入与 RGB 摘要与清单一致、构建信息里的并行框架为 `none`。
- 测量进程不做任何 CPU 亲和性或 NUMA 绑定；`cv2.setNumThreads(1)` 与 `OMP_NUM_THREADS=1`
  是库级/进程级设置，不限制进程可见的 CPU 集合。

## 产物

| 文件 | 说明 |
| --- | --- |
| `build_variant.json` | 构建变体、源码包摘要、容器镜像 |
| `benchmark_norm.txt` | 容器内完整原始输出（含 `OPENCV_BENCH_COMPLETE` 完成标记） |
| `result_bench-opencv.csv` | 参考格式 CSV（3 行，`scenario,iterations,ms_per_call,status`） |
| `evidence.json` | 每个场景的全部样本、CPU 集合、构建信息、输入摘要、无绑核声明 |
| `benchmark_opencv.json` | Framework 归一化结果（3 个指标） |
| `runs/<scenario>/rep<i>.json` | 每次采样一条记录（不覆盖、不丢弃） |
| `actual-version.txt` | 构建阶段记录的实际软件版本 |

## 约束与限制

- 单分支单提交，PR 不合并；正式数据只从 `performance-test-blue.yml` 产生；
- 全流程禁止 `taskset`、`numactl`、`sched_setaffinity`、`membind` 等绑核绑内存手段；
- 基础版只用官方开源源码与默认构建参数，不改动源码；
- 基础版结果只与同架构的基础版结果比较；
- 因为不绑核，绝对值与参考材料绑核数据不可直接对比；跨架构对比以同一次运行中
  x86_64 与 aarch64 的基础版结果为准。
