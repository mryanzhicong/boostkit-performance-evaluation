# libavif 0.9.3 性能用例（open-box / aarch64 调优）

本用例在**私有 openEuler 24.03 LTS SP4 容器内原生运行**，用开源版 libavif 0.9.3
（编码器 AOM 3.2.0）的 AV1 编码时延作为性能指标。测试素材与场景来自 boostkit 开箱测试材料
`Test/libavif`（`bench.py` / `build_install.sh` / `run_bench.sh`），对齐上游
`6c69c13d`（"Simplify benchmark deployment and runtime checks"）的最新口径：
**不绑核、不绑 NUMA、1 次预热 + N 次计时后上报均值**，预热摘要仅记录不逐轮比对，
也不观测/断言编码线程数。

两个构建变体共用同一套素材、编码参数与统计口径，只有源码是否带 aarch64 调优补丁不同：

| 变体 | 源码 | 适用架构 | 结果目录 |
| --- | --- | --- | --- |
| `base`（默认） | 原始 0.9.3 + AOM 3.2.0，构建阶段断言未打补丁 | `x86_64` 与 `aarch64` | `results/0.9.3/<run-id>` |
| `optimized` | 同上源码 + 两份 aarch64-only 补丁（见下文「调优版」） | 仅 `aarch64`，其他架构显式失败 | `results/0.9.3/optimized/<run-id>` |

两种变体的结果**只与同变体比较**（optimized 不与 base 的历史值混算）。

## 与参考材料的关系

| 项目 | 参考材料（上游当前版本） | 本用例 |
| --- | --- | --- |
| 源码 | libavif 0.9.3（sha256 `bcd9a1f5…`）+ AOM 3.2.0（sha256 `34132ae8…`），禁止打补丁 | 相同；`base` 构建阶段断言补丁标记不存在，`optimized` 额外应用两份 aarch64 补丁（见「调优版」） |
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

`optimized` 变体另外与参考材料的 `run_bench.sh --arm-opt` 有两处有意差异：
x86_64 上参考材料只告警并回退到 stock，本用例返回非零；结果文件名不采用
`result_bench-libavif-arm-opt.csv`（结果目录已按变体分流，文件名保持 `case.yaml` 契约）。
两者都在「调优版」一节逐条说明。

## 指标

6 个场景，单位 ms，方向 lower_is_better，`value` 为 20 次计时的均值：

| 场景 | 分组 | 说明 |
| --- | --- | --- |
| `BQTerrace_qp20_c8` / `BQTerrace_qp32_c8` | AV1编码 / BQTerrace | QP20 / QP32 |
| `Film2012_qp20_c8` / `Film2012_qp32_c8` | AV1编码 / Film2012 | QP20 / QP32 |
| `messi_qp20_c8` / `messi_qp32_c8` | AV1编码 / messi | QP20 / QP32 |

每个场景 1 次预热 + 20 次采样（`LIBAVIF_SAMPLES` 可覆盖，最少 5），上报均值，
全部原始样本落盘 `runs/<scenario>/rep<i>.json`；`mean_ms` 与 `value` 一致。

## 调优版（aarch64 / `arm-opt`）

`--variant optimized` 构建参考材料 `run_bench.sh --arm-opt` 对应的 aarch64 调优版本：
与 `base` 完全相同的一份 0.9.3 / AOM 3.2.0 源码，只额外应用下面两份 aarch64-only 补丁，
cmake 参数与 `base` **逐字相同**（AOM `-Ofast -ffp-contract=off -fPIC`，
libavif `-O3 -ffp-contract=off`），因此两个变体的差异只有补丁本身。

| 补丁 | 作用 | 字节 | sha256 |
| --- | --- | --- | --- |
| `patches/libavif-0.9.3-aarch64-rgb8-yuv420-png-fast-read.patch` | `avifPNGRead()` 对 8bit RGB PNG + BT.601 / YUV420 直读三通道（不填 alpha）；`src/reformat.c` 新增 NEON `avifRGB8ToYUV420NEON`，按 16 像素宽度替换标量 RGB→YUV420 循环 | 10736 | `9a5faa30e7a6cdd9ae150fd9f62b4fc455ce5ac8b262968f1a0eebf9fb135fee` |
| `patches/aom-3.2.0-aarch64-lifecycle-deblock.patch` | RTCD 为 8 个 `lpf_*_dual` 启用 NEON 实现（消除 deblock 标量回退）；新增 `aom_memalign_zeroed`（aarch64 走 `calloc` 惰性零页）与 `mi_buffers_fresh` 标记，省掉重复 `memset` | 12129 | `364f27aacbbddb8031bbe424834fa433d26d8d3694be0db24ee7bbf71abb4536` |

构建阶段先按**字节数 + sha256** 校验两份补丁，再按 AOM → libavif 顺序应用
（`sed 's/\r$//' | patch -p1 --forward --fuzz=0`，拒绝任何 `.rej`），随后做四层证明，
任一层失败即整体失败并返回非零，**不回退 base**：

1. **源码标记**：`avifRGB8ToYUV420NEON`、`firstScalarRow`、`useRGB`、
   `DEFINE_LPF_HORIZONTAL_DUAL` / `DEFINE_LPF_VERTICAL_DUAL`（补丁以宏展开生成 8 个 dual
   内核，源码里没有展开后的名字）、`sse2 neon`、`aom_memalign_zeroed`、`mi_buffers_fresh`；
2. **生成物**：`aom_dsp_rtcd.h` 中 8 个 `aom_lpf_{horizontal,vertical}_{4,6,8,14}_dual_neon` 全部生成；
   `libaom.a` 中能 `nm` 到 NEON dual 循环滤波与 `aom_memalign_zeroed` 符号；
3. **目标文件**：`reformat.c.o` 反汇编含 NEON `ld3`（标量 RGB→YUV 路径不会产生）；
4. **运行期探针**：用 `avifenc` 同参数编码同一张 1920×1080 RGB PNG 两次，两次摘要相同，
   且 `avifdec` 能解出非空 Y4M。

「编码输出与 base 逐字节一致」这条性质**不在构建期自证**：补丁的 NEON 条件同时接受
RGB 与 RGBA，单次构建内构造不出标量对照。evidence 为每个场景记录 `encoded_sha256` 与
`decoded_yuv_sha256`，流水线跑完后与**同架构 base 结果**按场景比对即可确认。

两个变体的 aarch64 运行已按此方式核对过：6 个场景的 `encoded_sha256` 与
`decoded_yuv_sha256` 与 base **逐场景全等**，即补丁只改变耗时、不改变码流。

与参考材料 `--arm-opt` 的有意差异：

- 参考材料在 x86_64 上只打印告警并**回退到 stock**；本用例返回 `rc=30` 并提示改用
  `--variant base`，避免把未打补丁的构建挂到 optimized 名下；
- 参考材料写 `result_bench-libavif-arm-opt.csv`；本用例结果目录已按变体分流，文件名仍为
  契约固定的 `result_bench-libavif.csv`；
- 工作目录同样分流（`libavif-0.9.3-arm-opt`、`aom-3.2.0-arm-opt`，install 在其中
  `avif_install`），同一台机器可以并存两套构建，四个阶段自动解析到同一套产物。

触发方式（`optimized` 仅 aarch64 有效）：

```bash
# aarch64 + docker 环境，四个阶段一次跑完；程序入口拒绝在其它架构上建 optimized
cd software/Media/libavif
bash libavif_test.sh --variant optimized
```

`framework` 侧变体只通过 `PERF_VARIANT` 环境变量透传（`framework/run_case.py` 没有
`--variant` 参数，工作流在 env 里设置它）。

Blue 工作流（`.github/workflows/performance-test-blue.yml`）：`software=libavif`、
`version=0.9.3`、`architecture=aarch64`、`variant=optimized`、`update_baseline=false`。

## 目录结构

```
libavif_test.sh                    独立运行入口（四个阶段一次跑完）
case.yaml                          Framework 用例描述（阶段、超时、产物、指标）
fixtures/media.json                测试素材与 6 个场景清单（文件名/别名/字节数/编码参数）
scripts/common.sh                  公共配置 + 生成式容器运行时块
scripts/builders/{dispatch,base,optimized}.sh   构建阶段（base = open-box，optimized = aarch64 调优）
patches/*.patch                    两份 aarch64 调优补丁（optimized 变体内置，按字节 + sha256 校验）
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

调优版（仅 `aarch64`，变体经 `PERF_VARIANT` 传给各阶段脚本）：

```bash
PERF_VARIANT=optimized python3 framework/run_case.py --case software/Media/libavif/case.yaml \
    --version 0.9.3 --architecture aarch64 --run-id "$PERF_RUN_ID"
```

工作站复现：

```bash
LIBAVIF_SAMPLES=5 ./libavif_test.sh --keep-workdir
LIBAVIF_SAMPLES=5 ./libavif_test.sh --variant optimized --keep-workdir   # 仅 aarch64
```

## 素材

镜像里不含测试素材。运行机需在下列任一位置提供三段 YUV：

| 文件（主名） | 可接受别名 | 字节 |
| --- | --- | --- |
| `BQTerrace_1920x1080_60-dianbo.yuv` | `BQTerrace_1920x1080_60.yuv` | 1,866,240,000 |
| `Film2012_1920x1080_25_8bit_8Mbps.yuv` | — | 4,665,600,000 |
| `messi_1920x1080_25_1000.yuv` | — | 3,110,400,000 |

查找顺序：`LIBAVIF_MEDIA_DIR` > `/home/runner/software/media/video` > `/home/test/Test/video`。
harness 按 `filename` → `alternate_filenames` 顺序解析，全部缺失时报错并列出所有候选文件名。
素材在测试阶段只读挂载进容器 `/media-input`，仓库里只提交 `fixtures/media.json` 中的清单
（文件名、别名、字节数、帧数），**不再提交或校验摘要**。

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
| `build_variant.json` | `base`：构建变体、两个源码包摘要、容器镜像；`optimized` 额外记录补丁 provenance（文件名/sha256/字节/适用源码）、四层验证结果与 `probe_encoded_sha256`，以及编译器版本与安装后的实际版本 |
| `benchmark_encode.txt` | 容器内完整原始输出（含 `LIBAVIF_BENCH_COMPLETE` 完成标记） |
| `result_bench-libavif.csv` | 参考格式 CSV（6 行，`scenario,iterations,ms_per_image,status`，值为均值） |
| `evidence.json` | `cpus_allowed`（可用 CPU 数）、`cpu_pinning="none"`、`memory_pinning="none"`、`affinity="unbound"`、声明的 `native_threads`、`warmups`、`samples`、`statistic="mean"`、`source_mode`（`base` 为 `unpatched`，`optimized` 为 `aarch64-patched`）；每个场景的 `group/subgroup/qp`、`samples_ms`、`mean_ms`、预热 `encoded_sha256` / `decoded_yuv_sha256` |
| `benchmark_libavif.json` | Framework 归一化结果（6 个指标，`value` 为均值） |
| `runs/<scenario>/rep<i>.json` | 每次采样一条记录（不覆盖、不丢弃） |

## 约束

- 单分支单提交，PR 不合并；
- 全流程禁止 `taskset`、`numactl`、`sched_setaffinity`、`membind` 等绑核绑内存手段；
- `base` 变体只用开源版源码与默认构建参数，构建阶段断言未打补丁；
- `optimized` 变体只允许内置的两份 aarch64 补丁（逐字节校验），且只在 `aarch64` 上构建；
  其他架构显式失败，绝不把未打补丁的构建标成 optimized。
