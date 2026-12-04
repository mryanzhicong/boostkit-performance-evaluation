# Apache Tomcat 11.0.29 单机 HTTP 性能测试

基础版使用 Apache 官方 Core 二进制包和 openEuler 24.03 LTS SP4 的 OpenJDK 17。在单个任务专属 Docker 容器内安装 Tomcat、编译测试 Servlet、运行服务及 ApacheBench。Tomcat 与客户端通过容器内部的 IPv4 回环连接，结果反映同机同容器负载，客户端和 JVM 共享容器可用的 CPU、内存。保留 Tomcat 默认线程池、JVM 和连接器性能配置，只把 HTTP 监听地址限制为 `127.0.0.1` 并部署测试应用。

## 输入与依赖

| 输入 | 预置路径和联网回退 |
| --- | --- |
| Tomcat Core（x86_64/aarch64 同一份，约 15 MB） | `/home/runner/software/tomcat/apache-tomcat-11.0.29.tar.gz`，缺失时依次使用 [Apache CDN](https://dlcdn.apache.org/tomcat/tomcat-11/v11.0.29/bin/apache-tomcat-11.0.29.tar.gz) 和 [Apache Archives](https://archive.apache.org/dist/tomcat/tomcat-11/v11.0.29/bin/apache-tomcat-11.0.29.tar.gz)。[官方 SHA-512](https://downloads.apache.org/tomcat/tomcat-11/v11.0.29/bin/apache-tomcat-11.0.29.tar.gz.sha512) 固定为 `be277ce58876a584653f980fd695c82e6708029f05fc7ad9fcfbdcede3836ae6ffa4f858eac26de6ff938f130f31158be8a54b5f546393ea1ad5da0cd202873c`。 |
| openEuler 官方 Docker 镜像 | `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<架构>.tar.xz`，缺失时从 [官方镜像目录](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) 对应架构子目录下载。x86_64 SHA-256 为 `4ef566402b9da32bf156b18bfc95f8ac14eb956bc940237fcc9d46aaf4955c34`，aarch64 为 `d503890430ad45e5c1b405e0ae988b5650dd717d5916c40e79d83de5e7478da0`。 |
| 系统 RPM | 容器从镜像配置的 openEuler 软件源安装 `java-17-openjdk-devel httpd-tools curl tar gzip`。OpenJDK 和 [ApacheBench](https://httpd.apache.org/docs/2.4/programs/ab.html) 的实际 RPM 版本写入结果，跨架构报告要求版本相同。 |
| 数据 | 无外部数据集。Servlet 返回 ASCII 字符串 `0123456789abcdef` 重复 64 次，共 1024 字节。构建时生成匹配的探测文件并记录 SHA-256。 |

可用 `TOMCAT_PACKAGE_DIR`、`TOMCAT_IMAGE_DIR` 覆盖预置目录。已有包每次校验，校验失败终止构建。下载写入任务目录的 `.part` 文件，成功后改名。设置了 `PERF_PROXY` 时，宿主下载传 `curl --proxy`，容器安装传 `dnf --setopt=proxy=…`。此时如果 `TOMCAT_CA_DIR`（默认 `/home/runner/software/anchors`）存在，则只读挂载该目录并更新容器 CA。宿主下载使用宿主已有 CA 信任。RPM 安装需要容器桥接网络可达软件源。

## 框架阶段及复现命令

`SOFTWARE_VERSION=11.0.29`，`EXPECTED_ARCH` 为 Runner 的 `uname -m`，两个绝对目录和 `PERF_RUN_ID` 由 Framework 传入。独立运行见下节。下面的 `CASE_DIR` 是本软件目录的绝对路径，`WORK`、`RESULTS` 对应 `PERF_WORK_DIR`、`RESULTS_DIR`。

### Build

先检查 Docker daemon、宿主架构、同名容器和任务 CID 文件。按输入表取得归档，校验后加载镜像。脚本从 `docker load` 输出读取镜像引用，然后用不可变镜像 ID 创建容器，并验证 Docker 架构和容器内的发行版。示例中的 `tomcat_archive` 是工作目录中的官方包，`image_archive` 是预置镜像包或下载路径，校验值取自上表。宿主下载使用 `curl -fsSL --retry 2 --retry-max-time 120 --connect-timeout 15 --max-time 300`。

```bash
WORK="$PERF_WORK_DIR"
RESULTS="$RESULTS_DIR"
name="boostkit-tomcat-${EXPECTED_ARCH}-${PERF_RUN_ID}"
home="$WORK/apache-tomcat-11.0.29"
dnf_options=(-y)
mounts=()
if [[ -n "${PERF_PROXY:-}" ]]; then
    dnf_options+=("--setopt=proxy=$PERF_PROXY")
    ca_dir="${TOMCAT_CA_DIR:-/home/runner/software/anchors}"
    if [[ -d "$ca_dir" ]]; then
        mounts+=(--mount "type=bind,source=$ca_dir,target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
fi

printf '%s  %s\n' "$tomcat_sha512" "$tomcat_archive" | sha512sum -c --status
printf '%s  %s\n' "$image_sha256" "$image_archive" | sha256sum -c --status
loaded=$(docker load --input "$image_archive")
ref=$(sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' <<< "$loaded")
image=$(docker image inspect --format '{{.Id}}' "$ref")
docker image inspect --format '{{.Architecture}}' "$image"
mkdir -p "$WORK/home" "$WORK/tmp" "$RESULTS"
docker create --name "$name" --cidfile "$WORK/tomcat.cid" \
    --label "boostkit.tomcat.run-id=$PERF_RUN_ID" --network bridge --init \
    --user "$(id -u):$(id -g)" --env "HOME=$WORK/home" --env "TMPDIR=$WORK/tmp" \
    --mount "type=bind,source=$WORK,target=$WORK" \
    --mount "type=bind,source=$RESULTS,target=$RESULTS" \
    "${mounts[@]}" "$image" sleep infinity
cid=$(cat "$WORK/tomcat.cid")
docker start "$cid"
docker exec "$cid" cat /etc/os-release
if (("${#mounts[@]}")); then
    docker exec --user 0 "$cid" update-ca-trust extract
fi
docker exec --user 0 -e HOME=/root -e TMPDIR=/tmp "$cid" \
    dnf "${dnf_options[@]}" install java-17-openjdk-devel httpd-tools curl tar gzip
docker exec "$cid" tar --no-same-owner -xzf "$tomcat_archive" -C "$WORK"
cp "$CASE_DIR/scripts/PayloadServlet.java" "$WORK/PayloadServlet.java"
docker exec "$cid" mkdir -p "$home/webapps/benchmark/WEB-INF/classes"
docker exec "$cid" javac --release 17 -cp "$home/lib/servlet-api.jar" \
    -d "$home/webapps/benchmark/WEB-INF/classes" "$WORK/PayloadServlet.java"
printf '0123456789abcdef%.0s' {1..64} > "$WORK/payload.bin"
docker exec "$cid" sed -i 's/<Connector port="8080" protocol="HTTP\/1.1"/<Connector address="127.0.0.1" port="8080" protocol="HTTP\/1.1"/' "$home/conf/server.xml"
docker exec "$cid" grep -Fq '<Connector address="127.0.0.1" port="8080"' "$home/conf/server.xml"
docker exec "$cid" ab -V
docker exec "$cid" rpm -q --qf '%{NAME} %{VERSION}-%{RELEASE}\n' java-17-openjdk-headless httpd-tools
docker exec "$cid" "$home/bin/version.sh"
```

镜像 ID、ApacheBench 版本、RPM 版本、Tomcat 版本命令输出及响应 SHA-256 都写入结果目录。Tomcat 的实际版本从 `Server version` 提取并写入 `PERF_ACTUAL_VERSION_FILE`，构建成功后生成 `build_variant.json`。普通命令沿用 Runner UID/GID，系统依赖和 CA 步骤使用容器 root。容器的 init 负责回收退出的 JVM 进程。容器无宿主端口映射，无 CPU/内存限额或绑核。目标 Runner 的资源和软件源可用性须在正式运行前核对。

### Start 与 Test

每个阶段由 `tomcat.cid` 恢复容器 ID，核对名称、运行状态及 `boostkit.tomcat.run-id`。以下启动命令只执行一次。启动后至多探测 60 次，每次最长 2 秒，失败间隔 1 秒。必须返回 HTTP 200 且响应体与探测文件逐字节相同。测试前重复一次相同探测。

```bash
url=http://127.0.0.1:8080/benchmark/payload
docker exec -e "CATALINA_PID=$WORK/catalina.pid" "$cid" "$home/bin/catalina.sh" start
code=$(docker exec "$cid" curl --noproxy '*' --silent --fail --max-time 2 \
    -o "$WORK/probe.bin" -w '%{http_code}' "$url")
[[ "$code" == 200 ]] && cmp -s "$WORK/probe.bin" "$WORK/payload.bin"
```

正式矩阵有两个场景，固定并发 **1、32**，依次执行。每个场景先发 2,000 次预热请求，再测 20,000 次请求，均使用 HTTP GET 和 Keep-Alive。单次 socket 超时 10 秒，每轮外层超时 120 秒，四轮压测上限 8 分钟，另计镜像、RPM 安装和 JVM 启动。本机 x86_64 烟测下载了约 44 MiB 镜像、15 MiB Tomcat 和 100 MiB RPM，另有软件源元数据。预计准备阶段需数百 MiB 磁盘空间，Runner 实际用量取决于架构和软件源。

```bash
set -o pipefail
mkdir -p "$RESULTS/ab"
for concurrency in 1 32; do
    docker exec "$cid" env LC_ALL=C timeout 120s ab -k -s 10 -n 2000 -c "$concurrency" "$url" \
        2>&1 | tee "$RESULTS/ab/warmup-c$concurrency.log"
    docker exec "$cid" env LC_ALL=C timeout 120s ab -k -s 10 -n 20000 -c "$concurrency" "$url" \
        2>&1 | tee "$RESULTS/ab/formal-c$concurrency.log"
done
python3 "$CASE_DIR/scripts/results/parse_benchmark.py" "$RESULTS" formal 2000 20000
```

四份 ApacheBench 原始输出均保留。每轮检查并发、响应长度、完成请求数、失败请求数、非 2xx 响应和 Keep-Alive 计数。仅从测量轮提取 8 项指标，`Requests per second` 为 req/s（越高越好），延迟百分位表的 50%、95%、99% 行为 ms（越低越好），按并发场景分组。其余 ApacheBench 字段保留在原始日志中。结果写到 `benchmark.json`，Framework 在 `finalize` 归一化并持久化结果。

### Stop

确认任务 CID、名称和归属标签后收集容器和应用日志，停止 Tomcat 后再保存最终应用日志。容器已不存在时可重复调用。构建中途失败也走该阶段。如下命令中的停止服务操作只在容器运行且存在 `catalina.pid` 时执行。任务结果目录供后续归档继续使用。

```bash
mkdir -p "$RESULTS/tomcat-logs"
docker logs "$cid" > "$RESULTS/tomcat-logs/container.log" 2>&1
if [[ -d "$home/logs" ]]; then cp -a "$home/logs/." "$RESULTS/tomcat-logs/"; fi
docker exec -e "CATALINA_PID=$WORK/catalina.pid" "$cid" "$home/bin/catalina.sh" stop 10 -force \
    > "$RESULTS/tomcat-logs/shutdown.log" 2>&1
test ! -s "$WORK/catalina.pid"
docker stop --time 10 "$cid"
if [[ -d "$home/logs" ]]; then cp -a "$home/logs/." "$RESULTS/tomcat-logs/"; fi
docker rm "$cid"
rm "$WORK/tomcat.cid"
```

## 独立运行

```bash
bash tomcat_test.sh --version 11.0.29 --variant base --results-dir /tmp/tomcat-results
bash tomcat_test.sh --version 11.0.29 --variant base --smoke --results-dir /tmp/tomcat-smoke-results
```

指定空的结果目录。默认在 `/tmp` 创建并清理私有工作目录，`--keep-workdir` 保留现场。调用者传入的 `PERF_WORK_DIR` 由调用者管理。成功执行并清理容器后写入 `results.json` 和 `report.md`。烟测使用相同阶段、并发和解析路径，每个场景 64 次预热和 128 次测量，并记录 `profile=smoke`。框架入口固定使用正式矩阵。当前版本提供基础版，选择 `optimized` 会明确失败。
