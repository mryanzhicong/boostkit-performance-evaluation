# hnswlib 0.8.0 调优版（optimized，aarch64 NEON 距离内核）

本文件只描述 `optimized` 变体：在 `aarch64` 上，于基础版同一份 hnswlib 0.8.0 与同一份 `sra_test` 上应用仓库内 NEON 补丁；非 aarch64 架构的回退行为见「x86_64（及其他非 aarch64）上的行为」。基础版（`base`）的容器、构建、数据与指标见主 [README.md](README.md)，两个变体共用同一套测试命令、数据、场景、预热/采样与解析器，aarch64 上的差异只在构建。

调优版本仍测 hnswlib `0.8.0`：从官方仓库克隆**与基础版相同的 `v0.8.0` tag**，在本次任务的私有源码副本上应用仓库内补丁 `patches/hnswlib-0.8.0-neon.patch`（SHA-256 `c72bab4a001db8793b07bd8df9b1190b20480c26002eb29bceb05a2203fefb92`），再用同一份固定提交的 `sra_test` 构建同一个 `hnswlib_test`。

## 为什么需要这个补丁

上游 hnswlib 0.8.0 的距离内核只有 x86 SIMD 实现（`hnswlib/space_l2.h`、`hnswlib/space_ip.h` 里只有 `USE_SSE` / `USE_AVX` / `USE_AVX512` 分支）。aarch64 上这些宏都不会定义，`L2Space` 与 `InnerProductSpace` 双双退化为标量 `L2Sqr` / `InnerProduct` 循环，整个建索引与检索过程没有向量化。

补丁为两个头文件增加 NEON 实现，接口契约与 SSE 版完全一致：

- `L2SqrSIMD16ExtNEON`、`L2SqrSIMD4ExtNEON` 及两个 residuals 包装
- `InnerProductSIMD16ExtNEON`、`InnerProductSIMD4ExtNEON`、对应的 distance 包装及 residuals 包装
- 仅在 `USE_NEON` 且 `__aarch64__` 时于 `L2Space` / `InnerProductSpace` 构造函数中选择；未定义 `USE_NEON` 时行为与上游标量路径一致

补丁只改距离内核，不改 HNSW 参数（`M`、`ef_construction`、`k`、线程数仍来自 `sra_test/configs/hnswlib/*.config`），指标仍是 Recall 与墙钟 QPS。

## 构建与生效检查

构建命令与基础版相同，唯一差别是写入 `build/config_hnswlib.sh` 的两项：

```bash
export HNSWLIB_INC=<本次任务>/hnswlib-source/hnswlib   # 已打补丁的私有树
export EXTRA_DEFINES="-DUSE_NEON"
make hnswlib_test
```

`EXTRA_DEFINES` 是 `sra_test/scripts/build.sh` 唯一暴露的编译宏入口（编译选项写死在脚本里：`-std=c++17 -fPIC -Ofast -fopenmp`，aarch64 追加 `-march=armv8.2-a+dotprod+fp16fml`）。构建阶段必须通过以下检查，否则返回非零、不写 `build_variant.json`：

1. 补丁文件 SHA-256 等于上面记录的值；
2. `git apply --check` 通过，应用后 `git apply --check --reverse` 通过，两个头文件都含 NEON 符号；
3. 编译日志里出现 `-DUSE_NEON`；
4. 功能探针（用同一组头文件与宏单独编译并运行）输出
   `dim=128 l2=neon16 ip=neon16`、`dim=100 l2=neon4 ip=neon4` 等，证明 16 宽 / 4 宽内核确实被选中；
5. `objdump -d hnswlib_test` 中 NEON `fmla` 指令计数大于 0。

探针结果、补丁 SHA-256、hnswlib tag 与 commit、`sra_test` 提交一并写入 `build_variant.json`。

## x86_64（及其他非 aarch64）上的行为

触发条件：构建机（`EXPECTED_ARCH`）不是 `aarch64`。此时上面的 NEON 调优输入整体不可用——补丁内容全部包在 `#if defined(USE_NEON) && (defined(__aarch64__) || defined(__ARM_NEON))` 里，`-DUSE_NEON` 在 x86 上也编不过——因此 `build_hnswlib_optimized` 不再以状态 30 失败，而是转入 **上游原版回退**：

- 打印一条 `NOTICE`，说明 NEON 距离内核是 aarch64 专属，本次为非 aarch64 构建上游原版；
- 不应用 `patches/hnswlib-0.8.0-neon.patch`，也不带 `-DUSE_NEON`，直接调用基础版构建函数 `build_hnswlib_base`（同一 `v0.8.0` tag、同一固定提交的 `sra_test`，`EXTRA_DEFINES=""`），产物是**未修改的上游 hnswlib**；
- 成功后自行写 `build_variant.json`，明确标记调优未生效：

```json
{
  "variant": "optimized",
  "software": "hnswlib",
  "version": "0.8.0",
  "architecture": "x86_64",
  "run_id": "<本次 run id>",
  "source": {
    "mode": "upstream-stock",
    "repository": "https://github.com/nmslib/hnswlib.git",
    "tag": "v0.8.0",
    "patch_applied": false
  },
  "optimization": {
    "kind": "none-on-this-architecture",
    "tuned_paths_effective": false,
    "reason": "the hnswlib NEON kernel patch is aarch64-only; x86_64 builds the upstream stock source"
  },
  "parameters": { "variant": "optimized" }
}
```

`dispatch.sh` 只在 `build_variant.json` 缺失时才写 `{"variant": ...,"parameters":{"variant": ...}}` 的 identity stub，本文件已由回退路径写出，不会被覆盖。

**读数据前必须注意：** x86_64 侧标为 `optimized` 的结果只是上游原版 hnswlib 的测量值，不代表任何调优收益；把 x86 的 `optimized` 数据与 aarch64 的 `optimized` 数据放在一起做跨架构对比，不能解读为调优效果。跨架构比较只能当作原版 hnswlib 在不同硬件上的基线。

## 运行

```bash
bash software/SearchRec/hnswlib/hnswlib_test.sh --version 0.8.0 --variant optimized \
  --results-dir /home/runner/hnswlib-results-optimized
```

流水线选择 `variant=optimized`，结果落在版本目录下的 `optimized/`，只与同样标为 `optimized` 的结果配对，不更新基础版 baseline。

## 与指导的差异

官方文档站点（`www.hikunpeng.com/document/detail/zh/boostsra/krecall/hnswlib/README.md`）在本机被 WAF 拦截，正文无法取回。因此本用例的调优不是对文档原文的复刻，而是针对文档要解决的同一问题（aarch64 无 SIMD 内核）实现的等价补丁，补丁随仓库提供、可复核、带校验值。若后续拿到官方补丁，只需替换 `patches/` 下的补丁文件并更新 SHA-256 常量，构建与测试契约不变。

## 已知限制

- 调优只在 `aarch64` 上生效；其他架构（如 `x86_64`）在 `build` 阶段转入上游原版回退，成功构建未打补丁的原版 hnswlib，并在 `build_variant.json` 的 `source.mode` / `optimization.tuned_paths_effective` 中标明调优未生效（见上一节）。
- 内核级正确性已在本机 arm64 上与标量实现比对（相对误差 1e-7 量级，见提交说明）；五个数据集的端到端 Recall/QPS 以流水线结果为准。
