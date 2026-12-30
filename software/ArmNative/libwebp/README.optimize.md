# libwebp 1.2.1 调优版（optimized，aarch64 无损编码）

本文件只描述 `optimized` 变体：在与基础版**完全相同的 libwebp 1.2.1 源码与 CMake
参数**上，把仓库内固化的一份 aarch64 无损编码补丁打进本次任务的私有源码副本。
补丁**只在 aarch64 上生效**；x86_64 及其他非 aarch64 架构改走“上游原版回退”，
用基础版构建路径生成原版产物，并在 provenance 里显式标记调优未生效（见下文
「x86_64（及其他非 aarch64）上的行为」）。
基础版（`base`）的容器、构建、数据与指标见主
[README.md](README.md)；两个变体共用同一套测试命令（`cwebp -quiet -lossless -z 0
-exact -mt`）、同一份确定性 dashboard 素材、同样 2 个场景、同样的 1 次预热 + 20 次
采样、同一个解析器与同一组指标名，差异只在构建。

## 调优输入与来源

- 源码：与基础版同一份 `libwebp-1.2.1.tar.gz`（`4100806` 字节，sha256
  `808b98d2f5b84e9b27fdef6c5372dac769c3bda4502febbfa5031bd3c4d7d018`），构建阶段
  强校验大小与摘要。
- 补丁：`patches/libwebp-1.2.1-aarch64-lossless.patch`，`35202` 字节，sha256
  `5e785a0261b70336d0cda6f8c3215785efdc19b78eec6a201ee9bb98c60484b9`，文件内无 CR。
- 来源：boostkit 开箱测试材料 `Test/libwebp` @ `e2eed0e6`（2026-11-30）中
  `--arm-opt` 路径使用的同一份补丁；仓库内副本与其**逐字节相同**，随用例提交，
  运行时不联网取补丁。
- 生效架构：**仅 aarch64**。`EXPECTED_ARCH` 与宿主 `uname -m` 都是 aarch64 时才走
  打补丁的调优路径；其他架构构建上游原版并把“调优未生效”写进
  `build_variant.json`，不会把原版结果当成调优结果（见下文对应章节）。
- 离线目录：补丁位于用例目录 `patches/`，容器内经用例目录挂载读取（Framework 下该
  目录只读）；源码包优先取
  `/home/runner/software/libwebp/downloads/libwebp-1.2.1.tar.gz`，缺失时才按
  `scripts/common.sh` 中固化的三个 URL 依次下载。
- 来源核实：补丁的字节数与 sha256 钉死在 `scripts/common.sh`
  （`LIBWEBP_OPT_PATCH_BYTES` / `LIBWEBP_OPT_PATCH_SHA256`）；离线契约测试
  `tests/test_container_lifecycle.py::test_optimized_patch_is_the_pinned_artifact`
  逐字节复核仓库内副本；每次构建前 `libwebp_optimized_verify_patch` 再校验一次。

补丁内容（共 8 个文件）：

| 文件 | 优化点 |
| --- | --- |
| `src/utils/bit_writer_utils.h` | aarch64 走 64 位 bit writer 累加器（与 x86_64 同一路径） |
| `src/dsp/lossless_enc_neon.c` | `VectorMismatch_NEON`、`PredictorSub{0,1,2,11}_NEON` 并挂到 `VP8LEncDspInitNEON` |
| `src/dsp/lossless_common.h` | `VP8LColorRunLength` 同色段快速计数 |
| `src/enc/backward_references_enc.c`、`src/utils/utils.c` | 用 `VP8LColorRunLength` 跳过同色像素 |
| `src/enc/vp8l_enc.c` | `CopyAndSubtractGreen`、`FillPaletteRun`、`StoreImageToBitMask` 合并写位 |
| `src/dsp/alpha_processing_neon.c` | `PackRGB_NEON`、`HasAlpha8b_NEON`、`HasAlpha32b_NEON` |
| `imageio/pngdec.c` | `ReadPNGFast` / `PNGUnfilterRows` / `PNGConvertRGB(A)` / `PNGRowToARGB`：PNG 快速解码 + NEON ARGB 转换 + chunk CRC |

补丁自带**位精确**的声明（编码输出的 WebP 字节不变，收益只来自产生这些字节的
代码）。本用例不自动做这项对比（`optimized` 流水线不跑 `base` 变体），但构建阶段
会把一次 probe 编码（`dashboard.png`，`cwebp -lossless -z 0 -exact -mt`）的
`probe.input_sha256` / `probe.output_sha256` 写进 `build_variant.json`，随时可以拿来
和任一次 `base` 运行的 `evidence.json`（`dashboard_lossless_z0.output_sha256`）比对。

## 构建（容器内实际命令）

在 aarch64 上，`dispatch.sh` 收到 `PERF_VARIANT=optimized` 后调用
`build_libwebp_optimized`，依次执行下面这些步骤（`libwebp_container_exec*` 就是
`docker exec`，工作目录与用户按需指定）；非 aarch64 不走这条路径，见下一节：

1. **主机侧先验补丁**（容器还没起）：`patches/libwebp-1.2.1-aarch64-lossless.patch`
   存在、字节数等于 `35202`、sha256 等于钉死值、不含 `\r`；任一不符 `return 30`。
2. **取源码包并校验**（与基础版相同）：本地目录优先，否则三个 URL 依次下载；
   大小/摘要不符 `return 30`。
3. **起容器**（与基础版相同）：openEuler 24.03 LTS SP4，`--network=host`，把
   work 目录、结果目录、用例目录（Framework 下以只读方式挂载）bind mount 进去，
   校验镜像 release 与架构。
4. **装依赖**（比基础版多 `patch`、`binutils`）：

   ```bash
   docker exec --user 0 <container> dnf -y --setopt=install_weak_deps=False \
       --setopt=tsflags=noscripts install \
       gcc gcc-c++ make cmake tar curl python3 libpng-devel libjpeg-turbo-devel zlib-devel \
       patch binutils
   ```

   x86_64 的 `nasm` 由 `LIBWEBP_CONTAINER_DEPS` 追加；安装失败 `return 30`。
5. **探容器工具**：`patch nm objdump cmake cc` 缺任一 `return 30`。
6. **解包**：`tar -xzf <archive> --strip-components=1 -C <src>`，失败 `return 40`。
7. **确认原始树未打补丁**：`imageio/pngdec.c` 不含 `ReadPNGFast`、
   `src/dsp/lossless_enc_neon.c` 不含 `VectorMismatch_NEON`、
   `src/dsp/alpha_processing_neon.c` 不含 `PackRGB_NEON`、
   `src/dsp/lossless_common.h` 不含 `VP8LColorRunLength`；命中任一说明解包目录不是
   纯净 1.2.1，`return 40`。
8. **在私有副本上打补丁**（只改本次 run 的解包目录，容器内执行）：

   ```bash
   docker exec --workdir <src> <container> bash -c \
       "sed 's/\r$//' <case>/patches/libwebp-1.2.1-aarch64-lossless.patch | patch -p1 --forward --fuzz=0"
   ```

   失败 `return 40`；随后用 bash globstar 扫 `**/*.rej`、`**/*.orig`，有残留
   `return 40`（容器内没有 findutils，扫法用 bash 而非 `find`）。
9. **校验补丁内容**：11 个标记必须出现——`ReadPNGFast`、`PNGRowToARGB`、
   `PNGUnfilterRows`、`PackRGB_NEON`、`HasAlpha8b_NEON`、`VP8LColorRunLength`、
   `VectorMismatch_NEON`、`PredictorSub11_NEON`、`CopyAndSubtractGreen`、
   `FillPaletteRun`、`defined(__aarch64__)`；缺任一 `return 40`。
10. **编译与安装**：CMake 参数与 `scripts/builders/base.sh` **逐字相同**
    （`-O3 -DNDEBUG -ffp-contract=off`、`BUILD_SHARED_LIBS=ON`、
    `WEBP_ENABLE_SIMD=ON`、`WEBP_USE_THREAD=ON`，只构建 `cwebp`/`dwebp`），不做
    `-mcpu`/LTO/PGO 之类额外调优；`cmake --build`、`cmake --install` 失败
    `return 40`。
11. **载荷与版本**：安装目录里的 `cwebp`/`dwebp` 必须可执行且 `-version` 报
    `1.2.1`，否则 `return 30`。
12. **生效检查**（见「生效检查」一节），任一不满足 `return 40`。
13. **写变体标记**：安装目录写 `.libwebp-variant`，内容 `aarch64-patched`，写完
    回读比对；失败 `return 40`。base 不写标记，harness 仍按 `unpatched` 记录。
14. **probe 编码**：用安装好的 `cwebp` 对 `dashboard.png` 做一次
    `-lossless -z 0 -exact -mt`，记录输入/输出 sha256 与输出字节数；失败 `return 40`。
15. **收尾**：写 `actual-version.txt` 与 `build_variant.json`
    （除基础字段外还记 `source_mode`、`optimization.{kind,patch,patch_sha256,
    patch_bytes,provenance,configure}`、`parameters.{variant,patched,source_mode,
    patch,patch_sha256,warmups,samples,statistic,scenarios,encoder_options}`、
    `probe.{input_sha256,output_sha256,output_bytes}`）。

返回码与失败语义（aarch64 调优路径）：依赖安装失败、补丁校验失败都是 `30`；解包、
打补丁、源码标记、编译、符号/反汇编检查失败都是 `40`；`dispatch.sh` 收到未知变体
`return 10`。该路径失败时**不会**写出 `build_variant.json`（它是最后一步），也
**不会**把失败改记成基础版结果。非 aarch64 的失败语义见下一节。

## x86_64（及其他非 aarch64）上的行为

调优输入本身是 aarch64-only：补丁的每一处改动都在
`#if defined(__AARCH64EL__) && defined(__ARM_NEON)` 守卫内，x86_64 上打不打补丁
产物都等价于上游原版。因此 optimized 变体在非 aarch64 上不再 `return 30`，而是：

1. **判定**：`libwebp_optimized_is_aarch64` 要求 `EXPECTED_ARCH` 与宿主
   `uname -m` **都**是 aarch64；否则进入回退。
2. **NOTICE**：日志明确写出“NEON 无损补丁是 aarch64-only，本次为非 aarch64 构建
   上游原版”。
3. **构建**：调用基础版的 `build_libwebp_base`。本用例的 `dispatch.sh` 同时
   source `base.sh` 与 `optimized.sh`，所以回退里不再重复 source；源码包、CMake
   参数、依赖集合与安装目录都与 `base` 变体逐字相同。**不**校验补丁、**不**打
   补丁、**不**做 NEON 符号与 `objdump` 检查、**不**写 `.libwebp-variant` 标记、
   **不**做 probe 编码。
4. **provenance**：基础版收尾会先写一份基础字段的 `build_variant.json`（`variant`
   仍是 `optimized`），回退在其后**原子重写**该文件，把“调优未生效”固化下来：

   ```json
   {
     "variant": "optimized", "software": "libwebp", "version": "1.2.1",
     "architecture": "x86_64", "run_id": "<run>",
     "source": {"mode": "upstream-stock"},
     "optimization": {
       "kind": "none-on-this-architecture",
       "tuned_paths_effective": false,
       "reason": "the libwebp lossless NEON patch is guarded by __AARCH64EL__/__ARM_NEON; x86_64 builds the upstream stock source"
     },
     "parameters": {"variant": "optimized", "patched": false}
   }
   ```

   `parameters.variant=optimized` 让结果历史阶段的变体校验照常通过；
   `optimization.tuned_paths_effective=false` / `parameters.patched=false` 是
   “这条结果不是调优产物”的机器可读声明。`source.mode=upstream-stock` 表示源码是
   未打补丁的上游原版。

安装目录没有 `.libwebp-variant` 标记，所以 `evidence.json` 的 `source_mode` 为
`unpatched`（与 base 变体一致），不会与 aarch64 侧的 `aarch64-patched` 混淆。

失败语义：回退把 `build_libwebp_base` 的返回码原样透出（依赖安装失败 `30`、
解包/编译失败 `40`、缺主机工具 `30` 等），不会改写成别的变体。跨架构请求
（例如 `EXPECTED_ARCH=aarch64` 但宿主是 x86_64）不会进调优路径，会先在 base 的
`check_architecture` 处以 `20` 失败。

> **不要把 x86_64 的 optimized 数值当作调优收益**：那是一条原版构建结果，只是
> 沿用了 `optimized` 变体名与结果目录，provenance 如实标注了这一点。

## 生效检查

编译成功不算生效：补丁可能没打上、符号可能只存在于冷分支、NEON 路径可能退化成标量。
构建阶段用下面 7 项硬检查判定，任一不满足即 `return 40`：

1. 补丁文件大小与 sha256 与 `scripts/common.sh` 的钉死值一致，且不含 CR；
2. 解包后的源码树是**未打补丁**的原始 1.2.1（4 个标记符号均不存在）；
3. `patch -p1 --forward --fuzz=0` 干净应用，无 `*.rej` / `*.orig` 残留；
4. 打补丁后的源码包含 11 个预期标记（见「构建（容器内实际命令）」第 9 步）——
   证明 hunk 内容真的落进去了，而不只是 `patch` 退出码为 0；
5. 产物符号：`libwebp.so` 必须能列出 `PackRGB_NEON`、`HasAlpha8b_NEON`、
   `VectorMismatch_NEON`、`PredictorSub{0,1,2,11}_NEON`（gcc 在 `-O3` 下生成的
   `.constprop.N`/`.isra.N`/`.part.N` 克隆后缀都算命中）；`cwebp` 必须带
   `PNGRowToARGB`——PNG 快速解码的静态辅助函数会被内联进 `ReadPNG`，因此不要求它们
   留下独立符号；
6. 反汇编确认 NEON 真的编译进去了（避免"符号存在但走标量"的假优化）：对整二进制
   `objdump -d`，按符号标签切出函数体，按 AArch64 向量寄存器操作数
   （`v0.16b`/`q0`/`d0` 三种写法都算）计数，`PackRGB_NEON`、`VectorMismatch_NEON`、
   `PredictorSub11_NEON` 各需 ≥4 个，`cwebp` 的 `PNGRowToARGB` 需 ≥2 个
   （`vqtbl1q` 通道交换）；带克隆后缀的段逐个取最大值判定，冷包装函数不会掩盖
   向量路径；
7. probe 编码成功，输入/输出摘要写入 `build_variant.json`。

安装目录的 `.libwebp-variant` 标记（`aarch64-patched`）让 `bench_encode.py` 把
`evidence.json` 的 `source_mode` 标成 `aarch64-patched`；基础版没有该标记，仍为
`unpatched`。标记用 shell 重定向写入、写完立即回读——`docker exec` 默认不接 stdin，
用管道进 `tee` 会静默写出空文件。

## 运行

Framework（六阶段，`prepare` → `build` → `start` → `test` → `stop` → `finalize`）：
变体通过环境变量 `PERF_VARIANT=optimized` 传给 `dispatch.sh`（Blue 流水线里
`PERF_VARIANT: ${{ inputs.variant }}`），命令与基础版同构：

```bash
PERF_VARIANT=optimized python3 framework/run_case.py --case software/ArmNative/libwebp/case.yaml \
    --version 1.2.1 --architecture aarch64 --run-id "$PERF_RUN_ID"
```

结果落在 `.perf-output/Media/libwebp/1.2.1/aarch64/<run_id>/`。把 `--architecture`
换成 `x86_64` 走的就是上游原版回退：命令同上，`build_variant.json` 里
`optimization.tuned_paths_effective=false`，`evidence.json` 的 `source_mode` 为
`unpatched`。

工作站复现（独立入口）：

```bash
LIBWEBP_SAMPLES=5 ./libwebp_test.sh --variant optimized --keep-workdir
```

独立入口默认结果写在 `software/ArmNative/libwebp/results/1.2.1/optimized/<run_id>/`
（`scripts/common.sh` 对 `optimized` 变体加 `optimized/` 一级）。

结果历史侧：`variant=optimized` 时 `framework/prepare_result_history.py` 直接拒绝
`update_baseline=true`（报 `optimized results cannot update the base baseline.json`），
optimized 结果只落在版本目录下的 `optimized/`，与 base 结果分开放，不更新、不覆盖
base baseline。`optimized` 流水线只跑 optimized 变体，不跑 base。

## 结果与比较口径

- 允许且只允许 **x86_64 optimized 与 aarch64 optimized** 之间做架构对比：同一变体名、
  同一组指标、同一采样契约；比对工具（`prepare_existing_comparison.py --variant`）
  会拒绝变体不一致的结果对。注意 x86_64 侧现在是上游原版回退（调优未生效），该对比
  的差值同时包含架构差异与补丁影响，不能把差值整体归因于补丁。
- 指标定义、单位（ms/张）、方向（越小越好）、`statistic=mean` 与主 README 完全相同；
  指标名也与主 README 相同：`dashboard_lossless_z0`、`dashboard_720p_lossless_z0`。
- 本流水线不生成**同架构 base → optimized 的前后对照**（optimized 运行不测 base），
  所以不能拿 optimized 的数字去和同架构 base 的历史数据算"提升比例"。
- 唯一可离线做的字节级对照：build 阶段 probe 的 `probe.input_sha256` /
  `probe.output_sha256` 可与任一次 base 运行 `evidence.json` 的
  `dashboard_lossless_z0.output_sha256` 比较；补丁的位精确声明不由流水线自动断言。
- 记录（2026-12-01，run `46593283781`，aarch64 + optimized，1 次预热 + 20 次采样均值，
  无 CPU/内存绑核）：

  | 场景 | 均值 | 状态 |
  | --- | --- | --- |
  | `dashboard_lossless_z0`（1920x1080） | 19.218501 ms | `OK` |
  | `dashboard_720p_lossless_z0`（1280x720） | 10.257663 ms | `OK` |

  该次 `status.json` 为 `passed`/`passed`、`exit_code=0`，`evidence.json` 的
  `source_mode` 为 `aarch64-patched`，结果落在 `performance-results` 分支
  `Media/libwebp/1.2.1/optimized/2026-12-01-14-58-44_46593283781-1/`。此表只是当次
  记录，判定请以流水线产出的 CSV/报告为准。

## 与基础版的差异 / 不变项

差异（只有构建与激活相关这几项）：

- 源码：多一个补丁（8 个文件），其余源码与基础版相同；
- 容器依赖：多装 `patch`、`binutils`（打补丁与检查产物用）；
- 构建（仅 aarch64）：打补丁 + 「生效检查」一节的全部检查 + 写 `.libwebp-variant`
  标记 + probe 编码；
  CMake 参数与 `scripts/builders/base.sh` 逐字相同，
  `tests/test_container_lifecycle.py::test_optimized_build_reuses_the_base_configuration`
  会逐条比对两个 builder 的 `-D` 参数集合，任何偏差都判失败；
- aarch64 上 `build_variant.json` 多 `source_mode`、`optimization`、`parameters`、
  `probe` 字段（结果历史阶段按 `parameters.build_variant.variant` 判定变体）；非
  aarch64 上则记 `source.mode=upstream-stock`、
  `optimization.tuned_paths_effective=false`、`parameters.patched=false`，其余与
  基础版相同；
- `evidence.json` 的 `source_mode` 为 `aarch64-patched`（base 与非 aarch64 回退都是
  `unpatched`）。

不变项：2 个 dashboard 场景、素材生成方式、编码与解码校验命令、1 次预热 + 20 次
采样取均值、解析器与全部校验规则、指标名/单位/方向、无 CPU/NUMA 绑核、不启用 THP、
结果目录结构与 CSV 文件名（`result_bench-libwebp.csv`）。

## 已知限制

- **调优仅 aarch64**：非 aarch64 构建的是上游原版，`build_variant.json` 的
  `optimization.tuned_paths_effective=false` 如实标注；因此 x86_64 上虽然存在
  optimized 结果，但其中不含任何调优，不能用于估算补丁收益。
- **场景保持 2 项**：参考材料的调优版列了 6 个场景（视频首帧、overlay、gallery 图片），
  本用例不扩充，以保证 base/optimized 的场景集合、采样契约与解析规则完全一致。
- **与整机直跑不同**：全流程在私有容器内、不绑核、不开 THP，绝对值不能与参考材料
  任意机器或宿主机直跑的数字直接比较，只能做同架构同用例的比较。
- **不能当 baseline**：optimized 结果不能更新 base `baseline.json`，也不能与同架构
  base 结果直接算前后对照（同一流水线不测 base）。
- **位精确不自动验证**：只记录 probe 的输入/输出摘要，是否逐字节相同需要人工比对。
- **补丁固定不可热修**：用例目录以只读方式挂载，补丁一旦漂移（字节数或 sha256
  不符）构建直接失败，不会在运行时被替换或修复。

## 参考

- 基础版文档（主 README）：[README.md](README.md)
- 补丁副本：[patches/libwebp-1.2.1-aarch64-lossless.patch](patches/libwebp-1.2.1-aarch64-lossless.patch)
- 上游源码：libwebp 1.2.1 发布包
  <https://storage.googleapis.com/downloads.webmproject.org/releases/webp/libwebp-1.2.1.tar.gz>
- 补丁来源：boostkit 开箱测试材料 `Test/libwebp` @ `e2eed0e6`（2026-11-30）的
  `--arm-opt` 路径
- 测试方法来源：`Test/libwebp` @ `21154155`（2026-11-07）的 `bench.py` /
  `generate_inputs.py` / `build_install.sh`
