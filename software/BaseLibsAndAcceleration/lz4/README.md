# LZ4 1.9.4 测试说明

本用例在 x86_64 和 aarch64 上使用同一份 Silesia 数据、同一组 lzbench 参数，
测试 LZ4 1.9.4 的默认压缩与解压性能。Framework 根据 `case.yaml` 调用
`scripts/builders/dispatch.sh` 构建，再调用 `scripts/stages/` 中的启动、测试和停止函数。

基础版完整构建位于 `scripts/builders/base.sh`，默认使用该版本。`optimized` 构建
入口位于 `scripts/builders/optimized.sh`，在官方 1.9.4 源码上应用用例自带的
BoostKit Kunpeng AArch64 补丁，仅支持 aarch64；其他架构在构建阶段以退出码 20
明确失败，不会回退基础版。独立运行可传 `--variant base|optimized`；基础版结果
路径不变，调优版结果位于版本目录下的 `optimized/`。两种模式共用测试命令，结果
处理脚本位于 `scripts/results/`。

## 构建和安装

脚本缺少依赖时通过 `dnf` 安装；非 root 用户使用 `sudo -n dnf`。源码和构建
结果只存于本次运行的 `/home/runner/boostkit-perf/lz4/` 子目录，不安装到系统路径。

```bash
git clone --branch v1.9.4 --depth 1 https://github.com/lz4/lz4.git lz4-source
make -C lz4-source/lib -j4

git clone --branch v2.2 --depth 1 https://github.com/inikep/lzbench.git lzbench-source
make -C lzbench-source -j4 BUILD_STATIC=0 DONT_BUILD_DENSITY=1 \
  LZ4_FILES= \
  USER_LDFLAGS="-L<本次运行的 lz4-source/lib> -Wl,-rpath,<本次运行的 lz4-source/lib> -llz4"
```

`LZ4_FILES=` 排除 lzbench 自带的 LZ4 1.10.0；构建后检查 `ldd`，确保
`lzbench` 加载本次构建的 `liblz4.so.1.9.4`。lzbench v2.2 的编解码器名称
原本硬编码为 `lz4 1.10.0`，脚本只把私有构建里的这一处显示文字改为
`lz4 1.9.4`，不修改压缩算法或测试参数。`DONT_BUILD_DENSITY=1` 只跳过
与本测试无关的 Rust Density 编解码器。

### 调优版构建（optimized）

调优版在官方 LZ4 1.9.4 的克隆副本上应用 `fixtures/kunpeng_lz4_v1.0.patch`，
不改动基础版目录。该补丁是 BoostKit 面向 LZ4 1.9.4 的 Kunpeng AArch64 优化
（NEON 加速拷贝、解码 prefetch、16-bit 索引表的 5-byte hash、按输入大小调整
match skipping），也是 openEuler
[LZ4 PR 51](https://atomgit.com/src-openeuler/lz4/pull/51) 将其移植到 1.11.0
时的原始来源。用例固定测试 1.9.4，基础版与调优版因此仍是同一上游版本。

- 补丁文件：`fixtures/kunpeng_lz4_v1.0.patch`，31360 字节，
  SHA-256 `3ed18233f1595f40814ea87d35af61959b8fd9488fe9883be8d1a1ec9e4fa170`。
- 适用架构：仅 aarch64。补丁无条件包含 `<arm_neon.h>`，x86_64 无法编译；
  `optimized` 在其他架构上以退出码 20 失败，不回退基础版。
- 构建命令（`<本次运行的 lz4-source>` 为克隆目录）：

```bash
git clone --branch v1.9.4 --depth 1 https://github.com/lz4/lz4.git lz4-source
patch -d lz4-source -p1 --forward --no-backup-if-mismatch \
  < fixtures/kunpeng_lz4_v1.0.patch
make -C lz4-source/lib -j4
```

- 生效检查：打完补丁后 `lib/lz4.c` 的 SHA-256 必须为
  `71d46bc63e2fc6287ffdde121cb58774081747c5be3d0f4c4876102717436dc9`，
  `lib/Makefile` 必须为
  `b8fb33a7c2aa120d0cd0fd0cb5d8f8fbe2c9f5576f0c6a7f783666516ca14302`；
  `lz4.h` 仍报告 1.9.4；`liblz4.so.1.9.4` 生成后，`ldd` 必须确认 lzbench
  加载本次运行目录中的 `liblz4.so.1`。
- 运行：`bash software/HPC/lz4/lz4_test.sh --version 1.9.4 --variant optimized`。
  `build_variant.json` 记录补丁文件名、字节数、SHA-256 和 `applied: true`。

## 数据与测试

脚本优先读取 `/home/runner/software/lz4/silesia.tar`；若不存在，则从
`https://wanos.co/assets/silesia.tar` 下载到本次私有工作目录。测试前核验
SHA-256：`ea122ed051dc7a6c58d2bb56bb05b34d9f1537c4dc9e71519142e2ca8cd6338d`。

测试命令沿用 [lzbench 使用示例](https://atomgit.com/boostkit/snappy/blob/master/docs/zh/quick_start.md#%E4%BD%BF%E7%94%A8%E7%A4%BA%E4%BE%8B%E4%BD%BF%E7%94%A8lzbench%E8%BF%9B%E8%A1%8C%E6%80%A7%E8%83%BD%E6%B5%8B%E8%AF%95)
的块大小、时长和数据集，只将编解码器选项换为 LZ4：

```bash
./lzbench -elz4 -b4 -t20u20 silesia.tar
```

`-b4` 指定 4 KiB 数据块；`-t20u20` 分别给压缩和解压约 20 秒测量时间。
LZ4 不启动后台服务。可在仓库根目录独立运行完整流程：

```bash
bash software/HPC/lz4/lz4_test.sh \
  --version 1.9.4 \
  --results-dir /home/runner/boostkit-perf/lz4/results/1.9.4
```

## 指标与输出

`benchmark_lzbench.txt` 保存完整原始输出，`benchmark_lz4.json` 保存解析后的
数值、实际命令和数据校验值。报告只列出这一条命令的三项结果：

| 指标 | lzbench 原始列 | 单位 | 优化方向 |
|---|---|---|---|
| 压缩吞吐 | `Compress.` | MB/s | 越大越好 |
| 解压吞吐 | `Decompress.` | MB/s | 越大越好 |
| 压缩后大小比例 | `Ratio` | % | 越小越好 |

只有完整的 LZ4 1.9.4 结果且运行参数一致时才生成结构化指标。独立运行
另会生成环境、构建、状态和报告文件；Framework 负责跨架构结果汇总。
