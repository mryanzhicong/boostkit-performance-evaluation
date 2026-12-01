# libwebp 1.2.1 无损编码性能用例（base 开箱 + aarch64 调优）

本用例在**私有 openEuler 24.03 LTS SP4 容器内原生运行**，测量 libwebp 1.2.1
的**无损编码（lossless encode）时延**，提供两个构建变体：

| 变体 | 源码 | 适用架构 | 用途 |
| --- | --- | --- | --- |
| `base` | 上游 1.2.1 原样 | 任意 | 开箱基线（open-box） |
| `optimized` | 上游 1.2.1 + `patches/libwebp-1.2.1-aarch64-lossless.patch` | **仅 aarch64** | 调优版，与 base 同名指标直接对比 |

两个变体的**测法完全相同**：同一份 `bench.py` 语义的计时器、同一组 2 个 dashboard
场景、同样的 1 次预热 + 20 次采样取均值、同样不绑核。差别只有源码补丁，因此
base/optimized 的差值就是补丁的净效果。

测试方法来自 boostkit 开箱测试材料 `Test/libwebp` @ `21154155`（2026-11-07，
"Restore near-parity WebP and x265 benchmark cases"）中的
`bench.py` / `generate_inputs.py` / `build_install.sh`；调优版来源同一仓库的
`--arm-opt` 路径（当前 HEAD `e2eed0e6`，2026-11-30）。移植时**只调整运行位置
（容器/路径）与流水线契约**，命令、输入生成、预热与计时方式逐项保持一致。

## 与参考材料的关系

| 项目 | 参考材料 `Test/libwebp` @ 21154155 | 本用例 |
| --- | --- | --- |
| 源码 | libwebp 1.2.1，sha256 `808b98d2…` | 相同，构建阶段强校验 |
| 编译 | CMake：`-O3 -DNDEBUG -ffp-contract=off`、`-DBUILD_SHARED_LIBS=ON`、SIMD/线程开启，仅构建 `cwebp`/`dwebp` | 相同（`scripts/builders/base.sh`、`scripts/builders/optimized.sh` 参数逐字一致） |
| 输入 | `generate_inputs.py` 确定性生成 RGBA dashboard PNG：1920x1080 `dashboard.png`，再最近邻下采样为 1280x720 `dashboard_720p.png`；不使用外部视频/图片 | 相同（`scripts/harness/generate_inputs.py`，生成字节逐字节一致） |
| 编码命令 | `cwebp -quiet -lossless -z 0 -exact -mt <png> -o <webp>` | 相同 |
| 解码校验 | 预热后 `dwebp <webp> -quiet -pam -o <pam>`，解出像素字节数必须等于 `width*height*4` | 相同（尺寸不符即失败） |
| 计时范围 | 单次计时包含进程启动、PNG 读取、无损压缩与 WebP 写文件；素材生成与解码校验不计时 | 相同 |
| 预热/迭代 | 1 次预热 + 20 次计时，取**均值**（`statistic=mean`） | 相同，默认值一致 |
| 摘要 | 记录每场景 `input_sha256` / `output_sha256`，不做相等断言 | 相同（只记录进 `evidence.json`） |
| CPU/内存 | 不绑核、不绑 NUMA（`cwebp -mt` 在 `-z 0` 下实际 1 线程，只记录不断言） | 相同，evidence 记录 `affinity=unbound`、`cpu_pinning=none`、`memory_pinning=none` |
| 运行位置 | 宿主机 `/home/test/Test`，root 直装依赖 | **差异**：私有 openEuler 24.03 LTS SP4 容器，路径由 CLI 传入 |
| 调优输入 | `libwebp-1.2.1-aarch64-lossless.patch`（`--arm-opt`） | **相同补丁**，vendored 到 `patches/` 并钉死 sha256（见下节） |
| 场景数 | 调优版参考材料列 6 个场景（含视频首帧、overlay、gallery 图片） | **保持本用例 base 契约的 2 个 dashboard 场景**，不扩充，避免 base/optimized 场景集合不一致 |
| THP | 参考脚本给 base 与 arm-opt 同时 `export GLIBC_TUNABLES=…glibc.malloc.hugetlb=1`，必要时临时改 `/sys/kernel/mm/transparent_hugepage/enabled` | **不使用**：它同时作用于两侧、属测量环境旋钮而非源码优化，且改 `/sys` 属系统级变更，见"与参考调优实现的差异" |
| 结果文件 | stock `result_bench-libwebp.csv`、arm-opt `result_bench-libwebp-arm-opt.csv` | 两个变体统一 `result_bench-libwebp.csv`，结果目录按 `<arch>/<run_id>` 与结果路径区分 |

因为不绑核，本用例的绝对值不能与参考材料任意机器上的数字直接对比；跨平台/跨版本
对比请看同架构下本用例自己的结果。

## 指标

共 2 项，均为无损编码时延（毫秒/张，越小越好，`statistic=mean`）。两个变体指标名
相同，便于 base/optimized 并列对比：

| 指标（场景名） | 分组 | 分辨率 | 说明 |
| --- | --- | --- | --- |
| `dashboard_lossless_z0` | `无损编码` / `dashboard` | 1920x1080 | 1920x1080 RGBA dashboard PNG 无损编码的单次进程耗时均值 |
| `dashboard_720p_lossless_z0` | `无损编码` / `dashboard` | 1280x720 | 1280x720（1080p 最近邻下采样）RGBA dashboard PNG 无损编码的单次进程耗时均值 |

## 优化版（`optimized`，aarch64）

### 调优输入与来源

- 补丁文件：`patches/libwebp-1.2.1-aarch64-lossless.patch`
- 来源：`Test/libwebp` @ `e2eed0e6`（2026-11-30），与参考材料 `--arm-opt` 使用的
  文件为同一份；仓库内副本**逐字节相同**
- 大小 `35202` 字节，sha256
  `5e785a0261b70336d0cda6f8c3215785efdc19b78eec6a201ee9bb98c60484b9`
- 打补丁方式与参考材料一致：`( cd <src> && sed 's/\r$//' <patch> | patch -p1 --forward --fuzz=0 )`，
  实测对 `libwebp-1.2.1.tar.gz`（sha256 `808b98d2…`）干净应用 8 个文件、无 `.rej`

补丁内容（按文件）：

| 文件 | 优化点 |
| --- | --- |
| `src/utils/bit_writer_utils.h` | aarch64 走 64 位 bit writer 累加器（与 x86_64 同一路径） |
| `src/dsp/lossless_enc_neon.c` | `VectorMismatch_NEON`、`PredictorSub{0,1,2,11}_NEON` 并挂到 `VP8LEncDspInitNEON` |
| `src/dsp/lossless_common.h` | `VP8LColorRunLength` 同色段快速计数 |
| `src/enc/backward_references_enc.c`、`src/utils/utils.c` | 用 `VP8LColorRunLength` 跳过同色像素 |
| `src/enc/vp8l_enc.c` | `CopyAndSubtractGreen`、`FillPaletteRun`、`StoreImageToBitMask` 合并写位 |
| `src/dsp/alpha_processing_neon.c` | `PackRGB_NEON`、`HasAlpha8b_NEON`、`HasAlpha32b_NEON` |
| `imageio/pngdec.c` | `ReadPNGFast` / `PNGUnfilterRows` / `PNGConvertRGB(A)` / `PNGRowToARGB`：PNG 快速解码 + NEON ARGB 转换 + chunk CRC |

参考材料声明补丁是**位精确**的：编码输出的 WebP 字节不变，收益只来自产生这些字节的代码。
本用例不自动做这项对比（`optimized` 流水线不跑 `base` 变体），但会把构建阶段的一次 probe
编码（`dashboard.png`，`cwebp -lossless -z 0 -exact -mt`）的 `probe.input_sha256` /
`probe.output_sha256` 记进 `build_variant.json`，随时可以拿来和任一次 `base` 运行的
`evidence.json`（`dashboard_lossless_z0.output_sha256`）或本地 stock 构建的输出比对。

### 流水线实测（2026-12-01，run 46593283781，aarch64 + optimized）

| 场景 | 均值 | 状态 |
| --- | --- | --- |
| `dashboard_lossless_z0`（1920x1080） | 19.218501 ms | `OK` |
| `dashboard_720p_lossless_z0`（1280x720） | 10.257663 ms | `OK` |

两行均为 1 次预热 + 20 次采样的均值、无 CPU/内存绑核；`status.json` 为
`passed`/`passed`、`exit_code=0`，`evidence.json` 的 `source_mode` 为
`aarch64-patched`，永久结果落在 `performance-results` 分支的
`Media/libwebp/1.2.1/optimized/2026-12-01-14-58-44_46593283781-1/`。此表只是本次记录，
判定请以流水线产出的 CSV/报告为准。

### 编译参数

与 `base` **完全相同**（`-O3 -DNDEBUG -ffp-contract=off`、`BUILD_SHARED_LIBS=ON`、
`WEBP_ENABLE_SIMD=ON`、`WEBP_USE_THREAD=ON`、只构建 `cwebp`/`dwebp`），不做
`-mcpu`/LTO/PGO 之类额外调优，保证差值来自补丁本身；`tests/` 中的契约测试会逐条
比对两个 builder 的 `-D` 参数集合，任何偏差都会被判失败。

### 生效验证（构建阶段硬性检查，任一不满足即非零退出）

1. 补丁文件大小与 sha256 与 `scripts/common.sh` 里的钉死值一致，且不含 CR；
2. 解包后的源码树是**未打补丁**的原始 1.2.1（4 个标记符号均不存在）；
3. `patch --forward --fuzz=0` 干净应用，无 `*.rej` 残留；
4. 打补丁后的源码包含 11 个预期标记（`ReadPNGFast`、`PNGRowToARGB`、`PNGUnfilterRows`、
   `PackRGB_NEON`、`HasAlpha8b_NEON`、`VP8LColorRunLength`、`VectorMismatch_NEON`、
   `PredictorSub11_NEON`、`CopyAndSubtractGreen`、`FillPaletteRun`、`defined(__aarch64__)`）；
5. 产物符号：`libwebp.so` 必须导出 `PackRGB_NEON`、`HasAlpha8b_NEON`、
   `VectorMismatch_NEON`、`PredictorSub{0,1,2,11}_NEON`（gcc 克隆后缀
   `.constprop.N`/`.isra.N` 视为命中）；`cwebp` 必须带 `PNGRowToARGB`——PNG 快速解码的
   静态辅助函数在 `-O3` 下会被内联进 `ReadPNG`，因此不要求它们留下独立符号；
6. 反汇编确认 NEON 真的编译进去了（避免"符号存在但走标量"的假优化）：整二进制
   `objdump -d` 按符号标签切出函数体，按 AArch64 向量寄存器操作数（`v0.16b`/`q0`/`d0` 三种写法都算）计数，
   `PackRGB_NEON`、`VectorMismatch_NEON`、`PredictorSub11_NEON` 各需 ≥4 个，`cwebp` 的
   `PNGRowToARGB` 需 ≥2 个（`vqtbl1q` 通道交换）；gcc 的克隆段（`.constprop.N`、
   `.part.N`）逐个取最大值判定；
7. probe 编码成功并记录输入/输出摘要（见上）。

同时在安装目录写标记 `.libwebp-variant`（内容 `aarch64-patched`），`bench_encode.py`
据此把 `evidence.json` 的 `source_mode` 标成 `aarch64-patched`；base 不写标记，仍为
`unpatched`。

### 与参考调优实现的差异

- **不启用 THP**：参考脚本用 `GLIBC_TUNABLES=glibc.malloc.hugetlb=1`（必要时改
  `/sys/kernel/mm/transparent_hugepage/enabled`）。它对 base 与 arm-opt 同时生效，
  属于测量环境旋钮而非源码优化；本用例 base 历史数据没有 THP，只给 optimized 开会让
  对比失真，而且改 `/sys` 是宿主/系统级变更，本用例不做；
- **x86_64 上显式失败**：参考材料的 `--arm-opt` 在 x86_64 只打 warning 就退回 stock；
  这里 `optimized` 仅支持 aarch64，其它架构直接 `return 30`，避免把基线数据挂到
  "优化版"名下；
- **场景保持 2 项**：参考材料调优版列了 6 个场景（视频首帧、overlay、gallery），本用例
  保持 base 契约的 2 个 dashboard 场景，保证 base/optimized 场景集合、采样契约、
  解析规则完全一致；
- **结果文件命名统一**为 `result_bench-libwebp.csv`（参考 arm-opt 用 `-arm-opt` 后缀），
  用结果目录与 `--variant` 区分。

## 目录结构

```
libwebp_test.sh                    独立运行入口（四个阶段一次跑完）
case.yaml                          Framework 用例描述（阶段、超时、产物、指标）
fixtures/media.json                场景清单（名称/分组/分辨率/编码参数；无外部素材、无固定摘要）
patches/libwebp-1.2.1-aarch64-lossless.patch  aarch64 无损优化补丁（仅 optimized，钉死 sha256）
scripts/common.sh                  公共配置 + 生成式容器运行时块
scripts/builders/{dispatch,base,optimized}.sh   构建阶段（base 原样、optimized 打补丁）
scripts/stages/{start,test,stop}.sh             运行/测试/清理阶段
scripts/harness/generate_inputs.py 确定性生成 dashboard PNG（容器内执行）
scripts/harness/bench_encode.py    无损编码计时器（容器内执行）
scripts/results/parse_benchmark.py 严格结果校验与 benchmark_libwebp.json 生成
tests/test_container_lifecycle.py  离线契约测试（无 Docker、无素材也能跑）
```

`dispatch.sh` 是唯一入口，按 `PERF_VARIANT` 分派到 `build_libwebp_base` /
`build_libwebp_optimized`，不为某个变体另建阶段或工作流。

## 依赖

容器内依赖（构建阶段由 dnf 自动安装）：

```
gcc gcc-c++ make cmake tar curl python3 libpng-devel libjpeg-turbo-devel zlib-devel
```

`cwebp` 读 PNG 需要 `libpng-devel`/`zlib-devel`（`libjpeg-turbo-devel` 与参考材料
依赖清单保持一致）。x86_64 额外安装 `nasm`。`optimized` 变体额外安装 `patch` 与
`binutils`（`patch` 用于打补丁，`nm`/`objdump` 用于生效验证）。宿主机只需 Docker、
curl、tar、sha256sum。

## 运行方式

只跑调优版（aarch64 runner，`optimized` 变体）：

```bash
python3 framework/run_case.py --case software/Media/libwebp/case.yaml --version 1.2.1 \
    --architecture aarch64 --variant optimized --run-id "$PERF_RUN_ID"
```

CI（Framework 六阶段，`prepare` → `build` → `start` → `test` → `stop` → `finalize`）：
`optimized` 变体的 Blue 流水线按上面这组参数调用，无需为调优版单独建流水线或临时触发器。
需要基线时用同一入口加 `--variant base`（可选，不参与调优流水线）。

工作站复现（独立入口，默认结果写在 `results/1.2.1/optimized/<run_id>/`）：

```bash
LIBWEBP_SAMPLES=5 ./libwebp_test.sh --variant optimized --keep-workdir
```

## 产物

结果目录位于 `.perf-output/Media/libwebp/1.2.1/<arch>/<run_id>/`：

| 文件 | 说明 |
| --- | --- |
| `build_variant.json` | 构建变体、源码包摘要、容器镜像；`optimized` 额外记录 `source_mode`、`optimization.{kind,patch,patch_sha256,patch_bytes,provenance}`、`parameters.{variant,patched,source_mode,warmups,samples,statistic,scenarios,encoder_options}`（框架结果历史阶段按 `parameters.build_variant.variant` 判定变体，缺失即拒绝写入 optimized 目录）与 `probe.{input_sha256,output_sha256,output_bytes}` |
| `benchmark_encode.txt` | 容器内完整原始输出（含 `LIBWEBP_BENCH_COMPLETE` 完成标记） |
| `result_bench-libwebp.csv` | 参考格式 CSV（`scenario,iterations,ms_per_image,status`，每场景一行） |
| `evidence.json` | 每场景全部样本、均值、输入/输出 sha256、命令、`cpus_allowed`、无绑核声明（`statistic=mean`）、`source_mode`（`unpatched` / `aarch64-patched`） |
| `benchmark_libwebp.json` | Framework 归一化结果（`results` 对象，指标名 = 场景名，2 个指标） |
| `runs/<scenario>/rep<i>.json` | 每次采样一条记录（不覆盖、不丢弃） |

## 采样契约

- 至少 1 次预热、至少 5 次有效采样（默认 1 + 20，与参考材料一致）；
- 上报统计量为**均值**（`mean`），原始样本全部写入 `runs/` 与 `evidence.json`；
- 采样值必须有限且为正，解析器不接受补零、缺样本、CSV 与样本均值不一致
  （容差 `1e-6`）或与 manifest 场景顺序不一致的结果；
- 解析器同时校验：CSV 恰好两行且 `status=OK`、`iterations` 与请求样本数一致、
  evidence 声明 `statistic=mean`、`cpu_pinning=none`、`memory_pinning=none` 且记录
  `cpus_allowed`、每场景 `input_sha256`/`output_sha256` 格式合法；
- 不对 PNG/WebP/PAM 摘要、实际线程数做相等断言。

## 约束

- 全流程禁止任何 CPU 绑定 / NUMA 内存绑定手段（CPU affinity、NUMA memory binding），
  evidence 中如实记录 `affinity=unbound`、`cpu_pinning=none`、`memory_pinning=none`；
- 不启用 THP / 不改 `/sys`，不引入参考材料以外的测量环境旋钮；
- `optimized` 只接受 aarch64，其它架构显式失败（`return 30`），不回退 base；
- 只用开源版源码；`optimized` 的全部改动收敛在 `patches/` 内的单一补丁 + 钉死的
  sha256 校验，不额外改编译参数；
- 单分支单提交，PR 不合并，不更新 baseline。
