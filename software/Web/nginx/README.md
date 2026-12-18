# nginx 1.30.8 静态文件性能测试（基础版）

本用例在 x86_64、aarch64 上使用同一个上游 nginx `1.30.8` 源码包与校验值。构建和测试都在本次
任务的 openEuler 24.03 LTS SP4 私有容器内进行；不限制容器 CPU、内存，不绑核，不添加架构专用
编译选项，也不引入第三方模块。测试用 wrk `4.2.0` 压测 nginx 提供的两个固定大小静态文件
（1 KiB、64 KiB），被测对象是上游原版、开箱配置。

结构参考 `software/AI/lance/`（容器内构建、同一容器跨阶段复用、README 组织方式）。软件入口为
`nginx_test.sh`；Framework 按 `case.yaml` 调用 `scripts/builders/dispatch.sh` 与
`scripts/stages/`。`base` 构建上游原版；`optimized` 尚未实现，选择后明确失败，不会回退到基础版。

## 软件与测试工具

| 项目 | 来源与版本 | 位置 |
|---|---|---|
| nginx | [nginx.org 官方源码](https://nginx.org/download/nginx-1.30.8.tar.gz) `1.30.8`，SHA-256 `f867314ada32e717b949930859656c48a72dc6657aec598db58af2f98a40e1c1` | 优先 `/home/runner/software/nginx/nginx-1.30.8.tar.gz`；源码解到 `${PERF_WORK_DIR}/build`，安装到 `${PERF_WORK_DIR}/nginx-install` |
| wrk | [上游 4.2.0 源码](https://github.com/wg/wrk/archive/refs/tags/4.2.0.tar.gz)，SHA-256 `e255f696bff6e329f5d19091da6b06164b8d59d62cb9e673625bdcd27fe7bdad`，自带 OpenSSL 与 LuaJIT 源码 | 优先 `/home/runner/software/nginx/wrk-4.2.0.tar.gz`；二进制在 `${PERF_WORK_DIR}/tools/wrk` |
| 容器镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`，缺失时从上游下载 |

本地包只有在 SHA-256 校验通过后才算命中；校验失败直接终止，不复用半成品。没有外部数据集：
测试数据就是 `start` 阶段在容器内生成的两个固定大小静态文件。

运行路径由 Framework 传入并统一派生：`PERF_WORK_DIR` 为
`/home/runner/boostkit-perf/nginx/<version>/<arch>/<run-id>`，`RESULTS_DIR` 为
`.perf-output/Middleware/nginx/<version>/<arch>/<run-id>`，`PERF_RUN_ID` 只允许
`[A-Za-z0-9._-]` 并参与容器名、label 和端口。源码与安装目录、`WRK_BIN`、运行时目录都在
`PERF_WORK_DIR` 下按固定名字派生，`NGINX_PORT` 由 `cksum("${PERF_RUN_ID}")` 落在 20000–49990
的非特权段。离线目录、镜像归档目录、CA 目录、负载参数（`WRK_THREADS` 等）与 payload 字节数
都可覆盖，默认值见脚本。

## 构建与容器

脚本读取 `openEuler-docker.<架构>.tar.xz` 和对应 `.sha256sum`，校验后执行 `docker load --input`，
再核对镜像架构与容器内系统版本。`${NGINX_CONTAINER_IMAGE}` 是实际加载出的镜像名，不从 Docker Hub
拉取。容器名为 `boostkit-nginx-<架构>-<运行 ID>`，label 为 `boostkit.nginx.run-id=<运行 ID>`。
与 lance 一致：不限制容器 CPU、内存，不绑核；`worker_processes auto` 由机器实际核数决定，核数与
NUMA 拓扑属于运行上下文，不写进跨架构配对的 `parameters`。

`${PERF_WORK_DIR}` 与 `${RESULTS_DIR}` 以原路径挂载，使用当前 Runner 用户的 UID/GID 和宿主机网络，
`nofile` 软硬上限均为 65535，不向宿主机安装 nginx 或 wrk。下面是同时存在代理证书、
`/home/runner/.gitconfig` 和源码离线目录时的容器启动命令；没有对应条件时删掉那一行 `--mount`：

```bash
mkdir -p "${PERF_WORK_DIR}/home"
docker run --detach --name "${NGINX_CONTAINER_NAME}" \
  --label "boostkit.nginx.run-id=${PERF_RUN_ID}" --network=host \
  --ulimit nofile=65535:65535 \
  --user "$(id -u):$(id -g)" \
  --env "HOME=${PERF_WORK_DIR}/home" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  --mount "type=bind,source=/home/runner/software/anchors,target=/etc/pki/ca-trust/source/anchors,readonly" \
  --mount type=bind,source=/home/runner/.gitconfig,target=/home/runner/.gitconfig,readonly \
  --mount "type=bind,source=/home/runner/software/nginx,target=/home/runner/software/nginx,readonly" \
  "${NGINX_CONTAINER_IMAGE}" sleep infinity
```

正式工作流设置 `PERF_PROXY` 时，容器只读挂载 `/home/runner/software/anchors/` 并执行
`update-ca-trust extract`，容器内命令与 `dnf` 使用该代理；没有代理时不挂载证书，也不注入代理。
宿主侧下载镜像归档与校验文件使用同一代理，不修改宿主环境代理。容器内
`/etc/yum.repos.d/openEuler.repo` 存在时改指 `repo.huaweicloud.com/openeuler`，只改本次容器，
不触及宿主机。Runner 必须能够访问 Docker daemon。

安装系统依赖（容器 root）：

```bash
dnf [--setopt=proxy=${PERF_PROXY}] install -y \
  gcc gcc-c++ make perl tar gzip unzip xz pcre-devel zlib-devel \
  glibc-devel binutils findutils which procps-ng curl coreutils
```

`perl`、`unzip` 是 wrk 构建自带 OpenSSL 与 LuaJIT 的必需项；安装后检查
`gcc make perl unzip tar curl sha256sum` 都存在，缺一个就停在构建前。

获取源码并校验（Runner 用户）；wrk 只是包名、URL、校验值不同：

```bash
mkdir -p "${PERF_WORK_DIR}/build"
if [[ -s /home/runner/software/nginx/nginx-1.30.8.tar.gz ]]; then
  cp /home/runner/software/nginx/nginx-1.30.8.tar.gz "${PERF_WORK_DIR}/build/"
else
  curl -fsSL --retry 3 --connect-timeout 30 \
    -o "${PERF_WORK_DIR}/build/nginx-1.30.8.tar.gz" \
    https://nginx.org/download/nginx-1.30.8.tar.gz
fi
printf '%s  %s\n' \
  f867314ada32e717b949930859656c48a72dc6657aec598db58af2f98a40e1c1 \
  "${PERF_WORK_DIR}/build/nginx-1.30.8.tar.gz" | sha256sum -c -

cp /home/runner/software/nginx/wrk-4.2.0.tar.gz "${PERF_WORK_DIR}/build/" 2>/dev/null || \
  curl -fsSL --retry 3 --connect-timeout 30 \
    -o "${PERF_WORK_DIR}/build/wrk-4.2.0.tar.gz" \
    https://github.com/wg/wrk/archive/refs/tags/4.2.0.tar.gz
printf '%s  %s\n' \
  e255f696bff6e329f5d19091da6b06164b8d59d62cb9e673625bdcd27fe7bdad \
  "${PERF_WORK_DIR}/build/wrk-4.2.0.tar.gz" | sha256sum -c -
```

构建 nginx：上游默认 `./configure`，不加 `--with-*` 或 `--with-cc-opt`：

```bash
tar -xzf "${PERF_WORK_DIR}/build/nginx-1.30.8.tar.gz" -C "${PERF_WORK_DIR}/build"
cd "${PERF_WORK_DIR}/build/nginx-1.30.8"
./configure --prefix="${PERF_WORK_DIR}/nginx-install" > "${PERF_WORK_DIR}/build/configure.log" 2>&1
make -j"$(nproc)" > "${PERF_WORK_DIR}/build/make.log" 2>&1
make install > "${PERF_WORK_DIR}/build/make-install.log" 2>&1
```

构建 wrk（仓库自带 LuaJIT 与 OpenSSL 源码，直接 `make`）：

```bash
tar -xzf "${PERF_WORK_DIR}/build/wrk-4.2.0.tar.gz" -C "${PERF_WORK_DIR}/build"
cd "${PERF_WORK_DIR}/build/wrk-4.2.0"
make -j"$(nproc)" > make.log 2>&1
install -m 0755 wrk "${PERF_WORK_DIR}/tools/wrk"
```

构建后在容器内核对实际版本，再写入 actual-version 文件：`nginx -v` 输出必须包含
`nginx/1.30.8`；`wrk -v` 在无 URL 时会先打印 banner 再打印 usage 并返回 1，因此只取首行判断
二进制可执行：

```bash
"${PERF_WORK_DIR}/nginx-install/sbin/nginx" -v      # nginx version: nginx/1.30.8
"${PERF_WORK_DIR}/tools/wrk" -v                     # wrk  [epoll] Copyright (C) 2012 Will Glozer
```

## 数据准备与测试

`start` 阶段生成运行时配置（只把端口、路径、日志改到本次任务目录，其余保持上游默认语义）：

```nginx
worker_processes auto;
error_log ${PERF_WORK_DIR}/runtime/error.log warn;
pid ${PERF_WORK_DIR}/runtime/nginx.pid;

events { worker_connections 10240; }

http {
    include ${PERF_WORK_DIR}/nginx-install/conf/mime.types;
    default_type text/plain;
    access_log ${PERF_WORK_DIR}/runtime/access.log;
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;

    server {
        listen ${NGINX_PORT};
        server_name localhost;
        root ${PERF_WORK_DIR}/runtime/html;
        location / { try_files $uri =404; }
    }
}
```

容器用户是 root 时（例如以 root 执行本机烟测），nginx 会把 worker 降到 `nobody` 导致读不到私有
工作目录，此时配置首行追加 `user root;`；Runner 上以普通用户运行时不追加。

测试数据是本任务私有的两个静态文件，在容器内确定性生成并当场核对字节数：

```bash
mkdir -p "${PERF_WORK_DIR}/runtime/html"
head -c 1024  /dev/zero | tr '\0' 'x' > "${PERF_WORK_DIR}/runtime/html/bench_1k.html"
head -c 65536 /dev/zero | tr '\0' 'x' > "${PERF_WORK_DIR}/runtime/html/bench_64k.html"
stat -c %s "${PERF_WORK_DIR}/runtime/html/bench_1k.html"    # 1024
stat -c %s "${PERF_WORK_DIR}/runtime/html/bench_64k.html"   # 65536
```

启动 nginx 后做有界就绪检查：两个 URL 各最多探测 30 次、间隔 1s，要求 `200` 且下载字节数等于
声明值，只 `sleep` 不算就绪。

```bash
"${PERF_WORK_DIR}/nginx-install/sbin/nginx" -c "${PERF_WORK_DIR}/runtime/nginx.conf"
curl --silent --max-time 2 --output /dev/null --write-out '%{http_code} %{size_download}' \
  "http://127.0.0.1:${NGINX_PORT}/bench_1k.html"    # 期望 "200 1024"
curl --silent --max-time 2 --output /dev/null --write-out '%{http_code} %{size_download}' \
  "http://127.0.0.1:${NGINX_PORT}/bench_64k.html"   # 期望 "200 65536"
```

`start`/`test`/`stop` 复用 `build` 创建的同一个容器：只做 `docker inspect` 与容器内 `exec`，
不重新 `docker run`、不重新 `docker load`、不重新编译。固定负载为 `-t4 -c100`，预热 5s 丢弃，
正式 30s 加 `--latency`；两个场景轮次与参数完全相同。

```bash
# 预热（丢弃，只写 benchmark_nginx_warmup.log）
"${PERF_WORK_DIR}/tools/wrk" -t4 -c100 -d5s "http://127.0.0.1:${NGINX_PORT}/bench_1k.html" \
  >> "${RESULTS_DIR}/benchmark_nginx_warmup.log" 2>&1
"${PERF_WORK_DIR}/tools/wrk" -t4 -c100 -d5s "http://127.0.0.1:${NGINX_PORT}/bench_64k.html" \
  >> "${RESULTS_DIR}/benchmark_nginx_warmup.log" 2>&1

# 正式：每段前后写场景标记，供解析器严格配对
printf '===== scenario bench_1k file=bench_1k.html bytes=1024 threads=4 connections=100 duration=30s =====\n' \
  >> "${RESULTS_DIR}/benchmark_nginx_raw.log"
"${PERF_WORK_DIR}/tools/wrk" -t4 -c100 -d30s --latency "http://127.0.0.1:${NGINX_PORT}/bench_1k.html" \
  > "${RESULTS_DIR}/benchmark_nginx_raw.log.part" 2>&1
cat "${RESULTS_DIR}/benchmark_nginx_raw.log.part" >> "${RESULTS_DIR}/benchmark_nginx_raw.log"
printf '===== end bench_1k =====\n' >> "${RESULTS_DIR}/benchmark_nginx_raw.log"

printf '===== scenario bench_64k file=bench_64k.html bytes=65536 threads=4 connections=100 duration=30s =====\n' \
  >> "${RESULTS_DIR}/benchmark_nginx_raw.log"
"${PERF_WORK_DIR}/tools/wrk" -t4 -c100 -d30s --latency "http://127.0.0.1:${NGINX_PORT}/bench_64k.html" \
  > "${RESULTS_DIR}/benchmark_nginx_raw.log.part" 2>&1
cat "${RESULTS_DIR}/benchmark_nginx_raw.log.part" >> "${RESULTS_DIR}/benchmark_nginx_raw.log"
printf '===== end bench_64k =====\n' >> "${RESULTS_DIR}/benchmark_nginx_raw.log"
```

解析在宿主机执行；缺失或重复场景、字段不全、`Requests/sec` 非有限正数、socket errors 超过允许
值（默认 0）都会非零退出，不生成“成功”指标：

```bash
python3 software/Middleware/nginx/scripts/results/parse_wrk.py \
  --raw "${RESULTS_DIR}/benchmark_nginx_raw.log" \
  --output "${RESULTS_DIR}/benchmark_nginx.json" \
  --scenario bench_1k=1024 --scenario bench_64k=65536
```

停止时先把 `error.log` 全文与 `access.log` 末 200 行复制到 `${RESULTS_DIR}/diagnostics/`
（30s 高吞吐的访问日志很大，只留末尾），再给本任务 master 发 `SIGQUIT`，最多等 30s：

```bash
mkdir -p "${RESULTS_DIR}/diagnostics"
cp "${PERF_WORK_DIR}/runtime/error.log" "${RESULTS_DIR}/diagnostics/nginx-error.log"
tail -n 200 "${PERF_WORK_DIR}/runtime/access.log" > "${RESULTS_DIR}/diagnostics/nginx-access-tail.log"
kill -QUIT "$(<"${PERF_WORK_DIR}/runtime/nginx.pid")"
```

容器清理只针对本任务：核对 label `boostkit.nginx.run-id` 等于本次运行 ID 后执行 `docker stop`
与 `docker rm`；容器不存在时安全返回，不执行 `docker prune`、不删除共享离线目录、不清空
`${RESULTS_DIR}`。

```bash
docker stop --time 30 "${NGINX_CONTAINER_NAME}"
docker rm "${NGINX_CONTAINER_NAME}"
```

### 与上游示例的差异

| 差异 | 当前做法与原因 |
|---|---|
| 测试工具 | 上游 nginx 源码包不含压测工具；本用例固定使用第三方 wrk `4.2.0`，源码编译进同一容器，两架构使用同一版本与校验值 |
| 配置内容 | 只改 `listen` 端口、`root`、`pid`/日志路径；`sendfile`、`tcp_nopush`、`tcp_nodelay`、`keepalive_timeout 65` 与上游默认一致，不改被测行为 |
| 执行环境 | 构建与测试都在本任务私有容器内，不向宿主安装 nginx 或 wrk；不修改上游源码，不加 `--with-*` 或架构专用编译选项 |
| 并发度 | `worker_processes auto` 沿用默认，由机器核数决定；不绑核、不设 CPU/内存限额，核数差异记录在运行上下文而非 `parameters` |
| 用户 | 仅在容器以 root 运行时追加 `user root;`（否则 worker 降权到 `nobody` 读不到私有目录）；普通用户运行时不追加 |

本次没有外部测试指导文档，测试口径由对话确认：基础版、`1.30.8`、wrk 压 1 KiB/64 KiB 静态文件。

## 结果与报告

| 结果 | 位置 | 用途 |
|---|---|---|
| wrk 正式原始输出 | `${RESULTS_DIR}/benchmark_nginx_raw.log` | 完整保留两个场景的 `--latency` 输出与场景标记 |
| wrk 预热输出 | `${RESULTS_DIR}/benchmark_nginx_warmup.log` | 诊断用，不进入指标 |
| 归一化指标 | `${RESULTS_DIR}/benchmark_nginx.json` | 10 条指标，供 Framework 单架构与跨架构报告读取 |
| 构建变体 | `${RESULTS_DIR}/build_variant.json` | `variant` 与固定负载参数 |
| 运行诊断 | `${RESULTS_DIR}/diagnostics/` | `error.log` 全文与 `access.log` 末 200 行 |

每个场景分别报告 `requests_per_sec`（取自 `Requests/sec:`，请求/秒，越高越好）、
`transfer_bytes_per_sec`（取自 `Transfer/sec:`，字节/秒，越高越好）和 `latency_avg_ms`、
`latency_p50_ms`、`latency_p99_ms`（取自 `Latency` 行与延迟分布的 50%/99%，毫秒，越低越好），
按场景分组写入 `results`。`parameters` 只放跨架构固定负载（线程、连接、时长、HTTP 版本、两个场景
的字节数）；机器核数、NUMA 等机器相关事实不放进 `parameters`，避免把不同机器伪装成相同参数。

解析器校验两个场景各出现且仅出现一次、线程与连接数与声明一致、各字段齐全、数值有限为正；
跨架构报告只配对同名指标，`parameters` 不一致时 `generate_comparison.py` 会报
`resolved workload parameters differ`。

## 独立执行

在仓库根目录运行；Runner 需具备 Docker 权限，测试期间保留足够的磁盘与内存空间：

```bash
bash software/Middleware/nginx/nginx_test.sh \
  --version 1.30.8 --variant base \
  --results-dir /home/runner/nginx-results
```

独立入口依次构建、检查、测试、停止容器，并在结果目录写出 `results.json`、`status.json` 和
`report.md`。工作目录默认位于 `/home/runner/boostkit-perf/nginx/local-<运行 ID>/`，正常结束后
清理该私有目录；需要保留构建现场时加 `--keep-workdir`。Framework 分阶段调用时，目录由 Framework
分配，脚本不会清理 Framework 管理的目录。只删除自己创建的 `local-*` 目录，调用者传入的目录不删除。
