# hnswlib 0.8.0 调优版（optimized，aarch64 NEON 距离内核）

本文件只描述 `optimized` 变体：在基础版同一份 hnswlib 0.8.0 与同一份 `sra_test` 上应用仓库内 NEON 补丁，构建、生效检查与运行方式如下。基础版（`base`）的容器、构建、数据与指标见主 [README.md](README.md)，两个变体共用同一套测试命令、数据、场景、预热/采样与解析器，差异只在构建。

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

## 运行

```bash
bash software/AI/hnswlib/hnswlib_test.sh --version 0.8.0 --variant optimized \
  --results-dir /home/runner/hnswlib-results-optimized
```

流水线选择 `variant=optimized`，结果落在版本目录下的 `optimized/`，只与同样标为 `optimized` 的结果配对，不更新基础版 baseline。

## 与指导的差异

官方文档站点（`www.hikunpeng.com/document/detail/zh/boostsra/krecall/hnswlib/README.md`）在本机被 WAF 拦截，正文无法取回。因此本用例的调优不是对文档原文的复刻，而是针对文档要解决的同一问题（aarch64 无 SIMD 内核）实现的等价补丁，补丁随仓库提供、可复核、带校验值。若后续拿到官方补丁，只需替换 `patches/` 下的补丁文件并更新 SHA-256 常量，构建与测试契约不变。

## 已知限制

- 调优版仅支持 `aarch64`；其他架构在 `build` 阶段返回 30 并明确失败，不回退基础版。
- 内核级正确性已在本机 arm64 上与标量实现比对（相对误差 1e-7 量级，见提交说明）；五个数据集的端到端 Recall/QPS 以流水线结果为准。
