# Gluten 1.3.0（Velox 后端）调优版（optimized）

本文件只描述调优版：它编译什么、在哪个阶段生效、怎么证明生效，以及和基础版的差异。基础版的完整环境、
数据集与运行方式见 [README.md](README.md)，调优版除“被测 bundle 从哪里来”之外全部复用。

调优版在 **aarch64** 上由 GitCode 上 pinned 的 Velox/Gluten 分支在用例容器内现场编译，得到新的
`gluten-velox-bundle-*.jar`；**x86_64** 没有对应的调优发布，按约定复用基础版 bundle 并在
`build_variant.json` 里把“复用”记录成事实，而不是假装构建过（见<a href="#x86_64-复用的含义">x86_64
复用的含义</a>）。

## 调优输入与来源

| 输入 | 来源 | 固定方式 |
|---|---|---|
| Velox（aarch64 修复与调优） | `https://gitcode.com/boostkit/velox` 分支 `gluten_1.3.0_velox_1230` | 提交 `7061cd347f47b6b735d08f025dfc6347699a832b`；容器 `git clone --depth 1 --branch gluten_1.3.0_velox_1230` 后 `git rev-parse HEAD` 必须逐字相等，否则构建以 `30` 失败 |
| Gluten（后端与 Arrow 补丁） | `https://gitcode.com/openeuler/Gluten` 分支 `gluten_1.3.0_velox_930` | 提交 `dbf01f3c4d88f318dd29282df0ce2b8f08d68492`；同上 |
| Velox 第三方依赖归档 | 华为 OBS 公共缓存 `buildcache/velox/3rdparty_rely/velox_3rdparty_rely.tar.gz` | sha256 `ac054e40a75ff16cd388288bffc50733e1adac585e982f2f8edd322671dcc9df`；`scripts/assets.py download --variant optimized` 下载后由 `scripts/builders/optimized.sh:verify_optimized_sources` 逐字节校验；首次下载成功后自动写回 runner 缓存 `/home/runner/software/velox/cache`，之后的运行直接硬链接复用、不再联网 |
| Arrow Java 补丁类（`15.0.0-gluten`） | 基础版 bundle 内 `org/apache/arrow/{dataset,c}` 共 74 个补丁类 | 覆盖到上游 Apache Arrow `15.0.0` 的 jar 后 `mvn install:install-file` 成 `15.0.0-gluten`；上游中央仓没有这个版本，Gluten POM 的 `${arrow-gluten.version}` 由 `-Darrow-gluten.version=15.0.0-gluten` 指向它 |
| Arrow Java JNI 原生库 | Velox 静态构建产物中 `libarrow_cdata_jni.so`/`libarrow_dataset_jni.so`；找不到时从基础版 bundle 取同名文件 | `scripts/builders/optimized.sh:finalize_optimized_bundle` 注入成品 jar 的 `linux/<arch>/` 与 `<arch>/` 两个目录 |
| Maven 仓库 | 容器内 `~/.m2/settings.xml` 镜像到 `https://repo.huaweicloud.com/repository/maven/`；runner 上预置了 `/home/runner/software/velox/m2`（`VELOX_MAVEN_CACHE_DIR` 可改），调优构建把它挂到容器 `/root/.m2` | 首次可手工预热一次（在同一镜像里 `mvn … dependency:go-offline`），之后每次运行只增量拉取；仓库缺失时容器照常联网，行为不变 |

第三方依赖归档里包含 Arrow 15.0.0、Boost 1.84.0、Protobuf 21.8、Folly、fbthrift、ICU4C 72.1 等 53 个源包；
Velox 的 tarball profile 通过 `file://${VELOX_TARBALL_DIR}/…` 环境变量逐个指过去，构建全程只消费这份归档。

该 fork 的 `scripts/velox_tarball_profile.sh` 只导出了 `VELOX_SETUP_{GFLAGS,GLOG,FMT}_URL`，而
`CMake/ResolveDependency.cmake:106-135` 读的是 `VELOX_{GFLAGS,GLOG,FMT}_URL`，所以这三个包原本会在 CMake
阶段回落到 github.com（调优构建失败即由此触发）。`optimized-build.sh` 在 `source` profile 之后按 CMake 的
命名补导出这三个 `file://` 地址与 `SHA256=`，构建不再访问 github；四个必需归档（ICU4C、gflags、glog、fmt）
缺失时在 `make` 之前就以 `ERROR: the third-party archive is missing …` exit 30 失败。

归档里的 thrift 是 Apache 官方 `thrift-0.16.0.tar.gz`（sha256 `f460b5c1…`），而该 fork 的
`CMake/resolve_dependency_modules/arrow/thrift-download.patch` 会把 Arrow 的 `versions.txt` 改写成github codeload 的
`v0.16.0.tar.gz`（sha256 `df2931de…`）；profile 又把 `ARROW_THRIFT_URL` 指向归档里的 Apache 包，两者不一致时
Arrow 的 `verify-thrift_ep.cmake` 会在构建早期报 `SHA256 hash … does not match expected value` 退出。
归档与 profile 是一致的，`optimized-build.sh` 因此在 `source` profile 之后注释掉该 `PATCH_COMMAND`，让 Arrow
保留自己的 Apache URL 与校验和，构建继续使用归档中的 thrift，不再访问 github。

## 预置（可选，跑得更快也更稳）

调优链路的每个运行期下载点都可以在 runner 上预置，构建脚本按“有预置就用预置、没有就联网”回退：

| 预置物 | 服务器路径 | 消费点 | 覆盖方式 |
|---|---|---|---|
| Maven 仓库 | `/home/runner/software/velox/m2`（`VELOX_MAVEN_CACHE_DIR`） | `install_arrow_artifacts`、`package_bundle` | 宿主机 `VELOX_MAVEN_CACHE_DIR`，容器内挂到 `/root/.m2` |
| RPM 依赖闭包 | `/home/runner/software/velox/repository`（`VELOX_STAGED_RPMS`） | `provision_velox_build_container` | 只读挂载到容器 `/staged-rpms`，`dnf --disablerepo='*' --enablerepo=velox-staged` 安装 |
| 源码 bundle | `/home/runner/software/velox/sources/{velox,gluten}.bundle`（`VELOX_STAGED_SRC`） | `git_clone_pinned` | 用 bundle 克隆，仍核对 HEAD 等于 pin 定的提交 |
| 第三方归档与安装包 | `/home/runner/software/velox/packages` | `assets.py download` | 已有 `VELOX_STAGED_DIR` 机制 |

RPM 仓库必须在**目标镜像里**生成闭包（镜像的 openEuler 版本与宿主机可能不同，混用会 downgrade 冲突）：

```bash
docker run -d --name rpm-stage --mount type=bind,source=/home/runner/software/velox/repository,target=/staged-rpms \
  openeuler-24.03-lts-sp4:latest sleep infinity
docker exec rpm-stage bash -c 'dnf install -y dnf-plugins-core createrepo_c && \
  dnf download --resolve --alldeps --destdir /staged-rpms <velox_base_packages + velox_build_packages> && \
  createrepo_c /staged-rpms'
```

## 构建

构建入口是 `scripts/builders/optimized.sh:build_velox_optimized`，由 `scripts/builders/dispatch.sh:build_velox`
按 `PERF_VARIANT` 分流：

```bash
PERF_VARIANT=optimized ./velox_test.sh --version 1.3.0 --variant optimized --results-dir /tmp/velox-optimized
```

按阶段实际发生的事：

1. `scripts/common.sh:configure_runtime_paths` 只接受 `base|optimized`，宿主架构必须与 `EXPECTED_ARCH`
   一致；`scripts/assets.py preflight --variant optimized` 在基础版门槛之上额外要求 40 GiB 空闲磁盘
   （Arrow/Folly/Protobuf 目标文件与静态 Velox 归档），并在 `preflight.json` 里记 `variant`。磁盘是
   规划口径而非硬承诺：只要仍高于门槛的 90% 就记 `disk_warning` 并继续，只有低于 90% 才拒绝该机器。
2. `scripts/assets.py download --variant optimized` 取基础版同架构 bundle、第三方归档与各安装包：命中
   runner 预置目录或自有缓存时按硬链接取用，只在两处都没有合格副本时才下载，下载成功后写回
   `/home/runner/software/velox/cache`。
3. `verify_optimized_sources` 在宿主机上重算第三方归档的 sha256，并确认基础版 bundle 已在位，任何一项
   不符都在建容器之前以 `30` 失败。
4. `scripts/builders/container.sh:provision_velox_build_container optimized` 加载 openEuler 24.03 镜像并以
   与基础版相同的 `docker run --hostname server1 --network bridge` 启动容器，装基础包 + 编译工具链
   （`git cmake ninja-build ccache autoconf automake libtool bison flex patch`、各 `-devel`、
   `java-11-openjdk-devel maven`）。runner 上预置了 RPM 仓库（`/home/runner/software/velox/repository`，
   整棵依赖闭包由镜像自身的 repo 下载 `dnf download --resolve --alldeps` 得到）时，容器改为挂载该目录、
   只用它做 `dnf install`，包阶段不联网；没有仓库时保持原来的联网安装。
5. `docker exec … bash scripts/builders/optimized-build.sh` 在容器内完成真正的编译，日志逐步骤落在
   `$RESULTS_DIR/optimized-build-logs/<step>.log`：
   - `git clone --depth 1 --branch <ref>` 两份源码并核对 HEAD 等于上表提交；runner 上预置了 git bundle
     （`/home/runner/software/velox/sources/{velox,gluten}.bundle`）时直接从 bundle 克隆，不访问 gitcode；
   - 解压第三方归档到 `${PERF_WORK_DIR}/optimized/thirdparty/velox_3rdparty_rely`，`source scripts/velox_tarball_profile.sh`
     并把 `VELOX_ICU4C_URL` 补成 `file://…/icu4c-72_1-src.tgz`、`VELOX_{GFLAGS,GLOG,FMT}_URL` 补成归档里
     的同名包（profile 只导出了带 `SETUP_` 前缀的名字，CMake 不认），三者都带 `SHA256=` 校验；
   - `make release NUM_THREADS=$(nproc) MAX_HIGH_MEM_JOBS=$(nproc) MAX_LINK_JOBS=$(nproc) "EXTRA_CMAKE_FLAGS=…"`，
     CMake 参数为 `-DVELOX_ENABLE_PARQUET=ON -DVELOX_MONO_LIBRARY=ON -DVELOX_BUILD_TESTING=OFF
     -DVELOX_BUILD_RUNNER=OFF -DVELOX_ENABLE_HDFS=ON -DVELOX_ENABLE_S3=OFF -DVELOX_ENABLE_GCS=OFF
     -DVELOX_ENABLE_ABFS=OFF -DCMAKE_BUILD_TYPE=Release -DTREAT_WARNINGS_AS_ERRORS=OFF
     -DCMAKE_CXX_FLAGS=-Wno-missing-field-initializers`，`CPU_TARGET=aarch64`；产物在
     `_build/release`（Gluten 静态链接这一份）；
   - `install_arrow_artifacts`：`mvn dependency:get` 取上游 `arrow-{vector,memory-core,memory-netty,c-data,dataset}:15.0.0`，
     用基础版 bundle 里的补丁类覆盖后安装成 `15.0.0-gluten`；
   - `build_gluten_cpp`：先把 Velox 的 FetchContent 依赖整理成 Gluten 能 `find_package` 的形态——把
     fmt/glog/simdjson 装进私有前缀，单独以 `-fPIC` 编 gflags 静态库并补一个包含 targets 的
     `gflags-config.cmake`（gflags 2.2.2 的官方 config 不 include 自己的 targets 文件），把 boost 1.84
     的模块化头文件树链接成顶层 `boost/` include 树，并给 folly 写一个指向 `_deps/folly-build/libfolly.a` 的
     `folly-config.cmake`（`folly-no-export.patch` 删掉了 install(EXPORT)）；随后在 `cpp/build` 里
     `cmake -DBUILD_VELOX_BACKEND=ON -DVELOX_HOME=… -DVELOX_BUILD_PATH=…/_build/release
     -DProtobuf_LIBRARY=…/_deps/protobuf-build/libprotobuf.a -DProtobuf_INCLUDE_DIR=…/_deps/protobuf-src/src
     -DProtobuf_PROTOC_EXECUTABLE=…/_deps/protobuf-build/protoc -DTHRIFT_INCLUDE_DIR=…/arrow_ep-build/thrift_ep-install/include
     -DARROW_HOME=…/arrow_ep -DCMAKE_PREFIX_PATH=…/deps:… -DGLOG_LIBRARYDIR=…/deps/lib64
     -DGLOG_INCLUDEDIR=…/deps/include -Dgflags_DIR=…/deps/lib/cmake/gflags -DBoost_INCLUDE_DIR=…/boost-include
     -DBUILD_TESTS=OFF -DBUILD_EXAMPLES=OFF -DBUILD_BENCHMARKS=OFF -DENABLE_HDFS=ON -DENABLE_S3=OFF` 后 `make -j`；
   - `package_bundle`：`mvn -B clean package -Pbackends-velox -Pceleborn -Puniffle -Pspark-3.5 -DskipTests
     -Dspotless.check.skip=true -Dscalastyle.skip=true -Dcheckstyle.skip=true -Darrow-gluten.version=15.0.0-gluten`，
     产物落在 `gluten-bundle/target/`。
6. `finalize_optimized_bundle` 把 Arrow Java JNI 库注入成品 jar，`build_provenance.json` 记录两支源码的
   URL/分支/提交、成品与基础版 bundle 的 sha256。
7. `container_exec install` 用调优 bundle 完成基础版同款安装（解包 native、生成 `runtime.json`、ldd 门禁），
   `container_exec verify_optimized` 再核对“跑的是不是调优件”。
8. 成功后清理 `${PERF_WORK_DIR}/optimized/{src,thirdparty,arrow-patched}`：源码树与静态归档约 40 GiB，
   对后续阶段没有用处，只保留 `optimized/dist/` 的成品 jar、provenance 与日志。

`x86_64` 分支在同一入口里提前返回：先跑基础版构建（`build_velox_base`），再写
`build_variant.json` 的 `build=x86_64-base-equivalent`。

## 生效检查

调优版必须在 `test` 阶段之前证明“被测 jar 就是刚编译的那份”，否则构建阶段以 `30` 失败，不写
`build_variant.json`，也不会有任何指标落盘。证据链在结果目录：

| 文件 | 说明 |
|---|---|
| `build_variant.json` | `variant=optimized`、`build=aarch64-tuned-build` 或 `x86_64-base-equivalent`、`architecture` |
| `build_provenance.json` | 两支源码的 `url/ref/commit`（40 位提交）、成品 bundle 与基础 bundle 的 `sha256` |
| `optimized-verification.json` | `verify_optimized` 的判定：`variant`、成品 `bundle_sha256`、`base_bundle`、两支源码 commit、`problems`（为空才算生效） |
| `velox-libraries.json` | `variant=optimized`、`bundle`、`bundle_sha256`、`provenance`、`natives`、`installed_libraries`、`missing_sonames` |
| `native-dependencies.log` | `ldd libgluten.so`/`libvelox.so` 的原始输出（含新注入的 Arrow JNI 库） |
| `optimized-build-logs/` | 容器内每一步的完整日志 |

`verify_optimized` 的判定条件：`PERF_VARIANT=optimized`；安装的 bundle 不是 `sources.json` 里的基础版
路径；成品 sha256 与基础版 bundle 不同；`build_provenance.json` 带两支 40 位提交；
`<SPARK_HOME>/jars/<bundle>.jar` 确实存在。x86_64 走的是记录在案的等价契约：`build_provenance.json`
里 `build=x86_64-base-equivalent` 且 `note` 非空即视为生效，其余检查照旧。

## 运行

调优版与基础版共用同一套阶段与结果契约，只有 `--variant` 不同：

```bash
./velox_test.sh --version 1.3.0 --variant optimized --results-dir /tmp/velox-optimized
```

Framework 下 `--variant optimized` 走同一条链路，结果目录为
`.perf-output/Bigdata/velox/1.3.0/aarch64/<run-id>/`。查询集（103 条 SQL 的 SHA-256 清单）、TPC-DS SF100
ORC 数据集、1 轮预热 + 3 轮测量的计时口径与基础版逐项一致，解析器同样拒绝缺轮次、缺行数的结果。

## 结果与比较口径

调优版的比较对象是**同为 optimized 的 x86_64**（即基础版 bundle），不是基础版 aarch64：这样“调优”和
“架构”两个因素不会混在一起。指标口径仍是 103 条查询的 `query_time`（秒，中位数，越低越好）与 412 次
执行的汇总，`benchmark_velox.json` 的 `parameters.variant` 记录真实变体，`build_variant.json` 记录构建
事实，二者不一致即为脏结果。

## 与基础版的差异 / 不变项

- 差异只在被测 bundle 的来源与一份额外磁盘预算（+40 GiB，允许 10% 缺口并告警）与构建时长（现场编译 Velox + Gluten）。
- 不变项：容器镜像与启动参数、包映射、Hadoop/Hive/Tez/Spark/ZooKeeper/MariaDB 版本、数据集与 DDL、
  103 条查询与校验清单、预热/测量轮次、结果解析与阈值判定、x86_64 的全部路径。

## x86_64 复用的含义

x86_64 没有调优发布：厂商只在 aarch64/openEuler 上发调优件，x86_64 的基础版 bundle 本身就是“与基础
一致”的断言。因此 `--variant optimized --architecture x86_64` 跑的是基础版 bundle，`build_variant.json`
写 `x86_64-base-equivalent`，`build_provenance.json` 不出现源码提交。它不能用于论证“调优在 x86_64 上有效”，
只能用于和 aarch64 调优版做同口径对比。

## 已知限制

- aarch64 构建需要访问 `gitcode.com`（两支源码）与华为 OBS（第三方归档）；离线 runner 上必须先由
  `scripts/assets.py` 把归档落到 `${PERF_WORK_DIR}/downloads`。
- 首次构建会从 Maven 镜像拉取 Gluten 的 Java 依赖与 Arrow 15.0.0 的上游 jar，耗时以网络为准。
- 构建失败（任何一步非 0）都以 `30` 结束：不生成 `build_variant.json`、不回退到基础版、不产生指标。

## 参考

- 基础版说明：[README.md](README.md)
- 构建入口：`scripts/builders/optimized.sh`；容器内编译：`scripts/builders/optimized-build.sh`；
  分流：`scripts/builders/dispatch.sh`
- 验证：`scripts/runtime.py` 的 `install`/`verify_optimized`，单测 `tests/test_lifecycle.py`
