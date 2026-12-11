# opencv 4.10.0 调优版（optimized，aarch64 鲲鹏补丁）

本文件只描述 `optimized` 变体：源码包与基础版完全相同，外加三个 BoostKit 鲲鹏补丁，
在私有 openEuler 24.03 LTS SP4 容器内编出带 NEON `cv::norm` 的 `cv2`。
基础版（`base`）的容器、构建、素材、指标见主 [README.md](README.md)；
两个变体共用同一套测试命令、数据、场景、预热/采样、指标定义与
[parse_benchmark.py](scripts/results/parse_benchmark.py)，唯一差异是构建。
补丁使用无保护的 NEON intrinsics，因此调优只能在 aarch64 上使能；其它架构（如 `x86_64`）
按“优化逻辑隔离”构建上游 stock 源码，并在 `build_variant.json` 里标记
`optimization.tuned_paths_effective=false`，保证优化流水线在两架构都能编译、跑完。

调优版仍测 opencv `4.10.0`：同一份官方源码包 + 三个 BoostKit 补丁，度量
`cv2.norm(gray, cv2.NORM_L1)`（1920x1080 gray8 首帧）的单次调用时延。
由于补丁把该路径改成 OpenMP 并行（`KCV_NORM_T` 默认 16 线程），而本用例的契约是单线程，
harness 强制 `KCV_NORM_T=1`；因此调优版衡量的是“单线程契约下的函数实现差异”，不是补丁的
多线程收益。

## 调优输入与来源

源码包与基础版一致（官方 tag 4.10.0），不新增替换依赖：

| 项目 | 值 |
| --- | --- |
| 源码 URL | `https://codeload.github.com/opencv/opencv/tar.gz/refs/tags/4.10.0` |
| 源码 sha256 | `b2171af5be6b26f7a06b1229948bbb2bdaa74fcf5cd097e0af6378fce50a6eb9` |
| 源码字节数 | `94993429` |
| 补丁来源仓库 | <https://gitcode.com/boostkit/opencv> |
| 补丁固定提交 | `d67805242f5e3709f86afaf54dc9c9d0354f125f` |
| 适用架构 | 调优仅 `aarch64` 生效；`x86_64` 构建上游 stock 并标记调优未生效 |

三个补丁已随仓库提交在 `fixtures/`，构建前逐个校验，不依赖运行机上的 gitcode 克隆：

| 补丁文件 | 字节 | sha256 |
| --- | ---: | --- |
| [0001-opencv_4.10.0-optimize-core-v1.0.1.patch](fixtures/0001-opencv_4.10.0-optimize-core-v1.0.1.patch) | 86613 | `c63fc717844a9121ef20d180e86d6bf1877ee2af141fdaf1011ee8c4d53eb2a9` |
| [0002-opencv_4.10.0-optimize-imgproc-v1.0.1.patch](fixtures/0002-opencv_4.10.0-optimize-imgproc-v1.0.1.patch) | 13954 | `3973c515c545468ba7bf21f06e25ce86dacb98a5ce346fa50384ed2370d8a43e` |
| [0003-opencv_4.10.0-optimize-v1.0.0.patch](fixtures/0003-opencv_4.10.0-optimize-v1.0.0.patch) | 152760 | `23be693c4d58c0ae073fbb8b542f7e87e783c3d191fa77c42f94c1fd4f2c67db` |

来源核实方式：`scripts/common.sh` 里的 `OPENCV_OPT_SOURCE_REPO` / `OPENCV_OPT_SOURCE_COMMIT`
与上表一致；`fixtures/` 下的补丁是唯一输入，字节数与 sha256 都写在 `OPENCV_OPT_PATCH_*`
常量里。宿主侧 `opencv_verify_optimized_patches` 用 `wc -c` 与 `sha256sum`
（无则 `shasum -a 256`）逐个比对，补丁缺失、字节数或摘要不符都返回 30，并在日志里打印
固定提交的前 12 位。校验通过后源码包仍走基础版那条校验（字节数 + sha256，失败 30）。

## 构建（容器内实际命令）

变体由 `PERF_VARIANT=optimized` 选择：[dispatch.sh](scripts/builders/dispatch.sh) 调
[build_opencv_optimized](scripts/builders/optimized.sh)；其它取值返回 10。
下面每一步都通过容器执行（`docker exec [-e HOME/TMPDIR/PERF_RUN_ID] [--workdir <dir>] <container> ...`），
为可读性省略公共选项。`<run>` = `PERF_WORK_DIR`，`<case>` = 用例目录 `SCRIPT_DIR`
（容器内挂到同一绝对路径），`<src>` = `<run>/opencv-4.10.0-optimized`。

实际顺序是：架构门禁 → 宿主侧校验三个补丁 → 取源码包并校验 → 启动容器 →
容器内装依赖 → 建私有源码树 → 打补丁与完整性检查 → 配置 → 编译安装 → 载荷与激活检查 → 写记录。

```bash
# 0) 优化逻辑隔离：EXPECTED_ARCH 规范化后不是 aarch64 时，走 stock 回退——
#    以基础版构建上游原版并写入 build_variant.json（tuned_paths_effective=false），
#    不再以 30 失败。

# 1) 安装依赖（含 patch / binutils），失败返回 30
dnf -y --setopt=install_weak_deps=False --setopt=tsflags=noscripts \
    install gcc gcc-c++ make cmake tar curl git pkg-config python3-devel python3-numpy \
    patch binutils

# 2) 建私有源码树：只允许以 -optimized 结尾的目录，否则返回 30；
#    rm -rf / mkdir / 解包失败返回 40
rm -rf <src>
mkdir -p <src>
tar -xzf <run>/downloads/opencv-4.10.0.tar.gz --strip-components=1 -C <src>

# 3) 按文件名顺序打补丁，任一失败返回 30
cd <src>
patch -p1 --batch --forward --input <case>/fixtures/0001-opencv_4.10.0-optimize-core-v1.0.1.patch
patch -p1 --batch --forward --input <case>/fixtures/0002-opencv_4.10.0-optimize-imgproc-v1.0.1.patch
patch -p1 --batch --forward --input <case>/fixtures/0003-opencv_4.10.0-optimize-v1.0.0.patch

# 4) 打补丁后的完整性检查，任一不符返回 30：
#    - 源码树里不能残留 *.rej / *.orig
#    - modules/core/src/norm.cpp 必须含 kcv_norm_L1 与 KCV_NORM_T
find <src> \( -name '*.rej' -o -name '*.orig' \) -print -quit     # 必须为空
grep -q 'kcv_norm_L1' <src>/modules/core/src/norm.cpp
grep -q 'KCV_NORM_T' <src>/modules/core/src/norm.cpp

# 5) 配置：除 WITH_OPENMP=ON 外与基础版一致；日志 tee 到 <results>/build/configure.log，
#    set -o pipefail 保证 cmake 失败返回 40
cmake -S <src> -B <src>/build-bench-python \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=<src>/opencv_install \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_C_FLAGS='-O3 -ffp-contract=off -march=armv8-a' \
    -DCMAKE_CXX_FLAGS='-O3 -ffp-contract=off -march=armv8-a' \
    -DBUILD_SHARED_LIBS=ON \
    -DBUILD_LIST=core,imgproc,python3 \
    -DBUILD_opencv_python3=ON -DBUILD_opencv_python2=OFF \
    -DPYTHON3_EXECUTABLE=<容器内 python3> \
    -DPYTHON3_INCLUDE_DIR=<Python.h 目录> \
    -DPYTHON3_INCLUDE_PATH=<Python.h 目录> \
    -DPYTHON3_NUMPY_INCLUDE_DIRS=<numpy 头文件目录> \
    -DPYTHON3_LIBRARY=<libpython> \
    -DPYTHON3_PACKAGES_PATH=<src>/opencv_install/python \
    -DOPENCV_PYTHON3_INSTALL_PATH=<src>/opencv_install/python \
    -DOPENCV_SKIP_PYTHON_LOADER=ON \
    -DWITH_IPP=OFF -DWITH_OPENCL=OFF -DWITH_OPENVX=OFF -DWITH_LAPACK=OFF -DWITH_EIGEN=OFF \
    -DWITH_HALIDE=OFF -DWITH_CAROTENE=OFF -DWITH_TBB=OFF -DWITH_PTHREADS_PF=OFF -DWITH_OPENMP=ON \
    -DWITH_ITT=OFF -DWITH_VA=OFF -DWITH_VA_INTEL=OFF \
    -DBUILD_TESTS=OFF -DBUILD_PERF_TESTS=OFF -DBUILD_EXAMPLES=OFF -DBUILD_DOCS=OFF \
    -DBUILD_JAVA=OFF -DCMAKE_POLICY_VERSION_MINIMUM=3.5 2>&1 | tee <results>/build/configure.log

# 6) 配置后校验 CMakeCache.txt 含 opencv_python3，否则返回 40
grep -q 'opencv_python3' <src>/build-bench-python/CMakeCache.txt

# 7) 编译与安装，失败返回 40；编译日志 tee 到 <results>/build/build.log
#    OPENCV_BUILD_JOBS 默认是容器内 nproc
cmake --build <src>/build-bench-python --parallel "$OPENCV_BUILD_JOBS" 2>&1 | tee <results>/build/build.log
cmake --install <src>/build-bench-python
```

`<容器内 python3>`、`<Python.h 目录>`、`<numpy 头文件目录>`、`<libpython>` 由构建阶段在容器内
执行的一段 python3 探测输出（失败返回 40），与基础版共用同一段逻辑。
之后依次执行：载荷校验（`libopencv_core.so`、`cv2*.so`、`cv2.__version__` 含 4.10.0，失败 30）
→ 激活检查（下一节，失败 30）→ 写 `actual-version.txt`（失败 30）→ 写
`<results>/build_variant.json`（失败 30）。

失败语义：架构门禁、补丁校验/应用、源码完整性检查、容器内依赖安装、载荷与激活检查都返回 30；
容器启动失败返回 40（镜像下载/校验/加载失败返回 30），解包、配置、编译、安装返回 40。
失败路径不写 `build_variant.json`，也不会回退去跑基础版；该文件只在全部检查通过后的最后一步写，
内容包含：`variant=optimized`、顶层 `parameters.variant/source_mode=patched/norm_threads`、
源码包 sha256、补丁仓库与提交、三个补丁的文件名/sha256/字节数、编译器与 CMake 版本、
`openmp=true`、`norm_threads`（默认 1）。

## 生效检查

编译成功不等于调优生效。构建阶段按顺序检查（见
[opencv_verify_optimized_activation](scripts/common.sh) 与
[check_optimized.py](scripts/harness/check_optimized.py)），任一项不满足返回 30：

1. `nm -D --defined-only <src>/opencv_install/lib/libopencv_core.so` 中存在 `getenvT` 导出符号；
2. `libopencv_core.so` 中包含 `KCV_NORM_T` 字符串（`grep -a`）；
3. 用 `KCV_NORM_T=1`、`PYTHONPATH`/`LD_LIBRARY_PATH` 指向私有前缀运行
   `python3 <case>/scripts/harness/check_optimized.py --install-dir <src>/opencv_install --expected-version 4.10.0`：
   `cv2.__version__` 以 4.10.0 开头，`getBuildInformation()` 含 `-fopenmp` 且
   `Parallel framework: OpenMP`，`cv2.ipp.useIPP()` 为假；
4. 同一探针验证 `cv2.norm(gray, cv2.NORM_L1)` 与 `gray.sum(dtype=np.uint64)` 相等；
5. 同一探针对**非连续** CV_8U 矩阵调用 `cv2.norm`：补丁版 `kcv_norm_L1` 的
   `CV_Assert(src.isContinuous())` 必须抛 `cv2.error`，stock 版会正常算完，因此这个异常是
   “补丁代码确实被加载并执行”的功能指纹。该矩阵用 `as_strided` 构造成 1080x1920、行跨度 3840
   的带填充视图——Python 绑定会把普通 numpy 切片复制成连续内存，只有“末轴步长为 1、行跨度大于
   列宽”的视图才会被原样包装成非连续 `Mat`；
6. 探针输出 `OPENCV_OPTIMIZED_ACTIVE`，完整输出写入 `<results>/build/activation.log`。

启动阶段会把同一探针再跑一遍；测试阶段的 harness 与解析器还会要求 evidence 里
`source_mode=patched`、`norm_threads=1`、构建信息含 `-fopenmp` 且并行框架为 OpenMP，
否则整轮失败（test 阶段返回 50）。

## 运行

Framework 按阶段执行，变体用 `PERF_VARIANT` 指定：

```bash
for stage in prepare build start test stop finalize; do
    PERF_VARIANT=optimized python3 framework/run_case.py \
        --case software/ArmAppSupport/opencv/case.yaml --version 4.10.0 \
        --architecture aarch64 --run-id "$PERF_RUN_ID" --stage "$stage" || break
done
```

Blue 流水线（正式入口，一次只跑一个架构一个变体）：

```bash
gh workflow run performance-test-blue.yml \
    -f software=opencv -f version=4.10.0 -f architecture=aarch64 \
    -f variant=optimized -f update_baseline=false
```

调优版**必须** `update_baseline=false`：`prepare_result_history.py` 对
`variant=optimized` + `update_baseline=true` 直接报错，工作流也会在 prepare 阶段拒绝。
调优版结果不写入基础版 `baseline.json`。

工作站复现（需要 aarch64 + Docker）：

```bash
OPENCV_SAMPLES=5 ./opencv_test.sh --variant optimized --keep-workdir
```

独立入口在 `PERF_VARIANT=optimized` 且未指定 `--results-dir` 时，默认结果目录是
`software/ArmAppSupport/opencv/results/4.10.0/optimized/<run-id>/`；指定了目录则用指定目录。
工作目录仍是 `/home/runner/boostkit-perf/opencv/local-*`，清理逻辑只删这个前缀。

## 结果与比较口径

产物与基础版同构：`build_variant.json`、`benchmark_norm.txt`、`result_bench-opencv.csv`、
`evidence.json`、`benchmark_opencv.json`、`runs/<scenario>/rep<i>.json`、`actual-version.txt`；
调优版另有 `<results>/build/configure.log`、`<results>/build/build.log`、
`<results>/build/activation.log`。独立入口再写 `results.log`。

`build_variant.json` 在顶层带 `"parameters": {"variant": "optimized", "source_mode": "patched", ...}`，
Framework 的归一化步骤按 case.yaml 的 output 名把它暴露成
`normalized_result.parameters.build_variant`；永久历史步骤用它确认 optimized 结果确实来自
调优构建，并把结果放进版本目录下的 `optimized/` 子目录。

比较口径：

- 指标定义、单位（ms/call）、方向（lower_is_better）、场景名与解析器与主 [README.md](README.md) 完全相同；
- 只比较同变体的跨架构结果（x86_64 optimized vs aarch64 optimized），
  本分支只声明 aarch64 optimized，x86_64 侧暂无数据；
- 不生成同架构 base→optimized 的前后对照：两者源码不同，且调优版不更新基础版 baseline；
- 调优版与基础版的结果分开存放（`optimized/` 子目录），不可混跑、混放。

## 与基础版的差异 / 不变项

差异只在构建与激活：

| 项目 | base | optimized |
| --- | --- | --- |
| 源码树 | `<run>/opencv-4.10.0/` | `<run>/opencv-4.10.0-optimized/`（每次 `rm -rf` 重建，不复用 base 的树） |
| 源码内容 | 官方 4.10.0 原样 | 官方 4.10.0 + 三个鲲鹏补丁（`patch -p1 --batch --forward`） |
| 并行后端 | `-DWITH_OPENMP=OFF`，`Parallel framework: none` | `-DWITH_OPENMP=ON`，`Parallel framework: OpenMP` |
| 运行时线程 | `cv2.setNumThreads(1)` | 同上，并强制 `KCV_NORM_T=1`（补丁默认 16 线程） |
| 容器内额外包 | 无 | `patch`、`binutils` |
| 构建/激活日志 | 不写 | `build/configure.log`、`build/build.log`、`build/activation.log` |
| 架构 | x86_64 / aarch64 | 仅 aarch64 |

不变项：源码包 URL/sha256、`cmake` 的其余参数、`core,imgproc,python3` 模块集合、
`-O3 -ffp-contract=off -march=armv8-a`、素材与 3 个场景、5 次预热 + 20 次 × 500 次调用、
中位数上报、CSV/evidence 格式、`parse_benchmark.py` 校验、指标定义、无 CPU/内存绑定。

## 已知限制

- 仅 aarch64：补丁用无保护 NEON intrinsics，x86_64 上构建阶段返回 30，不回退 base，
  因此跨架构 optimized 对比在 x86_64 有数据前不完整。
- 不衡量补丁的多线程收益：`KCV_NORM_T` 被强制为 1，上报的是单线程时延；调优版与基础版的
  差异只体现单线程实现差异。
- 补丁来自 BoostKit 仓库而非 OpenCV 官方（固定提交 `d6780524…`）；升级 OpenCV 或补丁版本
  必须重新核对 sha256、更新本文档与 `common.sh` 常量。
- 调优版不能更新基础版 baseline，也不能与基础版互为前后对照；正式对比只在同变体跨架构之间做。
- 与整机直跑（参考材料绑核数据）不可直接比较：本用例全流程不做绑核/绑内存。
- 调优版与基础版共用同一套解析器，因此 evidence 必须满足 `source_mode=patched`、
  `norm_threads=1`、OpenMP 构建信息，缺一项即判失败。

## 参考

- 基础版说明：[README.md](README.md)
- 构建实现：[scripts/builders/optimized.sh](scripts/builders/optimized.sh)、
  [scripts/builders/dispatch.sh](scripts/builders/dispatch.sh)、
  [scripts/common.sh](scripts/common.sh)
- 激活探针：[scripts/harness/check_optimized.py](scripts/harness/check_optimized.py)
- 计时与解析：[scripts/harness/bench_norm.py](scripts/harness/bench_norm.py)、
  [scripts/results/parse_benchmark.py](scripts/results/parse_benchmark.py)
- 补丁：[fixtures/0001-opencv_4.10.0-optimize-core-v1.0.1.patch](fixtures/0001-opencv_4.10.0-optimize-core-v1.0.1.patch)、
  [fixtures/0002-opencv_4.10.0-optimize-imgproc-v1.0.1.patch](fixtures/0002-opencv_4.10.0-optimize-imgproc-v1.0.1.patch)、
  [fixtures/0003-opencv_4.10.0-optimize-v1.0.0.patch](fixtures/0003-opencv_4.10.0-optimize-v1.0.0.patch)
- BoostKit 补丁仓库：<https://gitcode.com/boostkit/opencv>（提交 `d67805242f5e3709f86afaf54dc9c9d0354f125f`）
- 上游源码：<https://codeload.github.com/opencv/opencv/tar.gz/refs/tags/4.10.0>
