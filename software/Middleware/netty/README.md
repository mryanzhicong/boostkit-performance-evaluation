# Netty 4.2.21.Final 单机 HTTP 性能测试

基础版使用 Netty 官方 Maven Central Java 模块、OpenJDK 17 和 Java NIO 传输。测试应用用 `HttpServerCodec` 和 `HttpObjectAggregator(8192)` 处理请求，通过 `GET /benchmark/payload` 返回固定的 1024 字节。服务端使用 1 个接受连接的事件循环和 Netty 默认数量的工作事件循环，实际 JVM 可用处理器数和事件循环数写入服务日志。容器内客户端和服务端通过回环网络通信，共享可用 CPU 和内存。

## 软件与测试工具

- 两个架构使用同一套 Netty JAR。模块为 `buffer`、`codec-base`、`codec-compression`、`codec-http`、`common`、`handler`、`resolver`、`transport`。优先读 `/home/runner/software/netty/netty-<模块>-4.2.21.Final.jar`，缺失时从 [Maven Central](https://repo.maven.apache.org/maven2/io/netty/) 下载到任务目录。版本及校验值固定，见 [Netty JAR SHA-256 清单](scripts/netty-jars.sha256)。
- 镜像为 openEuler 24.03 LTS SP4。优先读 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<架构>.tar.xz`，缺失时从 [openEuler 官方镜像目录](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) 下的架构子目录下载。x86_64 SHA-256 为 `4ef566402b9da32bf156b18bfc95f8ac14eb956bc940237fcc9d46aaf4955c34`，aarch64 为 `d503890430ad45e5c1b405e0ae988b5650dd717d5916c40e79d83de5e7478da0`。
- `NETTY_PACKAGE_DIR` 和 `NETTY_IMAGE_DIR` 分别覆盖预置 JAR 和镜像目录。预置输入只读。下载写入本次任务的 `.part` 文件，成功后改名。命令使用 `curl -fsSL --retry 2 --retry-max-time 120 --connect-timeout 15 --max-time 300`。校验失败会终止构建。
- 压测工具为 [Bombardier v2.0.2](https://github.com/codesenberg/bombardier/releases/tag/v2.0.2) 官方 Linux 二进制。优先读 `NETTY_PACKAGE_DIR` 中的 `bombardier-2.0.2-linux-amd64` 或 `bombardier-2.0.2-linux-arm64`，缺失时下载该发布页的 `bombardier-linux-amd64` 或 `bombardier-linux-arm64`。amd64 SHA-256 为 `d3dc4a9ecec3f8bd43f8c196ad533cb4b79ca55b11fc74c3184231e00a95bc0b`，arm64 为 `258025ea4dc183bbe3f4ccc7772de1faf2c73700e9f81aa5b84e0c1799d7323c`。官方二进制的 `--version` 输出可能显示 `unspecified`，实际发布版本由来源和固定校验值确认。
- 容器通过镜像的软件源安装 `java-17-openjdk-devel` 和 `curl`。结果包含实际 JDK RPM 版本，双架构配对时要求一致。
- 设置 `PERF_PROXY` 时，下载使用 `curl --proxy`、容器内 RPM 安装使用 `dnf --setopt=proxy=…`。如果同时存在 `NETTY_CA_DIR`（默认 `/home/runner/software/anchors`），创建容器时只读挂载该目录并在容器内更新 CA。宿主下载使用宿主已有的 CA 信任。
- 测试无外部数据集。响应为 `0123456789abcdef` 重复 64 次，响应 SHA-256 随结果记录。

## 构建与容器

Framework 提供 `PERF_RUN_ID`、`EXPECTED_ARCH`、`PERF_WORK_DIR`、`RESULTS_DIR` 和 `PERF_ACTUAL_VERSION_FILE`。下面的命令从 Netty 用例目录执行，使用一组新的任务路径。只需独立跑用例时，可直接使用末尾的独立入口。

### 准备镜像、Netty 模块及压测工具

```bash
set -euo pipefail
CASE_DIR="$(pwd -P)"
WORK="$PERF_WORK_DIR"
RESULTS="$RESULTS_DIR"
version=4.2.21.Final
name="boostkit-netty-${EXPECTED_ARCH}-${PERF_RUN_ID}"
package_dir="${NETTY_PACKAGE_DIR:-/home/runner/software/netty}"
image_dir="${NETTY_IMAGE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"

[[ "$EXPECTED_ARCH" == "$(uname -m)" ]]
docker info >/dev/null
mkdir -p "$WORK/home" "$WORK/tmp" "$RESULTS"
if [[ -e "$WORK/netty.cid" ]] || docker container inspect "$name" >/dev/null 2>&1; then
    printf '检测到同名任务容器或 CID 文件\n' >&2
    exit 40
fi
case "$EXPECTED_ARCH" in
    x86_64)
        docker_arch=amd64
        image_sha256=4ef566402b9da32bf156b18bfc95f8ac14eb956bc940237fcc9d46aaf4955c34
        bombardier_sha256=d3dc4a9ecec3f8bd43f8c196ad533cb4b79ca55b11fc74c3184231e00a95bc0b
        ;;
    aarch64)
        docker_arch=arm64
        image_sha256=d503890430ad45e5c1b405e0ae988b5650dd717d5916c40e79d83de5e7478da0
        bombardier_sha256=258025ea4dc183bbe3f4ccc7772de1faf2c73700e9f81aa5b84e0c1799d7323c
        ;;
    *) exit 30 ;;
esac
download() {
    local url="$1" destination="$2"
    local -a proxy=()
    [[ -z "${PERF_PROXY:-}" ]] || proxy=(--proxy "$PERF_PROXY")
    curl -fsSL --retry 2 --retry-max-time 120 --connect-timeout 15 --max-time 300 \
        "${proxy[@]}" --output "${destination}.part" "$url" &&
        mv -- "${destination}.part" "$destination"
}
mkdir "$WORK/lib"
while read -r checksum jar; do
    [[ "$checksum" =~ ^[[:xdigit:]]{64}$ ]]
    module="${jar%-${version}.jar}"
    if [[ -e "$package_dir/$jar" ]]; then
        cp -- "$package_dir/$jar" "$WORK/lib/$jar"
    else
        download "https://repo.maven.apache.org/maven2/io/netty/$module/$version/$jar" "$WORK/lib/$jar"
    fi
done < "$CASE_DIR/scripts/netty-jars.sha256"
(cd "$WORK/lib" && sha256sum --strict --check "$CASE_DIR/scripts/netty-jars.sha256")

preset="$package_dir/bombardier-2.0.2-linux-$docker_arch"
if [[ -e "$preset" ]]; then
    cp -- "$preset" "$WORK/bombardier"
else
    download "https://github.com/codesenberg/bombardier/releases/download/v2.0.2/bombardier-linux-$docker_arch" \
        "$WORK/bombardier"
fi
printf '%s  %s\n' "$bombardier_sha256" "$WORK/bombardier" | sha256sum -c --status
chmod u+x "$WORK/bombardier"

archive="openEuler-docker.$EXPECTED_ARCH.tar.xz"
image_archive="$image_dir/$archive"
if [[ ! -e "$image_archive" ]]; then
    image_archive="$WORK/$archive"
    download "https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/$EXPECTED_ARCH/$archive" "$image_archive"
fi
printf '%s  %s\n' "$image_sha256" "$image_archive" | sha256sum -c --status
loaded=$(docker load --input "$image_archive")
ref=$(sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' <<< "$loaded")
[[ -n "$ref" && "$ref" != *$'\n'* ]]
image=$(docker image inspect --format '{{.Id}}' "$ref")
[[ "$(docker image inspect --format '{{.Architecture}}' "$image")" == "$docker_arch" ]]
printf '%s\n' "$image" > "$RESULTS/container-image.txt"
```

### 在 build 阶段创建容器并构建测试服务

```bash
mounts=()
dnf_options=(-y)
if [[ -n "${PERF_PROXY:-}" ]]; then
    dnf_options+=("--setopt=proxy=$PERF_PROXY")
    ca_dir="${NETTY_CA_DIR:-/home/runner/software/anchors}"
    if [[ -d "$ca_dir" ]]; then
        mounts+=(--mount "type=bind,source=$ca_dir,target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
fi

docker create --name "$name" --cidfile "$WORK/netty.cid" \
    --label "boostkit.netty.run-id=$PERF_RUN_ID" --network bridge --init \
    --user "$(id -u):$(id -g)" --env "HOME=$WORK/home" --env "TMPDIR=$WORK/tmp" \
    --mount "type=bind,source=$WORK,target=$WORK" \
    --mount "type=bind,source=$RESULTS,target=$RESULTS" \
    "${mounts[@]}" "$image" sleep infinity
check_container_owner() {
    cid=$(cat "$WORK/netty.cid")
    [[ "$cid" =~ ^[a-f0-9]{64}$ ]]
    local owner
    owner=$(docker container inspect --format '{{.Name}} {{index .Config.Labels "boostkit.netty.run-id"}}' "$cid")
    [[ "$owner" == "/$name $PERF_RUN_ID" ]]
}
check_container_owner
docker start "$cid"
release=$(docker exec "$cid" cat /etc/os-release)
grep -Eq '^ID="?openEuler"?$' <<< "$release"
grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "$release"
if (("${#mounts[@]}")); then
    docker exec --user 0 "$cid" update-ca-trust extract
fi
docker exec --user 0 -e HOME=/root -e TMPDIR=/tmp "$cid" \
    dnf "${dnf_options[@]}" install java-17-openjdk-devel curl 2>&1 | tee "$RESULTS/build.log"
cp "$CASE_DIR/scripts/NettyHttpServer.java" "$WORK/NettyHttpServer.java"
docker exec "$cid" mkdir -- "$WORK/classes"
docker exec "$cid" javac --release 17 -cp "$WORK/lib/*" -d "$WORK/classes" "$WORK/NettyHttpServer.java" \
    2>&1 | tee -a "$RESULTS/build.log"
printf '0123456789abcdef%.0s' {1..64} > "$WORK/payload.bin"
sha256sum -- "$WORK/payload.bin" | cut -d ' ' -f 1 > "$RESULTS/payload-sha256.txt"
docker exec "$cid" "$WORK/bombardier" --version > "$RESULTS/bombardier-version.txt" 2>&1
docker exec "$cid" rpm -q --qf '%{NAME} %{VERSION}-%{RELEASE}\n' java-17-openjdk-headless > "$RESULTS/runtime-packages.txt"
docker exec "$cid" java -cp "$WORK/classes:$WORK/lib/*" NettyHttpServer --version > "$RESULTS/netty-version.txt"
actual_version=$(cat "$RESULTS/netty-version.txt")
[[ "$actual_version" == "$version" ]]
printf '%s\n' "$actual_version" > "$PERF_ACTUAL_VERSION_FILE"
printf '{"variant":"base","parameters":{"variant":"base"}}\n' > "$RESULTS/build_variant.json"
```

脚本校验镜像架构及 openEuler 发行版。普通命令沿用 Runner 的 UID/GID，仅在容器内以 root 安装依赖或更新 CA。Java 入口通过 `Version.identify()` 检查加载的八个模块，实际版本写入 `PERF_ACTUAL_VERSION_FILE`。版本、镜像 ID、运行依赖、响应哈希和构建变体均记录在结果中。容器没有宿主端口映射、CPU/内存限额或绑核。

## 启动服务

`start`、`test`、`stop` 均从 `$WORK/netty.cid` 读取构建阶段创建的容器 ID，核对容器名及 `boostkit.netty.run-id` 标签。启动时 JVM 绑定容器内 `127.0.0.1:8080`。探测最多 60 次，每次超时 2 秒，失败间隔 1 秒。启动和测试前均校验 HTTP 200 和完整响应。

```bash
check_container_owner
[[ "$(docker container inspect --format '{{.State.Running}}' "$cid")" == true ]]
[[ ! -e "$WORK/netty.pid" ]]
url=http://127.0.0.1:8080/benchmark/payload
docker exec -d "$cid" sh -c '
    printf "%s\n" "$$" > "$1/netty.pid" &&
    exec java -cp "$1/classes:$1/lib/*" NettyHttpServer > "$1/server.log" 2>&1
' netty "$WORK"
probe() {
    local code
    code=$(docker exec "$cid" curl --http1.1 --noproxy '*' --silent --fail --max-time 2 \
        -o "$WORK/probe.bin" -w '%{http_version} %{http_code}' "$url") || return 1
    [[ "$code" == "1.1 200" ]] && cmp -s "$WORK/probe.bin" "$WORK/payload.bin"
}
ready=0
for ((attempt = 0; attempt < 60; attempt++)); do
    if probe; then ready=1; break; fi
    sleep 1
done
((ready))
```

## 数据准备与测试

正式矩阵包含并发 **1、32** 两个场景。每档发 2,000 次预热请求和 20,000 次测量请求，启用 Keep-Alive。Bombardier 使用 Go 的 `net/http` 客户端强制 HTTP/1.x，通过明文回环连接发送 HTTP/1.1 请求。每轮最长 120 秒，四轮上限共 8 分钟，另计构建和 JVM 启动。准备阶段预计需要数百 MiB 磁盘空间，主要为 openEuler 镜像和 RPM。

```bash
check_container_owner
[[ "$(docker container inspect --format '{{.State.Running}}' "$cid")" == true ]]
probe
mkdir -p "$RESULTS/bombardier"
for concurrency in 1 32; do
    docker exec "$cid" env LC_ALL=C timeout 120s "$WORK/bombardier" --http1 \
        -p result -o json -l -m GET -t 10s -n 2000 -c "$concurrency" "$url" \
        > "$RESULTS/bombardier/warmup-c$concurrency.json" 2> "$RESULTS/bombardier/warmup-c$concurrency.stderr.log"
    docker exec "$cid" env LC_ALL=C timeout 120s "$WORK/bombardier" --http1 \
        -p result -o json -l -m GET -t 10s -n 20000 -c "$concurrency" "$url" \
        > "$RESULTS/bombardier/formal-c$concurrency.json" 2> "$RESULTS/bombardier/formal-c$concurrency.stderr.log"
done
python3 "$CASE_DIR/scripts/results/parse_benchmark.py" "$RESULTS" formal 2000 20000 \
    2> "$RESULTS/bombardier/parser.stderr.log"
```

## 结果与报告

| 产物 | 内容 |
| --- | --- |
| `netty.log` | 按 Lance 和同类中间件的 `[netty] [YYYY-MM-DD HH:MM:SS]` 风格记录阶段、容器 ID 和每轮压测起止。时间为 UTC+8，运行时同时输出到控制台和结果目录。 |
| `build.log` | 容器内依赖安装与编译的原始 stdout/stderr。 |
| `bombardier/` | 四轮 Bombardier 原始 JSON、各轮 stderr 和解析器 stderr。 |
| `netty-logs/` | 服务、Docker 容器及关停日志。 |
| `benchmark.json` | 正式测量结果、负载参数和指标。 |
| `status.json`、`results.json`、`report.md` | 独立入口的执行状态、结构化结果和 Markdown 报告。 |

解析器核对客户端、目标、并发、请求数和超时。它拒绝出现错误、非 2xx 响应或请求数量不足的轮次。测量结果按并发分组，每组四项指标。

| Bombardier 原始字段 | 用途 |
| --- | --- |
| `req2xx`、`timeTakenSeconds` | 计算该轮吞吐，单位 req/s，越高越好。 |
| `latency.percentiles` 的 50、95、99 | 微秒转换为 ms，越低越好。 |
| `spec`、各状态计数、`others` 和 `errors` | 用于确认负载和结果有效性，原值随 JSON 保留。 |
| `rps`、传输字节、其余延迟分位和统计值 | 随原始 JSON 保留。报告使用整轮吞吐和指定延迟分位。 |
| 预热轮数据 | 用于确认预热完成，随原始 JSON 保留。 |

Framework 在 `finalize` 归一化结果，之后由工作流持久化和上传。实际 JVM 处理器数和 NIO worker 数进入服务日志，负载参数保持并发 1 和 32。

## 停止与清理

容器存在时先核对任务归属并保存应用诊断，再停止 JVM 和容器。重复调用时，任务容器已不存在则清理残留的 CID 文件后返回。服务 stdout/stderr 在启动时写入 `PERF_WORK_DIR/server.log`，停止前后复制到 `RESULTS_DIR/netty-logs/server.log`，便于保留关停阶段的输出。下面是容器仍存在时的执行命令。

```bash
check_container_owner
mkdir -p "$RESULTS/netty-logs"
if [[ -f "$WORK/server.log" ]]; then cp -- "$WORK/server.log" "$RESULTS/netty-logs/server.log"; fi
docker logs "$cid" > "$RESULTS/netty-logs/container.log" 2>&1
stop_status=0
if [[ "$(docker container inspect --format '{{.State.Running}}' "$cid")" == true ]]; then
    if [[ -f "$WORK/netty.pid" ]]; then
        docker exec "$cid" sh -c '
            read -r pid < "$1" || exit 1
            case "$pid" in ""|*[!0-9]*) exit 1 ;; esac
            [ "$pid" -gt 1 ] || exit 1
            kill -0 "$pid" 2>/dev/null || exit 0
            tr "\000" "\n" < "/proc/$pid/cmdline" | grep -Fxq NettyHttpServer || exit 1
            kill -TERM "$pid" || exit 1
            for attempt in $(seq 1 15); do
                kill -0 "$pid" 2>/dev/null || exit 0
                sleep 1
            done
            exit 1
        ' netty "$WORK/netty.pid" > "$RESULTS/netty-logs/shutdown.log" 2>&1 || stop_status=70
    fi
    docker stop --time 10 "$cid" >/dev/null
fi
if [[ -f "$WORK/server.log" ]]; then cp -- "$WORK/server.log" "$RESULTS/netty-logs/server.log"; fi
docker rm "$cid" >/dev/null
rm -f -- "$WORK/netty.cid" "$WORK/netty.pid"
((stop_status == 0))
```

`stop` 只操作该 CID 对应的容器和任务 PID 文件。结果目录由 Framework 持久化，独立入口也会保留结果和诊断。

## 独立执行

```bash
bash netty_test.sh --version 4.2.21.Final --variant base --results-dir /tmp/netty-results
bash netty_test.sh --version 4.2.21.Final --variant base --smoke --results-dir /tmp/netty-smoke-results
```

指定一个空的结果目录。独立入口使用同一组阶段函数，失败也执行 `stop`。默认在 `/tmp` 创建并清理私有工作目录，`--keep-workdir` 保留现场。调用者传入的 `PERF_WORK_DIR` 由调用者管理。阶段执行完成后写入 `status.json`。测试和清理均成功时写入 `results.json` 和 `report.md`。烟测使用相同代码，每档 64 次预热和 128 次测量，结果标识为 `profile=smoke`。工作流入口使用正式负载。当前提供基础版，选择 `optimized` 会明确失败。
