# Go 1.26.9 性能测试

本用例比较 Go 在 x86_64 与 aarch64 上的性能。测试工具是 Go 项目的
[Bent](https://pkg.go.dev/golang.org/x/benchmarks/cmd/bent)；基准清单取自《Go 基准测试集及测试方法》的
20 项、15 个 suite。测试负载、数据、轮次和指标解析在两个变体（`base`、`optimized`）之间完全相同，
差异只在构建出来的 Go 工具链以及 Bent 编译基准时使用的编译开关。

| 变体 | 被测工具链 | 说明 |
|---|---|---|
| `base` | 官方 go.dev 预编译 Go `1.26.9` | 开箱行为，不启用任何调优开关。 |
| `optimized` | openEuler Kunpeng Go fork（`go1.26.4` 分支同步到 `1.26.9`） | 只支持 aarch64；Bent 配置额外带上 Kunpeng 编译开关。 |

## 安装（`base`）

`build` 阶段优先读取 `/home/runner/software/golang/go1.26.9.linux-<amd64|arm64>.tar.gz`；若不存在，则从
`https://go.dev/dl/` 下载相同文件。下载包和离线包均以脚本内声明的官方 SHA-256 校验，解压到本次任务的
`${PERF_WORK_DIR}/go-install`，然后检查 `go version` 与架构。

脚本检查 `git`、`curl`、`gcc`、`tar`、`gzip`、`sha256sum`、`awk`、`python3` 和 `nproc`；缺失时通过
`dnf` 安装。Go 的模块缓存、编译缓存、GOPATH 和临时文件位于 `${PERF_WORK_DIR}/runtime`，不使用
Runner 的系统 Go 测量性能。

如需复用预下载的 Bent 模块，在每台 Runner 上把 `bent-go1.26.9-modules.tar.gz` 解压到固定目录：

```bash
mkdir -p /home/runner/software/golang/bent-modules
tar -xzf bent-go1.26.9-modules.tar.gz -C /home/runner/software/golang/bent-modules
```

解压后应存在 `/home/runner/software/golang/bent-modules/cache/download`，且 `runner` 用户可读取。脚本把它
复制到本次私有缓存，先用仅访问本地文件的 Go 代理验证 Bent 安装和 15 个 suite 的 `go get`。验证通过就跳过
网络预取；若缓存不完整，才按下述网络代理逐项补齐，再做一次离线验证。验证通过后，正式 Bent 运行只访问本次
私有缓存，不会中途联网。可用 `BENT_MODULE_CACHE_DIR` 指定其他已解压目录，其下仍须是 `cache/download`。

## 测试（两个变体共用的负载）

`test` 阶段使用本次安装的 Go 执行：

```bash
go install golang.org/x/benchmarks/cmd/bent@v0.0.0-20261009192853-4a545adeb0d5
bent -I
bent -B benchmarks.toml -C configurations.toml -N 15 -L .bent-stamps.log
```

`bent -I` 在私有工作目录初始化工具文件。脚本随后把 [benchmarks.toml](scripts/benchmarks.toml) 和
[suites.toml](scripts/suites.toml) 复制到该目录；它们固定了附件列出的 20 个基准名称、筛选正则、15 个
第三方 suite 及其版本。MinIO 的发布标签固定为同一提交的 Go 伪版本，使其可从离线缓存解析。
`configurations.toml` 由脚本生成，两个变体的配置名、`RunEnv` 和 `Root` 相同：

```toml
[[Configurations]]
  Name = "Baseline"
  RunEnv = ["GOGC=100", "GOMAXPROCS=<本机 nproc 实际值>"]
  Root = "<本次任务的 go-install 目录>"
```

`optimized` 在这三行之后增加 `GcEnv`、`GcFlags`、`LdFlags`（见下一节）。`-N 15` 表示每项运行 15 轮。
测试不绑核；两个架构各用自己的 `nproc`，原始 benchmark 名称中的并发度后缀保留。若后缀不同，不会改名强行对齐。

缓存不完整时，正式测试优先通过华为云 Go 模块镜像补齐，失败时回退到 `goproxy.cn`；开发工作流设置
`PERF_DIRECT_NETWORK=true`，补齐时使用 `GOPROXY=direct`。本地核验仅在缓存副本中运行，离线 Bent 阶段使用该
缓存的 `file://` Go 代理。Bent 不开启详细命令回显，避免把代理认证信息写入测试日志。

## 调优版（`optimized`，仅 aarch64）

### 调优来源

| 项目 | 取值 |
|---|---|
| 源码仓库 | `https://gitcode.com/openeuler/golang.git` |
| 分支 / 提交 | `go1.26.4` / `8e75a03739a276bd299eda04ff41b7d4725d8ef9`（脚本固定校验） |
| 上游同步 | `https://github.com/golang/go/compare/go1.26.4...go1.26.9.diff`，SHA-256 `be36b5ce3426028c8af6b907f5a6217975e486bc587587a77ff5a780f194ff15` |
| 同步排除 | `src/cmd/compile/internal/ssa/prove.go`（fork 的 `-aggressiveprove` 建立在 1.26.4 的 prove 结构上，1.26.5 起上游重写了该 pass）、`src/debug/elf/testdata/*`（二进制测试数据，与构建无关） |
| 自举工具链 | 官方 go.dev `go1.26.9.linux-arm64.tar.gz`，SHA-256 `4a97373d49fcacdcf3694fea368a500b00ee3e963974f3e7514132717632f052` |
| 实际版本 | 同步后源码树 `VERSION` 为 `go1.26.9`，构建产物 `go version` 报 `go1.26.9 linux/arm64` |

公开仓库里 `go1.24.6` 分支也是 Kunpeng 分支，但它报告的版本是 1.24.6，而 Bent 本体的
`go.mod` 要求 `go >= 1.26.0`，无法用 1.24.6 工具链安装 Bent，因此本用例选 `go1.26.4` 分支并同步到
`1.26.9`。同步后只有 prove pass 保持 fork 的 1.26.4 实现，这一点在 `build_variant.json` 的
`source.upstream_release_excluded_paths` 里显式记录。

### 构建命令（容器/裸机同一套脚本，全部在 Runner 上执行）

```bash
# 1. 官方 1.26.9 预编译包做自举（同样校验 SHA-256）
install -d "${PERF_WORK_DIR}/bootstrap-go"
tar -xzf /home/runner/software/golang/go1.26.9.linux-arm64.tar.gz \
  -C "${PERF_WORK_DIR}/bootstrap-go" --strip-components=1

# 2. fork 源码（固定提交）
git clone --depth 1 --branch go1.26.4 https://gitcode.com/openeuler/golang.git \
  "${PERF_WORK_DIR}/go-install"

# 3. 同步到 1.26.9（跳过 prove.go 与二进制测试数据）
cd "${PERF_WORK_DIR}/go-install"
curl -fsSL -o upstream.diff https://github.com/golang/go/compare/go1.26.4...go1.26.9.diff
sha256sum -c <<< "be36b5ce3426028c8af6b907f5a6217975e486bc587587a77ff5a780f194ff15  upstream.diff"
git apply -p1 --exclude=src/cmd/compile/internal/ssa/prove.go \
  --exclude='src/debug/elf/testdata/*' upstream.diff

# 4. 从源码构建工具链（GOROOT 就是这棵源码树）
cd "${PERF_WORK_DIR}/go-install/src"
GOROOT_BOOTSTRAP="${PERF_WORK_DIR}/bootstrap-go" ./make.bash
```

### 编译开关与生效检查

`build` 阶段先对刚构建出的工具链逐项探测，再把可用集合写入
`${PERF_WORK_DIR}/optimized-bent-options.toml`，由 `test` 阶段原样拼进 `configurations.toml`。请求集合与
当前 fork 分支的实际能力如下：

| 开关 | 请求值 | 当前 fork 是否支持 |
|---|---|---|
| `GOEXPERIMENT` | `widetrie,stepopt,revertcopyhashkeys,clearspan,tinysize,reflectrwlock,atomicvar,prefetchmalloc,memmoveopt` | 9 项全部支持 |
| `GOARM64` | `v9.0,kpmemopt,intrinsicmatchh2,rcpc,abiinternal,rprfm` | `v9.0/intrinsicmatchh2/rcpc/rprfm` 支持；`kpmemopt`、`abiinternal` 只存在于 `go1.24.6` 分支，`go1.26.4` 分支没有，探测后被丢弃 |
| `GcFlags` | `all=-aggressivepatterns -d=forceinline=1 -ccmp_gen -aggressivelooprotate -bytesstringbytesopt -aggressivedse -d=aarch64ldst=all -d=blockpredict=2 -aggressiveprove` | 支持 `-d=forceinline=1`、`-ccmp_gen`、`-bytesstringbytesopt`、`-d=aarch64ldst=all`、`-d=blockpredict=2`、`-aggressiveprove`；`-aggressivepatterns`、`-aggressivelooprotate`、`-aggressivedse` 在当前分支里不存在，探测后被丢弃 |
| `LdFlags` | `all=-funcalign=32` | 支持 |

探测方式：`GOEXPERIMENT`/`GOARM64` 逐项交给 `go env` 校验；具名编译/链接开关比对 `go tool compile -help`、
`go tool link -help` 的声明列表；`-d=` 调试开关用一次真实编译验证。被丢弃的项逐条打印 `WARNING`，并写入
`build_variant.json` 的 `switches.dropped`；设置 `GOLANG_OPT_STRICT=1` 可让任一不支持的开关直接失败。

生效检查（任一失败即 `build` 失败，不会进入基准测试）：

1. 用有效开关编译一个探针程序，并 `go version <probe>` 确认输出带 `X:` 实验列表；
2. 在 Runner 上真实运行该探针程序，确认指令集与运行环境匹配；
3. 用同一组开关执行 `go install -a std`，确认标准库能按该配置重建（Bent 会做同样的事）。

实际配置副本保存为结果目录里的 `configurations.toml`，例如：

```toml
[[Configurations]]
  Name = "Baseline"
  RunEnv = ["GOGC=100", "GOMAXPROCS=192"]
  GcEnv = ["GOARM64=v9.0,intrinsicmatchh2,rcpc,rprfm", "GOEXPERIMENT=widetrie,stepopt,revertcopyhashkeys,clearspan,tinysize,reflectrwlock,atomicvar,prefetchmalloc,memmoveopt"]
  GcFlags = "all=-d=forceinline=1 -ccmp_gen -bytesstringbytesopt -d=aarch64ldst=all -d=blockpredict=2 -aggressiveprove"
  LdFlags = "all=-funcalign=32"
  Root = "/home/runner/boostkit-perf/golang/1.26.9/aarch64/<run_id>/go-install"
```

### 限制

- 只支持 aarch64：`optimized` 在 x86_64 上构建阶段直接失败（`GOARM64`/`LDFLAGS` 与 Kunpeng 代码生成相关），
  不回退到 `base`，因此 `architecture=all` 会让 x86_64 分支失败。
- 只应用当前 fork 分支实际支持的开关；上表列出的 `kpmemopt`、`abiinternal`、`-aggressivepatterns`、
  `-aggressivelooprotate`、`-aggressivedse` 需要更新的 fork 源码才会生效，换分支后无需改代码，重新探测即可。
- 被测工具链是 fork + 上游 1.26.9 补丁，除 prove pass 外与官方 1.26.9 一致；不与 `base` 做同架构前后对照，
  跨架构只与 `x86_64 optimized` 配对（本变体尚未提供 x86_64）。

## 指标与结果

Bent 原生 `bench/<runstamp>.Baseline.stdout` 保存为 `benchmark_go_bench.txt`。脚本对 20 项逐一检查：每项必须有
恰好 15 条正数 `ns/op` 原始测量，取中位数作为报告值；缺项、多项或出现不同源 benchmark 时测试失败。指标名称
包含 Bent 的原始 shortname、原始 benchmark 名称（含并发后缀）和 `ns/op`，数值越低越好。

结果目录保存：

| 文件 | 内容 |
|---|---|
| `bent-run.log` | Bent 安装与运行的控制台日志。 |
| `benchmark_go_bench.txt` | Bent 原始 `.stdout`，包含每项 15 轮测量。 |
| `benchmark_golang.json` | 20 项 `ns/op` 中位数及原始名称。 |
| `benchmarks.toml`、`suites.toml`、`configurations.toml` | 本次实际使用的配置副本。 |
| `build_variant.json` | 构建变体；`optimized` 还记录 fork 提交、上游补丁、自举包哈希、请求/生效/丢弃的开关和探针结果。 |
| `build/` | `optimized` 的 `make.bash`、上游同步、开关探测和探针日志。 |

Framework 通过 `case.yaml` 分别调用构建、启动、测试和停止脚本。直接执行入口脚本 `golang_test.sh` 也使用这些
阶段函数。正式与开发工作流提供 `base`、`optimized` 下拉选项，默认 `base`。基础版调用
`scripts/builders/base.sh` 安装官方预编译 Go；调优版调用 `scripts/builders/optimized.sh` 在本次任务目录内从源码
构建 Kunpeng Go。启动、测试和停止阶段共用 `scripts/stages/` 下的脚本。`scripts/common.sh` 提供阶段间一致的
私有路径约定和 Go 环境变量，结果解析位于 `scripts/results/`。`stop` 删除本次私有 Go 运行目录。也可在目标机器
独立执行：

```bash
bash software/Toolchain/golang/golang_test.sh \
  --version 1.26.9 \
  --variant optimized \
  --results-dir /home/runner/boostkit-perf/golang/results/1.26.9/optimized
```

独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`；未指定结果目录时，调优版结果位于该版本下的
`optimized/` 子目录。正式工作流中调优版归档到 `Toolchain/golang/1.26.9/optimized/<时间戳_Run ID>/`，且不会更新
基础版的 `baseline.json`。
