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

`scripts/builders/optimized.sh` 的 `build_envoy_optimized()` 当前依次执行下面的
步骤，全部只读，不安装软件、不改内核参数、不创建任务容器（容器探测使用
`docker run --rm` 的一次性容器）：

```bash
# 1. 架构闸门：KAE 只适用于 aarch64
[[ "${EXPECTED_ARCH}" != aarch64 ]] && return 30

# 2. 能力探针，输出写入 ${RESULTS_DIR}/kae_probe.txt
ls -l /sys/class/uacce/
ls -l /dev/hisi_* /dev/uacce*
lsmod | grep -E '^uacce|^hisi_'
ls -l /usr/local/lib/engines-3.0/
rpm -qa | grep -iE 'kae|uadk'
rpm -ql kae-openssl

# 3. engine 探针：能否加载，以及软/硬算 RSA 速率
#    UADK 库装在 /usr/local/lib 与 /usr/local/lib/uadk，但不在 ldconfig 缓存里，
#    必须显式给 LD_LIBRARY_PATH，否则 kae.so 会报 libwd_crypto.so.2 缺失。
export OPENSSL_ENGINES=/usr/local/lib/engines-3.0
export LD_LIBRARY_PATH=/usr/local/lib:/usr/local/lib/uadk
openssl engine -t -c kae
openssl speed -seconds 1 -engine kae rsa2048      # runner 身份：设备不可读，只有 353 sign/s
sudo -n env OPENSSL_ENGINES="$OPENSSL_ENGINES" LD_LIBRARY_PATH="$LD_LIBRARY_PATH" \
  openssl speed -seconds 1 -engine kae rsa2048     # root 身份：7914 sign/s
openssl speed -seconds 1 rsa2048                   # 软算基线：1120 sign/s

# 4. 容器访问探针：仓库预置的 openEuler 24.03 LTS SP4 镜像
docker run --rm --network=none --entrypoint bash "${ENVOY_CONTAINER_IMAGE}" -c 'ls -l /dev/hisi_*'
docker run --rm --network=none --device=/dev/hisi_hpre-2 --entrypoint bash "${ENVOY_CONTAINER_IMAGE}" \
  -c '[ -r /dev/hisi_hpre-2 ] && echo ROOT_READABLE || echo ROOT_NOT_READABLE'
docker run --rm --network=none --device=/dev/hisi_hpre-2 --user "$(id -u):$(id -g)" \
  --entrypoint bash "${ENVOY_CONTAINER_IMAGE}" \
  -c '[ -r /dev/hisi_hpre-2 ] && echo USER_READABLE || echo USER_NOT_READABLE'
```

`ENVOY_CONTAINER_IMAGE` 与基础版是同一个镜像引用：构建阶段调用
`prepare_envoy_container_image()`，优先使用 `/home/runner/software/openEuler-24.03-LTS-SP4/`
下的离线归档并按同名 `.sha256sum` 校验，缺失时才下载；镜像引用记录在
`${PERF_WORK_DIR}/envoy-container-image-24.03-LTS-SP4.txt`。

失败语义：探针跑完即 `return 30`，因此**不写 `build_variant.json`、不进入
`start`/`test`、不回退 `base`**；`status.json` 会记录 `failed_stage=build`、
`exit_code=30`，`stop` 与全局清理照常执行。

## 生效检查

判定键写在 `${RESULTS_DIR}/kae_probe.txt`，每项都有明确的通过条件：

| 键 | 取值 | 通过条件 |
|---|---|---|
| `kae_hardware` | `present` / `uacce-only` / `absent` | `/sys/class/uacce/hisi_*` 与 `/dev/hisi_*`（或 `/dev/uacce*`）同时存在才算 `present` |
| `kae_engine` | `loaded` / `failed` / `missing` | 设置 `OPENSSL_ENGINES` 与 `LD_LIBRARY_PATH` 后 `openssl engine -t -c kae` 退出 0 才算 `loaded` |
| `kae_ops` | `root-accelerated` / `root-denied` / `no-sudo` / `blocked` | root 下 `openssl speed -engine kae` 能跑出结果才算 `root-accelerated` |
| `container_access` | `user-readable` / `root-only` / `not-readable` | 容器内以 runner uid 可读才算 `user-readable` |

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

- 差异：构建阶段只做探针并返回 30，不部署 Envoy 二进制；不设置任何加速环境变量。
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

由此得出的阻塞点（按顺序）：

1. ~~engine 不可用~~（已解决）：缺的是 `LD_LIBRARY_PATH`，不是软件包；
2. **容器读不到设备**：加速节点 `0600 root:root`，本用例固定以 runner uid 运行
   容器，加 `--device` 也读不到；`kae_ops=root-accelerated` 说明只有 root 身份
   才能吃到硬件；
3. **Envoy 加密栈不匹配**：官方 aarch64 Release 静态链接 BoringSSL（ELF
   `DT_NEEDED` 只有 `libm/librt/libdl/libpthread/libc/ld-linux`），没有运行时
   加载 engine 的开关；KAE 对 BoringSSL 只覆盖 RSA 私钥运算且需打源码补丁，
   对 OpenSSL 只支持 ≤3.0.x，而 Envoy 的 OpenSSL 构建自带 3.5.7。

因此继续推进需要同时改动容器权限契约（容器内以 root 运行 Envoy，或宿主侧放通
设备属组）与构建拓扑（容器内用系统 OpenSSL 3.0.12 重编 Envoy），这两项都超出
“只改构建”的范围，尚未实施；本变体**不声明任何 Envoy 侧的加速比**。

## 参考

- 基础版说明与共用测试口径：[README.md](README.md)
- KAE 仓库与使用指导：[boostkit/KAE](https://gitcode.com/boostkit/KAE)
- 实测记录：run `47076525885`（能力）、`47095671179`（容器访问与首次 engine
  探测）、`47096297678`（engine 依赖定位）、`47101142149`（UADK 路径与软硬算对比），产物
  `blue-result-Middleware-envoy-1.38.6-aarch64/kae_probe.txt`
