# Envoy 1.38.6 性能测试

本用例在 x86_64、aarch64 上使用 Envoy 官方 v1.38.6 Release 二进制，在
**本次任务私有的 openEuler 24.03 LTS SP4 容器**中启动 Envoy 服务；k6 压测
客户端在**宿主机**运行，通过宿主回环地址访问容器内的 Envoy，测试 HTTPS
直接响应和反向代理两个场景。

容器规格固定为 **4 CPU、8 GiB（4U8G）**：`--cpus=4`，CPU 集合与 NUMA
内存节点按当前 runner 的 affinity 和 sysfs 拓扑读取，不写死 CPU 区间；每个
NUMA 节点最低的 4 个 CPU 保留给系统进程，容器取紧随其后的 4 个 CPU（Blue
aarch64 上为 4、5、6、7），避免系统负载落在 0-3 上影响测量。
`--memory=8g`，Docker 支持 swap accounting 时追加 `--memory-swap=8g`。
容器使用 `--network=host`，服务端口由运行 ID 派生，避免与其他任务冲突。

入口脚本是 `envoy_test.sh`；Framework 通过 `case.yaml` 调用 build、start、
test、stop 四个阶段，独立入口和 Framework 使用同一批阶段函数。变体可选择
`base`、`optimized`，默认 `base`。基础版部署官方 Release 二进制；
`optimized` 变体的构建、来源与生效检查见 [README.optimize.md](README.optimize.md)。

本次正式证据分别派发 **aarch64 Blue** 和 **x86_64 Blue**；两个架构使用相同
的容器规格、负载矩阵和指标定义。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| 容器基础镜像 | openEuler 24.03 LTS SP4 官方 Docker 归档（[x86_64](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/x86_64/)、[aarch64](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/aarch64/)） | 优先读取 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`；使用同名 `.sha256sum` 校验 SHA-256 后 `docker load` |
| Envoy | [Envoy v1.38.6 Release](https://github.com/envoyproxy/envoy/releases/tag/v1.38.6) | `${PERF_WORK_DIR}/envoy-install/envoy` |
| k6 | [k6 v2.2.0 Release](https://github.com/grafana/k6/releases/tag/v2.2.0) | `${PERF_WORK_DIR}/tools/k6` |
| TLS 证书 | 本次任务在宿主机用 OpenSSL 生成的自签名证书 | `${PERF_WORK_DIR}/runtime/tls.crt`、`tls.key` |
| 结果解析 | 仓库内 `run_k6_benchmark.py`，在宿主机执行并汇总 | `${PERF_WORK_DIR}/reference/` 与 `${RESULTS_DIR}` |

## 本地依赖（离线预置）

流水线失败常发生在“取依赖”这一步：Blue runner 直连 `github.com` 会随机超时，
`releases.bazel.build` 只有 ~11–27 KB/s。因此脚本统一按**先本地、后下载**的顺序
取依赖，每一处决定都写一行 `[deps]` 日志。

**本地依赖根**：`/home/runner/software`；本组件的离线目录是 `ENVOY_OFFLINE_DIR`
（默认 `/home/runner/software/envoy/`，可用环境变量覆盖）。该目录是**只读输入**：
脚本只从里面复制，从不写入，也不会把它挂载进容器。

**查找顺序**（`scripts/builders/base.sh` 的 `copy_or_download_verified_file`，
以及 `scripts/builders/optimized.sh` 的各个暂存函数）：

1. **本地**：`${ENVOY_OFFLINE_DIR}/<文件名>` 存在且 sha256 与脚本固定值**逐字一致**
   → 直接使用，**不联网**。文件存在但摘要不符时立即以 30 失败，并打印本地路径、
   期望摘要、实际摘要；不会静默改成下载，避免误用一个坏文件。
2. **本次任务缓存**：没有本地文件时下载到 `PERF_WORK_DIR`（`build/`、`tools/` 等）
   或既有持久缓存 `ENVOY_BAZEL_CACHE_DIR`，校验后使用。
3. **上游 URL**：前两者都没有时按官方地址下载，下载后同样校验 sha256。

两条失败路径都以**退出码 30** 结束，并在日志给出应预置的**绝对路径 + 期望摘要**：

```text
[envoy] ... [deps] downloading envoy-1.38.6-linux-aarch_64 from https://... (not found at /home/runner/software/envoy/envoy-1.38.6-linux-aarch_64)
[envoy] ... ERROR: download failed: https://...
[envoy] ... [deps] put envoy-1.38.6-linux-aarch_64 into /home/runner/software/envoy/ and verify its sha256 (expected e90eff41...)
```

下表是脚本查找的**逐文件清单**，文件名必须完全一致：

| 依赖 | 本地文件名（`${ENVOY_OFFLINE_DIR}/`） | sha256 | 来源 / 说明 |
|---|---|---|---|
| Envoy x86_64 | `envoy-1.38.6-linux-x86_64` | `9b68557ccb2ef587c0374bfca75b01966ca3c6b59d96663fd7557b496e0c7ad1` | [Envoy v1.38.6 Release](https://github.com/envoyproxy/envoy/releases/tag/v1.38.6) |
| Envoy aarch64 | `envoy-1.38.6-linux-aarch_64` | `e90eff416e94eaa8b5812196d17918635e8dc0b0e12d11ef7e0fee2c0a6bdca7` | 同上 |
| k6 x86_64 | `k6-v2.2.0-linux-amd64.tar.gz` | `b5a8003c86f35f5cd5ceef1490312c48e587696c94d998cefc6d7b3b4cb1597d` | [k6 v2.2.0 Release](https://github.com/grafana/k6/releases/tag/v2.2.0) |
| k6 aarch64 | `k6-v2.2.0-linux-arm64.tar.gz` | `4ecd64cadcc792402d16293836115480419c4447c032858f564852d98f1bf54c` | 同上 |
| Envoy 源码 | `envoy-v1.38.6.tar.gz` | 需补（脚本当前做非空/≥1 MB 大小检查） | <https://github.com/envoyproxy/envoy/archive/refs/tags/v1.38.6.tar.gz> |
| Bazel 7.7.1 | `bazel-7.7.1-linux-arm64`（aarch64 的实际文件名，不是 `-aarch64`） | `71df04ec724f1b577f1f47ec9a6b81d13f39683f6c3215cacf45fdaf40b2c5c1` | 字节与 <https://releases.bazel.build/7.7.1/release/bazel-7.7.1-linux-arm64> 一致，可从 <https://repo.huaweicloud.com/bazel/7.7.1/bazel-7.7.1-linux-arm64> 快速获取 |
| bazelisk（兜底） | `bazelisk-linux-arm64` | 无固定值（按发布页核对） | 固定在 v1.25.0：<https://github.com/bazelbuild/bazelisk/releases/download/v1.25.0/bazelisk-linux-arm64> |
| KAE 源码（兜底，可选） | `KAE-kae2.tar.gz` | 无固定值（按发布页核对） | 主路径用入库的 `third_party/KAE-kae2/`；仅当该目录缺失时才查这里，再退回 <https://github.com/kunpengcompute/KAE/archive/refs/heads/kae2.tar.gz> |
| Bazel 外部仓库 | `bazel-distdir/`（目录） | 由 bazel 按 `repository_locations.bzl` 校验 | 全量约 1.5 GB，文件名必须是 `basename(url)`；目录存在时 `ENVOY_BAZEL_DISTDIR` 默认指向它，否则用仓库内的 `third_party/bazel-distdir/` |

镜像与代理证书不在本目录，但同样是“先本地、后下载”的预置输入：

- 容器镜像：`/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`
  与同名 `.sha256sum`（`ENVOY_IMAGE_ARCHIVE_DIR` 可覆盖）；缺失时下载到 `PERF_WORK_DIR`。
- 代理 CA：`/home/runner/software/anchors/`（`ENVOY_CA_ANCHORS_DIR` 可覆盖），只在
  设置 `PERF_PROXY` 时挂载进容器。

### 预置命令（流水线服务器 121.37.54.42）

```bash
sudo install -d -m0755 /home/runner/software/envoy

# 逐文件：下载 → 校验 → 落到离线目录（<file> 为上表文件名，<url> 为来源地址）
sudo curl -fL -o "/home/runner/software/envoy/<file>" "<url>"
echo "<sha256>  /home/runner/software/envoy/<file>" | sudo sha256sum -c -

# bazel-distdir 是目录：文件名必须等于 basename(url)，全量约 1.5 GB
sudo install -d -m0755 /home/runner/software/envoy/bazel-distdir
sudo curl -fL -o "/home/runner/software/envoy/bazel-distdir/$(basename "<url>")" "<url>"
```

没有固定 sha256 的条目（Envoy 源码 tarball、bazelisk、KAE 归档）预置后请把实际
sha256 补进本节，便于复现；脚本对它们做大小下限检查（Envoy 源码与 KAE ≥ 1 MB，
Bazel 二进制 ≥ 10 MB 且必须是 ELF）。

## Envoy 获取、构建与容器启动

本用例不编译 Envoy 源码，直接使用官方 Release 二进制。获取顺序固定为：

1. 公共离线目录 `/home/runner/software/envoy/`；
2. 本次任务缓存 `${PERF_WORK_DIR}`；
3. 前两者都没有时，从官方 Release URL 下载。

两个架构的资产名和脚本内固定 SHA-256 如下。离线文件、缓存和下载结果都必须
匹配对应架构的校验值，否则在构建阶段失败。

| 架构 | Envoy 资产 | Envoy SHA-256 | k6 资产 | k6 SHA-256 |
|---|---|---|---|---|
| `x86_64` | `envoy-1.38.6-linux-x86_64` | `9b68557ccb2ef587c0374bfca75b01966ca3c6b59d96663fd7557b496e0c7ad1` | `k6-v2.2.0-linux-amd64.tar.gz` | `b5a8003c86f35f5cd5ceef1490312c48e587696c94d998cefc6d7b3b4cb1597d` |
| `aarch64` | `envoy-1.38.6-linux-aarch_64` | `e90eff416e94eaa8b5812196d17918635e8dc0b0e12d11ef7e0fee2c0a6bdca7` | `k6-v2.2.0-linux-arm64.tar.gz` | `4ecd64cadcc792402d16293836115480419c4447c032858f564852d98f1bf54c` |

以下是实际命令形态。`<Envoy 文件>`、`<k6 归档>` 取上表中对应架构的值；
设置 `PERF_GITHUB_DOWNLOAD_PROXY` 时，下载地址会拼接该代理。

```bash
# 1. 获取并校验 Envoy Release 二进制
curl -fsSL --retry 3 --connect-timeout 30 \
  -o "${PERF_WORK_DIR}/envoy-install/envoy" \
  "https://github.com/envoyproxy/envoy/releases/download/v1.38.6/<Envoy 文件>"
sha256sum "${PERF_WORK_DIR}/envoy-install/envoy"
chmod 0755 "${PERF_WORK_DIR}/envoy-install/envoy"
"${PERF_WORK_DIR}/envoy-install/envoy" --version

# 2. 获取、校验并解包 k6
curl -fsSL --retry 3 --connect-timeout 30 \
  -o "${PERF_WORK_DIR}/tools/<k6 归档>" \
  "https://github.com/grafana/k6/releases/download/v2.2.0/<k6 归档>"
sha256sum "${PERF_WORK_DIR}/tools/<k6 归档>"
tar -xzf "${PERF_WORK_DIR}/tools/<k6 归档>" -C "${PERF_WORK_DIR}/tools"
install -m 0755 "${PERF_WORK_DIR}/tools/k6-v2.2.0-linux-<amd64 或 arm64>/k6" \
  "${PERF_WORK_DIR}/tools/k6"
"${PERF_WORK_DIR}/tools/k6" version

# 3. 准备 openEuler 24.03 LTS SP4 镜像
sha256sum -c "${ENVOY_IMAGE_ARCHIVE_DIR}/openEuler-docker.<arch>.tar.xz.sha256sum"
docker load -i "${ENVOY_IMAGE_ARCHIVE_DIR}/openEuler-docker.<arch>.tar.xz"
docker image inspect "${ENVOY_CONTAINER_IMAGE}" --format '{{.Id}} {{.Architecture}}'
```

### 服务启动

`start` 阶段先在 `${PERF_WORK_DIR}/runtime/` 生成三个 Envoy 配置和自签名
证书，再按下面的参数启动任务私有容器。容器内只安装运行 Envoy 和 k6 所需的
`python3`、`bash`、`libstdc++`，安装前把容器内 openEuler 仓库切换到华为
镜像源，并注释原 `meta` 元数据地址；这些修改只发生在本次容器内。

```bash
docker run --detach --name "${ENVOY_CONTAINER_NAME}" \
  --label "boostkit.envoy.run-id=${PERF_RUN_ID}" \
  --cpus=4 --cpuset-cpus="${cpu_set}" --cpuset-mems="${numa_node}" \
  --memory=8g --memory-swap=8g \
  --network=host --user "$(id -u):$(id -g)" \
  --ulimit nofile=1048576:1048576 \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount "type=bind,source=/etc/passwd,target=/etc/passwd,readonly" \
  --mount "type=bind,source=/etc/group,target=/etc/group,readonly" \
  "${ENVOY_CONTAINER_IMAGE}" sleep infinity

docker inspect --format \
  '{{.HostConfig.NanoCpus}}|{{.HostConfig.CpusetCpus}}|{{.HostConfig.CpusetMems}}|{{.HostConfig.Memory}}' \
  "${ENVOY_CONTAINER_NAME}"
```

Docker daemon 不支持 swap accounting 时不传 `--memory-swap`；8 GiB 的 cgroup
内存上限始终会写入并核对。容器名格式为
`boostkit-envoy-<arch>-<run-id>`，标签为
`boostkit.envoy.run-id=${PERF_RUN_ID}`；停止阶段只处理标签和 run ID 都匹配的
容器。

端口**由运行 ID 派生**：`select_envoy_port_base()` 对 `PERF_RUN_ID` 执行
`cksum`，在 `20000-49999` 范围内取一个 10 端口块；运行开始后把六个实际端口
写入 `${RUNTIME_DIR}/ports.env`，配置、就绪探测和 k6 都读取同一文件，不使用
固定端口。

| 进程 | 端口变量 | 用途 |
|---|---|---|
| HTTP backend | `${ENVOY_BACKEND_PORT}` | 返回固定 `200 OK` 的本地后端 |
| backend admin | `${ENVOY_BACKEND_ADMIN_PORT}` | backend 管理接口 |
| HTTPS direct | `${ENVOY_DIRECT_PORT}` | TLS 入口，直接返回 `200 OK` |
| direct admin | `${ENVOY_DIRECT_ADMIN_PORT}` | direct 管理接口 |
| HTTPS proxy | `${ENVOY_PROXY_PORT}` | TLS 入口，转发到本地 backend |
| proxy admin | `${ENVOY_PROXY_ADMIN_PORT}` | proxy 管理接口 |

三个 Envoy 进程都在容器内启动，日志写到 `${PERF_WORK_DIR}/runtime/`：

```bash
docker exec -d --user "$(id -u):$(id -g)" \
  --env "TMPDIR=${TMPDIR}" "${ENVOY_CONTAINER_NAME}" \
  bash -c "exec '${ENVOY_BIN}' \
    --config-path '${RUNTIME_DIR}/<backend|direct|proxy>.yaml' \
    --disable-hot-restart > '${RUNTIME_DIR}/<name>.log' 2>&1"

# 宿主机做 HTTPS 就绪探测，随后在同一宿主机运行 k6
curl --silent --show-error --fail --insecure "https://127.0.0.1:${ENVOY_DIRECT_PORT}/"
curl --silent --show-error --fail --insecure "https://127.0.0.1:${ENVOY_PROXY_PORT}/"
```

- **宿主职责边界**：宿主机只负责下载/校验 Envoy 和 k6、生成自签名证书、
  准备结果目录、启动 k6 客户端和运行结果解析；不向宿主机安装 Envoy 服务，
  不在宿主机启动 Envoy 进程，不修改宿主机系统配置、信任库或软件源。k6
  只是从任务工作目录直接执行的二进制，不注册系统服务、不写系统目录；
  容器内缺运行库时只在本次容器内用 `dnf` 安装。
- **独立运行依赖 Docker**：Docker daemon 不可用时，构建/启动阶段以 30/40
  退出码失败，不会回退到宿主机直跑 Envoy。
- **与整机直跑的差异**：Envoy 在容器内，k6 在宿主机，二者不再共享同一个
  4 CPU cgroup，容器配额只限制 Envoy；容器使用 `--network=host` 共享宿主
  网络栈，因此 k6 通过 `127.0.0.1` 访问服务与直跑一致。差异主要是 Envoy
  的 4 CPU、8 GiB 配额、容器内固定的 nofile 上限，以及宿主机 k6 未绑核带来
  的调度抖动。

## 数据与运行顺序

测试不需要外部数据集。以下命令按顺序执行；两个架构使用同一套参数。所有
端口从 `${RUNTIME_DIR}/ports.env` 读取，不能写成固定数字。

1. **准备镜像和 Release 资产**：校验 SHA-256、`docker load` 镜像，确认
   `${ENVOY_BIN}`、`${K6_BIN}` 可执行，并写入 `actual-version.txt`。

```bash
sha256sum -c "${ENVOY_IMAGE_ARCHIVE_DIR}/openEuler-docker.<arch>.tar.xz.sha256sum"
docker load -i "${ENVOY_IMAGE_ARCHIVE_DIR}/openEuler-docker.<arch>.tar.xz"
"${ENVOY_BIN}" --version
"${K6_BIN}" version
```

2. **启动容器和服务**：按 4U8G 参数创建容器，生成 `ports.env`，启动
   backend/direct/proxy 三个 Envoy，并等待两个 HTTPS 入口就绪。

```bash
docker run --detach --name "${ENVOY_CONTAINER_NAME}" \
  --label "boostkit.envoy.run-id=${PERF_RUN_ID}" \
  --cpus=4 --cpuset-cpus="${cpu_set}" --cpuset-mems="${numa_node}" \
  --memory=8g --network=host --user "$(id -u):$(id -g)" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  "${ENVOY_CONTAINER_IMAGE}" sleep infinity
bash -c 'source "${RUNTIME_DIR}/ports.env"; curl --fail --insecure \
  "https://127.0.0.1:${ENVOY_DIRECT_PORT}/"'
bash -c 'source "${RUNTIME_DIR}/ports.env"; curl --fail --insecure \
  "https://127.0.0.1:${ENVOY_PROXY_PORT}/"'
```

3. **在宿主机运行 k6 负载**：执行 `run_k6_benchmark.py`，依次测量 direct 和
   proxy；每个场景 30 个虚拟用户、持续 20 秒，关闭连接复用，TLS 校验跳过。
   k6 通过宿主回环地址访问 `--network=host` 容器暴露的端口。

```bash
SOFTWARE_VERSION="${SOFTWARE_VERSION}" \
EXPECTED_ARCH="${EXPECTED_ARCH}" \
PERF_VARIANT=base TMPDIR="${TMPDIR}" \
python3 software/Middleware/envoy/scripts/results/run_k6_benchmark.py \
  --k6 "${K6_BIN}" \
  --direct-url "https://127.0.0.1:${ENVOY_DIRECT_PORT}/" \
  --reverse-url "https://127.0.0.1:${ENVOY_PROXY_PORT}/" \
  --output "${RESULTS_DIR}/benchmark_envoy.json" \
  --raw-output "${RESULTS_DIR}/benchmark_envoy_raw.log"
```

4. **停止和清理**：按标签停止并删除本任务容器，复制三个 Envoy 日志到结果
   目录，再清理本次私有运行配置。

```bash
docker stop --time 30 "${ENVOY_CONTAINER_NAME}"
docker rm "${ENVOY_CONTAINER_NAME}"
cp "${PERF_WORK_DIR}/runtime/backend.log" "${RESULTS_DIR}/envoy-backend.log"
cp "${PERF_WORK_DIR}/runtime/direct.log" "${RESULTS_DIR}/envoy-direct.log"
cp "${PERF_WORK_DIR}/runtime/proxy.log" "${RESULTS_DIR}/envoy-proxy.log"
rm -rf "${RUNTIME_DIR}"
```

5. **校验规范化输出**：`run_k6_benchmark.py` 已检查两个场景都有正吞吐且
   `http_req_failed.rate` 为零；这里只确认 JSON 可解析、原始日志非空，报告由
   Framework 在 finalize 阶段生成。

```bash
python3 -m json.tool "${RESULTS_DIR}/benchmark_envoy.json" >/dev/null
test -s "${RESULTS_DIR}/benchmark_envoy_raw.log"
```

| 场景 | 目标地址 | VUs | 时长 | 连接复用 |
|---|---|---:|---:|---|
| `direct_response` | `https://127.0.0.1:${ENVOY_DIRECT_PORT}/` | 30 | 20 s | 关闭 |
| `reverse_proxy` | `https://127.0.0.1:${ENVOY_PROXY_PORT}/` | 30 | 20 s | 关闭 |

两个架构使用相同矩阵。当前用例对每个场景执行一次 20 秒测量，没有预热轮次
和多轮重复采样，因此结果用于同一 runner 上的容器规格对比，不用于计算
benchstat 置信区间；该限制在「已知限制」中明确写出。

## 指标与产物

每个场景从 k6 官方 summary JSON 取四项指标，两个场景合计 **8 项**（单架构
报告 8 项；跨架构只配对名称和参数都相同的这 8 项）。报告按场景分组，分组名
分别为 `HTTPS direct response` 和 `HTTPS reverse proxy`。

| 指标 | 来源 | 单位 | 方向 |
|---|---|---|---|
| `direct_response :: http_reqs.count` | `direct_response` 的 k6 `http_reqs.count` | requests | 越大越好 |
| `direct_response :: http_reqs.rate` | 同上 summary 的 `http_reqs.rate` | requests/s | 越大越好 |
| `direct_response :: http_req_duration.avg` | 同上 summary 的 `http_req_duration.avg` | ms | 越小越好 |
| `direct_response :: http_req_duration.p(95)` | 同上 summary 的 `http_req_duration.p(95)` | ms | 越小越好 |
| `reverse_proxy :: http_reqs.count` | `reverse_proxy` 的 k6 `http_reqs.count` | requests | 越大越好 |
| `reverse_proxy :: http_reqs.rate` | 同上 summary 的 `http_reqs.rate` | requests/s | 越大越好 |
| `reverse_proxy :: http_req_duration.avg` | 同上 summary 的 `http_req_duration.avg` | ms | 越小越好 |
| `reverse_proxy :: http_req_duration.p(95)` | 同上 summary 的 `http_req_duration.p(95)` | ms | 越小越好 |

指标名、单位和方向与 `case.yaml` 的 `metrics` 一致；`case.yaml` 通过
`benchmark_envoy.json` 的 `results` 集合读取，不在这里重新定义。

| 产物 | 内容 |
|---|---|
| `benchmark_envoy_raw.log` | 两个场景的完整 k6 控制台输出，测试失败时保留 |
| `benchmark_direct_response_summary.json` | direct 场景的 k6 原始 summary |
| `benchmark_reverse_proxy_summary.json` | proxy 场景的 k6 原始 summary |
| `benchmark_envoy.json` | 规范化后的 8 项指标，供 Framework 生成报告 |
| `build_variant.json` | `base` 变体和 Envoy/k6 实际版本 |
| `status.json` | 阶段、退出码和 cleanup 状态 |
| `report.md` | Framework 生成的单架构性能报告 |

解析器严格要求：summary 缺失、指标字段缺失、吞吐不为正、或
`http_req_failed.rate` 非零都会失败；缺样本/多样本不会补零，也不会静默降级。
停止阶段即使清理失败也会先执行删除和日志保留，再由 `status.json` 标记
`cleanup_status`。

## 独立运行

需要可访问的 Docker daemon：

```bash
bash software/Middleware/envoy/envoy_test.sh \
  --version 1.38.6 \
  --variant base \
  --results-dir /home/runner/envoy-results/1.38.6
```

工作目录默认位于 `/home/runner/boostkit-perf/envoy/local-<运行 ID>`，正常
结束后清理，结果目录保留；加 `--keep-workdir` 可保留工作目录排查问题。
`--variant optimized` 的构建来源与生效检查见 [README.optimize.md](README.optimize.md)。

入口内部实际展开的关键命令如下（与 Framework 阶段相同）：

```bash
# 1. 下载/校验 Release 资产
sha256sum "${PERF_WORK_DIR}/envoy-install/envoy"
"${ENVOY_BIN}" --version

# 2. 创建 4U8G 容器
docker run --detach --name "${ENVOY_CONTAINER_NAME}" \
  --label "boostkit.envoy.run-id=${PERF_RUN_ID}" \
  --cpus=4 --cpuset-cpus="${cpu_set}" --cpuset-mems="${numa_node}" \
  --memory=8g --network=host --user "$(id -u):$(id -g)" \
  "${ENVOY_CONTAINER_IMAGE}" sleep infinity

# 3. 宿主机执行 k6 驱动
python3 software/Middleware/envoy/scripts/results/run_k6_benchmark.py \
  --k6 "${K6_BIN}" \
  --direct-url "https://127.0.0.1:${ENVOY_DIRECT_PORT}/" \
  --reverse-url "https://127.0.0.1:${ENVOY_PROXY_PORT}/" \
  --output "${RESULTS_DIR}/benchmark_envoy.json" \
  --raw-output "${RESULTS_DIR}/benchmark_envoy_raw.log"

# 4. 校验输出并清理
python3 -m json.tool "${RESULTS_DIR}/benchmark_envoy.json" >/dev/null
test -s "${RESULTS_DIR}/benchmark_envoy_raw.log"
docker rm --force "${ENVOY_CONTAINER_NAME}"
```

## 已知限制

- 需要 Docker daemon；无 daemon 时构建/启动阶段直接失败，不会回退到宿主机
  直跑。
- 当前每个场景只有一次 20 秒 k6 测量，没有 1 次预热 + 至少 5 次有效采样，
  因此不能给出 benchstat 置信区间；容器规格对比使用同一 runner 的成对数据，
  不把单次结果解释为统计显著差异。
- `optimized` 仅支持 aarch64 且需要 KAE 设备；说明见 [README.optimize.md](README.optimize.md)。
- 本次正式证据覆盖 aarch64 和 x86_64 两个 Blue；两个架构的绝对数值不能直接
  混用，报告按架构分别归档。
- k6 在宿主机运行且未绑定 CPU，p95 可能比容器内客户端更高；这是
  “客户端与 Envoy 不抢 4 CPU”换来的吞吐提升的代价。
- 测试使用本次任务生成的自签名证书，k6 明确跳过 TLS 校验；这不是生产 TLS
  配置的评测。
- Envoy 进程由 `docker exec -d` 启动，异常退出依赖就绪探测和 k6 失败上报，
  不保留宿主机 PID 文件。
