# Milvus 2.5.4 HNSW 与 SCANN 双索引 ann-benchmarks 基线性能测试

本用例在单台 aarch64（鲲鹏）服务器上，用 openEuler 22.03 LTS SP4 官方容器镜像启动**单节点
Milvus 2.5.4**（内嵌 etcd + 本地对象存储），服务端容器配额 **16 CPU、64 GiB**；客户端跑在宿主机
（`--parallelism 1/16/64/128` 个进程），按 ann-benchmarks 协议对 `sift-128-euclidean`（100 万 ×
128 维）**一次运行同时测两种索引**：先把 100 万条 base 向量灌进同一个集合，再依次建立
**HNSW** 与 **SCANN** 索引并各测一遍，采集 recall@10、QPS 与 p50/p99 单查询延迟。
同一批阶段函数既是 Framework 六阶段（`prepare/build/start/test/stop/finalize`）的实现，
也是独立入口 `milvus_test.sh` 的实现；两种调用方式产出同一份 `results/<version>/<run-id>/`。
用例不区分 `base/optimized` 变体：`--variant base` 是默认路径，`optimized` 入口位于
`scripts/builders/optimized.sh`，目前**尚未实现**，选择后会在构建阶段明确失败（退出码 30），
不会退回基础版，也不会有任何指标落盘。

## 软件与测试工具

| 项目 | 来源与版本 | 本次任务内的位置 |
|---|---|---|
| 被测软件 | Milvus 2.5.4（standalone 单节点，内嵌 etcd + 本地存储） | 运行于本用例私有容器；服务端二进制来自 Milvus 官方 `milvusdb/milvus:v2.5.4` aarch64 镜像导出的运行库包 `${MILVUS_ASSET_DIR}/milvus-2.5.4-arm64-runtime.tar.gz`（sha256 `a56f297194b7d8c24a1fe08211b7c3faa684a39070c73b134aca5bed859090c8`），解包后为 `/milvus/{bin,lib,configs}` |
| 测试工具 | 自研 `run_benchmark.py`（ann-benchmarks 协议：单条查询、`--parallelism` 多进程、按数据集文件里的精确近邻算 recall@10，一次运行内为两种索引各建一次索引并各测一遍） | 宿主机私有 venv `${PERF_WORK_DIR}/benchmark-venv`，固定 `numpy==1.26.4 pymilvus==2.5.4 h5py==3.12.1 setuptools==75.8.0`；**不进容器** |
| 测试数据集 | [ann-benchmarks sift-128-euclidean](http://ann-benchmarks.com/)（100 万条 base、1 万条 query、128 维、L2 距离，含 10 近邻真值） | 优先读取公共目录 `${MILVUS_DATA_ROOT}/sift-128-euclidean.hdf5`（默认 `/home/runner/software/milvus/data/`，sha256 `dd6f0a6ed6b7ebb8934680f861a33ed01ff33991eaee4fd60914d854a0ca5984`），缺失才下载；宿主机只读，不挂进容器 |
| 容器基础镜像 | [openEuler 22.03 LTS SP4 官方 Docker 归档](https://repo.openeuler.org/openEuler-22.03-LTS-SP4/docker_img/) | 优先读取公共目录 `/home/runner/software/openEuler-22.03-LTS-SP4/`，缺失时下载到 `${PERF_WORK_DIR}`；校验 SHA-256 后 `docker load`。本用例的服务端运行库依赖 22.03 的 `gcc-toolset-12` libstdc++，因此固定用 22.03 LTS SP4，而不使用仓库其余容器用例的 `/home/runner/software/openEuler-24.03-LTS-SP4/` 目录 |

> 内网加速地址 `https://mirrors.tools.huawei.com/openeuler/openEuler-22.03-LTS-SP4/docker_img/`
> 与官方 `repo.openeuler.org` 目录结构一致，`MILVUS_BASE_IMAGE_URL_BASE` 可直接替换；两者都取
> `<arch>/openEuler-docker.<arch>.tar.xz` 与其 `.sha256sum`。本用例在离线 runner 上不访问 Docker Hub。

## Milvus 获取、构建与容器启动

### 1. 获取顺序与校验

三段式：公共离线目录 `/home/runner/software/` → 本任务缓存 `${PERF_WORK_DIR}` → 官方下载。
按架构的归档与校验值：

| 架构 | 基础镜像归档 | Milvus 运行库包 |
|---|---|---|
| `aarch64` | `openEuler-docker.aarch64.tar.xz` + 官方 `.sha256sum` | `milvus-2.5.4-arm64-runtime.tar.gz`（sha256 `a56f2971…9090c8`） |
| `x86_64` | `openEuler-docker.x86_64.tar.xz` + 官方 `.sha256sum` | `milvus-2.5.4-amd64-runtime.tar.gz`（需按同一方法导出，本用例只在 aarch64 上验证） |

以下是实际命令形态（`${PERF_WORK_DIR}` 由 `PERF_WORK_DIR` 环境变量或默认值
`/home/runner/boostkit-perf/milvus/<version>/<run-id>` 给出）：

```bash
# 1) 校验官方镜像归档（压缩包整体的 sha256，官方 .sha256sum 只给这一个值）
sha256sum "${MILVUS_BASE_IMAGE_DIR}/openEuler-docker.${ARCH}.tar.xz"
#    与 ${MILVUS_BASE_IMAGE_DIR}/openEuler-docker.${ARCH}.tar.xz.sha256sum 第一列逐字比对

# 2) 载入基础镜像并核对发行版与架构，避免误用别的 openEuler 版本
xz -dc "${MILVUS_BASE_IMAGE_DIR}/openEuler-docker.${ARCH}.tar.xz" | docker load
docker run --rm --network=none <载入的镜像> cat /etc/os-release   # 必须是 22.03 LTS SP4
docker image inspect --format '{{.Architecture}}' <载入的镜像>     # 必须是 arm64

# 3) 记录运行库包与数据集指纹，写进原始日志
sha256sum "${MILVUS_ASSET_DIR}/milvus-2.5.4-arm64-runtime.tar.gz"
sha256sum "${MILVUS_DATA_ROOT}/sift-128-euclidean.hdf5"
```

### 2. 构建私有镜像

镜像层里只装 Milvus 运行时依赖，不装编译器、不装 Python；`/milvus` 由上面的运行库包解出。
Milvus 2.5.4 用 GCC 12 构建，openEuler 22.03 主仓的 `libstdc++` 只有 `GLIBCXX_3.4.28`，因此从
EPOL 装 `gcc-toolset-12-libstdc++`，并把 `/opt/openEuler/gcc-toolset-12/root/usr/lib64` 前置到
`LD_LIBRARY_PATH`。

```bash
docker build --rm --network=host \
  --build-arg BASE_IMAGE=<载入的 openEuler 22.03 LTS SP4 镜像> \
  -t "boostkit-milvus-2.5.4-${ARCH_TAG}-${PERF_RUN_ID,,}" \
  "${PERF_WORK_DIR}/image-context"        # 内含 Dockerfile、start-milvus.sh 与运行库包
```

容器内的依赖安装（`dnf install -y gcc-toolset-12-libstdc++ libaio numactl-libs libgomp libatomic
openblas libcurl openssl-libs zlib curl tar xz`）全部发生在**镜像构建阶段**；不在运行期改容器源，
不向宿主机安装任何软件包，也不修改宿主机的软件源与信任库。

### 3. 容器创建

服务端容器只跑 Milvus，端口**由运行 ID 派生**（`PERF_RUN_ID` 的 `cksum` 取模到 20000–39999）并只绑回环，
供宿主机客户端连接：

```bash
ss -ltn | awk '{print $4}' | grep -q ":${MILVUS_SERVICE_PORT}$" && echo "port busy" && exit 40

docker run --detach --name "boostkit-milvus-${ARCH}-${PERF_RUN_ID,,}" \
  --label "boostkit.milvus.run-id=${PERF_RUN_ID}" \
  --label "boostkit.milvus.case=milvus" \
  --cpus 16 --memory 64g --memory-swap 64g --shm-size 8g \
  --ulimit nofile=1048576:1048576 \
  --publish "127.0.0.1:${MILVUS_SERVICE_PORT}:19530" \
  "boostkit-milvus-2.5.4-${ARCH_TAG}-${PERF_RUN_ID,,}"

# 健康检查在容器内做（9091 只监听容器回环，不发布到宿主机），最多 120 次 × 5 秒
docker exec "boostkit-milvus-${ARCH}-${PERF_RUN_ID,,}" curl -s -m 2 http://127.0.0.1:9091/healthz   # 期望输出 OK
```

- 容器名 `boostkit-milvus-<arch>-<run-id>`，两个标签用于「只清理自己创建的容器」：删除前比对
  `boostkit.milvus.run-id` 是否等于本次 `PERF_RUN_ID`，不等则拒绝删除（退出码 50）。
- 服务端在容器内（内嵌 etcd、本地存储，`ETCD_USE_EMBED=true`、`COMMON_STORAGE_TYPE=local`），
  客户端在宿主机，容器不挂载数据集、不写宿主目录；`--cpus 16` 只约束服务端。
- 启动后按 `http://127.0.0.1:9091/healthz` 轮询到 `OK`（最多 120 次 × 5 s）才开始测量。
- **Docker daemon** 是前置条件：不可用时构建阶段以退出码 30 失败。
- **与 redis/mysql 模板的差异（本用例无此约束）**：服务端需要把 gRPC 端口发布给宿主机客户端，
  因此用 `--publish 127.0.0.1:<port>:19530` 而不是 `--network=host`；服务端只读宿主数据集、
  数据全部写在容器内，所以不用 `--mount`；容器以 root 运行（Milvus 官方镜像即如此），
  因此没有 `--user`。这三项是针对本用例形态的有意取舍，不是遗漏。

- **脚本出处**：`scripts/builders/base.sh`、`scripts/container/Dockerfile`、`scripts/container/start-milvus.sh`、`scripts/stages/start.sh`

## 数据与运行顺序

1. **载入数据集**（宿主机，只读）：`h5py` 读取 `train`（base）、`test`（query）、`neighbors`（精确 10 近邻真值），
   维度取自 `train.shape[1]`。完整数据集 100 万条，磁盘约 501 MiB，内存约 0.6 GiB（float32）。
2. **建集合与灌数（只做一次）**：主键 `id`（INT64，取值即 base 行号）、向量列 `vector`（FLOAT_VECTOR，dim=128），
   `consistency_level=Bounded`（不用 `Strong`，否则单线程 QPS 会被一致性等待压到个位数）。
3. **两种索引共用同一份数据**：灌数完成后依次对 HNSW、SCANN 建索引 → 等索引就绪 → `load`；
   切换索引时先 `release` 再 `drop_index`，数据不重灌，因此两种索引的差异只来自索引本身。

   ```bash
   python3 run_benchmark.py --data "${MILVUS_DATA_ROOT}/sift-128-euclidean.hdf5" \
     --results "${RESULTS_DIR}" \
     --index-configs '[{"index_type":"HNSW","index_params":{"M":16,"efConstruction":200},"search_params":{"ef":128}},
                       {"index_type":"SCANN","index_params":{"nlist":1024,"with_raw_data":true},"search_params":{"nprobe":64,"reorder_k":200}}]' \
     --parallelism 1,16,64,128 --reps 5 --warmup 1 --min-queries 1000 \
     --max-base 0 --version 2.5.4 --architecture aarch64 \
     --collection ann_benchmarks --host 127.0.0.1 --port "${MILVUS_SERVICE_PORT}"
   ```

   每批 1000 行插入，`flush()` 后核对 `num_entities == 1000000`，不等即失败（不静默继续）。
4. **索引就绪判定**：`create_index` 传 `{"index_type":"HNSW","metric_type":"L2","params":{"M":16,"efConstruction":200}}`
   或 `{"index_type":"SCANN","metric_type":"L2","params":{"nlist":1024,"with_raw_data":true}}`，
   然后 `wait_for_index_building_complete`，再 `load` + `wait_for_loading_complete`。
5. **预热 + 正式测量**：每个（索引 × 并行度）先跑 1 轮预热（不计入样本），再跑 5 轮，每轮固定 1000 条查询，
   记录 QPS、recall@10、p50/p99 单查询延迟；取 5 轮中位数上报，全部样本原样留在 JSON 里。
6. **清理与校验**：drop collection → 停容器（`docker stop --time 60` + `rm`）→ 删本次镜像 →
   解析器校验 8 个分组的样本完整性与每组召回阈值（≥ 0.95）。

参数矩阵（两个架构同一矩阵）：

| 档位 | 索引 | 并行度（客户端进程） | 工作负载 | 轮次 | 预计耗时 |
|---|---|---|---|---|---|
| `HNSW threads=1` | HNSW（M=16, efConstruction=200） | 1 | 单条查询，k=10，ef=128 | 1 预热 + 5 采样 × 1000 查询 | ≈ 10 s |
| `HNSW threads=16` | 同上 | 16 | 同上 | 同上 | ≈ 5 s |
| `HNSW threads=64` | 同上 | 64 | 同上 | 同上 | ≈ 5 s |
| `HNSW threads=128` | 同上 | 128 | 同上 | 同上 | ≈ 5 s |
| `SCANN threads=1` | SCANN（nlist=1024, with_raw_data=true） | 1 | 单条查询，k=10，nprobe=64, reorder_k=200 | 1 预热 + 5 采样 × 1000 查询 | ≈ 12 s |
| `SCANN threads=16` | 同上 | 16 | 同上 | 同上 | ≈ 6 s |
| `SCANN threads=64` | 同上 | 64 | 同上 | 同上 | ≈ 6 s |
| `SCANN threads=128` | 同上 | 128 | 同上 | 同上 | ≈ 6 s |

索引构建（100 万条，16 CPU 配额）HNSW 约 40–60 s、SCANN 约 60–90 s；灌数约 60–90 s（只做一次），
全程单次运行约 6–7 min（不含镜像构建）。磁盘前置检查：数据集 501 MiB + 容器内本地存储约 2.4 GiB
（两种索引各占一份索引文件）；内存：服务端约 3–6 GiB、客户端每进程约 120 MiB。

- **脚本出处**：`scripts/results/run_benchmark.py`、`scripts/stages/test.sh`

## 指标与产物

| 报告分组 | 指标 | 原始输出字段 | 单位 | 方向 |
|---|---|---|---|---|
| `HNSW threads=1/16/64/128` | `qps_hnsw_threads_<N>` | 该轮 `queries / elapsed_s` | queries/s | 越大越好 |
| `HNSW threads=1/16/64/128` | `recall_at_10_hnsw_threads_<N>` | `Σ|真值 ∩ 返回| / (10 × 查询数)` | ratio | 越大越好 |
| `HNSW threads=1/16/64/128` | `latency_p50_ms_hnsw_threads_<N>` | 单查询 `perf_counter` 差值中位数 | ms | 越小越好 |
| `HNSW threads=1/16/64/128` | `latency_p99_ms_hnsw_threads_<N>` | 同一批延迟的 99 分位 | ms | 越小越好 |
| `SCANN threads=1/16/64/128` | `qps_scann_threads_<N>` | 该轮 `queries / elapsed_s` | queries/s | 越大越好 |
| `SCANN threads=1/16/64/128` | `recall_at_10_scann_threads_<N>` | `Σ|真值 ∩ 返回| / (10 × 查询数)` | ratio | 越大越好 |
| `SCANN threads=1/16/64/128` | `latency_p50_ms_scann_threads_<N>` | 单查询 `perf_counter` 差值中位数 | ms | 越小越好 |
| `SCANN threads=1/16/64/128` | `latency_p99_ms_scann_threads_<N>` | 同一批延迟的 99 分位 | ms | 越小越好 |

指标总数 **32 项**（2 种索引 × 4 个并行度 × 4 个指标），分组规则为 `<索引> threads=<并行度>`，
共 8 个分组；方向与 `case.yaml` 的 `metrics.collection` 一致（`higher_is_better` / `lower_is_better`）。

> **当前验证状态（2026-11-29）**：本例由原 `milvus-hnsw`、`milvus-scann` 两个用例合并为单用例双索引，
> 合并后 aarch64 Blue 运行 [46249318045](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46249318045)
> 一次产出全部 32 项指标（8 个分组、召回全部达标），实测值见文末「实测结果」。合并前的两次单索引运行
> [46224965612](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46224965612)（HNSW）
> 与 [46225519770](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46225519770)（SCANN）
> 均为 success，只作历史参考，不作为本用例的证据。

| 产物 | 内容 |
|---|---|
| `benchmark_milvus.json` | 结构化结果：`indexes[]`（每种索引的 4 个档位，各 5 条样本 + 中位数）与 `results`（32 项扁平指标，指标名为键），供 Framework 采集 |
| `milvus_benchmark_raw.log` | 原始输出：数据集形状、灌数条数、每种索引的构建状态、每轮 QPS/召回/延迟、解析器摘要 |
| `milvus_metrics_summary.txt` | 解析器生成的指标表与校验结论（按索引分块） |
| `container-info.txt` | 容器名、镜像、CPU/内存配额、服务端口、两种索引的构建与检索参数、容器 ID |
| `build_variant.json` | 构建变体与关键参数（`variant=base`、`index_types=HNSW,SCANN`） |
| `actual-version.txt` | 实测软件版本（来自运行库包，写入后由测量阶段读取） |
| `system_info.json` / `runtime_before.json` / `runtime_after.json` | 宿主信息与测量前后容器/镜像快照（独立入口生成） |
| `report.md` / `results.log` | 独立入口的汇总报告（按索引分节）与完整日志 |

解析严格性：`parse_benchmark.py` 要求 2 种索引齐全、每种索引 4 个档位齐全、每档位样本数**恰好** 5 条、
每条样本的 `queries/elapsed_s/qps/recall_at_10/latency_p50_ms/latency_p99_ms` 均为有限数值、
每档位中位召回 ≥ 0.95、扁平指标恰好 32 项且分组恰好 8 个；缺样本、多样本、NaN、档位缺失、
索引缺失、召回不达标一律退出码 60，**绝不补零、不静默降级**。

- **脚本出处**：`scripts/results/parse_benchmark.py`、`case.yaml`

## 独立运行

```bash
bash software/Database/milvus/milvus_test.sh \
  --version 2.5.4 --variant base \
  --results-dir /home/runner/milvus-results/2.5.4
```

`--keep-workdir` 保留 `${PERF_WORK_DIR}`（镜像上下文、venv、临时文件）；默认在收尾阶段删除，
但只删除 `/home/runner/boostkit-perf/milvus/` 前缀下的路径，其他路径拒绝清理（退出码 70）。
`--variant optimized` 在构建阶段以退出码 30 明确失败。

独立入口内部依次真正执行：

```bash
# 1) 环境快照
python3 scripts/results/standalone_runtime.py system  "${RESULTS_DIR}/system_info.json"
python3 scripts/results/standalone_runtime.py runtime "${RESULTS_DIR}/runtime_before.json"
# 2) 构建：校验镜像归档 → docker load → docker build（见「获取、构建与容器启动」）
# 3) 启动：docker run（见上）+ 轮询 http://127.0.0.1:9091/healthz 至 OK
# 4) 测量：python3 run_benchmark.py --data … --index-configs '[{"index_type":"HNSW",…},{"index_type":"SCANN",…}]' …
# 5) 解析：python3 scripts/results/parse_benchmark.py --input benchmark_milvus.json \
#            --expected-threads 1,16,64,128 --expected-indexes HNSW,SCANN \
#            --expected-reps 5 --recall-target 0.95
# 6) 清理：docker stop --time 60 → docker rm → docker image rm（均先校验 run-id 标签）
python3 scripts/results/standalone_runtime.py finalize "${RESULTS_DIR}" 2.5.4 aarch64 \
  "${PERF_RUN_ID}" passed passed ""
```

Framework 调用方式：`framework/run_case.py --case milvus --stage {build,start,test,stop}`
逐个调用同名阶段函数，`prepare/finalize` 由框架负责；两条路径产出同一批文件、同一批指标。
本用例不更新基线（`update_baseline=false`）。

## 与参考材料的关系

- 负载来自 [ann-benchmarks](https://ann-benchmarks.com/) 的 `sift-128-euclidean` 数据集与 k=10 近邻协议：
  单条查询、按数据集自带真值算 recall@10，不自己造查询、不自己造真值。
- 两种索引参数取 Milvus 官方文档的常用基线：HNSW `M=16, efConstruction=200`、检索 `ef=128`；
  SCANN `nlist=1024, with_raw_data=true`、检索 `nprobe=64, reorder_k=200`。两套参数对 100 万条 base 都满足
  recall@10 ≥ 0.95，切换索引时不改数据，只改索引与检索参数。
- Milvus 官方镜像只提供 `milvusdb/milvus:v2.5.4` 的运行库，不含 benchmark；测量脚本是本仓库自写的最小实现，
  没有引入 ann-benchmarks 的框架依赖。

## 已知限制

- `optimized` 变体未实现，构建阶段以退出码 30 失败，不会退回基础版，也不会产出指标。
- 离线 runner 不能访问 Docker Hub：Milvus 运行库必须事先导出为 `milvus-<version>-<arch>-runtime.tar.gz`
  放到 `${MILVUS_ASSET_DIR}`，基础镜像取自 openEuler 官方归档。
- 服务端只验证 aarch64；x86_64 需要同名 `amd64` 运行库包，脚本按架构拼路径但未在 x86_64 上跑通。
- 数据集不裁剪（`--max-base 0`）。`MILVUS_MAX_BASE` 仅用于本地冒烟（会按欧氏距离重算真值），
  CI 与基线一律用完整 100 万条。
- `threads≥64` 后吞吐饱和，p99 抬升明显；这是 16 CPU 配额的固有限制，不是客户端瓶颈（客户端在宿主机，
  384 vCPU 可用）。
- 容器以 root 运行（Milvus 官方镜像即如此），未启用 `--user`；测试数据只写容器内本地存储，运行结束随容器删除。
- 两种索引共享同一份 base 数据与同一个集合，先 HNSW 后 SCANN；SCANN 建索引时上一份索引已被 drop，
  因此单次运行的峰值磁盘是「数据集 + 一份索引 + 一份原始向量」，两份索引不会同时驻留。

## 实测结果

2026-11-29 aarch64 Blue 工作流 [46249318045](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46249318045)
（`performance-test-blue.yml`，16 CPU / 64 GiB 容器，100 万 × 128 维 sift，1 预热 + 5 采样 × 1000 查询，
取 5 轮中位数）。两种索引在同一次运行里先后测量，base 向量只灌一次。

**HNSW**（`M=16, efConstruction=200`，检索 `ef=128`）：

| 并行度 | QPS | recall@10 | p50 (ms) | p99 (ms) |
|---:|---:|---:|---:|---:|
| 1 | 977.6 | 1.0000 | 0.970 | 1.910 |
| 16 | 4026.5 | 1.0000 | 2.261 | 40.561 |
| 64 | 5591.7 | 1.0000 | 8.091 | 43.343 |
| 128 | 5736.7 | 1.0000 | 7.787 | 49.933 |

**SCANN**（`nlist=1024, with_raw_data=true`，检索 `nprobe=64, reorder_k=200`）：

| 并行度 | QPS | recall@10 | p50 (ms) | p99 (ms) |
|---:|---:|---:|---:|---:|
| 1 | 805.8 | 1.0000 | 1.132 | 2.346 |
| 16 | 5414.3 | 1.0000 | 1.986 | 30.462 |
| 64 | 6644.4 | 1.0000 | 5.001 | 36.779 |
| 128 | 6415.9 | 1.0000 | 4.888 | 38.508 |

读法与一致性说明：

- 召回为 `1.0000` 是 `ef=128` / `nprobe=64 + reorder_k=200` 远大于 `k=10` 的结果，不是恒真值：同一 harness 在
  HNSW `ef=10`（Milvus 要求 `ef ≥ k`）、10 万条 base 上测得 `recall@10 = 0.7874`，低于 0.95 阈值并被判失败，
  说明召回计算与阈值校验都在生效。
- 两种索引共用同一批 base 向量与同一个集合，切换时只 `release` + `drop_index` 后重建，因此两表差异来自索引本身；
  单次运行的容器启动与灌数只做一次，比拆成两个用例省掉一轮完整启动+灌数。
- `64/128` 并行度吞吐趋于饱和：HNSW 5.6k–5.7k、SCANN 6.4k–6.6k queries/s；p99 随排队上升到 30–50 ms。
  SCANN 在中高并行度下略高于 HNSW，单线程相反（HNSW 977.6 vs SCANN 805.8）。

