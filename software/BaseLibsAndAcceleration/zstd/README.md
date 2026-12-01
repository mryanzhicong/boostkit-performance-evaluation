# Zstd 1.5.7 测试说明

本用例在 x86_64 和 aarch64 上使用同一份 Silesia 数据、同一组 lzbench 参数，
测试 Zstd 1.5.7 的 5 级压缩和解压性能。Framework 根据 `case.yaml` 调用
`scripts/builders/dispatch.sh` 构建，再调用 `scripts/stages/` 中的启动、测试和停止函数。

基础版完整构建位于 `scripts/builders/base.sh`，默认使用该版本。调优版入口位于
`scripts/builders/optimized.sh`，在官方 v1.5.7 源码上应用 BoostKit Kunpeng 补丁
（[src-openeuler/zstd PR #101](https://atomgit.com/src-openeuler/zstd/pull/101) 中的
`Patch9999`），再按同一份 lzbench 参数构建。独立运行可传 `--variant base|optimized`；
基础版结果路径不变，调优版结果位于版本目录下的 `optimized/`。两种模式共用测试命令，
结果处理脚本位于 `scripts/results/`。

## 构建和安装

脚本缺少依赖时通过 `dnf` 安装；非 root 用户使用 `sudo -n dnf`。源码和构建
结果只存于本次运行的 `/home/runner/boostkit-perf/zstd/` 子目录，不安装到系统路径。

```bash
git clone --branch v1.5.7 --depth 1 https://github.com/facebook/zstd.git zstd-source
git clone --branch v2.2 --depth 1 https://github.com/inikep/lzbench.git lzbench-source
diff -qr zstd-source/lib lzbench-source/lz/zstd/lib
make -C lzbench-source -j4 BUILD_STATIC=0 DONT_BUILD_DENSITY=1
```

lzbench v2.2 自带 Zstd 1.5.7 源码。构建前必须确认其 `lib` 目录与官方
v1.5.7 源码逐文件一致；随后 lzbench 编译这份源码。`DONT_BUILD_DENSITY=1`
只跳过与本测试无关的 Rust Density 编解码器。

## 调优版构建（aarch64）

调优版只在 aarch64 上构建。补丁随用例交付在
`software/HPC/zstd/fixtures/zstd-1.5.7-kunpeng.patch`（265183 字节，SHA-256
`6ab2430a37aeb04238e7055563d3f7fb691890ec564f0fbc9a8c036af7aec9a0`），内容为
[src-openeuler/zstd PR #101](https://atomgit.com/src-openeuler/zstd/pull/101) 的
`Patch9999`，来源 `boostkit/zstd@f55ed4d`。构建前校验文件存在、字节数和 SHA-256，
任一不符即返回 30 并明确不回退基础版。

`scripts/builders/optimized.sh` 在基础版基础上按以下顺序构建：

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
`__aarch64__ && __ELF__` 包裹。其它架构选择 `optimized` 会在构建阶段返回 30，避免把
未打补丁的构建标记成调优版。

构建结束后 `build_variant.json` 记录变体、补丁来源与校验值、Zstd 与 lzbench 的实际
commit、编译选项和额外编译进二进制的源文件，报告据此区分 base 与 optimized。

调优版沿用基础版的整机直跑边界：直接在 Runner 宿主机上构建和测试，不使用容器，
也不额外申请权限或绑核。调优只改变构建内容，测试命令、数据、指标和解析口径与
基础版完全一致。

### 通过 Blue 流水线运行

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

## 数据与测试

脚本优先读取 `/home/runner/software/zstd/silesia.tar`。若不存在，则从
`https://wanos.co/assets/silesia.tar` 下载到本次私有工作目录。测试前核验
SHA-256：`ea122ed051dc7a6c58d2bb56bb05b34d9f1537c4dc9e71519142e2ca8cd6338d`。

测试命令沿用 [lzbench 使用示例](https://atomgit.com/boostkit/snappy/blob/master/docs/zh/quick_start.md#%E4%BD%BF%E7%94%A8%E7%A4%BA%E4%BE%8B%E4%BD%BF%E7%94%A8lzbench%E8%BF%9B%E8%A1%8C%E6%80%A7%E8%83%BD%E6%B5%8B%E8%AF%95)
的块大小、时长和数据集，只将编解码器选项换为 Zstd 5 级：

```bash
./lzbench -ezstd,5 -b4 -t20u20 silesia.tar
```

`-b4` 指定 4 KiB 数据块；`-t20u20` 分别给压缩和解压约 20 秒测量时间。
Zstd 不启动后台服务。可在仓库根目录独立运行完整流程：

```bash
bash software/HPC/zstd/zstd_test.sh \
  --version 1.5.7 \
  --results-dir /home/runner/boostkit-perf/zstd/results/1.5.7
```

## 指标与输出

`benchmark_lzbench.txt` 保存完整原始输出，`benchmark_zstd.json` 保存解析后的
数值、实际命令和数据校验值。报告只列出这一条命令的三项结果：

| 指标 | lzbench 原始列 | 单位 | 优化方向 |
|---|---|---|---|
| 压缩吞吐 | `Compress.` | MB/s | 越大越好 |
| 解压吞吐 | `Decompress.` | MB/s | 越大越好 |
| 压缩后大小比例 | `Ratio` | % | 越小越好 |

只有完整的 Zstd 1.5.7 5 级结果且运行参数一致时才生成结构化指标。独立运行
另会生成环境、构建、状态和报告文件；Framework 负责跨架构结果汇总。
