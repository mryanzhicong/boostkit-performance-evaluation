# Go 1.26.9 性能测试

本用例比较上游官方 Go 1.26.9 在 x86_64 与 aarch64 上的开箱性能。测试工具是 Go 项目的
[Bent](https://pkg.go.dev/golang.org/x/benchmarks/cmd/bent)；基准清单取自《Go 基准测试集及测试方法》的
20 项、15 个 suite。只运行一个 `Baseline` 配置，不构建或测试 `goservicesopt`，也不启用该文档的 `feat`
编译开关。

本文件只描述基础版（`base`）：直接安装官方 go.dev 预编译 Go `1.26.9`，不从源码构建。

调优版（`optimized`）的来源、构建与生效检查见 [README.optimize.md](README.optimize.md)。

## 安装

`build` 阶段优先读取 `/home/runner/software/golang/go1.26.9.linux-<amd64|arm64>.tar.gz`；若不存在，则从
`https://go.dev/dl/` 下载相同文件。下载包和离线包均以脚本内声明的官方 SHA-256 校验，解压到本次任务的
`${PERF_WORK_DIR}/go-install`，然后检查 `go version` 与架构。

脚本检查 `git`、`curl`、`gcc`、`tar`、`gzip`、`sha256sum`、`awk`、`python3` 和 `nproc`；缺失时通过
`dnf` 安装。Go 的模块缓存、编译缓存、GOPATH 和临时文件位于 `${PERF_WORK_DIR}/runtime`，不使用
Runner 的系统 Go 测量性能。

如需复用预下载的 Bent 模块，在每台 Runner 上把 `bent-go1.26.9-modules.tar.gz` 解压到固定目录：

```bash
mkdir -p /home/runner/software/golang/bent-modules
tar -xzf bent-go1.26.9-modules.tar.gz -C /home/runner/software/golang/bent-modules
```

解压后应存在 `/home/runner/software/golang/bent-modules/cache/download`，且 `runner` 用户可读取。脚本把它
复制到本次私有缓存，先用仅访问本地文件的 Go 代理验证 Bent 安装和 15 个 suite 的 `go get`。验证通过就跳过
网络预取；若缓存不完整，才按下述网络代理逐项补齐，再做一次离线验证。验证通过后，正式 Bent 运行只访问本次
私有缓存，不会中途联网。可用 `BENT_MODULE_CACHE_DIR` 指定其他已解压目录，其下仍须是 `cache/download`。

## 测试

`test` 阶段使用本次安装的 Go 执行：

```bash
go install golang.org/x/benchmarks/cmd/bent@v0.0.0-20261009192853-4a545adeb0d5
bent -I
bent -B benchmarks.toml -C configurations.toml -N 15 -L .bent-stamps.log
```

`bent -I` 在私有工作目录初始化工具文件。脚本随后把 [benchmarks.toml](scripts/benchmarks.toml) 和
[suites.toml](scripts/suites.toml) 复制到该目录；它们固定了《Go 基准测试集及测试方法》列出的 20 个基准名称、
筛选正则、15 个第三方 suite 及其版本。MinIO 的发布标签固定为同一提交的 Go 伪版本，使其可从离线缓存解析。
`configurations.toml` 由脚本生成：

```toml
[[Configurations]]
  Name = "Baseline"
  RunEnv = ["GOGC=100", "GOMAXPROCS=<本机 nproc 实际值>"]
  Root = "<本次任务的 go-install 目录>"
```

`-N 15` 表示每项运行 15 轮。测试不绑核；两个架构各用自己的 `nproc`，原始 benchmark 名称中的并发度后缀
保留。若后缀不同，不会改名强行对齐。

缓存不完整时，正式测试优先通过华为云 Go 模块镜像补齐，失败时回退到 `goproxy.cn`；开发工作流设置
`PERF_DIRECT_NETWORK=true`，补齐时使用 `GOPROXY=direct`。本地核验仅在缓存副本中运行，离线 Bent 阶段使用该
缓存的 `file://` Go 代理。Bent 不开启详细命令回显，避免把代理认证信息写入测试日志。

## 指标与结果

Bent 原生 `bench/<runstamp>.Baseline.stdout` 保存为 `benchmark_go_bench.txt`。脚本对 20 项逐一检查：每项必须有
恰好 15 条正数 `ns/op` 原始测量，取中位数作为报告值；缺项、多项或出现不同源 benchmark 时测试失败。指标名称
包含 Bent 的原始 shortname、原始 benchmark 名称（含并发后缀）和 `ns/op`，数值越低越好。

结果目录保存：

| 文件 | 内容 |
|---|---|
| `bent-run.log` | Bent 安装与运行的控制台日志。 |
| `benchmark_go_bench.txt` | Bent 原始 `.stdout`，包含每项 15 轮测量。 |
| `benchmark_golang.json` | 20 项 `ns/op` 中位数及原始名称。 |
| `benchmarks.toml`、`suites.toml`、`configurations.toml` | 本次实际使用的配置副本。 |
| `build_variant.json` | 构建变体标识，基础版为 `{"variant":"base","parameters":{"variant":"base"}}`。 |

## 独立运行

Framework 通过 `case.yaml` 分别调用构建、启动、测试和停止脚本。直接执行入口脚本 `golang_test.sh` 也使用这些
阶段函数。正式与开发工作流提供 `base`、`optimized` 下拉选项，默认 `base`。基础版调用
`scripts/builders/base.sh` 安装官方预编译 Go。启动、测试和停止阶段共用 `scripts/stages/` 下的脚本。
`scripts/common.sh` 提供阶段间一致的私有路径约定和 Go 环境变量，结果解析位于 `scripts/results/`。`stop`
删除本次私有 Go 运行目录。也可在目标机器独立执行：

```bash
bash software/Toolchain/golang/golang_test.sh \
  --version 1.26.9 \
  --variant base \
  --results-dir /home/runner/boostkit-perf/golang/results/1.26.9
```

独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`；未指定结果目录时，调优版结果位于该版本下的
`optimized/` 子目录，正式工作流归档到 `Toolchain/golang/1.26.9/optimized/<时间戳_Run ID>/<架构>/`，且不会更新
基础版的 `baseline.json`（`update_baseline=true` 与 `variant=optimized` 同时出现时工作流直接拒绝）。构建阶段保存
`build_variant.json` 以标识实际选择。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`43360793600-1`（结果目录时间 2026-11-13 12:15:38 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43360793600（attempt 1）
- 版本记录时间：`2026-11-13T03:43:39Z`
- 版本：请求 `1.26.9` / 实际 `1.26.9`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：bent v0.0.0-20261009192853-4a545adeb0d5
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/golang/1.26.9/2026-11-13-12-15-38_43360793600-1/aarch64/normalized_result.json）

指标总数：20 项（全部列出，无截断）

#### gonum_lapack_native

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| gonum_lapack_native-Dgeev%2FCirculant5 :: BenchmarkDgeev/Circulant5-384 :: ns/op | 7840.0 | ns/op | 越小越好 |
| gonum_lapack_native-Dlantb%2FFrobeniusLowerNonUnitN%3D10000K%3D2 :: BenchmarkDlantb/FrobeniusLowerNonUnitN=10000K=2-384 :: ns/op | 122887.0 | ns/op | 越小越好 |

#### gonum_mat

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| gonum_mat-CholeskyFactorize%2Fn%3D10 :: BenchmarkCholeskyFactorize/n=10-384 :: ns/op | 2713.0 | ns/op | 越小越好 |
| gonum_mat-MarshalToVecDense10 :: BenchmarkMarshalToVecDense10-384 :: ns/op | 492.9 | ns/op | 越小越好 |
| gonum_mat-Pool100by100Uncleared :: BenchmarkPool100by100Uncleared-384 :: ns/op | 16.53 | ns/op | 越小越好 |
| gonum_mat-UnmarshalVecDense10 :: BenchmarkUnmarshalVecDense10-384 :: ns/op | 327.7 | ns/op | 越小越好 |

#### minio

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| minio-AppendMsgBucketStats :: BenchmarkAppendMsgBucketStats-384 :: ns/op | 114.0 | ns/op | 越小越好 |
| minio-UnmarshalBatchJobKeyRotateV1 :: BenchmarkUnmarshalBatchJobKeyRotateV1-384 :: ns/op | 196.8 | ns/op | 越小越好 |

#### 分组单项指标

| 指标 | 分组 | 数值 | 单位 | 优化方向 |
|---|---|---|---|---|
| bloom_bits-BitSetExtractDeposit%2Fsize%3D64%2Ffn%3DDepositTo :: BenchmarkBitSetExtractDeposit/size=64/fn=DepositTo-384 :: ns/op | bloom_bits | 18.03 | ns/op | 越小越好 |
| commonmark_markdown-RenderSpecNoHTML :: BenchmarkRenderSpecNoHTML-384 :: ns/op | commonmark_markdown | 5407737.0 | ns/op | 越小越好 |
| dustin_humanize-BigCommas :: BenchmarkBigCommas-384 :: ns/op | dustin_humanize | 478.9 | ns/op | 越小越好 |
| ericlagergren_decimal-Mandelbrot_decimal_GDA_9 :: BenchmarkMandelbrot_decimal_GDA_9-384 :: ns/op | ericlagergren_decimal | 2166399843.0 | ns/op | 越小越好 |
| ethereum_trie-DecodeShortNodeUnsafe :: BenchmarkDecodeShortNodeUnsafe-384 :: ns/op | ethereum_trie | 176.8 | ns/op | 越小越好 |
| gproto_json-Bool :: BenchmarkBool-384 :: ns/op | gproto_json | 40.28 | ns/op | 越小越好 |
| gproto_micro-Extension%2FGet%2FSet :: BenchmarkExtension/Get/Set-384 :: ns/op | gproto_micro | 88.08 | ns/op | 越小越好 |
| gproto_proto-EqualWithDeeplyNestedEqual :: BenchmarkEqualWithDeeplyNestedEqual-384 :: ns/op | gproto_proto | 45360.0 | ns/op | 越小越好 |
| gproto_reflect-Value%2FInterface :: BenchmarkValue/Interface-384 :: ns/op | gproto_reflect | 30.52 | ns/op | 越小越好 |
| semver-CheckVersionRange :: BenchmarkCheckVersionRange-384 :: ns/op | semver | 42.33 | ns/op | 越小越好 |
| shopify_sarama-ZstdMemoryConsumption%2Fno_drain :: BenchmarkZstdMemoryConsumption/no_drain-384 :: ns/op | shopify_sarama | 384276.0 | ns/op | 越小越好 |
| uuid-New :: BenchmarkNew-384 :: ns/op | uuid | 433.4 | ns/op | 越小越好 |


### x86_64 · base 变体

- 运行：`43360793600-1`（结果目录时间 2026-11-13 12:15:38 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43360793600（attempt 1）
- 版本记录时间：`2026-11-13T03:43:40Z`
- 版本：请求 `1.26.9` / 实际 `1.26.9`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：bent v0.0.0-20261009192853-4a545adeb0d5
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/golang/1.26.9/2026-11-13-12-15-38_43360793600-1/x86_64/normalized_result.json）

指标总数：20 项（全部列出，无截断）

#### gonum_lapack_native

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| gonum_lapack_native-Dgeev%2FCirculant5 :: BenchmarkDgeev/Circulant5-384 :: ns/op | 8958.0 | ns/op | 越小越好 |
| gonum_lapack_native-Dlantb%2FFrobeniusLowerNonUnitN%3D10000K%3D2 :: BenchmarkDlantb/FrobeniusLowerNonUnitN=10000K=2-384 :: ns/op | 91649.0 | ns/op | 越小越好 |

#### gonum_mat

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| gonum_mat-CholeskyFactorize%2Fn%3D10 :: BenchmarkCholeskyFactorize/n=10-384 :: ns/op | 2516.0 | ns/op | 越小越好 |
| gonum_mat-MarshalToVecDense10 :: BenchmarkMarshalToVecDense10-384 :: ns/op | 420.0 | ns/op | 越小越好 |
| gonum_mat-Pool100by100Uncleared :: BenchmarkPool100by100Uncleared-384 :: ns/op | 13.89 | ns/op | 越小越好 |
| gonum_mat-UnmarshalVecDense10 :: BenchmarkUnmarshalVecDense10-384 :: ns/op | 256.5 | ns/op | 越小越好 |

#### minio

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| minio-AppendMsgBucketStats :: BenchmarkAppendMsgBucketStats-384 :: ns/op | 90.63 | ns/op | 越小越好 |
| minio-UnmarshalBatchJobKeyRotateV1 :: BenchmarkUnmarshalBatchJobKeyRotateV1-384 :: ns/op | 181.7 | ns/op | 越小越好 |

#### 分组单项指标

| 指标 | 分组 | 数值 | 单位 | 优化方向 |
|---|---|---|---|---|
| bloom_bits-BitSetExtractDeposit%2Fsize%3D64%2Ffn%3DDepositTo :: BenchmarkBitSetExtractDeposit/size=64/fn=DepositTo-384 :: ns/op | bloom_bits | 17.6 | ns/op | 越小越好 |
| commonmark_markdown-RenderSpecNoHTML :: BenchmarkRenderSpecNoHTML-384 :: ns/op | commonmark_markdown | 5675862.0 | ns/op | 越小越好 |
| dustin_humanize-BigCommas :: BenchmarkBigCommas-384 :: ns/op | dustin_humanize | 326.1 | ns/op | 越小越好 |
| ericlagergren_decimal-Mandelbrot_decimal_GDA_9 :: BenchmarkMandelbrot_decimal_GDA_9-384 :: ns/op | ericlagergren_decimal | 2949422638.0 | ns/op | 越小越好 |
| ethereum_trie-DecodeShortNodeUnsafe :: BenchmarkDecodeShortNodeUnsafe-384 :: ns/op | ethereum_trie | 134.9 | ns/op | 越小越好 |
| gproto_json-Bool :: BenchmarkBool-384 :: ns/op | gproto_json | 44.25 | ns/op | 越小越好 |
| gproto_micro-Extension%2FGet%2FSet :: BenchmarkExtension/Get/Set-384 :: ns/op | gproto_micro | 80.51 | ns/op | 越小越好 |
| gproto_proto-EqualWithDeeplyNestedEqual :: BenchmarkEqualWithDeeplyNestedEqual-384 :: ns/op | gproto_proto | 39665.0 | ns/op | 越小越好 |
| gproto_reflect-Value%2FInterface :: BenchmarkValue/Interface-384 :: ns/op | gproto_reflect | 26.82 | ns/op | 越小越好 |
| semver-CheckVersionRange :: BenchmarkCheckVersionRange-384 :: ns/op | semver | 37.16 | ns/op | 越小越好 |
| shopify_sarama-ZstdMemoryConsumption%2Fno_drain :: BenchmarkZstdMemoryConsumption/no_drain-384 :: ns/op | shopify_sarama | 374320.0 | ns/op | 越小越好 |
| uuid-New :: BenchmarkNew-384 :: ns/op | uuid | 628.0 | ns/op | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
