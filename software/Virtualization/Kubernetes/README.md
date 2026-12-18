# Kubernetes 6.0.1 性能测试（k3s Pod 内运行 UnixBench 系统指数）

> 软件名称：本用例在 `config/categories.yaml`、`case.yaml` 与流水线中的软件名称为 `Kubernetes`（分支 `adapt-Kubernetes-6.0.1`）；UnixBench 6.0.1 是本用例的测试工具。

本用例在 x86_64、aarch64 上分别运行上游 UnixBench 6.0.1 的完整系统指数测试，
**构建和测试都在本次任务专属的 Kubernetes Pod 内执行**（k3s 单节点集群，Pod 内
是 openEuler 24.03 LTS SP4 容器）。与 KVM 参考虚拟机版本、Docker 容器版本相比，
被测软件、源码归档、构建命令、`./Run` 口径、解析器和 26 条指标完全一致，
差别只在隔离与调度方式：kubelet 的 static CPU manager 把整颗 NUMA 节点的
独占核分配给 Pod，Pod 与宿主共享内核，虚拟机有独立内核。

软件入口为 `Kubernetes_test.sh`。Framework 根据 `case.yaml` 依次调用构建、启动、
测试和停止函数；独立入口也调用同一组函数。`scripts/builders/base.sh` 负责启动私有
k3s 集群、创建参考 Pod 并在其中编译 UnixBench，`scripts/stages/` 负责 Pod 校验、
测试和清理，`scripts/results/` 负责解析官方报告。`optimized` 构建入口尚未实现，
选择后在构建阶段明确失败。

## 参考环境与预置条件的对应关系

| 预置条件 | 本用例的实现 |
|---|---|
| 32 vCPU | Pod 的 `requests.cpu == limits.cpu == "32"`（Guaranteed QoS），kubelet 以 `cpu-manager-policy=static` 把这些核作为独占核分配，`topology-manager-policy=single-numa-node` 保证 32 个核在同一 NUMA 节点内；Pod 内 `nproc`、`getconf _NPROCESSORS_ONLN` 由挂载的 CPU 视图保证为 32，`./Run` 因此生成 1 + 32 副本 |
| 64 GiB 内存 | Pod 的 `requests.memory == limits.memory == "64Gi"`；启动后从 `kubectl get pod` 的 `resources` 复核，内存上限由 kubelet cgroup 生效，证据文件记录宿主 cgroup 的 `memory.limit_in_bytes` |
| 操作系统 | openEuler 24.03 LTS SP4 官方 docker 归档（`/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`，SHA-256 校验），解压后用 `k3s ctr -n k8s.io images import` 导入；构建阶段读取 Pod `/etc/os-release` 并校验 `VERSION_ID="24.03"` |
| UnixBench 版本 | 上游 v6.0.1 固定归档（SHA-256 `e52257ae…e31faa`），`Run` 中 `version = "6.0.1"` |
| `make all` | `make -C ${PERF_WORK_DIR}/byte-unixbench-6.0.1/UnixBench -j32`，使用上游默认编译选项，不修改源码 |
| `./Run` 副本数 | 上游 `Run` 的系统测试组 `maxCopies => 0`，实际等价于「按 CPU 数」，在本 Pod 内为 32 个副本；无需、也没有修改 `Run` |
| BIOS SRIOV / HIBOOST | 属于宿主机 BIOS 事实，不由用例修改；两台参考机型的 BIOS 配置见 PR 说明 |

宿主机只需要 `sudo`（免密）和网络（首次下载 k3s 与镜像归档），不需要预装
kubectl、containerd CLI 或 Kubernetes 集群；k3s 二进制、私有集群数据目录、
Pod、镜像都在本任务结束后清理。

## 私有临时 k3s 集群（每次运行）

k3s 版本固定 `v1.32.13+k3s1`，x86_64 使用 `k3s`、aarch64 使用 `k3s-arm64`，
SHA-256 取自同版本 `sha256sum-amd64.txt` / `sha256sum-arm64.txt` 并写死在
`scripts/common.sh` 中：

| 资产 | sha256 |
|---|---|
| `k3s`（x86_64） | `4aaf9825a92dc885856baab578f18e1881e8d381d42578bcbdabd5d7b7285865` |
| `k3s-arm64`（aarch64） | `66b5f9991fe6973169b3eb6e2200022474bb7242d702ada825fa467991717d3a` |

缓存路径 `/home/runner/software/k3s/<version>/k3s-<arch>`（附 `.sha256sum`）；
缓存缺失时用 `with_network_proxy curl` 下载到 `${PERF_WORK_DIR}`，校验通过后
`install -m 0755` 到缓存。构建阶段启动完全私有的单节点集群（不使用 systemd，
不写 `/etc` 下的 k3s 配置）：

```bash
k3s server \
  --data-dir ${PERF_WORK_DIR}/k3s/data \
  --write-kubeconfig ${PERF_WORK_DIR}/k3s/kubeconfig \
  --node-name boostkit-kubernetes \
  --disable traefik,servicelb,metrics-server,local-storage,coredns \
  --flannel-backend=none --disable-network-policy --disable-kube-proxy \
  --kubelet-arg=cpu-manager-policy=static \
  --kubelet-arg=topology-manager-policy=single-numa-node \
  --kubelet-arg=topology-manager-scope=pod \
  --kubelet-arg=reserved-cpus=0-1 \
  --kubelet-arg=fail-swap-on=false
```

后台启动并写 `${PERF_WORK_DIR}/k3s/server.log`，轮询 `kubectl get --raw /readyz`
最多 300s；服务器退出或超时会打印日志尾部并让构建阶段失败（返回 30），
不静默降级。停止阶段用 `SIGTERM` 结束进程（超时再 `SIGKILL`），并删除私有
data-dir 与 kubeconfig。

k3s 创建 Pod 沙箱需要 pause 镜像 `docker.io/rancher/mirrored-pause:3.6`；构建阶段
先检查本次私有 containerd 是否已有该镜像，缺失时优先导入 Runner 缓存
`/home/runner/software/k3s/<version>/pause-3.6.tar`，再尝试直接拉取（设置
`PERF_PROXY` 时经代理拉取），最后尝试公共镜像源并打回官方 tag；成功后导出到缓存，
后续运行不再访问镜像仓库。全部途径都失败时打印拉取日志并让构建阶段失败
（返回 30），不会留下无法创建 Pod 的集群。

## 镜像与参考 Pod

镜像复用 openEuler 24.03 LTS SP4 官方归档：先校验归档 SHA-256，再解压成 docker
tar，从 `manifest.json` 读取镜像名与 `architecture`（x86_64↔amd64、aarch64↔arm64），
用 `k3s ctr -n k8s.io images import` 导入 kubelet 读取的 `k8s.io` 命名空间，
导入后核对镜像存在。Pod 规格：

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: boostkit-unixbench-<架构>-<运行 ID>
spec:
  nodeName: boostkit-kubernetes
  hostNetwork: true
  dnsPolicy: Default
  restartPolicy: Never
  tolerations:
    - operator: Exists
  containers:
    - name: unixbench
      image: openeuler-24.03-lts-sp4:latest
      imagePullPolicy: Never
      command: ["sleep", "infinity"]
      resources:
        requests: {cpu: "32", memory: "64Gi"}
        limits: {cpu: "32", memory: "64Gi"}
      env: [TMPDIR, UB_RESULTDIR, UB_TMPDIR, UB_OUTPUT_FILE_NAME]
      volumeMounts:
        - work / results / passwd / group / cpuinfo / online
```

- `requests == limits` 得到 Guaranteed QoS，static CPU manager 才会分配独占核；
- `hostNetwork: true` + `dnsPolicy: Default` 让 Pod 直接使用宿主网络和 DNS，
  不需要 CNI、CoreDNS 或 kube-proxy；
- 本用例刻意在 `--flannel-backend=none` 下不安装 CNI，因此节点会出现
  `NetworkUnavailable`/`NotReady`；Pod 通过 `nodeName` 直接绑定到该节点，
  并加 `tolerations: [{operator: Exists}]`，由 kubelet 直接启动（hostNetwork
  Pod 不需要 CNI）。这是本用例为「无集群依赖的单节点 Pod」做的唯一调度层取舍，
  已记录在「已知限制」；
- `imagePullPolicy: Never` 保证只使用导入的 openEuler 镜像，不访问镜像仓库；
- `${PERF_WORK_DIR}`、`${RESULTS_DIR}` 以相同绝对路径 hostPath 挂载；
  `/etc/passwd`、`/etc/group` 只读挂载，保证 `id`、`dnf` 等命令解析到与宿主一致
  的用户；32 核 `/proc/cpuinfo` 视图和 `online` 视图以只读文件挂载，口径与
  KVM 版本的 32 vCPU 一致（生成逻辑与 Docker 版本相同）；
- 设置 `PERF_PROXY` 时，Pod 注入 `http_proxy`/`https_proxy`，并把
  `/home/runner/software/anchors/` 只读挂载到 `/etc/pki/ca-trust/source/anchors/`，
  随后在 Pod 内执行 `update-ca-trust extract`；未设置时不挂载、不执行；
- 启动后仅在本 Pod 内把 openEuler 仓库地址换成 `repo.huaweicloud.com/openeuler`。

`kubectl wait --for=condition=Ready --timeout=300s` 等待就绪；失败时打印
`get pod -o yaml` 与 `describe pod` 后返回 40。「独占核」的实际分配由 kubelet
决定，Pod 就绪后从宿主 cgroup 读取 `cpuset.cpus`，把它写回 Pod 的 `online` 视图，
因此 `getconf` 与真实分配一致；证据文件同时记录 kubelet 分配值。

Pod 内默认以 root 运行（kubelet 不提供 `exec --user`），编译和测试通过
`kubectl exec` 执行；每个阶段结束把 `${PERF_WORK_DIR}` 中 Pod 写出的目录与
`${RESULTS_DIR}` chown 回 runner 用户，结果归属与清理权限与其他版本一致。

## 数据与运行顺序

1. 在 Pod 内确认编译产物和 Perl `Time::HiRes` 可用。
2. 在 Pod 内进入 `UnixBench` 目录，执行上游完整默认命令：

   ```bash
   ./Run
   ```

3. `Run` 先测试 1 个副本，再按检测到的 CPU 数（32）测试多副本。测试包含官方
   系统指数的 12 个子项，包括三项 File Copy I/O；不传 `-i`、`-c` 或子项名，
   保留上游默认迭代次数和各子项参数。
4. 解析两个完整档位的原始结果和指数。停止阶段删除本次 Pod 并关闭私有 k3s。

该命令和副本规则来自上游 [UnixBench 使用说明](https://github.com/kdlucas/byte-unixbench/blob/v6.0.1/UnixBench/USAGE)。
脚本仅通过以下上游环境变量指定文件位置，不改变测试口径：

| 变量 | 设置值 | 用途 |
|---|---|---|
| `UB_RESULTDIR` | `${RESULTS_DIR}/unixbench-official`（宿主与 Pod 内同一路径） | 保存官方文本报告、HTML 和日志 |
| `UB_TMPDIR` | `${PERF_WORK_DIR}/unixbench-tmp`（宿主与 Pod 内同一路径） | File Copy 的临时数据位于 Runner 持久磁盘，不使用 `/tmp` |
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
解析器要求多副本档位必须等于参考 Pod 的 32 vCPU 数。子项缺失、只生成
`Partial Index`、或副本数不符合参考环境时，测试直接失败。

| 产物 | 内容 |
|---|---|
| `unixbench-official/unixbench-index` | 上游官方文本报告（Pod 直接写入宿主挂载目录） |
| `container-environment.txt` | 宿主架构/CPU、`k3s --version`、`kubectl version`、节点容量与 allocatable、Pod YAML 与 `describe`、Pod 内 `os-release`/`lscpu`/`meminfo`/`nproc`/`getconf`/`/proc/cpuinfo` 行数/`online`、Pod `/proc/self/cgroup`、宿主 cgroup 的 `cpuset.cpus`/`cpuset.mems`/`memory.limit_in_bytes`；找不到 cgroup 目录时记录搜索过程而不是静默跳过 |
| `benchmark_unixbench_raw.log` | 完整控制台输出 |
| `benchmark_unixbench.json` | 26 项指数指标、实际副本数与运行时参数（`execution_environment=kubernetes`、`container_runtime=k3s v1.32.13+k3s1`、`cpu_pinning=exclusive-cores-single-numa-node`、`huge_page_size_kb=0`） |
| `build_variant.json` | 本次选择的构建类型 |
| `results.json`、`report.md` | 独立入口生成的结果与报告；流水线由 Framework 生成正式结果 |

脱离 Workflow 执行完整流程（需在具备 sudo 的 Runner 上以 `runner` 用户执行）：

```bash
bash software/Others/Kubernetes/Kubernetes_test.sh \
  --version 6.0.1 \
  --variant base \
  --results-dir /home/runner/unixbench-results/6.0.1
```

独立运行可加 `--keep-workdir` 保留本次私有目录排查问题；默认清理该工作目录，
但保留传入的结果目录。`optimized` 目前仅验证入口会明确失败，不运行性能测试。

## 与 KVM、Docker 方案的差异

- **隔离方式**：KVM 版本是 32 vCPU 独立虚拟机；Docker 版本是单个 docker 容器；
  本版本是 k3s 单节点集群中的一个 Pod。三者测试内容和方法一致（同一归档、
  同一 `make -j32`、同一 `./Run`、同一解析器和指标），数值只能在同一隔离方式内
  比较。
- **绑核**：KVM 版本把 32 个 vCPU 1:1 绑到固定宿主 CPU；Docker 版本用
  `--cpuset-cpus` 固定到 `96-127`；Kubernetes 版本不指定具体 CPU 号，而由
  kubelet static CPU manager 从同一 NUMA 节点分配 32 个独占核（`reserved-cpus=0-1`
  保留系统核），实际分配写入证据文件并同步到 Pod 的 CPU 视图。因此**无法固定
  到 96-127**，这是与 Docker/KVM 版本最直接的差异。
- **内存**：KVM 版本用 64 GiB 2M hugepage 直接支撑虚拟机内存；Docker 的
  `--memory` 与 Kubernetes 的 `limits.memory` 都只设置 cgroup 内存上限，不能把
  2M 大页作为后备内存，本用例记录 `huge_page_size_kb: 0`。
- **操作系统**：预置条件要求 openEuler 24.03 LTS SP1；仓库现有基础镜像为 SP4，
  本用例沿用 SP4，并在 PR 中记录该偏差。
- **UnixBench 版本**：预置条件正文来自上游 master 文档，但其 `Run` 的
  `maxCopies => 0`（按 CPU 数）与 6.0.1 完全一致，`sed 16 => nproc` 对两者都是空操作；
  本用例保持 6.0.1 不变。
- **SRIOV / HIBOOST**：属于宿主 BIOS 与网卡配置，不在用例脚本内修改。

## 已知限制

- 容器与宿主共享内核，Pod 内 `uname`/`/proc/version` 反映宿主内核，不是 openEuler
  24.03 的内核；KVM 版本才有独立 guest 内核。
- 不安装 CNI（`--flannel-backend=none`），节点会出现 `NetworkUnavailable`/`NotReady`；
  Pod 用 `nodeName` 直绑 + 全量 toleration 启动。hostNetwork Pod 不依赖 CNI，
  但这也意味着本用例不验证 Service/DNS/跨节点网络。
- 32 个独占核由 kubelet 从单个 NUMA 节点内部分配，**不能保证是 `96-127`**；
  实际核号见 `container-environment.txt` 的 `cpuset.cpus`。
- 32 核口径由「真实独占核 + 32 核 CPU 视图」共同实现；`lscpu` 等直接读 sysfs
  的工具仍能看到宿主全部 CPU，证据文件里如实记录。
- `k3s` 需要 root（kubelet、containerd、cgroup 写权限），Runner 必须提供免密
  sudo；私有集群不注册为系统服务，不写 `/etc` 配置，停止时删除 data-dir。
- cgroup 布局随 Runner 不同（v1 分控制器 / v2 统一层级），证据函数两种都支持，
  找不到时打印搜索路径与候选目录。
- 本地 WSL 自测只跑功能链路（4 核/4Gi 覆盖、1 + 4 副本）；如果本机能起 k3s 就
  跑完整生命周期，起不来则记录真实错误，不伪造成功。完整 1 + 32 副本与官方指数
  由 aarch64 Blue 流水线产出。
