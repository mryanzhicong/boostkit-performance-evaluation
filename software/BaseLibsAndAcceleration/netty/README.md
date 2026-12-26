# Netty 4.2.21.Final 单机 HTTP 性能测试

本用例在 x86_64、aarch64 上使用同一组 Netty 4.2.21.Final 官方 JAR。测试服务和 Bombardier 在同一个 openEuler 24.03 LTS SP4 私有容器内运行。服务端使用 Java NIO，客户端经容器内回环地址发送 HTTP/1.1 请求。

独立入口为 `netty_test.sh`。Framework 按 `case.yaml` 调用构建分流与阶段脚本。`base` 使用官方原版，`optimized` 入口目前返回错误。

## 软件与测试工具

| 项目 | 来源与版本 | 位置 |
|---|---|---|
| Netty | [Netty 4.2.21.Final](https://netty.io/news/2026/11/16/4-2-21-Final.html) 的八个 [Maven Central 模块](https://repo.maven.apache.org/maven2/io/netty/)，两架构共用 | 优先读取 `/home/runner/software/netty/jars/`，复制到 `${PERF_WORK_DIR}/lib` |
| OpenJDK | openEuler 软件源的 `java-17-openjdk-devel` | 任务容器内，实际 RPM 版本随结果保存 |
| Bombardier | [v2.0.2 官方 Linux 二进制](https://github.com/codesenberg/bombardier/releases/tag/v2.0.2) | 将 `bombardier-linux-amd64` 或 `bombardier-linux-arm64` 按发布文件名放在 `/home/runner/software/netty/`，运行时复制到 `${PERF_WORK_DIR}/bombardier` |
| 测试服务 | 本目录的 `scripts/NettyHttpServer.java` | 在容器内编译到 `${PERF_WORK_DIR}/classes` |
| 容器镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<架构>.tar.xz` |

两架构共用以下八个 JAR。点击文件名可直接下载，将文件原名放入 `/home/runner/software/netty/jars/` 即可。

- [netty-buffer-4.2.21.Final.jar](https://repo.maven.apache.org/maven2/io/netty/netty-buffer/4.2.21.Final/netty-buffer-4.2.21.Final.jar)
- [netty-codec-base-4.2.21.Final.jar](https://repo.maven.apache.org/maven2/io/netty/netty-codec-base/4.2.21.Final/netty-codec-base-4.2.21.Final.jar)
- [netty-codec-compression-4.2.21.Final.jar](https://repo.maven.apache.org/maven2/io/netty/netty-codec-compression/4.2.21.Final/netty-codec-compression-4.2.21.Final.jar)
- [netty-codec-http-4.2.21.Final.jar](https://repo.maven.apache.org/maven2/io/netty/netty-codec-http/4.2.21.Final/netty-codec-http-4.2.21.Final.jar)
- [netty-common-4.2.21.Final.jar](https://repo.maven.apache.org/maven2/io/netty/netty-common/4.2.21.Final/netty-common-4.2.21.Final.jar)
- [netty-handler-4.2.21.Final.jar](https://repo.maven.apache.org/maven2/io/netty/netty-handler/4.2.21.Final/netty-handler-4.2.21.Final.jar)
- [netty-resolver-4.2.21.Final.jar](https://repo.maven.apache.org/maven2/io/netty/netty-resolver/4.2.21.Final/netty-resolver-4.2.21.Final.jar)
- [netty-transport-4.2.21.Final.jar](https://repo.maven.apache.org/maven2/io/netty/netty-transport/4.2.21.Final/netty-transport-4.2.21.Final.jar)

## 构建与容器

预置目录可用 `NETTY_PACKAGE_DIR`、`NETTY_IMAGE_DIR` 覆盖。JAR 优先读取预置目录下的 `jars/`，其次读取预置目录根路径，均缺失时用上面的 Maven Central 直链下载。Bombardier 优先读取官方文件名，兼容此前已预置的 `bombardier-2.0.2-linux-<架构>`，两者均缺失时从 v2.0.2 发布页下载。缺少镜像时，从官方目录下的 `${EXPECTED_ARCH}/openEuler-docker.${EXPECTED_ARCH}.tar.xz` 下载。

下载使用 `curl -fsSL --retry 2 --retry-max-time 120 --connect-timeout 15 --max-time 300 --output "${DEST}.part" "${URL}"`，成功后将 `${DEST}.part` 改名为归档目标 `${DEST}`。JAR 按 [SHA-256 清单](scripts/netty-jars.sha256) 校验。镜像和 Bombardier 通过 `printf '%s  %s\n' "${SHA}" "${FILE}" | sha256sum -c --status` 核对对应架构的文件，校验后以 `chmod u+x` 设置 Bombardier 执行权限。

| 架构 | 镜像 SHA-256 | Bombardier SHA-256 |
|---|---|---|
| x86_64 / amd64 | `4ef566402b9da32bf156b18bfc95f8ac14eb956bc940237fcc9d46aaf4955c34` | `d3dc4a9ecec3f8bd43f8c196ad533cb4b79ca55b11fc74c3184231e00a95bc0b` |
| aarch64 / arm64 | `d503890430ad45e5c1b405e0ae988b5650dd717d5916c40e79d83de5e7478da0` | `258025ea4dc183bbe3f4ccc7772de1faf2c73700e9f81aa5b84e0c1799d7323c` |

`build` 创建容器，后续阶段从 `${PERF_WORK_DIR}/netty.cid` 读取同一个容器 ID。容器使用 bridge 网络，任务目录和结果目录按原路径挂载，普通命令使用 Runner UID/GID。两架构的容器均将 `nofile` 软硬上限设为 65,535，供 Netty 的 NIO selector 和 HTTP 连接使用。下面是直连环境的容器命令，`IMAGE_ARCHIVE` 为校验后的镜像文件。Framework 提供任务目录、架构和运行 ID。

```bash
mkdir -p "${PERF_WORK_DIR}/home" "${PERF_WORK_DIR}/tmp" "${RESULTS_DIR}"
loaded=$(docker load --input "${IMAGE_ARCHIVE}")
ref=$(sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' <<< "${loaded}")
image=$(docker image inspect --format '{{.Id}}' "${ref}")
docker image inspect --format '{{.Architecture}}' "${image}"

docker create --name "boostkit-netty-${EXPECTED_ARCH}-${PERF_RUN_ID}" \
  --cidfile "${PERF_WORK_DIR}/netty.cid" --label "boostkit.netty.run-id=${PERF_RUN_ID}" \
  --network bridge --init --user "$(id -u):$(id -g)" \
  --ulimit nofile=65535:65535 \
  --env "HOME=${PERF_WORK_DIR}/home" --env "TMPDIR=${PERF_WORK_DIR}/tmp" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  "${image}" sleep infinity
cid=$(cat "${PERF_WORK_DIR}/netty.cid")
docker start "${cid}"
docker exec "${cid}" sh -c 'printf "soft=%s hard=%s\n" "$(ulimit -Sn)" "$(ulimit -Hn)"'
docker exec "${cid}" cat /etc/os-release
```

脚本检查 Docker daemon、宿主和镜像架构、同名容器及容器内发行版。设置 `PERF_PROXY` 时，下载命令加 `--proxy "${PERF_PROXY}"`，`dnf -y` 后加 `--setopt=proxy="${PERF_PROXY}"`。此时若证书目录 `NETTY_CA_DIR`（默认 `/home/runner/software/anchors`）存在，创建容器时加 `--mount "type=bind,source=${NETTY_CA_DIR},target=/etc/pki/ca-trust/source/anchors,readonly"`，随后用 `docker exec --user 0 "${cid}" update-ca-trust extract` 更新容器信任库。

系统包以容器 root 安装，测试服务以 Runner UID/GID 编译。`CASE_DIR` 是本用例目录的绝对路径。构建后运行 `NettyHttpServer --version` 核对八个 JAR 的实际版本，并写入 `PERF_ACTUAL_VERSION_FILE`。Bombardier 的发布版本以经过 SHA-256 校验的文件为准，`--version` 的原始输出可能显示 `unspecified`。

```bash
set -o pipefail
docker exec --user 0 -e HOME=/root -e TMPDIR=/tmp "${cid}" \
  dnf -y install java-17-openjdk-devel curl 2>&1 | tee "${RESULTS_DIR}/build.log"
cp -- "${CASE_DIR}/scripts/NettyHttpServer.java" "${PERF_WORK_DIR}/NettyHttpServer.java"
docker exec "${cid}" mkdir -- "${PERF_WORK_DIR}/classes"
docker exec "${cid}" javac --release 17 -cp "${PERF_WORK_DIR}/lib/*" \
  -d "${PERF_WORK_DIR}/classes" "${PERF_WORK_DIR}/NettyHttpServer.java" 2>&1 | tee -a "${RESULTS_DIR}/build.log"
docker exec "${cid}" java -cp "${PERF_WORK_DIR}/classes:${PERF_WORK_DIR}/lib/*" NettyHttpServer --version
```

## 数据准备与测试

服务监听容器内的 `127.0.0.1:8080`。`GET /benchmark/payload` 返回字符串 `0123456789abcdef` 重复 64 次，共 1024 字节。服务使用 1 个接受连接的事件循环和 Netty 默认数量的工作事件循环，实际 JVM 可用处理器数及 NIO 工作线程数写入服务日志。

`start` 和 `test` 核对原容器的名称、任务标签及运行状态。启动最多探测 60 次，间隔 1 秒，每次超时 2 秒。收到 HTTP/1.1 200 且响应体与探测文件相同时继续，执行压测前再探测一次。若 JVM 提前退出，启动阶段立即失败，并将服务日志尾部输出到工作流。

```bash
url=http://127.0.0.1:8080/benchmark/payload
printf '0123456789abcdef%.0s' {1..64} > "${PERF_WORK_DIR}/payload.bin"
docker exec -d "${cid}" sh -c '
  printf "%s\n" "$$" > "$1/netty.pid" &&
  exec java -cp "$1/classes:$1/lib/*" NettyHttpServer > "$1/server.log" 2>&1
' netty "${PERF_WORK_DIR}"
code=$(docker exec "${cid}" curl --http1.1 --noproxy '*' --silent --fail --max-time 2 \
  -o "${PERF_WORK_DIR}/probe.bin" -w '%{http_version} %{http_code}' "${url}")
[[ "${code}" == "1.1 200" ]] && cmp -s "${PERF_WORK_DIR}/probe.bin" "${PERF_WORK_DIR}/payload.bin"
```

正式测试按并发 1、32 依次执行。每档各预热 2,000 次、测量 20,000 次。Bombardier 使用 `--http1` 和 Keep-Alive，请求超时 10 秒，每轮总超时 120 秒。

```bash
mkdir -p "${RESULTS_DIR}/bombardier"
for concurrency in 1 32; do
  docker exec "${cid}" env LC_ALL=C timeout 120s "${PERF_WORK_DIR}/bombardier" --http1 \
    -p result -o json -l -m GET -t 10s -n 2000 -c "${concurrency}" "${url}" \
    > "${RESULTS_DIR}/bombardier/warmup-c${concurrency}.json" 2> "${RESULTS_DIR}/bombardier/warmup-c${concurrency}.stderr.log"
  docker exec "${cid}" env LC_ALL=C timeout 120s "${PERF_WORK_DIR}/bombardier" --http1 \
    -p result -o json -l -m GET -t 10s -n 20000 -c "${concurrency}" "${url}" \
    > "${RESULTS_DIR}/bombardier/formal-c${concurrency}.json" 2> "${RESULTS_DIR}/bombardier/formal-c${concurrency}.stderr.log"
done
python3 "${CASE_DIR}/scripts/results/parse_benchmark.py" "${RESULTS_DIR}" formal 2000 20000 \
  2> "${RESULTS_DIR}/bombardier/parser.stderr.log"
```

`stop` 先核对容器名和 `boostkit.netty.run-id`，保存容器及服务日志。容器仍在运行且任务 PID 对应 `NettyHttpServer` 时，在容器内执行 `kill -TERM "$pid"` 并等待最多 15 秒。JVM 的关停钩子关闭监听器和事件循环。随后执行 `docker stop --time 10 "${cid}"`、`docker rm "${cid}"`，保留结果日志，移除该任务的 CID 和 PID 文件。

## 结果与报告

| 结果 | 位置 | 用途 |
|---|---|---|
| Bombardier 原始报告 | `${RESULTS_DIR}/bombardier/` | 保存两档预热和测量的 JSON、各轮 stderr 及解析器错误 |
| 结构化指标 | `${RESULTS_DIR}/benchmark.json` | 8 项指标，供 Framework 生成单架构与跨架构报告 |
| 数据与负载身份 | `benchmark.json` 的 `parameters` | 记录响应 SHA-256、并发、请求数和工具版本 |
| 阶段与诊断日志 | `${RESULTS_DIR}/netty.log`、`build.log`、`netty-logs/` | 记录阶段、每轮进度、构建输出和服务诊断 |

每档吞吐量为测量轮的 `req2xx / timeTakenSeconds`（req/s，越高越好）。P50、P95、P99 从 `latency.percentiles` 读取并由微秒换算为 ms（越低越好）。解析器核对各轮请求数、并发、协议客户端和超时，拒绝请求不完整、出现错误或非 2xx 响应的结果。预热用于验证流程，测量轮进入报告。

## 独立执行

在仓库根目录运行，Runner 需具备 Docker 权限。

```bash
bash software/Middleware/netty/netty_test.sh \
  --version 4.2.21.Final --variant base \
  --results-dir /tmp/netty-results
```

独立入口依次执行构建、就绪探测、测试和清理，写出 `status.json`，成功时生成 `results.json` 和 `report.md`。默认清理在 `/tmp` 创建的工作目录，添加 `--keep-workdir` 可保留。使用 `--smoke` 时每档预热 64 次、测量 128 次。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`47306079259-1`（结果目录时间 2026-12-04 17:58:36 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47306079259（attempt 1）
- 版本记录时间：`2026-12-04T09:52:44Z`
- 版本：请求 `4.2.21.Final` / 实际 `4.2.21.Final`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：bombardier 2.0.2
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/netty/4.2.21.Final/2026-12-04-17-58-36_47306079259-1/aarch64/normalized_result.json）

指标总数：8 项（全部列出，无截断）

#### HTTP GET c=1

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| c1/p50 | 0.038 | ms | 越小越好 |
| c1/p95 | 0.095 | ms | 越小越好 |
| c1/p99 | 0.125 | ms | 越小越好 |
| c1/throughput | 20246.388218966837 | req/s | 越大越好 |

#### HTTP GET c=32

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| c32/p50 | 0.438 | ms | 越小越好 |
| c32/p95 | 3.938 | ms | 越小越好 |
| c32/p99 | 6.295 | ms | 越小越好 |
| c32/throughput | 23225.67925580585 | req/s | 越大越好 |


### x86_64 · base 变体

- 运行：`50541000837-1`（结果目录时间 2026-12-20 08:14:34 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/50541000837（attempt 1）
- 版本记录时间：`2026-12-20T00:13:27Z`
- 版本：请求 `4.2.21.Final` / 实际 `4.2.21.Final`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.x86_64
- 测试工具：bombardier 2.0.2
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/netty/4.2.21.Final/2026-12-20-08-14-34_50541000837-1/x86_64/normalized_result.json）

指标总数：8 项（全部列出，无截断）

#### HTTP GET c=1

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| c1/p50 | 0.031 | ms | 越小越好 |
| c1/p95 | 0.05 | ms | 越小越好 |
| c1/p99 | 0.088 | ms | 越小越好 |
| c1/throughput | 26619.523065405465 | req/s | 越大越好 |

#### HTTP GET c=32

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| c32/p50 | 0.182 | ms | 越小越好 |
| c32/p95 | 3.107 | ms | 越小越好 |
| c32/p99 | 5.171 | ms | 越小越好 |
| c32/throughput | 38216.59507488217 | req/s | 越大越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

