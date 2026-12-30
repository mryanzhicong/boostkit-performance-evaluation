# DiskANN 0.7.0 性能测试

本用例在私有 openEuler 24.03 LTS SP4 容器内构建 Microsoft DiskANN 0.7.0，使用鲲鹏 v1.0.0 优化补丁提供的 `FAST_DISKANN` 路径，在 SIFT1M（100 万条 128 维 float 向量）上构建一次磁盘索引，然后执行固定 L 阶梯的 `search_disk_index`。覆盖 **aarch64（Kunpeng，正式性能证据）** 与 **x86_64（本地六阶段功能验证）**；两个架构使用同一份源码归档、同一份 SIFT1M 数据、同一组构建参数和同一条 L 阶梯。容器**不限制 CPU、内存或 NUMA**，测量时 `search_disk_index` 固定 8 线程、beamwidth 4，构建索引固定 16 线程（容器可见核数不足时由 `-T` 语义按实际线程执行，见「已知限制」）。

入口脚本为 `diskann_test.sh`；Framework 的 `build/start/test/stop` 四阶段与独立入口调用同一批函数。`base` 使用 `0002-diskann_0.7.0-optimize-eqv.patch`（等价 Top-K，结果排序与未优化路径一致），`optimized` 使用 `0001-diskann_0.7.0-optimize-neq.patch`（全量优化，允许非等价重排）。两者均打开 `-DFAST_DISKANN=ON`，但 x86_64 上由于补丁只支持 ARM64 NEON，功能验证改用 `-DFAST_DISKANN=OFF` 的上游 x86 路径，见「已知限制」。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| 被测软件 | [Microsoft DiskANN 0.7.0](https://github.com/microsoft/DiskANN/tree/0.7.0)，源码归档 `DiskANN-0.7.0.tar.gz`，SHA-256 `e3a969542c16bbaa60da4a97ef6ee69da384a83571a28e4d0531fa0ed950c9de` | `${PERF_WORK_DIR}/src`（解包并打补丁后） |
| 鲲鹏优化补丁 | [boostkit/diskann v1.0.0](https://gitcode.com/boostkit/diskann)，commit `519f7b40dc295273d1b5a97b60456b980e779f06`；仓库内 `scripts/patches/0002-diskann_0.7.0-optimize-eqv.patch`（SHA-256 `48cd19dc127e1a09d185445978897cb969f32d1ff0b064603c93114ebe09b022`）与 `0001-diskann_0.7.0-optimize-neq.patch`（SHA-256 `e1056c6ad90cf33d0cecf8fb5fa9c6ce9a200de379e7d4cc7bb154f952c759ad`） | `${SCRIPT_DIR}/scripts/patches`，构建时 `patch -p1` 应用到 `${PERF_WORK_DIR}/src` |
| 数据集 | [ann-benchmarks SIFT1M](https://ann-benchmarks.com/sift-128-euclidean.hdf5)，`sift-128-euclidean.hdf5`，SHA-256 `dd6f0a6ed6b7ebb8934680f861a33ed01ff33991eaee4fd60914d854a0ca5984`，100 万条基向量、1 万条查询、128 维 float、真值 top-100 | 公共离线目录 `${DISKANN_DATA_ROOT}`；转换为 `${DISKANN_DATA_DIR}/sift_learn.fbin`、`sift_query.fbin`、`sift_query_learn_gt100` |
| 构建依赖 | openEuler 24.03 LTS SP4 仓库：`cmake 3.31.12`、`gcc/g++ 12.3.1`、`boost-devel 1.83.0`、`openblas-devel 0.3.25`、`lapack-devel 3.12.0`、`liburing-devel 2.4`、`gperftools-devel 2.15`、`libaio-devel`、`python3-h5py 3.10.0` | 每个运行私有容器内 `dnf` 安装，不装到宿主机 |
| 容器基础镜像 | [openEuler 24.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/)，文件名 `openEuler-docker.<arch>.tar.xz`，配套官方 `<archive>.sha256sum`；本机 x86_64 归档 SHA-256 `4ef566402b9da32bf156b18bfc95f8ac14eb956bc940237fcc9d46aaf4955c34` | 优先读取公共目录 `/home/runner/software/openEuler-24.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；`sha256sum -c` 通过后 `docker load` |
| 结果解析 | 本用例 `scripts/results/parse_benchmark.py`，仅解析 `search_disk_index` 的固定表头，不重新测量 | 宿主机 Python 3 |

## DiskANN 获取、构建与容器启动

### 获取顺序与校验

1. 源码：优先 `${DISKANN_OFFLINE_DIR}/DiskANN-0.7.0.tar.gz`；缺失时从 codeload 下载到 `${PERF_WORK_DIR}/downloads/`，两种来源都必须通过上表 SHA-256。
2. 数据集：优先 `${DISKANN_DATA_ROOT}/sift-128-euclidean.hdf5`；缺失时下载到同一路径的 `.part`，校验后原子改名。
3. 补丁：不联网抓取，直接使用用例目录内两份已审阅的补丁文件，并在构建前逐个核对 SHA-256。

`DISKANN_OFFLINE_DIR` 默认 `/home/runner/software/diskann`，`DISKANN_DATA_ROOT` 默认 `${DISKANN_OFFLINE_DIR}/data`。以下是实际命令形态：

```bash
# 源码：公共离线目录已有时直接复制并校验；否则从官方 codeload 归档下载
curl -fSL --retry 3 --connect-timeout 30 \
  -o "${PERF_WORK_DIR}/downloads/DiskANN-0.7.0.tar.gz.part" \
  https://codeload.github.com/microsoft/DiskANN/tar.gz/refs/tags/0.7.0
echo "e3a969542c16bbaa60da4a97ef6ee69da384a83571a28e4d0531fa0ed950c9de  DiskANN-0.7.0.tar.gz" \
  | sha256sum -c -

# 数据：525 MB HDF5，同样先查公共目录再下载
curl -fSL --retry 3 --connect-timeout 30 \
  -o "${DISKANN_DATA_ROOT}/sift-128-euclidean.hdf5.part" \
  https://ann-benchmarks.com/sift-128-euclidean.hdf5
echo "dd6f0a6ed6b7ebb8934680f861a33ed01ff33991eaee4fd60914d854a0ca5984  sift-128-euclidean.hdf5" \
  | sha256sum -c -
```

### 打补丁与构建

```bash
# 解包到 ${PERF_WORK_DIR}/src，去掉归档顶层目录
tar xzf "${PERF_WORK_DIR}/downloads/DiskANN-0.7.0.tar.gz" \
  -C "${PERF_WORK_DIR}/src" --strip-components=1

# base 用等价优化补丁；optimized 换成 0001-...-neq.patch
patch -p1 -d "${PERF_WORK_DIR}/src" \
  -i "${SCRIPT_DIR}/scripts/patches/0002-diskann_0.7.0-optimize-eqv.patch"

# aarch64 正式构建：鲲鹏 FAST_DISKANN 路径
cmake -S "${PERF_WORK_DIR}/src" -B "${PERF_WORK_DIR}/build" \
  -DCMAKE_BUILD_TYPE=Release -DFAST_DISKANN=ON
cmake --build "${PERF_WORK_DIR}/build" -j 16

# x86_64 仅功能验证：补丁的 NEON 代码不可用，走上游 x86 路径
cmake -S "${PERF_WORK_DIR}/src" -B "${PERF_WORK_DIR}/build" \
  -DCMAKE_BUILD_TYPE=Release -DFAST_DISKANN=OFF \
  -DOMP_PATH=/opt/OpenBLAS/lib -DMKL_PATH=/opt/OpenBLAS/lib \
  -DMKL_INCLUDE_PATH=/opt/OpenBLAS/include
cmake --build "${PERF_WORK_DIR}/build" -j 16
```

aarch64 的 `cmake/arm_platform` 要求 OpenBLAS 位于 `/opt/OpenBLAS`；容器内安装 `openblas-devel` 后建立符号链接目录，不重新编译 OpenBLAS：

```bash
mkdir -p /opt/OpenBLAS/include /opt/OpenBLAS/lib
for header in /usr/include/openblas/*.h; do
  ln -sf "${header}" "/opt/OpenBLAS/include/$(basename "${header}")"
done
for library in /usr/lib64/libopenblas.so*; do
  ln -sf "${library}" "/opt/OpenBLAS/lib/$(basename "${library}")"
done
```

构建完成后必须存在 `build/apps/build_disk_index` 与 `build/apps/search_disk_index` 两个可执行文件；缺少任何一个都直接失败（退出码 40）。真值直接来自 SIFT1M HDF5 的 `neighbors` 字段，不调用 `compute_groundtruth`。

### 容器创建

容器使用镜像内的 `openEuler-24.03-LTS-SP4`，`--network=host`，不限制 CPU、内存、NUMA，不绑定核；工作目录和结果目录按原路径挂载，case 目录只读挂载（结果目录在 case 外）。由于 aarch64 `FAST_DISKANN` 使用 io_uring，而 Docker 默认 seccomp 会拦截 `io_uring_setup`，容器显式使用 `--security-opt seccomp=unconfined`（容器内只运行本用例代码）：

```bash
docker run --detach --name "${DISKANN_CONTAINER_NAME}" \
  --label "boostkit.diskann.run-id=${PERF_RUN_ID}" \
  --network=host \
  --security-opt seccomp=unconfined \
  --user "$(id -u):$(id -g)" \
  --ulimit nofile=1048576:1048576 \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount "type=bind,source=${DISKANN_DATA_ROOT},target=${DISKANN_DATA_ROOT},readonly" \
  --mount "type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR},readonly" \
  --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
  --mount type=bind,source=/etc/group,target=/etc/group,readonly \
  "${DISKANN_CONTAINER_IMAGE}" sleep infinity
```

容器名形如 `boostkit-diskann-<arch>-<run-id>`；清理按 `boostkit.diskann.run-id` 标签匹配，不会误删其它运行。**本用例不传 `--cpus`、`--cpuset-cpus`、`--cpuset-mems`、`--memory`**，即容器不限制 CPU、内存或 NUMA，也不绑核。`${DISKANN_DATA_ROOT}` 也以只读方式挂载，SIFT1M HDF5 不在工作目录内时容器仍能读取原始数据；`PERF_PROXY` 启用时额外把宿主机 CA 锚点只读挂到 `/etc/pki/ca-trust/source/anchors/`，再以容器内 root 执行 `update-ca-trust extract`。

### 容器内依赖与镜像源

装包前先把本容器的仓库地址切到华为镜像（只改容器内文件）：

```bash
sed -i -e '/^meta/ s/^/#/' \
  -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
  /etc/yum.repos.d/openEuler.repo

dnf install -y --setopt=install_weak_deps=False \
  cmake gcc gcc-c++ make patch tar gzip curl which diffutils findutils \
  libaio-devel boost-devel boost-program-options gperftools-devel \
  liburing-devel openblas-devel lapack-devel python3 python3-h5py
```

宿主机职责边界：宿主机只负责下载/校验归档、调用 Docker、运行 Python 解析器；**不向宿主机安装 DiskANN 依赖**，不修改宿主机的系统配置、信任库或软件源。编译、基准程序、索引构建和搜索全部在私有容器内执行。

- **脚本出处**：`scripts/builders/dispatch.sh`、`scripts/builders/build-common.sh`、`scripts/install-dependencies.sh`、`scripts/prepare-openblas.sh`。

## 数据与运行顺序

以下步骤对 base 和 optimized 完全相同，两个架构也使用同一矩阵。所有命令在容器内执行；`${PERF_WORK_DIR}`、`${RESULTS_DIR}` 为挂载进容器的原路径。

1. **下载并校验数据**（宿主机或容器内均可）：HDF5 为 525,128,288 字节，SHA-256 见上表。校验失败立即退出，不进入构建。

   ```bash
   sha256sum "${DISKANN_DATA_ROOT}/sift-128-euclidean.hdf5"
   ```

2. **转换 HDF5 为 DiskANN 二进制**：`train` → `sift_learn.fbin`，`test` → `sift_query.fbin`，`neighbors`/`distances` → `sift_query_learn_gt100`。转换器逐项核对形状 `(1000000,128)`、`(10000,128)`、`(10000,100)`，并检查 NaN/越界；不重算真值，直接使用 ann-benchmarks 的精确 top-100。

   ```bash
   python3 "${SCRIPT_DIR}/scripts/results/prepare_sift.py" \
     --input "${DISKANN_DATA_ROOT}/sift-128-euclidean.hdf5" \
     --output-dir "${PERF_WORK_DIR}/data" \
     --expected-points 1000000 --expected-dimension 128 \
     --expected-queries 10000 --expected-neighbors 100
   ```

3. **构建磁盘索引（每次运行只构建一次）**：固定 `R=64`、`Lbuild=100`、`M=1`、`QD=64`、`search_DRAM_budget=0.5` GiB、16 线程。索引写入 `${PERF_WORK_DIR}/index`，构建耗时记录为元数据，不作为性能指标（只有一次构建，不满足采样契约）。

   ```bash
   "${PERF_WORK_DIR}/build/apps/build_disk_index" \
     --data_type float --dist_fn l2 \
     --data_path "${PERF_WORK_DIR}/data/sift_learn.fbin" \
     --index_path_prefix "${PERF_WORK_DIR}/index/sift_R64_L100" \
     -R 64 -L 100 -M 1 -T 16 --QD 64 --search_DRAM_budget 0.5
   ```

4. **冒烟搜索**：用完整 1 万条查询跑一次，确认索引可读、6 个 L 都有结果，然后才进入正式采样。

   ```bash
   OMP_NUM_THREADS=8 "${PERF_WORK_DIR}/build/apps/search_disk_index" \
     --data_type float --dist_fn l2 \
     --index_path_prefix "${PERF_WORK_DIR}/index/sift_R64_L100" \
     --query_file "${PERF_WORK_DIR}/data/sift_query.fbin" \
     --gt_file "${PERF_WORK_DIR}/data/sift_query_learn_gt100" \
     -K 10 -L 10 20 30 40 50 100 \
     --result_path "${PERF_WORK_DIR}/index/smoke-result/" -T 8 -W 4
   ```

5. **预热 1 次**：命令与第 6 步相同，输出写入 `runs/search/warmup.log`，不参与统计。

6. **正式测量 5 次**：每次都是完整的一轮 6 档 L 搜索；原始 stdout 写入 `runs/search/rep<i>.log`，同目录的 `rep<i>.json` 保存解析后的逐 L 行。固定参数矩阵如下：

   | 参数 | 值 | 说明 |
   |---|---|---|
   | 数据集 | SIFT1M，1,000,000 × 128 float | ann-benchmarks `sift-128-euclidean` |
   | 查询 | 10,000 条，真值 top-100 | 与 HDF5 `neighbors` 一致 |
   | 距离 | L2 | `--dist_fn l2` |
   | K / Recall@ | 10 | `-K 10`，Recall@10 |
   | L 阶梯 | 10, 20, 30, 40, 50, 100 | 6 档，一次进程内顺序执行 |
   | beamwidth | 4 | `-W 4` |
   | 搜索线程 | 8 | `-T 8`，`OMP_NUM_THREADS=8` |
   | 索引构建 | R=64, Lbuild=100, M=1, QD=64, B=0.5 GiB, T=16 | 每次运行只构建一次 |
   | 预热 / 正式 | 1 / 5 | 5 次中位数上报，保留全部样本 |
   | 架构 | aarch64 / x86_64 | 同一矩阵 |

   ```bash
   for rep in 1 2 3 4 5; do
     OMP_NUM_THREADS=8 "${PERF_WORK_DIR}/build/apps/search_disk_index" \
       --data_type float --dist_fn l2 \
       --index_path_prefix "${PERF_WORK_DIR}/index/sift_R64_L100" \
       --query_file "${PERF_WORK_DIR}/data/sift_query.fbin" \
       --gt_file "${PERF_WORK_DIR}/data/sift_query_learn_gt100" \
       -K 10 -L 10 20 30 40 50 100 \
       --result_path "${RESULTS_DIR}/runs/search/rep${rep}-result/" \
       -T 8 -W 4 > "${RESULTS_DIR}/runs/search/rep${rep}.log" 2>&1
   done
   ```

7. **严格解析并落盘**：解析器从每个 `rep<i>.log` 找固定表头，要求恰好 6 行、L 集合完全等于 `{10,20,30,40,50,100}`、所有数值有限且 QPS/延迟为正、Recall 在 `[0,100]`；缺任一次重复、多一行、少一行、重复 L 或非数值都失败，绝不补零。6 个字段取 5 次中位数。

   ```bash
   python3 "${SCRIPT_DIR}/scripts/results/parse_benchmark.py" \
     --runs-dir "${RESULTS_DIR}/runs/search" \
     --output "${RESULTS_DIR}/benchmark_result.json" \
     --raw-output "${RESULTS_DIR}/raw-output.log" \
     --version 0.7.0 --architecture aarch64 --run-id "${PERF_RUN_ID}" \
     --variant base --reps 5 --warmups 1 \
     --l-values "10 20 30 40 50 100" --k 10
   ```

8. **清理**：`stop` 只删除带本次 `boostkit.diskann.run-id` 标签的容器；工作目录按独立入口策略保留或删除，结果目录始终保留。

磁盘与内存前置检查：数据集 501 MiB（fbin）+ 索引主体约 782 MiB、含辅助文件合计约 1.4 GiB（x86_64 实测；aarch64 可能因页/布局差异略有不同），容器不限制内存；索引构建阶段 `M=1` 表示构建 DRAM 预算 1 GiB。失败时保留 `${RESULTS_DIR}/cmake-configure.log`、`cmake-build.log`、`index-build.log`、`smoke.log` 和 `runs/`。

- **脚本出处**：`scripts/results/prepare_sift.py`、`scripts/stages/start.sh`、`scripts/stages/test.sh`、`scripts/results/parse_benchmark.py`。

## 指标与产物

一次运行固定产生 **6 个 L × 6 个字段 = 36 项指标**，按 L 分组（`L10` … `L100`），每项取 5 次有效重复的中位数：

| 报告分组 | 指标 | 原始输出字段 | 单位 | 方向 |
|---|---|---|---|---|
| `L10` … `L100` | `L<L>_QPS` | 表头 `QPS` 列 | queries/s | 越大越好 |
| `L10` … `L100` | `L<L>_mean_latency_us` | 表头 `Mean Latency` 列 | us | 越小越好 |
| `L10` … `L100` | `L<L>_p999_latency_us` | 表头 `99.9 Latency` 列 | us | 越小越好 |
| `L10` … `L100` | `L<L>_mean_ios` | 表头 `Mean IOs` 列 | IOs/query | 越小越好 |
| `L10` … `L100` | `L<L>_mean_cpu_us` | 表头 `CPU (s)` 列 | us | 越小越好 |
| `L10` … `L100` | `L<L>_recall_at_10` | 表头 `Recall@10` 列 | % | 越大越好 |

`Recall@10` 使用 `-K 10` 的 top-10 集合与真值 top-10 计算，返回 0–100 的百分数；`CPU (s)` 是每次查询的平均 CPU 时间（源码按 `cpu_us` 统计，单位 us），不是墙钟总时间。`build_variant.json` 中的 `index_build_seconds` 只作构建元数据，不进入指标。

产物清单：

| 产物 | 内容 | 生成方 |
|---|---|---|
| `build_variant.json` | 变体、架构、源码/补丁/二进制/数据 SHA-256、固定参数、索引构建秒数 | build 阶段 |
| `benchmark_result.json` | 36 项指标，含 `samples` 与 `statistics`（median/mean/min/max） | test 阶段解析器 |
| `raw-output.log` | 5 次 `search_disk_index` 的原始 stdout 拼接 | test 阶段 |
| `runs/search/warmup.{log,json}` | 预热原始输出与逐 L 行 | test 阶段 |
| `runs/search/rep{1..5}.{log,json}` | 5 次有效重复的原始输出与逐 L 行 | test 阶段 |
| `system_info.json`、`runtime_before.json`、`runtime_after.json`、`build_info.json`、`status.json`、`report.md` | 环境、构建身份、状态与可读报告 | 独立入口 |
| `normalized_result.json`、`report.md` | Framework 归一化后的结果与报告 | Framework |

严格性：解析器只做「原始输出 → 结构化」，不重新测量、不补零、不降级；缺样本、样本数不足 5、L 集合不符、重复 L、非有限值或 Recall 越界都会使 test 阶段失败（退出码 50），不会写出部分结果。

- **脚本出处**：`scripts/results/parse_benchmark.py`、`scripts/results/write_build_variant.py`。

## 独立运行

在仓库根目录执行（`--results-dir` 必须是可写目录；不指定时落到 `.perf-output/SearchRec/diskann/...`）：

```bash
bash software/SearchRec/diskann/diskann_test.sh \
  --version 0.7.0 --variant base \
  --results-dir /home/runner/diskann-results/0.7.0/base
```

入口内部实际执行的关键命令：

```bash
# 1) 准备私有容器并安装依赖（省略重复的 mount 参数）
docker run --detach --name "boostkit-diskann-aarch64-${PERF_RUN_ID}" \
  --label "boostkit.diskann.run-id=${PERF_RUN_ID}" \
  --network=host --security-opt seccomp=unconfined --user "$(id -u):$(id -g)" \
  --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
  --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
  --mount "type=bind,source=${DISKANN_DATA_ROOT},target=${DISKANN_DATA_ROOT},readonly" \
  --mount "type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR},readonly" \
  "${DISKANN_CONTAINER_IMAGE}" sleep infinity
docker exec --user 0 "${DISKANN_CONTAINER_NAME}" dnf install -y \
  cmake gcc gcc-c++ make patch boost-devel openblas-devel lapack-devel \
  liburing-devel gperftools-devel python3-h5py

# 2) 解包、打补丁、构建
tar xzf "${PERF_WORK_DIR}/downloads/DiskANN-0.7.0.tar.gz" \
  -C "${PERF_WORK_DIR}/src" --strip-components=1
patch -p1 -d "${PERF_WORK_DIR}/src" \
  -i "${SCRIPT_DIR}/scripts/patches/0002-diskann_0.7.0-optimize-eqv.patch"
# aarch64: -DFAST_DISKANN=ON；x86_64 功能验证改为 -DFAST_DISKANN=OFF
cmake -S "${PERF_WORK_DIR}/src" -B "${PERF_WORK_DIR}/build" \
  -DCMAKE_BUILD_TYPE=Release -DFAST_DISKANN=ON
cmake --build "${PERF_WORK_DIR}/build" -j 16

# 3) 转数据、建索引、5 次搜索、解析
python3 "${SCRIPT_DIR}/scripts/results/prepare_sift.py" \
  --input "${DISKANN_DATA_ROOT}/sift-128-euclidean.hdf5" \
  --output-dir "${PERF_WORK_DIR}/data"
"${PERF_WORK_DIR}/build/apps/build_disk_index" \
  --data_type float --dist_fn l2 \
  --data_path "${PERF_WORK_DIR}/data/sift_learn.fbin" \
  --index_path_prefix "${PERF_WORK_DIR}/index/sift_R64_L100" \
  -R 64 -L 100 -M 1 -T 16 --QD 64 --search_DRAM_budget 0.5
python3 "${SCRIPT_DIR}/scripts/results/parse_benchmark.py" \
  --runs-dir "${RESULTS_DIR}/runs/search" \
  --output "${RESULTS_DIR}/benchmark_result.json" \
  --raw-output "${RESULTS_DIR}/raw-output.log" \
  --version 0.7.0 --architecture aarch64 --run-id "${PERF_RUN_ID}" \
  --variant base --reps 5 --warmups 1
# x86_64 功能验证时 --architecture 改为 x86_64

# 4) 删除容器并生成报告
docker stop --time 30 "${DISKANN_CONTAINER_NAME}"
docker rm "${DISKANN_CONTAINER_NAME}"
python3 "${SCRIPT_DIR}/scripts/results/standalone_runtime.py" finalize \
  "${RESULTS_DIR}" 0.7.0 aarch64 "${PERF_RUN_ID}" passed passed ""
```

`--keep-workdir` 保留 `${PERF_WORK_DIR}` 便于复现；默认只删除本次独立入口创建的 `.perf-work/diskann/...` 目录。`optimized` 结果应写入 `.../optimized/` 子目录，不覆盖 base 基线；变体不合法时构建阶段明确失败。独立入口依赖可访问的 Docker daemon，缺失时 `require_diskann_docker` 返回 30。

## 与参考材料的关系

| 项目 | 鲲鹏最佳实践 `docs/zh/best_practices.md` | 本用例 |
|---|---|---|
| 数据集 | SIFT1M（`perf_test/test_sift.sh`） | 相同，ann-benchmarks `sift-128-euclidean.hdf5`，转 fbin/真值 |
| 补丁 | 全量 `0001-...-neq.patch` 或等价 `0002-...-eqv.patch` | base=eqv，optimized=neq，均 `FAST_DISKANN=ON`（aarch64） |
| 构建 | `cmake -DFAST_DISKANN=ON`，`/opt/OpenBLAS` | 相同；用 `openblas-devel` 符号链接替代手工编译 OpenBLAS |
| 索引参数 | `R64 L100 M1 T16 QD64 B0.5` | 相同；T 由 `DISKANN_BUILD_THREADS` 固定为 16 |
| 搜索参数 | `K10 L=10..100 T16 W4` | K/L/W 相同；搜索线程固定为 `T=8`（容器化后的矩阵固定值，见「已知限制」） |
| 计时口径 | 官方脚本只打印表格，不规定重复次数 | 1 次预热 + 5 次正式，取中位数，保留全部原始样本 |
| x86_64 | 补丁为 ARM64 NEON 优化 | 仅做六阶段功能验证，`FAST_DISKANN=OFF`，不作性能结论 |

## 已知限制

1. **x86_64 不是正式性能证据**：鲲鹏补丁的 `FAST_DISKANN` 路径无条件使用 `arm_neon.h`，在 x86_64 上改用上游 `FAST_DISKANN=OFF` 路径，并补了 OpenBLAS/MKL 兼容符号链接与一个 CMake install 列表修正；因此 x86_64 只验证容器、构建、数据转换、索引、解析与清理，不对比 aarch64 数值。
2. **容器不限制 CPU、内存、NUMA，也不绑核**：构建固定 `-T 16`，搜索固定 `-T 8`；若容器可见核数少于 16，构建会按实际可用线程执行，README 不写死核编号。
3. **只测单机单进程**：不覆盖多副本、SSD 阵列调优、`search_DRAM_budget` 的其它档位，也不覆盖 100M/1B 数据集。
4. **SIFT1M 数据需要 525 MB 下载**：离线 runner 必须预置到 `${DISKANN_OFFLINE_DIR}`，否则 build 阶段会走网络；网络不可达时构建失败而不是跳过。
5. **`optimized` 是非等价优化**：neq 补丁允许 top-k 重排，召回可能略低于 eqv；做正确性/召回对比时使用 `base`。
6. **只有 5 次正式重复**：不计算 benchstat 置信区间；需要置信区间时把 `PERF_REPS` 调到 6 或以上，解析器要求至少 5 次。
7. **索引构建不是性能指标**：每次运行只建一次索引，`index_build_seconds` 仅作证据元数据。
8. **容器关闭默认 seccomp**：aarch64 `FAST_DISKANN` 的 io_uring 读路径会被 Docker 默认 seccomp 拦截（`io_uring_queue_init` 返回 `EPERM`），因此容器使用 `--security-opt seccomp=unconfined`；这是运行 io_uring 的必要条件，不改变 CPU/内存/NUMA 配额。

## 许可证

DiskANN 上游为 MIT License；鲲鹏补丁仓 `LICENSE` 同时保留 Microsoft 与 Huawei 版权，均为 MIT。SIFT1M 数据来自 ann-benchmarks，按其上游许可使用。

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`48461127557-1`（结果目录时间 2026-12-10 12:34:41 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/48461127557（attempt 1）
- 版本记录时间：`2026-12-10T04:32:33Z`
- 版本：请求 `0.7.0` / 实际 `0.7.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：beamwidth=4、benchmark=build_disk_index + search_disk_index、build_threads=16、dataset=SIFT1M (sift-128-euclidean)、dimensions=128、index={'R': 64, 'L': 100, 'M': 1, 'QD': 64, 'search_DRAM_budget_gb': 0.5}、k=10、l_values=[10, 20, 30, 40, 50, 100]、points=1000000、queries=10000、reps=5、search_threads=8、variant=base、warmups=1
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：diskann 0.7.0、diskann_kunpeng_patch 1.0.0、sift1m sift-128-euclidean
- 数据出处：`normalized_result.json`（results 分支 performance-results：AI/diskann/0.7.0/2026-12-10-12-34-41_48461127557-1/aarch64/normalized_result.json）

指标总数：36 项（全部列出，无截断）

#### L10

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L10_mean_cpu_us | 81.46 | us | 越小越好 |
| L10_mean_ios | 10.0 | IOs/query | 越小越好 |
| L10_mean_latency_us | 254.27 | us | 越小越好 |
| L10_p999_latency_us | 455.0 | us | 越小越好 |
| L10_QPS | 28803.35 | queries/s | 越大越好 |
| L10_recall_at_10 | 84.42 | % | 越大越好 |

#### L20

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L20_mean_cpu_us | 115.31 | us | 越小越好 |
| L20_mean_ios | 20.0 | IOs/query | 越小越好 |
| L20_mean_latency_us | 362.78 | us | 越小越好 |
| L20_p999_latency_us | 652.0 | us | 越小越好 |
| L20_QPS | 20605.34 | queries/s | 越大越好 |
| L20_recall_at_10 | 95.68 | % | 越大越好 |

#### L30

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L30_mean_cpu_us | 157.98 | us | 越小越好 |
| L30_mean_ios | 30.0 | IOs/query | 越小越好 |
| L30_mean_latency_us | 470.96 | us | 越小越好 |
| L30_p999_latency_us | 793.0 | us | 越小越好 |
| L30_QPS | 16040.79 | queries/s | 越大越好 |
| L30_recall_at_10 | 97.71 | % | 越大越好 |

#### L40

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L40_mean_cpu_us | 195.75 | us | 越小越好 |
| L40_mean_ios | 40.0 | IOs/query | 越小越好 |
| L40_mean_latency_us | 574.08 | us | 越小越好 |
| L40_p999_latency_us | 1008.0 | us | 越小越好 |
| L40_QPS | 13228.81 | queries/s | 越大越好 |
| L40_recall_at_10 | 98.55 | % | 越大越好 |

#### L50

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L50_mean_cpu_us | 242.5 | us | 越小越好 |
| L50_mean_ios | 50.0 | IOs/query | 越小越好 |
| L50_mean_latency_us | 689.98 | us | 越小越好 |
| L50_p999_latency_us | 1149.0 | us | 越小越好 |
| L50_QPS | 11075.82 | queries/s | 越大越好 |
| L50_recall_at_10 | 99.05 | % | 越大越好 |

#### L100

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L100_mean_cpu_us | 457.67 | us | 越小越好 |
| L100_mean_ios | 100.0 | IOs/query | 越小越好 |
| L100_mean_latency_us | 1204.4 | us | 越小越好 |
| L100_p999_latency_us | 1960.0 | us | 越小越好 |
| L100_QPS | 6376.45 | queries/s | 越大越好 |
| L100_recall_at_10 | 99.8 | % | 越大越好 |


### x86_64 · base 变体

- 运行：`49067035372-1`（结果目录时间 2026-12-13 22:12:51 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49067035372（attempt 1）
- 版本记录时间：`2026-12-13T13:31:35Z`
- 版本：请求 `0.7.0` / 实际 `0.7.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：beamwidth=4、benchmark=build_disk_index + search_disk_index、build_threads=16、dataset=SIFT1M (sift-128-euclidean)、dimensions=128、index={'R': 64, 'L': 100, 'M': 1, 'QD': 64, 'search_DRAM_budget_gb': 0.5}、k=10、l_values=[10, 20, 30, 40, 50, 100]、points=1000000、queries=10000、reps=5、search_threads=8、variant=base、warmups=1
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.x86_64
- 测试工具：diskann 0.7.0、diskann_kunpeng_patch 1.0.0、sift1m sift-128-euclidean
- 数据出处：`normalized_result.json`（results 分支 performance-results：AI/diskann/0.7.0/2026-12-13-22-12-51_49067035372-1/x86_64/normalized_result.json）

指标总数：36 项（全部列出，无截断）

#### L10

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L10_mean_cpu_us | 62.13 | us | 越小越好 |
| L10_mean_ios | 25.8 | IOs/query | 越小越好 |
| L10_mean_latency_us | 3558.04 | us | 越小越好 |
| L10_p999_latency_us | 6957.0 | us | 越小越好 |
| L10_QPS | 2235.92 | queries/s | 越大越好 |
| L10_recall_at_10 | 86.71 | % | 越大越好 |

#### L20

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L20_mean_cpu_us | 88.01 | us | 越小越好 |
| L20_mean_ios | 34.44 | IOs/query | 越小越好 |
| L20_mean_latency_us | 4697.84 | us | 越小越好 |
| L20_p999_latency_us | 7580.0 | us | 越小越好 |
| L20_QPS | 1694.72 | queries/s | 越大越好 |
| L20_recall_at_10 | 95.82 | % | 越大越好 |

#### L30

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L30_mean_cpu_us | 112.87 | us | 越小越好 |
| L30_mean_ios | 43.5 | IOs/query | 越小越好 |
| L30_mean_latency_us | 5942.44 | us | 越小越好 |
| L30_p999_latency_us | 8600.0 | us | 越小越好 |
| L30_QPS | 1340.44 | queries/s | 越大越好 |
| L30_recall_at_10 | 97.74 | % | 越大越好 |

#### L40

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L40_mean_cpu_us | 141.88 | us | 越小越好 |
| L40_mean_ios | 52.98 | IOs/query | 越小越好 |
| L40_mean_latency_us | 7213.99 | us | 越小越好 |
| L40_p999_latency_us | 9819.0 | us | 越小越好 |
| L40_QPS | 1104.61 | queries/s | 越大越好 |
| L40_recall_at_10 | 98.58 | % | 越大越好 |

#### L50

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L50_mean_cpu_us | 171.16 | us | 越小越好 |
| L50_mean_ios | 62.56 | IOs/query | 越小越好 |
| L50_mean_latency_us | 8488.62 | us | 越小越好 |
| L50_p999_latency_us | 11188.0 | us | 越小越好 |
| L50_QPS | 939.15 | queries/s | 越大越好 |
| L50_recall_at_10 | 99.04 | % | 越大越好 |

#### L100

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| L100_mean_cpu_us | 317.13 | us | 越小越好 |
| L100_mean_ios | 111.56 | IOs/query | 越小越好 |
| L100_mean_latency_us | 15085.15 | us | 越小越好 |
| L100_p999_latency_us | 18254.0 | us | 越小越好 |
| L100_QPS | 528.64 | queries/s | 越大越好 |
| L100_recall_at_10 | 99.8 | % | 越大越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
