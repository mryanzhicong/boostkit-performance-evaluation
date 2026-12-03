# jemalloc 5.4.0 调优版（optimized，x86_64/aarch64）

本文件只描述 `optimized` 变体：用 [BoostKit jemalloc](https://gitcode.com/boostkit/jemalloc)
开发快照构建，configure 启用 `--with-lg-ngroup=1 --disable-stats`，运行期再注入
`MALLOC_CONF="abort_conf:true,oversize_threshold:0"`。与基础版（`base`）的唯一差异是
源码输入与构建/激活方式；容器、`malloc_benchmark` 工具、测试命令、数据、三种模式、
单轮运行（无预热，工具默认采样参数）、指标定义与解析器都与基础版共用，见主
[README.md](README.md)。

`case.yaml` 的同一组阶段服务两个变体：`PERF_VARIANT=optimized` 时由
`scripts/builders/dispatch.sh` 调用 `scripts/builders/optimized.sh` 的
`build_jemalloc_optimized`；`base` 变体在预检 `malloc_benchmark` 后调用
`scripts/builders/base.sh`，其他未知变体返回 10。调优版不先跑基础版，
不读取基础版的 `jemalloc-install`；基础版也不继承调优参数、`MALLOC_CONF` 或运行时 marker。
构建架构必须与 Runner 本机一致，镜像架构与 openEuler 版本校验与基础版相同。

## 调优输入与来源

| 项目 | 值 |
|---|---|
| 源码仓库 | [gitcode.com/boostkit/jemalloc](https://gitcode.com/boostkit/jemalloc) |
| 代码形态 | 开发快照；默认归档不带 `.git` 元数据，`source.tree`、`source.branch` 为空 |
| commit | `6e99e7e65920f0e3bf6ed43b01f3a7e510f1fe1b` |
| 默认归档 | `software/BaseLibsAndAcceleration/jemalloc/sources/jemalloc-dev.zip`，SHA-256 `fc070f2e3c2ef6f23edd5d0f2e55c96eaa94f32820b7a49c40285400f06de419` |
| 归档结构 | 574 个 zip 条目，单一根目录 `jemalloc-dev/`；zip comment 为上述 commit |
| 补丁 | 无。调优不是给上游 5.4.0 打补丁，而是改用 BoostKit 分支并打开两个 configure 选项 |
| 替换依赖 | 无；编译依赖均为容器内 openEuler `dnf` 包 |
| 离线目录 | `JEMALLOC_OFFLINE_DIR`（默认 `/home/runner/software/jemalloc`） |
| 适用架构 | x86_64、aarch64，且必须与 Runner 本机架构一致 |

选择 BoostKit 分支的原因：上游 5.4.0 没有 `--with-lg-ngroup` 选项，autoconf 对未知的
`--with-*` 只打印 `unrecognized option` 警告而不报错，直接给上游打这两个选项会“构建成功但
参数被静默忽略”。因此必须用 BoostKit 源码，并在构建阶段把该警告当成失败（见下文生效检查）。

源码输入按以下顺序选择，命中即停止（`jemalloc_select_source`）：

1. `JEMALLOC_SOURCE_ARCHIVE`（默认仓库内 `sources/jemalloc-dev.zip`；显式设为空字符串可跳过本步）；
2. `JEMALLOC_OFFLINE_SOURCE_DIR`（默认 `${JEMALLOC_OFFLINE_DIR}/jemalloc-src`）下的源码树，
   需含 `configure` 或 `configure.ac`；
3. `JEMALLOC_OFFLINE_DIR` 下唯一匹配 `jemalloc*boostkit*.tar.{xz,gz,bz2,tgz}` 的归档；
   匹配到多个时返回 30，要求显式指定；
4. 以上都没有时在容器内 `git clone "${JEMALLOC_REPOSITORY}"`（默认
   `https://gitcode.com/boostkit/jemalloc.git`），用 `JEMALLOC_REF`（默认 `master`）
   指定分支、`JEMALLOC_COMMIT` 固定 commit。该仓库当前是私有/受限仓库，需要只读凭据，
   只作为离线归档缺失时的兜底。

第 3 步只匹配文件名含 `boostkit` 的归档，避免误选基础版使用的上游
`jemalloc-5.4.0.tar.bz2`；只有一个未带 `boostkit` 字样的调优包时，必须用
`JEMALLOC_SOURCE_ARCHIVE` 或 `JEMALLOC_OFFLINE_SOURCE_DIR` 显式指定。
所有源码复制/解压/克隆都发生在本次私有工作目录，不修改共享预置目录。

来源核实：归档 SHA-256 由构建器重算并写入 `build_variant.json` 的
`optimization.source.archive_sha256`；zip comment 必须是 40 位十六进制，才作为 commit
写入 `source.commit`。归档没有 `VERSION` 文件（上游 `.gitignore` 忽略该文件），构建器在
源码树写入 `VERSION` 并置 `source.version_seeded=true`，内容形如
`5.4.0-0-g<commit>`；commit 解析不到时 gid 部分写 40 个 `0`。`tests/test_optimized_builder.py`
覆盖默认归档、commit/版本派生、源码选择顺序和 `parameters` 稳定性。

## 构建（容器内实际命令）

构建入口 `scripts/builders/optimized.sh` 自带参数解析，可独立运行；Framework 通过
`dispatch.sh` 调用 `build_jemalloc_optimized`。容器名、镜像加载、代理证书挂载、容器内
换源与基础版相同（`boostkit-jemalloc-<架构>-<运行 ID>`，以 Runner 的 UID/GID 运行，
`--network=host`，把 `${PERF_WORK_DIR}` 原路径挂进容器）。工作目录默认
`/home/runner/boostkit-perf/jemalloc/5.4.0/<架构>/<运行 ID>`，结果目录默认
`<工作目录>/results`；构建开始时先删除结果目录里上一轮可能残留的 `build_variant.json`
和工作目录里的 `jemalloc-runtime.env`，避免旧的成功标记留存。

以下命令形态与脚本一致（脚本用 `jemalloc_container_exec` 执行，设置 `PERF_PROXY` 时会
附带 `http_proxy`/`https_proxy` 环境变量）：

```bash
# 1. 依赖（只有这一步用 root）
docker exec --user 0 "${JEMALLOC_CONTAINER}" dnf install -y \
  --setopt=install_weak_deps=False --setopt=tsflags=noscripts \
  gcc make tar bzip2 gzip xz coreutils autoconf automake libtool m4 perl \
  unzip   # 仅 zip 归档时追加；git 兜底时改为追加 git
docker exec --user 0 "${JEMALLOC_CONTAINER}" ldconfig

# 2. 解压仓库内归档到私有工作目录（归档在工作目录外时先复制）
docker exec "${JEMALLOC_CONTAINER}" mkdir -p "${PERF_WORK_DIR}/jemalloc-extract"
docker exec "${JEMALLOC_CONTAINER}" unzip -q \
  "${PERF_WORK_DIR}/jemalloc-source/jemalloc-dev.zip" \
  -d "${PERF_WORK_DIR}/jemalloc-extract"
# 解压后整体移动为 ${PERF_WORK_DIR}/jemalloc-src

# 3. 归档没有 configure，先生成；随后写入 VERSION（仅当源码树缺该文件）
docker exec "${JEMALLOC_CONTAINER}" bash -c 'cd "$1" && bash ./autogen.sh' _ \
  "${PERF_WORK_DIR}/jemalloc-src"

# 4. 配置、编译、安装（选项来自 common.sh 的 JEMALLOC_CONFIGURE_OPTIONS）
docker exec "${JEMALLOC_CONTAINER}" env \
  JEMALLOC_SRC_DIR="${PERF_WORK_DIR}/jemalloc-src" \
  JEMALLOC_PREFIX="${PERF_WORK_DIR}/jemalloc-install" \
  bash -c 'cd "$JEMALLOC_SRC_DIR" && exec bash ./configure --prefix="$JEMALLOC_PREFIX" \
    --with-lg-ngroup=1 --disable-stats'
docker exec "${JEMALLOC_CONTAINER}" env JEMALLOC_SRC_DIR="${PERF_WORK_DIR}/jemalloc-src" \
  bash -c 'cd "$JEMALLOC_SRC_DIR" && make -j"$(nproc)"'
docker exec "${JEMALLOC_CONTAINER}" env JEMALLOC_SRC_DIR="${PERF_WORK_DIR}/jemalloc-src" \
  bash -c 'cd "$JEMALLOC_SRC_DIR" && make install'
```

依赖按输入追加：zip 归档加 `unzip`，git 兜底加 `git`；安装后校验 `gcc`、`make`、`tar`
可用。源码树 manifest（排除 `.git`、`autom4te.cache`，逐文件 SHA-256 汇总）在
`autogen.sh` 之后、`configure` 写入构建产物之前计算，所以指纹只覆盖输入源码。

失败语义：参数、run ID、工作目录、结果目录不合法返回 10；架构不符或源码/安装目录已存在
返回 20；Docker 不可用、镜像校验、容器内依赖安装、源码复制/解压/克隆、manifest 计算
失败返回 30；容器启动失败或同名容器已存在、`autogen.sh`、`configure`、`make`、
`make install` 以及任一生效检查失败返回 40。
构建失败时清理容器，不写成功的 `build_variant.json`，也不回退基础版。

`build_variant.json` 的 `parameters` 只保留稳定参数 `{"variant":"optimized"}`，其余证据
分两层：`optimization`（`configure_options`/`configure_summary`/`install_dir`/`library_sha256`/
`runtime_environment`/`source` 全量来源信息）和 `verification`（`preload`、
`stats_disabled`、`lg_ngroup`、`runtime_check` 及三个日志文件名）。

## 生效检查

编译成功只说明源码能构建，不代表调优参数生效——上游 autoconf 会静默忽略未知的
`--with-*`。因此构建阶段必须同时通过以下检查，任一项失败都返回 40：

1. `results/jemalloc-configure.log` 不含 `unrecognized option`（含复数形式）；命中即说明
   源码输入不是 BoostKit 分支，拒绝继续；
2. `${PERF_WORK_DIR}/jemalloc-install/bin/jemalloc-config --version` 去掉 `-` 后缀后必须
   等于 `5.4.0`；
3. `jemalloc-config --config` 必须同时包含 `--with-lg-ngroup=1`（或
   `--with-lg-ngroup 1`）和 `--disable-stats`；
4. 用 `gcc -E -dM -x c $(jemalloc-config --cppflags) -I<源码>/include
   -include jemalloc/internal/sc.h /dev/null` 读取宏，`SC_LG_NGROUP`（或它引用的
   `LG_NGROUP`）必须解析为 `1`；输出存 `results/jemalloc-ngroup-macros.txt`；
5. 在容器内以 `LD_PRELOAD=<私有库>` 启动子进程，`grep -F "$LD_PRELOAD" /proc/$$/maps`
   必须命中本次私有安装路径的 `libjemalloc.so.2`（库在 `lib/` 或 `lib64/`）；证据存
   `results/jemalloc-preload-check.txt`；
6. 编译并运行 `mallctl` 探针 `jemalloc-tools/jemalloc_runtime_check`（`gcc -O2`，
   链接 `jemalloc-config --libs`，`rpath` 指向私有 libdir），在
   `MALLOC_CONF="abort_conf:true,oversize_threshold:0"` 下必须读到
   `opt.oversize_threshold=0` 和 `opt.abort_conf=1`；日志存
   `results/jemalloc-runtime-check.txt`。

构建成功后把运行配置写到 `${PERF_WORK_DIR}/jemalloc-runtime.env`，内容为
`JEMALLOC_VARIANT=optimized`、`JEMALLOC_LIB`、`JEMALLOC_MALLOC_CONF` 和
`JEMALLOC_RUNTIME_CHECK`。start 阶段据此校验变体名、库是否在本任务私有目录、探针是否
可执行；test 阶段据此给三条 benchmark 命令加上 `MALLOC_CONF`，并在正式压测前再运行
一次探针。基础版没有这个文件，test 阶段保持原来的 `LD_PRELOAD` 命令，不注入
`MALLOC_CONF`。

## 运行

Framework 选择 `variant=optimized`，仍走 `case.yaml` 的 build → start → test → stop，
测试命令、线程数与基础版完全相同（三种模式各一条，`-threads 384 -affinity 0`），差别只在
库路径来自 `jemalloc-runtime.env`、命令额外带 `MALLOC_CONF`。调优结果按平台规则持久化到
版本目录下的 `optimized/`，并固定 `update_baseline=false`：Framework 明确拒绝 optimized
结果更新基础版 `baseline.json`，调优结果只与另一架构的 optimized 结果配对，不与 base 混合。

独立核查调优构建与测试（在仓库根目录执行，架构必须与主机一致；独立入口没有
`--variant` 参数，`builders/optimized.sh` 本身就是 optimized 构建）：

```bash
bash software/BaseLibsAndAcceleration/jemalloc/scripts/builders/optimized.sh \
  --architecture aarch64 --run-id local-opt-1

bash software/BaseLibsAndAcceleration/jemalloc/scripts/stages/test.sh \
  --architecture aarch64 --run-id local-opt-1 \
  --results-dir /home/runner/boostkit-perf/jemalloc/5.4.0/aarch64/local-opt-1/results

PERF_RUN_ID=local-opt-1 EXPECTED_ARCH=aarch64 \
  bash software/BaseLibsAndAcceleration/jemalloc/scripts/stages/stop.sh
```

独立入口不会生成 Framework 报告；正式报告由 Workflow 的 Framework 阶段生成。

## 结果与比较口径

- 只比较 **x86_64 optimized 与 aarch64 optimized**；不生成同架构 base→optimized 的前后
  对照，也不把 base 的数值当作调优前基线，原因是两者源码与编译选项不同。
- 指标定义与主 README 完全一致：三种模式各 5 项（`Average speed`、`Max speed`、`Time`、
  `Average RSS`、`Max RSS`），共 15 项，按 `mode_0`、`mode_1`、`mode_2` 分组，方向不变；
  `scripts/results/parse_benchmark.py` 不区分变体。
- 结果目录包含 `benchmark_mode_{0,1,2}.log`、`benchmark_jemalloc.json`，调优版另有
  `build_variant.json`（含 `optimization` 与 `verification` 证据）、`jemalloc-configure.log`、
  `jemalloc-build.log`、`jemalloc-ngroup-macros.txt`、`jemalloc-preload-check.txt`、
  `jemalloc-runtime-check.txt`；Framework 再生成 `normalized_result.json` 与 `report.md`。
- 报告只呈现两侧 optimized 的实测值，不写死加速比；正式数值以流水线在 Runner 上的实际
  运行为准。

## 与基础版的差异 / 不变项

| 项目 | 基础版（`base`） | 调优版（`optimized`） |
|---|---|---|
| 源码 | 上游 5.4.0 `jemalloc-5.4.0.tar.bz2`，优先 Runner 预置包 | BoostKit 开发快照，优先仓库内 `sources/jemalloc-dev.zip` |
| 源码处理 | `tar -xjf` 后直接用现成 `configure` | `unzip`/`tar -xf`，无 `configure` 时先 `autogen.sh`，缺 `VERSION` 时写入 |
| configure 选项 | 无额外选项 | `--with-lg-ngroup=1 --disable-stats` |
| 构建依赖 | `gcc make tar bzip2 coreutils` | 上述基础上加 `gzip xz autoconf automake libtool m4 perl`，zip 加 `unzip`、git 兜底加 `git` |
| 运行期激活 | 只设 `LD_PRELOAD` | 额外 `MALLOC_CONF="abort_conf:true,oversize_threshold:0"` + `mallctl` 探针 + `jemalloc-runtime.env` marker |
| `build_variant.json` | `{"variant":"base","parameters":{"variant":"base"}}` | `optimization`/`verification` 全量来源与生效证据，`parameters` 仍只有 `{"variant":"optimized"}` |

不变项：容器与镜像校验、`malloc_benchmark` 工具与 ELF 架构检查、三种模式与线程数
（384）、`-affinity 0`、单轮运行与工具默认参数、15 项指标定义、解析器、结果目录结构
（调优版多出的构建日志除外）、stop 阶段只清理带本次任务标签的容器。

## 已知限制

- 只能构建 Runner 本机架构；跨架构对比需要 x86_64 与 aarch64 各跑一次 optimized。
- 开发机没有 Docker daemon，本地只完成脚本与静态检查；容器构建与 benchmark 仍需由正式
  流水线在 Runner 上验证。
- 开发快照不是 Git 仓库：`source.tree`、`source.branch` 为空，commit 取自 zip comment；
  `source.version_seeded=true` 时版本号来自构建器写入的 `VERSION`，不是上游发布标签。
- 需要改用其他 BoostKit 源码时，请预置源码包或源码树，并用 `JEMALLOC_SOURCE_ARCHIVE`/
  `JEMALLOC_OFFLINE_SOURCE_DIR` 指定；git 兜底需要 GitCode 只读凭据。
- 调优版与基础版不可直接前后对照（源码与编译选项不同），跨架构 optimized 对比同时包含
  平台差异，本用例不据此声明加速比。
- 依赖 Runner 预置的 `malloc_benchmark`：优化构建脚本本身不检查该工具，start 阶段缺失时
  返回 40，test 阶段缺失时返回 30，并在启动前校验 ELF 架构与请求架构一致。
- 若 configure 日志出现 `unrecognized option`，说明源码输入不是 BoostKit 分支，构建
  直接失败（40），不会“带病”写出 `build_variant.json`。

## 参考

- 主 README（基础版容器、构建、数据、测试命令、指标与产物）：[README.md](README.md)
- BoostKit jemalloc 源码：<https://gitcode.com/boostkit/jemalloc>
- 仓库内调优归档：`software/BaseLibsAndAcceleration/jemalloc/sources/jemalloc-dev.zip`
- 上游 jemalloc 5.4.0 发布页：<https://github.com/jemalloc/jemalloc/releases/tag/5.4.0>
- 构建脚本：`scripts/builders/optimized.sh`、`scripts/builders/dispatch.sh`、`scripts/common.sh`；
  测试脚本：`scripts/stages/start.sh`、`scripts/stages/test.sh`、`scripts/stages/stop.sh`；
  解析器：`scripts/results/parse_benchmark.py`
