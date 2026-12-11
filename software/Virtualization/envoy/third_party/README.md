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
rm -rf software/Virtualization/envoy/third_party/KAE-kae2
mkdir -p software/Virtualization/envoy/third_party/KAE-kae2/scripts
cp -a /tmp/KAE/{VERSION,LICENSE,uadk,KAEOpensslEngine} \
  software/Virtualization/envoy/third_party/KAE-kae2/
cp -a /tmp/KAE/scripts/{buildScript,patches,kae-version.sh} \
  software/Virtualization/envoy/third_party/KAE-kae2/scripts/
# 更新 optimized.sh 的 KAE_VENDOR_REF 与本文件的提交号、校验值
git -C /tmp/KAE rev-parse HEAD
```

更新后重新执行上面的复核命令，并同步 `scripts/builders/optimized.sh` 顶部的
`KAE_VENDOR_REF`。

## Bazel 依赖归档 `third_party/bazel-distdir/`

`optimized` 构建在容器内用 bazel 源码编译 Envoy。Envoy 的 WORKSPACE 在计算
repository mapping 时会触发约 114 个外部归档的下载，Blue Runner 的 `github.com`
访问会随机中断，因此每次都可能有个别归档超时（run `47262649412` 就是
`rules_shellcheck` 与 `proxy-wasm-rust-sdk` 超时）。

处理方式与 KAE 一致：**在能访问 GitHub 的机器上先把归档下载到本地，再入库**。
入库后 Runner 直接使用检出目录里的文件，不再联网取这些归档。

- 位置：脚本优先用 `${ENVOY_BAZEL_DISTDIR}`，默认是流水线机上的只读离线目录
  `${ENVOY_OFFLINE_DIR}/bazel-distdir/`（即 `/home/runner/software/envoy/bazel-distdir/`，
  存在时），否则退回仓库内 `third_party/bazel-distdir/`。把全量归档放在离线目录，
  就能在不改仓库的前提下跳过联网；目录不存在或为空时构建照常联网下载。
- **文件名必须等于归档 URL 的最后一段**（`basename(url)`），这是 bazel
  `--distdir` 的查找方式；内容再按 `repository_locations.bzl` 里的 sha256 校验。
  文件名对但哈希不符时 bazel 会忽略该文件并回退到联网下载，不会用错内容。
- 归档 URL 与 sha256 的唯一来源是 Envoy 源码里的
  `bazel/repository_locations.bzl`（`REPOSITORY_LOCATIONS_SPEC`）。
- 构建脚本检测到该目录非空时，会把它 `docker cp` 进容器并追加
  `--distdir=/opt/envoy-build/distdir`，命中且校验通过的归档不再联网。

取一个归档的示例（以 `rules_shellcheck 0.4.0` 为例）：

```bash
url="https://github.com/aignas/rules_shellcheck/archive/0.4.0.tar.gz"
name="$(basename "${url}")"          # 0.4.0.tar.gz
sha="<repository_locations.bzl 中 shellcheck 的 sha256>"
curl -fsSL --retry 5 --retry-all-errors -o "/tmp/${name}" "${url}"
echo "${sha}  /tmp/${name}" | sha256sum -c -
install -m 0644 "/tmp/${name}" "third_party/bazel-distdir/${name}"
```

当前已入库 **50 个归档**（约 33 MB）：

- 48 个小于 500 KB 的小归档（8.2 MB），覆盖小仓库的随机超时；
- 2 个实测反复超时的大文件：
  - `fd52b5754b2b268bc3a22a10f29844f206abb327.tar.gz`：`com_google_googleapis`
    （envoy_api 的 `api_repositories.bzl` 声明，8.4 MB），
  - `cargo-bazel-aarch64-unknown-linux-gnu`：rules_rust 0.69.0 的 release 资产
    （17 MB），由 rules_rust 在构建期自行下载，不在 Envoy 的
    `repository_locations.bzl` 列表里。

完整依赖集合约 1.5 GB，其余大归档仍联网下载；若再出现反复失败的归档，按上面的
方法补进来。放进去的每个文件都必须先按文件名校验 SHA-256 再提交。
