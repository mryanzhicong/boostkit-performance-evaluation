# libavif 0.9.3 调优版（optimized，aarch64 / `arm-opt`）

本文件只描述 `optimized` 变体：源码与基础版是**同一份** libavif 0.9.3 + AOM 3.2.0，
只是在本次任务的私有源码副本上按顺序应用仓库内两份 aarch64-only 补丁，cmake 参数与
基础版**逐字相同**（AOM `-Ofast -ffp-contract=off -fPIC`，libavif `-O3 -ffp-contract=off`），
因此两个变体的差异只有补丁本身。补丁只在 `aarch64` 上生效；其他架构（`x86_64` 等）不再
构建失败，而是走基础版构建路径构建**上游原版**，并在 `build_variant.json` 里明确标记
调优未生效（见「[x86_64（及其他非 aarch64）上的行为](#x86_64及其他非-aarch64上的行为)」）。

基础版（`base`）的容器、依赖、构建、素材、测试与指标见主 [README.md](README.md)。
两个变体共用同一套测试命令、数据、6 个场景、编码参数、1 次预热 + 20 次采样、解析器与
指标定义（`value` 为 20 次计时均值，单位 ms，方向 lower_is_better），差异只在构建。

## 调优输入与来源

- **上游源码**（与基础版相同，未改动）：
  - `libavif-0.9.3.tar.gz`，2,000,521 字节，sha256 `bcd9a1f57f982a9615eb7e2faf87236dc88eb1d0c886f3471c7440ead605060d`；
  - `aom-3.2.0.tar.gz`，4,778,299 字节，sha256 `34132ae827c469a223fe5fbb0e42ac342539649cf2b97764c9912d7333d79169`。
- **源码获取**：优先取运行机持久目录 `/home/runner/software/libavif/downloads/`；该目录缺包时
  才 `git clone --depth 1 https://gitcode.com/boostkit/libavif.git` 一次，再从仓库根目录复制同名包。
  无论来源，取到后都按**字节数 + sha256** 校验（`libavif_verify_archive`，失败返回 30）。
- **调优输入（补丁，随仓库提交，来源为参考材料 `run_bench.sh --arm-opt`）**：

  | 补丁 | 适用源码 | 字节 | sha256 |
  | --- | --- | --- | --- |
  | [`patches/libavif-0.9.3-aarch64-rgb8-yuv420-png-fast-read.patch`](patches/libavif-0.9.3-aarch64-rgb8-yuv420-png-fast-read.patch) | `libavif-0.9.3` | 10736 | `9a5faa30e7a6cdd9ae150fd9f62b4fc455ce5ac8b262968f1a0eebf9fb135fee` |
  | [`patches/aom-3.2.0-aarch64-lifecycle-deblock.patch`](patches/aom-3.2.0-aarch64-lifecycle-deblock.patch) | `aom-3.2.0` | 12129 | `364f27aacbbddb8031bbe424834fa433d26d8d3694be0db24ee7bbf71abb4536` |

  两份补丁的作用：

  - libavif 补丁：`avifPNGRead()` 对 8bit RGB PNG + BT.601 / YUV420 直读三通道（不填 alpha）；
    `src/reformat.c` 新增 NEON `avifRGB8ToYUV420NEON`，按 16 像素宽度替换标量 RGB→YUV420 循环；
  - AOM 补丁：RTCD 为 8 个 `lpf_*_dual` 启用 NEON 实现（消除 deblock 标量回退）；新增
    `aom_memalign_zeroed`（aarch64 走 `calloc` 惰性零页）与 `mi_buffers_fresh` 标记，
    省掉重复 `memset`。

  两份补丁都以 `__aarch64__` / `__ARM_NEON` 为条件，因此在其他架构上无意义：`aarch64`
  上应用补丁，其他架构用基础版构建路径构建上游原版并标记调优未生效。
- **适用架构**：补丁在 `aarch64`（`arm64` 同样接受）上生效；`x86_64` 及其他架构回退上游
  原版构建，`build_variant.json` 记 `source.mode=upstream-stock`、
  `optimization.tuned_paths_effective=false`。
- **离线目录**：补丁来自仓库内 `patches/`，无需联网；源码包可完全依赖上述本地缓存目录，
  只有缓存缺失时才访问 `gitcode.com`。
- **来源核实方式**：补丁的大小与 sha256 常量固定在 `scripts/common.sh`
  （`LIBAVIF_OPT_*_PATCH_BYTES/SHA256`），构建阶段用 `wc -c` 与 `sha256sum` 逐字复核；
  复核通过后把文件名、适用源码、字节数、sha256 写入 `build_variant.json` 的
  `optimization.patches`，可离线重算：

  ```bash
  sha256sum software/ArmNative/libavif/patches/*.patch
  wc -c software/ArmNative/libavif/patches/*.patch
  ```

## 构建（容器内实际命令）

独立入口 `libavif_test.sh --variant optimized` 与 Framework 的 build 阶段都经由
`scripts/builders/dispatch.sh` 分发到 `scripts/builders/optimized.sh` 的
`build_libavif_optimized`。实际执行顺序与失败返回码：

1. **架构分流**：`libavif_optimized_is_aarch64`（`EXPECTED_ARCH` 大小写不敏感，接受
   `aarch64`/`arm64`）判定本次是否走调优路径。
   - `aarch64`：继续下面的补丁流程，逐字不变；
   - 其他架构：打印一条 NOTICE 后调用 `libavif_optimized_stock_fallback`，即转调基础版的
     `build_libavif_base` 构建上游原版，成功后用 `build_variant.json` 记录
     `source.mode=upstream-stock`、`optimization.tuned_paths_effective=false`（见
     「x86_64（及其他非 aarch64）上的行为」），**不应用任何补丁**。
2. 初始化运行时、校验架构、解析素材目录（缺失返回 40）、校验宿主工具 `docker`/`curl`/
   `sha256sum`/`tar`（缺失返回 30）、**先校验两份补丁**（缺失、字节数不符或 sha256 不符均返回 30）。
3. 取并校验两个源码包（失败返回 30），启动本次任务的私有容器，把素材目录只读挂载到
   `/media-input`。
4. 容器内装依赖（`dnf`，失败返回 30）：

   ```bash
   gcc gcc-c++ make cmake tar curl python3 pkg-config git zlib-devel libpng-devel libjpeg-turbo-devel
   # optimized 变体额外追加；x86_64 宿主还会追加 nasm
   patch binutils
   ```

   随后确认容器内 `patch`、`nm`、`objdump` 都存在（缺失返回 30）。
5. 解包两份源码到本次任务的工作目录（失败返回 40），解包后先断言源码树是**原始未打补丁**的
   （`src/reformat.c` 不含 `avifRGB8ToYUV420NEON`、`aom_mem/aom_mem.c` 不含
   `aom_memalign_zeroed`，否则返回 40，防止重复应用）。
6. 按 **AOM → libavif** 顺序应用补丁，与参考材料 `build_install_arm_opt.sh` 的用法一致：

   ```bash
   # docker exec <perf-container> bash -c 'cd <src>; sed "s/\r$//" <patch> | patch -p1 --forward --fuzz=0'
   sed 's/\r$//' patches/aom-3.2.0-aarch64-lifecycle-deblock.patch | patch -p1 --forward --fuzz=0
   sed 's/\r$//' patches/libavif-0.9.3-aarch64-rgb8-yuv420-png-fast-read.patch | patch -p1 --forward --fuzz=0
   ```

   拒绝 fuzz、拒绝已应用的 hunk；应用后再断言源码树里没有任何 `*.rej`。补丁不干净或留下
   拒绝块都返回 40。
7. 校验补丁的源码标记（见「生效检查」第 1 层），缺失返回 40。
8. 编译 AOM（与基础版同一组参数，三个 target 依次构建后安装；任一步失败返回 40）：

   ```bash
   cmake -S "${AOM_SRC_DIR}" -B "${AOM_BUILD_DIR}" \
       -DCMAKE_INSTALL_PREFIX="${LIBAVIF_INSTALL_DIR}" \
       -DCMAKE_INSTALL_LIBDIR=lib \
       -DBUILD_SHARED_LIBS=ON \
       -DENABLE_TESTS=OFF -DENABLE_EXAMPLES=OFF -DENABLE_DOCS=OFF \
       -DCMAKE_BUILD_TYPE=Release \
       -DCMAKE_C_FLAGS="-Ofast -ffp-contract=off -fPIC" \
       -DCMAKE_POLICY_VERSION_MINIMUM=3.5
   cmake --build "${AOM_BUILD_DIR}" --target aom --parallel "${LIBAVIF_BUILD_JOBS}"
   cmake --build "${AOM_BUILD_DIR}" --target aom_static --parallel "${LIBAVIF_BUILD_JOBS}"
   cmake --build "${AOM_BUILD_DIR}" --target aom_pc --parallel "${LIBAVIF_BUILD_JOBS}"
   cmake --install "${AOM_BUILD_DIR}"
   ```

9. 编译 libavif（同样失败返回 40）：

   ```bash
   env PKG_CONFIG_PATH="${LIBAVIF_INSTALL_DIR}/lib/pkgconfig" \
       cmake -S "${LIBAVIF_SRC_DIR}" -B "${LIBAVIF_BUILD_DIR}" \
       -DCMAKE_INSTALL_PREFIX="${LIBAVIF_INSTALL_DIR}" \
       -DCMAKE_INSTALL_LIBDIR=lib \
       -DBUILD_SHARED_LIBS=ON \
       -DAVIF_CODEC_AOM=ON -DAVIF_CODEC_DAV1D=OFF \
       -DAVIF_CODEC_LIBGAV1=OFF -DAVIF_CODEC_RAV1E=OFF -DAVIF_CODEC_SVT=OFF \
       -DAVIF_BUILD_APPS=ON -DAVIF_BUILD_EXAMPLES=OFF \
       -DCMAKE_BUILD_TYPE=Release \
       -DAOM_INCLUDE_DIR="${LIBAVIF_INSTALL_DIR}/include" \
       -DAOM_LIBRARY="${LIBAVIF_INSTALL_DIR}/lib/libaom.so" \
       -DCMAKE_C_FLAGS="-O3 -ffp-contract=off" \
       -DCMAKE_POLICY_VERSION_MINIMUM=3.5
   cmake --build "${LIBAVIF_BUILD_DIR}" --parallel "${LIBAVIF_BUILD_JOBS}"
   cmake --install "${LIBAVIF_BUILD_DIR}"
   ```

10. 校验容器内产物：`avifenc` / `avifdec` 可执行，且 `--version` 报告 0.9.3（失败返回 30）。
11. 生效检查第 2–4 层（生成物、目标文件、运行期探针，见下节；失败返回 40）。
12. 写 `actual-version.txt` 与 `build_variant.json`（失败返回 30）。非 `aarch64` 不执行
    第 2–12 步，改由第 1 步的回退分支完成构建与 provenance 落盘，见下节。

工作目录按变体分流，与基础版并行不冲突：源码与 install 在
`${PERF_WORK_DIR}/libavif-0.9.3-arm-opt`（`build/`、`avif_install/`）与
`${PERF_WORK_DIR}/aom-3.2.0-arm-opt`（`build/`），探针文件在 `${PERF_WORK_DIR}/opt-probe`；
build、start、test、stop 四个阶段都解析到同一套产物。

**失败语义**：补丁缺失/被改动或容器缺 `patch`/`nm`/`objdump` 返回 30，补丁应用、源码标记、
编译、生成物或探针失败返回 40。任一失败都**不写成功的 `build_variant.json`**；`aarch64` 上
也不回退基础版构建，避免把未打补丁的二进制挂到 `optimized` 名下。非 `aarch64` 的回退是
**显式且唯一**的例外：只因架构不同才走 stock 路径，且必然写入 `upstream-stock` provenance。

## x86_64（及其他非 aarch64）上的行为

两份补丁的每个 hunk 都在 `#if defined(__aarch64__) && defined(__ARM_NEON)` 守卫内，在
`x86_64` 上应用后等价于原版。此前本变体在构建最开始直接返回 30；现在改为**构建上游原版并
如实标注调优未生效**，不再让 `optimized` 变体在非 aarch64 上无结果。

- **判定**：`libavif_optimized_is_aarch64()`（`scripts/builders/optimized.sh`）对
  `EXPECTED_ARCH` 做大小写不敏感匹配，`aarch64`/`arm64` 返回 0，其余返回 1。
  `build_libavif_optimized()` 开头即分流：非 aarch64 → `libavif_optimized_stock_fallback`，
  成功返回 0。
- **构建内容**：`libavif_optimized_stock_fallback` 只做三件事——打印一条 NOTICE、调用基础版
  构建函数 `build_libavif_base`（`dispatch.sh` 同时 source `base.sh` 与 `optimized.sh`，
  函数一定存在）、写 `build_variant.json`。因此容器镜像、容器依赖、源码包校验、cmake 参数、
  `avifenc`/`avifdec` 版本校验与基础版**完全一致**，**不应用任何补丁**（不校验补丁、不打
  `.rej`、不做 nm/objdump/探针检查）。工作目录仍是 `libavif-0.9.3-arm-opt` /
  `aom-3.2.0-arm-opt`，结果目录仍是 `results/0.9.3/optimized/<run-id>`，与 aarch64 的
  `optimized` 结果分开存放。
- **NOTICE 输出**（实际一行，`log_message` 前缀省略）：

  ```text
  NOTICE: both reference patches are aarch64-only (__aarch64__/__ARM_NEON guarded);
  this x86_64 target builds the upstream stock libavif 0.9.3 + AOM 3.2.0 source,
  so the arm-opt tuning does not take effect
  ```

  （实际为单行输出，此处仅为阅读换行。）
- **provenance**：`build_variant.json` 的 `variant` 仍是 `optimized`（结果目录与 `case.yaml`
  输出契约不变），但内容明确是未调优：

  ```json
  {
    "variant": "optimized",
    "software": "libavif",
    "version": "0.9.3",
    "architecture": "x86_64",
    "source": { "mode": "upstream-stock", "builder": "scripts/builders/base.sh::build_libavif_base" },
    "optimization": {
      "kind": "none-on-this-architecture",
      "tuned_paths_effective": false,
      "reason": "both libavif/aom patches are aarch64-only; x86_64 builds the upstream stock source",
      "patches": [ { "applied": false }, { "applied": false } ]
    },
    "parameters": { "variant": "optimized", "patched": false, "source_mode": "upstream-stock" }
  }
  ```

  同时记录 `run_id`、`container_image`、`actual_version`、两份源码包的 sha256、补丁文件名与
  `architecture_guard`、编译参数与采样参数。基础版 `write_build_variant` 会先写一份只有
  `variant=optimized` 的简版文件，回退分支随后整体覆盖它，因此最终落盘的一定是带
  stock provenance 的版本。
- **结果口径**：非 aarch64 的 `optimized` 结果本质上就是上游原版。它**不能**当作调优收益，
  也**不能**与 aarch64 的 `optimized` 结果直接比较；若要比，请把它与**同架构基础版**结果
  并置（两者源码等价），差异只反映构建环境噪声。
- **已知不一致**：`test` 阶段 evidence 的 `source_mode` 仍由 `scripts/common.sh` 按
  `PERF_VARIANT` 推导（optimized → `aarch64-patched`），本次改动范围不含 `common.sh` 与
  `stages/`，因此非 aarch64 上 evidence 的 `source_mode` 暂时仍写作 `aarch64-patched`。
  判定一次运行是否真正调优，请以 `build_variant.json` 的 `source.mode` /
  `optimization.tuned_paths_effective` 为准；要消除该不一致，需要后续把 `LIBAVIF_SOURCE_MODE`
  改为按架构推导。

## 生效检查

下列四层证据只适用于 `aarch64`（补丁真正生效的那条路径）；非 aarch64 的回退构建不执行
任何一层，它的 provenance 直接写明调优未生效。`aarch64` 上编译成功本身不算生效，构建
阶段必须依次通过四层证据：

1. **源码标记**：`src/reformat.c` 含 `avifRGB8ToYUV420NEON` 与 `firstScalarRow`；
   `apps/shared/avifpng.c` 含 `useRGB`；`aom_dsp/arm/loopfilter_neon.c` 含
   `DEFINE_LPF_HORIZONTAL_DUAL(aom_lpf_horizontal_4)` / `DEFINE_LPF_VERTICAL_DUAL(aom_lpf_vertical_4)`
   （补丁以宏展开生成 8 个 dual 内核，源码里没有展开后的名字）；`aom_dsp/aom_dsp_rtcd_defs.pl`
   含 `sse2 neon`；`aom_mem/aom_mem.c` 含 `aom_memalign_zeroed`；`av1/common/alloccommon.c`
   含 `mi_buffers_fresh`。
2. **生成物**：AOM 构建树生成的 `aom_dsp_rtcd.h` 中 8 个
   `aom_lpf_{horizontal,vertical}_{4,6,8,14}_dual_neon` 全部出现（证明 RTCD 真的选中 NEON
   实现）；`libaom.a` 中能用 `nm` 找到 `aom_lpf_vertical_14_dual_neon`、
   `aom_lpf_horizontal_4_dual_neon`、`aom_memalign_zeroed` 符号。
3. **目标文件**：`reformat.c.o` 反汇编含 NEON `ld3`（`objdump -d` 匹配 `[[:space:]]ld3[[:space:]]`）；
   标量 RGB→YUV 路径不会产生该指令。
4. **运行期探针**：在容器内用 `python3` 生成确定性的 1920×1080 8-bit RGB PNG，用打补丁后的
   `avifenc`（`LD_LIBRARY_PATH=<install>/lib`）以
   `--codec aom --yuv 420 --speed 8 --jobs 8 --min 32 --max 32 --tilerowslog2 0 --tilecolslog2 2`
   编码同一张图两次，两次 `.avif` 的 sha256 必须相同（结果记入 `build_variant.json` 的
   `optimization.verification.probe_encoded_sha256`）；随后 `avifdec --ignore-icc` 解出非空且以
   `YUV4MPEG2` 开头的 Y4M。

「编码输出与基础版逐字节一致」这条性质**不在构建期自证**：补丁的 NEON 条件同时接受 RGB 与
RGBA，单次构建内构造不出标量对照。做法是让每个场景在 evidence 里记录 `encoded_sha256` 与
`decoded_yuv_sha256`，流水线跑完后与**同架构基础版结果**按场景比对（见下节）。

## 运行

独立入口（`optimized` 在 `aarch64` 上应用补丁；其他架构构建上游原版并标注调优未生效）：

```bash
cd software/ArmNative/libavif
bash libavif_test.sh --variant optimized
# 调试用：保留工作目录、减少采样
LIBAVIF_SAMPLES=5 ./libavif_test.sh --variant optimized --keep-workdir
```

`--variant optimized` 一次跑完 build/start/test/stop 四个阶段；默认结果目录是
`results/0.9.3/optimized/<run-id>`（未给 `PERF_RUN_ID` 时用 `local-<UTC 时间>-<pid>`），
可用 `--results-dir DIR` 覆盖。

Framework 六阶段（Framework 没有 `--variant` 参数，变体只通过 `PERF_VARIANT` 环境变量透传，
`case.yaml` 的四个阶段脚本都读它）：

```bash
PERF_VARIANT=optimized python3 framework/run_case.py --case software/ArmNative/libavif/case.yaml \
    --version 0.9.3 --architecture aarch64 --run-id "$PERF_RUN_ID"
```

Blue 工作流（[`.github/workflows/performance-test-blue.yml`](../../../.github/workflows/performance-test-blue.yml)）
入参：`software=libavif`、`version=0.9.3`、`architecture=aarch64`、`variant=optimized`、
`update_baseline=false`。工作流显式拒绝为 `optimized` 更新 `baseline.json`
（`optimized results cannot update the base baseline.json`），因此调优结果只进
`optimized/` 结果目录，不与基础版 baseline 混合。

## 结果与比较口径

- 指标、场景、采样与解析器与主 [README.md](README.md) 完全一致：6 个场景、单位 ms、
  `lower_is_better`、`value` 为 1 次预热 + 20 次计时（`LIBAVIF_SAMPLES` 最少 5）的均值，
  原始样本逐条落盘 `runs/<scenario>/rep<i>.json`。
- `aarch64` 的 evidence 里 `source_mode="aarch64-patched"`（基础版为 `unpatched`）；解析器通过
  `--source-mode` 交叉校验该字段，基础版的 evidence 不能冒充调优版结果。非 aarch64 的回退
  运行见「x86_64（及其他非 aarch64）上的行为」中的已知不一致说明。
- `build_variant.json` 的 `variant="optimized"`，`aarch64` 上另外记录补丁 provenance（文件名 /
  适用源码 / 字节 / sha256）、四层验证结果与 `probe_encoded_sha256`、编译器版本、AOM 与
  libavif 的 C flags，以及实际安装版本；非 aarch64 的上记录 `source.mode=upstream-stock` 与
  `optimization.tuned_paths_effective=false`。
- **只比较同变体**：`optimized` 只与 `optimized` 结果比较，不与基础版历史值混算，也不作为
  基础版 baseline；本用例不生成同架构「基础版 → 调优版」的前后对照。
- 非 aarch64 的 `optimized` 结果虽然存在（上游原版），但**不是调优结果**，只是把 stock
  构建挂在 `optimized` 结果目录下并加注 provenance；它不能与 aarch64 的 `optimized` 结果
  比较，也不构成跨架构调优对照。
- bit-exact 核对方式：取 `optimized` 每个场景的 `encoded_sha256` 与 `decoded_yuv_sha256`，
  与**同架构基础版**同参数跑出的同名场景逐一比对。本分支已按此方式核对过 aarch64 的
  6 个场景，两个摘要与基础版**逐场景全等**，即补丁只改变耗时、不改变码流。

## 与基础版的差异 / 不变项

**差异（仅构建与激活）**：

- 源码：`aarch64` 上在私有副本上额外应用两份 aarch64-only 补丁（逐字节校验，拒绝 fuzz 与
  `.rej`）；非 aarch64 与基础版一致，用原始未修改的上游源码（基础版会断言这一点）；
- 工具链依赖：容器内额外安装 `patch`、`binutils`，并在构建开始前要求 `patch`/`nm`/`objdump` 可用；
- 工作目录：`libavif-0.9.3-arm-opt`、`aom-3.2.0-arm-opt`（基础版不带 `-arm-opt` 后缀），
  两套构建可在同一台机器并存；
- 结果落点：`results/0.9.3/optimized/<run-id>`（基础版为 `results/0.9.3/<run-id>`）；
- 元数据：`aarch64` 上 evidence 的 `source_mode` 为 `aarch64-patched`，`build_variant.json`
  额外带 patch provenance、四层验证与探针摘要；非 aarch64 上写 `upstream-stock` provenance；
- 架构分流：补丁只在 `aarch64` 生效；其他架构回退基础版构建并标注调优未生效（基础版
  `x86_64` 与 `aarch64` 都可跑）。

**不变项**：容器镜像与依赖基线、素材与 6 个场景、`avifenc` 编码参数（AOM、`--yuv 420`、
`--speed 8`、`--jobs 8`、QP 20/32、`--tilerowslog2 0 --tilecolslog2 2`）、1 次预热 + 20 次采样、
均值统计、解析器校验规则、指标定义与方向、完全不绑核不绑 NUMA、`result_bench-libavif.csv`
的文件名与列格式（仍为 `scenario,iterations,ms_per_image,status`）。

与参考材料 `--arm-opt` 的两处**有意**差异：

- 参考材料在 `x86_64` 上只打印告警并**回退到 stock**，结果标签仍写作 `arm-opt`；本用例同样
  回退 stock，但强制在 `build_variant.json` 写 `source.mode=upstream-stock` 与
  `optimization.tuned_paths_effective=false`，让「未调优」在产物里可机读；
- 参考材料写 `result_bench-libavif-arm-opt.csv`；本用例结果目录已按变体分流，文件名仍取
  `case.yaml` 契约固定的 `result_bench-libavif.csv`。

## 已知限制

- 补丁仅在 `aarch64` 生效：`x86_64` 及其他架构构建上游原版并写入 stock provenance，
  这些结果不是调优结果；test 阶段 evidence 的 `source_mode` 仍按变体推导，非 aarch64 上
  暂时仍显示 `aarch64-patched`（详见「x86_64（及其他非 aarch64）上的行为」）；
- 「与基础版逐字节一致」不在构建期自证，必须靠跑完流水线后比对 `encoded_sha256` /
  `decoded_yuv_sha256`；构建期只能证明补丁进入源码、目标文件与运行期可复现编码；
- 结果不能与基础版直接比较，也不能作为基础版 baseline；两套结果只在验证码流一致
  （`encoded_sha256` / `decoded_yuv_sha256` 比对）时并置，耗时数值按变体分别归档；
- 场景仍是 3 段 1080p 首帧的 6 个 QP 组合，没有覆盖 10bit、RGBA 输入、缩放、多线程数
  等其他路径；
- 补丁是参考材料 `--arm-opt` 的逐字节内置副本，替换或升级补丁必须同步更新
  `scripts/common.sh` 里的字节数与 sha256 常量，否则构建在补丁校验阶段返回 30；
- 构建机与整机直跑不同：所有命令都在私有 openEuler 24.03 LTS SP4 容器内执行，
  绝对值只与同样在本用例容器内跑出的结果可比。

## 参考

- 主文档（基础版）：[README.md](README.md)
- 补丁：[patches/libavif-0.9.3-aarch64-rgb8-yuv420-png-fast-read.patch](patches/libavif-0.9.3-aarch64-rgb8-yuv420-png-fast-read.patch)、
  [patches/aom-3.2.0-aarch64-lifecycle-deblock.patch](patches/aom-3.2.0-aarch64-lifecycle-deblock.patch)
- 参考材料：boostkit 开箱测试材料 `Test/libavif`（`build_install.sh` / `run_bench.sh --arm-opt`），
  对齐上游 `6c69c13d`（"Simplify benchmark deployment and runtime checks"）
- 工作流：[`.github/workflows/performance-test-blue.yml`](../../../.github/workflows/performance-test-blue.yml)
- 实现：`scripts/builders/optimized.sh`（构建与生效检查）、`scripts/builders/dispatch.sh`
  （按 `PERF_VARIANT` 分发）、`scripts/common.sh`（补丁常量、工作目录与结果目录分流）
