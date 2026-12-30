# Container 6.0.1 性能测试（容器内运行 UnixBench 系统指数）

> 软件名称：本用例在 `config/categories.yaml`、`case.yaml` 与流水线中的软件名称为 `Container`（分支 `adapt-Container-6.0.1`）；UnixBench 6.0.1 是本用例的测试工具。

本用例在 x86_64、aarch64 上分别运行上游 UnixBench 6.0.1 的完整系统指数测试，
**构建和测试都在本次任务专属的 containerd 容器内执行**（与 KVM 参考虚拟机版本
使用同一份 UnixBench 源码、同一套构建命令、同一套 `./Run` 口径和解析器），
差别只在隔离方式：容器与宿主共享内核，虚拟机有独立内核。

软件入口为 `Container_test.sh`。Framework 根据 `case.yaml` 依次调用构建、启动、
测试和停止函数；独立入口也调用同一组函数。`scripts/builders/base.sh` 负责准备
containerd 容器并在其中编译 UnixBench，`scripts/stages/` 负责容器校验、测试和清理，
`scripts/results/` 负责解析官方报告。`optimized` 构建入口尚未实现，选择后在构建阶段明确失败。

## 参考环境与预置条件的对应关系

| 预置条件 | 本用例的实现 |
|---|---|
| 32 vCPU | 容器通过 cgroup cpuset 固定 32 个宿主 CPU：x86_64 为 `24-39,216-231`（NUMA 1 内 16 个物理核 × 2 SMT），aarch64 为 `96-127`；同时把 32 核 CPU 视图挂进容器，容器内 `nproc`、`getconf _NPROCESSORS_ONLN` 均为 32，`./Run` 因此生成 1 + 32 副本 |
| 64 GiB 内存 | `ctr run --memory-limit 68719476736`（支持的 containerd 版本）并在容器 cgroup 写 `memory.max`（cgroup v2）或 `memory.limit_in_bytes`（cgroup v1）兜底，统一为 64 GiB 内存上限；容器不支持 2M hugepage 后备内存，见「与 KVM 方案的差异」 |
| 操作系统 | openEuler 24.03 LTS SP4 官方 docker 归档（`/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`，SHA-256 校验），构建阶段读取容器 `/etc/os-release` 并校验 `VERSION_ID="24.03"` |
| UnixBench 版本 | 上游 v6.0.1 固定归档（SHA-256 `e52257ae…e31faa`），`Run` 中 `version = "6.0.1"` |
| `make all` | `make -C ${PERF_WORK_DIR}/byte-unixbench-6.0.1/UnixBench -j32`，使用上游默认编译选项，不修改源码 |
| `./Run` 副本数 | 上游 `Run` 的系统测试组 `maxCopies => 0`，实际等价于「按 CPU 数」，在本容器内为 32 个副本；无需、也没有修改 `Run` |
| BIOS SRIOV / HIBOOST | 属于宿主机 BIOS 事实，不由用例修改；两台参考机型的 BIOS 配置见 PR 说明 |

宿主机只需要 containerd、`ctr` 命令和免密 sudo，不再需要 libvirt/QEMU：优先使用
distro 自带的 containerd socket（`/run/containerd/containerd.sock` 或
`/var/run/docker/containerd/containerd.sock`），两者都不可达时用 `containerd`
二进制启动本用例专用的私有实例（`/run/containerd-unixbench/containerd.sock`，
运行结束后停止并清理），容器始终是 containerd 容器。
镜像、容器和快照都在本任务结束后清理。

## 容器规格与生命周期（每次运行）

构建阶段执行以下步骤：

1. 校验宿主具备 `ctr`、`xz`、`tar` 命令，依次探测 containerd socket 并执行
   `sudo -n ctr version`；没有可用的 socket 时启动私有 containerd 实例。
   Blue Runner 已配置免密 sudo。
2. 清理上一次异常中断遗留的 `boostkit-unixbench-*` 容器/任务/快照。
3. 校验 CPU 集合全部在线，避免 cpuset 配额不存在的 CPU 导致容器起不来。
4. 把 openEuler docker 归档解压成 tar，从归档的 `manifest.json` 读取镜像名和
   `architecture`（x86_64↔amd64、aarch64↔arm64），通过 `ctr images import`
   导入命名空间 `boostkit-unixbench`，导入后核对镜像确实存在。
5. 用如下规格创建常驻容器（名称 `boostkit-unixbench-<架构>-<运行 ID>`）：

```bash
ctr -n boostkit-unixbench run --detach --null-io --net-host \
  --snapshotter overlayfs --hostname unixbench \
  --label "boostkit.unixbench.run-id=<运行 ID>" \
  --memory-limit 68719476736 \
  --mount type=bind,src=${PERF_WORK_DIR},dst=${PERF_WORK_DIR},options=rbind:rw \
  --mount type=bind,src=${RESULTS_DIR},dst=${RESULTS_DIR},options=rbind:rw \
  --mount type=bind,src=/etc/passwd,dst=/etc/passwd,options=rbind:ro \
  --mount type=bind,src=/etc/group,dst=/etc/group,options=rbind:ro \
  --mount type=bind,src=<32-CPU cpuinfo>,dst=/proc/cpuinfo,options=rbind:ro \
  --mount type=bind,src=<cpuset>,dst=/sys/devices/system/cpu/online,options=rbind:ro \
  --env TMPDIR=... --env UB_RESULTDIR=... --env UB_TMPDIR=... \
  --env UB_OUTPUT_FILE_NAME=unixbench-index \
  "$UNIXBENCH_CONTAINER_IMAGE" "boostkit-unixbench-aarch64-<运行 ID>" sleep infinity
```

容器使用宿主网络（`--net-host`），不发布端口；工作目录和结果目录以相同绝对路径
绑定挂载；`/etc/passwd`、`/etc/group` 只读挂载，保证 `id`、`dnf` 等命令解析到
与宿主一致的用户。
openEuler 24.03 自带的 containerd（1.6/1.7）的 ctr 没有 `--user`，容器进程以
root 运行，`./Run` 与编译都在容器内完成；每个阶段结束把两个挂载目录 chown 回
runner 用户，结果文件归属与清理权限与 KVM 版本一致（`./Run` 在 KVM 版本中也是
以 root 运行）。
`--hostname`、`--memory-limit` 只在 `ctr run --help` 列出时才传入（openEuler
24.03 SP3 自带的 ctr 1.6 没有 `--hostname`），其余限制通过容器 cgroup 写入。
openEuler 24.03 自带的 containerd（1.6/1.7）的 `ctr run` 没有 `--cpuset-cpus`
（该参数 2.x 才有），所以 CPU 绑核在容器启动后直接写容器 cgroup：从
`/proc/<容器 PID>/cgroup` 解析路径，写入 `cpuset.cpus`（aarch64 `96-127`、
x86_64 `24-39,216-231`）和 `cpuset.mems`（这些 CPU 所在 NUMA 节点），
容器内所有进程（含 `./Run` 及其 32 个副本）都受该 cpuset 约束。
`getconf _NPROCESSORS_ONLN` 与 `/proc/cpuinfo` 都不受 cgroup 影响，为了让上游
`./Run` 自动检测到 32 个 CPU（和 32 vCPU 虚拟机一致），启动时额外只读挂载一份
32 核的 `/proc/cpuinfo` 与内容为 cpuset 的 `/sys/devices/system/cpu/online`。
正式工作流设置 `PERF_PROXY` 时，容器内 `dnf`/`curl` 直接使用该代理地址
（宿主网络），并把 `/home/runner/software/anchors/` 只读挂载到
`/etc/pki/ca-trust/source/anchors/` 后执行 `update-ca-trust extract`；未设置时
不挂载证书目录，也不执行证书更新。随后仅在本容器内把 openEuler 仓库地址换成
`repo.huaweicloud.com/openeuler`，再通过 `dnf` 安装构建和运行依赖
（GCC、Make、Perl、`perl-Time-HiRes` 等）。

6. 源码归档优先取 `/home/runner/software/unixbench/v6.0.1.tar.gz`，缺失时下载
   上游 v6.0.1 归档，校验固定 SHA-256 后解压到 `${PERF_WORK_DIR}`，在容器内
   `make -C ${PERF_WORK_DIR}/byte-unixbench-6.0.1/UnixBench -j32`，核对 `Run` 版本
   与 `pgms/dhry2reg`，并把实际版本写入结果目录。

启动阶段校验容器任务仍为 `RUNNING`、`nproc` 为 32、编译产物与 `Time::HiRes`
可用；测试阶段在容器内执行官方完整命令；停止阶段结束任务、删除容器和快照、
删除状态文件，因此 `stop` 幂等且可安全重跑。

## 数据与运行顺序

1. 在容器内确认编译产物和 Perl `Time::HiRes` 可用。
2. 在容器内进入 `UnixBench` 目录，执行上游完整默认命令：

   ```bash
   ./Run
   ```

3. `Run` 先测试 1 个副本，再按检测到的 CPU 数（32）测试多副本。测试包含官方
   系统指数的 12 个子项，包括三项 File Copy I/O；不传 `-i`、`-c` 或子项名，
   保留上游默认迭代次数和各子项参数。
4. 解析两个完整档位的原始结果和指数。停止阶段删除本次容器并清理快照。

该命令和副本规则来自上游 [UnixBench 使用说明](https://github.com/kdlucas/byte-unixbench/blob/v6.0.1/UnixBench/USAGE)。
脚本仅通过以下上游环境变量指定文件位置，不改变测试口径：

| 变量 | 设置值 | 用途 |
|---|---|---|
| `UB_RESULTDIR` | `${RESULTS_DIR}/unixbench-official`（宿主与容器内同一路径） | 保存官方文本报告、HTML 和日志 |
| `UB_TMPDIR` | `${PERF_WORK_DIR}/unixbench-tmp`（宿主与容器内同一路径） | File Copy 的临时数据位于 Runner 持久磁盘，不使用 `/tmp` |
| `UB_OUTPUT_FILE_NAME` | `unixbench-index` | 固定官方报告文件名 |

## 指标与产物

每个副本档位要求以下完整结果：

| 指标 | 官方报告来源 | 单位 | 方向 |
|---|---|---|---|
| 12 项子指数 | `System Benchmarks Index Values` 中各子项的 `INDEX` 列 | index | 越大越好 |
| 系统总指数 | `System Benchmarks Index Score` | index | 越大越好 |

单副本和多副本各 13 项，共 26 项。原始测量值与采样数保留在上游原始报告中，
解析器核对原始测量值与指数表的 `RESULT` 列，但不另列为对比指标；采样由上游
`./Run` 自行处理。报告按实际副本数分组，本用例固定为 `1 copy` 与 `32 copies`；
解析器要求多副本档位必须等于参考容器的 32 vCPU 数。子项缺失、只生成
`Partial Index`、或副本数不符合参考环境时，测试直接失败。

| 产物 | 内容 |
|---|---|
| `unixbench-official/unixbench-index` | 上游官方文本报告（容器直接写入宿主挂载目录） |
| `container-environment.txt` | 宿主架构/CPU、CPU 集合、内存上限、`ctr version`、任务与容器列表、镜像名、容器 `os-release`/`lscpu`/`meminfo`/cgroup 证据；构建阶段还强制校验 `VERSION_ID="24.03"` |
| `benchmark_unixbench_raw.log` | 完整控制台输出 |
| `benchmark_unixbench.json` | 26 项指数指标、实际副本数与容器参数（`execution_environment=containerd`） |
| `build_variant.json` | 本次选择的构建类型 |
| `results.json`、`report.md` | 独立入口生成的结果与报告；流水线由 Framework 生成正式结果 |

脱离 Workflow 执行完整流程（需在具备 containerd 的 Runner 上以 `runner` 用户执行）：

```bash
bash software/Virtualization/Container/Container_test.sh \
  --version 6.0.1 \
  --variant base \
  --results-dir /home/runner/unixbench-results/6.0.1
```

独立运行可加 `--keep-workdir` 保留本次私有目录排查问题；默认清理该工作目录，
但保留传入的结果目录。`optimized` 目前仅验证入口会明确失败，不运行性能测试。

## 与 KVM 方案、旧容器方案的差异

- **虚拟机 → containerd 容器**：测试内容和方法与 KVM 版本一致（同一归档、同一
  `make -j32`、同一 `./Run`、同一解析器和指标），只把隔离方式从 libvirt 虚拟机
  换成 containerd 容器；容器与宿主共享内核，虚拟机有独立内核，因此两者数值只能
  在同一隔离方式内比较，不能跨隔离方式直接横向比较。
- **大页**：KVM 版本用 64 GiB 2M hugepage 直接支撑虚拟机内存；containerd 的
  `ctr run` 没有 hugepage 限制参数，本用例用 64 GiB cgroup 内存上限替代，
  `benchmark_unixbench.json` 中记录 `huge_page_size_kb: 0`。
- **绑核**：KVM 版本把 32 个 vCPU 1:1 绑到宿主 CPU；容器版本通过容器 cgroup
  `cpuset.cpus`/`cpuset.mems` 把全部进程限制在同一组 32 个宿主 CPU 及其 NUMA
  节点上，效果等价；因为容器共享宿主内核，`getconf`/`/proc/cpuinfo` 不会随
  cgroup 变化，所以额外挂载 32 核 CPU 视图，保持上游 `./Run` 的副本数口径不变。
- **操作系统**：预置条件要求 openEuler 24.03 LTS SP1；仓库现有基础镜像为 SP4，
  本用例沿用 SP4，并在 PR 中记录该偏差。
- **UnixBench 版本**：预置条件正文来自上游 master 文档，但其 `Run` 的
  `maxCopies => 0`（按 CPU 数）与 6.0.1 完全一致，`sed 16 => nproc` 对两者都是空操作；
  本用例保持 6.0.1 不变。
- **SRIOV / HIBOOST**：属于宿主 BIOS 与网卡配置，不在用例脚本内修改。

## 已知限制

- 容器与宿主共享内核，`uname`/`/proc/version` 反映的是宿主内核，不是 openEuler
  24.03 的内核；KVM 版本才有独立 guest 内核。
- `ctr run`（containerd 1.6/1.7）不支持 2M hugepage 后备内存，也不支持
  `--cpuset-cpus`；本用例用 64 GiB 内存上限 + cgroup cpuset 写值 + 32 核 CPU 视图
  替代，`benchmark_unixbench.json` 记录 `huge_page_size_kb: 0`。
- `optimized` 构建入口未实现，构建阶段明确失败，不退回 `base` 版本。
- 本地 x86_64 自测只跑功能链路（4 核视图、1 + 4 副本），完整 1 + 32 副本与
  官方指数由 aarch64 Blue 流水线产出。
