# Go 1.26.9 调优版（optimized：aarch64 为 Kunpeng Go 工具链，非 aarch64 回退上游原版）

本文件只描述 `optimized` 变体。aarch64 上的被测工具链是 openEuler Kunpeng Go fork 的 `go1.26.4` 分支同步到
`1.26.9` 后从源码构建的 Go；`scripts/builders/optimized.sh` 在本次任务的私有目录内完成构建，不继承基础版
的任何产物、缓存或安装。与基础版相比，唯一差异是构建出来的 Go 工具链以及 Bent 编译基准时使用的编译开关；
测试命令、数据、场景、轮次、指标与解析器都与基础版相同，见主 [README.md](README.md)。

调优输入是 aarch64 专属的，因此在 x86_64（及其他非 aarch64）上本变体退回"构建上游官方 Go"并在
`build_variant.json` 里声明调优未生效，见「x86_64（及其他非 aarch64）上的行为」。

本组件不使用容器：构建和测试都直接在 Runner 上执行（aarch64 走调优路径，其他架构走原版回退），所以下文的
命令就是构建脚本在这些 Runner 上实际执行的宿主命令，没有 `docker exec` 包装。

## 调优输入与来源

| 项目 | 取值 | 构建阶段如何核实 |
|---|---|---|
| 源码仓库 | `https://gitcode.com/openeuler/golang.git` | `scripts/common.sh` 的 `GOLANG_FORK_URL` |
| 分支 | `go1.26.4` | `git clone --depth 1 --branch go1.26.4`；随后 `rev-parse --abbrev-ref HEAD` 必须等于该分支 |
| 固定提交 | `8e75a03739a276bd299eda04ff41b7d4725d8ef9` | `git rev-parse HEAD` 必须相等，且 `git status --porcelain` 必须为空 |
| 上游同步补丁 | `https://github.com/golang/go/compare/go1.26.4...go1.26.9.diff` | 下载后 `sha256sum` 必须为 `be36b5ce3426028c8af6b907f5a6217975e486bc587587a77ff5a780f194ff15` |
| 补丁排除项 | `src/cmd/compile/internal/ssa/prove.go`、`src/debug/elf/testdata/*` | `git apply -p1 --exclude=...`；排除项写入 `build_variant.json` 的 `source.upstream_release_excluded_paths` |
| 自举工具链 | 官方 go.dev `go1.26.9.linux-arm64.tar.gz` | 复用基础版的离线优先下载与 SHA-256 校验，值为 `4a97373d49fcacdcf3694fea368a500b00ee3e963974f3e7514132717632f052` |
| 适用架构 | `aarch64` 走调优路径；其他架构走上游原版回退 | `build_golang_optimized` 按 `EXPECTED_ARCH` 分支，见「x86_64（及其他非 aarch64）上的行为」 |
| 离线目录 | `GO_OFFLINE_DIR`，默认 `/home/runner/software/golang` | 该目录下存在同名自举包时直接复制，不再下载 |
| 实际版本 | 同步后源码树 `VERSION` 为 `go1.26.9`，构建产物 `go version` 报 `go1.26.9 linux/arm64` | 构建后由 `verify_golang_binary` 校验 |

本组件没有仓库内的补丁文件：调优输入是上游官方的版本间 diff，URL 与 SHA-256 作为常量固化在
`scripts/common.sh`（`GOLANG_UPSTREAM_PATCH_URL`、`GOLANG_UPSTREAM_PATCH_SHA256`），下载到
`${PERF_WORK_DIR}/go1.26.4-1.26.9.diff`，应用成功后删除。要复核来源，比对上述常量与 `common.sh` 即可；
运行后的 `build_variant.json` 会记录实际 clone 到的提交、补丁 URL/哈希以及同步状态。

公开仓库里 `go1.24.6` 分支也是 Kunpeng 分支，但它报告的版本是 1.24.6，而 Bent 本体的 `go.mod` 要求
`go >= 1.26.0`，无法用 1.24.6 工具链安装 Bent，因此本用例选 `go1.26.4` 分支并同步到 `1.26.9`。同步后只有
prove pass 保持 fork 的 1.26.4 实现：fork 的 `-aggressiveprove` 建立在 1.26.4 的 prove 结构上，而 1.26.5 起
上游重写了该 pass，强行套用会破坏 fork 的开关；二进制测试数据 `src/debug/elf/testdata/*` 与构建无关，一并排除。

## 构建（Runner 上直接执行）

以下命令与 `scripts/builders/optimized.sh` 的目标顺序一一对应；`PERF_WORK_DIR` 在独立运行时为
`/home/runner/boostkit-perf/golang/local-<run_id>`，在正式工作流中由 Framework 指定为本次 run 的私有目录。

```bash
# 0. 架构闸门：aarch64 继续本节的调优构建，其他架构转到上游原版回退（见「x86_64（及其他非 aarch64）上的行为」）
[[ "${EXPECTED_ARCH}" == "aarch64" ]] || { build_golang_base; exit $?; }

# 1. 依赖：git curl gcc tar gzip sha256sum awk python3 nproc 缺失时用 dnf 安装（与基础版同一函数）

# 2. 官方 1.26.9 预编译包做自举：先落到 ${PERF_WORK_DIR}/go1.26.9.linux-arm64.tar.gz
#    （优先复制离线目录的同名文件，否则从 https://go.dev/dl 下载；两种来源都做 SHA-256 校验）
install -d "${PERF_WORK_DIR}/bootstrap-go"
tar -xzf "${PERF_WORK_DIR}/go1.26.9.linux-arm64.tar.gz" \
  -C "${PERF_WORK_DIR}/bootstrap-go" --strip-components=1
"${PERF_WORK_DIR}/bootstrap-go/bin/go" version

# 3. fork 源码（固定提交）
GIT_TERMINAL_PROMPT=0 git clone --depth 1 --branch go1.26.4 \
  https://gitcode.com/openeuler/golang.git "${PERF_WORK_DIR}/go-install"

# 4. 同步到 1.26.9（跳过 prove.go 与二进制测试数据）
cd "${PERF_WORK_DIR}/go-install"
curl -fsSL --retry 3 --connect-timeout 30 -o "${PERF_WORK_DIR}/go1.26.4-1.26.9.diff" \
  https://github.com/golang/go/compare/go1.26.4...go1.26.9.diff
sha256sum "${PERF_WORK_DIR}/go1.26.4-1.26.9.diff"    # 必须等于 be36b5ce...
git apply -p1 --exclude=src/cmd/compile/internal/ssa/prove.go \
  --exclude='src/debug/elf/testdata/*' "${PERF_WORK_DIR}/go1.26.4-1.26.9.diff"
head -n 1 VERSION                                     # 必须为 go1.26.9

# 5. 从源码构建工具链（GOROOT 就是这棵源码树）
cd "${PERF_WORK_DIR}/go-install/src"
GOROOT_BOOTSTRAP="${PERF_WORK_DIR}/bootstrap-go" \
GOCACHE="${PERF_WORK_DIR}/runtime/fork-build-cache" \
GOTMPDIR="${PERF_WORK_DIR}/runtime/tmp" \
CGO_ENABLED=1 ./make.bash

# 6. 版本闸门（与基础版共用 verify_golang_binary）
"${PERF_WORK_DIR}/go-install/bin/go" version            # go1.26.9 linux/arm64
"${PERF_WORK_DIR}/go-install/bin/go" env GOARCH         # arm64
```

构建完成后继续在同一进程内做开关探测、写入 `${PERF_WORK_DIR}/optimized-bent-options.toml` 和生效检查，最后
写出 `build_variant.json`（见下节）。各步骤的日志保存在结果目录的 `build/` 下：`bootstrap-install.log`、
`git-clone.log`、`upstream-sync.log`、`make.bash.log`、`switch-probe.log`、`flag-probe.log`、
`golang-optimized-build.log`。

返回码（脚本实际返回值，Framework 的 `build` 阶段原样上报）：

| 返回码 | 触发条件 |
|---|---|
| 10 | 变体名非法、运行 ID 含不安全字符；或当前版本/架构没有声明受校验的自举包 |
| 20 | `PERF_WORK_DIR` 下 `go-install`、`bootstrap-go` 等目标目录已存在（要求干净目录） |
| 30 | 自举包下载/校验/解压失败；clone 失败或分支、提交、工作树不符；补丁下载、校验或 `git apply` 失败；`VERSION` 不是 `go1.26.9`；`make.bash` 失败；写 `optimized-bent-options.toml` 失败 |
| 40 | 工具链版本/架构不符；开关探测失败或一个开关都不支持；生效探针失败；`build_variant.json` 写入失败 |

失败语义：任一步失败立即中止，`scripts/builders/dispatch.sh` 只在构建函数成功返回后才补写
`build_variant.json` 存根——判据是 `[[ ! -s "${RESULTS_DIR}/build_variant.json" ]]`，即文件**缺失或为空**时才写，
已有内容不会被覆盖——因此调优版失败时结果目录里**没有** `build_variant.json`；也不会回退到基础版、不会
复用基础版已安装的 Go，工作流不会执行 `start`/`test` 阶段（`stop`/`finalize` 仍运行以清理并记录失败）。
非 aarch64 的回退是显式实现的一条分支，不是"失败回退"：它正常返回 0 并自己写出 `build_variant.json`。

## x86_64（及其他非 aarch64）上的行为

调优输入全部是 aarch64 专属：Kunpeng Go fork 的代码生成优化、`GOARM64=v9.0,kpmemopt,...`、`-ccmp_gen`、
`-d=aarch64ldst=all` 与链接期 `-funcalign=32`。在 x86_64 上这些开关会被 `select_supported_switches` 全部丢弃，
工具链等同于普通构建，所以在非 aarch64 上构建 fork 源码没有意义，也不能把"普通工具链"标成调优版。

触发条件：`build_golang_optimized` 在 `initialize_runtime` 之后判断 `EXPECTED_ARCH`（规范化后只有 `x86_64` 与
`aarch64` 两种取值），不等于 `aarch64` 时进入 `golang_optimized_stock_fallback`；`aarch64` 的分支逐字不变。

回退分支做什么（`scripts/builders/optimized.sh`）：

1. 打印一条 `NOTICE`：Kunpeng 工具链与 `GOARM64` 开关是 aarch64-only，本次为非 aarch64 构建上游 Go；
2. 调用基础版的 `build_golang_base`（`scripts/builders/base.sh`，不复制逻辑）：离线优先 / 下载官方
   `go<version>.linux-amd64.tar.gz`、校验 SHA-256、解包到 `${PERF_WORK_DIR}/go-install`、`verify_golang_binary`；
3. 写 `${PERF_WORK_DIR}/optimized-bent-options.toml`，内容只有一行注释——"无开关"就是"原版"，`test` 阶段
   按原样把它拼进 `configurations.toml`（该阶段要求这个文件非空，否则返回 50；不写它会让 x86_64 的数据在
   `test` 阶段整段失败）；
4. 写 `${RESULTS_DIR}/build_variant.json` 并返回 0。

`build_variant.json` 的形状（x86_64 实际输出，字段经 `indent=2`、`sort_keys=True` 排序）：

```json
{
  "actual_version": "1.26.9",
  "architecture": "x86_64",
  "build": {
    "builder": "scripts/builders/base.sh",
    "function": "build_golang_base"
  },
  "optimization": {
    "kind": "none-on-this-architecture",
    "reason": "the Kunpeng Go fork and GOARM64 switches are aarch64-only; x86_64 builds the upstream toolchain",
    "tuned_paths_effective": false
  },
  "parameters": {
    "toolchain": "upstream go.dev release (stock)",
    "variant": "optimized"
  },
  "run_id": "<PERF_RUN_ID>",
  "software": "golang",
  "source": {
    "architecture": "amd64",
    "distribution": "official go.dev release",
    "mode": "upstream-stock",
    "sha256": "<自举包 SHA-256>",
    "url": "https://go.dev/dl/go1.26.9.linux-amd64.tar.gz"
  },
  "variant": "optimized",
  "version": "1.26.9"
}
```

字段含义：

| 字段 | 取值 | 含义 |
|---|---|---|
| `variant` | 固定 `optimized` | 归档仍按 `optimized` 变体落盘（Framework 的变体只有 base/optimized 两档） |
| `source.mode` | 固定 `upstream-stock` | 构建的是官方 go.dev 预编译包，没有用 fork 源码，也没有上游补丁 |
| `optimization.kind` | 固定 `none-on-this-architecture` | 这个架构上不存在可生效的调优 |
| `optimization.tuned_paths_effective` | 固定 `false` | 调优路径**未**生效；下游不得把该 run 计入调优收益 |
| `optimization.reason` | 固定英文说明 | 为什么未生效 |
| `build.function` | `build_golang_base` | 实际执行的构建函数，便于回溯 |
| `parameters.variant` | `optimized` | 与 `case.yaml` 的变体口径一致（`dispatch.sh` 的存根字段） |

因此：

- `x86_64` 上的 `optimized` 数据是**上游 Go 1.26.9 的原版数据**，不代表任何调优收益，不能与 aarch64 的
  `optimized` 数据放在同一张"调优收益"表里比较；
- 它与同架构 `base` 的结果应当基本一致（两者都是官方预编译包，Bent 配置也相同，只是 `build_variant.json`
  与结果目录不同），可用于交叉验证 x86_64 侧基准链路是否正常；
- 若要判断调优是否生效，只看 `optimization.tuned_paths_effective`：`false` 即"这条腿没有调优"。

## 生效检查

`build` 阶段先对刚构建出的工具链逐项探测，再把可用集合写入 `${PERF_WORK_DIR}/optimized-bent-options.toml`，
由 `test` 阶段原样拼进 `configurations.toml`（阶段是独立进程，`test` 按默认路径读取该文件；文件缺失或为空时
`test` 返回 50，不会退回“无开关”运行）。请求集合与当前 fork 分支的实际能力如下：

| 开关 | 请求值 | 当前 fork 是否支持 |
|---|---|---|
| `GOEXPERIMENT` | `widetrie,stepopt,revertcopyhashkeys,clearspan,tinysize,reflectrwlock,atomicvar,prefetchmalloc,memmoveopt` | 9 项全部支持 |
| `GOARM64` | `v9.0,kpmemopt,intrinsicmatchh2,rcpc,abiinternal,rprfm` | `v9.0/intrinsicmatchh2/rcpc/rprfm` 支持；`kpmemopt`、`abiinternal` 只存在于 `go1.24.6` 分支，`go1.26.4` 分支没有，探测后被丢弃 |
| `GcFlags` | `all=-aggressivepatterns -d=forceinline=1 -ccmp_gen -aggressivelooprotate -bytesstringbytesopt -aggressivedse -d=aarch64ldst=all -d=blockpredict=2 -aggressiveprove` | 支持 `-d=forceinline=1`、`-ccmp_gen`、`-bytesstringbytesopt`、`-d=aarch64ldst=all`、`-d=blockpredict=2`、`-aggressiveprove`；`-aggressivepatterns`、`-aggressivelooprotate`、`-aggressivedse` 在当前分支里不存在，探测后被丢弃 |
| `LdFlags` | `all=-funcalign=32` | 支持 |

探测方式：`GOEXPERIMENT`/`GOARM64` 逐项交给 `go env` 校验；具名编译/链接开关比对 `go tool compile -help`、
`go tool link -help` 的声明列表；`-d=` 调试开关用一次真实编译验证。被丢弃的项逐条打印 `WARNING`，并写入
`build_variant.json` 的 `switches.dropped`；设置 `GOLANG_OPT_STRICT=1` 可让任一不支持的开关直接返回 40。

生效检查（任一失败即 `build` 返回 40，不会进入基准测试）：

1. 用有效开关编译一个探针程序，并 `go version <probe>` 确认输出带 `X:` 实验列表；
2. 在 Runner 上真实运行该探针程序，确认指令集与运行环境匹配；
3. 用同一组开关执行 `go install -a std`，确认标准库能按该配置重建（Bent 会做同样的事）。

`make.bash` 成功只说明这棵源码树能构建出工具链，**不算调优生效**。生效的可判定证据是：探针二进制的
`go version` 输出带 `X:` 列表、探针在本机 aarch64 上运行成功、标准库按同一组开关重建成功，以及 `test` 阶段
实际写进 `configurations.toml` 的 `GcEnv`/`GcFlags`/`LdFlags`。实际配置副本保存在结果目录的
`configurations.toml`，例如：

```toml
[[Configurations]]
  Name = "Baseline"
  RunEnv = ["GOGC=100", "GOMAXPROCS=<本机 nproc 实际值>"]
  GcEnv = ["GOARM64=v9.0,intrinsicmatchh2,rcpc,rprfm", "GOEXPERIMENT=widetrie,stepopt,revertcopyhashkeys,clearspan,tinysize,reflectrwlock,atomicvar,prefetchmalloc,memmoveopt"]
  GcFlags = "all=-d=forceinline=1 -ccmp_gen -bytesstringbytesopt -d=aarch64ldst=all -d=blockpredict=2 -aggressiveprove"
  LdFlags = "all=-funcalign=32"
  Root = "/home/runner/boostkit-perf/golang/1.26.9/aarch64/<run_id>/go-install"
```

探针结果、fork 提交、补丁 URL 与 SHA-256、自举包哈希、请求/生效/丢弃的开关一并写入 `build_variant.json`
（`switches`、`probes`、`source`、`bootstrap` 字段）。

## 运行

Framework 侧变体通过 `PERF_VARIANT` 环境变量传入（工作流下拉里的 `optimized`），`run_case.py` 本身没有
`--variant` 参数；阶段按 `case.yaml` 的顺序逐次调用：

```bash
PERF_VARIANT=optimized python3 framework/run_case.py \
  --case software/BaseLibsAndAcceleration/golang/case.yaml \
  --version 1.26.9 --architecture aarch64 \
  --run-id <run_id> --stage build
PERF_VARIANT=optimized python3 framework/run_case.py \
  --case software/BaseLibsAndAcceleration/golang/case.yaml \
  --version 1.26.9 --architecture aarch64 \
  --run-id <run_id> --stage test
```

独立入口：

```bash
bash software/BaseLibsAndAcceleration/golang/golang_test.sh \
  --version 1.26.9 \
  --variant optimized \
  --results-dir /home/runner/boostkit-perf/golang/results/1.26.9/optimized
```

- `--variant optimized` 在任意架构上都可用：aarch64 构建 Kunpeng Go fork，x86_64（及其他非 aarch64）构建
  上游官方 1.26.9 并在 `build_variant.json` 里标注调优未生效；`--architecture all` 两条腿都会产出数据，
  但 x86_64 的 `optimized` 数据不代表调优收益。
- 未指定 `--results-dir` 时，`optimized` 的默认结果目录是
  `software/BaseLibsAndAcceleration/golang/results/1.26.9/optimized/<run_id>`（基础版没有中间的 `optimized/` 层）。
- 正式工作流按变体分开归档：`optimized` 的结果位于
  `Toolchain/golang/1.26.9/optimized/<时间戳_Run ID>/<架构>/`，与基础版目录互不覆盖。
- 同一 run 只跑一个变体，结果不与 `base` 混放；`update_baseline=true` 与 `variant=optimized` 同时出现时，
  正式工作流直接报错退出，不会写基础版的 `baseline.json`。

## 结果与比较口径

- 指标定义与基础版完全相同：Bent 原生 `bench/<runstamp>.Baseline.stdout` 保存为 `benchmark_go_bench.txt`，
  20 项各取 15 轮 `ns/op` 的中位数写入 `benchmark_golang.json`，数值越低越好，解析器同为
  `scripts/results/parse_benchmark.py`。
- 比较口径：`optimized` 只与同样是 `optimized` 的结果配对，跨架构比较是 `x86_64 optimized` 对
  `aarch64 optimized`。两条腿都会产出数据，但 x86_64 那条跑的是上游原版工具链
  （`optimization.tuned_paths_effective=false`），因此该对比只能说明"架构差异 + aarch64 调优"的合计，
  不能当作纯调优收益；判断调优是否生效请以 `build_variant.json` 的 `optimization` 字段为准。
- 不生成同架构 `base` → `optimized` 的前后对照：两个变体的工具链定义不同（官方预编译包 vs fork+补丁从源码
  构建），把两者当成同一基线的前后版本会得出错误结论。

结果目录在基础版文件之外还保存：

| 文件 | 内容 |
|---|---|
| `build_variant.json` | fork 提交、上游补丁 URL/SHA-256、自举包哈希、请求/生效/丢弃的开关、探针结果、实际版本。 |
| `build/` | `make.bash`、上游同步、开关探测和生效探针的日志。 |
| `configurations.toml` | 本次实际使用的配置副本，含生效的 `GcEnv`/`GcFlags`/`LdFlags`。 |

`benchmark_go_bench.txt`、`benchmark_golang.json`、`bent-run.log`、`suites.toml`、`benchmarks.toml` 与基础版
同名同义。

## 与基础版的差异 / 不变项

差异只在构建与激活：

| 项目 | `base` | `optimized` |
|---|---|---|
| 工具链来源 | 官方 go.dev 预编译包 | aarch64：fork `go1.26.4` + 上游 `1.26.4..1.26.9` 补丁，`make.bash` 从源码构建；非 aarch64：官方 go.dev 预编译包（原版回退） |
| 支持架构 | x86_64、aarch64 | x86_64（原版工具链，无调优）、aarch64（调优） |
| Bent `configurations.toml` | `Name`、`RunEnv`、`Root` 三行 | aarch64：三行之后增加 `GcEnv`、`GcFlags`、`LdFlags`；非 aarch64：三行加一行说明注释，无开关 |
| `build_variant.json` | 变体标识存根 | aarch64：记录提交、补丁、自举包、开关请求/生效/丢弃、探针结果；非 aarch64：记录 `source.mode=upstream-stock` 与 `optimization.tuned_paths_effective=false` |
| 结果目录 | `build/` 不产生 | 额外产生 `build/` 日志目录 |

不变项：`case.yaml` 的阶段划分与超时、Bent 版本（`v0.0.0-20261009192853-4a545adeb0d5`）、
[benchmarks.toml](scripts/benchmarks.toml) 与 [suites.toml](scripts/suites.toml) 固定的 20 项基准和 15 个
suite、`Baseline` 配置名、`GOGC=100`、`GOMAXPROCS=<本机 nproc>`、`-N 15`、不绑核、结果文件名与指标解析。

## 已知限制

- 调优只在 aarch64 上生效：x86_64 与其他架构走「上游原版回退」，构建官方 1.26.9 并声明
  `optimization.tuned_paths_effective=false`；这类数据不能计入调优收益。
- 只应用当前 fork 分支实际支持的开关；上表列出的 `kpmemopt`、`abiinternal`、`-aggressivepatterns`、
  `-aggressivelooprotate`、`-aggressivedse` 需要更新的 fork 源码才会生效，换分支后无需改代码，重新探测即可。
- aarch64 上的被测工具链是 fork + 上游 1.26.9 补丁，除 prove pass 外与官方 1.26.9 一致；不能把它的结果与
  `base` 当作同架构前后对照，跨架构只与 `x86_64 optimized`（上游原版）配对，且该对比混入了架构差异。
- 构建需要联网：`git clone` fork 与下载上游 diff 都是在线操作；离线目录只覆盖自举包，不覆盖这两步。
- 独立入口 `golang_test.sh --help` 的说明文字尚未随实现更新（仍按旧行为描述 optimized），以本文件与
  `scripts/builders/optimized.sh` 的实际行为为准。

## 参考

- 基础版文档：[README.md](README.md)
- Kunpeng Go fork：<https://gitcode.com/openeuler/golang>
- 上游同步补丁：<https://github.com/golang/go/compare/go1.26.4...go1.26.9.diff>
- 测试工具 Bent：<https://pkg.go.dev/golang.org/x/benchmarks/cmd/bent>
- 请求的编译开关来自《Go 基准测试集及测试方法》中列出的 Kunpeng 编译选项。
