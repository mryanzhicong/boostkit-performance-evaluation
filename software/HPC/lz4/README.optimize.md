# LZ4 1.9.4 调优版（optimized，aarch64）

本文件只描述 `optimized` 变体：在官方 LZ4 1.9.4 的克隆副本上应用用例自带的 BoostKit
Kunpeng AArch64 补丁，其余流程与基础版一致。基础版（`base`）的容器、构建、数据与指标见
主 [README.md](README.md)；两个变体共用同一组 lzbench 命令、Silesia 数据、预热/采样口径、
解析器（`scripts/results/`）与三项指标，差异只在构建。

## 调优输入与来源

调优版在官方 LZ4 1.9.4 的克隆副本上应用 `fixtures/kunpeng_lz4_v1.0.patch`，不改动基础版目录。
该补丁是 BoostKit 面向 LZ4 1.9.4 的 Kunpeng AArch64 优化（NEON 加速拷贝、解码 prefetch、
16-bit 索引表的 5-byte hash、按输入大小调整 match skipping），也是 openEuler
[LZ4 PR 51](https://atomgit.com/src-openeuler/lz4/pull/51) 将其移植到 1.11.0 时的原始来源。
用例固定测试 1.9.4，基础版与调优版因此仍是同一上游版本。

- 补丁文件：`fixtures/kunpeng_lz4_v1.0.patch`，31360 字节，
  SHA-256 `3ed18233f1595f40814ea87d35af61959b8fd9488fe9883be8d1a1ec9e4fa170`。
- 适用架构：仅 aarch64。补丁无条件包含 `<arm_neon.h>`，x86_64 无法编译；
  `optimized` 在其他架构上以退出码 20 失败，不回退基础版。
- 来源目录：补丁随用例入库，容器内按只读方式从用例目录读取 `fixtures/`。

## 构建（容器内实际命令）

`<本次运行的 lz4-source>` 为本次任务的克隆目录：

```bash
git clone --branch v1.9.4 --depth 1 https://github.com/lz4/lz4.git lz4-source
patch -d lz4-source -p1 --forward --no-backup-if-mismatch \
  < fixtures/kunpeng_lz4_v1.0.patch
make -C lz4-source/lib -j4
```

构建、测试与清理的容器生命周期、依赖安装、镜像来源与基础版完全相同，见主
[README.md](README.md)。构建失败（架构不支持、补丁缺失或校验不符）返回非零且不写成功的
`build_variant.json`，不回退基础版。

## 生效检查

- 打完补丁后 `lib/lz4.c` 的 SHA-256 必须为
  `71d46bc63e2fc6287ffdde121cb58774081747c5be3d0f4c4876102717436dc9`，
  `lib/Makefile` 必须为
  `b8fb33a7c2aa120d0cd0fd0cb5d8f8fbe2c9f5576f0c6a7f783666516ca14302`。
- `lz4.h` 仍报告 1.9.4。
- `liblz4.so.1.9.4` 生成后，`ldd` 必须确认 `lzbench` 加载本次运行目录中的
  `liblz4.so.1`，而不是系统库或 lzbench 自带副本。
- `build_variant.json` 记录补丁文件名、字节数、SHA-256 和 `applied: true`。

## 运行

```bash
bash software/HPC/lz4/lz4_test.sh --version 1.9.4 --variant optimized
```

Framework 侧选择 `variant=optimized`，结果写入版本目录下的 `optimized/`，不更新基础版
baseline，也不与 `base` 结果混合。

## 结果与比较口径

三项指标（压缩吞吐 MB/s、解压吞吐 MB/s、压缩后大小比例 %）与基础版定义相同，解析器与
原始输出字段也相同。报告只比较 x86_64 optimized 与 aarch64 optimized；不生成同架构
base→optimized 前后对照。

## 与基础版的差异 / 不变项

- 差异只在构建：应用补丁，且仅支持 aarch64。
- 不变：镜像与容器生命周期、Silesia 数据集与校验、lzbench 命令（`-elz4 -b4 -t20u20`）、
  预热/采样口径、解析器、指标定义与产物路径。

## 已知限制

- 仅 aarch64；其他架构在构建阶段以退出码 20 失败。
- 调优补丁固定为 LZ4 1.9.4 口径，不能直接套用到其他 LZ4 版本。
- 与整机直跑一致：不绑核、不设配额，绝对值不能与参考材料中的绑定核数字直接比较。

## 参考

- 主 README：[README.md](README.md)
- 补丁来源：[openEuler LZ4 PR 51](https://atomgit.com/src-openeuler/lz4/pull/51)
