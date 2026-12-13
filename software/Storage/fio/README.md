# fio 3.34 性能测试（4k 随机读写，qd1 + qd128 两套 workload，KVM 参考虚拟机）

本用例在 x86_64、aarch64 上分别测量 fio 3.34 的 **4k 随机读写**能力。它是一个软件、
两套 workload，**在同一次运行、同一台参考虚拟机内依次执行**：

| workload profile | numjobs | iodepth | 使用逻辑卷 | 运行标题里的软件名 |
|---|---:|---:|---:|---|
| `qd1` | 1 | 1 | 1 个（16 GiB） | `fio` |
| `qd128` | 4 | 128 | 4 个（各 16 GiB） | `fio` |

两套 profile 共用 `rw=randrw`、`rwmixwrite=30`、`rwmixread=70`、`direct=1`、
`ioengine=libaio`、`thread`、`bs=4k`、`ramp_time=300`、`runtime=600`、`time_based`；
`qd128` 的 4 个 fio 作业分别绑定到 4 个逻辑卷（`/dev/vdb`…`/dev/vde`），`qd1` 只用
`/dev/vdb`。参考虚拟机 4 vCPU、8192 MiB，测试阶段在虚拟机内用 `taskset -c 0` 把 fio
钉在 vCPU 0 上运行，每个 profile 6 轮（1 轮预热 + 5 轮有效），指标取 5 轮中位数。

- 入口脚本：`fio_test.sh --version 3.34 [--variant base] --results-dir <dir>`
- 变体：`base`（默认）与 `optimized`（尚未实现，构建阶段明确失败，不退回基础版）
- 架构：宿主与虚拟机同架构（x86_64 / aarch64）
- 分类：`Storage`

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| 被测软件 / 压测工具 | [fio](https://github.com/axboe/fio) 3.34（openEuler 24.03 LTS SP4 仓库包 `fio-3.34-6.oe2403sp4`，两个架构同名同版本） | 公共离线目录 `/home/runner/software/fio/rpms/<arch>/` → 本任务缓存 `${PERF_WORK_DIR}/fio-rpms/` → 宿主机 `dnf download --resolve --alldeps`；安装进虚拟机 `/usr/bin/fio` |
| 参考虚拟机镜像 | [openEuler 24.03 LTS SP4 官方虚拟化镜像](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/virtual_machine_img/)（按架构 `qcow2.xz` + `.sha256sum` 校验） | 优先读取 `/home/libvirt-images/boostkit-fio-golden-<arch>.qcow2`；每次运行只创建 qcow2 overlay，不重装系统 |
| 宿主存储池 | 宿主 `truncate` 稀疏文件 → `losetup` → LVM VG `fio-vg` → 4 个 16 GiB 逻辑卷 `data1…data4`，首次创建时用 `/dev/urandom` 预埋 | `/home/libvirt-images/fio-storage/fio/`（跨运行保留，仅首次预埋） |
| 作业文件 | 宿主渲染，`scp` 进虚拟机 `/root/fio/` | `randrw_4k_qd1.fio`、`randrw_4k_qd128.fio` |

## 运行环境（本用例不使用容器）

**测试不在容器内执行，而是在本次任务专属的 KVM 参考虚拟机内执行**：虚拟机 4 vCPU、
8192 MiB，由 libvirt 定义并挂载宿主逻辑卷作为块设备（`<disk type='block'>` 直通为
`/dev/vdb`…`/dev/vde`）。用例不使用仓库通用的 openEuler 容器，因此「容器基础镜像
URL / SHA-256 / `docker load` / `docker run` 参数」等容器六项在本用例中不适用：

本用例**不使用容器**：预置条件要求「host 创建逻辑卷并预埋数据、虚拟机挂载逻辑卷、虚拟机内
`taskset -c 0 fio`」，逻辑卷到虚拟机的块设备直通由 libvirt 域表达，容器共享宿主内核、无法提供
独立块设备直通与 vCPU 亲和性语义。**没有镜像加载、容器创建/清理步骤**，宿主只负责一次性准备
镜像、SSH 密钥与存储池；fio 的安装、作业文件与全部测量都在虚拟机内完成。CPU、内存、NUMA
不额外设 cgroup 配额——虚拟机的规格就是边界（4 vCPU / 8192 MiB）。

## 参考环境与预置条件的对应关系

| 预置条件 | 本用例的做法 |
|---|---|
| 宿主创建逻辑卷并预埋数据 | `ensure_fio_storage`：稀疏文件 → loop → `vgcreate fio-vg` → `lvcreate data1…data4`（每个 16 GiB，首次用 `dd` 写入随机数据），标记文件记录 `4x16G` |
| 逻辑卷挂载到虚拟机 | `emit_fio_vm_xml` 为每个逻辑卷生成一个 `<disk type='block' device='disk'>`，virtio-blk |
| 在虚拟机中执行 | fio 与作业文件都在虚拟机内，`qd1` 用 `/dev/vdb`，`qd128` 用 `/dev/vdb`…`/dev/vde` |
| `taskset -c 0 fio <job>` | 两个 profile 都在虚拟机内执行该命令原样，fio 线程继承 vCPU 0 的亲和性掩码 |
| 操作系统 | openEuler 24.03 LTS SP4 cloud 镜像；构建阶段读取虚拟机 `/etc/os-release` 并强制校验 `VERSION_ID="24.03"` |

## 宿主准备（Runner 一次性）

1. 安装 `libvirt`/`qemu-kvm` 与 `virsh`、`qemu-img`、`ssh`、`scp`，并允许 runner 用户免密执行
   `sudo virsh`、`sudo losetup`、`sudo vgcreate` 等存储命令。
2. 执行 `scripts/host/prepare-vm-host.sh`：下载并校验 openEuler 24.03 LTS SP4 虚拟机镜像到
   `/home/libvirt-images/boostkit-fio-golden-<arch>.qcow2`，生成 `/home/runner/software/fio/vm/id_ed25519`。
3. 打开 `net.ipv4.ip_forward`：虚拟机要通过 `virbr0` 的 NAT 访问软件源安装 fio；脚本发现该值
   为 0 时会尝试 `sysctl -w`，失败则记录警告并自动切换到「宿主下载 RPM + 虚拟机离线安装」。
4. 存储池（`fio-vg` 与 4 个逻辑卷）由构建阶段按需创建，跨运行保留；只有首次创建时预埋随机数据。

## 虚拟机生命周期（每次运行）

1. `resolve_accel`：有 `/dev/kvm`（或 `sudo` 可读）→ KVM；否则降级 TCG 并记录（仅功能验证）。
2. `ensure_fio_storage`：确保 4 个逻辑卷存在并已预埋。
3. `sweep_stale_fio_vms`：回收上一次运行遗留的 `boostkit-fio-*` 域与 `runs/<run-id>` 目录。
4. `qemu-img create` 生成 overlay，`virsh define/start` 启动域；`virsh domifaddr --source lease`
   发现 IPv4，SSH 就绪后校验 `nproc` 等于 4。
5. 校验虚拟机 `/etc/os-release` 为 openEuler 24.03。
6. 虚拟机内安装 fio（可出网走 `dnf`，否则宿主下载 RPM 后离线安装），尝试结果写入 `build-info.txt`。
7. 校验 `/dev/vdb`…`/dev/vde` 扇区数等于 16 GiB，渲染并下发两个作业文件，写 `vm-environment.txt`
   与 `format-info.txt`（含 `virsh dumpxml`、os-release、块设备队列参数）。
8. 测试阶段两套 profile 依次各跑 6 轮；停止阶段销毁域与 overlay，保留宿主数据池。

## fio 获取、虚拟机内安装与启动

fio 不编译，获取顺序固定为三级，安装动作发生在虚拟机内：

1. 公共离线目录 `/home/runner/software/fio/rpms/<arch>/`；
2. 本任务缓存 `${PERF_WORK_DIR}/fio-rpms/`；
3. 宿主 `dnf download --resolve --alldeps`（需要宿主可访问 openEuler 源）。

```bash
# 实际命令形态（虚拟机内，由 vm_exec 执行）
dnf install -y --setopt=install_weak_deps=False fio procps-ng util-linux
# 无出网时（宿主打包后 scp 进虚拟机）
dnf install -y --disablerepo="*" --nogpgcheck /root/fio-rpms/*.rpm
```

安装后校验 `fio --version` 必须等于请求的 `3.34`，否则构建阶段失败。

## 数据与运行顺序

1. 构建阶段一次性准备好数据池与虚拟机（见上节）。
2. 宿主渲染两个作业文件并 `scp` 进虚拟机 `/root/fio/`：

```bash
# 实际命令形态（宿主渲染，随后 scp 进虚拟机）
cat randrw_4k_qd1.fio randrw_4k_qd128.fio   # [global] 段即预置条件原文
```

3. 测试阶段按顺序执行两套 profile，每套 6 轮（1 轮预热 + 5 轮有效），每轮 300 s 预热 +
   600 s 计时：

```bash
# 实际命令形态：vm_exec_shell 把该命令串交给虚拟机登录 shell 执行
cd /root/fio && taskset -c 0 fio randrw_4k_qd1.fio     # qd1:   numjobs=1   iodepth=1
cd /root/fio && taskset -c 0 fio randrw_4k_qd128.fio   # qd128: numjobs=4   iodepth=128
```

4. 解析器读取 `runs/qd1/rep*.log` 与 `runs/qd128/rep*.log`，分别校验版本、作业布局
   （rw/bs/iodepth/numjobs）、错误数、有效时长与读写两段报告，任一不符即失败、绝不补零。

参数矩阵（两个架构相同）：

| profile | numjobs | iodepth | 逻辑卷 | 轮数 | ramp | runtime |
|---|---:|---:|---:|---:|---:|---:|
| qd1 | 1 | 1 | 1 | 6 | 300 s | 600 s |
| qd128 | 4 | 128 | 4 | 6 | 300 s | 600 s |

虚拟机规格：4 vCPU、8192 MiB；负载只使用 1 个 vCPU（`taskset -c 0`），故取最小可复现规格。

## 指标与产物

每套 profile 8 个性能指标 + 4 个 workload 参数，共 24 个：

| 指标 | 来源 | 单位 | 方向 |
|---|---|---|---|
| `fio.qd1.read.iops` | 5 轮 read IOPS 中位数 | IOPS | higher_is_better |
| `fio.qd1.read.bw_mib` | 5 轮 read 带宽中位数 | MiB/s | higher_is_better |
| `fio.qd1.read.clat_avg_us` | 5 轮 read 平均完成延迟中位数 | us | lower_is_better |
| `fio.qd1.read.clat_p99_us` | 5 轮 read P99 完成延迟中位数 | us | lower_is_better |
| `fio.qd1.write.iops` | 5 轮 write IOPS 中位数 | IOPS | higher_is_better |
| `fio.qd1.write.bw_mib` | 5 轮 write 带宽中位数 | MiB/s | higher_is_better |
| `fio.qd1.write.clat_avg_us` | 5 轮 write 平均完成延迟中位数 | us | lower_is_better |
| `fio.qd1.write.clat_p99_us` | 5 轮 write P99 完成延迟中位数 | us | lower_is_better |
| `fio.qd1.numjobs` / `fio.qd1.iodepth` / `fio.qd1.block_size_kib` / `fio.qd1.runtime_seconds` | workload 参数 | jobs / queue_depth / KiB / s | neutral |
| `fio.qd128.read.iops` | 5 轮 read IOPS 中位数 | IOPS | higher_is_better |
| `fio.qd128.read.bw_mib` | 5 轮 read 带宽中位数 | MiB/s | higher_is_better |
| `fio.qd128.read.clat_avg_us` | 5 轮 read 平均完成延迟中位数 | us | lower_is_better |
| `fio.qd128.read.clat_p99_us` | 5 轮 read P99 完成延迟中位数 | us | lower_is_better |
| `fio.qd128.write.iops` | 5 轮 write IOPS 中位数 | IOPS | higher_is_better |
| `fio.qd128.write.bw_mib` | 5 轮 write 带宽中位数 | MiB/s | higher_is_better |
| `fio.qd128.write.clat_avg_us` | 5 轮 write 平均完成延迟中位数 | us | lower_is_better |
| `fio.qd128.write.clat_p99_us` | 5 轮 write P99 完成延迟中位数 | us | lower_is_better |
| `fio.qd128.numjobs` / `fio.qd128.iodepth` / `fio.qd128.block_size_kib` / `fio.qd128.runtime_seconds` | workload 参数 | jobs / queue_depth / KiB / s | neutral |

产物清单：

| 文件 | 内容 |
|---|---|
| `benchmark_fio_qd1_raw.log` / `benchmark_fio_qd128_raw.log` | 每轮 fio 原始输出（含 rc） |
| `benchmark_fio.json` | 归一化结果：两套 profile 的参数、全部样本、24 个指标 |
| `randrw_4k_qd1.fio` / `randrw_4k_qd128.fio` | 实际下发给虚拟机的作业文件 |
| `format-info.txt` | 两个作业文件全文、`taskset -c 0 fio <job>` 命令、各 LUN 扇区数与调度器 |
| `vm-environment.txt` | 宿主加速器、`virsh dumpxml` 全文、逻辑卷布局、虚拟机 `os-release`/块设备队列参数 |
| `build_variant.json`、`service-state.json`、`stop-state.json` | 变体、profile 参数与虚拟机运行时快照 |

## 独立运行

```bash
# 1) 宿主一次性准备（镜像、SSH 密钥、转发）
sudo bash scripts/host/prepare-vm-host.sh --arch "$(uname -m)"

# 2) 本次运行（构建 + 启动 + 21 轮测量 + 清理）
bash fio_test.sh --version 3.34 --variant base --results-dir .perf-output/Storage/fio/3.34/$(uname -m)/local-1
```

## 已知限制

- **虚拟机而非容器**：为使「宿主逻辑卷 + 虚拟机块设备直通 + vCPU 绑定」成立，本用例在 KVM
  虚拟机内运行，不使用仓库通用的 openEuler 容器；因此镜像加载、容器创建等步骤在本用例中不适用。
- **两套 workload 串行**：单次运行总时长约为单 profile 用例的两倍（约 2 小时测量 + 准备与清理）。
- **与整机直跑的差异**：fio 在虚拟机内运行，I/O 经过 virtio-blk 与 QEMU 块层，延迟高于同硬件
  整机直跑属正常现象；本用例只用于同机型、同规格虚拟机之间的横向比较。
- **没有 KVM 时降级 TCG**：只用于验证虚拟机创建、块设备直通、作业文件下发与解析链路，性能数值
  不可用于横向比较，`build-info.txt` 会记录 `accelerator: tcg`。
- **`optimized` 变体未实现**：构建阶段明确失败（`build_fio_optimized` 返回 40），不退回 `base`。
- **虚拟机出网依赖宿主转发**：Blue 机器默认 `net.ipv4.ip_forward=0`，此时虚拟机可拿到 DHCP 地址、
  DNS 可用但出网超时，脚本会自动退回「宿主下载 RPM + 虚拟机离线安装」，两者都不可用时明确失败。

## 与参考材料的关系

- `rw=randrw`、`rwmixwrite=30`、`rwmixread=70`、`bs=4k`、`ramp_time=300`、`runtime=600`、
  `time_based`、`direct=1`、`ioengine=libaio`、`thread`、`numjobs`/`iodepth` 两组取值与
  `taskset -c 0 fio <job>` 均来自预置条件原文。
- 两个 profile 在**同一次运行**内串行执行，是为了让看板上「一个软件、两套 workload」对应
  一次 CI 运行，而不是两个互相独立的软件条目。
- 虚拟机形态、libvirt 域结构与「宿主一次性准备 + 每次运行 overlay」的组织方式沿用 main 分支
  `software/Others/unixbench` 与 `software/HPC/stream` 参考虚拟机实现，以保证同一 Runner
  上虚拟机用例的行为一致。
