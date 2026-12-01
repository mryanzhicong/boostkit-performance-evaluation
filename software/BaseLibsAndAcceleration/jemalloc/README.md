# jemalloc 5.4.0 性能测试

本用例在 x86_64、aarch64 上分别构建 jemalloc 5.4.0，并使用
`malloc_benchmark` 测试三种模式。构建和测试均在本次任务的 openEuler 24.03 LTS SP4
私有容器内执行；容器使用宿主网络，不限制 CPU、内存或 NUMA，不修改宿主机的 jemalloc。

Framework 根据 `case.yaml` 依次调用构建、启动校验、测试和停止函数。同一个
`case.yaml` 服务两个变体：`base` 构建上游原版，`optimized` 构建 BoostKit 调优
分支并启用 `--with-lg-ngroup=1 --disable-stats`。`scripts/builders/base.sh` 是基础版
的完整构建脚本；`scripts/builders/optimized.sh` 是调优版的完整构建脚本，两者都在
本次任务的同一个私有容器内从零构建，调优版不依赖基础版产物，失败时不回退。
`scripts/stages/` 负责校验、运行和清理，`scripts/results/` 解析测试工具的原始输出。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务中的位置 |
|---|---|---|
| jemalloc（base） | 上游原版 5.4.0，不打补丁；优先读取 Runner 本地预置包，缺失时才从[官方发布页](https://github.com/jemalloc/jemalloc/releases/tag/5.4.0)下载 | 预置包：`/home/runner/software/jemalloc/jemalloc-5.4.0.tar.bz2`；私有安装目录：`${PERF_WORK_DIR}/jemalloc-install/` |
| jemalloc（optimized） | [BoostKit jemalloc 开发快照](https://gitcode.com/boostkit/jemalloc)，commit `6e99e7e65920f0e3bf6ed43b01f3a7e510f1fe1b`；仓库内自带 `sources/jemalloc-dev.zip`，构建不再依赖 GitCode 凭据。也可用 Runner 预置的 BoostKit 源码/归档覆盖。源码 commit、归档 SHA-256、manifest、编译选项均写入 `build_variant.json` | 默认归档：`software/HPC/jemalloc/sources/jemalloc-dev.zip`；预置归档：`/home/runner/software/jemalloc/jemalloc*boostkit*.tar.{xz,gz,bz2}`；预置源码树：`/home/runner/software/jemalloc/jemalloc-src/`；也可用 `JEMALLOC_SOURCE_ARCHIVE` 显式指定 |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取 `/home/runner/software/openEuler-24.03-LTS-SP4/`；缺失时下载到 `${PERF_WORK_DIR}` |
| `malloc_benchmark` | Runner 预置的可执行文件；当前未获得源码和版本号 | 预置于 `/home/runner/software/jemalloc/malloc_benchmark`，运行前复制到 `${PERF_WORK_DIR}/benchmark-tool/` |

两台 Runner 都必须把本机架构的 `malloc_benchmark` 放在上表的同一路径，
并赋予 Runner 用户读取和执行权限。脚本在启动阶段检查 ELF 架构，测试结果记录
工具二进制的 SHA-256。已收到的 `/root/malloc_benchmark` 是 x86_64 文件，不能放到
aarch64 Runner 直接运行。正式跨架构对比前，仍需确认两台机器预置的工具由同一源码
版本构建；SHA-256 因架构不同，不要求相等。

## jemalloc 获取、构建与容器启动

脚本先检查 Docker daemon。基础镜像归档
`openEuler-docker.<架构>.tar.xz` 和同名 `.sha256sum` 优先取上表的公共目录；缺失时
从官方地址下载。校验 SHA-256 后执行 `docker load`，核对镜像架构及容器内
openEuler 版本，不访问 Docker Hub。

每次构建使用容器 `boostkit-jemalloc-<架构>-<运行 ID>`。容器以 Runner 的 UID/GID
运行，把 `${PERF_WORK_DIR}` 原路径挂载进去；命令形态如下：

```bash
docker run --detach --name "${JEMALLOC_CONTAINER}" \
  --label "boostkit.jemalloc.run-id=${PERF_RUN_ID}" \
  --network=host --user "$(id -u):$(id -g)" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  "${JEMALLOC_IMAGE}" sleep infinity
```

正式工作流设置 `PERF_PROXY` 时，还会只读挂载
`/home/runner/software/anchors/` 到容器的 `/etc/pki/ca-trust/source/anchors/`，
在容器内执行 `update-ca-trust extract`，再仅在该容器内把 openEuler 仓库地址改为
`repo.huaweicloud.com/openeuler`。未设置代理时不挂载证书，也不更新信任库。
容器内使用 `dnf` 安装 GCC、Make、Tar、Bzip2 等构建依赖。

jemalloc 源码包先检查 `/home/runner/software/jemalloc/jemalloc-5.4.0.tar.bz2`；
该文件存在且非空时直接复制到本次私有目录，不发起源码下载。只有本地包缺失时，
才下载上表的官方发布包。脚本记录实际包的 SHA-256，解压后在容器内执行：

```bash
cd "${PERF_WORK_DIR}/jemalloc-5.4.0"
./configure --prefix="${PERF_WORK_DIR}/jemalloc-install"
make -j"$(nproc)"
make install
```

不加架构专用编译选项，不修改源码。构建后核对私有目录中的
`jemalloc-config --version` 为 5.4.0，且 `lib/libjemalloc.so.2` 存在。
构建成功后保留同一个容器和本次私有工作目录。start 阶段检查该容器仍在运行、
任务标签匹配、库文件可在容器内访问；test 阶段直接复用它，
不会重新执行 `docker load` 或 `docker run`。构建失败时脚本清理已创建的容器。

## 调优版（optimized）构建

`dispatch.sh` 在 `PERF_VARIANT=optimized` 时调用 `scripts/builders/optimized.sh` 的
`build_jemalloc_optimized`，仍使用同一个 `case.yaml`、容器和测试工具。调优版不会先跑
基础版，也不读取基础版的 `jemalloc-install`；基础版也不会继承调优参数或环境变量。

调优源码是 [BoostKit jemalloc](https://gitcode.com/boostkit/jemalloc) 的开发快照，
commit 为 `6e99e7e65920f0e3bf6ed43b01f3a7e510f1fe1b`。为避免 Runner 访问 GitCode
时需要凭据，仓库内自带 `software/HPC/jemalloc/sources/jemalloc-dev.zip`
（SHA-256 `fc070f2e3c2ef6f23edd5d0f2e55c96eaa94f32820b7a49c40285400f06de419`），
默认直接使用该归档。按以下顺序选择一个源码输入，找到即停止：

1. `JEMALLOC_SOURCE_ARCHIVE`，默认仓库内 `sources/jemalloc-dev.zip`；
   显式设为空字符串可跳过；
2. `JEMALLOC_OFFLINE_SOURCE_DIR`（默认 `/home/runner/software/jemalloc/jemalloc-src`）
   下的源码树，需含 `configure` 或 `configure.ac`；
3. `/home/runner/software/jemalloc/` 下唯一匹配
   `jemalloc*boostkit*.tar.{xz,gz,bz2}` 的归档；
4. 以上都没有时，在容器内 `git clone "${JEMALLOC_REPOSITORY}"`，默认
   `https://gitcode.com/boostkit/jemalloc.git`；可用 `JEMALLOC_REF` 指定分支，
   用 `JEMALLOC_COMMIT` 固定 commit。该仓库当前是私有/受限仓库，需要只读凭据，
   通常只作为离线归档缺失时的兜底。

第 3 步只匹配文件名含 `boostkit` 的归档，避免误选基础版使用的上游
`jemalloc-5.4.0.tar.bz2`。如果 Runner 只预置了一个未带 `boostkit` 字样的调优包，
必须通过 `JEMALLOC_SOURCE_ARCHIVE` 或 `JEMALLOC_OFFLINE_SOURCE_DIR` 显式指定。
所有源码复制/解压/克隆都发生在本次私有工作目录，不修改共享预置目录。

zip 归档用 `unzip` 解压；其他归档用 `tar -xf`。该开发快照没有 `configure`，
构建器会先执行 `autogen.sh`。它还缺少被 `.gitignore` 忽略的 `VERSION` 文件，
构建器会在源码树中写入 `5.4.0-0-g6e99e7e65920f0e3bf6ed43b01f3a7e510f1fe1b`，
并在 `build_variant.json` 的 `source.version_seeded` 中记录这一事实。

容器内安装 GCC、Make、Tar、Bzip2、Gzip、XZ、Coreutils、Autoconf、Automake、Libtool、M4；
zip 归档时再安装 `unzip`，需要 `git` 时再安装 `git`。源码没有 `configure` 但有 `autogen.sh` 时先执行 `bash ./autogen.sh`。
实际构建命令为：

```bash
cd "${PERF_WORK_DIR}/jemalloc-src"
./configure --prefix="${PERF_WORK_DIR}/jemalloc-install" \
  --with-lg-ngroup=1 --disable-stats
make -j"$(nproc)"
make install
```

构建后必须同时通过以下检查，任一项失败都返回非零，不写成功的
`build_variant.json`，也不回退基础版：

- `configure` 日志不得出现 `unrecognized option`。autoconf 对未知的 `--with-*`
  只警告，必须显式拒绝，防止上游 5.4.0 静默忽略 `--with-lg-ngroup`；
- `${PERF_WORK_DIR}/jemalloc-install/bin/jemalloc-config --version` 去掉 `-` 后缀后
  必须等于 `5.4.0`；
- `jemalloc-config --config` 必须同时包含 `--with-lg-ngroup=1` 和 `--disable-stats`；
- 用 `gcc -E -dM -include jemalloc/internal/sc.h` 读取宏，`SC_LG_NGROUP`（或它引用的
  `LG_NGROUP`）必须等于 `1`；
- 在容器内以 `LD_PRELOAD=<私有库>` 启动子进程，`/proc/<pid>/maps` 必须命中本次
  私有安装路径的 `libjemalloc.so.2`；
- 编译并运行 `mallctl` 探针，在
  `MALLOC_CONF="abort_conf:true,oversize_threshold:0"` 下必须读到
  `opt.oversize_threshold=0` 和 `opt.abort_conf=1`。

构建阶段把运行配置写到 `${PERF_WORK_DIR}/jemalloc-runtime.env`，内容为
`JEMALLOC_VARIANT=optimized`、`JEMALLOC_LIB`、`JEMALLOC_MALLOC_CONF` 和
`JEMALLOC_RUNTIME_CHECK`。start 阶段据此校验库与探针；test 阶段据此给三条
benchmark 命令加上 `MALLOC_CONF`，并再次运行探针。基础版没有这个文件，test 阶段
保持原来的 `LD_PRELOAD` 命令，不注入 `MALLOC_CONF`。

调优来源和验证证据写在 `build_variant.json` 的顶层，内容包括源码 kind、repository、
ref、commit、tree、branch、归档 SHA-256、源码树 manifest SHA-256、编译器、镜像、
configure 选项/摘要、安装路径、库 SHA-256、运行时环境及验证结果。`parameters` 只保留
`{"variant":"optimized"}`，保证跨架构配对时参数一致。

独立核查调优构建：

```bash
bash software/HPC/jemalloc/scripts/builders/optimized.sh \
  --architecture aarch64 --run-id local-opt-1

bash software/HPC/jemalloc/scripts/stages/test.sh \
  --architecture aarch64 --run-id local-opt-1 \
  --results-dir /home/runner/boostkit-perf/jemalloc/5.4.0/aarch64/local-opt-1/results

PERF_RUN_ID=local-opt-1 EXPECTED_ARCH=aarch64 \
  bash software/HPC/jemalloc/scripts/stages/stop.sh
```

正式工作流选择 `variant=optimized`。调优结果按仓库规则持久化到版本目录下的
`optimized/`，只与另一架构的 optimized 结果比较，不更新基础版 baseline。

已知限制：开发机没有 Docker daemon，因此本地只完成脚本与静态检查；Runner 上的
容器构建与 benchmark 仍需由正式流水线验证。开发快照不是 Git 仓库，`source.tree`
和 `branch` 为空，commit 取自 zip comment；`source.version_seeded=true` 时版本号来自
构建器写入的 `VERSION`，不是上游发布标签。若 Runner 需要改用其他 BoostKit
源码，请预置源码包或源码树，并用 `JEMALLOC_SOURCE_ARCHIVE`/
`JEMALLOC_OFFLINE_SOURCE_DIR` 指定；git 兜底需要 GitCode 只读凭据。

## 数据与运行顺序

本用例不需要外部数据集。测试阶段复用 build 创建的容器，把预置工具复制到
本次工作目录；先验证 `LD_PRELOAD` 确实加载本次构建的 `libjemalloc.so.2`，
再在容器内依次执行：

```bash
LD_PRELOAD="${PERF_WORK_DIR}/jemalloc-install/lib/libjemalloc.so.2" \
  "${PERF_WORK_DIR}/benchmark-tool/malloc_benchmark" -mode 0 -threads 384 -affinity 0
LD_PRELOAD="${PERF_WORK_DIR}/jemalloc-install/lib/libjemalloc.so.2" \
  "${PERF_WORK_DIR}/benchmark-tool/malloc_benchmark" -mode 1 -threads 384 -affinity 0
LD_PRELOAD="${PERF_WORK_DIR}/jemalloc-install/lib/libjemalloc.so.2" \
  "${PERF_WORK_DIR}/benchmark-tool/malloc_benchmark" -mode 2 -threads 384 -affinity 0
```

三种模式分别是工具输出标示的 All-To-All、Producer & Consumer、Isolated
Threads。每种模式只跑一轮，使用工具默认的对象数量、大小范围、epochs、ages
等参数；`-affinity 0` 不由工具绑核。任一模式退出失败或缺少最终汇总行时，
整个测试失败，不生成部分成功的报告。测试成功后容器保持运行，Framework 的
stop 阶段只移除带本次任务标签的容器；测试失败时脚本提前清理该容器。
原始日志保留在结果目录。

## 指标与产物

解析每个模式最后一行 `Mode: ..., Time: ..., Average RSS: ..., Max RSS: ...,
Average speed: ..., Max speed: ...`，每个模式要求恰好一行。

| 指标 | 原始输出字段 | 单位 | 方向 |
|---|---|---|---|
| 平均速度 | `Average speed` | score | 越大越好 |
| 最大速度 | `Max speed` | score | 越大越好 |
| 耗时 | `Time` | s | 越小越好 |
| 平均驻留内存 | `Average RSS` | GB | 越小越好 |
| 最大驻留内存 | `Max RSS` | GB | 越小越好 |

三种模式各 5 项，共 15 项，报告按 `mode_0`、`mode_1`、`mode_2` 分组。
当前二进制未标明 `speed` 的物理单位，所以报告仅写 `score`，不能解释成
MB/s 或 ops/s。内存和耗时作为辅助对比项；原始输出中的 `Sequence` 数据保留在日志，
不重复列入报告。

| 产物 | 内容 |
|---|---|
| `benchmark_mode_0.log`、`benchmark_mode_1.log`、`benchmark_mode_2.log` | 三种模式的完整原始输出 |
| `benchmark_jemalloc.json` | 15 项指标、384 线程、关闭绑核及工具 SHA-256 |
| `build_variant.json` | 实际构建类型；基础版为 `base`，调优版为 `optimized`，并含调优来源与验证证据 |
| `normalized_result.json`、`report.md` | Framework 校验后生成的标准结果与单架构报告 |

如需在 Runner 上单独核查构建和测试，先从仓库根目录执行：

```bash
bash software/HPC/jemalloc/scripts/builders/base.sh \
  --architecture aarch64 --run-id local-check-1

bash software/HPC/jemalloc/scripts/stages/test.sh \
  --architecture aarch64 --run-id local-check-1 \
  --results-dir /home/runner/boostkit-perf/jemalloc/5.4.0/aarch64/local-check-1/results

PERF_RUN_ID=local-check-1 EXPECTED_ARCH=aarch64 \
  bash software/HPC/jemalloc/scripts/stages/stop.sh
```

这些是构建、测试阶段的独立核查入口，不会自动生成 Framework 报告；正式报告由
Workflow 的 Framework 阶段生成。当前已用 x86_64 工具的极小参数验证真实输出可解析，
并用构造的两架构结果贯通 Framework 标准化、跨架构比较及汇总报告生成；
尚未在两台 Runner 上完成容器实测。
