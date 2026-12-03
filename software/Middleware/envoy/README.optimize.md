# Envoy 1.38.6 调优版（optimized）

本文件只描述 `optimized` 变体。被测版本仍是 Envoy 1.38.6，**仅适用于
aarch64**（KAE 是鲲鹏处理器内置加速单元）。与基础版唯一的差异在构建阶段：
基础版部署 Envoy 官方 Release 二进制，`optimized` 目前执行 **KAE
（Kunpeng Accelerator Engine）能力探针**并以 30 结束，**不产出加速后的性能
数据，也不回退到基础版**。

测试工具、数据、场景、预热/采样、结果解析和指标定义全部与基础版共用，见
[README.md](README.md)；本文件不重复这些内容。

## 调优输入与来源

| 项目 | 内容 |
|---|---|
| 调优目标 | 在 aarch64 上直接使能操作系统侧的 KAE 加速能力 |
| 上游仓库 | [boostkit/KAE](https://gitcode.com/boostkit/KAE)（KAE 2.x，UACCE 用户态驱动 + OpenSSL engine 形态） |
| Runner 预置软件包 | `kae-openssl-2.2.0-1.aarch64`、`kae-driver-2.2.0-1.aarch64`、`kae-zip-2.2.0-1.aarch64`（实测由 `rpm -qa` 得到） |
| 内核驱动 | `uacce`、`hisi_qm`、`hisi_hpre`、`hisi_sec2`、`hisi_zip`（实测已加载） |
| engine 路径 | `/usr/local/lib/engines-3.0/kae.so -> kae.so.2.2.0`（KAE 3.0.x engine） |
| 系统 OpenSSL | 3.0.12 |
| 本次使用的补丁 | 无。当前未应用 KAE 源码补丁，也未重编 Envoy |

来源核实方式：探针在 Runner 上执行 `rpm -qa | grep -iE 'kae|uadk'`、
`ls -l /sys/class/uacce/`、`lsmod`、`ls -l /usr/local/lib/engines-3.0/`
得到上述事实，原始输出记录在每次 run 的 `${RESULTS_DIR}/kae_probe.txt`。
KAE 仓库、软件包和内核驱动均不写入仓库，也不改动 Runner 系统配置。

## 构建（实际执行命令）

`build_envoy_optimized()` 分四段：探针（判定 KAE 是否可用）→ 门禁 → 容器内
源码重编 Envoy → 二进制校验。前两段已在上面「调优输入与来源」中说明，这里写
真正产生 Envoy 二进制的部分。

**权限边界**：KAE 设备节点是 `0600 root:root`，实测只有 root 能打开，因此
`optimized` 变体的容器以 **root** 运行，并只通过 `--device` 传入
`/dev/hisi_hpre-*`、`/dev/hisi_sec2-*`、`/dev/hisi_zip-*`。没有
`--privileged`、没有额外 capability、没有宿主机 PID/IPC 命名空间，也不修改
宿主机任何配置；`base` 变体仍然以 runner uid 运行。

```bash
# 门禁：硬件 present、engine loaded、root 下实测 root-accelerated，否则 return 30
require_kae_ready

# 1. 把 engine 与 UADK 库搬进任务工作目录（容器只见这个目录，不碰宿主）
mkdir -p "${PERF_WORK_DIR}/kae"/{lib,uadk,engines}
cp -a /usr/local/lib/libwd*.so*        "${PERF_WORK_DIR}/kae/lib/"
cp -a /usr/local/lib/uadk/*.so*        "${PERF_WORK_DIR}/kae/uadk/"
cp -a /usr/local/lib/engines-3.0/kae.so* "${PERF_WORK_DIR}/kae/engines/"

# 2. 复用基础版的镜像（离线归档 + SHA-256），创建 root + --device 的任务容器
prepare_envoy_container_image
create_envoy_container          # docker run ... --user 0:0 --device=/dev/hisi_* ...

# 3. 容器内准备工具链与源码
docker exec --user 0 "${ENVOY_CONTAINER_NAME}" dnf install -y \
  git python3 python3-devel clang lld llvm-devel gcc gcc-c++ make \
  patch unzip zip which tar xz curl libtool autoconf automake \
  cmake ninja-build libstdc++-devel glibc-devel openssl openssl-devel \
  zlib zlib-devel libcap libcap-devel
curl -fsSL -o /usr/local/bin/bazelisk \
  https://github.com/bazelbuild/bazelisk/releases/latest/download/bazelisk-linux-arm64

# 源码与 bazel 输出全部留在容器内（/opt/envoy-build），共享工作目录不接收
# root 属主的大目录，避免下一轮 runner 身份清理失败
docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c "
  mkdir -p /opt/envoy-build
  curl -fsSL -o /opt/envoy-build/envoy.tar.gz \
    https://github.com/envoyproxy/envoy/archive/refs/tags/v1.38.6.tar.gz
  tar -xzf /opt/envoy-build/envoy.tar.gz -C /opt/envoy-build"

# 4. 用容器自带的 OpenSSL 3.0.x 作为 bazel 的 @openssl，避免 Envoy 自带 3.5.7
#    （KAE 只支持 ≤3.0.x）；仓库里只有 cc_import + 头文件，不重编 OpenSSL
# BUILD 文件先由 runner 写到工作目录，再 docker cp 进容器，工作目录不留 root 文件
cat > "${PERF_WORK_DIR}/build/system-openssl.BUILD" <<'BUILD'
cc_import(name = "crypto_import", shared_library = "lib/libcrypto.so.3")
cc_library(name = "crypto", hdrs = glob(["include/openssl/**/*.h"]),
           includes = ["include"], deps = [":crypto_import"],
           visibility = ["//visibility:public"])
cc_import(name = "ssl_import", shared_library = "lib/libssl.so.3")
cc_library(name = "ssl", hdrs = glob(["include/openssl/**/*.h"]),
           includes = ["include"], deps = [":ssl_import", ":crypto"],
           visibility = ["//visibility:public"])
BUILD
docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c \
  "cp -a /usr/include/openssl /opt/envoy-build/system-openssl/include/"

# 5. 编译（失败会依次回退到 -c opt、--config=release）
docker exec --user 0 -w /opt/envoy-build/envoy-1.38.6 \
  --env USE_BAZEL_VERSION="$(cat .bazelversion)" "${ENVOY_CONTAINER_NAME}" bash -c "
    bazelisk build -c opt --config=clang --jobs=3 --local_ram_resources=6144 \
      --//bazel:openssl=True --//bazel:ssl=@openssl//:ssl \
      --override_repository=openssl=/opt/envoy-build/system-openssl \
      //source/exe:envoy-static"

# 6. 安装并把工作目录属主交还 runner 用户
docker exec --user 0 "${ENVOY_CONTAINER_NAME}" \
  install -m 0755 /opt/envoy-build/envoy-1.38.6/bazel-bin/source/exe/envoy-static "${ENVOY_BIN}"
docker exec --user 0 "${ENVOY_CONTAINER_NAME}" chown -R "$(id -u):$(id -g)" "${PERF_WORK_DIR}"
```

`ENVOY_CONTAINER_IMAGE` 与基础版是同一个镜像引用：构建阶段调用
`prepare_envoy_container_image()`，优先使用 `/home/runner/software/openEuler-24.03-LTS-SP4/`
下的离线归档并按同名 `.sha256sum` 校验，缺失时才下载；镜像引用记录在
`${PERF_WORK_DIR}/envoy-container-image-24.03-LTS-SP4.txt`。构建容器在 build
阶段创建后，`start` 阶段直接复用（`envoy_container_is_running`），不会起第二个
容器。

失败语义：任一环节失败都以 **30** 结束，**不写 `build_variant.json`、不进入
`start`/`test`、不回退 `base`**；`status.json` 记录 `failed_stage=build` 与
`exit_code=30`，`stop` 与全局清理照常执行。

## 生效检查

判定键写在 `${RESULTS_DIR}/kae_probe.txt`，每项都有明确的通过条件：

| 键 | 取值 | 通过条件 |
|---|---|---|
| `kae_hardware` | `present` / `uacce-only` / `absent` | `/sys/class/uacce/hisi_*` 与 `/dev/hisi_*`（或 `/dev/uacce*`）同时存在才算 `present` |
| `kae_engine` | `loaded` / `failed` / `missing` | 设置 `OPENSSL_ENGINES` 与 `LD_LIBRARY_PATH` 后 `openssl engine -t -c kae` 退出 0 才算 `loaded` |
| `kae_ops` | `root-accelerated` / `root-denied` / `no-sudo` / `blocked` | root 下 `openssl speed -engine kae` 能跑出结果才算 `root-accelerated` |
| `container_access` | `user-readable` / `root-only` / `not-readable` | 容器内以 runner uid 可读才算 `user-readable` |
| Envoy 链接 | `libssl.so.3` / `libcrypto.so.3` | `ldd ${ENVOY_BIN}` 必须出现系统 OpenSSL 3，证明 engine 与 Envoy 共用同一份 libcrypto；结果写入 `${RESULTS_DIR}/optimized-envoy-linkage.txt` |

“engine 文件存在”不等于“生效”：第三轮探针证明 `kae.so` 能被找到但加载失败，
且 `openssl speed -engine kae rsa2048` 与软算同值，因此判定为 `failed`。

## 运行

Framework（Blue aarch64，只跑 optimized）：

```bash
gh workflow run performance-test-blue.yml \
  --ref adapt-envoy-1.38.6-optimized \
  -f software=envoy -f version=1.38.6 \
  -f architecture=aarch64 -f variant=optimized \
  -f update_baseline=false
```

独立入口：

```bash
bash software/Middleware/envoy/envoy_test.sh \
  --version 1.38.6 \
  --variant optimized \
  --results-dir /home/runner/envoy-results/1.38.6/optimized
```

独立运行的结果目录使用 `<软件目录>/results/<版本>/optimized/<run_id>/`，与
基础版分开；`update_baseline` 必须为 `false`。

## 结果与比较口径

当前 `optimized` 不产出性能指标：探针只回答“能否加速”，不采集吞吐或时延。
后续若实现真实构建，比较口径固定为 **x86_64 optimized 与 aarch64 optimized**，
指标来源、单位、方向沿用主 README；不生成同架构 base→optimized 前后对照，也
不更新基础版 baseline。

## 与基础版的差异 / 不变项

- 差异：容器以 root 运行并传入 `--device` 的 KAE 节点；Envoy 由源码重编并动态
  链接系统 OpenSSL 3.0.x；运行期设置 `OPENSSL_CONF`/`OPENSSL_ENGINES`/
  `LD_LIBRARY_PATH`。
- 不变：测试工具 k6 2.2.0、两个 HTTPS 场景、VUs/时长/连接复用、TLS 证书
  生成方式、结果解析器、`case.yaml` 的指标定义、容器规格 4U8G。

## 已知限制（2026-12-03 四轮 Blue 实测）

| 判定 | 实测值 |
|---|---|
| `kae_hardware` | `present`：Kunpeng 950、openEuler 24.03 LTS-SP3、kernel 6.6.0-132；6 个 UACCE 设备（`hisi_hpre-2/3`、`hisi_sec2-0/1`、`hisi_zip-4/5`）、7 个 `crw------- root root` 设备节点 |
| `kae_engine` | `loaded`：`kae.so.2.2.0` 在 `/usr/local/lib/engines-3.0/`，UADK 库在 `/usr/local/lib`（`libwd*`）与 `/usr/local/lib/uadk`（`libhisi_*`），但 `ldconfig -p` 不含这些条目；设置 `LD_LIBRARY_PATH=/usr/local/lib:/usr/local/lib/uadk` 与 `OPENSSL_ENGINES=/usr/local/lib/engines-3.0` 后 engine 可用，能力列表含 RSA、DH、AES-ECB/CBC/CTR/XTS/GCM/OFB/CFB、SM4、SM3、MD5、SM2 |
| `kae_ops` | `root-accelerated`：root 下 `openssl speed -seconds 1 -engine kae rsa2048` 为 **7914 sign/s、56.6k verify/s**，软算基线为 1120 sign/s、44.2k verify/s，RSA 签名约 **7.1 倍**；runner 用户下只有 353 sign/s（设备读不到，engine 反而更慢） |
| `container_access` | `root-only`：`--device=/dev/hisi_hpre-2` 后容器内 root 可读，`--user <runner uid>` 不可读 |

未验证项：本轮 `openssl speed -evp aes-128-cbc` 没有带 `-engine kae`，两侧数值一致
（约 2.07 GB/s）**不能作为 AES 是否卸载的证据**；AES-GCM/XTS 的实际卸载效果需要
在 Envoy 重编后按真实 TLS 场景测。

四个阻塞点的处置：

1. ~~engine 不可用~~（已解决）：缺的是 `LD_LIBRARY_PATH`，不是软件包；构建时把
   `/usr/local/lib`、`/usr/local/lib/uadk`、`/usr/local/lib/engines-3.0` 搬进
   `${PERF_WORK_DIR}/kae/`，运行期用环境变量指过去。
2. ~~容器读不到设备~~（已解决，代价是权限变更）：`optimized` 容器以 root 运行，
   只加 `--device` 传 `hisi_hpre/sec2/zip` 节点，不加 `--privileged`、不加
   capability、不动宿主。
3. ~~Envoy 加密栈不匹配~~（已解决）：容器内用系统 OpenSSL 3.0.x 重编
   `envoy-static`，`ldd` 必须出现 `libssl.so.3`，这样 engine 与 Envoy 共用同一份
   libcrypto，`OPENSSL_CONF` 才能在运行时把算法交给 KAE。
4. 仍存在的风险：Envoy 的 OpenSSL 后端在其上游是实验特性；bazel 构建在 4U8G
   容器内需要数小时，且可能因工具链/依赖失败。这些只能在正式 run 里验证，本
   文件不预判结果。

加速是否真的落在 Envoy 的 TLS 上，要看正式 run 的指标与
`${RESULTS_DIR}/optimized-envoy-linkage.txt`；在拿到正式结果之前，本变体
**不声明任何加速比**。

## 参考

- 基础版说明与共用测试口径：[README.md](README.md)
- KAE 仓库与使用指导：[boostkit/KAE](https://gitcode.com/boostkit/KAE)
- 实测记录：run `47076525885`（能力）、`47095671179`（容器访问与首次 engine
  探测）、`47096297678`（engine 依赖定位）、`47101142149`（UADK 路径与软硬算对比），产物
  `blue-result-Middleware-envoy-1.38.6-aarch64/kae_probe.txt`
