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
`optimized` 入口位于 `scripts/builders/optimized.sh`，目前只执行 **KAE
（Kunpeng Accelerator Engine）能力探针**、把运行器实际暴露的 UACCE 设备、
内核模块和用户态 engine 包写入 `${RESULTS_DIR}/kae_probe.txt`，随后返回 30
明确失败，不会退回基础版。

探针之所以还不是可直接运行的加速版：Envoy 1.38.6 官方 aarch64 Release 是
静态链接 BoringSSL 的二进制，没有任何运行时加载加速 engine 的开关，因此
“宿主机装好 KAE 再启动 Envoy”不会改变被测路径。KAE 目前只有两条编译期路径：
BoringSSL 需要打源码补丁、把 RSA 私钥运算转到 `kae_bssl`（Envoy 必须从源码
重编），OpenSSL 只支持 1.1.1x/3.0.x 而 Envoy 的 OpenSSL 构建自带 3.5.7。
探针通过后再决定采用哪条路径，在此之前不把 `optimized` 描述成可用流程。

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
`optimized` 只跑 KAE 能力探针，构建阶段随后返回 30，不会退回 `base`。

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

## 调优版（optimized）：KAE 能力探针

`optimized` 目前不产出加速后的性能数据，只回答两个前置问题：aarch64 运行器
是否真的具备 KAE 加速能力，以及现有 KAE engine 与容器设备访问是否可用。构建
阶段按下面的顺序执行，宿主侧命令以普通用户只读运行，不安装软件、不改内核
参数；容器侧只用 `docker run --rm` 做一次性的访问探测，不创建任务容器：

```bash
# 1. 架构闸门：KAE 只适用于 aarch64
[[ "${EXPECTED_ARCH}" == aarch64 ]] || return 30

# 2. 采集 KAE/UACCE 能力（完整输出写入 ${RESULTS_DIR}/kae_probe.txt）
ls -l /sys/class/uacce/                     # hisi_hpre-*/hisi_sec2-*/hisi_zip-*
cat /sys/class/uacce/hisi_*/attrs/available_instances
ls -l /dev/hisi_* /dev/uacce*
lsmod | grep -E '^(uacce|hisi_)'
grep -iE 'hisilicon|hisi_' /proc/crypto
rpm -qa | grep -iE 'kae|uadk'
ldconfig -p | grep -iE 'kae|uadk'
docker info --format 'server={{.ServerVersion}} runtimes={{range $k, $v := .Runtimes}}{{$k}} {{end}}'

# 3. 验证 KAE engine 能否真加载，并对比软/硬算 RSA 速率
ls -l /usr/local/lib/engines-3.0/
OPENSSL_CONF=<{engine_id=kae; dynamic_path=/usr/local/lib/engines-3.0/kae.so}> openssl engine -t -c kae
OPENSSL_CONF=... openssl speed -seconds 1 -engine kae rsa2048
openssl speed -seconds 1 rsa2048

# 4. 验证任务容器能否访问加速设备（节点默认 0600 root:root）
docker run --rm --network=none --entrypoint bash "${ENVOY_CONTAINER_IMAGE}" -c 'ls -l /dev/hisi_*'
docker run --rm --network=none --device=/dev/hisi_hpre-2 --entrypoint bash "${ENVOY_CONTAINER_IMAGE}" \
  -c '[ -r /dev/hisi_hpre-2 ] && echo ROOT_READABLE || echo ROOT_NOT_READABLE'
docker run --rm --network=none --device=/dev/hisi_hpre-2 --user "$(id -u):$(id -g)" \
  --entrypoint bash "${ENVOY_CONTAINER_IMAGE}" \
  -c '[ -r /dev/hisi_hpre-2 ] && echo USER_READABLE || echo USER_NOT_READABLE'
```

探针在 `${RESULTS_DIR}/kae_probe.txt` 先写 `key=value` 事实（`kernel`、
`cpu_model`、`uacce_devices`、`device_nodes`、`kae_rpms`、`kae_libraries`、
`openssl`、`kae_engine`、`container_access`、`kae_hardware`），再写各条命令的
原始输出和 `dmesg` 线索。判定规则：

- `kae_hardware`：`/sys/class/uacce/hisi_*` 与 `/dev/hisi_*`（或 `/dev/uacce*`）
  同时存在才算 `present`；只有 sysfs 条目算 `uacce-only`；都没有则 `absent`。
- `kae_engine`：`/usr/local/lib/engines-3.0/kae.so` 存在且 `openssl engine -t -c
  kae` 退出 0 才算 `loaded`，否则 `failed`/`missing`。
- `container_access`：容器内 `--user <runner uid>` 可读为 `user-readable`，只有
  root 可读为 `root-only`，设备节点不可读为 `not-readable`。

### 本轮实测（Blue aarch64，run `47076525885` / `47095671179` / `47096297678`，2026-12-03）

| 项 | 实测值 |
|---|---|
| 主机 | Kunpeng 950、openEuler 24.03 LTS-SP3、kernel 6.6.0-132 |
| UACCE 设备 | 6 个：`hisi_hpre-2/3`、`hisi_sec2-0/1`、`hisi_zip-4/5` |
| 设备节点 | 7 个，均为 `crw------- root root`（`/dev/hisi_hpre-*`、`hisi_sec2-*`、`hisi_zip-*`、`hisi_soc_cache_mgmt`） |
| 内核模块 | `uacce`、`hisi_qm`、`hisi_hpre`、`hisi_sec2`、`hisi_zip` 均已加载；`hisi_trng` 未加载 |
| 内核 crypto | `/proc/crypto` 已注册 `hisi_sec_gcm(aes)`、`hisi_sec_authenc(...)` 等驱动 |
| KAE 软件包 | `kae-openssl-2.2.0`、`kae-driver-2.2.0`、`kae-zip-2.2.0` |
| 系统 OpenSSL | 3.0.12（KAE 3.0.x engine 路径 `/usr/local/lib/engines-3.0/`） |
| KAE engine | `/usr/local/lib/engines-3.0/kae.so -> kae.so.2.2.0`（600 KB）存在、可被找到，但加载失败：依赖的 `libwd_crypto.so.2`（UADK）不在动态库搜索路径里，`ldconfig -p` 也没有 kae/uadk 条目 |
| 硬件卸载 | `openssl speed -engine kae rsa2048` 与软算同值（约 1120 sign/s、43.8k verify/s），说明 engine 未接管，RSA 仍走软件 |
| 容器设备访问 | 加 `--device=/dev/hisi_hpre-2` 后容器内 root 可读（`ROOT_READABLE`），`--user <runner uid>` 不可读（`USER_NOT_READABLE`） |
| 判定 | `kae_hardware=present`、`kae_engine=failed`、`container_access=root-only` |

这一轮只跑到能力采集；engine 加载、软/硬算对比和容器设备访问由第二轮探针
补齐。注意设备节点是 `0600 root:root`，当前用例以 `--user $(id -u):$(id -g)`
启动容器，**即使加上 `--device` 也读不到节点**，这是后续实现必须先解决的
契约问题（要么容器内以 root 运行 Envoy，要么宿主侧调整节点属组）。

三轮探针合起来说明：**这台 Runner 的 KAE 硬件、内核驱动和 KAE 软件包都在，
但当前 Envoy 用例吃不到**。阻塞点按顺序是：

1. **engine 不可用**：`kae.so` 依赖的 UADK `libwd_crypto.so.2` 不在动态库路径，
   `openssl engine -t -c kae` 直接失败，RSA 速率与软算一致；
2. **容器读不到设备**：加速节点 `0600 root:root`，用例固定以 runner uid 运行；
3. **Envoy 加密栈不匹配**：官方 Release 静态链接 BoringSSL，无运行时 engine
   开关；KAE 支持的是 OpenSSL ≤3.0.x，而 Envoy 的 OpenSSL 构建自带 3.5.7，
   要吃 KAE 必须用系统 OpenSSL 3.0.12 从源码重编 Envoy。

因此本用例不把 `optimized` 描述成可用流程：继续推进需要同时改容器权限契约
（root 运行或宿主侧放通设备）和构建拓扑（容器内 bazel 重编 Envoy），并补齐
UADK 依赖或安装方式。

无论探针结果如何，构建阶段都以 **30** 结束并记录原因，因此：

- 不会写 `build_variant.json`，不会进入 `start`/`test`，也不会退回 `base`；
- 探针记录随本次 run 的结果目录归档，可用于判断下一步是补宿主设备还是放弃
  该优化方向；
- 仓库当前没有 Envoy 可用的 KAE 编译期实现，`test`/`stop` 仍只服务 `base`。

触发方式（只跑 aarch64 optimized，不跑 base）：

```bash
gh workflow run performance-test-blue.yml \
  --ref adapt-envoy-1.38.6-optimized \
  -f software=envoy -f version=1.38.6 \
  -f architecture=aarch64 -f variant=optimized \
  -f update_baseline=false
```

## 已知限制

- 需要 Docker daemon；无 daemon 时构建/启动阶段直接失败，不会回退到宿主机
  直跑。
- 当前每个场景只有一次 20 秒 k6 测量，没有 1 次预热 + 至少 5 次有效采样，
  因此不能给出 benchstat 置信区间；容器规格对比使用同一 runner 的成对数据，
  不把单次结果解释为统计显著差异。
- `optimized` 目前只跑 KAE 能力探针，随后以 30 结束，不产出加速性能数据，也
  不会退回基础版；能否推进取决于探针结果与后续源码重编方案。
- KAE 与 Envoy 的加密栈不直接对齐：Envoy 静态链接 BoringSSL，KAE 对 BoringSSL
  只覆盖 RSA 私钥运算且需打源码补丁；KAE 支持的 OpenSSL 上限是 3.0.x，而
  Envoy 的 OpenSSL 构建自带 3.5.7。
- 本次正式证据覆盖 aarch64 和 x86_64 两个 Blue；两个架构的绝对数值不能直接
  混用，报告按架构分别归档。
- k6 在宿主机运行且未绑定 CPU，p95 可能比容器内客户端更高；这是
  “客户端与 Envoy 不抢 4 CPU”换来的吞吐提升的代价。
- 测试使用本次任务生成的自签名证书，k6 明确跳过 TLS 校验；这不是生产 TLS
  配置的评测。
- Envoy 进程由 `docker exec -d` 启动，异常退出依赖就绪探测和 k6 失败上报，
  不保留宿主机 PID 文件。
