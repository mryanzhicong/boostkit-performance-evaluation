# KAE 源码子集（Envoy `optimized` 构建输入）

本目录是 KAE（Kunpeng Accelerator Engine）engine 构建所需的最小源码子集，随用例
一起入库，供 `scripts/builders/optimized.sh` 在任务容器内重编 UADK 与 OpenSSL
engine 使用。`base` 变体不读取本目录。

## 为什么入库

Blue aarch64 Runner 是直连网络（`PERF_DIRECT_NETWORK=true`，无代理），从
`github.com` 下载不稳定。run `47268042176`（2026-12-04 12:38）的
`kae_probe.txt`/构建日志记录了实际失败：

```text
[envoy] downloading the KAE source archive on the host
curl: (56) Failure when receiving data from the peer
curl: (28) Failed to connect to github.com port 443 after 30002 ms: Timeout was reached
...（连续 5 次连接超时）
[envoy] ERROR: could not download the KAE source archive
[stage] build function exited with code 30
```

把源码随用例入库后，KAE 部分不再依赖外网：Runner 检出仓库即可拿到完全相同的
字节，构建结果也不随下载源变化。GitHub 归档保留为回退路径，仅在目录缺失时使用。

## 来源与版本

| 项目 | 内容 |
|---|---|
| 上游仓库 | <https://gitcode.com/boostkit/KAE> |
| 分支 | `kae2` |
| 提交 | `084d718c2d951837bc43568038cf3a79c0cb15b7`（2026-11-26 21:39:22 +0800，`chore(build): centralize KAE release version`） |
| 版本 | `VERSION` = `2.2.0` |
| 许可 | Apache License 2.0，原文见本目录 `KAE-kae2/LICENSE`（`KAEOpensslEngine/` 内另有其自带的 `LICENSE.openssl`、`LICENSE.gmssl`） |
| 入库时间 | 2026-12-04 |

## 包含的路径

```text
KAE-kae2/
├── VERSION                    # KAEOpensslEngine/configure.ac 通过 ../VERSION 读取
├── LICENSE                    # Apache-2.0
├── uadk/                      # 用户态驱动库，build_uadk.sh 编译并安装
├── KAEOpensslEngine/          # OpenSSL engine 源码，build_engine.sh engine3 编译
└── scripts/
    ├── buildScript/           # build_uadk.sh / build_engine.sh / common.sh
    ├── patches/               # 10 个 uadk 补丁，build_uadk.sh 应用其中 7 个
    └── kae-version.sh         # KAEOpensslEngine/configure.ac 调用
```

未包含及原因：

| 路径 | 原因 |
|---|---|
| `KAEKernelDriver/` | 驱动由 Runner 预置 rpm 提供（`kae-driver-2.2.0`），构建 engine 不需要编译驱动 |
| `KAEZlib/`、`KAEZstd/`、`KAELz4/`、`KAEGzip/`、`KAESnappy/` | 压缩组件不参与 OpenSSL engine 构建 |
| `scripts/compressTestDataset/` | 92 MB 压缩测试数据，与 engine 构建无关 |
| `scripts/{rpm,deb,specFile,perftest,kaeTools,...}`、`docs/`、`KAEOpensslEngine/test/` | 打包、测试与文档内容，构建用不到 |

## 校验

目录内全部普通文件（370 个）按相对路径排序后逐文件取 SHA-256，再对这份清单取
SHA-256：

```text
9ab347ac66177327c353d1463cab9af0207a7730f8da6129716c6117a0cb0554
```

复核命令（在本目录的上一级执行）：

```bash
find KAE-kae2 -type f | LC_ALL=C sort | xargs shasum -a 256 | shasum -a 256
```

## 构建中的使用位置

`scripts/builders/optimized.sh` 的 `build_kae_engine_in_container()`：

1. 目录完整性检查（`KAEOpensslEngine/configure.ac`、`uadk/configure.ac`、
   `scripts/buildScript/build_uadk.sh`、`VERSION`）；
2. `docker cp third_party/KAE-kae2 <容器>:/opt/kae-src/KAE`；
3. 容器内执行 `bash scripts/buildScript/build_uadk.sh uadk` 与
   `bash scripts/buildScript/build_engine.sh engine3 /usr`；
4. 判定键与来源写入 `${RESULTS_DIR}/kae_probe.txt`：
   `kae_source=vendored`、`kae_source_ref=gitcode.com/boostkit/KAE kae2 084d718c...`。

源码只复制进本次任务的私有容器，不写入 Runner 的共享目录，也不修改宿主机。

## 更新方法

```bash
git clone --depth 1 -b kae2 https://gitcode.com/boostkit/KAE.git /tmp/KAE
rm -rf software/Middleware/envoy/third_party/KAE-kae2
mkdir -p software/Middleware/envoy/third_party/KAE-kae2/scripts
cp -a /tmp/KAE/{VERSION,LICENSE,uadk,KAEOpensslEngine} \
  software/Middleware/envoy/third_party/KAE-kae2/
cp -a /tmp/KAE/scripts/{buildScript,patches,kae-version.sh} \
  software/Middleware/envoy/third_party/KAE-kae2/scripts/
# 更新 optimized.sh 的 KAE_VENDOR_REF 与本文件的提交号、校验值
git -C /tmp/KAE rev-parse HEAD
```

更新后重新执行上面的复核命令，并同步 `scripts/builders/optimized.sh` 顶部的
`KAE_VENDOR_REF`。
