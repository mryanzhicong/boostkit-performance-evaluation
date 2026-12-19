# SuperPI (pi) 058a6e3c093 性能测试

本用例在 openEuler 24.03 LTS SP4 私有容器内构建并运行经典单线程 CPU 基准
SuperPI（上游 `Fibonacci43/SuperPI`，源码 `pi_fftcs.c` + `fftsg_h.c`），分别请求
2^20（"1M"）与 2^22（"4M" 位十进制 π）计算，统计每次计算的墙钟时间、程序自报时间
与峰值 RSS。支持 x86_64 与 aarch64；容器不限制 CPU、内存或 NUMA（单线程负载本身
只占用 1 个逻辑核）。软件入口为 `pi_test.sh`，Framework 六阶段（prepare/build/
start/test/stop/finalize）与独立入口调用同一批阶段函数。构建基础版走
`scripts/builders/base.sh`；调优版入口位于 `scripts/builders/optimized.sh`，目前
**尚未实现**，选择后会在构建阶段明确失败，不会退回基础版。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| SuperPI（被测基准） | <https://github.com/Fibonacci43/SuperPI>，固定 commit `058a6e3c093`（完整 SHA-1 构建期经 `git rev-parse HEAD` 核对），无 tag/release，以 commit 为版本 | `${PERF_WORK_DIR}/src/SuperPI/`，产物 `pi_css5` 留在源码树内 |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load` |
| 计时包装 `scripts/run_timed.py` | 本用例自带（Python 3 标准库） | 只读挂载进容器的用例目录 `scripts/run_timed.py`，在容器内执行 |
| 严格解析器 `scripts/results/parse_benchmark.py` | 本用例自带（Python 3 标准库） | 宿主机 Framework 侧执行，不进入容器 |

## SuperPI 获取、构建与容器启动

### 获取顺序

1. 预置离线目录 `${PI_OFFLINE_DIR:-/home/runner/software/pi}/SuperPI.git`（或含 `.git`
   的工作副本）：`git clone --no-checkout <离线仓库> ${PERF_WORK_DIR}/src/SuperPI`；
2. 离线镜像缺失或不含目标 commit 时，在容器内直接克隆上游：
   `git clone --no-checkout https://github.com/Fibonacci43/SuperPI.git ${PERF_WORK_DIR}/src/SuperPI`；
3. `git -C ${PERF_WORK_DIR}/src/SuperPI checkout --detach 058a6e3c093`，随后
   `git rev-parse HEAD` 得到完整 SHA-1，写入 `${RESULTS_DIR}/source-commit.txt` 与
   `${PERF_ACTUAL_VERSION_FILE}`；不以请求前缀开头则 `build` 退出 **30**。

以下是实际命令形态（在私有容器内执行）：

```bash
git clone --no-checkout https://github.com/Fibonacci43/SuperPI.git "${PERF_WORK_DIR}/src/SuperPI"
git -C "${PERF_WORK_DIR}/src/SuperPI" checkout --detach 058a6e3c093
git -C "${PERF_WORK_DIR}/src/SuperPI" rev-parse HEAD
```

### 构建

使用上游 README 的原版编译命令（**实际命令形态**，容器内源码树为工作目录）：

```bash
gcc -O -funroll-loops -fomit-frame-pointer pi_fftcs.c fftsg_h.c -lm -o pi_css5
```

说明：上游 `Makefile` 追加了 `-malign-double` 与 `-static`，其中 `-malign-double`
仅 x86_64 有效、gcc 在 aarch64 上直接报错，因此两个架构统一采用 README 的可移植
编译命令，不加任何额外优化开关，保持「开箱原版」。编译日志写入
`${RESULTS_DIR}/logs/build.log`，失败时打印日志尾部 40 行并退出 **30**。

容器内构建依赖由容器内 `dnf` 安装（只改本任务容器，不动宿主机）：

```bash
dnf --setopt=install_weak_deps=False install -y gcc make git tar gzip diffutils \
  findutils coreutils sed gawk grep util-linux file binutils glibc-devel python3
```

镜像源在装包前切换为华为镜像（仅本容器内 `/etc/yum.repos.d/openEuler.repo`：
注释 `meta` 行、`repo.openeuler.org` → `repo.huaweicloud.com/openeuler`）。

### 容器启动

`build` 阶段创建本次任务专属容器（**实际命令形态**）：

```bash
docker run --detach --name "${PI_CONTAINER_NAME}" \
  --label "boostkit.pi.run-id=${PERF_RUN_ID}" \
  --network=host \
  --user "$(id -u):$(id -g)" \
  --ulimit nofile=1048576:1048576 \
  --mount type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR} \
  --mount type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR} \
  --mount type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR},readonly \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  "${PI_CONTAINER_IMAGE}" sleep infinity
```

- 容器名 `boostkit-pi-<arch>-<运行ID>`，标签 `boostkit.pi.run-id=<运行ID>`；同名容器
  已存在时拒绝复用（退出 40），取消任务遗留的同前缀容器在下一次 build 前按标签清理。
- 基础镜像：优先 `/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`
  与同名 `.sha256sum`，缺失时从
  `https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/<arch>/` 下载，
  `sha256sum -c` 校验后 `docker load`，并核对镜像架构（x86_64→amd64、aarch64→arm64）
  与容器内 `/etc/os-release` 含 `24.03`。
- `start`/`test` 复用 build 创建的同一容器；`stop` 幂等删除本任务容器（标签不符拒绝删除，
  退出 60）。
- 宿主机职责边界：只负责容器生命周期、目录准备与结果解析（`parse_benchmark.py`），
  **不向宿主机安装任何软件、不修改宿主机系统配置/信任库/软件源**；`PERF_PROXY` 启用时
  仅将宿主机 CA 锚点只读挂载到 `/etc/pki/ca-trust/source/anchors/` 并在容器内以 root
  执行 `update-ca-trust extract`。
- 与整机直跑的差异：构建与测量都在容器内进行，`--network=host`、不限制 CPU/内存/NUMA；
  测量进程由容器内 `run_timed.py` 直接派生，`docker exec` 的管理开销不进计时窗口。
- 独立运行同样需要 Docker 与可访问的 Docker daemon；缺失时 build 阶段返回 **30**。

- **脚本出处**：`scripts/common.sh`、`scripts/builders/{dispatch,base,optimized}.sh`、
  `scripts/stages/{start,test,stop}.sh`、`scripts/run_timed.py`、
  `scripts/results/{parse_benchmark.py,standalone_runtime.py}`。

## 数据与运行顺序

无外部数据集：负载是上游程序自身对固定位数 π 的计算，两个架构使用同一矩阵。

| 场景 | 实际命令 | 请求位数 | 预热 | 正式测量 | 单次预计耗时 |
|---|---|---|---|---|---|
| `pi_1m` | `./pi_css5 1048576` | 2^20 = 1,048,576 | 1 次 | ≥5 次 | 秒级 |
| `pi_4m` | `./pi_css5 4194304` | 2^22 = 4,194,304 | 1 次 | ≥5 次 | 十秒级 |

1. **build**：装容器依赖 → 克隆并 checkout 固定 commit → 核对完整 SHA-1 →
   按 README 命令编译 `pi_css5`。
2. **start**：检查容器内 `pi_css5` 可执行，随后做一次 16384 位快速冒烟
   （**实际命令形态**：`./pi_css5 16384`），要求输出含 `sec. (real time)` 行，
   否则退出 40；冒烟目录用后即删。
3. **test**：对每个场景先跑 1 次预热（`runs/<场景>/warmup1.{log,json}`），再连续跑
   `PERF_REPS`（默认 5）次正式测量（`rep1..repN`）。每次测量为**独立进程**，由容器内
   `run_timed.py` 计时包装执行，工作目录为 `runs/<场景>/<label>.d/`（上游把结果
   `pi<实际位数>.txt` 写入当前目录，该文件按样本留档）。
   以下是单次测量的实际命令形态（容器内执行）：

   ```bash
   python3 "${SCRIPT_DIR}/scripts/run_timed.py" \
     --json "${RESULTS_DIR}/runs/pi_1m/rep1.json" \
     --log "${RESULTS_DIR}/runs/pi_1m/rep1.log" \
     --timeout 1800 \
     -- "${PI_BIN}" 1048576
   ```
4. **校验与解析**：全部样本落盘后，宿主机解析器 `parse_benchmark.py` 逐场景要求：
   预热与全部正式样本存在；每个样本 `exit_code == 0` 且未超时；日志中恰有一条
   `<秒> sec. (real time)` 与一条 `calculating <位数> digits of PI...`；各正式样本
   报告的「实际计算位数」一致；样本目录里恰有一个 `pi*.txt` 且开头 64 字节包含
   `1415926535`（π 的前 10 位小数）。任一条件不满足 → 解析器非零 → `test` 退出 **50**
   （不补零、不插值、不估算）。
5. **stop/finalize**：删除本任务容器；Framework 收集 `results.json`/`report.md`。

实际位数说明：上游程序把请求位数除以 4 并向上取 2 的幂作为 FFT 长度，实际计算的
位数 = `log10_radix × nfft`，与请求值可以不同；该值由程序输出的
`calculating <位数> digits of PI...` 行给出并被逐样本记录（场景内各样本必须一致，
跨架构确定性一致）。

## 指标与产物

| 指标 | 来源 | 单位 | 方向 |
|---|---|---|---|
| `<scenario>.wall_seconds` | `run_timed.py` 记录的子进程墙钟 | s | 越低越好 |
| `<scenario>.program_seconds` | `pi_css5` 输出 `<秒> sec. (real time)` 行 | s | 越低越好 |
| `<scenario>.peak_rss_mib` | `run_timed.py` 记录的子进程峰值 RSS | MiB | 越低越好 |
| `<scenario>.digits_computed` | `pi_css5` 输出 `calculating <位数> digits of PI...` 行 | digits | 不比较（neutral） |

- 指标总数：2 场景 × 4 项 = **8 项**；分组规则为场景（`pi_1m`、`pi_4m`）。
- 每个指标保留全部样本与 `min/max/mean/median/stdev`，报告值为 **median**。
- 采样规则：每场景 1 次预热 + `PERF_REPS`（默认 5，≥5 才满足口径）次独立测量；
  每次测量都是独立进程；测量阶段离线（源码与依赖在 build 阶段完成）。
- 产物清单：

| 产物 | 内容 | 生成方 |
|---|---|---|
| `build_variant.json` | 变体记录（base） | Framework build 阶段（dispatch.sh 写出） |
| `source-commit.txt` / `actual-version.txt` | 实际 checkout 的完整 commit | build 阶段 |
| `runs/<scenario>/warmup1.{log,json}` | 预热样本原始输出与计时 | test 阶段 |
| `runs/<scenario>/rep<i>.{log,json}` | 第 i 次测量原始输出与计时 | test 阶段 |
| `runs/<scenario>/rep<i>.d/pi<位数>.txt` | 该次计算写出的 π 数字文件（校验用） | 上游程序 |
| `raw-output.log` | 全部场景 × 全部样本合并原始输出 | test 阶段 |
| `benchmark_pi.json` | 聚合结果（全部样本 + 统计量） | 宿主机解析器 |
| `results.json` / `report.md` | 状态、指标与单架构报告 | Framework finalize（独立入口由 `standalone_runtime.py` 生成） |

## 独立运行

```bash
bash software/HPC/pi/pi_test.sh \
  --version 058a6e3c093 --variant base \
  --results-dir /home/runner/pi-results/058a6e3c093
```

内部实际执行：创建容器 `docker run --detach --name boostkit-pi-<arch>-<runid> …` →
容器内 `git clone … && git checkout --detach … && gcc -O -funroll-loops
-fomit-frame-pointer pi_fftcs.c fftsg_h.c -lm -o pi_css5` → 容器内
`python3 scripts/run_timed.py … -- ./pi_css5 1048576`（以及 4194304）→ 宿主机
`python3 scripts/results/parse_benchmark.py --runs … --output benchmark_pi.json --reps 5`。
`--keep-workdir` 保留 `${PERF_WORK_DIR}` 供调试；`--variant optimized` 在构建阶段
明确失败、不写 `build_variant.json`。

环境变量：`SOFTWARE_VERSION`（只支持 `058a6e3c093`）、`PERF_REPS`（默认 5）、
`PERF_PI_JOBS`（保留参数，编译单文件无并行）、`PI_REPO_URL`、`PI_OFFLINE_DIR`、
`PI_TIMEOUT_SECONDS`（单样本超时，默认 1800）、`PERF_VARIANT`。

## 已知限制

- 上游 `Fibonacci43/SuperPI` 无 tag 与 LICENSE 文件：源码为公开流传的 Takuya Ooura
  `pi_fftcs` 基准代码，本用例只克隆、编译并运行固定 commit，不分发其二进制；
  版本以 commit SHA-1 固定，上游无更新时保持不变。
- 单线程基准：不反映多核吞吐；容器未设 CPU/内存配额，单次测量受宿主机同时负载影响，
  应看同轮场景内相对关系与 Actions 产物。
- 请求位数与实际位数可以不同（见「数据与运行顺序」末段）；指标跨架构配对依赖
  `calculating …` 行报告的实际位数在两架构一致（确定性成立）。
- `optimized` 变体未实现（构建阶段明确失败，不退回基础版）。

## 许可证

上游仓库未声明许可证（公开流传的 SuperPI/pi_fftcs 基准源码）。本用例不修改、不
再分发上游源码，仅在评测容器内临时克隆指定 commit 并编译运行。
