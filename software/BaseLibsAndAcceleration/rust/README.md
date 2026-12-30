# Rust 1.99.1 性能测试

本用例在 x86_64、aarch64 Runner 上分别部署 Rust 官方预编译工具链
（rustc + cargo，static.rust-lang.org 发布），使用 Rust 官方性能基准套件
[rustc-perf](https://github.com/rust-lang/rustc-perf)（perf.rust-lang.org 的采集器）
的本地模式进行开箱性能对比，不从源码编译 Rust，不做任何绑核或调优。
**构建与测试全部在 openEuler 24.03 LTS SP4 容器内运行**（基镜像与用法参照 MySQL
用例），容器不绑核、不绑 NUMA、使用宿主机网络；源码、构建产物和结果目录通过 bind
mount 保存在宿主机本次任务目录。

软件入口为 `rust_test.sh`。Framework 通过 `case.yaml` 分别调用构建、启动、测试和
停止阶段；直接执行入口脚本也使用这些阶段函数。基础版构建位于
`scripts/builders/base.sh`，公共路径在 `scripts/common.sh`，结果解析位于
`scripts/results/`。工作流可选择 `base` 或 `optimized`，默认 `base`。

调优版（`optimized`）的来源、构建与生效检查见 [README.optimize.md](README.optimize.md)。

## 软件与测试工具

| 项目 | 来源与版本 | 位置 |
|---|---|---|
| Rust | 官方 [static.rust-lang.org/dist](https://static.rust-lang.org/dist/) 预编译 `rust-1.99.1-<目标三元组>.tar.xz` | 宿主机优先读取 `/home/runner/software/rust/`，缺失时下载并校验；容器内经 tarball 自带 `install.sh` 安装到 `${PERF_WORK_DIR}/rust-install` |
| rustc-perf | 上游仓库固定提交 `9fa958a70781ab8abe5ee9e0875f0a9a62ecb20c`（collector 版本 0.1.0） | 容器内 `git fetch --depth 1` 到 `${PERF_WORK_DIR}/rustc-perf`；也可预置 `/home/runner/software/rust/rustc-perf-<提交>.tar.gz` |
| 测量基础设施 | rustc-perf 自带的 `collector`、`rustc-fake`、`benchlib` | 容器内由被测工具链以 `cargo build -p collector --release --locked` 构建 |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载；SHA-256 校验后 `docker load` |

容器内通过 `dnf` 安装缺失的构建依赖：`git`、`curl`、`tar`、`xz`、`gcc`、`gcc-c++`、
`make`、`cmake`、`openssl-devel`（部分基准的 `openssl-sys` 与 collector 的 rustls
依赖需要）、`zlib-devel`、`perl`、`pkgconf`、`python3`、`perf`、`findutils`、`sed`、
`coreutils`、`diffutils`、`which`。容器内仓库切换为华为云 openEuler 镜像；启用
`PERF_PROXY` 时，容器挂载代理 CA 证书目录并执行 `update-ca-trust extract`，`git`、
`cargo` 与 `dnf` 的下载都通过代理。

未设置 `PERF_PROXY` 的直连 Runner（Blue）不能访问境外站点，因此 Rust 发行包默认改用
中科大镜像 `https://mirrors.ustc.edu.cn/rust-static/dist`，任务私有 `CARGO_HOME`
写入 `config.toml`，把 crates.io 替换为中科大 sparse 镜像
`sparse+https://mirrors.ustc.edu.cn/crates.io-index/`；设置 `PERF_PROXY` 时仍使用
官方 `static.rust-lang.org` 与 crates.io。两者都可用 `RUST_RELEASE_BASE`、
`RUST_CARGO_MIRROR_INDEX` 覆盖。

下载统一走 `download_rust_dist`：按 `RUST_DIST_MIRRORS`（默认
`RUST_RELEASE_BASE` → `https://mirrors.sjtug.sjtu.edu.cn/rust-static/dist` →
`https://static.rust-lang.org/dist`）依次尝试，单个源持续低于 300 KB/s 超过 45 秒
就换源，`--continue-at -` 让换源/重试从已下载的字节继续；共享 Runner 上出现过
中科大镜像掉到 ~12 KB/s、252 MB 源码包跑 3 小时以上的情况，所以这一步必须有
速度下限和备用源。

collector 通过 Linux `perf` 采集用户态硬件计数器（`instructions:u`、`cycles:u`），
因此容器额外授予 `PERFMON` capability；Runner 仍需保持
`kernel.perf_event_paranoid` 不超过 2（默认值即可，本用例不改内核参数）。

## 容器

每个任务创建且仅创建一个私有容器 `boostkit-rust-<架构>-<run-id>`，带
`boostkit.rust.run-id=<run-id>` 归属标签。启动方式：

```bash
docker run --detach --name "${RUST_CONTAINER_NAME}" \
  --label "boostkit.rust.run-id=${PERF_RUN_ID}" \
  --network=host --cap-add=PERFMON --security-opt seccomp=unconfined \
  --user "$(id -u):$(id -g)" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  "${RUST_CONTAINER_IMAGE}" sleep infinity
```

- 不使用 `--cpus`、`--cpuset-cpus`、`--cpuset-mems`：不绑核、不绑 NUMA。
- `--network=host`：容器直接使用宿主机网络。
- 若 Runner 存在 `/home/runner/.gitconfig`，只读挂载到容器内同一路径，并在 `docker exec`
  时设置 `GIT_CONFIG_GLOBAL=/home/runner/.gitconfig`；`rustc-perf` 的 `git fetch` 可以使用
  Runner 配置的 `insteadOf`、代理或镜像规则。文件不存在时不挂载，也不设置该变量。
- `--cap-add=PERFMON`：允许容器内的 `perf_event_open` 读取本进程用户态硬件计数器。
- `--security-opt seccomp=unconfined`：rustc-perf 通过 `setarch -R` 关闭 ASLR，而默认
  Docker seccomp 配置拒绝 `personality()` 系统调用（实测返回 `Operation not permitted`）。
- `${PERF_WORK_DIR}` 与 `${RESULTS_DIR}` 以宿主机原路径挂载，源码、构建产物和所有
  测试结果都落在宿主机指定目录。
- 镜像归档优先读取 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<架构>.tar.xz`，
  校验通过后 `docker load`，并核对镜像架构与容器内 openEuler 版本。
- `stop` 阶段只停止并删除带本任务归属标签的容器，重复调用安全。

## Rust 获取、部署与版本核对

tarball 名称与 SHA-256 取自官方 channel 清单 `channel-rust-stable.toml`（`xz_hash`）：

| 架构 | 包名 | SHA-256 |
|---|---|---|
| `x86_64` | `rust-1.99.1-x86_64-unknown-linux-gnu.tar.xz` | `231fcae47ee950621374725b5fc3b5441d2fbda2955ac45dd7dc816d8876cfe7` |
| `aarch64` | `rust-1.99.1-aarch64-unknown-linux-gnu.tar.xz` | `a48fb1e853be56ce9b8e2751f5464dbd5e16440cd81e237920f3a5e7e806333e` |

获取顺序为 `/home/runner/software/rust/` 离线包 → 本次任务目录缓存 → 官方地址
下载；无论来源都先校验 SHA-256 再解压。部署命令形态（`install.sh` 为 tarball
自带官方安装脚本，跳过 rust-docs 组件并禁用 ldconfig，不触碰系统目录）：

```bash
tar -xJf "${PERF_WORK_DIR}/rust-1.99.1-x86_64-unknown-linux-gnu.tar.xz" \
  -C "${PERF_WORK_DIR}/rust-unpack"
(cd "${PERF_WORK_DIR}/rust-unpack/rust-1.99.1-x86_64-unknown-linux-gnu" && \
  ./install.sh --prefix="${PERF_WORK_DIR}/rust-install" \
    --without=rust-docs,rust-docs-json-preview --disable-ldconfig)
"${PERF_WORK_DIR}/rust-install/bin/rustc" --version  # 必须报告 1.99.1
```

`rustc --version` 与 `cargo --version` 的完整输出（含提交哈希）保存到
`${PERF_WORK_DIR}/rustc-version.txt`、`cargo-version.txt`；解析出的版本号写入
`PERF_ACTUAL_VERSION_FILE`，不直接写请求版本。

## rustc-perf 获取与 collector 构建

```bash
docker exec "${RUST_CONTAINER_NAME}" sh -c \
  "cd '${PERF_WORK_DIR}/rustc-perf' && \
   git init -q . && git remote add origin https://github.com/rust-lang/rustc-perf.git && \
   git fetch --depth 1 origin 9fa958a70781ab8abe5ee9e0875f0a9a62ecb20c && \
   git checkout --detach FETCH_HEAD"   # rev-parse HEAD 必须等于该提交
docker exec "${RUST_CONTAINER_NAME}" sh -c \
  "cd '${PERF_WORK_DIR}/rustc-perf' && \
   CARGO_HOME='${PERF_WORK_DIR}/cargo' cargo build -p collector --release --locked"
```

`collector` 本身不依赖 `rust-lang/team`，但 Cargo 在解析整个 workspace 的
`Cargo.lock` 时会处理 `site` 的 `rust_team_data` git 依赖。因此构建命令设置了
`CARGO_NET_GIT_FETCH_WITH_CLI=true`、`CARGO_NET_RETRY=5` 和
`CARGO_HTTP_TIMEOUT=120`，让 Cargo 使用系统 `git`，从而读取上面挂载的
`/home/runner/.gitconfig` 中的 `insteadOf`/代理/镜像规则，而不是走 libgit2 的
直连 GitHub 路径。若 Runner 的 `.gitconfig` 没有配置 GitHub 镜像，`rust-lang/team`
仍可能因国内网络不稳定失败；此时需要预置该仓库的 Cargo git cache，或改用不含
`site` 成员的构建 workspace。

collector（含基准包装器 `rustc-fake`）由刚部署的被测工具链在容器内构建，产物留在
`${PERF_WORK_DIR}/rustc-perf/target/release/`。模块缓存使用任务私有
`CARGO_HOME`（Framework 已指向任务目录），不使用系统 Rust 或全局 cargo 缓存。
未实现调优构建；`scripts/builders/optimized.sh` 直接失败。

## 正式测试

`test` 阶段在容器内的 rustc-perf 检出目录运行官方采集器的两个本地子命令，被测
rustc 与 cargo 都指向本次任务私有安装：

```bash
# 编译性能：Primary 类别（21 个真实 crate）× Check/Debug/Opt × Full 场景
docker exec "${RUST_CONTAINER_NAME}" sh -c \
  "cd '${PERF_WORK_DIR}/rustc-perf' && '${COLLECTOR_BIN}' bench_local '${RUSTC_BIN}' \
     --id boostkit-1.99.1-base --cargo '${CARGO_BIN}' \
     --profiles Check,Debug,Opt --scenarios Full --category Primary \
     --iterations 1 --db '${PERF_WORK_DIR}/rustc-perf-results.db'"

# 生成代码质量：全部运行时基准组，官方默认 5 轮迭代
docker exec "${RUST_CONTAINER_NAME}" sh -c \
  "cd '${PERF_WORK_DIR}/rustc-perf' && '${COLLECTOR_BIN}' bench_runtime_local '${RUSTC_BIN}' \
     --id boostkit-1.99.1-base --cargo '${CARGO_BIN}' \
     --iterations 5 --db '${PERF_WORK_DIR}/rustc-perf-results.db'"
```

`--profiles`、`--scenarios`、`--category`、`--iterations` 均为 collector 官方
选项；Profile/场景组合刻意取官方默认减去增量场景（`Full` only），类别取
`Primary`。个别 crate（`cargo-0.87.1`、`serde-1.0.219`、`typenum-1.18.0`、
`typenum-1.18.0-new-solver`）按其上游 `perf-config.json` 在 1 和 4 两个前端
线程数下各测一次，指标名保留 `threads=<n>`。运行时基准共 12 组 35 项
（hashmap、parsing、compression、nes 等），由被测 rustc 以 release 档编译后
执行，`setarch -R` 关闭 ASLR，单轮计时取 `benchlib` 的性能计数器组。

`start` 阶段先对全部选中的基准目录在容器内执行 `cargo fetch --locked`，把依赖预取到
私有 `CARGO_HOME`，正式计时阶段不再访问网络；随后在容器内做一次 `perf stat` 冒烟验证。
基准编译在私有 `TMPDIR` 中进行，不污染系统目录。预计单架构总耗时 2–4 小时
（镜像加载与容器内依赖安装约 10–20 分钟、工具链部署约 10 分钟、collector 构建约
20–40 分钟、编译基准约 1.5–2.5 小时、运行时基准约 30–60 分钟），峰值磁盘占用约
20 GiB。

## 指标与产物

指标从官方 SQLite 结果库（`pstat` / `runtime_pstat` 表，按 artifact 名
`boostkit-1.99.1-base` 和目标三元组过滤）严格解析，缺失即失败、不补零。
collector 每次迭代写入一行，解析时按上游站点相同的口径取每个系列的最小值
（`MIN(value)`，即最快一轮）：

| 指标 | 来源 | 单位 | 方向 |
|---|---|---|---|
| `compile/<crate>/<profile>/threads=<n>/wall-time` | `pstat` 的 `wall-time` | s | 越小越好 |
| `compile/<crate>/<profile>/threads=<n>/instructions` | `pstat` 的 `instructions:u` | instructions | 越小越好 |
| `runtime/<bench>/wall-time` | `runtime_pstat` 的 `wall-time`（原始纳秒，除以 1e6 换算） | ms | 越小越好 |
| `runtime/<bench>/instructions` | `runtime_pstat` 的 `instructions:u` | instructions | 越小越好 |

编译侧 21 个 crate 中有 3 个按上游配置在 2 个前端线程数下测量，展开后为
24 × 3 档 = 72 个系列 × 2 个指标 = 144 个编译指标；运行时侧 35 项 × 2 = 70 个指标
（`runtime` 指标名只使用数据库中的 benchmark 名，不含运行时分组前缀；部分平台的
硬件计数器不可用时仅记录 wall-time，解析器要求全有或全无，不做估算），合计 214 个
指标。报告按 `compile` / `runtime` 两组分组；跨架构只配对同名指标，crate 集合与
负载参数（套件提交、profile、场景、迭代数）在两侧必须一致，CPU 核数等机器差异
记录在 `runtime_context` 中，不强行统一。

| `${RESULTS_DIR}` 中的产物 | 内容 |
|---|---|
| `benchmark_rust_compile.log` | `bench_local` 完整控制台输出 |
| `benchmark_rust_runtime.log` | `bench_runtime_local` 完整控制台输出 |
| `rustc_perf.db` | 官方 SQLite 结果库副本（原始结构化数据） |
| `benchmark_rust.json` | 严格解析后的指标、参数与原始测量行 |
| `build_variant.json` | 构建变体标识 |
| `actual-version.txt` | 从产物读取的实际版本 |
| `results.json`、`status.json`、`report.md` | 独立入口生成的状态、指标与单架构报告 |

`stop` 阶段停止并删除本任务的容器（按归属标签校验），无需停止其他服务；宿主机的
`${PERF_WORK_DIR}` 由 Framework 或独立入口清理，`${RESULTS_DIR}` 保留。脱离 Workflow
执行完整流程（宿主机需可访问 Docker daemon）：

```bash
bash software/Toolchain/rust/rust_test.sh \
  --version 1.99.1 \
  --variant base \
  --results-dir /home/runner/boostkit-perf/rust/results/1.99.1
```

独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`；调优版结果位于
该版本下的 `optimized/` 子目录。排错时可加 `--keep-workdir` 保留工具链、
rustc-perf 检出与 cargo 缓存。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`49046727597-1`（结果目录时间 2026-12-13 09:15:37 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49046727597（attempt 1）
- 版本记录时间：`2026-12-13T00:41:25Z`
- 版本：请求 `1.99.1` / 实际 `1.99.1`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：rustc-perf 0.1.0
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/rust/1.99.1/2026-12-13-09-15-37_49046727597-1/aarch64/normalized_result.json）

指标总数：214 项（全部列出，无截断）

#### compile

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| compile/bitmaps-3.2.1/check/threads=1/instructions | 1344600494.0 | instructions | 越小越好 |
| compile/bitmaps-3.2.1/check/threads=1/wall-time | 0.277138352 | s | 越小越好 |
| compile/bitmaps-3.2.1/debug/threads=1/instructions | 1514637376.0 | instructions | 越小越好 |
| compile/bitmaps-3.2.1/debug/threads=1/wall-time | 0.267432732 | s | 越小越好 |
| compile/bitmaps-3.2.1/opt/threads=1/instructions | 1902074290.0 | instructions | 越小越好 |
| compile/bitmaps-3.2.1/opt/threads=1/wall-time | 0.352738258 | s | 越小越好 |
| compile/cargo-0.87.1/check/threads=1/instructions | 24349436441.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/check/threads=1/wall-time | 5.92671457 | s | 越小越好 |
| compile/cargo-0.87.1/check/threads=4/instructions | 25167127882.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/check/threads=4/wall-time | 3.64184402 | s | 越小越好 |
| compile/cargo-0.87.1/debug/threads=1/instructions | 148213318774.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/debug/threads=1/wall-time | 16.007139697 | s | 越小越好 |
| compile/cargo-0.87.1/debug/threads=4/instructions | 151352601640.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/debug/threads=4/wall-time | 12.490618699 | s | 越小越好 |
| compile/cargo-0.87.1/opt/threads=1/instructions | 669231082626.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/opt/threads=1/wall-time | 23.917841748 | s | 越小越好 |
| compile/cargo-0.87.1/opt/threads=4/instructions | 672021759060.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/opt/threads=4/wall-time | 19.656064505 | s | 越小越好 |
| compile/clap_derive-4.5.32/check/threads=1/instructions | 2068039184.0 | instructions | 越小越好 |
| compile/clap_derive-4.5.32/check/threads=1/wall-time | 0.428348414 | s | 越小越好 |
| compile/clap_derive-4.5.32/debug/threads=1/instructions | 6640234772.0 | instructions | 越小越好 |
| compile/clap_derive-4.5.32/debug/threads=1/wall-time | 0.948488335 | s | 越小越好 |
| compile/clap_derive-4.5.32/opt/threads=1/instructions | 42163293301.0 | instructions | 越小越好 |
| compile/clap_derive-4.5.32/opt/threads=1/wall-time | 2.056464986 | s | 越小越好 |
| compile/cranelift-codegen-0.119.0/check/threads=1/instructions | 15585596828.0 | instructions | 越小越好 |
| compile/cranelift-codegen-0.119.0/check/threads=1/wall-time | 2.928837197 | s | 越小越好 |
| compile/cranelift-codegen-0.119.0/debug/threads=1/instructions | 43969323068.0 | instructions | 越小越好 |
| compile/cranelift-codegen-0.119.0/debug/threads=1/wall-time | 5.061865286 | s | 越小越好 |
| compile/cranelift-codegen-0.119.0/opt/threads=1/instructions | 150789471993.0 | instructions | 越小越好 |
| compile/cranelift-codegen-0.119.0/opt/threads=1/wall-time | 11.225341824 | s | 越小越好 |
| compile/diesel-2.2.10/check/threads=1/instructions | 24611300699.0 | instructions | 越小越好 |
| compile/diesel-2.2.10/check/threads=1/wall-time | 4.56640661 | s | 越小越好 |
| compile/diesel-2.2.10/debug/threads=1/instructions | 27898022506.0 | instructions | 越小越好 |
| compile/diesel-2.2.10/debug/threads=1/wall-time | 5.052703725 | s | 越小越好 |
| compile/diesel-2.2.10/opt/threads=1/instructions | 31438690604.0 | instructions | 越小越好 |
| compile/diesel-2.2.10/opt/threads=1/wall-time | 5.579397875 | s | 越小越好 |
| compile/eza-0.21.2/check/threads=1/instructions | 4578276864.0 | instructions | 越小越好 |
| compile/eza-0.21.2/check/threads=1/wall-time | 0.980227687 | s | 越小越好 |
| compile/eza-0.21.2/debug/threads=1/instructions | 17019451992.0 | instructions | 越小越好 |
| compile/eza-0.21.2/debug/threads=1/wall-time | 2.443800858 | s | 越小越好 |
| compile/eza-0.21.2/opt/threads=1/instructions | 76374720912.0 | instructions | 越小越好 |
| compile/eza-0.21.2/opt/threads=1/wall-time | 14.435468941 | s | 越小越好 |
| compile/helloworld/check/threads=1/instructions | 15229800.0 | instructions | 越小越好 |
| compile/helloworld/check/threads=1/wall-time | 0.034453764 | s | 越小越好 |
| compile/helloworld/debug/threads=1/instructions | 437973774.0 | instructions | 越小越好 |
| compile/helloworld/debug/threads=1/wall-time | 0.138182353 | s | 越小越好 |
| compile/helloworld/opt/threads=1/instructions | 256735019.0 | instructions | 越小越好 |
| compile/helloworld/opt/threads=1/wall-time | 0.115216993 | s | 越小越好 |
| compile/html5ever-0.31.0/check/threads=1/instructions | 1693579651.0 | instructions | 越小越好 |
| compile/html5ever-0.31.0/check/threads=1/wall-time | 0.374003792 | s | 越小越好 |
| compile/html5ever-0.31.0/debug/threads=1/instructions | 2305265926.0 | instructions | 越小越好 |
| compile/html5ever-0.31.0/debug/threads=1/wall-time | 0.437976315 | s | 越小越好 |
| compile/html5ever-0.31.0/opt/threads=1/instructions | 3627539236.0 | instructions | 越小越好 |
| compile/html5ever-0.31.0/opt/threads=1/wall-time | 0.644581575 | s | 越小越好 |
| compile/hyper-1.6.0/check/threads=1/instructions | 2012175672.0 | instructions | 越小越好 |
| compile/hyper-1.6.0/check/threads=1/wall-time | 0.514838797 | s | 越小越好 |
| compile/hyper-1.6.0/debug/threads=1/instructions | 4302773618.0 | instructions | 越小越好 |
| compile/hyper-1.6.0/debug/threads=1/wall-time | 0.732345564 | s | 越小越好 |
| compile/hyper-1.6.0/opt/threads=1/instructions | 9761823356.0 | instructions | 越小越好 |
| compile/hyper-1.6.0/opt/threads=1/wall-time | 2.190476982 | s | 越小越好 |
| compile/image-0.25.6/check/threads=1/instructions | 4164245718.0 | instructions | 越小越好 |
| compile/image-0.25.6/check/threads=1/wall-time | 0.948169716 | s | 越小越好 |
| compile/image-0.25.6/debug/threads=1/instructions | 23761397513.0 | instructions | 越小越好 |
| compile/image-0.25.6/debug/threads=1/wall-time | 2.454574714 | s | 越小越好 |
| compile/image-0.25.6/opt/threads=1/instructions | 198158881184.0 | instructions | 越小越好 |
| compile/image-0.25.6/opt/threads=1/wall-time | 6.468027025 | s | 越小越好 |
| compile/libc-0.2.172/check/threads=1/instructions | 1474870151.0 | instructions | 越小越好 |
| compile/libc-0.2.172/check/threads=1/wall-time | 0.273577304 | s | 越小越好 |
| compile/libc-0.2.172/debug/threads=1/instructions | 1509825094.0 | instructions | 越小越好 |
| compile/libc-0.2.172/debug/threads=1/wall-time | 0.284894838 | s | 越小越好 |
| compile/libc-0.2.172/opt/threads=1/instructions | 1526359473.0 | instructions | 越小越好 |
| compile/libc-0.2.172/opt/threads=1/wall-time | 0.31992642 | s | 越小越好 |
| compile/nalgebra-0.33.0/check/threads=1/instructions | 14266384690.0 | instructions | 越小越好 |
| compile/nalgebra-0.33.0/check/threads=1/wall-time | 2.860820727 | s | 越小越好 |
| compile/nalgebra-0.33.0/debug/threads=1/instructions | 15493601036.0 | instructions | 越小越好 |
| compile/nalgebra-0.33.0/debug/threads=1/wall-time | 3.105934238 | s | 越小越好 |
| compile/nalgebra-0.33.0/opt/threads=1/instructions | 21461250689.0 | instructions | 越小越好 |
| compile/nalgebra-0.33.0/opt/threads=1/wall-time | 4.167799013 | s | 越小越好 |
| compile/regex-automata-0.4.8/check/threads=1/instructions | 4606174994.0 | instructions | 越小越好 |
| compile/regex-automata-0.4.8/check/threads=1/wall-time | 1.088264053 | s | 越小越好 |
| compile/regex-automata-0.4.8/debug/threads=1/instructions | 14651014918.0 | instructions | 越小越好 |
| compile/regex-automata-0.4.8/debug/threads=1/wall-time | 1.848034862 | s | 越小越好 |
| compile/regex-automata-0.4.8/opt/threads=1/instructions | 51924111277.0 | instructions | 越小越好 |
| compile/regex-automata-0.4.8/opt/threads=1/wall-time | 2.822008778 | s | 越小越好 |
| compile/ripgrep-14.1.1/check/threads=1/instructions | 1393586085.0 | instructions | 越小越好 |
| compile/ripgrep-14.1.1/check/threads=1/wall-time | 0.369298117 | s | 越小越好 |
| compile/ripgrep-14.1.1/debug/threads=1/instructions | 16028041989.0 | instructions | 越小越好 |
| compile/ripgrep-14.1.1/debug/threads=1/wall-time | 1.874211681 | s | 越小越好 |
| compile/ripgrep-14.1.1/opt/threads=1/instructions | 80214064091.0 | instructions | 越小越好 |
| compile/ripgrep-14.1.1/opt/threads=1/wall-time | 3.376874811 | s | 越小越好 |
| compile/serde-1.0.219/check/threads=1/instructions | 5364153315.0 | instructions | 越小越好 |
| compile/serde-1.0.219/check/threads=1/wall-time | 1.032433986 | s | 越小越好 |
| compile/serde-1.0.219/check/threads=4/instructions | 5541238926.0 | instructions | 越小越好 |
| compile/serde-1.0.219/check/threads=4/wall-time | 0.722522564 | s | 越小越好 |
| compile/serde-1.0.219/debug/threads=1/instructions | 6707186401.0 | instructions | 越小越好 |
| compile/serde-1.0.219/debug/threads=1/wall-time | 1.26020977 | s | 越小越好 |
| compile/serde-1.0.219/debug/threads=4/instructions | 6917078063.0 | instructions | 越小越好 |
| compile/serde-1.0.219/debug/threads=4/wall-time | 0.82715084 | s | 越小越好 |
| compile/serde-1.0.219/opt/threads=1/instructions | 7439627562.0 | instructions | 越小越好 |
| compile/serde-1.0.219/opt/threads=1/wall-time | 1.407431745 | s | 越小越好 |
| compile/serde-1.0.219/opt/threads=4/instructions | 7664879769.0 | instructions | 越小越好 |
| compile/serde-1.0.219/opt/threads=4/wall-time | 0.890237535 | s | 越小越好 |
| compile/serde_derive-1.0.219/check/threads=1/instructions | 3541031018.0 | instructions | 越小越好 |
| compile/serde_derive-1.0.219/check/threads=1/wall-time | 0.699924704 | s | 越小越好 |
| compile/serde_derive-1.0.219/debug/threads=1/instructions | 10974590030.0 | instructions | 越小越好 |
| compile/serde_derive-1.0.219/debug/threads=1/wall-time | 1.437444022 | s | 越小越好 |
| compile/serde_derive-1.0.219/opt/threads=1/instructions | 45767744145.0 | instructions | 越小越好 |
| compile/serde_derive-1.0.219/opt/threads=1/wall-time | 2.627657869 | s | 越小越好 |
| compile/stm32f4-0.15.1/check/threads=1/instructions | 9709035989.0 | instructions | 越小越好 |
| compile/stm32f4-0.15.1/check/threads=1/wall-time | 1.908722514 | s | 越小越好 |
| compile/stm32f4-0.15.1/debug/threads=1/instructions | 10592066230.0 | instructions | 越小越好 |
| compile/stm32f4-0.15.1/debug/threads=1/wall-time | 2.086447504 | s | 越小越好 |
| compile/stm32f4-0.15.1/opt/threads=1/instructions | 11361697105.0 | instructions | 越小越好 |
| compile/stm32f4-0.15.1/opt/threads=1/wall-time | 2.220933357 | s | 越小越好 |
| compile/syn-2.0.101/check/threads=1/instructions | 2640387895.0 | instructions | 越小越好 |
| compile/syn-2.0.101/check/threads=1/wall-time | 0.593230744 | s | 越小越好 |
| compile/syn-2.0.101/debug/threads=1/instructions | 7805661227.0 | instructions | 越小越好 |
| compile/syn-2.0.101/debug/threads=1/wall-time | 0.978744831 | s | 越小越好 |
| compile/syn-2.0.101/opt/threads=1/instructions | 39514623178.0 | instructions | 越小越好 |
| compile/syn-2.0.101/opt/threads=1/wall-time | 1.598072295 | s | 越小越好 |
| compile/tokio-1.53.1/check/threads=1/instructions | 7764666643.0 | instructions | 越小越好 |
| compile/tokio-1.53.1/check/threads=1/wall-time | 1.834348824 | s | 越小越好 |
| compile/tokio-1.53.1/debug/threads=1/instructions | 16971390241.0 | instructions | 越小越好 |
| compile/tokio-1.53.1/debug/threads=1/wall-time | 2.654258257 | s | 越小越好 |
| compile/tokio-1.53.1/opt/threads=1/instructions | 33924634084.0 | instructions | 越小越好 |
| compile/tokio-1.53.1/opt/threads=1/wall-time | 3.240857741 | s | 越小越好 |
| compile/typenum-1.18.0/check/threads=1/instructions | 2177302536.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/check/threads=1/wall-time | 0.345364191 | s | 越小越好 |
| compile/typenum-1.18.0/check/threads=4/instructions | 2234985018.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/check/threads=4/wall-time | 0.289703014 | s | 越小越好 |
| compile/typenum-1.18.0/debug/threads=1/instructions | 2237433203.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/debug/threads=1/wall-time | 0.367478803 | s | 越小越好 |
| compile/typenum-1.18.0/debug/threads=4/instructions | 2297919212.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/debug/threads=4/wall-time | 0.299308754 | s | 越小越好 |
| compile/typenum-1.18.0/opt/threads=1/instructions | 2285376432.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/opt/threads=1/wall-time | 0.371500561 | s | 越小越好 |
| compile/typenum-1.18.0/opt/threads=4/instructions | 2348019726.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/opt/threads=4/wall-time | 0.309007254 | s | 越小越好 |
| compile/unicode-normalization-0.1.24/check/threads=1/instructions | 1359849737.0 | instructions | 越小越好 |
| compile/unicode-normalization-0.1.24/check/threads=1/wall-time | 0.232305172 | s | 越小越好 |
| compile/unicode-normalization-0.1.24/debug/threads=1/instructions | 1511430520.0 | instructions | 越小越好 |
| compile/unicode-normalization-0.1.24/debug/threads=1/wall-time | 0.230300427 | s | 越小越好 |
| compile/unicode-normalization-0.1.24/opt/threads=1/instructions | 1870682229.0 | instructions | 越小越好 |
| compile/unicode-normalization-0.1.24/opt/threads=1/wall-time | 0.301662866 | s | 越小越好 |

#### runtime

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| runtime/arc_alloc/instructions | 101125855.0 | instructions | 越小越好 |
| runtime/arc_alloc/wall-time | 5.885232 | ms | 越小越好 |
| runtime/arc_alloc_slice/instructions | 167967199.0 | instructions | 越小越好 |
| runtime/arc_alloc_slice/wall-time | 104.265317 | ms | 越小越好 |
| runtime/arc_decrement/instructions | 7000065.0 | instructions | 越小越好 |
| runtime/arc_decrement/wall-time | 4.807505 | ms | 越小越好 |
| runtime/arc_deref/instructions | 1500054.0 | instructions | 越小越好 |
| runtime/arc_deref/wall-time | 0.192369 | ms | 越小越好 |
| runtime/arc_deref_slice/instructions | 1500056.0 | instructions | 越小越好 |
| runtime/arc_deref_slice/wall-time | 0.192359 | ms | 越小越好 |
| runtime/arc_downgrade_upgrade/instructions | 30000093.0 | instructions | 越小越好 |
| runtime/arc_downgrade_upgrade/wall-time | 11.153995 | ms | 越小越好 |
| runtime/arc_drop/instructions | 79999889.0 | instructions | 越小越好 |
| runtime/arc_drop/wall-time | 18.520033 | ms | 越小越好 |
| runtime/arc_increment/instructions | 12000067.0 | instructions | 越小越好 |
| runtime/arc_increment/wall-time | 5.071645 | ms | 越小越好 |
| runtime/brotli-compress/instructions | 6017810757.0 | instructions | 越小越好 |
| runtime/brotli-compress/wall-time | 618.409846 | ms | 越小越好 |
| runtime/brotli-decompress/instructions | 4120404084.0 | instructions | 越小越好 |
| runtime/brotli-decompress/wall-time | 255.977328 | ms | 越小越好 |
| runtime/bufreader_snappy/instructions | 770555187.0 | instructions | 越小越好 |
| runtime/bufreader_snappy/wall-time | 84.715608 | ms | 越小越好 |
| runtime/css-parse-fb/instructions | 1269653121.0 | instructions | 越小越好 |
| runtime/css-parse-fb/wall-time | 151.362382 | ms | 越小越好 |
| runtime/fmt-debug-derive/instructions | 1513445774.0 | instructions | 越小越好 |
| runtime/fmt-debug-derive/wall-time | 95.537175 | ms | 越小越好 |
| runtime/fmt-write-str/instructions | 3328430411.0 | instructions | 越小越好 |
| runtime/fmt-write-str/wall-time | 211.311436 | ms | 越小越好 |
| runtime/hashmap_find_1m/instructions | 56885312.0 | instructions | 越小越好 |
| runtime/hashmap_find_1m/wall-time | 17.929085 | ms | 越小越好 |
| runtime/hashmap_find_misses_1m/instructions | 52550411.0 | instructions | 越小越好 |
| runtime/hashmap_find_misses_1m/wall-time | 6.997418 | ms | 越小越好 |
| runtime/hashmap_insert_1m/instructions | 48000167.0 | instructions | 越小越好 |
| runtime/hashmap_insert_1m/wall-time | 9.214472 | ms | 越小越好 |
| runtime/hashmap_iterate_1m/instructions | 23855157.0 | instructions | 越小越好 |
| runtime/hashmap_iterate_1m/wall-time | 1.776554 | ms | 越小越好 |
| runtime/hashmap_remove_1m/instructions | 78905491.0 | instructions | 越小越好 |
| runtime/hashmap_remove_1m/wall-time | 21.168335 | ms | 越小越好 |
| runtime/nbody_5k/instructions | 3630816869.0 | instructions | 越小越好 |
| runtime/nbody_5k/wall-time | 586.407985 | ms | 越小越好 |
| runtime/nom-json/instructions | 2451148996.0 | instructions | 越小越好 |
| runtime/nom-json/wall-time | 197.703768 | ms | 越小越好 |
| runtime/pinky-nes15/instructions | 2365259411.0 | instructions | 越小越好 |
| runtime/pinky-nes15/wall-time | 236.212419 | ms | 越小越好 |
| runtime/raytracer/instructions | 4820351861.0 | instructions | 越小越好 |
| runtime/raytracer/wall-time | 542.121753 | ms | 越小越好 |
| runtime/rc_alloc/instructions | 101126921.0 | instructions | 越小越好 |
| runtime/rc_alloc/wall-time | 6.132821 | ms | 越小越好 |
| runtime/rc_alloc_slice/instructions | 178967198.0 | instructions | 越小越好 |
| runtime/rc_alloc_slice/wall-time | 104.692986 | ms | 越小越好 |
| runtime/rc_decrement/instructions | 4500065.0 | instructions | 越小越好 |
| runtime/rc_decrement/wall-time | 0.675188 | ms | 越小越好 |
| runtime/rc_deref/instructions | 1500054.0 | instructions | 越小越好 |
| runtime/rc_deref/wall-time | 0.192329 | ms | 越小越好 |
| runtime/rc_deref_slice/instructions | 1500055.0 | instructions | 越小越好 |
| runtime/rc_deref_slice/wall-time | 0.192339 | ms | 越小越好 |
| runtime/rc_downgrade_upgrade/instructions | 18500092.0 | instructions | 越小越好 |
| runtime/rc_downgrade_upgrade/wall-time | 1.888025 | ms | 越小越好 |
| runtime/rc_drop/instructions | 70499889.0 | instructions | 越小越好 |
| runtime/rc_drop/wall-time | 4.232097 | ms | 越小越好 |
| runtime/rc_increment/instructions | 10000084.0 | instructions | 越小越好 |
| runtime/rc_increment/wall-time | 1.003967 | ms | 越小越好 |
| runtime/regex-capture-1/instructions | 194834395.0 | instructions | 越小越好 |
| runtime/regex-capture-1/wall-time | 27.854824 | ms | 越小越好 |
| runtime/regex-search-1/instructions | 49677761.0 | instructions | 越小越好 |
| runtime/regex-search-1/wall-time | 6.077181 | ms | 越小越好 |
| runtime/svg-parse-1/instructions | 5467498660.0 | instructions | 越小越好 |
| runtime/svg-parse-1/wall-time | 490.945241 | ms | 越小越好 |
| runtime/svg-render-1/instructions | 1088770904.0 | instructions | 越小越好 |
| runtime/svg-render-1/wall-time | 137.202435 | ms | 越小越好 |


### x86_64 · base 变体

- 运行：`50540997117-1`（结果目录时间 2026-12-20 07:23:56 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/50540997117（attempt 1）
- 版本记录时间：`2026-12-19T21:59:44Z`
- 版本：请求 `1.99.1` / 实际 `1.99.1`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：variant=base
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.x86_64
- 测试工具：rustc-perf 0.1.0
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/rust/1.99.1/2026-12-20-07-23-56_50540997117-1/x86_64/normalized_result.json）

指标总数：214 项（全部列出，无截断）

#### compile

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| compile/bitmaps-3.2.1/check/threads=1/instructions | 1392092625.0 | instructions | 越小越好 |
| compile/bitmaps-3.2.1/check/threads=1/wall-time | 0.21989458 | s | 越小越好 |
| compile/bitmaps-3.2.1/debug/threads=1/instructions | 1579739154.0 | instructions | 越小越好 |
| compile/bitmaps-3.2.1/debug/threads=1/wall-time | 0.238636511 | s | 越小越好 |
| compile/bitmaps-3.2.1/opt/threads=1/instructions | 2003039843.0 | instructions | 越小越好 |
| compile/bitmaps-3.2.1/opt/threads=1/wall-time | 0.319422585 | s | 越小越好 |
| compile/cargo-0.87.1/check/threads=1/instructions | 25009664458.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/check/threads=1/wall-time | 5.298546474 | s | 越小越好 |
| compile/cargo-0.87.1/check/threads=4/instructions | 25381794666.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/check/threads=4/wall-time | 2.829807754 | s | 越小越好 |
| compile/cargo-0.87.1/debug/threads=1/instructions | 149203739075.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/debug/threads=1/wall-time | 14.861609524 | s | 越小越好 |
| compile/cargo-0.87.1/debug/threads=4/instructions | 150784939544.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/debug/threads=4/wall-time | 10.775977173 | s | 越小越好 |
| compile/cargo-0.87.1/opt/threads=1/instructions | 674194227561.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/opt/threads=1/wall-time | 21.551047243 | s | 越小越好 |
| compile/cargo-0.87.1/opt/threads=4/instructions | 675500535037.0 | instructions | 越小越好 |
| compile/cargo-0.87.1/opt/threads=4/wall-time | 16.671789757 | s | 越小越好 |
| compile/clap_derive-4.5.32/check/threads=1/instructions | 2119951919.0 | instructions | 越小越好 |
| compile/clap_derive-4.5.32/check/threads=1/wall-time | 0.368044774 | s | 越小越好 |
| compile/clap_derive-4.5.32/debug/threads=1/instructions | 5997024433.0 | instructions | 越小越好 |
| compile/clap_derive-4.5.32/debug/threads=1/wall-time | 0.645645501 | s | 越小越好 |
| compile/clap_derive-4.5.32/opt/threads=1/instructions | 42181110010.0 | instructions | 越小越好 |
| compile/clap_derive-4.5.32/opt/threads=1/wall-time | 1.618266632 | s | 越小越好 |
| compile/cranelift-codegen-0.119.0/check/threads=1/instructions | 18729763788.0 | instructions | 越小越好 |
| compile/cranelift-codegen-0.119.0/check/threads=1/wall-time | 3.099181678 | s | 越小越好 |
| compile/cranelift-codegen-0.119.0/debug/threads=1/instructions | 50960741849.0 | instructions | 越小越好 |
| compile/cranelift-codegen-0.119.0/debug/threads=1/wall-time | 5.437461111 | s | 越小越好 |
| compile/cranelift-codegen-0.119.0/opt/threads=1/instructions | 180054466386.0 | instructions | 越小越好 |
| compile/cranelift-codegen-0.119.0/opt/threads=1/wall-time | 10.855445644 | s | 越小越好 |
| compile/diesel-2.2.10/check/threads=1/instructions | 25612382534.0 | instructions | 越小越好 |
| compile/diesel-2.2.10/check/threads=1/wall-time | 3.863208074 | s | 越小越好 |
| compile/diesel-2.2.10/debug/threads=1/instructions | 29013004327.0 | instructions | 越小越好 |
| compile/diesel-2.2.10/debug/threads=1/wall-time | 4.321205559 | s | 越小越好 |
| compile/diesel-2.2.10/opt/threads=1/instructions | 32669179102.0 | instructions | 越小越好 |
| compile/diesel-2.2.10/opt/threads=1/wall-time | 4.805506162 | s | 越小越好 |
| compile/eza-0.21.2/check/threads=1/instructions | 4664287729.0 | instructions | 越小越好 |
| compile/eza-0.21.2/check/threads=1/wall-time | 0.849494553 | s | 越小越好 |
| compile/eza-0.21.2/debug/threads=1/instructions | 13377788227.0 | instructions | 越小越好 |
| compile/eza-0.21.2/debug/threads=1/wall-time | 1.625505921 | s | 越小越好 |
| compile/eza-0.21.2/opt/threads=1/instructions | 73384091784.0 | instructions | 越小越好 |
| compile/eza-0.21.2/opt/threads=1/wall-time | 11.934346442 | s | 越小越好 |
| compile/helloworld/check/threads=1/instructions | 15694848.0 | instructions | 越小越好 |
| compile/helloworld/check/threads=1/wall-time | 0.029828337 | s | 越小越好 |
| compile/helloworld/debug/threads=1/instructions | 114245970.0 | instructions | 越小越好 |
| compile/helloworld/debug/threads=1/wall-time | 0.064446758 | s | 越小越好 |
| compile/helloworld/opt/threads=1/instructions | 81646826.0 | instructions | 越小越好 |
| compile/helloworld/opt/threads=1/wall-time | 0.062348459 | s | 越小越好 |
| compile/html5ever-0.31.0/check/threads=1/instructions | 1736919850.0 | instructions | 越小越好 |
| compile/html5ever-0.31.0/check/threads=1/wall-time | 0.318418511 | s | 越小越好 |
| compile/html5ever-0.31.0/debug/threads=1/instructions | 2313714586.0 | instructions | 越小越好 |
| compile/html5ever-0.31.0/debug/threads=1/wall-time | 0.387199713 | s | 越小越好 |
| compile/html5ever-0.31.0/opt/threads=1/instructions | 3692584472.0 | instructions | 越小越好 |
| compile/html5ever-0.31.0/opt/threads=1/wall-time | 0.565546143 | s | 越小越好 |
| compile/hyper-1.6.0/check/threads=1/instructions | 2055401334.0 | instructions | 越小越好 |
| compile/hyper-1.6.0/check/threads=1/wall-time | 0.449056456 | s | 越小越好 |
| compile/hyper-1.6.0/debug/threads=1/instructions | 4330243990.0 | instructions | 越小越好 |
| compile/hyper-1.6.0/debug/threads=1/wall-time | 0.650034125 | s | 越小越好 |
| compile/hyper-1.6.0/opt/threads=1/instructions | 9783638127.0 | instructions | 越小越好 |
| compile/hyper-1.6.0/opt/threads=1/wall-time | 1.855217143 | s | 越小越好 |
| compile/image-0.25.6/check/threads=1/instructions | 4275100789.0 | instructions | 越小越好 |
| compile/image-0.25.6/check/threads=1/wall-time | 0.830721352 | s | 越小越好 |
| compile/image-0.25.6/debug/threads=1/instructions | 23363529365.0 | instructions | 越小越好 |
| compile/image-0.25.6/debug/threads=1/wall-time | 2.211746634 | s | 越小越好 |
| compile/image-0.25.6/opt/threads=1/instructions | 203026338994.0 | instructions | 越小越好 |
| compile/image-0.25.6/opt/threads=1/wall-time | 5.851962847 | s | 越小越好 |
| compile/libc-0.2.172/check/threads=1/instructions | 1521495521.0 | instructions | 越小越好 |
| compile/libc-0.2.172/check/threads=1/wall-time | 0.236345015 | s | 越小越好 |
| compile/libc-0.2.172/debug/threads=1/instructions | 1555338391.0 | instructions | 越小越好 |
| compile/libc-0.2.172/debug/threads=1/wall-time | 0.244539358 | s | 越小越好 |
| compile/libc-0.2.172/opt/threads=1/instructions | 1574919508.0 | instructions | 越小越好 |
| compile/libc-0.2.172/opt/threads=1/wall-time | 0.248423155 | s | 越小越好 |
| compile/nalgebra-0.33.0/check/threads=1/instructions | 14823869875.0 | instructions | 越小越好 |
| compile/nalgebra-0.33.0/check/threads=1/wall-time | 2.519532507 | s | 越小越好 |
| compile/nalgebra-0.33.0/debug/threads=1/instructions | 16100809171.0 | instructions | 越小越好 |
| compile/nalgebra-0.33.0/debug/threads=1/wall-time | 2.766999047 | s | 越小越好 |
| compile/nalgebra-0.33.0/opt/threads=1/instructions | 22033659517.0 | instructions | 越小越好 |
| compile/nalgebra-0.33.0/opt/threads=1/wall-time | 3.714724992 | s | 越小越好 |
| compile/regex-automata-0.4.8/check/threads=1/instructions | 4704023951.0 | instructions | 越小越好 |
| compile/regex-automata-0.4.8/check/threads=1/wall-time | 0.956684014 | s | 越小越好 |
| compile/regex-automata-0.4.8/debug/threads=1/instructions | 14051670903.0 | instructions | 越小越好 |
| compile/regex-automata-0.4.8/debug/threads=1/wall-time | 1.67232372 | s | 越小越好 |
| compile/regex-automata-0.4.8/opt/threads=1/instructions | 49358124949.0 | instructions | 越小越好 |
| compile/regex-automata-0.4.8/opt/threads=1/wall-time | 2.449218882 | s | 越小越好 |
| compile/ripgrep-14.1.1/check/threads=1/instructions | 1421271704.0 | instructions | 越小越好 |
| compile/ripgrep-14.1.1/check/threads=1/wall-time | 0.301587978 | s | 越小越好 |
| compile/ripgrep-14.1.1/debug/threads=1/instructions | 11981407986.0 | instructions | 越小越好 |
| compile/ripgrep-14.1.1/debug/threads=1/wall-time | 1.094981245 | s | 越小越好 |
| compile/ripgrep-14.1.1/opt/threads=1/instructions | 72989631956.0 | instructions | 越小越好 |
| compile/ripgrep-14.1.1/opt/threads=1/wall-time | 2.145313788 | s | 越小越好 |
| compile/serde-1.0.219/check/threads=1/instructions | 5513493868.0 | instructions | 越小越好 |
| compile/serde-1.0.219/check/threads=1/wall-time | 0.931659838 | s | 越小越好 |
| compile/serde-1.0.219/check/threads=4/instructions | 5602623594.0 | instructions | 越小越好 |
| compile/serde-1.0.219/check/threads=4/wall-time | 0.557195932 | s | 越小越好 |
| compile/serde-1.0.219/debug/threads=1/instructions | 6855659692.0 | instructions | 越小越好 |
| compile/serde-1.0.219/debug/threads=1/wall-time | 1.131906872 | s | 越小越好 |
| compile/serde-1.0.219/debug/threads=4/instructions | 6964266018.0 | instructions | 越小越好 |
| compile/serde-1.0.219/debug/threads=4/wall-time | 0.622132387 | s | 越小越好 |
| compile/serde-1.0.219/opt/threads=1/instructions | 7644973887.0 | instructions | 越小越好 |
| compile/serde-1.0.219/opt/threads=1/wall-time | 1.274362378 | s | 越小越好 |
| compile/serde-1.0.219/opt/threads=4/instructions | 7760771935.0 | instructions | 越小越好 |
| compile/serde-1.0.219/opt/threads=4/wall-time | 0.677085519 | s | 越小越好 |
| compile/serde_derive-1.0.219/check/threads=1/instructions | 3630012924.0 | instructions | 越小越好 |
| compile/serde_derive-1.0.219/check/threads=1/wall-time | 0.592562617 | s | 越小越好 |
| compile/serde_derive-1.0.219/debug/threads=1/instructions | 10598989365.0 | instructions | 越小越好 |
| compile/serde_derive-1.0.219/debug/threads=1/wall-time | 1.082905525 | s | 越小越好 |
| compile/serde_derive-1.0.219/opt/threads=1/instructions | 46739896004.0 | instructions | 越小越好 |
| compile/serde_derive-1.0.219/opt/threads=1/wall-time | 2.145288968 | s | 越小越好 |
| compile/stm32f4-0.15.1/check/threads=1/instructions | 9900566371.0 | instructions | 越小越好 |
| compile/stm32f4-0.15.1/check/threads=1/wall-time | 1.819836488 | s | 越小越好 |
| compile/stm32f4-0.15.1/debug/threads=1/instructions | 10804104219.0 | instructions | 越小越好 |
| compile/stm32f4-0.15.1/debug/threads=1/wall-time | 2.035778841 | s | 越小越好 |
| compile/stm32f4-0.15.1/opt/threads=1/instructions | 11588166329.0 | instructions | 越小越好 |
| compile/stm32f4-0.15.1/opt/threads=1/wall-time | 2.178474506 | s | 越小越好 |
| compile/syn-2.0.101/check/threads=1/instructions | 2693531140.0 | instructions | 越小越好 |
| compile/syn-2.0.101/check/threads=1/wall-time | 0.518317686 | s | 越小越好 |
| compile/syn-2.0.101/debug/threads=1/instructions | 7770742285.0 | instructions | 越小越好 |
| compile/syn-2.0.101/debug/threads=1/wall-time | 0.899043077 | s | 越小越好 |
| compile/syn-2.0.101/opt/threads=1/instructions | 39600047065.0 | instructions | 越小越好 |
| compile/syn-2.0.101/opt/threads=1/wall-time | 1.450115374 | s | 越小越好 |
| compile/tokio-1.53.1/check/threads=1/instructions | 7869555348.0 | instructions | 越小越好 |
| compile/tokio-1.53.1/check/threads=1/wall-time | 1.692448624 | s | 越小越好 |
| compile/tokio-1.53.1/debug/threads=1/instructions | 17026764166.0 | instructions | 越小越好 |
| compile/tokio-1.53.1/debug/threads=1/wall-time | 2.473203073 | s | 越小越好 |
| compile/tokio-1.53.1/opt/threads=1/instructions | 33800655622.0 | instructions | 越小越好 |
| compile/tokio-1.53.1/opt/threads=1/wall-time | 2.931036069 | s | 越小越好 |
| compile/typenum-1.18.0/check/threads=1/instructions | 2244848890.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/check/threads=1/wall-time | 0.296787015 | s | 越小越好 |
| compile/typenum-1.18.0/check/threads=4/instructions | 2280780125.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/check/threads=4/wall-time | 0.230075431 | s | 越小越好 |
| compile/typenum-1.18.0/debug/threads=1/instructions | 2306263318.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/debug/threads=1/wall-time | 0.313939447 | s | 越小越好 |
| compile/typenum-1.18.0/debug/threads=4/instructions | 2343250272.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/debug/threads=4/wall-time | 0.241873353 | s | 越小越好 |
| compile/typenum-1.18.0/opt/threads=1/instructions | 2354859235.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/opt/threads=1/wall-time | 0.326994681 | s | 越小越好 |
| compile/typenum-1.18.0/opt/threads=4/instructions | 2393230040.0 | instructions | 越小越好 |
| compile/typenum-1.18.0/opt/threads=4/wall-time | 0.24751205 | s | 越小越好 |
| compile/unicode-normalization-0.1.24/check/threads=1/instructions | 1385447084.0 | instructions | 越小越好 |
| compile/unicode-normalization-0.1.24/check/threads=1/wall-time | 0.186089145 | s | 越小越好 |
| compile/unicode-normalization-0.1.24/debug/threads=1/instructions | 1532112898.0 | instructions | 越小越好 |
| compile/unicode-normalization-0.1.24/debug/threads=1/wall-time | 0.200268514 | s | 越小越好 |
| compile/unicode-normalization-0.1.24/opt/threads=1/instructions | 1902908153.0 | instructions | 越小越好 |
| compile/unicode-normalization-0.1.24/opt/threads=1/wall-time | 0.260842083 | s | 越小越好 |

#### runtime

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| runtime/arc_alloc/instructions | 100875386.0 | instructions | 越小越好 |
| runtime/arc_alloc/wall-time | 5.15845 | ms | 越小越好 |
| runtime/arc_alloc_slice/instructions | 152586271.0 | instructions | 越小越好 |
| runtime/arc_alloc_slice/wall-time | 165.827162 | ms | 越小越好 |
| runtime/arc_decrement/instructions | 3500083.0 | instructions | 越小越好 |
| runtime/arc_decrement/wall-time | 1.109504 | ms | 越小越好 |
| runtime/arc_deref/instructions | 1500065.0 | instructions | 越小越好 |
| runtime/arc_deref/wall-time | 0.135159 | ms | 越小越好 |
| runtime/arc_deref_slice/instructions | 2000064.0 | instructions | 越小越好 |
| runtime/arc_deref_slice/wall-time | 0.135169 | ms | 越小越好 |
| runtime/arc_downgrade_upgrade/instructions | 24000324.0 | instructions | 越小越好 |
| runtime/arc_downgrade_upgrade/wall-time | 2.798223 | ms | 越小越好 |
| runtime/arc_drop/instructions | 58501092.0 | instructions | 越小越好 |
| runtime/arc_drop/wall-time | 3.049573 | ms | 越小越好 |
| runtime/arc_increment/instructions | 8500159.0 | instructions | 越小越好 |
| runtime/arc_increment/wall-time | 1.163903 | ms | 越小越好 |
| runtime/brotli-compress/instructions | 6480306448.0 | instructions | 越小越好 |
| runtime/brotli-compress/wall-time | 496.317913 | ms | 越小越好 |
| runtime/brotli-decompress/instructions | 3894501890.0 | instructions | 越小越好 |
| runtime/brotli-decompress/wall-time | 191.269175 | ms | 越小越好 |
| runtime/bufreader_snappy/instructions | 216532011.0 | instructions | 越小越好 |
| runtime/bufreader_snappy/wall-time | 59.631195 | ms | 越小越好 |
| runtime/css-parse-fb/instructions | 1279636236.0 | instructions | 越小越好 |
| runtime/css-parse-fb/wall-time | 171.234351 | ms | 越小越好 |
| runtime/fmt-debug-derive/instructions | 1659656590.0 | instructions | 越小越好 |
| runtime/fmt-debug-derive/wall-time | 111.923883 | ms | 越小越好 |
| runtime/fmt-write-str/instructions | 3805258330.0 | instructions | 越小越好 |
| runtime/fmt-write-str/wall-time | 235.164431 | ms | 越小越好 |
| runtime/hashmap_find_1m/instructions | 67895382.0 | instructions | 越小越好 |
| runtime/hashmap_find_1m/wall-time | 16.318716 | ms | 越小越好 |
| runtime/hashmap_find_misses_1m/instructions | 62534697.0 | instructions | 越小越好 |
| runtime/hashmap_find_misses_1m/wall-time | 3.860978 | ms | 越小越好 |
| runtime/hashmap_insert_1m/instructions | 62000257.0 | instructions | 越小越好 |
| runtime/hashmap_insert_1m/wall-time | 15.4398 | ms | 越小越好 |
| runtime/hashmap_iterate_1m/instructions | 23068733.0 | instructions | 越小越好 |
| runtime/hashmap_iterate_1m/wall-time | 1.389322 | ms | 越小越好 |
| runtime/hashmap_remove_1m/instructions | 89915545.0 | instructions | 越小越好 |
| runtime/hashmap_remove_1m/wall-time | 19.08785 | ms | 越小越好 |
| runtime/nbody_5k/instructions | 7003518292.0 | instructions | 越小越好 |
| runtime/nbody_5k/wall-time | 995.44466 | ms | 越小越好 |
| runtime/nom-json/instructions | 2593238472.0 | instructions | 越小越好 |
| runtime/nom-json/wall-time | 192.354779 | ms | 越小越好 |
| runtime/pinky-nes15/instructions | 2445018388.0 | instructions | 越小越好 |
| runtime/pinky-nes15/wall-time | 244.253989 | ms | 越小越好 |
| runtime/raytracer/instructions | 6554158806.0 | instructions | 越小越好 |
| runtime/raytracer/wall-time | 614.847329 | ms | 越小越好 |
| runtime/rc_alloc/instructions | 100876229.0 | instructions | 越小越好 |
| runtime/rc_alloc/wall-time | 5.13638 | ms | 越小越好 |
| runtime/rc_alloc_slice/instructions | 165586261.0 | instructions | 越小越好 |
| runtime/rc_alloc_slice/wall-time | 165.321826 | ms | 越小越好 |
| runtime/rc_decrement/instructions | 3500075.0 | instructions | 越小越好 |
| runtime/rc_decrement/wall-time | 0.190619 | ms | 越小越好 |
| runtime/rc_deref/instructions | 1500065.0 | instructions | 越小越好 |
| runtime/rc_deref/wall-time | 0.135159 | ms | 越小越好 |
| runtime/rc_deref_slice/instructions | 2000064.0 | instructions | 越小越好 |
| runtime/rc_deref_slice/wall-time | 0.135159 | ms | 越小越好 |
| runtime/rc_downgrade_upgrade/instructions | 17500108.0 | instructions | 越小越好 |
| runtime/rc_downgrade_upgrade/wall-time | 1.249113 | ms | 越小越好 |
| runtime/rc_drop/instructions | 58499922.0 | instructions | 越小越好 |
| runtime/rc_drop/wall-time | 3.100492 | ms | 越小越好 |
| runtime/rc_increment/instructions | 8500095.0 | instructions | 越小越好 |
| runtime/rc_increment/wall-time | 0.685076 | ms | 越小越好 |
| runtime/regex-capture-1/instructions | 22443627.0 | instructions | 越小越好 |
| runtime/regex-capture-1/wall-time | 1.503352 | ms | 越小越好 |
| runtime/regex-search-1/instructions | 52099225.0 | instructions | 越小越好 |
| runtime/regex-search-1/wall-time | 3.968437 | ms | 越小越好 |
| runtime/svg-parse-1/instructions | 5620048969.0 | instructions | 越小越好 |
| runtime/svg-parse-1/wall-time | 388.134208 | ms | 越小越好 |
| runtime/svg-render-1/instructions | 1331255718.0 | instructions | 越小越好 |
| runtime/svg-render-1/wall-time | 134.099925 | ms | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

