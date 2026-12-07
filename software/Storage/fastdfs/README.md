# FastDFS 6.15.4 单机单盘性能测试（基础版）

本用例在 x86_64、aarch64 上使用同一组上游源码：FastDFS `V6.15.4`，以及上游 `INSTALL` 指定的
`libfastcommon V1.0.84` 和 `libserverframe V1.2.12`。构建、部署和测试都在本次任务的 openEuler
24.03 LTS SP4 私有容器内进行；单机单盘、不限制容器 CPU 与内存、不绑核，不添加架构专用编译选项。
测试使用 FastDFS 源码自带的 `benchmarks/` 官方套件，通过 `scripts/run_all_benchmarks.sh` 运行
全部六项基准并生成 HTML 报告。

结构参考 `software/AI/lance/`。软件入口为 `fastdfs_test.sh`；Framework 按 `case.yaml` 调用
`scripts/builders/dispatch.sh` 与 `scripts/stages/`。`base` 构建上游原版；`optimized` 尚未实现，
选择后明确失败，不会回退到基础版。

## 软件与测试工具

| 项目 | 来源与版本 | 位置 |
|---|---|---|
| FastDFS | [上游 V6.15.4](https://github.com/happyfish100/fastdfs/archive/refs/tags/V6.15.4.tar.gz)，SHA-256 `e707fb23c9c636dbcf031b958ddeddafc18baaa12f35c311c767705e88273a7b` | 优先 `/home/runner/software/fastdfs/`；源码解到 `${PERF_WORK_DIR}/build/fastdfs-6.15.4` |
| libfastcommon | [上游 V1.0.84](https://github.com/happyfish100/libfastcommon/archive/refs/tags/V1.0.84.tar.gz)，SHA-256 `1007b529dd45daef3e7c2bd1fef6e565b5df0a87e0d9606a55ee2ffac162de56` | 同上目录；解到 `${PERF_WORK_DIR}/build/libfastcommon-1.0.84` |
| libserverframe | [上游 V1.2.12](https://github.com/happyfish100/libserverframe/archive/refs/tags/V1.2.12.tar.gz)，SHA-256 `b4ce0ec5542a91173e6c7eae2f28300cbefdb60ac8a640a6ff43b03de6801b67` | 同上目录；解到 `${PERF_WORK_DIR}/build/libserverframe-1.2.12` |
| benchmark 套件 | FastDFS 仓库内 `benchmarks/`（6 个 C 程序 + `scripts/run_all_benchmarks.sh` + `scripts/generate_report.py`） | 源码树的 `benchmarks/`，编译后在原地运行 |
| 容器镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`，缺失时下载 |

三个源码包都先校验 SHA-256 再解包；校验失败直接终止，不复用半成品。测试数据由 benchmark 自身
生成（1 MB 上传文件、1 KiB–500 MB 随机大小文件），不依赖外部数据集。

运行路径由 Framework 传入并统一派生：`PERF_WORK_DIR` 为
`/home/runner/boostkit-perf/fastdfs/<version>/<arch>/<run-id>`，`RESULTS_DIR` 为
`.perf-output/Storage/fastdfs/<version>/<arch>/<run-id>`，`PERF_RUN_ID` 只允许
`[A-Za-z0-9._-]` 并参与容器名、label 和端口。tracker 端口取
`20000 + (cksum("${PERF_RUN_ID}") % 3000) * 10`，storage 端口为该值加 1，都在非特权段。

## 构建与容器

脚本读取 `openEuler-docker.<架构>.tar.xz` 和对应 `.sha256sum`，校验后执行 `docker load --input`，
再核对镜像架构与容器内系统版本。容器名为 `boostkit-fastdfs-<架构>-<运行 ID>`，label 为
`boostkit.fastdfs.run-id=<运行 ID>`。与 lance 一致：不限制容器 CPU、内存，不绑核；`nofile` 软硬
上限均为 65535。`${PERF_WORK_DIR}` 与 `${RESULTS_DIR}` 以原路径挂载，使用当前 Runner 用户的
UID/GID 和宿主机网络，不向宿主机安装 FastDFS。

下面是同时存在代理证书、`/home/runner/.gitconfig` 和源码离线目录时的容器启动命令；没有对应条件
时删掉那一行 `--mount`：

```bash
mkdir -p "${PERF_WORK_DIR}/home"
docker run --detach --name "${FASTDFS_CONTAINER_NAME}" \
  --label "boostkit.fastdfs.run-id=${PERF_RUN_ID}" --network=host \
  --ulimit nofile=65535:65535 \
  --user "$(id -u):$(id -g)" \
  --env "HOME=${PERF_WORK_DIR}/home" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  --mount "type=bind,source=/home/runner/software/anchors,target=/etc/pki/ca-trust/source/anchors,readonly" \
  --mount type=bind,source=/home/runner/.gitconfig,target=/home/runner/.gitconfig,readonly \
  --mount "type=bind,source=/home/runner/software/fastdfs,target=/home/runner/software/fastdfs,readonly" \
  "${FASTDFS_CONTAINER_IMAGE}" sleep infinity
```

有 `PERF_PROXY` 时挂载证书并 `update-ca-trust extract`，容器内命令与 `dnf` 使用该代理；没有代理时
不挂载证书、不注入代理。容器内 `openEuler.repo` 存在时改指 `repo.huaweicloud.com/openeuler`，
只改本次容器。Runner 必须能够访问 Docker daemon。

安装系统依赖（容器 root）：

```bash
dnf [--setopt=proxy=${PERF_PROXY}] install -y \
  gcc gcc-c++ make tar gzip xz git findutils which procps-ng curl coreutils
```

获取并校验三个源码包（Runner 用户，本地优先）：

```bash
mkdir -p "${PERF_WORK_DIR}/build"
for spec in \
  "libfastcommon-V1.0.84.tar.gz 1007b529dd45daef3e7c2bd1fef6e565b5df0a87e0d9606a55ee2ffac162de56" \
  "libserverframe-V1.2.12.tar.gz b4ce0ec5542a91173e6c7eae2f28300cbefdb60ac8a640a6ff43b03de6801b67" \
  "fastdfs-V6.15.4.tar.gz e707fb23c9c636dbcf031b958ddeddafc18baaa12f35c311c767705e88273a7b"; do
  set -- ${spec}
  name="$1"; sha="$2"
  if [[ -s "/home/runner/software/fastdfs/${name}" ]]; then
    cp "/home/runner/software/fastdfs/${name}" "${PERF_WORK_DIR}/build/"
  else
    curl -fsSL --retry 3 --connect-timeout 30 \
      -o "${PERF_WORK_DIR}/build/${name}" \
      "https://github.com/happyfish100/${name%%-*}/archive/refs/tags/V$(basename "${name}" .tar.gz | sed "s/.*-V//").tar.gz"
  fi
  printf '%s  %s\n' "${sha}" "${PERF_WORK_DIR}/build/${name}" | sha256sum -c -
  tar -xzf "${PERF_WORK_DIR}/build/${name}" -C "${PERF_WORK_DIR}/build"
done
```

按上游 `INSTALL` 的顺序编译安装：先 `libfastcommon`，再 `libserverframe`，最后 FastDFS。
`perl` 是 FastDFS `make.sh` 的必需依赖；benchmark 目录需要打一个只改测试工具的兼容补丁。编译在
`${PERF_WORK_DIR}` 内以 Runner 用户执行，`make.sh install` 与 `setup.sh` 需要容器 root（只写入
容器内 `/usr`、`/etc/fdfs`）：

```bash
cd "${PERF_WORK_DIR}/build/libfastcommon-1.0.84"
./make.sh clean && ./make.sh
./make.sh install                      # 容器 root

cd "${PERF_WORK_DIR}/build/libserverframe-1.2.12"
./make.sh clean && ./make.sh
./make.sh install                      # 容器 root

cd "${PERF_WORK_DIR}/build/fastdfs-6.15.4"
./make.sh clean && ./make.sh
./make.sh install                      # 容器 root
./setup.sh /etc/fdfs                   # 容器 root，生成 tracker/storage/client 配置样例
```

先打兼容补丁再编译 benchmark（Runner 用户）。补丁只改 `benchmarks/`：新增
`bench_compat.{c,h}`、给六个 `.c` 加一行 include、补 `Makefile` 的 include 路径与依赖。
上游套件引用的 `FDFSClient` / `fdfs_upload_by_buffer` 等接口在 FastDFS 6.15.4 中不存在，
不打补丁无法编译；被测 FastDFS 与三个库不受影响：

```bash
cd "${PERF_WORK_DIR}/build/fastdfs-6.15.4"
patch -p2 --batch < "${PERF_WORK_DIR}/build/benchmarks-compat.patch"
cd benchmarks
make
```

构建后核对版本：`fdfs_trackerd` 的输出或 `common/fdfs_global.c` 中的 `g_fdfs_version = {6, 15, 4}`
必须与 `6.15.4` 一致，同时确认 `fdfs_trackerd`、`fdfs_storaged`、`fdfs_monitor`、`fdfs_test`
和六个 benchmark 可执行文件都已生成，再写入 actual-version 文件：

```bash
fdfs_trackerd 2>&1 | head -n 3              # 版本或用法信息
ls /usr/bin/fdfs_trackerd /usr/bin/fdfs_storaged /usr/bin/fdfs_monitor /usr/bin/fdfs_test
ls "${PERF_WORK_DIR}/build/fastdfs-6.15.4/benchmarks"/benchmark_{upload,download,concurrent,small_files,large_files,metadata}
```

## 数据准备与测试

`start` 阶段基于 `/etc/fdfs/*.conf` 生成任务私有配置：tracker 用 `${PERF_WORK_DIR}/runtime/tracker`
作为 `base_path`，storage 用 `${PERF_WORK_DIR}/runtime/storage-base` 作为 `base_path`、
`${PERF_WORK_DIR}/runtime/storage` 作为 `store_path0`（两者分开，避免数据与日志目录混用），两者端口取任务派生端口，`tracker_server` 指向 `127.0.0.1:<tracker 端口>`。
FastDFS 的 storage 拒绝 loopback 的 `tracker_server`，因此 storage.conf 使用容器内
`hostname -I` 取到的非 loopback IPv4；tracker 与 benchmark 客户端仍走 `127.0.0.1`。
单盘环境按文档显式设置 `disk_reader_threads = 1`、`disk_writer_threads = 1`：

```bash
cd "${PERF_WORK_DIR}/runtime/conf"
sed -e "s|^base_path *=.*|base_path = ${PERF_WORK_DIR}/runtime/tracker|" \
    -e "s|^port *=.*|port = ${TRACKER_PORT}|" /etc/fdfs/tracker.conf > tracker.conf
sed -e "s|^base_path *=.*|base_path = ${PERF_WORK_DIR}/runtime/storage-base|" \
    -e "s|^store_path0 *=.*|store_path0 = ${PERF_WORK_DIR}/runtime/storage|" \
    -e "s|^port *=.*|port = ${STORAGE_PORT}|" \
    -e "s|^#*tracker_server *=.*|tracker_server = ${CONTAINER_IP}:${TRACKER_PORT}|" \
    -e "s|^disk_reader_threads *=.*|disk_reader_threads = 1|" \
    -e "s|^disk_writer_threads *=.*|disk_writer_threads = 1|" /etc/fdfs/storage.conf > storage.conf
sed -e "s|^#*tracker_server *=.*|tracker_server = ${CONTAINER_IP}:${TRACKER_PORT}|" \
    /etc/fdfs/client.conf > client.conf
```

依次启动 tracker 与 storage，用 `fdfs_monitor` 有界等待 storage 注册为 `ACTIVE`（最多 60 次、
间隔 2s），再做一次上传冒烟，确认返回 `group1/M00` 形式的 file_id：

```bash
fdfs_trackerd "${PERF_WORK_DIR}/runtime/conf/tracker.conf" start
fdfs_storaged "${PERF_WORK_DIR}/runtime/conf/storage.conf" start
fdfs_monitor "${PERF_WORK_DIR}/runtime/conf/client.conf" | grep ACTIVE
printf "Hello FastDFS on openEuler SP4\n" > /tmp/fastdfs_smoke.txt
fdfs_test "${PERF_WORK_DIR}/runtime/conf/client.conf" upload /tmp/fastdfs_smoke.txt
```

正式测试**不用**上游 `run_all_benchmarks.sh`：FastDFS 6.15.4 的 C 客户端不能在一个进程内多线程并发
（并发建连会 `EBADF` 崩溃），但独立进程并发稳定。因此由
`scripts/results/run_parallel_suite.py` 为每项基准启动 N 个 `--threads 1` 进程（默认 10），
把工作负载分摊到各进程，再合并成与 `run_all_benchmarks.sh` 相同结构的 JSON，供上游
`generate_report.py` 直接使用。负载规模与一键脚本一致：upload 1000×1 MB、download 1000 次、
concurrent 60s（每进程 1 用户）、小文件 10000 个（1–100 KB）、大文件 10 个（100–500 MB）、
元数据 10000 次，累计写入约 4–9 GB。磁盘不足 10 GB 的环境可设
`FASTDFS_RESET_BETWEEN_BENCHMARKS=1`，在每项基准之间清空 storage 数据并重启（`reset_storage.sh`）。

```bash
python3 software/Storage/fastdfs/scripts/results/run_parallel_suite.py \
  --exec-prefix "docker exec ${FASTDFS_CONTAINER_NAME}" \
  --binary-dir "${PERF_WORK_DIR}/build/fastdfs-6.15.4/benchmarks" \
  --tracker 127.0.0.1:${TRACKER_PORT} \
  --processes 10 \
  --output "${RESULTS_DIR}/benchmark_fastdfs_combined.json"
```

随后用上游 `generate_report.py` 生成 HTML 报告，并解析合并 JSON 为 Framework 指标：

```bash
python3 benchmarks/scripts/generate_report.py \
  --input "${RESULTS_DIR}/benchmark_fastdfs_combined.json" \
  --output "${RESULTS_DIR}/fastdfs_report.html"
python3 software/Storage/fastdfs/scripts/results/parse_fastdfs.py \
  --input "${RESULTS_DIR}/benchmark_fastdfs_combined.json" \
  --output "${RESULTS_DIR}/benchmark_fastdfs.json"
```

停止时先停止 storage 再停止 tracker，把 `runtime/tracker/logs`、`runtime/storage-base/logs` 与
`fdfs_monitor` 输出复制到 `${RESULTS_DIR}/diagnostics/`，然后按 label 删除本任务容器：

```bash
fdfs_storaged "${PERF_WORK_DIR}/runtime/conf/storage.conf" stop
fdfs_trackerd "${PERF_WORK_DIR}/runtime/conf/tracker.conf" stop
docker stop --time 30 "${FASTDFS_CONTAINER_NAME}"
docker rm "${FASTDFS_CONTAINER_NAME}"
```

容器不存在时安全返回；不执行 `docker prune`、不删除共享离线目录、不清空 `${RESULTS_DIR}`。

### 与上游示例的差异

| 差异 | 当前做法与原因 |
|---|---|
| 构建来源 | 文档用 `openeuler/fastdfs:6.15.4-oe2403sp3` 预构建镜像；本用例按仓库规范改用 openEuler 24.03 LTS SP4 官方镜像，在任务容器内从源码构建。依赖版本取上游 `INSTALL` 指定的 libfastcommon V1.0.84 与 libserverframe V1.2.12 （openEuler 官方镜像仓库的 `Storage/fastdfs/6.15.4/24.03-lts-sp4/Dockerfile` 用的是 V1.0.75/V1.2.5，但实测该组合无法编译 FastDFS 6.15.4：`tracker_proto.h` 引用未定义的 `IPV4_ADDRESS_SIZE`/`IPV6_ADDRESS_SIZE`） |
| 部署方式 | 文档用宿主机固定目录 `/data/fastdfs/storage` 与默认端口；本用例把数据放进任务私有 `runtime/`，端口按 run ID 派生，避免并行任务互相干扰 |
| 单盘参数 | 按文档显式设置 `disk_reader_threads = 1`、`disk_writer_threads = 1`（上游样例默认为 2/1），视为单盘环境适配，不视为调优 |
| 测试范围 | 文档 §5 列出三项分项命令，§6 要求一键跑全部并出报告；本用例按 §6 跑全部六项，负载规模沿用一键脚本默认值 |
| 并发模型 | 上游套件的 `--threads` 在 FastDFS 6.15.4 客户端上不可用（并发建连崩溃）；改为每项基准启动 10 个单线程进程并由 `run_parallel_suite.py` 合并。延迟分位按操作数加权合并，属近似值 |
| benchmark 补丁 | 上游套件引用的客户端 API 不存在，无法编译；补丁 `scripts/patches/benchmarks-compat.patch` 只改 `benchmarks/`（兼容层 + include + Makefile），被测软件不改。补丁 SHA-256 为 `856c85c93c84c16208f4109ef3b5a8c78e52cc92b969dd3c2972a7bd3a5ae452` |
| 成功率阈值 | `concurrent` 场景含 delete，允许成功率低于 100%；解析器默认阈值 95% |
| 上传重试 | 兼容层对上传做最多 3 次、间隔 50 ms 的重试，吸收存储单盘写队列瞬时打满引起的失败（aarch64 Run 47734064750 上 small_files 43.3%）；worker 的 stderr 会写到 `benchmark_fastdfs_combined.workers.log` 便于定位 |
| 连接复用 | 兼容层最初关闭了客户端连接池，于是每次上传都新建一条 storage 连接；10000 个小文件会把客户端临时端口耗在 TIME_WAIT 上，后面的基准连锁失败（aarch64 Run 47729081386：small_files 43.8%、large_files 0/10、metadata 1.8%，而上传总量仅 4.16 GB）。现在每个 worker 是独立进程，连接池在多进程下安全，已重新开启复用 |
| 磁盘 | 全量口径累计写入约 4–9 GB（upload 1 GB、concurrent 2–3 GB、small 0.5 GB、large 1–5 GB）。磁盘不足时可用 `FASTDFS_RESET_BETWEEN_BENCHMARKS=1` 在基准间清空 |
| 报告生成 | 文档在容器内执行 `python3 scripts/generate_report.py`；本用例在宿主机执行同一脚本（只读 JSON、输出 HTML），避免为容器额外安装 Python |
| 环境 | 文档基于 SP3 镜像；本用例统一为 SP4，与仓库其他用例一致 |
| benchmark 编译 | 上游 `benchmarks/Makefile` 只加 `-I../client -I../common`，但源码还引用 `tracker/`、`storage/` 头文件；编译时通过 `CFLAGS` 补上这两个 include 路径，不修改上游文件 |

## 结果与报告

| 结果 | 位置 | 用途 |
|---|---|---|
| 合并 JSON | `${RESULTS_DIR}/benchmark_fastdfs_combined.json` | 六项基准的原始结果，上游 `run_all_benchmarks.sh` 输出 |
| 分项 JSON | `${RESULTS_DIR}/raw/*.json` | 每项基准的单独结果，便于定位 |
| 原始日志 | `${RESULTS_DIR}/benchmark_fastdfs_raw.log` | 套件运行的标准输出与错误 |
| HTML 报告 | `${RESULTS_DIR}/fastdfs_report.html` | 上游 `generate_report.py` 生成的汇总视图 |
| 归一化指标 | `${RESULTS_DIR}/benchmark_fastdfs.json` | Framework 读取的指标 |

每个基准分别报告吞吐量与延迟，按基准名分组：upload/download/small_files 报
`throughput_mbps`（MB/s，越高越好）、`iops`（ops/s，越高越好）、`latency_mean_ms`（毫秒，越低
越好）和 `success_rate`（%，越高越好）；large_files 的延迟为 `latency_mean_s`（秒，越低越好）；
concurrent 报 `ops_per_second`；metadata 报 `ops_per_second` 与 `latency_mean_ms`。解析器要求
六项基准齐全、各字段为有限非负数，且每项 `success_rate` 不低于 99%，否则以非零退出，不生成
“成功”指标。

`parameters` 只记录套件固定负载（线程数、文件数、大小区间、并发时长等），不含 tracker 端口等
环境相关值；跨架构只配对同名指标，`parameters` 不一致时 `generate_comparison.py` 会报
`resolved workload parameters differ`。

## 独立执行

在仓库根目录运行；Runner 需具备 Docker 权限，测试期间保留足够的磁盘（全量口径累计写入约 4–9 GB）。

全量只在 Runner 上执行：

```bash
bash software/Storage/fastdfs/fastdfs_test.sh \
  --version 6.15.4 --variant base \
  --results-dir /home/runner/fastdfs-results
```

本地只做冒烟，不要跑全量：加 `FASTDFS_SUITE_QUICK=1`（每项基准用极小负载）和
`FASTDFS_SUITE_PROCESSES=2`，几分钟内验证构建、启停、六项基准与解析链路即可：

```bash
FASTDFS_SUITE_QUICK=1 FASTDFS_SUITE_PROCESSES=2 \
  bash software/Storage/fastdfs/fastdfs_test.sh --version 6.15.4 --variant base \
  --results-dir /tmp/fastdfs-smoke
```

独立入口依次构建、启动、测试、停止容器，并在结果目录写出 `results.json`、`status.json` 和
`report.md`。工作目录默认位于 `/home/runner/boostkit-perf/fastdfs/local-<运行 ID>/`，正常结束后
清理该私有目录；需要保留构建现场时加 `--keep-workdir`。Framework 分阶段调用时，目录由 Framework
分配，脚本不会清理 Framework 管理的目录。
