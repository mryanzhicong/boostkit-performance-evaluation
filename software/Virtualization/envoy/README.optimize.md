# Envoy 1.38.6 调优版（optimized）

本文件只描述 `optimized` 变体。被测版本仍是 Envoy 1.38.6，**KAE 调优仅适用于
aarch64**（KAE 是鲲鹏处理器内置加速单元）。与基础版的差异在构建阶段：基础版部署
Envoy 官方 Release 二进制，aarch64 的 `optimized` 由源码重编并构建 KAE
（Kunpeng Accelerator Engine）引擎；**非 aarch64（如 x86_64）按“优化逻辑隔离”
走 stock 回退**——安装官方 Release 二进制，并在 `build_variant.json` 里标记
`optimization.tuned_paths_effective=false`，保证优化流水线在两架构都能跑完。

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
| 构建用 KAE 源码 | 随用例入库：[`third_party/KAE-kae2/`](third_party/README.md)，来源 `gitcode.com/boostkit/KAE` 分支 `kae2`、提交 `084d718c2d951837bc43568038cf3a79c0cb15b7`（v2.2.0，Apache-2.0） |
| 本次使用的补丁 | 无。当前未应用 KAE 源码补丁；uadk 构建脚本自带 7 个 uadk 补丁，由 `build_uadk.sh` 在容器内应用 |

来源核实方式：探针在 Runner 上执行 `rpm -qa | grep -iE 'kae|uadk'`、
`ls -l /sys/class/uacce/`、`lsmod`、`ls -l /usr/local/lib/engines-3.0/`
得到上述事实，原始输出记录在每次 run 的 `${RESULTS_DIR}/kae_probe.txt`。
KAE 软件包与内核驱动不写入仓库，也不改动 Runner 系统配置；只有 engine 构建所需的
源码子集随用例入库（原因与清单见 [`third_party/README.md`](third_party/README.md)）。

## 构建（实际执行命令）

分三段：宿主侧 KAE 探针（判定硬件与 engine）→ 容器内重编 KAE engine（对齐运行期
OpenSSL）→ 容器内用官方 `--config=openssl` 重编 Envoy。

**权限边界**：KAE 设备节点是 `0600 root:root`，实测只有 root 能打开，因此
`optimized` 容器的以 **root** 运行，并只通过 `--device` 传入
`/dev/hisi_hpre-*`、`/dev/hisi_sec2-*`、`/dev/hisi_zip-*`。没有
`--privileged`、没有额外 capability、没有宿主机 PID/IPC 命名空间，也不修改
宿主机任何配置；`base` 变体仍然以 runner uid 运行。

```bash
# 1. 宿主探针（见上一节），门禁：kae_hardware=present 且 kae_engine=loaded

# 2. 任务容器：root + 只传 hisi 设备，4U8G，复用基础版镜像
prepare_envoy_container_image
create_envoy_container

# 3. 容器内重编 UADK 与 KAE engine，对齐容器自带的 OpenSSL（3.5.6）
docker exec --user 0 "${ENVOY_CONTAINER_NAME}" dnf install -y \
  gcc gcc-c++ make autoconf automake libtool pkgconf-pkg-config \
  numactl-devel libcap-devel openssl openssl-devel patch tar xz curl which file
docker cp "${SCRIPT_DIR}/third_party/KAE-kae2" "${ENVOY_CONTAINER_NAME}:/opt/kae-src/KAE"
docker exec --user 0 -w /opt/kae-src/KAE "${ENVOY_CONTAINER_NAME}" \
  bash scripts/buildScript/build_uadk.sh uadk
docker exec --user 0 -w /opt/kae-src/KAE "${ENVOY_CONTAINER_NAME}" \
  bash scripts/buildScript/build_engine.sh engine3 /usr
openssl engine -t -c kae          # 期望 (kae) uadk hardware engine support [ available ]

# 4. 容器内用官方入口重编 Envoy（compat 层 dlopen 系统 OpenSSL）
# Bazel 二进制先在宿主侧取（镜像与官方 releases.bazel.build 字节一致），
# docker cp 进容器后直接调用，避免 bazelisk 在容器内静默下载 ~56 MB。
# third_party/bazel-distdir 非空时，构建会先把它 docker cp 到
# /opt/envoy-build/distdir；下面的 --distdir 让已入库的归档不再联网。
# （优先用 ENVOY_BAZEL_DISTDIR：默认离线目录的 bazel-distdir/，没有才用仓库内副本）
# --experimental_downloader_config 把 github.com 的依赖改写走 GitHub 代理。
docker exec --user 0 -w /opt/envoy-build/envoy-1.38.6 "${ENVOY_CONTAINER_NAME}" \
  bazel build --config=openssl --jobs=3 --local_ram_resources=6144 \
    --repository_cache=/opt/envoy-bazel-cache \
    --distdir=/opt/envoy-build/distdir \
    --experimental_downloader_config=/opt/envoy-build/bazel-downloader.cfg \
    //source/exe:envoy-static

# 5. 安装产物并把工作目录属主交还 runner 用户
mkdir -p "${INSTALL_DIR}"
docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c \
  "install -m 0755 /opt/envoy-build/envoy-1.38.6/bazel-bin/source/exe/envoy-static '${ENVOY_BIN}'"
docker exec --user 0 "${ENVOY_CONTAINER_NAME}" chown -R "$(id -u):$(id -g)" "${PERF_WORK_DIR}"
```

### 依赖获取（本地优先）

`optimized` 的取依赖规则与基础版一致：先查只读离线目录
`/home/runner/software/envoy/`（`ENVOY_OFFLINE_DIR`），文件存在且 sha256 与脚本
固定值一致就直接使用、不联网；没有才下载到 `PERF_WORK_DIR`（或持久 bazel cache）
并校验；两者都失败时以 **30** 结束，日志给出应预置的绝对路径和期望摘要。逐文件
清单与预置命令见 [README.md 的「本地依赖（离线预置）」](README.md#本地依赖离线预置)。

另外几项只影响**取依赖**、不改变编译产物的处理：

- **Bazel 二进制预置**：宿主侧先查 `${ENVOY_OFFLINE_DIR}/bazel-<版本>-linux-arm64`
  （aarch64 的实际文件名），命中即 `install -m0755` 到工作目录并校验 sha256；
  未命中才按 `.bazelversion` 从
  `https://repo.huaweicloud.com/bazel/<版本>/bazel-<版本>-linux-arm64`
  （`ENVOY_BAZEL_BINARY_BASE_URL` 可覆盖）下载并校验 sha256
  （7.7.1/aarch64 固定值见脚本 `ENVOY_BAZEL_BINARY_SHA256`），再 `docker cp`
  为容器内 `/usr/local/bin/bazel` 直接调用。此前由 bazelisk 在容器内下载，
  Runner 上只有 ~11–27 KB/s 且非 TTY 下**完全无输出**，会被 stall 看门狗误杀；
  bazelisk 仅作为取不到二进制的兜底路径保留（先查
  `${ENVOY_OFFLINE_DIR}/bazelisk-linux-arm64`，未命中固定从 v1.25.0 下载）。
- **GitHub 代理重写**：`--experimental_downloader_config` 生成的
  `/opt/envoy-build/bazel-downloader.cfg` 把 `github.com` / `codeload.github.com`
  改写到 `ENVOY_GITHUB_PROXY`（默认 `https://gh-proxy.test.osinfra.cn`，与
  checkout 使用的是同一个），其余主机保持 bazel 默认直连。Runner 直连
  github.com 会 `Connect timed out`，走代理实测 MB/s 级。
- `ENVOY_BAZEL_DISTDIR` 指向的目录非空时 `docker cp` 进容器并加 `--distdir`，已入库的归档不再联网；该变量默认取离线目录 `bazel-distdir/`（`${ENVOY_OFFLINE_DIR}/bazel-distdir/`，存在时），否则退回仓库内 `third_party/bazel-distdir/`，也可显式指定；
- bazel 的 **repository cache 挂载到容器外**：宿主机
  `/home/runner/boostkit-perf-cache/envoy-bazel` → 容器 `/opt/envoy-bazel-cache`。
  Runner 到 GitHub 的吞吐不稳定（实测 46 MB 的 Envoy 归档花了 20 分钟），
  一次 run 拉不完约 1.5 GB 的依赖；内容寻址缓存跨 run 累积，后续 run 从已有
  归档继续，不会每次从零开始。该目录不属于 `PERF_WORK_ROOT`，不参与
  `cleanup_environment.sh` 的清理校验；目前只有 `optimized` 容器会挂载它。
- Envoy 会声明约 1 GB 的 FIPS 工具链（`fips_clang_ppc64le` 586 MB、`fips_go_*`、
  `fips_cmake_*`），OpenSSL 构建完全用不到，但 bazel 计算 repository mapping 时会拉取。
  构建用空的本地目录 `--override_repository` 顶掉这 8 个仓库，避免在 Runner 上白等；
  `boringssl`、`boringssl_fips`、`aws_lc` 被 `//bazel:BUILD` 的 config_setting 引用，
  保持原样不动。

关键点：**必须用 `--config=openssl`**。它会同时把 `//bazel:ssl` 和
`//bazel:crypto` 指向 `compat/openssl` 兼容层、定义 `ENVOY_SSL_OPENSSL` 并关闭
http3；直接设这两个 flag 或用 `cc_import` 链接 `libssl`/`libcrypto` 会被兼容层
以 `libcrypto.so is already linked in` 直接 `exit(ELIBACC)`。兼容层在运行期用
`dlopen()` 加载系统 `libcrypto.so.3`，并要求运行期 minor ≥ 编译期 minor——容器
自带 3.5.6 满足。

失败语义：aarch64 调优路径上任一环节失败都以 **30** 结束，**不写调优
`build_variant.json`、不进入 `start`/`test`、不回退 `base`**；`stop` 与全局清理
照常执行。非 aarch64 不进入上述 KAE 路径，而是安装官方 stock 发行包并写出带
`tuned_paths_effective=false` 的 `build_variant.json`。

## 日志标注与超时（不会静默卡住）

两层超时，任何一层触发都会让阶段失败并由 `stop` 回收容器、释放 Runner：

**阶段级**（`case.yaml` 的 `execution.stage_timeouts`，框架执行）：

```yaml
stage_timeouts:
  build: 240    # 分钟；与下面的构建总预算配合，脚本预算先到
  start: 15
  test: 45
  stop: 20
```

框架在 `command-<stage>.log` 里写入：

- `[stage] build started; budget 240 minutes`
- 每 `PERF_STAGE_HEARTBEAT_SECONDS`（默认 60 秒）一行
  `[stage] build still running: elapsed=1h02m03s remaining=2h57m57s`
- 结束：`[stage] build finished: rc=0 elapsed=...`
- 超时：`::error::[TIMEOUT] stage build exceeded 240 minutes after ...`

**构建内部分段级**（`scripts/builders/optimized.sh`）：

- 每个分段打印 `>>> phase <name> started (build elapsed ...)` /
  `<<< phase <name> finished rc=... after ...`，失败时追加 `::error::phase ... failed`；
- bazel attempt 超过 **120 分钟**（`ENVOY_BAZEL_ATTEMPT_SECONDS`）、或
  超出 bootstrap 宽限期后 **15 分钟没有任何新输出**（`ENVOY_BAZEL_STALL_SECONDS`）
  时，在容器内 `pkill -9 bazel` 并 `::error::` 标注后结束这次 attempt；
- 每个 attempt 的**前 30 分钟**（`ENVOY_BAZEL_BOOTSTRAP_SECONDS`）是 bootstrap /
  取依赖阶段，bazel 在非 TTY 下这段时间可能完全不输出，因此宽限期内不按
  `ENVOY_BAZEL_STALL_SECONDS` 判卡死；
- stall 视为真卡死，不再重试；attempt 预算用完不算致命，持久化 repository
  cache 保留已下载内容，下一次 attempt 直接续跑；整个 optimized 构建超过
  **3 小时 50 分**（`ENVOY_BUILD_BUDGET_SECONDS`）直接以 30 结束；
- 每 2 分钟一行进度：`bazel attempt 1 still running: elapsed=... quiet=...s log=...MiB`。

上面四个 `ENVOY_*` 变量都可以在运行时用环境变量覆盖。

## 生效检查

判定键写在 `${RESULTS_DIR}/kae_probe.txt`，每项都有明确的通过条件：

| 键 | 取值 | 通过条件 |
|---|---|---|
| `kae_hardware` | `present` / `uacce-only` / `absent` | `/sys/class/uacce/hisi_*` 与 `/dev/hisi_*`（或 `/dev/uacce*`）同时存在才算 `present` |
| `kae_engine` | `loaded` / `failed` / `missing` | 设置 `OPENSSL_ENGINES` 与 `LD_LIBRARY_PATH` 后 `openssl engine -t -c kae` 退出 0 才算 `loaded` |
| `kae_ops` | `root-accelerated` / `root-denied` / `no-sudo` / `blocked` | root 下 `openssl speed -engine kae` 能跑出结果才算 `root-accelerated` |
| `container_access` | `user-readable` / `root-only` / `not-readable` | 容器内以 runner uid 可读才算 `user-readable` |
| Envoy flavour | `OpenSSL` | `envoy --version` 必须含 `OpenSSL`（OpenSSL 构建走 `dlopen`，`ldd` 看不到 libssl）；结果写入 `${RESULTS_DIR}/optimized-envoy-linkage.txt` |
| 运行期 Engine | `loaded` | `start` 就绪后逐个检查 Envoy 的 `/proc/<pid>/maps` 是否映射 `kae.so`，缺失即失败；结果写入 `${RESULTS_DIR}/envoy-kae-runtime-check.txt` |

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
bash software/Virtualization/envoy/envoy_test.sh \
  --version 1.38.6 \
  --variant optimized \
  --results-dir /home/runner/envoy-results/1.38.6/optimized
```

独立运行的结果目录使用 `<软件目录>/results/<版本>/optimized/<run_id>/`，与
基础版分开；`update_baseline` 必须为 `false`。

## 结果与比较口径

x86_64 的 `optimized` 运行是官方 stock 发行包（优化未生效），只能用于确认
流程可用，不能拿来与 aarch64 的 KAE 构建配对评估调优收益。指标来源、单位、方向
沿用主 README；不生成同架构 base→optimized 前后对照，也不更新基础版 baseline。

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

### 方案 D 实测（run `47261051795`，2026-12-04）

KAE 官方只预编 OpenSSL 3.0 的 engine，但它的构建脚本 `engine3 <path>` 接受任意
OpenSSL 3.x 安装路径（`configure` 只区分 1.1.1 与 3.x，`PKG_CHECK_MODULES` 只要求
`libcrypto >= 3.0`）。因此在容器内用容器自带的 **OpenSSL 3.5.6** 重编：

| 项 | 结果 |
|---|---|
| KAE 源码 | `refs/heads/kae2`，47,691,197 字节，解压到 `/opt/kae-src/KAE-kae2` |
| UADK 编译 | 16 秒 |
| engine 编译 | 40 秒（`build_engine.sh engine3 /usr`） |
| 加载 | `(kae) uadk hardware engine support [ available ]`，含 RSA/DH/AES-ECB·CBC·CTR·XTS·GCM/SM4/SM3/SM2 |
| RSA 卸载 | **sign 7692/s vs 软件 1115/s ≈ 6.9×**；encrypt 46618/s、decrypt 7636/s |
| 判定键 | `engine_openssl=3.5.6`、`container35_kae_engine=loaded`、`container35_kae_rsa=offloaded` |

对照实验：把宿主预装的 3.0 engine 直接搬进容器会因 `libnuma.so.1` 缺失而加载
失败，说明“搬宿主预编译库”不可行，必须在容器内重编。

### KAE 源码随用例入库（run `47268042176`，2026-12-04）

run `47268042176` 的 build 阶段在下载 KAE 归档时失败：第一次传输收到部分数据
（`curl: (56)`），之后连续 5 次 30 秒连接超时（`curl: (28)`），
`build_kae_engine_in_container` 以 30 结束，`finalize` 因缺 `build_variant.json`
再以 60 失败。原因是 Blue aarch64 Runner 直连网络，`github.com` 时通时断。

现在 engine 构建所需的源码子集已随用例入库（`third_party/KAE-kae2/`，
`kae2` @ `084d718c`），构建直接 `docker cp` 检出目录里的源码，不再依赖外网；
GitHub 归档仅作为目录缺失时的兜底。判定键新增：

```text
kae_source=vendored
kae_source_ref=gitcode.com/boostkit/KAE kae2 084d718c2d951837bc43568038cf3a79c0cb15b7
```

出现的 `kae_source=github-archive` 说明走了兜底路径，需要在结果里记录并复核。

### Bazel 引导下载被看门狗误杀（run `48061931622`，2026-12-08）

该 run 的 KAE 部分全部通过（`uacce_devices=6`、`kae_engine=loaded`、
`kae_ops=root-accelerated`、容器内 engine 重建 `rsa=offloaded`），但 envoy 源码
构建在 **bazel 二进制引导下载** 处失败：

```text
2026/12/08 23:38:32 Downloading https://releases.bazel.build/7.7.1/release/bazel-7.7.1-linux-arm64...
... 900 秒无任何输出 ...
::error::bazel attempt 1 wrote no output for 900s (stall limit 900s); killing it
```

原因有三层：Runner 到外网的吞吐只有 ~11–27 KB/s（同 run 里 bazelisk 6.9 MB 用了
10 分 45 秒，Enovy 源码直连一次超时）；bazelisk 在非 TTY 下下载期间**不打印任何
进度**；900 秒 stall 看门狗据此判定卡死且按设计不重试，最终 build 以 30 结束、
`finalize` 因缺 `build_variant.json` 再次失败。

现在把 Bazel 二进制改为宿主侧预置（见"构建"一节的第 4 步与"取依赖"说明），
并给每个 attempt 增加 `ENVOY_BAZEL_BOOTSTRAP_SECONDS`（默认 30 分钟）的启动宽限期，
避免同类静默阶段被误判。

### 源码构建真正的两个阻塞点（run `48205290567`，2026-12-09）

Bazel 二进制问题解决后，构建第一次跑到 bazel 真正解析阶段，暴露出两个与网络无关
的确定性缺陷（`bazel build` 一次都没编译）：

1. **stamped 目标的 workspace status 需要 git**。`envoy-static` 是
   `stamped = True`，`.bazelrc` 里
   `build --workspace_status_command="bash bazel/get_workspace_status"`，而该脚本
   在没有 `.git` 时 `git rev-parse HEAD` 直接失败：

   ```text
   ERROR: <builtin>: BazelWorkspaceStatusAction stable-status.txt failed: Failed to determine workspace status: Process exited with status 1
   fatal: not a git repository (or any of the parent directories): .git
   ```

   源码来自 tarball，天然没有 `.git`。Envoy 的脚本为此准备了 `SOURCE_VERSION`
   文件（发行版源码构建路径），现在解压后即写入 `${SOFTWARE_VERSION}`。

2. **repository mapping 重启丢目标**。日志里 `crates_universe` 出现
   `canonical reproducible form` 之后，同一 attempt 内选项被重新解析了一次，
   紧接着 bazel 报：

   ```text
   WARNING: Usage: bazel build <options> <targets>.
   Your request is correct, but requested an empty set of targets. Nothing will be built.
   ```

   最小实验表明：被 `--build_tag_filters` 过滤只会打印 `Found 0 targets`，只有
   命令行真的没有目标才会打印上面这句。现在构建前先跑一次
   `bazel fetch //source/exe:envoy-static`（`bazel-fetch` 分段）把 repository
   mapping 预热稳定，再用 `bazel query` 校验目标可解析；并且把
   `requested an empty set of targets` 归入可重试的失败类型。

## 参考

- 基础版说明与共用测试口径：[README.md](README.md)
- KAE 构建源码子集与复核方法：[third_party/README.md](third_party/README.md)
- KAE 仓库与使用指导：[boostkit/KAE](https://gitcode.com/boostkit/KAE)
- 实测记录：run `47076525885`（能力）、`47095671179`（容器访问与首次 engine
  探测）、`47096297678`（engine 依赖定位）、`47101142149`（UADK 路径与软硬算对比），产物
  `blue-result-Middleware-envoy-1.38.6-aarch64/kae_probe.txt`
