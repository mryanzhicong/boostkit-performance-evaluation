# Apache Tomcat 11.0.29 单机 HTTP 性能测试

本用例在 x86_64、aarch64 上使用同一份 Apache Tomcat 11.0.29 官方 Core 包。在本次任务的 openEuler 24.03 LTS SP4 私有容器内安装 Tomcat、编译测试 Servlet 并运行 ApacheBench。客户端通过容器内回环地址访问 Servlet，两者共享容器可用的 CPU 和内存。

独立入口为 `tomcat_test.sh`。Framework 按 `case.yaml` 调用构建分流与阶段脚本。`base` 安装官方原版，`optimized` 入口目前返回错误。

## 软件与测试工具

| 项目 | 来源与版本 | 位置 |
|---|---|---|
| Apache Tomcat | [官方 Core 包 11.0.29](https://dlcdn.apache.org/tomcat/tomcat-11/v11.0.29/bin/apache-tomcat-11.0.29.tar.gz) | 优先读取 `/home/runner/software/tomcat/apache-tomcat-11.0.29.tar.gz`，在 `${PERF_WORK_DIR}/apache-tomcat-11.0.29` 展开 |
| OpenJDK、ApacheBench | openEuler 软件源的 `java-17-openjdk-devel`、`httpd-tools`，实际 RPM 版本随结果保存 | 任务容器内 |
| 测试 Servlet | 本目录的 `scripts/PayloadServlet.java` | Tomcat 的 `webapps/benchmark/WEB-INF/classes` |
| 容器镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<架构>.tar.xz` |

## 构建与容器

Tomcat 本地包缺失时先下载 Apache CDN 上的 Core 包，再尝试 [Apache Archives](https://archive.apache.org/dist/tomcat/tomcat-11/v11.0.29/bin/apache-tomcat-11.0.29.tar.gz)。镜像缺失时下载官方目录下 `${EXPECTED_ARCH}/openEuler-docker.${EXPECTED_ARCH}.tar.xz`。下载用 `curl -fsSL --retry 2 --retry-max-time 120 --connect-timeout 15 --max-time 300 --output "${DEST}.part" "${URL}"`，成功后用 `mv -- "${DEST}.part" "${DEST}"` 发布到任务目录。`URL` 为所选归档地址，`DEST` 为任务目录内的归档路径。设置 `PERF_PROXY` 时给该命令加 `--proxy "${PERF_PROXY}"`。可用 `TOMCAT_PACKAGE_DIR`、`TOMCAT_IMAGE_DIR` 覆盖本地查找目录。

Tomcat Core 包使用 [官方 SHA-512](https://downloads.apache.org/tomcat/tomcat-11/v11.0.29/bin/apache-tomcat-11.0.29.tar.gz.sha512) 校验，固定值为 `be277ce58876a584653f980fd695c82e6708029f05fc7ad9fcfbdcede3836ae6ffa4f858eac26de6ff938f130f31158be8a54b5f546393ea1ad5da0cd202873c`。x86_64 镜像 SHA-256 为 `4ef566402b9da32bf156b18bfc95f8ac14eb956bc940237fcc9d46aaf4955c34`，aarch64 为 `d503890430ad45e5c1b405e0ae988b5650dd717d5916c40e79d83de5e7478da0`。先用 `printf '%s  %s\n' "${SHA}" "${ARCHIVE}" | sha512sum -c --status` 校验 Tomcat 包，镜像校验改用对应 SHA-256 和 `sha256sum -c --status`。`SHA` 和 `ARCHIVE` 分别为当前校验值和实际归档路径。

`build` 创建容器，`start`、`test` 复用记录在 `${PERF_WORK_DIR}/tomcat.cid` 的容器。创建前检查 Docker daemon、宿主架构及同名容器。容器使用 bridge 网络及默认资源设置，工作和结果目录以原路径挂载，普通命令使用 Runner UID/GID。命令中的 `CASE_DIR` 为本用例目录，`IMAGE_ARCHIVE` 为校验后的镜像归档。Framework 提供运行 ID、架构和目录变量。以下为直连时的容器命令。

```bash
mkdir -p "${PERF_WORK_DIR}/home" "${PERF_WORK_DIR}/tmp" "${RESULTS_DIR}"
loaded=$(docker load --input "${IMAGE_ARCHIVE}")
ref=$(sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' <<< "${loaded}")
image=$(docker image inspect --format '{{.Id}}' "${ref}")
docker image inspect --format '{{.Architecture}}' "${image}"

docker create --name "boostkit-tomcat-${EXPECTED_ARCH}-${PERF_RUN_ID}" \
  --cidfile "${PERF_WORK_DIR}/tomcat.cid" --label "boostkit.tomcat.run-id=${PERF_RUN_ID}" \
  --network bridge --init --user "$(id -u):$(id -g)" \
  --env "HOME=${PERF_WORK_DIR}/home" --env "TMPDIR=${PERF_WORK_DIR}/tmp" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  "${image}" sleep infinity
cid=$(cat "${PERF_WORK_DIR}/tomcat.cid")
docker start "${cid}"
docker exec "${cid}" cat /etc/os-release
```

脚本核对镜像的 `amd64` 或 `arm64` 与目标架构对应，并检查容器内发行版为 openEuler 24.03 LTS SP4。设置代理时，安装命令在 `dnf -y` 后加 `--setopt=proxy="${PERF_PROXY}"`。此时若 `TOMCAT_CA_DIR`（默认 `/home/runner/software/anchors`）存在，创建时加 `--mount "type=bind,source=${TOMCAT_CA_DIR},target=/etc/pki/ca-trust/source/anchors,readonly"`，启动后执行 `docker exec --user 0 "${cid}" update-ca-trust extract`。系统依赖由容器 root 安装，Servlet 由 Runner UID/GID 编译。基础版的命令如下。

```bash
set -o pipefail
home="${PERF_WORK_DIR}/apache-tomcat-11.0.29"
docker exec --user 0 -e HOME=/root -e TMPDIR=/tmp "${cid}" \
  dnf -y install java-17-openjdk-devel httpd-tools curl tar gzip 2>&1 | tee "${RESULTS_DIR}/build.log"
docker exec "${cid}" tar --no-same-owner -xzf "${PERF_WORK_DIR}/apache-tomcat-11.0.29.tar.gz" -C "${PERF_WORK_DIR}"
cp -- "${CASE_DIR}/scripts/PayloadServlet.java" "${PERF_WORK_DIR}/PayloadServlet.java"
docker exec "${cid}" mkdir -p "${home}/webapps/benchmark/WEB-INF/classes"
docker exec "${cid}" javac --release 17 -cp "${home}/lib/servlet-api.jar" \
  -d "${home}/webapps/benchmark/WEB-INF/classes" "${PERF_WORK_DIR}/PayloadServlet.java" 2>&1 | tee -a "${RESULTS_DIR}/build.log"
docker exec "${cid}" sed -i \
  's/<Connector port="8080" protocol="HTTP\/1.1"/<Connector address="127.0.0.1" port="8080" protocol="HTTP\/1.1"/' \
  "${home}/conf/server.xml"
docker exec "${cid}" "${home}/bin/version.sh"
```

实际版本从 `Server version` 读取并写入 `PERF_ACTUAL_VERSION_FILE`。构建阶段运行 `ab -V`，并以 `rpm -q --qf '%{NAME} %{VERSION}-%{RELEASE}\n' java-17-openjdk-headless httpd-tools` 记录 JDK 和客户端的 RPM 版本。

## 数据准备与测试

Servlet 返回字符串 `0123456789abcdef` 重复 64 次，共 1024 字节。构建时生成字节相同的探测文件，并保存 SHA-256。启动和测试均使用原容器 ID，核对容器正在运行、名称与任务标签匹配。启动后最多探测 60 次，间隔 1 秒，每次超时 2 秒。收到 HTTP 200 且响应与探测文件相同时继续测试。

```bash
url=http://127.0.0.1:8080/benchmark/payload
printf '0123456789abcdef%.0s' {1..64} > "${PERF_WORK_DIR}/payload.bin"
docker exec -e "CATALINA_PID=${PERF_WORK_DIR}/catalina.pid" "${cid}" "${home}/bin/catalina.sh" start
code=$(docker exec "${cid}" curl --noproxy '*' --silent --fail --max-time 2 \
  -o "${PERF_WORK_DIR}/probe.bin" -w '%{http_code}' "${url}")
[[ "${code}" == 200 ]] && cmp -s "${PERF_WORK_DIR}/probe.bin" "${PERF_WORK_DIR}/payload.bin"
```

正式测试按并发 1、32 依次执行。每档预热 2,000 请求，测量 20,000 请求。ApacheBench 使用 HTTP/1.0 GET 和 Keep-Alive，每次 socket 超时 10 秒，每轮总超时 120 秒。四轮上限共 8 分钟，另计安装和启动。

```bash
set -o pipefail
mkdir -p "${RESULTS_DIR}/ab"
for concurrency in 1 32; do
  docker exec "${cid}" env LC_ALL=C timeout 120s ab -k -s 10 -n 2000 -c "${concurrency}" "${url}" \
    2>&1 | tee "${RESULTS_DIR}/ab/warmup-c${concurrency}.log"
  docker exec "${cid}" env LC_ALL=C timeout 120s ab -k -s 10 -n 20000 -c "${concurrency}" "${url}" \
    2>&1 | tee "${RESULTS_DIR}/ab/formal-c${concurrency}.log"
done
python3 "${CASE_DIR}/scripts/results/parse_benchmark.py" "${RESULTS_DIR}" formal 2000 20000 \
  2> "${RESULTS_DIR}/parser.stderr.log"
```

结束后，`stop` 先核对容器名和 `boostkit.tomcat.run-id` 标签，保存 `docker logs` 和 Tomcat 的 `logs/`。容器正在运行且存在 `catalina.pid` 时，先执行 `docker exec -e "CATALINA_PID=${PERF_WORK_DIR}/catalina.pid" "${cid}" "${home}/bin/catalina.sh" stop 10 -force`，再执行 `docker stop --time 10 "${cid}"`。更新应用日志后执行 `docker rm "${cid}"`，移除该任务的 CID 文件。

### 与官方 Core 包默认部署的差异

| 差异 | 当前做法与原因 |
|---|---|
| HTTP 监听 | 将 8080 绑定至容器内 `127.0.0.1`，客户端通过回环地址访问。 |
| 测试应用 | 加载固定 1024 字节响应的 Servlet，固定两架构的请求和响应内容。 |

## 结果与报告

| 结果 | 位置 | 用途 |
|---|---|---|
| ApacheBench 原始日志 | `${RESULTS_DIR}/ab/` | 保留两档预热和测量的完整输出 |
| 结构化指标 | `${RESULTS_DIR}/benchmark.json` | 8 项指标，供 Framework 生成单架构和跨架构报告 |
| 数据与负载身份 | `benchmark.json` 的 `parameters` | 记录响应 SHA-256、并发、请求数量和依赖版本 |
| 阶段与诊断日志 | `${RESULTS_DIR}/tomcat.log`、`build.log`、`parser.stderr.log`、`tomcat-logs/` | 记录阶段、每轮进度、构建输出和服务诊断 |

每档测量从 `Requests per second` 读取吞吐量（req/s，越高越好），从延迟表读取 P50、P95、P99（ms，越低越好）。解析器校验并发、响应长度、完成数、失败数、非 2xx 和 Keep-Alive 计数。预热数据用于校验流程，测量数据进入指标报告。

## 独立执行

在仓库根目录运行，Runner 需具备 Docker 权限。

```bash
bash software/Middleware/tomcat/tomcat_test.sh \
  --version 11.0.29 --variant base \
  --results-dir /tmp/tomcat-results
```

独立入口依次执行构建、检查、测试和清理，写出 `status.json`，成功时生成 `results.json` 和 `report.md`。默认清理在 `/tmp` 创建的任务工作目录，添加 `--keep-workdir` 可保留。使用 `--smoke` 时每档预热 64 次、测量 128 次。Framework 分配的工作目录由 Framework 管理。
