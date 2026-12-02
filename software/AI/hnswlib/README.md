# hnswlib 性能测试

被测软件：[nmslib/hnswlib](https://github.com/nmslib/hnswlib)，固定版本 `0.8.0`。

测试框架地址：[sra_test](https://atomgit.com/liuliuyiyidingding/sra_test)，固定提交 `9a941bc3fb72c1e0d8dc48e6deb7df33e3e23abf`。

Framework 根据 `case.yaml` 调用 `scripts/builders/dispatch.sh` 构建，再调用 `scripts/stages/` 中的启动、测试和停止函数。基础版完整构建位于 `scripts/builders/base.sh`；调优版完整构建位于 `scripts/builders/optimized.sh`，只支持 `aarch64`，其他架构明确失败且不会回退基础版。两种模式共用同一套测试、数据和 `scripts/results/` 中的结果处理脚本，差异只在构建。[调优版（aarch64 NEON 距离内核）](#调优版aarch64-neon-距离内核) 说明补丁来源、生效检查与运行方式。独立运行入口是 `hnswlib_test.sh`，支持 `--variant base|optimized`；基础版默认结果目录不变，调优版默认写入版本目录下的 `optimized/`。

## 构建

脚本从 hnswlib 官方仓库克隆请求版本的精确 tag，并校验 `hnswlib/hnswlib.h`。hnswlib 是头文件库；无需安装 Python 包，也不修改系统目录。

随后将固定提交的 `sra_test` 稀疏检出到本次任务的 `PERF_WORK_DIR/sra-test`，把 hnswlib 头文件路径写入私有的 `build/config_hnswlib.sh`，执行原始构建命令：

```bash
make hnswlib_test
```

缺少 `git`、`g++`、`make`、`curl`、`h5dump` 或 HDF5 开发头文件时，脚本使用现有系统仓库的 `dnf` 安装对应依赖，不添加软件仓库。源码、测试程序和生成的索引均留在本次任务的私有工作目录中。

## 数据与测试

测试使用以下五个数据集，依次运行：

- `sift-128-euclidean`
- `glove-100-angular`
- `deep-image-96-angular`
- `fashion-mnist-784-euclidean`
- `gist-960-euclidean`

每个数据集放在 `/home/runner/software/hnswlib/data/<数据集名称>.hdf5`。脚本优先读取本地文件；缺失时从 `https://ann-benchmarks.com/<数据集名称>.hdf5` 下载到同一目录。运行前检查 HDF5 必需字段，并记录 SHA-256 校验值。

默认只运行原始的 `hnswlib_test`：同一个程序分别处理五个数据集，共 5 次测试。例如其中一次执行：

```bash
./hnswlib_test hnswlib sift-128-euclidean --no-pin
```

`--no-pin` 表示不做 NUMA 绑核。测试参数直接读取 `sra_test/configs/hnswlib/` 下每个数据集的原始配置。每次在私有工作目录中新建索引，不加载预建索引，也不执行参数寻优。FP16 测试程序未纳入跨架构默认矩阵。

每次测试的原始输出保存在 `RESULTS_DIR/sra-test-logs/`。`RESULTS_DIR/benchmark_sra.json` 保存构建时间、Recall、墙钟 QPS，以及仅供追溯的平均线程耗时推算 QPS；报告按数据集分组。

## 独立运行

```bash
bash software/AI/hnswlib/hnswlib_test.sh --version 0.8.0 \
  --results-dir /home/runner/hnswlib-results
```

调试时加 `--keep-workdir` 保留私有构建目录。
## 调优版（aarch64 NEON 距离内核）

调优版本仍测 hnswlib `0.8.0`：从官方仓库克隆**与基础版相同的 `v0.8.0` tag**，在本次任务的私有源码副本上应用仓库内补丁 `patches/hnswlib-0.8.0-neon.patch`（SHA-256 `c72bab4a001db8793b07bd8df9b1190b20480c26002eb29bceb05a2203fefb92`），再用同一份固定提交的 `sra_test` 构建同一个 `hnswlib_test`。

### 为什么需要这个补丁

上游 hnswlib 0.8.0 的距离内核只有 x86 SIMD 实现（`hnswlib/space_l2.h`、`hnswlib/space_ip.h` 里只有 `USE_SSE` / `USE_AVX` / `USE_AVX512` 分支）。aarch64 上这些宏都不会定义，`L2Space` 与 `InnerProductSpace` 双双退化为标量 `L2Sqr` / `InnerProduct` 循环，整个建索引与检索过程没有向量化。

补丁为两个头文件增加 NEON 实现，接口契约与 SSE 版完全一致：

- `L2SqrSIMD16ExtNEON`、`L2SqrSIMD4ExtNEON` 及两个 residuals 包装
- `InnerProductSIMD16ExtNEON`、`InnerProductSIMD4ExtNEON`、对应的 distance 包装及 residuals 包装
- 仅在 `USE_NEON` 且 `__aarch64__` 时于 `L2Space` / `InnerProductSpace` 构造函数中选择；未定义 `USE_NEON` 时行为与上游标量路径一致

补丁只改距离内核，不改 HNSW 参数（`M`、`ef_construction`、`k`、线程数仍来自 `sra_test/configs/hnswlib/*.config`），指标仍是 Recall 与墙钟 QPS。

### 构建与生效检查

构建命令与基础版相同，唯一差别是写入 `build/config_hnswlib.sh` 的两项：

```bash
export HNSWLIB_INC=<本次任务>/hnswlib-source/hnswlib   # 已打补丁的私有树
export EXTRA_DEFINES="-DUSE_NEON"
make hnswlib_test
```

`EXTRA_DEFINES` 是 `sra_test/scripts/build.sh` 唯一暴露的编译宏入口（编译选项写死在脚本里：`-std=c++17 -fPIC -Ofast -fopenmp`，aarch64 追加 `-march=armv8.2-a+dotprod+fp16fml`）。构建阶段必须通过以下检查，否则返回非零、不写 `build_variant.json`：

1. 补丁文件 SHA-256 等于上面记录的值；
2. `git apply --check` 通过，应用后 `git apply --check --reverse` 通过，两个头文件都含 NEON 符号；
3. 编译日志里出现 `-DUSE_NEON`；
4. 功能探针（用同一组头文件与宏单独编译并运行）输出
   `dim=128 l2=neon16 ip=neon16`、`dim=100 l2=neon4 ip=neon4` 等，证明 16 宽 / 4 宽内核确实被选中；
5. `objdump -d hnswlib_test` 中 NEON `fmla` 指令计数大于 0。

探针结果、补丁 SHA-256、hnswlib tag 与 commit、`sra_test` 提交一并写入 `build_variant.json`。

### 运行

```bash
bash software/AI/hnswlib/hnswlib_test.sh --version 0.8.0 --variant optimized \
  --results-dir /home/runner/hnswlib-results-optimized
```

流水线选择 `variant=optimized`，结果落在版本目录下的 `optimized/`，只与同样标为 `optimized` 的结果配对，不更新基础版 baseline。

### 与指导的差异

官方文档站点（`www.hikunpeng.com/document/detail/zh/boostsra/krecall/hnswlib/README.md`）在本机被 WAF 拦截，正文无法取回。因此本用例的调优不是对文档原文的复刻，而是针对文档要解决的同一问题（aarch64 无 SIMD 内核）实现的等价补丁，补丁随仓库提供、可复核、带校验值。若后续拿到官方补丁，只需替换 `patches/` 下的补丁文件并更新 SHA-256 常量，构建与测试契约不变。

### 已知限制

- 调优版仅支持 `aarch64`；其他架构在 `build` 阶段返回 30 并明确失败，不回退基础版。
- 内核级正确性已在本机 arm64 上与标量实现比对（相对误差 1e-7 量级，见提交说明）；五个数据集的端到端 Recall/QPS 以流水线结果为准。
