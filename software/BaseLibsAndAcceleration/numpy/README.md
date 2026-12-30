# NumPy 2.4.3 开箱性能用例（容器化）

本用例把 boostkit-performance-evaluation 框架接入 NumPy 2.4.3 的**开箱（未优化）性能**
测量：在被测软件保持原样的前提下，跑完《numpy 开箱性能测试指导》给出的 1256 条聚合
ASV 用例，输出 `results/`（ASV 原始结果）、`html/`（ASV 报告）以及逐用例的严格解析结果
`results.json`。所有编译与测量都在私有的 openEuler 24.03 LTS SP4 容器里完成，宿主机只负责
调度 Docker 和运行结果校验器。

调优版（`optimized`）的来源、构建与生效检查见 [README.optimize.md](README.optimize.md)。

## 1. 测什么

| 项 | 取值 |
| --- | --- |
| 被测软件 | NumPy 2.4.3，boostkit 在 GitCode 上的**未修改导入基线** |
| 被测提交 | `289c872fc2cc3a82a63a66b4c1a32e8ef6e80fb6`（`289c872f`，导入 NumPy 2.4.3 基线与 GitCode 门禁），tree `4011714d5de68c10c60cf6f083c3a49c1de0dfc4` |
| 用例套件 | boostkit main 分支的平台聚合 ASV 套件，提交 `95422b21eb5b43a2453e45b8531a3dd09c9b61ab`（`95422b2`），`benchmarks` tree `b76e6b454f70b2ceb13b7cfe8a22bce57717ac3f` |
| 用例清单 | `fixtures/1200+juhe_benches.txt`，1256 条 id，`sha256 c1f41e0831d74a04e4eb9a6891b10ca1073dfbbf58721d97083e4cc6f1c16cfe`，94130 字节（逐字节随指导附件保留） |
| 解释器 | CPython 3.14.10（官方源码在容器内 PGO 构建），`sha256 9e4996c19ae5a3df31f10c37723661f71d3455d73bd005f79df7098e5cc13192`，31671453 字节 |
| 测量工具 | asv 0.6.4（`requirements.lock` 全量钉住：asv_runner 0.3.2 / build 1.6.1 / Cython 3.3.1 / meson 1.12.1 / meson-python 0.22.1 / ninja 1.13.2 / packaging 26.3 / setuptools 84.2.1 / virtualenv 21.15.5 / wheel 0.48.0） |
| 运行环境 | openEuler 24.03 LTS SP4 私有容器（`--network=host`、`--user $(id -u):$(id -g)`、每 run 一个 `boostkit-numpy-<arch>-<run-id>` 容器） |
| 指标 | 每个聚合用例的**单次调用耗时（秒）**，方向 `lower_is_better`，单位 `s`，`group` 为"模块.类" |

一次 run 产出 **1256 条指标**（1 条清单 id = 1 条指标），与
`1200+juhe_benches.txt` 的行数一致：清单里 1216 条是上游规范用例的精选参数组合，40 条是
`aggregate_950.*` 平台聚合用例。

## 2. 为什么把"被测代码"和"用例套件"分成两个钉子

指导给出的优化前取点是 `289c872f`，但该提交里还**没有** `aggregate_920b/`、`aggregate_950/`
这两个聚合用例目录——它们是 2026-07-22 的 `173744c "PERF: add platform aggregate benchmark
scripts"` 才加进 main 的（`289c872f` 之后 103 个提交）。也就是说：

* 指导附件里的 1256 条 id **不可能**在 `289c872f` 的套件里全部解析（实测：用 `289c872f`
  自带的套件只有 1216 条可解析，40 条 `aggregate_950.*` 全部缺失）；
* 而"开箱性能"要测的又必须是**未优化的 2.4.3 源码**。

因此本用例按"参考 main 下面的测试内容"把两者分开钉住：**被测 NumPy 源码 = `289c872f`，
用例套件 = main 的 `95422b2`**。套件逐字节 vendor 到 `asv_bench/`，由
`asv_bench/manifest.sha256` 在每个 stage 校验，因此 main 后续再变也不会改掉本用例的测量口径。
实测在该组合下 1256 条 id **全部**解析成功（`asv-selection.json` 记录了解析摘要）。

## 3. 容器化执行

`scripts/common.sh` 中的 `# >>> container-runtime:begin/end` 区块由
`adaptation/scripts/add-container-block.py` 生成（模板
`adaptation/scripts/container-block.template.sh`），提供
`require_numpy_docker` / `prepare_numpy_container_image` / `start_numpy_container` /
`check_numpy_container` / `numpy_container_exec[_at|_root]` / `sweep_numpy_stale_containers` /
`remove_numpy_container`，容器名 `boostkit-numpy-<arch>-<run-id>`、标签
`boostkit.numpy.run-id=<run-id>`，镜像按 `repo.openeuler.org` 的官方
`openEuler-docker.<arch>.tar.xz` 校验 sha256 后 `docker load`，并校验 `/etc/os-release`
确为 24.03。

各 stage 的分工：

| stage | 在哪里执行 | 做什么 |
| --- | --- | --- |
| build | 容器内（宿主只调度） | `dnf` 装 27 个包（编译工具 gcc/gcc-c++/make/binutils/patch/diffutils/findutils/which/file；CPython 依赖 zlib-devel/libffi-devel/openssl-devel/bzip2-devel/xz-devel/sqlite-devel/ncurses-devel/readline-devel/gdbm-devel/libuuid-devel；NumPy 构建 openblas-devel/pkgconf-pkg-config；下载与归档 git-core/curl/tar/gzip/ca-certificates/coreutils）→ 下载并校验 CPython 3.14.10 源码 → `configure --with-ensurepip=install --enable-optimizations` + `make -j` + `make install` → 建 venv 装 `requirements.lock` → clone `289c872f` 并校验 commit/tree → 初始化 **6 个** submodule（pythoncapi-compat / highway / pocketfft / vendored-meson / x86-simd-sort / svml；后两个在 aarch64 上不参与编译，但 numpy 的 `license-files` 要求它们的 LICENSE 文件存在，必须先探测 github.com 是否可达（25 s 超时）再按 gh-proxy → ghfast 顺序重写）→ `python -m build --wheel --no-isolation` → 安装 wheel → vendor 套件到 `${PERF_WORK_DIR}/asv_bench` 并校验 manifest → `asv machine --yes` → 写 `build_variant.json` |
| start | 容器内校验 | 复核 CPython/NumPy 版本、`289c872f` commit+tree、套件 manifest、机器注册；跑一条廉价用例（`asv run --python=same --set-commit-hash <289c872f> --no-pull --quick`）强制 ASV discovery，写出 `benchmarks.json`；把 1256 条 id 解析成 `runs/expected.json`（解析失败在测量前就报错） |
| test | 容器内测量 + 宿主解析 | 容器内 `asv run --python=same --set-commit-hash <289c872f> --no-pull --record-samples -a rounds=1 -a repeat=6 -b <1256 条精确正则>` → `asv publish` 出 `html/` → 原始结果/case 样本/`asv show` 落到 `runs/`；宿主上的 `scripts/results/parse_benchmark.py` 严格复核并写 `results.json` |
| stop | 宿主 | 按 run-id 标签删除本 run 的容器、清理同前缀的陈旧容器、确认没有残留测量进程（幂等） |

`dnf` 事务带 `--setopt=install_weak_deps=False --setopt=keepcache=True --setopt=tsflags=noscripts`：
容器把 `/etc/passwd`、`/etc/group` 只读挂载，任何"创建服务用户"的 rpm scriptlet 都会失败
（openEuler 的 `git` Requires: systemd，systemd 的 `dbus-daemon` `%prein` 直接返回 6）。
这些 scriptlet 只管理本用例从不使用的守护进程与用户，所以整笔事务跳过 scriptlet，随后显式
`ldconfig` 并**编译+链接**一个调用 `openblas` 的小程序，证明工具链真的可用；`git` 也只装
提供二进制的 `git-core`。NumPy 的 `pyproject.toml` 把 meson-python 指向
`vendored-meson/meson/meson.py`，缺了它构建会报 `Could not find the specified meson`；
`--no-isolation` 构建还需要 `patchelf`，已钉进 `requirements.lock`。

容器内的编译与测量都继承 `NUMPY_MEASUREMENT_ENV`：`OMP/OPENBLAS/MKL/NUMEXPR/VECLIB/BLIS`
线程数全部为 1、`PYTHONHASHSEED=0`、`LC_ALL=C`、`TZ=UTC`、`HOME=${PERF_WORK_DIR}/home`，
并且把 `http(s)_proxy` 指向 `127.0.0.1:9`、`--no-pull`——测量窗口内不会有任何网络 I/O。

## 4. 测量协议

* asv 0.6.4 在 `--python=same`（复用已装 NumPy 的 venv）下**不允许**把提交号当位置参数
  （`No range spec may be specified if benchmarking in an existing environment`），
  因此指导里的 `asv run 289c872f ...` 等价改写为
  `asv run --python=same --set-commit-hash 289c872f --no-pull ...`，记录进结果文件的
  `commit_hash`
  仍是同一个提交，可在 `runs/asv-results.json` 里核对。
* `-b "$(cat 1200+juhe_benches.txt)"` 会把整个文件当成**一条**正则，asv 会报
  `No benchmarks selected`；本用例把每行归一化（还原缺失的 `\` 转义）后 `re.escape`
  成精确正则，**每行一个 `-b`**。
* 采样：`PERF_WARMUPS`（默认 1）个预热样本 + `PERF_REPS`（默认 5）个有效样本，共
  `repeat=6`、`rounds=1`；解析器丢掉第 1 个样本，对其余 5 个取中位数（同时记录
  min/max/mean 与全部原始样本）。`PERF_REPS<5` 只允许本地冒烟。
* 解析器是硬校验：提交号、Python 3.14、每条 id 的样本条数必须恰好是 `1+PERF_REPS`、
  数值必须有限且为正、指标名不得重复；任何一条不满足就返回 50，**绝不补零或跳过**。

## 5. 目录结构

```
software/AI/numpy/
├── case.yaml                     # 4 stage + 4 outputs + metrics collection
├── README.md
├── numpy_test.sh                 # 单机复现入口（build→start→test→stop 一把跑完）
├── requirements.lock             # 容器内 venv 的全量钉版
├── asv_bench/                    # main@95422b2 的聚合 ASV 套件（逐字节 vendor）
│   ├── asv.conf.json             # repo=../src/numpy, results/html/env 相对本目录
│   ├── benchmarks/               # 44 个模块（含 aggregate_920b/ aggregate_950/）
│   ├── LICENSE.txt  PROVENANCE.md  manifest.sha256
├── fixtures/1200+juhe_benches.txt
├── scripts/
│   ├── common.sh                 # 钉版常量 + 容器区块
│   ├── benchmarks/select_benchmarks.py   # 清单 → 精确正则 / 解析成 expected.json
│   ├── results/parse_benchmark.py        # ASV 结果 → results.json + runs/samples.json
│   ├── builders/*.sh             # 变体分发（dispatch）与各变体构建
│   └── stages/{start,test,stop}.sh
└── tests/                        # 容器生命周期 + 解析器单测（pytest）
```

运行期工作目录 `${PERF_WORK_DIR}`：`src/numpy`、`cpython-source/`、`cpython-build/`、
`cpython-install/`、`numpy-venv/`、`wheelhouse/`、`asv_bench/{results,html,env}`、`home/`。
结果目录：`build_variant.json`、`results.json`、`runs/`（`asv-results.json`、
`asv-benchmarks.json`、`asv-machine.json`、`samples.json`、`asv-run.log`、`asv-show.txt`、
`expected.json`）、`asv/results/`、`asv/html/`。

## 6. 本地依赖（离线预置）

本用例把每一份外部输入都做成"**先查本地、没有才下载**"：宿主机上预置好的
源码 / 镜像 / wheel 放在只读的共享目录里，命中即用，未命中才回落到原有下载逻辑，
回落也失败时该 stage 返回 30。所有相关日志都带 `[deps]` 前缀，便于在运行日志里
一眼看出"这次用的是本地预置还是网络下载"。

统一约定：本地根 `${NUMPY_LOCAL_ROOT}`（默认 `/home/runner/software`），组件目录
`/home/runner/software/numpy/`（`wheels/`、`rpms/` 为可选子目录）。目录本身只读挂载，
容器内看到的路径与宿主一致。

### 6.1 路径表

| 依赖 | 宿主路径（默认） | 覆盖变量 | 校验 |
| --- | --- | --- | --- |
| openEuler 24.03 LTS SP4 镜像归档 | `${NUMPY_LOCAL_ROOT}/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz` + 同名 `.sha256sum` | `NUMPY_IMAGE_ARCHIVE_DIR` | sha256（官方 `.sha256sum`）；加载后校验 `/etc/os-release` 为 24.03 |
| CPython 3.14.10 源码 | `/home/runner/software/numpy/Python-3.14.10.tgz` | `NUMPY_SOURCE_ARCHIVE_DIR` | sha256 `9e4996c19ae5a3df31f10c37723661f71d3455d73bd005f79df7098e5cc13192`，31671453 字节 |
| NumPy 源码（`289c872f`） | `/home/runner/software/numpy/numpy-289c872f.bundle` 或 `numpy-289c872f.tar.gz` | `NUMPY_SOURCE_ARCHIVE_DIR` | 克隆/解包后仍校验 commit `289c872f` 与 tree |
| 6 个 submodule | `/home/runner/software/numpy/submodules/<name>.bundle`（`pythoncapi-compat`、`highway`、`pocketfft`、`vendored-meson`、`x86-simd-sort`、`svml`；也可放同名目录） | `NUMPY_SUBMODULE_ARCHIVE_DIR` | 初始化后校验 gitlink 指向 `.gitmodules` 里钉住的提交 |
| 测量 venv 的 12 个 pin | `/home/runner/software/numpy/wheels/<arch>/`（`asv 0.6.4`、`asv_runner 0.3.2`、`build 1.6.1`、`Cython 3.3.1`、`meson 1.12.1`、`meson-python 0.22.1`、`ninja 1.13.2`、`packaging 26.3`、`patchelf 0.19.3.0`、`setuptools 84.2.1`、`virtualenv 21.15.5`、`wheel 0.48.0`） | `NUMPY_WHEELHOUSE_DIR` | 可选 `SHA256SUMS`（`sha256sum *.whl *.tar.gz > SHA256SUMS`），有则整目录校验 |
| rpm（可选，预留） | `/home/runner/software/numpy/rpms/<arch>/` | — | 本用例当前不消费：`dnf` 仍走容器内仓库，完全离线需另行改造 build stage |

`<arch>` 取 `aarch64` / `x86_64`，与 `PERF_ARCH`（或 `uname -m`）一致。

### 6.2 来源 URL

| 依赖 | 上游 |
| --- | --- |
| 镜像归档 | `https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/<arch>/openEuler-docker.<arch>.tar.xz`（`.sha256sum` 同目录） |
| CPython | `https://www.python.org/ftp/python/3.14.10/Python-3.14.10.tgz` |
| NumPy | `https://gitcode.com/openeuler/numpy.git`，基线提交 `289c872f`（`numpy-289c872f.bundle` = `git bundle create numpy-289c872f.bundle 289c872f`） |
| submodule | `.gitmodules` 指向 github.com；bundle 在能联网的机器上 `git -C <repo>/<name> bundle create <name>.bundle HEAD` 生成 |
| wheel | `requirements.lock` 的 12 个 pin，从 PyPI / 华为云镜像 `pip download` |

sha256：CPython 上表已给出（官方 `python.org` 公布值）；openEuler 以官方
`.sha256sum` 为准（预置时一并放同目录，不要在别处复制一份，避免过期）；NumPy
源码、submodule bundle、wheel 的摘要由预置方在预置时生成并记录：

```bash
sha256sum numpy-289c872f.bundle        > numpy-289c872f.bundle.sha256sum
sha256sum submodules/*.bundle          > submodules/SHA256SUMS
sha256sum wheels/<arch>/*.whl wheels/<arch>/*.tar.gz > wheels/<arch>/SHA256SUMS
```

### 6.3 预置命令

在能联网的机器（`121.37.54.42`）上跑一次，产物随共享目录分发：

```bash
set -euo pipefail
ROOT=/home/runner/software
DEST=$ROOT/numpy
IMG=$ROOT/openEuler-24.03-LTS-SP4
ARCH=$(uname -m)                       # aarch64 或 x86_64
mkdir -p "$DEST/submodules" "$DEST/wheels/$ARCH" "$DEST/rpms/$ARCH" "$IMG"

# 1) CPython 源码（官方公告的 sha256 / 字节数必须一致）
curl -fL --retry 3 -o "$DEST/Python-3.14.10.tgz" \
  https://www.python.org/ftp/python/3.14.10/Python-3.14.10.tgz
sha256sum -c <<'EOF'
9e4996c19ae5a3df31f10c37723661f71d3455d73bd005f79df7098e5cc13192  Python-3.14.10.tgz
EOF

# 2) NumPy 源码（bundle 带历史；也可以打成 tar.gz，但必须含 .git）
git clone https://gitcode.com/openeuler/numpy.git /tmp/numpy
git -C /tmp/numpy checkout --detach 289c872f
git -C /tmp/numpy bundle create "$DEST/numpy-289c872f.bundle" 289c872f

# 3) 6 个 submodule（先初始化一次，再各自 bundle）
git -C /tmp/numpy submodule update --init
for name in pythoncapi-compat highway pocketfft vendored-meson x86-simd-sort svml; do
  git -C "/tmp/numpy/$name" bundle create "$DEST/submodules/$name.bundle" HEAD
done

# 4) 12 个 pin 的 wheel（在目标架构上跑，或直接在 build 容器内跑）
pip download -r /path/to/software/BaseLibsAndAcceleration/numpy/requirements.lock -d "$DEST/wheels/$ARCH"
( cd "$DEST/wheels/$ARCH" && sha256sum *.whl *.tar.gz > SHA256SUMS )

# 5) openEuler 24.03 LTS SP4 镜像归档 + 官方校验和
BASE=https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/$ARCH
curl -fL --retry 3 -o "$IMG/openEuler-docker.$ARCH.tar.xz"      "$BASE/openEuler-docker.$ARCH.tar.xz"
curl -fL --retry 3 -o "$IMG/openEuler-docker.$ARCH.tar.xz.sha256sum" "$BASE/openEuler-docker.$ARCH.tar.xz.sha256sum"
( cd "$IMG" && sha256sum -c "openEuler-docker.$ARCH.tar.xz.sha256sum" )
```

`pip download` 会自动带上 sdist（`patchelf` 只有 sdist），所以 `SHA256SUMS` 里同时收
`*.whl` 与 `*.tar.gz`。预置完把整个 `$ROOT` 目录挂到 runner 上（只读即可）。

### 6.4 查找顺序（每个依赖都一样）

1. 本地命中且校验通过 → 直接用，日志 `[deps] using the pre-staged ...`；
2. 本地缺失 → 日志 `[deps] no pre-staged ... at <绝对路径>`，回落原有网络路径
   （CPython 3 个镜像 → NumPy gitcode clone → submodule gh-proxy/ghfast → pip 3 个 index）；
3. 回落也失败 → 该 stage 返回 **30**，日志给出绝对路径与期望摘要。

镜像归档额外一条：首次在共享目录里下载成功后，归档就留在了
`${NUMPY_IMAGE_ARCHIVE_DIR}`，下一次运行直接命中——即"第一次下载形成共享缓存"。
共享目录不可写时自动回落到 `${PERF_WORK_DIR}`（仅当次有效）并打印
`[deps] WARNING: the shared cache ... is not writable`。

### 6.5 缺失行为与两类失败的区分

预置缺失时错误信息必须能照着修，例如：

```
[deps] no pre-staged CPython archive at /home/runner/software/numpy/Python-3.14.10.tgz
ERROR: could not download the CPython 3.14.10 source archive; pre-stage it at
/home/runner/software/numpy/Python-3.14.10.tgz (sha256 9e4996c1..., 31671453 bytes)
```

**缺依赖**与**运行环境不可用**是两回事，看日志前缀即可区分：

| 现象 | 含义 | 处理 |
| --- | --- | --- |
| `[deps] no pre-staged ...` 之后网络路径也失败，返回 30 | 预置缺失（或预置路径/摘要不对） | 按 6.3 预置；或修 `NUMPY_*` 覆盖变量 |
| `[deps] ... checksum mismatch` / `archive mismatch` | 本地文件坏了或版本不对 | 重新预置该文件，别改校验期望 |
| `ERROR: the Docker daemon is not reachable ...`（`require_numpy_docker`） | **运行环境问题**，与预置无关 | 修 runner 的 docker（service 未起、无权限、socket 不对），不要动 `software/` 目录 |
| `docker load` 报 `no space left on device` | 运行环境问题（磁盘） | 清 `docker system df` 后重跑 |

自检（不跑 case 也能定位）：

```bash
ls -l /home/runner/software/numpy/ /home/runner/software/numpy/wheels/$(uname -m)/ \
      /home/runner/software/numpy/submodules/
sha256sum /home/runner/software/numpy/Python-3.14.10.tgz   # 期望 9e4996c1...
docker info >/dev/null && echo "docker ok" || echo "docker daemon 不可用（环境问题）"
```

### 6.6 wheelhouse 的校验方式

`requirements.lock` 保持"只钉版本、不写 hash"（12 个 pin 里有 sdist，跨平台重建
hash 维护成本高，且改动一次 lock 就要重算一遍）；离线完整性改由 wheelhouse 级的
`SHA256SUMS` 承担：有 manifest 就整目录 `sha256sum -c`，不一致直接返回 30 并提示
`cd <dir> && sha256sum *.whl > SHA256SUMS`；没有 manifest 则只告警
（`[deps] WARNING: local wheelhouse has no SHA256SUMS manifest`）后照常使用，便于
临时手工预置。

## 7. 怎么跑

框架（六阶段，x86_64 本地；变体由环境变量 `PERF_VARIANT` 选择，默认 `base`）：

```bash
python3 framework/run_case.py --case software/AI/numpy/case.yaml --version 2.4.3 \
    --architecture x86_64 --run-id local-1 --stage prepare   # build/start/test/stop/finalize 同理
```

单机一把跑完（自带容器创建与清理）：

```bash
./software/AI/numpy/numpy_test.sh                 # 默认 1 预热 + 5 样本
PERF_REPS=1 ./software/AI/numpy/numpy_test.sh     # 冒烟
```

Blue 工作流（`.github/workflows/performance-test-blue.yml`）：`software=numpy`、
`version=2.4.3`、`architecture=all`（aarch64 + x86_64 两条线）、`variant=base`。aarch64 用
`PERF_RUNNER_ARM64` 上的专用 runner，x86_64 用 `PERF_RUNNER_X86_64`。

## 8. 与指导的差异（逐条可核对）

1. `asv run 289c872f` → `asv run --python=same --set-commit-hash 289c872f --no-pull`：
   asv 0.6.4 在既有环境模式下不接受范围参数。
2. `-b "$(cat 1200+juhe_benches.txt)"` → 每行一条精确正则：asv 的 `-b` 是
   `action="append"`，整文件作为一条正则匹配不到任何用例。
3. 清单里 8 行少了转义（如 `bench_ufunc.NDArrayGetItem.time_methods_getitem\(\(-1, 0\), 'big')`
   末尾右括号未转义），归一化后才能精确匹配；归一化在 `select_benchmarks.py` 里做，
   原始文件不改。
4. 聚合套件取 main（`95422b2`）而不是 `289c872f`：见第 2 节。
5. Python 3.14 由官方源码在容器内 PGO 构建（openEuler 24.03 仓库只有 3.12），
   `configure --enable-optimizations --with-ensurepip=install`，与 python.org 官方二进制同样的优化档。
6. 指标方向统一为 `lower_is_better`（耗时），单位 `s`，`group` 取"模块.类"。
7. 容器内只装 `git-core` 并让 dnf 事务跳过 rpm scriptlet（只读 `/etc/passwd` 下的必然结果，
   见第 3 节），工具链可用性由 `ldconfig` + 真实编译链接验证兜底。

## 9. 已知限制

* 40 条 `aggregate_950.*` 只在 main 套件里存在；若把套件切回 `289c872f`，解析器会直接失败
  而不是静默少 40 条指标。
* 1256 条指标会让报告体量明显大于其他用例（这是"1200+ 聚合用例"本身决定的）。
* 容器内完整构建（CPython PGO + NumPy）约十几分钟，叠加测量时间后单条流水线仍在
  `execution.timeout_minutes: 300` 之内。
* 本用例**不修改 OS/BIOS 参数**：不写 `sysctl` / `/proc/sys` / `/sys`，不改 CPU governor、
  THP、hugepage、tuned，也不碰 BIOS/MSR；容器启动参数固定（`--network=host`、
  `--ulimit nofile=…`），测量环境不受 OS 侧调参影响。
