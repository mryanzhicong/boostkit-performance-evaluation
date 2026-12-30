# Zstd 1.5.7 调优版（optimized）

本文件只描述 `optimized` 变体：在 aarch64 上于官方 Zstd v1.5.7 源码应用 BoostKit Kunpeng
补丁，再按同一份 lzbench 参数构建；其它架构构建上游原版，并在 provenance 中明确标记调优未
生效（见「x86_64（及其他非 aarch64）上的行为」）。基础版（`base`）的构建、数据与指标见主
[README.md](README.md)；各变体共用同一组 lzbench 命令、Silesia 数据、采样口径、解析器与三项
指标，差异只在构建。

## 调优输入与来源

调优版的补丁路径只在 aarch64 上生效；非 aarch64 不回退成“静默使用基础版结果”，而是以
上游原版构建并写入说明性 provenance。补丁随用例交付在
`software/BaseLibsAndAcceleration/zstd/fixtures/zstd-1.5.7-kunpeng.patch`（265183 字节，SHA-256
`6ab2430a37aeb04238e7055563d3f7fb691890ec564f0fbc9a8c036af7aec9a0`），内容为
[src-openeuler/zstd PR #101](https://atomgit.com/src-openeuler/zstd/pull/101) 的
`Patch9999`，来源 `boostkit/zstd@f55ed4d`。aarch64 路径在构建前校验文件存在、字节数和
SHA-256，任一不符即返回 30 并明确不回退基础版。

aarch64 上，`scripts/builders/optimized.sh` 在基础版基础上按以下顺序构建：

1. 克隆官方 Zstd v1.5.7 与 lzbench v2.2，并先完成与基础版相同的一致性检查
   （`diff -qr zstd-source/lib lzbench-source/lz/zstd/lib`）；
2. 对 `zstd-source` 执行 `patch -p1` 应用补丁，确认新增的
   `lib/compress/WRC_small_block_HcUpdateWindow.S`、`lib/compress/predict_min_match.S`、
   `lib/compress/zstd_double_fast_l3.c` 与 level 5 的 WRC 分派分支都已就位；
3. 用打补丁后的 `lib` 覆盖 `lzbench-source/lz/zstd/lib`；
4. 在 lzbench `Makefile` 末尾追加编译规则，因为 lzbench 使用显式源码清单而不引用
   `lib/libzstd.mk`：追加 `lzbench:` 依赖行把三个新对象带入链接，并用静态模式规则编译
   `.c` 与 `.S`；
5. 执行与基础版相同的 `make -C lzbench-source -j4 BUILD_STATIC=0 DONT_BUILD_DENSITY=1`，
   随后检查二进制内含 `WRC_small_block_HcUpdateWindow`、`predict_min_match`、
   `ZSTD_compressBlock_doubleFast_l3` 符号，并以 `-ezstd,5 -b4` 跑一次短探针确认能正常
   压缩解压。

补丁仅在 aarch64 生效：C 侧由 `__aarch64__` 打开 `COMPRESS_WRC`，汇编由
`__aarch64__ && __ELF__` 包裹。其它架构选择 `optimized` 时不再在构建阶段失败，而是构建上游
原版并写清“调优未生效”，见下一节。

调优版沿用基础版的整机直跑边界：直接在 Runner 宿主机上构建和测试，不使用容器，
也不额外申请权限或绑核。调优只改变构建内容，测试命令、数据、指标和解析口径与
基础版完全一致。

## x86_64（及其他非 aarch64）上的行为

**触发条件**：`EXPECTED_ARCH` 归一化后不是 `aarch64`/`arm64`（例如 x86_64）。此时
`build_zstd_optimized` 在完成版本与架构检查后调用 `zstd_optimized_stock_fallback`，不再返回
30，也不再输出“refusing to label”。

**构建内容**：先记录一条 NOTICE，说明 BoostKit Kunpeng 补丁只带 AArch64 汇编、本次为非
aarch64 的上游构建；随后直接 `source` 基础版构建脚本并调用其中已有的 `build_zstd_base`，
与基础版走完全相同的一串步骤（克隆官方 Zstd v1.5.7 与 lzbench v2.2、`diff -qr` 一致性校验、
`make -C lzbench -j4 BUILD_STATIC=0 DONT_BUILD_DENSITY=1`），不复制、不修改基础版逻辑。与
aarch64 调优版的差别是：不打补丁、不追加 lzbench Makefile 规则、不做 Kunpeng 符号检查、也
不跑 level-5 构建探针。

**provenance**：回退路径自己写 `RESULTS_DIR/build_variant.json`（`dispatch.sh` 只在文件缺失
或为空时补写 identity stub，因此不会覆盖它）：

| 字段 | 值 | 含义 |
| --- | --- | --- |
| `variant` | `optimized` | 流水线请求的变体保持不变，结果仍落在 `optimized/` 目录 |
| `software` | `zstd` | 用例名 |
| `version` | `1.5.7` | 与基础版相同的 Zstd 版本 |
| `architecture` | 归一化架构，如 `x86_64` | 实际构建架构 |
| `run_id` | `PERF_RUN_ID` | 本次运行标识 |
| `source.mode` | `upstream-stock` | 构建的是上游原版源码，未应用 BoostKit 补丁 |
| `optimization.kind` | `none-on-this-architecture` | 该架构上没有任何调优生效 |
| `optimization.tuned_paths_effective` | `false` | WRC / predict_min_match / doubleFast_l3 调优路径未编译进二进制 |
| `optimization.reason` | 文本说明 | 补丁只带 AArch64 汇编，该架构构建上游原版 |
| `parameters.variant` | `optimized` | 请求的变体（与 `variant` 一致） |

**解读口径**：x86 侧的 `optimized` 数据代表的是**未调优**的上游原版构建，不代表调优收益；
x86 与 aarch64 的 optimized 结果差异只能反映编译器、指令集与硬件差异，跨架构对比不能解读为
调优效果。评估调优收益必须使用 aarch64 上 `tuned_paths_effective` 为真的构建。

## 构建与生效检查

aarch64 上，构建结束后 `build_variant.json` 记录变体、补丁来源与校验值、Zstd 与 lzbench
的实际 commit、编译选项和额外编译进二进制的源文件；非 aarch64 上则记录
`source.mode=upstream-stock` 与 `tuned_paths_effective=false`。报告据此区分 base、
aarch64 调优版与非 aarch64 的上游原版。

## 通过 Blue 流水线运行

正式对比固定使用蓝色区 `performance-test-blue.yml`
（`Blue: Manual performance evaluation`）：

```bash
gh workflow run performance-test-blue.yml \
  --ref <branch> \
  -f software=zstd \
  -f version=1.5.7 \
  -f architecture=aarch64 \
  -f variant=optimized \
  -f update_baseline=false
```

蓝区 Runner 直连网络（`PERF_DIRECT_NETWORK=true`），结果通过 artifact
`blue-result-HPC-zstd-1.5.7-aarch64` 保存；调优版落在版本目录的 `optimized/` 下，
不更新基础版 `baseline.json`。并发组为 `dedicated-performance-runners`，同一时刻
只允许一个运行和一个排队任务。

## 结果与比较口径

三项指标（压缩吞吐 MB/s、解压吞吐 MB/s、压缩后大小比例 %）与基础版定义相同，解析器与
原始输出字段也相同。报告把 x86_64 optimized（上游原版）与 aarch64 optimized（调优版）并列
展示，两者差异不能解读为调优收益；不生成同架构 base→optimized 前后对照，不更新基础版
`baseline.json`。

## 与基础版的差异 / 不变项

- aarch64 上差异只在构建：应用补丁、追加 lzbench 的编译规则；非 aarch64 上 optimized 与
  base 的构建路径完全相同，差异只在 provenance。
- 不变：镜像/构建环境边界（本用例直接在 Runner 宿主机构建测试）、Silesia 数据集与校验、
  lzbench 命令（`-ezstd,5 -b4 -t20u20`）、采样口径、解析器、指标定义与产物路径。

## 已知限制

- 调优仅在 aarch64 生效；其他架构构建上游原版，`build_variant.json` 记录
  `tuned_paths_effective: false`，其结果不能用于评估调优收益。
- 补丁固定为 Zstd 1.5.7 口径，不能直接套用到其他版本。
- 与基础版一致：不绑核、不设配额，绝对值不能与参考材料中的绑定核数字直接比较。

## 参考

- 主 README：[README.md](README.md)
- 补丁来源：[src-openeuler/zstd PR #101](https://atomgit.com/src-openeuler/zstd/pull/101)
