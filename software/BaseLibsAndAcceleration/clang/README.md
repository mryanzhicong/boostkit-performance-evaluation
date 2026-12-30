# Clang 23.1.4 性能测试

本用例在 x86_64、aarch64 Runner 上部署 LLVM 官方预编译 Clang 工具链
（`LLVM-23.1.4-Linux-X64.tar.xz` / `LLVM-23.1.4-Linux-ARM64.tar.xz`），使用 SQLite
官方固定版本源码（amalgamation 与 `speedtest1`）作为基准负载，进行开箱性能对比。
不从源码编译 LLVM，不安装系统级 Clang 软件包，不做绑核或调优。**构建与测试全部在
openEuler 24.03 LTS SP4 容器内运行**（基镜像与用法参照 MySQL 用例），容器不绑核、
不绑 NUMA、使用宿主机网络；源码、工具链和结果目录通过 bind mount 保存在宿主机。

软件入口为 `clang_test.sh`。Framework 通过 `case.yaml` 分别调用构建、启动、测试和
停止阶段；直接执行入口脚本也使用这些阶段函数。基础版构建位于
`scripts/builders/base.sh`，公共路径在 `scripts/common.sh`，结果处理位于
`scripts/results/`。工作流可选择 `base` 或 `optimized`，默认 `base`；
`optimized` 构建尚未实现，选择后会在构建阶段明确失败，不会退回基础版。

## 软件与测试工具

| 项目 | 来源与版本 | 位置 |
|---|---|---|
| Clang | [LLVM 官方 GitHub Release](https://github.com/llvm/llvm-project/releases/tag/llvmorg-23.1.4) 预编译 tarball | 宿主机优先读取 `/home/runner/software/clang/`，缺失时下载并校验；容器内解压到 `${PERF_WORK_DIR}/llvm` |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/) | 优先读取 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载；SHA-256 校验后 `docker load` |
| SQLite amalgamation | 官方 `https://www.sqlite.org/2026/sqlite-amalgamation-3540100.zip`（版本 3.54.1） | `${PERF_WORK_DIR}/benchmark/amalgamation/` |
| SQLite 源码树 | 官方 `https://www.sqlite.org/2026/sqlite-src-3540100.zip`（含 `speedtest1.c`） | `${PERF_WORK_DIR}/benchmark/sqlite-src/` |

SQLite 官方公布的是 SHA3-256（不提供 SHA-256），脚本用 `python3 hashlib.sha3_256`
校验；LLVM tarball 使用官方 Release 的 SHA-256。两者校验失败都会中止。

| 包 | 下载地址 | 校验值 |
|---|---|---|
| `LLVM-23.1.4-Linux-X64.tar.xz` | <https://github.com/llvm/llvm-project/releases/download/llvmorg-23.1.4/LLVM-23.1.4-Linux-X64.tar.xz> | SHA-256 `25d814fda50d5fb0084b42be09605d8b1595d49d5e2e03a3345d7e112ff6f9f3` |
| `LLVM-23.1.4-Linux-ARM64.tar.xz` | <https://github.com/llvm/llvm-project/releases/download/llvmorg-23.1.4/LLVM-23.1.4-Linux-ARM64.tar.xz> | SHA-256 `9b27cf263d711aa6ebfd4045ab241d947bd09b3cd19ffa5728f48a80c9eb3a91` |
| `sqlite-amalgamation-3540100.zip` | <https://www.sqlite.org/2026/sqlite-amalgamation-3540100.zip> | SHA3-256 `92281c86e2957f9b9305890f9ac04204caa7b677cc868dc326d942689df28e30` |
| `sqlite-src-3540100.zip` | <https://www.sqlite.org/2026/sqlite-src-3540100.zip> | SHA3-256 `877c6f4996ce7adb368686bce21638de9e3d91534832ad3d9d119037d1bc22ad` |

离线包文件名与上游资产完全一致（LLVM 为 `LLVM-<版本>-Linux-X64/ARM64.tar.xz`，SQLite 为
官方 zip 文件名），不带额外后缀；版本由表中的校验值固定。

下载源按运行环境选择：设置 `PERF_PROXY` 时使用上表的官方地址并走代理；Blue 直连 Runner
访问境外站点受限时，LLVM tarball 默认改用清华 TUNA 的 GitHub Release 镜像：

| 架构 | 镜像地址 |
|---|---|
| `x86_64` | <https://mirrors.tuna.tsinghua.edu.cn/github-release/llvm/llvm-project/LLVM%2023.1.4/LLVM-23.1.4-Linux-X64.tar.xz> |
| `aarch64` | <https://mirrors.tuna.tsinghua.edu.cn/github-release/llvm/llvm-project/LLVM%2023.1.4/LLVM-23.1.4-Linux-ARM64.tar.xz> |

TUNA 镜像的文件大小与官方 Release 资产一致（2017061664 / 1829686400 字节），下载后仍按
上表 SHA-256 校验。SQLite 没有已核实的国内镜像，因此 Blue 直连 Runner 必须把两个 zip
预置到 `/home/runner/software/clang/`；缺失且未设置 `SQLITE_BENCHMARK_BASE` 时会明确
失败而不是长时间重试。`LLVM_ARCHIVE_URL`、`LLVM_RELEASE_BASE`、`SQLITE_BENCHMARK_BASE`
均可覆盖默认选择。

脚本在容器内通过 `dnf` 安装缺失的系统依赖：`tar`、`xz`、`unzip`、`sed`、`findutils`、
`gawk`、`coreutils`、`curl`、`python3`、`which`、`diffutils`、`bash`、`glibc-devel`、
`gcc`、`binutils`。后三者提供 C 标准库头文件、启动对象、GCC 运行库与系统链接器，
供预编译 Clang 编译和链接 SQLite 使用；实际基准仍由 `${CLANG_BIN}` 编译。
构建 `speedtest1` 时在容器内通过 `gcc -print-file-name=crtbeginS.o` 定位 GCC
运行库目录，检查启动对象存在后用 `--gcc-install-dir` 显式传给 Clang，避免
openEuler 的 GCC 目录未被上游预编译 Clang 自动识别；冒烟和正式构建使用同一逻辑。
容器内仓库切换为
华为云 openEuler 镜像。启用 `PERF_PROXY` 时，容器挂载代理 CA 证书并执行
`update-ca-trust extract`，下载走代理。

## 部署与版本核对

LLVM tarball 优先读取 `/home/runner/software/clang/<包名>`，其次本次任务目录缓存
（离线包会先复制到该目录，容器才能读取），最后使用上节选择的下载地址（代理环境为官方
GitHub Release，直连环境为 TUNA 镜像）。
解压后脚本自动定位携带 `bin/clang` 的目录并作为工具链根目录：

以下命令在私有容器内执行（归档先复制到 `${PERF_WORK_DIR}`，容器才能读取）：

```bash
docker exec "${CLANG_CONTAINER_NAME}" tar -xJf \
  "${PERF_WORK_DIR}/LLVM-23.1.4-Linux-X64.tar.xz" -C "${PERF_WORK_DIR}/llvm-unpack"
docker exec "${CLANG_CONTAINER_NAME}" "${PERF_WORK_DIR}/llvm/bin/clang" --version  # 必须报告 23.1.4
```

构建阶段还会检查 `clang`、`clang++` 可执行、`ldd` 无缺失依赖，并把实际版本写入
`PERF_ACTUAL_VERSION_FILE`，不直接写请求版本。工具链仅位于本次任务私有目录。
在确认版本后，构建阶段还会用被测 Clang 编译、链接并运行一个小型 C 程序，覆盖标准
头文件、GCC 启动对象、数学库、线程库和动态加载；预检失败立即终止，不进入 SQLite
阶段。SQLite 冒烟运行的输出保存在 `${RESULTS_DIR}/speedtest1-smoke.log`，失败时也打印到控制台。

## 容器

每个任务创建且仅创建一个私有容器 `boostkit-clang-<架构>-<run-id>`，带
`boostkit.clang.run-id=<run-id>` 归属标签。启动方式：

```bash
docker run --detach --name "${CLANG_CONTAINER_NAME}" \
  --label "boostkit.clang.run-id=${PERF_RUN_ID}" \
  --network=host --user "$(id -u):$(id -g)" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  "${CLANG_CONTAINER_IMAGE}" sleep infinity
```

- 不使用 `--cpus`、`--cpuset-cpus`、`--cpuset-mems`：不绑核、不绑 NUMA。
- `--network=host`：容器直接使用宿主机网络。
- `${PERF_WORK_DIR}` 与 `${RESULTS_DIR}` 以宿主机原路径挂载，工具链和所有测试结果都
  落在宿主机指定目录。
- 容器内仓库切换为华为云 openEuler 镜像；启用 `PERF_PROXY` 时挂载代理 CA 证书并执行
  `update-ca-trust extract`，`dnf`/`curl` 下载走代理。
- `stop` 阶段只停止并删除带本任务归属标签的容器，重复调用安全。

## 基准数据与正式测试

`start` 阶段下载并校验两份 SQLite 包，在容器内解压到 `${PERF_WORK_DIR}/benchmark/`，
再以被测 clang 冒烟构建 `speedtest1` 并运行 `--size 100 --testset mix1 --memdb` 一次，确认工具链、基准源码和
链接环境可用；冒烟产物随后丢弃。正式测试只对已验证的组合计时。

`test` 阶段在容器内固定每档 5 轮（`CLANG_ROUNDS` 可覆盖），用 `date +%s.%N`
前后差值计时：

1. **compile 场景**（编译吞吐）：对 `sqlite3.c` 分别以 `-O0`、`-O2`、`-Os` 各编译
   5 轮，记录每轮墙钟时间与 `sqlite3.o` 大小：

   ```bash
   "${CLANG_BIN}" -O2 -c sqlite3.c -o sqlite3-O2-r1.o
   ```

2. **speedtest1 场景**（生成代码质量）：以 `-O2` 构建官方 `speedtest1`，再以
   `--memdb` 分别按 `--size 100` 和 `--size 500` 各运行 5 轮，记录每轮墙钟
   时间与可执行文件大小：

   ```bash
   "${CLANG_BIN}" -O2 -I"${AMALGAMATION_DIR}" speedtest1.c sqlite3.c -lm -o speedtest1
   ./speedtest1 --size 100 --testset mix1 --memdb
   ```

固定负载参数写入结果的 `parameters`：SQLite 3.54.1、三个编译档位、两个运行档位、
5 轮。CPU 型号与核数记录在系统信息中，不跨架构强行统一。

`speedtest1 --size` 是相对规模系数（默认 100），不是行数。当前正式运行档位为
100/500；此前 100000/500000 档位的结果不能与当前档位直接比较，需重新测试。
实际耗时取决于下载速度、CPU 与内存；调整后的负载尚需在目标 Runner 上测量耗时。

冒烟与正式运行共用 `--testset mix1 --memdb`，不传数据库文件名。`--memdb test.db`
会让初始连接使用内存库，但 `app` 子测试仍尝试重新打开磁盘上的 `test.db`，导致失败；
不传文件名时 `app` 复用现有连接。测试集与内存模式也记录在结果 `parameters` 中。

## 指标与产物

每个"场景 + 负载档位"组合保留 3 个字段，不做平均、加权或跨场景聚合，总计
`5 × 3 = 15` 个指标：

| 字段 | 指标名格式 | 单位 | 方向 |
|---|---|---|---|
| median wall time | `compile sqlite3.c --opt=<档位>: median wall time` / `speedtest1 --size=<档位>: median wall time` | s | 越小越好 |
| fastest wall time | 同上，`: fastest wall time` | s | 越小越好 |
| artifact size | 同上，`: artifact size` | KiB | 越小越好 |

解析器要求 5 个负载档位全部出现、轮数一致且等于 5、墙钟时间为有限正数、产物大小
为正数；缺失或异常时失败，不补零、不估算。报告按 `compile` / `speedtest1` 分组，
每行是负载档位，列为三个字段。

| `${RESULTS_DIR}` 中的产物 | 内容 |
|---|---|
| `sqlite_clang_raw.log` | 每轮结构化 `result scenario=...` 行与完整控制台输出 |
| `benchmark_clang.json` | 15 个指标、来源字段与固定参数 |
| `build_variant.json` | 构建变体标识 |
| `actual-version.txt` | 从产物读取的实际版本 |
| `results.json`、`status.json`、`report.md` | 独立入口生成的状态、指标与单架构报告 |

`stop` 阶段停止并删除本任务的容器（按归属标签校验），无需停止其他服务；宿主机的
`${PERF_WORK_DIR}` 由 Framework 或独立入口清理，`${RESULTS_DIR}` 保留。脱离 Workflow 执行完整流程：

```bash
bash software/Toolchain/clang/clang_test.sh \
  --version 23.1.4 \
  --variant base \
  --results-dir /home/runner/boostkit-perf/clang/results/23.1.4
```

独立运行时 `--variant` 可选 `base` 或 `optimized`，默认 `base`；调优版结果位于该版本
下的 `optimized/` 子目录。排错时可加 `--keep-workdir` 保留 LLVM 工具链和基准源码。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`43569260310-1`（结果目录时间 2026-11-14 15:12:31 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43569260310（attempt 1）
- 版本记录时间：`2026-11-14T07:07:12Z`
- 版本：请求 `23.1.4` / 实际 `23.1.4`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：variant=base
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：sqlite 3.54.1
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/clang/23.1.4/2026-11-14-15-12-31_43569260310-1/aarch64/normalized_result.json）

指标总数：15 项（全部列出，无截断）

#### compile

| 负载档位 | median wall time（s） | fastest wall time（s） | artifact size（KiB） |
|---|---|---|---|
| -O0 | 0.965 | 0.958 | 1578.0 |
| -O2 | 11.977 | 11.96 | 1579.7 |
| -Os | 8.427 | 8.401 | 1179.5 |

> 编译耗时、运行耗时与产物大小均为越小越好。

#### speedtest1

| 负载档位 | median wall time（s） | fastest wall time（s） | artifact size（KiB） |
|---|---|---|---|
| 100 | 2.77 | 2.764 | 1314.6 |
| 500 | 19.981 | 19.882 | 1314.6 |

> 编译耗时、运行耗时与产物大小均为越小越好。


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

