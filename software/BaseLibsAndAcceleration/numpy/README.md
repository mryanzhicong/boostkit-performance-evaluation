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

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`42485778506-1`（结果目录时间 2026-11-08 22:42:12 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42485778506（attempt 1）
- 版本记录时间：`2026-11-08T14:29:15Z`
- 版本：请求 `2.4.3` / 实际 `2.4.3`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 构建变体：asv=0.6.4、commit=289c872fc2cc3a82a63a66b4c1a32e8ef6e80fb6、python=3.14.10、reps=5、suite_commit=95422b21eb5b43a2453e45b8531a3dd09c9b61ab、variant=base、warmups=1
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：asv 0.6.4、asv_bench 2.4.3、cpython 3.14.10、numpy_baseline 2.4.3
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/numpy/2.4.3/2026-11-08-22-42-12_42485778506-1/aarch64/normalized_result.json）

指标总数：1256 项（全部列出，无截断）

#### bench_reduce.AddReduce

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.AddReduce.time_axis_0 | 0.006037437997292727 | s | 越小越好 |
| bench_reduce.AddReduce.time_axis_1 | 0.0040988760301843286 | s | 越小越好 |

#### bench_reduce.AddReduceSeparate

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.AddReduceSeparate.time_reduce(0, 'float32') | 0.0001397299929521978 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(0, 'float64') | 0.00023961905390024185 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(0, 'int16') | 0.000383298029191792 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(0, 'int32') | 0.0003986579831689596 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(0, 'int64') | 0.0002454490168020129 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(1, 'float32') | 0.0002374689793214202 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(1, 'float64') | 0.0002527390024624765 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(1, 'int16') | 0.00037320901174098253 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(1, 'int32') | 0.0003866290207952261 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(1, 'int64') | 0.00024188903626054525 | s | 越小越好 |

#### bench_reduce.AnyAll

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.AnyAll.time_all_fast | 1.469976268708706e-06 | s | 越小越好 |
| bench_reduce.AnyAll.time_all_slow | 6.1800237745046616e-06 | s | 越小越好 |
| bench_reduce.AnyAll.time_any_fast | 1.4399993233382702e-06 | s | 越小越好 |
| bench_reduce.AnyAll.time_any_slow | 5.699985194951296e-06 | s | 越小越好 |

#### bench_reduce.ArgMin

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.ArgMin.time_argmin(<class 'bool'>) | 7.750000804662704e-06 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.float32'>) | 5.189899820834398e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.float64'>) | 0.0001491790171712637 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.int8'>) | 1.0390009265393019e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.int16'>) | 1.810002140700817e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.int32'>) | 3.156001912429929e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.int64'>) | 7.372000254690647e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.uint8'>) | 9.729992598295212e-06 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.uint16'>) | 1.6689999029040337e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.uint32'>) | 3.242999082431197e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.uint64'>) | 7.120001828297973e-05 | s | 越小越好 |

#### bench_reduce.FMinMax

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.FMinMax.time_max(<class 'numpy.float32'>) | 3.209977876394987e-06 | s | 越小越好 |
| bench_reduce.FMinMax.time_min(<class 'numpy.float32'>) | 3.1400122679769993e-06 | s | 越小越好 |
| bench_reduce.FMinMax.time_min(<class 'numpy.float64'>) | 4.649977199733257e-06 | s | 越小越好 |

#### bench_reduce.StatsReductions

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.StatsReductions.time_max('bool_') | 2.869986928999424e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_max('float32') | 2.900022082030773e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_max('uint64') | 3.009976353496313e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_min('bool_') | 2.839951775968075e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_min('float32') | 2.800021320581436e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_min('float64') | 2.969987690448761e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_min('int64') | 2.9400107450783253e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_min('uint64') | 2.8999638743698597e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_prod('bool_') | 3.390014171600342e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_prod('float32') | 2.9900111258029938e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_prod('float64') | 3.0199880711734295e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_prod('int64') | 3.00002284348011e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_prod('uint64') | 3.10997711494565e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_var('bool_') | 1.1819996871054173e-05 | s | 越小越好 |
| bench_reduce.StatsReductions.time_var('float32') | 1.2370001059025526e-05 | s | 越小越好 |
| bench_reduce.StatsReductions.time_var('float64') | 1.009996049106121e-05 | s | 越小越好 |
| bench_reduce.StatsReductions.time_var('int64') | 1.1030002497136593e-05 | s | 越小越好 |
| bench_reduce.StatsReductions.time_var('uint64') | 1.1129945050925016e-05 | s | 越小越好 |

#### bench_ufunc.CustomComparison

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.bool'>) | 3.8800062611699104e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.float32'>) | 8.410017471760511e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.float64'>) | 1.585000427439809e-05 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.int8'>) | 2.749962732195854e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.int16'>) | 4.839967004954815e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.int32'>) | 8.660019375383854e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.int64'>) | 1.5610014088451862e-05 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.uint8'>) | 2.7799978852272034e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.uint16'>) | 4.609988536685705e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.uint32'>) | 8.5500068962574e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.uint64'>) | 1.562997931614518e-05 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.bool'>) | 3.0900118872523308e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.float32'>) | 7.030030246824026e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.float64'>) | 1.2060045264661312e-05 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.int8'>) | 3.0900118872523308e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.int16'>) | 4.450033884495497e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.int32'>) | 7.11000757291913e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.int64'>) | 1.1709984391927719e-05 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.uint8'>) | 3.130000550299883e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.uint16'>) | 4.430010449141264e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.uint32'>) | 7.269962225109339e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.uint64'>) | 1.1888972949236631e-05 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.bool'>) | 3.130000550299883e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.float32'>) | 6.999995093792677e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.float64'>) | 1.1850032024085522e-05 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.int8'>) | 3.029999788850546e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.int16'>) | 4.369998350739479e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.int32'>) | 6.949994713068008e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.int64'>) | 1.160003012046218e-05 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.uint8'>) | 3.0800001695752144e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.uint16'>) | 4.44002216681838e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.uint32'>) | 7.0499954745173454e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.uint64'>) | 1.1729949619621038e-05 | s | 越小越好 |

#### bench_ufunc.CustomScalarFloorDivideInt

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int8'>, 8) | 3.2400130294263363e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int8'>, 43) | 3.169989213347435e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int8'>, -8) | 3.1800009310245514e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int8'>, -43) | 3.1500239856541157e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int16'>, 8) | 4.7800131142139435e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int16'>, 43) | 4.749977961182594e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int16'>, -8) | 4.840025212615728e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int16'>, -43) | 4.809990059584379e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int32'>, 8) | 8.650007657706738e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int32'>, 43) | 8.679984603077173e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int32'>, -8) | 8.620030712336302e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int32'>, -43) | 8.570030331611633e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int64'>, 8) | 6.347999442368746e-05 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int64'>, 43) | 6.356002995744348e-05 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int64'>, -8) | 6.333901546895504e-05 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int64'>, -43) | 6.353005301207304e-05 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.longlong'>, 8) | 6.333895726129413e-05 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.longlong'>, 43) | 6.325996946543455e-05 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.longlong'>, -8) | 6.324000423774123e-05 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.longlong'>, -43) | 6.302999099716544e-05 | s | 越小越好 |

#### bench_ufunc.CustomScalarFloorDivideUInt

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint8'>, 8) | 2.2899475879967213e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint8'>, 43) | 2.320040948688984e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint16'>, 8) | 3.0800001695752144e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint16'>, 43) | 3.1199888326227665e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint32'>, 8) | 4.67000063508749e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint32'>, 43) | 4.6800123527646065e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint64'>, 8) | 1.165998401120305e-05 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint64'>, 43) | 1.1709984391927719e-05 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.ulonglong'>, 8) | 1.16900191642344e-05 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.ulonglong'>, 43) | 1.178000820800662e-05 | s | 越小越好 |

#### bench_ufunc.MethodsV0

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.MethodsV0.time_ndarray_meth('__abs__', 'float32') | 8.399947546422482e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__abs__', 'float64') | 8.599599823355675e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__abs__', 'int16') | 8.799834176898003e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__abs__', 'int32') | 8.500064723193645e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__abs__', 'int64') | 8.800416253507137e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__neg__', 'float32') | 8.600181899964809e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__neg__', 'float64') | 8.600181899964809e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__neg__', 'int16') | 8.399947546422482e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__neg__', 'int32') | 8.699717000126839e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__neg__', 'int64') | 8.399947546422482e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__pos__', 'float32') | 9.00006853044033e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__pos__', 'float64') | 9.00006853044033e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__pos__', 'int16') | 8.299830369651318e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__pos__', 'int32') | 8.299830369651318e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__pos__', 'int64') | 8.399947546422482e-07 | s | 越小越好 |

#### bench_ufunc.MethodsV1

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.MethodsV1.time_ndarray_meth('__add__', 'float32') | 9.299837984144688e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__add__', 'float64') | 9.399955160915852e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__add__', 'int16') | 9.300420060753822e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__add__', 'int32') | 9.500072337687016e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__add__', 'int64') | 9.799841791391373e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__eq__', 'float32') | 9.400537237524986e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__eq__', 'float64') | 9.399955160915852e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__eq__', 'int16') | 9.500072337687016e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__eq__', 'int32') | 9.60018951445818e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__eq__', 'int64') | 9.60018951445818e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ge__', 'float32') | 9.799841791391373e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ge__', 'float64') | 9.500072337687016e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ge__', 'int16') | 9.200302883982658e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ge__', 'int32') | 9.300420060753822e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ge__', 'int64') | 9.60018951445818e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__gt__', 'float32') | 9.499490261077881e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__gt__', 'float64') | 9.500072337687016e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__gt__', 'int16') | 9.399955160915852e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__gt__', 'int32') | 9.399955160915852e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__gt__', 'int64') | 9.799841791391373e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__le__', 'float32') | 9.500072337687016e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__le__', 'float64') | 9.399955160915852e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__le__', 'int16') | 9.399955160915852e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__le__', 'int32') | 9.200302883982658e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__le__', 'int64') | 9.399955160915852e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__lt__', 'float32') | 9.500072337687016e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__lt__', 'float64') | 9.60018951445818e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__lt__', 'int16') | 9.599607437849045e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__lt__', 'int32') | 9.00006853044033e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__lt__', 'int64') | 9.699724614620209e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__mul__', 'float32') | 9.500072337687016e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__mul__', 'float64') | 9.500072337687016e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__mul__', 'int16') | 9.299837984144688e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__mul__', 'int32') | 9.60018951445818e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__mul__', 'int64') | 9.899958968162537e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ne__', 'float32') | 9.299837984144688e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ne__', 'float64') | 9.500072337687016e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ne__', 'int16') | 9.60018951445818e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ne__', 'int32') | 9.399955160915852e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ne__', 'int64') | 9.700306691229343e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__sub__', 'float32') | 9.599607437849045e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__sub__', 'float64') | 9.100185707211494e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__sub__', 'int16') | 9.599607437849045e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__sub__', 'int32') | 9.299837984144688e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__sub__', 'int64') | 9.500072337687016e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__truediv__', 'float32') | 1.660024281591177e-06 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__truediv__', 'float64') | 1.66997779160738e-06 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__truediv__', 'int16') | 1.569977030158043e-06 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__truediv__', 'int32') | 1.6499543562531471e-06 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__truediv__', 'int64') | 1.66997779160738e-06 | s | 越小越好 |

#### bench_ufunc.MethodsV1IntOnly

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__and__', 'int16') | 9.199720807373524e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__and__', 'int32') | 9.399955160915852e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__and__', 'int64') | 9.700306691229343e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__or__', 'int16') | 9.100185707211494e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__or__', 'int32') | 9.699724614620209e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__or__', 'int64') | 9.399955160915852e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__xor__', 'int16') | 9.399955160915852e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__xor__', 'int32') | 9.500072337687016e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__xor__', 'int64') | 9.699724614620209e-07 | s | 越小越好 |

#### bench_ufunc.NDArrayGetItem

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.NDArrayGetItem.time_methods_getitem(0, 'big') | 5.300389602780342e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem(0, 'small') | 5.399924702942371e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem((0, 0), 'big') | 5.500041879713535e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem((0, 0), 'small') | 5.599576979875565e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem((-1, 0), 'big') | 5.700276233255863e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem((-1, 0), 'small') | 5.500041879713535e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem([0, -1], 'big') | 2.3500178940594196e-06 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem([0, -1], 'small') | 2.349959686398506e-06 | s | 越小越好 |

#### bench_ufunc.NDArrayLRShifts

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'int8') | 1.5299883671104908e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'int16') | 1.609965693205595e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'int32') | 1.6400008462369442e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'int64') | 1.769978553056717e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'intp') | 1.7400016076862812e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'uint8') | 1.4799879863858223e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'uint16') | 1.6400008462369442e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'uint32') | 1.7400016076862812e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'uint64') | 1.7700367607176304e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'int8') | 1.500011421740055e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'int16') | 1.6200356185436249e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'int32') | 1.6799895092844963e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'int64') | 1.8100254237651825e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'intp') | 1.7499551177024841e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'uint8') | 1.500011421740055e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'uint16') | 1.5900004655122757e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'uint32') | 1.6800477169454098e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'uint64') | 1.800013706088066e-06 | s | 越小越好 |

#### bench_ufunc.NDArraySetItem

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.NDArraySetItem.time_methods_setitem(0, 'big') | 8.00006091594696e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem(0, 'small') | 3.100140020251274e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem((0, 0), 'big') | 4.600151441991329e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem((0, 0), 'small') | 3.00002284348011e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem((-1, 0), 'big') | 4.5995693653821945e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem((-1, 0), 'small') | 3.100140020251274e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem([0, -1], 'big') | 2.600019797682762e-06 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem([0, -1], 'small') | 3.0995579436421394e-07 | s | 越小越好 |

#### bench_ufunc.UFunc

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.UFunc.time_ufunc_types('absolute') | 0.00010432000271975994 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('bitwise_and') | 2.0780018530786037e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('bitwise_count') | 2.7359987143427134e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('bitwise_not') | 1.4580029528588057e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('bitwise_or') | 2.0249979570508003e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('bitwise_xor') | 2.0549981854856014e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('cbrt') | 0.0010441659833304584 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('ceil') | 5.9489975683391094e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('deg2rad') | 0.00012369995238259435 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('degrees') | 0.00012451998190954328 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('equal') | 0.00011979998089373112 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('exp2') | 0.0008579069981351495 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('fabs') | 0.000125700025819242 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('floor') | 5.884002894163132e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('floor_divide') | 0.0003050590166822076 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('fmax') | 0.000142398988828063 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('fmin') | 0.00013940996723249555 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('greater') | 0.00013254903024062514 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('greater_equal') | 0.00012743897968903184 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('invert') | 1.448002876713872e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('isfinite') | 7.478002225980163e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('isinf') | 7.941899821162224e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('isnan') | 6.972899427637458e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('isnat') | 3.399909473955631e-07 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('left_shift') | 2.368004061281681e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('less') | 0.00012560898903757334 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('less_equal') | 0.00012808904284611344 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('log2') | 0.0012257559574209154 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('logical_and') | 0.00015959003940224648 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('logical_not') | 9.676901390776038e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('logical_or') | 0.00014523998834192753 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('logical_xor') | 0.00015292898751795292 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('minimum') | 0.00015191995771601796 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('negative') | 8.2580023445189e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('positive') | 8.59689898788929e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('rad2deg') | 0.00012666999828070402 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('radians') | 0.00012303999392315745 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('reciprocal') | 0.00018357997760176659 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('right_shift') | 2.719002077355981e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('rint') | 0.00011403998360037804 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('true_divide') | 0.00025262904819101095 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('trunc') | 5.8820005506277084e-05 | s | 越小越好 |

#### bench_ufunc_strides.BinaryFP

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 1, 'd') | 0.0005667480290867388 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 1, 'f') | 0.00028572900919243693 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 2, 'd') | 0.001169825962278992 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 2, 'f') | 0.0004787790239788592 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 4, 'd') | 0.0017201640293933451 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 4, 'f') | 0.0006916080019436777 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 1, 'd') | 0.0018158640014007688 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 1, 'f') | 0.0006967270164750516 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 2, 'd') | 0.0025209809537045658 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 2, 'f') | 0.0009902060264721513 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 4, 'd') | 0.002700029988773167 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 4, 'f') | 0.0012186950189061463 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 1, 'd') | 0.0009664170211181045 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 1, 'f') | 0.00041304901242256165 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 2, 'd') | 0.0015565049834549427 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 2, 'f') | 0.0006325279828161001 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 4, 'd') | 0.002064322994556278 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 4, 'f') | 0.0008151769870892167 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 1, 'd') | 0.0022871820256114006 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 1, 'f') | 0.0008585369796492159 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 2, 'd') | 0.0028638700023293495 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 2, 'f') | 0.001223645987920463 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 4, 'd') | 0.0030441390117630363 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 4, 'f') | 0.0014115949743427336 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 1, 'd') | 0.0006080679595470428 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 1, 'f') | 0.00029356899904087186 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 2, 'd') | 0.0011144059826619923 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 2, 'f') | 0.00048232899280264974 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 4, 'd') | 0.001691303972620517 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 4, 'f') | 0.0007055280148051679 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 1, 'd') | 0.001845883030910045 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 1, 'f') | 0.0007059979834593832 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 2, 'd') | 0.0025176709750667214 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 2, 'f') | 0.0009824670269154012 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 4, 'd') | 0.0026768710231408477 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 4, 'f') | 0.0012497360003180802 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 1, 'd') | 0.0009796269587241113 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 1, 'f') | 0.0004076089826412499 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 2, 'd') | 0.0015698240022175014 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 2, 'f') | 0.0006252379971556365 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 4, 'd') | 0.002061452018097043 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 4, 'f') | 0.0008316969615407288 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 1, 'd') | 0.002236991946119815 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 1, 'f') | 0.0008766470127739012 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 2, 'd') | 0.00285748002352193 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 2, 'f') | 0.0012087860377505422 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 4, 'd') | 0.003049829974770546 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 4, 'f') | 0.0014198549906723201 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'd') | 0.0011360060307197273 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'f') | 0.00048039795365184546 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 1, 4, 'd') | 0.0017647739732638001 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 1, 4, 'f') | 0.0007041179924272001 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 1, 'd') | 0.001847082981839776 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 1, 'f') | 0.0007280680001713336 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 2, 'd') | 0.0025311310309916735 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 2, 'f') | 0.0009998759487643838 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 4, 'd') | 0.0027249010163359344 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 4, 'f') | 0.001216326025314629 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'd') | 0.0009651369764469564 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'f') | 0.00041773897828534245 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'd') | 0.0015780339599587023 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'f') | 0.000661937054246664 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 4, 'd') | 0.0020129120093770325 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 4, 'f') | 0.000837027037050575 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 1, 'd') | 0.002283771988004446 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 1, 'f') | 0.000870096031576395 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 2, 'd') | 0.0028802399756386876 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 2, 'f') | 0.0012241260265000165 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 4, 'd') | 0.0030699289636686444 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 4, 'f') | 0.0014803039957769215 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'd') | 0.0006292980397120118 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'f') | 0.00029341899789869785 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'd') | 0.0011387260165065527 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'f') | 0.0004978589713573456 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 4, 'd') | 0.0017350540147162974 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 4, 'f') | 0.0006910780211910605 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 1, 'd') | 0.001881563977804035 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 1, 'f') | 0.0007252480136230588 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 2, 'd') | 0.002522271010093391 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 2, 'f') | 0.0010319859720766544 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 4, 'd') | 0.0027215000009164214 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 4, 'f') | 0.0012680559884756804 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'd') | 0.0010071760043501854 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'f') | 0.0004274889943189919 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'd') | 0.0015656049945391715 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'f') | 0.0006383779691532254 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 4, 'd') | 0.0020624420139938593 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 4, 'f') | 0.0008288869867101312 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 1, 'd') | 0.0022920420160517097 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 1, 'f') | 0.0008657769649289548 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 2, 'd') | 0.0028766299947164953 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 2, 'f') | 0.001224166015163064 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 4, 'd') | 0.0030363190453499556 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 4, 'f') | 0.0014251149841584265 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 1, 'd') | 0.0004172680201008916 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 1, 'f') | 0.0003851180081255734 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 2, 'd') | 0.0007467669784091413 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 2, 'f') | 0.00040655903285369277 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 4, 'd') | 0.001226964988745749 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 4, 'f') | 0.0005618680152110755 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 1, 'd') | 0.001458934973925352 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 1, 'f') | 0.0005489280447363853 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 2, 'd') | 0.0021102920291014016 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 2, 'f') | 0.0007745180046185851 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 4, 'd') | 0.0025087210233323276 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 4, 'f') | 0.0010315760155208409 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 1, 'd') | 0.0004189389874227345 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 1, 'f') | 0.0003858989803120494 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 2, 'd') | 0.000776377972215414 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 2, 'f') | 0.00040392798837274313 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 4, 'd') | 0.0012178660253994167 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 4, 'f') | 0.0005658079753629863 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 1, 'd') | 0.0014388149720616639 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 1, 'f') | 0.0005381579976528883 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 2, 'd') | 0.0021076530101709068 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 2, 'f') | 0.0007367670186795294 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 4, 'd') | 0.00246982101816684 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 4, 'f') | 0.0010084470268338919 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 1, 'd') | 0.00041554798372089863 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 1, 'f') | 0.00038560800021514297 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 2, 'd') | 0.0007142479880712926 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 2, 'f') | 0.0004094290197826922 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 4, 'd') | 0.0012049960205331445 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 4, 'f') | 0.000562878034543246 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 1, 'd') | 0.0014188550412654877 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 1, 'f') | 0.0005515390075743198 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 2, 'd') | 0.0020755630102939904 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 2, 'f') | 0.0007172879995778203 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 4, 'd') | 0.0024706210242584348 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 4, 'f') | 0.0009957070578821003 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 1, 'd') | 0.00043184804962947965 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 1, 'f') | 0.0003852290101349354 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 2, 'd') | 0.0007514670141972601 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 2, 'f') | 0.0004113190225325525 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 4, 'd') | 0.001237385964486748 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 4, 'f') | 0.0005627879872918129 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 1, 'd') | 0.0014678550069220364 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 1, 'f') | 0.0005331680295057595 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 2, 'd') | 0.002123632002621889 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 2, 'f') | 0.0008013980113901198 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 4, 'd') | 0.002473760978318751 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 4, 'f') | 0.0010064960224553943 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 1, 2, 'd') | 0.0007406870136037469 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 1, 2, 'f') | 0.0004101790254935622 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 1, 4, 'd') | 0.001203026040457189 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 1, 4, 'f') | 0.0005621080053970218 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 1, 'd') | 0.0014238249859772623 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 1, 'f') | 0.0005373079911805689 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 2, 'd') | 0.002151181979570538 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 2, 'f') | 0.0007950669969432056 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 4, 'd') | 0.002509581041522324 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 4, 'f') | 0.001032806991133839 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 1, 'd') | 0.0004180080140940845 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 1, 'f') | 0.00038771796971559525 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 2, 'd') | 0.0007340169977396727 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 2, 'f') | 0.0004095789627172053 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 4, 'd') | 0.0011999959824606776 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 4, 'f') | 0.0005672979750670493 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 1, 'd') | 0.001442854991182685 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 1, 'f') | 0.0005326180253177881 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 2, 'd') | 0.002106713014654815 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 2, 'f') | 0.0007446579984389246 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 4, 'd') | 0.002508751000277698 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 4, 'f') | 0.0009922159952111542 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 1, 'd') | 0.0004179090028628707 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 1, 'f') | 0.00038784800563007593 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 2, 'd') | 0.0007309780339710414 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 2, 'f') | 0.0004067390109412372 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 4, 'd') | 0.0012280259979888797 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 4, 'f') | 0.0005615580012090504 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 1, 'd') | 0.0014638449647463858 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 1, 'f') | 0.0005546880420297384 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 2, 'd') | 0.0020812630536966026 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 2, 'f') | 0.0007772870012558997 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 4, 'd') | 0.0025105809909291565 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 4, 'f') | 0.001005275989882648 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 1, 'd') | 0.0004191389889456332 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 1, 'f') | 0.00043562898645177484 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 2, 'd') | 0.0007263569859787822 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 2, 'f') | 0.0004707880434580147 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 4, 'd') | 0.0012003359734080732 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 4, 'f') | 0.0005694879801012576 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 1, 'd') | 0.0014612249797210097 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 1, 'f') | 0.0005668679950758815 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 2, 'd') | 0.00210953300120309 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 2, 'f') | 0.0008032170007936656 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 4, 'd') | 0.002523881965316832 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 4, 'f') | 0.000983497011475265 | s | 越小越好 |

#### bench_ufunc_strides.BinaryInt

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'B') | 4.543998511508107e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'b') | 5.5858981795609e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'H') | 4.7128996811807156e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'h') | 5.776004400104284e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'I') | 4.98400186188519e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'i') | 4.930002614855766e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'L') | 8.278997847810388e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'l') | 8.220004383474588e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'Q') | 8.26600007712841e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'q') | 8.526002056896687e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'B') | 4.4989981688559055e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'b') | 5.626998608931899e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'H') | 4.6639994252473116e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'h') | 5.6978955399245024e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'I') | 4.740001168102026e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'i') | 4.740001168102026e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'L') | 7.57100060582161e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'l') | 7.69889447838068e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'Q') | 7.569999434053898e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'q') | 7.770897354930639e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'B') | 4.588998854160309e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'b') | 5.6398974265903234e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'H') | 4.834902938455343e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'h') | 5.8380013797432184e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'I') | 5.098001565784216e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'i') | 5.082000279799104e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'L') | 0.00011291896225884557 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'l') | 0.00011361896758899093 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'Q') | 0.00011374999303370714 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'q') | 0.00011223001638427377 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'B') | 4.529999569058418e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'b') | 5.571998190134764e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'H') | 4.702899605035782e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'h') | 5.6940014474093914e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'I') | 4.6970031689852476e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'i') | 4.7299021389335394e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'L') | 7.632002234458923e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'l') | 7.53789790906012e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'Q') | 7.475900929421186e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'q') | 7.517996709793806e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'B') | 4.5849999878555536e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'b') | 5.64999645575881e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'H') | 4.8399961087852716e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'h') | 5.8470002841204405e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'I') | 5.0640024710446596e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'i') | 5.0510047003626823e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'L') | 0.00011384999379515648 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'l') | 0.0001111599849537015 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'Q') | 0.00011358899064362049 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'q') | 0.00011289899703115225 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'B') | 4.508002893999219e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'b') | 5.5629992857575417e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'H') | 4.5829976443201303e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'h') | 5.607999628409743e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'I') | 4.762999014928937e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'i') | 4.796002758666873e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'L') | 9.529996896162629e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'l') | 9.794003563001752e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'Q') | 9.841995779424906e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'q') | 9.754899656400084e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'B') | 4.576996434479952e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'b') | 5.6098971981555223e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'H') | 4.7339999582618475e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'h') | 5.7240016758441925e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'I') | 5.884998245164752e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'i') | 5.92700089327991e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'L') | 0.00013611995382234454 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'l') | 0.0001363889896310866 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'Q') | 0.00013485003728419542 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'q') | 0.0001362200127914548 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'B') | 5.530018825083971e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'b') | 5.5800192058086395e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'H') | 9.070034138858318e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'h') | 9.209965355694294e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'I') | 2.0870007574558258e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'i') | 2.0230014342814684e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'L') | 5.666899960488081e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'l') | 5.5649958085268736e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'Q') | 5.666998913511634e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'q') | 5.515897646546364e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'B') | 4.564999835565686e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'b') | 5.588994827121496e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'H') | 4.7640001866966486e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'h') | 5.7330005802214146e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'I') | 4.9479014705866575e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'i') | 4.934996832162142e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'L') | 8.358003105968237e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'l') | 8.288997923955321e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'Q') | 8.408998837694526e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'q') | 8.11200006864965e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'B') | 4.513002932071686e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'b') | 5.5870041251182556e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'H') | 4.6829984057694674e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'h') | 5.7800032664090395e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'I') | 4.744000034406781e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'i') | 4.7269975766539574e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'L') | 7.745902985334396e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'l') | 7.49800237827003e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'Q') | 7.392896804958582e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'q') | 7.677997928112745e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'B') | 4.5970024075359106e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'b') | 5.6409044191241264e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'H') | 4.787999205291271e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'h') | 5.8310048189014196e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'I') | 5.053903441876173e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'i') | 5.041999975219369e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'L') | 0.00011262902989983559 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'l') | 0.00011131999781355262 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'Q') | 0.00011171004734933376 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'q') | 0.00011044897837564349 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'B') | 4.529999569058418e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'b') | 5.614000838249922e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'H') | 4.675996024161577e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'h') | 5.684001371264458e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'I') | 4.740001168102026e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'i') | 4.7389010433107615e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'L') | 7.66600132919848e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'l') | 7.458997424691916e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'Q') | 7.786002242937684e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'q') | 7.464003283530474e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'B') | 4.583998816087842e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'b') | 5.661003524437547e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'H') | 4.780996823683381e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'h') | 5.862000398337841e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'I') | 5.089002661406994e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'i') | 5.068001337349415e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'L') | 0.0001126100542023778 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'l') | 0.00011288002133369446 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'Q') | 0.00011213903781026602 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'q') | 0.00011260900646448135 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'B') | 4.509999416768551e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'b') | 5.5838958360254765e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'H') | 4.61999443359673e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'h') | 5.5750017054378986e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'I') | 4.7918991185724735e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'i') | 4.78890142403543e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'L') | 9.877898264676332e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'l') | 9.524996858090162e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'Q') | 9.925896301865578e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'q') | 9.938899893313646e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'B') | 4.573998739942908e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'b') | 5.6540011428296566e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'H') | 4.723999882116914e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'h') | 5.761999636888504e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'I') | 5.821901140734553e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'i') | 5.931901978328824e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'L') | 0.00013518898049369454 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'l') | 0.00013514998136088252 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'Q') | 0.0001346899662166834 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'q') | 0.00013584899716079235 | s | 越小越好 |

#### bench_ufunc_strides.BinaryIntContig

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'B') | 1.2299860827624798e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'b') | 1.200009137392044e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'H') | 1.5799887478351593e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'h') | 1.5700352378189564e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'I') | 2.2199819795787334e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'i') | 2.169981598854065e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'L') | 3.400025889277458e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'l') | 3.390014171600342e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'Q') | 3.3199903555214405e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'q') | 3.3999676816165447e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'B') | 1.2199743650853634e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'b') | 1.2299860827624798e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'H') | 1.5500118024647236e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'h') | 1.5499535948038101e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'I') | 2.2199819795787334e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'i') | 2.200016751885414e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'L') | 3.490014933049679e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'l') | 3.430002834647894e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'Q') | 3.369990736246109e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'q') | 3.409979399293661e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'B') | 1.2389500625431538e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'b') | 1.2399978004395962e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'H') | 2.0199804566800594e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'h') | 1.5799887478351593e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'I') | 2.2500171326100826e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'i') | 2.1700398065149784e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'L') | 3.3599790185689926e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'l') | 3.4199911169707775e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'Q') | 3.409979399293661e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'q') | 3.409979399293661e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'B') | 1.2200325727462769e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'b') | 1.2299860827624798e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'H') | 1.5500118024647236e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'h') | 1.5799887478351593e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'I') | 2.569984644651413e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'i') | 2.200016751885414e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'L') | 3.400025889277458e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'l') | 3.390014171600342e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'Q') | 3.3999676816165447e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'q') | 3.369990736246109e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'B') | 2.960034180432558e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'b') | 2.9199873097240925e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'H') | 2.8199865482747555e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'h') | 2.760032657533884e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'I') | 2.600019797682762e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'i') | 2.569984644651413e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'L') | 5.360052455216646e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'l') | 5.370005965232849e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'Q') | 4.740024451166391e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'q') | 4.760047886520624e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'B') | 1.400010660290718e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'b') | 1.4199758879840374e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'H') | 1.9000144675374031e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'h') | 1.8700375221669674e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'I') | 3.029999788850546e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'i') | 3.020046278834343e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'L') | 4.800036549568176e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'l') | 4.770001396536827e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'Q') | 4.7800131142139435e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'q') | 4.820001777261496e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'B') | 1.3500102795660496e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'b') | 1.3599637895822525e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'H') | 1.7799902707338333e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'h') | 1.800013706088066e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'I') | 2.8199865482747555e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'i') | 2.8500217013061047e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'L') | 4.389963578432798e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'l') | 4.399975296109915e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'Q') | 4.399975296109915e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'q') | 4.369998350739479e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'B') | 1.469976268708706e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'b') | 1.369975507259369e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'H') | 1.8900027498602867e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'h') | 1.8799910321831703e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'I') | 2.9799994081258774e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'i') | 3.0199880711734295e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'L') | 4.809990059584379e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'l') | 4.800036549568176e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'Q') | 4.810048267245293e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'q') | 4.830013494938612e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'B') | 1.2500095181167126e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'b') | 1.2500095181167126e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'H') | 1.5400000847876072e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'h') | 1.5900004655122757e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'I') | 2.3500178940594196e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'i') | 2.22999369725585e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'L') | 5.5299606174230576e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'l') | 5.449983291327953e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'Q') | 5.530018825083971e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'q') | 5.470006726682186e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'B') | 3.300025127828121e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'b') | 3.5199918784201145e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'H') | 3.1900126487016678e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'h') | 3.6599813029170036e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'I') | 2.8900103643536568e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'i') | 3.830005880445242e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'L') | 5.539972335100174e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'l') | 7.060007192194462e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'Q') | 5.270005203783512e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'q') | 7.080030627548695e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'B') | 1.2200325727462769e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'b') | 1.1799857020378113e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'H') | 1.5400000847876072e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'h') | 1.5700352378189564e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'I') | 2.2799940779805183e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'i') | 2.2199819795787334e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'L') | 3.490014933049679e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'l') | 3.3400137908756733e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'Q') | 3.5599805414676666e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'q') | 3.5499688237905502e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'B') | 1.869979314506054e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'b') | 1.8400023691356182e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'H') | 2.1700398065149784e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'h') | 2.1500163711607456e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'I') | 2.8400099836289883e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'i') | 2.7599744498729706e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'L') | 3.990018740296364e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'l') | 3.9800070226192474e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'Q') | 4.0199956856667995e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'q') | 4.009983967989683e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'B') | 1.8499558791518211e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'b') | 1.8700375221669674e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'H') | 2.10996950045228e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'h') | 2.1799933165311813e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'I') | 2.7599744498729706e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'i') | 2.8400099836289883e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'L') | 3.990018740296364e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'l') | 4.030007403343916e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'Q') | 3.9800070226192474e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'q') | 3.969995304942131e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'B') | 1.8800492398440838e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'b') | 1.8900027498602867e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'H') | 2.1500163711607456e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'h') | 2.1700398065149784e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'I') | 2.7400092221796513e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'i') | 3.7899590097367764e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'L') | 4.039960913360119e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'l') | 3.959983587265015e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'Q') | 3.990018740296364e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'q') | 3.959983587265015e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'B') | 1.8999562598764896e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'b') | 1.8500140868127346e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'H') | 2.180051524192095e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'h') | 2.1900050342082977e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'I') | 2.7799978852272034e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'i') | 2.8199865482747555e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'L') | 3.959983587265015e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'l') | 3.9800070226192474e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'Q') | 3.9199949242174625e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'q') | 4.049972631037235e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'B') | 3.029999788850546e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'b') | 3.0400115065276623e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'H') | 2.9700458981096745e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'h') | 2.9999646358191967e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'I') | 2.960034180432558e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'i') | 2.969987690448761e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'L') | 4.98996814712882e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'l') | 4.979956429451704e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'Q') | 4.98996814712882e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'q') | 5.009991582483053e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'B') | 1.920037902891636e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'b') | 1.8700375221669674e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'H') | 2.2199819795787334e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'h') | 2.2199819795787334e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'I') | 3.00002284348011e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'i') | 3.00002284348011e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'L') | 4.54997643828392e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'l') | 4.620000254362822e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'Q') | 4.620000254362822e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'q') | 4.600035026669502e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'B') | 1.929991412907839e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'b') | 1.8900027498602867e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'H') | 2.2799940779805183e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'h') | 2.2599706426262856e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'I') | 3.069988451898098e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'i') | 3.0800001695752144e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'L') | 4.759989678859711e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'l') | 4.690024070441723e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'Q') | 4.709989298135042e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'q') | 4.740024451166391e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'B') | 1.8500140868127346e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'b') | 1.8999562598764896e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'H') | 2.260028850287199e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'h') | 2.2100284695625305e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'I') | 2.9900111258029938e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'i') | 3.069988451898098e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'L') | 4.530011210590601e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'l') | 4.620000254362822e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'Q') | 4.600035026669502e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'q') | 4.599976819008589e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'B') | 1.8400023691356182e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'b') | 1.8999562598764896e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'H') | 2.1199812181293964e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'h') | 2.2199819795787334e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'I') | 2.829998265951872e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'i') | 2.7799978852272034e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'L') | 6.23002415522933e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'l') | 6.1400351114571095e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'Q') | 6.260001100599766e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'q') | 6.1800237745046616e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'B') | 3.3800024539232254e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'b') | 3.3599790185689926e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'H') | 3.3499673008918762e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'h') | 3.300025127828121e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'I') | 3.2599782571196556e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'i') | 3.830005880445242e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'L') | 5.609996151179075e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'l') | 5.67000824958086e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'Q') | 6.030022632330656e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'q') | 5.679961759597063e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'B') | 1.8500140868127346e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'b') | 1.869979314506054e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'H') | 2.1799933165311813e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'h') | 2.1500163711607456e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'I') | 2.800021320581436e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'i') | 2.729997504502535e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'L') | 4.0199956856667995e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'l') | 3.950030077248812e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'Q') | 4.00003045797348e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'q') | 3.999972250312567e-06 | s | 越小越好 |

#### bench_ufunc_strides.UnaryFP

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 1, 'd') | 0.0004362679901532829 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 1, 'e') | 0.000436758971773088 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 1, 'f') | 0.0004360289894975722 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 2, 'd') | 0.0004531489685177803 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 2, 'e') | 0.00043622899102047086 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 2, 'f') | 0.000436878006439656 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 1, 'd') | 0.000436128000728786 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 1, 'e') | 0.000436539005022496 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 1, 'f') | 0.0004360490129329264 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 2, 'd') | 0.00045210798271000385 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 2, 'e') | 0.0004371189861558378 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 2, 'f') | 0.0004367789952084422 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 1, 'd') | 0.0004218080430291593 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 1, 'e') | 9.689002763479948e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 1, 'f') | 0.00020964903524145484 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 2, 'd') | 0.0007482980145141482 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 2, 'e') | 0.0006567480158992112 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 2, 'f') | 0.0003899980220012367 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 1, 'd') | 0.001308195001911372 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 1, 'e') | 0.0006167279789224267 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 1, 'f') | 0.0005515679949894547 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 2, 'd') | 0.0017215539701282978 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 2, 'e') | 0.0005708370008505881 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 2, 'f') | 0.0007185079739429057 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 1, 'd') | 0.01956420100759715 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 1, 'e') | 0.023932865995448083 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 1, 'f') | 0.01952282094862312 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 2, 'd') | 0.019513320992700756 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 2, 'e') | 0.02391797595191747 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 2, 'f') | 0.01944268197985366 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 1, 'd') | 0.01951171102700755 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 1, 'e') | 0.023920365027152002 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 1, 'f') | 0.019457251008134335 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 2, 'd') | 0.01951872097561136 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 2, 'e') | 0.023903426015749574 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 2, 'f') | 0.01945824100403115 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 1, 'd') | 0.00042208796367049217 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 1, 'e') | 0.003055140026845038 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 1, 'f') | 0.00021113897673785686 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 2, 'd') | 0.0006776369991712272 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 2, 'e') | 0.0030600689933635294 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 2, 'f') | 0.00038996798684820533 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 1, 'd') | 0.001352444989606738 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 1, 'e') | 0.0030574389966204762 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 1, 'f') | 0.0005668780067935586 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 2, 'd') | 0.0015829750336706638 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 2, 'e') | 0.003060998977161944 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 2, 'f') | 0.000665478000883013 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 1, 'd') | 0.0013079760246910155 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 1, 'e') | 0.003072289051488042 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 1, 'f') | 0.0013075349852442741 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 2, 'd') | 0.0013148850412108004 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 2, 'e') | 0.0030808489536866546 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 2, 'f') | 0.001306735968682915 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 1, 'd') | 0.0014894749619998038 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 1, 'e') | 0.003075690008699894 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 1, 'f') | 0.0013323549646884203 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 2, 'd') | 0.0021759120281785727 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 2, 'e') | 0.0030811690376140177 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 2, 'f') | 0.0013350349618121982 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 1, 'd') | 0.0013113649911247194 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 1, 'e') | 0.003067199024371803 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 1, 'f') | 0.001307294995058328 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 2, 'd') | 0.001316756010055542 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 2, 'e') | 0.003078579029534012 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 2, 'f') | 0.0013064059894531965 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 1, 'd') | 0.0015164550277404487 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 1, 'e') | 0.0030726889963261783 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 1, 'f') | 0.001329505001194775 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 2, 'd') | 0.002163483004551381 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 2, 'e') | 0.003078359004575759 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 2, 'f') | 0.0013413849519565701 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 1, 'd') | 0.0035711380187422037 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 1, 'e') | 0.005703079979866743 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 1, 'f') | 0.003009170002769679 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 2, 'd') | 0.0035531180328689516 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 2, 'e') | 0.00570469000376761 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 2, 'f') | 0.0030185990035533905 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 1, 'd') | 0.0036284769885241985 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 1, 'e') | 0.0057001200038939714 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 1, 'f') | 0.0030205600196495652 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 2, 'd') | 0.0036396480281837285 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 2, 'e') | 0.00571100995875895 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 2, 'f') | 0.0030291000148281455 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 1, 'd') | 0.0013077359762974083 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 1, 'e') | 0.003060108982026577 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 1, 'f') | 0.00130699499277398 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 2, 'd') | 0.0013104149838909507 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 2, 'e') | 0.0030635989969596267 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 2, 'f') | 0.0013075459864921868 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 1, 'd') | 0.0014800449716858566 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 1, 'e') | 0.003059429000131786 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 1, 'f') | 0.0013454350410029292 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 2, 'd') | 0.0021690030116587877 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 2, 'e') | 0.0030661289929412305 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 2, 'f') | 0.00133636494865641 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 1, 'd') | 0.0004383989726193249 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 1, 'e') | 0.00305533898063004 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 1, 'f') | 0.0002093999646604061 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 2, 'd') | 0.0006762580014765263 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 2, 'e') | 0.00305846898118034 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 2, 'f') | 0.0003911879612132907 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 1, 'd') | 0.0013081050128675997 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 1, 'e') | 0.0030553689575754106 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 1, 'f') | 0.00057430804008618 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 2, 'd') | 0.0016109549906104803 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 2, 'e') | 0.003059228998608887 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 2, 'f') | 0.0006664070533588529 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 1, 'd') | 0.00620306795462966 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 1, 'e') | 0.006252958031836897 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 1, 'f') | 0.003664986987132579 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 2, 'd') | 0.006239728012587875 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 2, 'e') | 0.0062595579656772316 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 2, 'f') | 0.0036724969977512956 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 1, 'd') | 0.006216408044565469 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 1, 'e') | 0.006256818014662713 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 1, 'f') | 0.003692096972372383 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 2, 'd') | 0.006232298037502915 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 2, 'e') | 0.006269917997997254 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 2, 'f') | 0.0037041770410723984 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 1, 'd') | 0.0007111169979907572 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 1, 'e') | 0.001305846031755209 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 1, 'f') | 0.0006722580292262137 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 2, 'd') | 0.0007494580349884927 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 2, 'e') | 0.0013056459720246494 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 2, 'f') | 0.0007359980372712016 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 1, 'd') | 0.0011914659989997745 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 1, 'e') | 0.0013055650051683187 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 1, 'f') | 0.0007155269850045443 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 2, 'd') | 0.0012639560154639184 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 2, 'e') | 0.0013078750343993306 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 2, 'f') | 0.0007898079929873347 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 1, 'd') | 0.00034568802220746875 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 1, 'e') | 0.0006528979865834117 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 1, 'f') | 0.00017754995496943593 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 2, 'd') | 0.000748987018596381 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 2, 'e') | 0.0006567779928445816 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 2, 'f') | 0.00037467898800969124 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 1, 'd') | 0.0013038660399615765 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 1, 'e') | 0.0006560879992321134 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 1, 'f') | 0.0005835969932377338 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 2, 'd') | 0.0017984730075113475 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 2, 'e') | 0.0006694180192425847 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 2, 'f') | 0.0003819690318778157 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 1, 'd') | 0.00044575799256563187 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 1, 'e') | 0.000503018032759428 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 1, 'f') | 0.0004389879759401083 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 2, 'd') | 0.0007558870129287243 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 2, 'e') | 0.0005086780292913318 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 2, 'f') | 0.00045140902511775494 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 1, 'd') | 0.0014331049751490355 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 1, 'e') | 0.0005117289838381112 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 1, 'f') | 0.000523118011187762 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 2, 'd') | 0.0020900029921904206 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 2, 'e') | 0.0005181780434213579 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 2, 'f') | 0.0007882370264269412 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 1, 'd') | 0.0013072349829599261 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 1, 'e') | 0.003070180013310164 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 1, 'f') | 0.0013067150139249861 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 2, 'd') | 0.0013144459808245301 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 2, 'e') | 0.003076258988585323 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 2, 'f') | 0.001306285965256393 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 1, 'd') | 0.001450593990739435 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 1, 'e') | 0.003071590035688132 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 1, 'f') | 0.0013324450119398534 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 2, 'd') | 0.0021677829790860415 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 2, 'e') | 0.0030772589961998165 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 2, 'f') | 0.0013410960091277957 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 1, 'd') | 0.0013071459834463894 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 1, 'e') | 0.003072819032240659 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 1, 'f') | 0.0013067360268905759 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 2, 'd') | 0.001315175963100046 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 2, 'e') | 0.003078728972468525 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 2, 'f') | 0.0013074849848635495 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 1, 'd') | 0.001461555017158389 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 1, 'e') | 0.003073568979743868 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 1, 'f') | 0.0013318450073711574 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 2, 'd') | 0.002160612028092146 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 2, 'e') | 0.0030794889898970723 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 2, 'f') | 0.0013390250387601554 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 1, 'd') | 0.00042430899338796735 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 1, 'e') | 0.0025251609622500837 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 1, 'f') | 0.0002100690035149455 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 2, 'd') | 0.0007208380266092718 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 2, 'e') | 0.0025306809693574905 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 2, 'f') | 0.0003995280130766332 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 1, 'd') | 0.0013478249893523753 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 1, 'e') | 0.0025277420063503087 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 1, 'f') | 0.0005506779998540878 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 2, 'd') | 0.0017317740130238235 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 2, 'e') | 0.00253238104050979 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 2, 'f') | 0.0007501280051656067 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 1, 'd') | 0.00042234797729179263 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 1, 'e') | 0.003054488974157721 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 1, 'f') | 0.00021044001914560795 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 2, 'd') | 0.0006750280153937638 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 2, 'e') | 0.003058758971747011 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 2, 'f') | 0.00038563902489840984 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 1, 'd') | 0.0013443450443446636 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 1, 'e') | 0.0030554590048268437 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 1, 'f') | 0.0005152980447746813 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 2, 'd') | 0.0016045349766500294 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 2, 'e') | 0.003059439011849463 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 2, 'f') | 0.000632517971098423 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 1, 'd') | 0.0004220989649184048 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 1, 'e') | 0.0030511789955198765 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 1, 'f') | 0.00020972901256754994 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 2, 'd') | 0.0006621080101467669 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 2, 'e') | 0.003059570037294179 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 2, 'f') | 0.0003903789911419153 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 1, 'd') | 0.0013069650158286095 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 1, 'e') | 0.003057299996726215 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 1, 'f') | 0.0005431780009530485 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 2, 'd') | 0.0015886250184848905 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 2, 'e') | 0.003060038958210498 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 2, 'f') | 0.0006190179847180843 | s | 越小越好 |

#### bench_ufunc_strides.UnaryFPSpecial

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 1, 'd') | 0.0004361980245448649 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 1, 'e') | 0.0004366379580460489 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 1, 'f') | 0.00043630797881633043 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 2, 'd') | 0.00045049795880913734 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 2, 'e') | 0.00043629901483654976 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 2, 'f') | 0.00043664901750162244 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 1, 'd') | 0.0004361980245448649 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 1, 'e') | 0.0004366789944469929 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 1, 'f') | 0.0004363380139693618 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 2, 'd') | 0.00045033800415694714 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 2, 'e') | 0.00043667800491675735 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 2, 'f') | 0.0004367680521681905 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 1, 'd') | 0.00042176799615845084 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 1, 'e') | 9.49589884839952e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 1, 'f') | 0.0002105189487338066 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 2, 'd') | 0.0006689470028504729 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 2, 'e') | 0.0006569079705514014 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 2, 'f') | 0.00039144797483459115 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 1, 'd') | 0.0013916949974372983 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 1, 'e') | 0.0005694680148735642 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 1, 'f') | 0.0005549080087803304 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 2, 'd') | 0.0015929240034893155 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 2, 'e') | 0.0005805679829791188 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 2, 'f') | 0.0006365680019371212 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 1, 'd') | 0.01201515702996403 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 1, 'e') | 0.015557245002128184 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 1, 'f') | 0.011966528021730483 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 2, 'd') | 0.011950188025366515 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 2, 'e') | 0.015521316032391042 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 2, 'f') | 0.01194260799093172 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 1, 'd') | 0.011951698048505932 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 1, 'e') | 0.0161791630089283 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 1, 'f') | 0.011908357962965965 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 2, 'd') | 0.011951926979236305 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 2, 'e') | 0.016174393007531762 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 2, 'f') | 0.011938897019717842 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 1, 'd') | 0.00042336800834164023 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 1, 'e') | 0.0030545699992217124 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 1, 'f') | 0.00021131004905328155 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 2, 'd') | 0.0006689780275337398 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 2, 'e') | 0.00306071899831295 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 2, 'f') | 0.0003900189767591655 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 1, 'd') | 0.0013606860302388668 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 1, 'e') | 0.003059009031858295 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 1, 'f') | 0.000544338021427393 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 2, 'd') | 0.0015689340070821345 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 2, 'e') | 0.0030612790142185986 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 2, 'f') | 0.0006412079674191773 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 1, 'd') | 0.0013081959914416075 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 1, 'e') | 0.003073709027376026 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 1, 'f') | 0.0013063360238447785 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 2, 'd') | 0.0013186659780330956 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 2, 'e') | 0.0030790690216235816 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 2, 'f') | 0.001306966005358845 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 1, 'd') | 0.0014649649965576828 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 1, 'e') | 0.003073789004702121 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 1, 'f') | 0.0013396849972195923 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 2, 'd') | 0.001994532998651266 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 2, 'e') | 0.003080368973314762 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 2, 'f') | 0.0013373949914239347 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 1, 'd') | 0.0013072260189801455 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 1, 'e') | 0.0030700789648108184 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 1, 'f') | 0.0013070550048723817 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 2, 'd') | 0.001313654996920377 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 2, 'e') | 0.0030762599781155586 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 2, 'f') | 0.0013061250210739672 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 1, 'd') | 0.0014914139756001532 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 1, 'e') | 0.003071799990721047 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 1, 'f') | 0.0013200449757277966 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 2, 'd') | 0.0020151130156591535 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 2, 'e') | 0.0030772589961998165 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 2, 'f') | 0.001340034999884665 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 1, 'd') | 0.0031799590215086937 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 1, 'e') | 0.006042029010131955 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 1, 'f') | 0.0030371189932338893 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 2, 'd') | 0.003130199038423598 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 2, 'e') | 0.0060524389846250415 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 2, 'f') | 0.0030471489881165326 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 1, 'd') | 0.003222789033316076 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 1, 'e') | 0.006039528991095722 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 1, 'f') | 0.0030535790137946606 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 2, 'd') | 0.0032232589437626302 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 2, 'e') | 0.006046477996278554 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 2, 'f') | 0.0029921800014562905 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 1, 'd') | 0.0013099859934300184 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 1, 'e') | 0.003058109956327826 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 1, 'f') | 0.0013071459834463894 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 2, 'd') | 0.0013140750234015286 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 2, 'e') | 0.003064528980758041 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 2, 'f') | 0.0013065259554423392 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 1, 'd') | 0.0014878750080242753 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 1, 'e') | 0.003060489019844681 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 1, 'f') | 0.0013366949860937893 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 2, 'd') | 0.0020446520065888762 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 2, 'e') | 0.003065258963033557 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 2, 'f') | 0.0013364250189624727 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 1, 'd') | 0.0004228890174999833 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 1, 'e') | 0.0030550090014003217 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 1, 'f') | 0.0002104190061800182 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 2, 'd') | 0.0006623069639317691 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 2, 'e') | 0.0030603790073655546 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 2, 'f') | 0.0003881689626723528 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 1, 'd') | 0.0013540250365622342 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 1, 'e') | 0.003057349007576704 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 1, 'f') | 0.0005539180128835142 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 2, 'd') | 0.0015962039469741285 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 2, 'e') | 0.003061089024413377 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 2, 'f') | 0.0006656079785898328 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 1, 'd') | 0.005785129964351654 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 1, 'e') | 0.006908705981913954 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 1, 'f') | 0.004859482985921204 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 2, 'd') | 0.00578885996947065 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 2, 'e') | 0.006896375969517976 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 2, 'f') | 0.004863601992838085 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 1, 'd') | 0.0058149489923380315 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 1, 'e') | 0.006804965960327536 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 1, 'f') | 0.004919471975881606 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 2, 'd') | 0.005816440039779991 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 2, 'e') | 0.006813425978180021 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 2, 'f') | 0.004925183020532131 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 1, 'd') | 0.0013072050060145557 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 1, 'e') | 0.0030696989852003753 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 1, 'f') | 0.001307594997342676 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 2, 'd') | 0.0013145150151103735 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 2, 'e') | 0.003077158995438367 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 2, 'f') | 0.0013064059894531965 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 1, 'd') | 0.0015120639582164586 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 1, 'e') | 0.00307251897174865 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 1, 'f') | 0.001326096011325717 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 2, 'd') | 0.0020568930194713175 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 2, 'e') | 0.0030794990016147494 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 2, 'f') | 0.001342135015875101 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 1, 'd') | 0.001308006001636386 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 1, 'e') | 0.00307362899184227 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 1, 'f') | 0.001308114966377616 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 2, 'd') | 0.0013134150067344308 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 2, 'e') | 0.003080198948737234 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 2, 'f') | 0.0013065350358374417 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 1, 'd') | 0.0014627249911427498 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 1, 'e') | 0.0030756990308873355 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 1, 'f') | 0.0013263050350360572 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 2, 'd') | 0.002019342966377735 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 2, 'e') | 0.0030803189729340374 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 2, 'f') | 0.0013311249786056578 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 1, 'd') | 0.0004228479810990393 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 1, 'e') | 0.0025261009577661753 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 1, 'f') | 0.00021044001914560795 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 2, 'd') | 0.0006712870090268552 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 2, 'e') | 0.0025326709728688 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 2, 'f') | 0.0003961680340580642 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 1, 'd') | 0.0013318650308065116 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 1, 'e') | 0.002527950971852988 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 1, 'f') | 0.0005548980552703142 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 2, 'd') | 0.0015688439598307014 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 2, 'e') | 0.002533491002395749 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 2, 'f') | 0.0006981370388530195 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 1, 'd') | 0.00042365898843854666 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 1, 'e') | 0.00305471895262599 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 1, 'f') | 0.00020937900990247726 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 2, 'd') | 0.0006733369664289057 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 2, 'e') | 0.0030602390179410577 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 2, 'f') | 0.00038750801468268037 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 1, 'd') | 0.0013790249940939248 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 1, 'e') | 0.0030570289818570018 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 1, 'f') | 0.0005529790068976581 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 2, 'd') | 0.0016031739651225507 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 2, 'e') | 0.0030602389597333968 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 2, 'f') | 0.0006407480104826391 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 1, 'd') | 0.0004241989809088409 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 1, 'e') | 0.0030554590048268437 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 1, 'f') | 0.00021167000522837043 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 2, 'd') | 0.0006700570229440928 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 2, 'e') | 0.0030611699912697077 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 2, 'f') | 0.0003858379786834121 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 1, 'd') | 0.0013047659886069596 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 1, 'e') | 0.0030567790381610394 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 1, 'f') | 0.0005448380252346396 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 2, 'd') | 0.0016090249991975725 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 2, 'e') | 0.0030614790157414973 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 2, 'f') | 0.0006396680255420506 | s | 越小越好 |

#### 分组单项指标

| 指标 | 分组 | 数值 | 单位 | 优化方向 |
|---|---|---|---|---|
| aggregate_950.bench_reduce3.AddReduce.time_aggregate | aggregate_950.bench_reduce3.AddReduce | 0.024275014002341777 | s | 越小越好 |
| aggregate_950.bench_reduce3.AnyAll.time_aggregate | aggregate_950.bench_reduce3.AnyAll | 0.004387193999718875 | s | 越小越好 |
| aggregate_950.bench_reduce3.Argmin.time_aggregate | aggregate_950.bench_reduce3.Argmin | 0.013867871020920575 | s | 越小越好 |
| aggregate_950.bench_reduce3.Max.time_aggregate | aggregate_950.bench_reduce3.Max | 0.004262375005055219 | s | 越小越好 |
| aggregate_950.bench_reduce3.Min.time_aggregate | aggregate_950.bench_reduce3.Min | 0.007454013975802809 | s | 越小越好 |
| aggregate_950.bench_reduce3.Prod.time_aggregate | aggregate_950.bench_reduce3.Prod | 0.005219882004894316 | s | 越小越好 |
| aggregate_950.bench_reduce3.Var.time_aggregate | aggregate_950.bench_reduce3.Var | 0.005908478982746601 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Abs.time_aggregate | aggregate_950.bench_ufunc3.Abs | 0.1068114530062303 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Add.time_aggregate | aggregate_950.bench_ufunc3.Add | 0.02251670102123171 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Bitwise.time_aggregate | aggregate_950.bench_ufunc3.Bitwise | 0.0704635709989816 | s | 越小越好 |
| aggregate_950.bench_ufunc3.BitwiseCount.time_aggregate | aggregate_950.bench_ufunc3.BitwiseCount | 2.8690032195299864e-05 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Broadcast.time_aggregate | aggregate_950.bench_ufunc3.Broadcast | 0.006015928986016661 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Cbrt.time_aggregate | aggregate_950.bench_ufunc3.Cbrt | 0.4164251089678146 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Ceil.time_aggregate | aggregate_950.bench_ufunc3.Ceil | 0.061952082032803446 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Comparison.time_aggregate | aggregate_950.bench_ufunc3.Comparison | 0.05727350799134001 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Deg.time_aggregate | aggregate_950.bench_ufunc3.Deg | 0.11407826701179147 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Exp2.time_aggregate | aggregate_950.bench_ufunc3.Exp2 | 0.10328092495910823 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Floor.time_aggregate | aggregate_950.bench_ufunc3.Floor | 0.061998881050385535 | s | 越小越好 |
| aggregate_950.bench_ufunc3.FloorDivide.time_aggregate | aggregate_950.bench_ufunc3.FloorDivide | 0.03262287500547245 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Fmax.time_aggregate | aggregate_950.bench_ufunc3.Fmax | 0.14834029600024223 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Fmin.time_aggregate | aggregate_950.bench_ufunc3.Fmin | 0.14833809598349035 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Getitem.time_aggregate | aggregate_950.bench_ufunc3.Getitem | 0.003325957979541272 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Invert.time_aggregate | aggregate_950.bench_ufunc3.Invert | 1.4089979231357574e-05 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Is.time_aggregate | aggregate_950.bench_ufunc3.Is | 0.004286835028324276 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Log2.time_aggregate | aggregate_950.bench_ufunc3.Log2 | 0.1401542950188741 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Logical.time_aggregate | aggregate_950.bench_ufunc3.Logical | 0.08837446803227067 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Minimum.time_aggregate | aggregate_950.bench_ufunc3.Minimum | 0.2428067119908519 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Mul.time_aggregate | aggregate_950.bench_ufunc3.Mul | 0.022801699000410736 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Neg.time_aggregate | aggregate_950.bench_ufunc3.Neg | 0.031397579004988074 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Pos.time_aggregate | aggregate_950.bench_ufunc3.Pos | 0.0296833660104312 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Rad.time_aggregate | aggregate_950.bench_ufunc3.Rad | 0.11376029899111018 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Reciprocal.time_aggregate | aggregate_950.bench_ufunc3.Reciprocal | 0.05797415494453162 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Rint.time_aggregate | aggregate_950.bench_ufunc3.Rint | 0.061794201959855855 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Setitem.time_aggregate | aggregate_950.bench_ufunc3.Setitem | 0.002085843007080257 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Shift.time_aggregate | aggregate_950.bench_ufunc3.Shift | 0.06488497095415369 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Sub.time_aggregate | aggregate_950.bench_ufunc3.Sub | 0.0227195990155451 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Truediv.time_aggregate | aggregate_950.bench_ufunc3.Truediv | 0.004962252045515925 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Trunc.time_aggregate | aggregate_950.bench_ufunc3.Trunc | 0.061878381005954 | s | 越小越好 |
| aggregate_950.bench_ufunc_strides3.Maximum.time_aggregate | aggregate_950.bench_ufunc_strides3.Maximum | 0.24550459295278415 | s | 越小越好 |
| aggregate_950.bench_ufunc_strides3.OnesLike.time_aggregate | aggregate_950.bench_ufunc_strides3.OnesLike | 0.04670413496205583 | s | 越小越好 |
| bench_ufunc.Broadcast.time_broadcast | bench_ufunc.Broadcast | 0.006052347947843373 | s | 越小越好 |


### x86_64 · base 变体

- 运行：`42485778506-1`（结果目录时间 2026-11-08 22:42:12 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42485778506（attempt 1）
- 版本记录时间：`2026-11-08T13:43:02Z`
- 版本：请求 `2.4.3` / 实际 `2.4.3`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`x86_64`
- 构建变体：asv=0.6.4、commit=289c872fc2cc3a82a63a66b4c1a32e8ef6e80fb6、python=3.14.10、reps=5、suite_commit=95422b21eb5b43a2453e45b8531a3dd09c9b61ab、variant=base、warmups=1
- 环境：CPU AMD EPYC 9654 96-Core Processor；384 逻辑核；NUMA available: 8 nodes (0-7)；openEuler 24.03 (LTS-SP3)；内核 6.6.0
- 测试工具：asv 0.6.4、asv_bench 2.4.3、cpython 3.14.10、numpy_baseline 2.4.3
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/numpy/2.4.3/2026-11-08-22-42-12_42485778506-1/x86_64/normalized_result.json）

指标总数：1256 项（全部列出，无截断）

#### bench_reduce.AddReduce

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.AddReduce.time_axis_0 | 0.007102685980498791 | s | 越小越好 |
| bench_reduce.AddReduce.time_axis_1 | 0.0037864367477595806 | s | 越小越好 |

#### bench_reduce.AddReduceSeparate

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.AddReduceSeparate.time_reduce(0, 'float32') | 0.0001010592095553875 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(0, 'float64') | 0.00017734896391630173 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(0, 'int16') | 0.0002993578091263771 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(0, 'int32') | 0.000290747731924057 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(0, 'int64') | 0.00014248909428715706 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(1, 'float32') | 0.00016549881547689438 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(1, 'float64') | 0.0001725992187857628 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(1, 'int16') | 0.0003050980158150196 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(1, 'int32') | 0.0002958988770842552 | s | 越小越好 |
| bench_reduce.AddReduceSeparate.time_reduce(1, 'int64') | 0.00015405891463160515 | s | 越小越好 |

#### bench_reduce.AnyAll

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.AnyAll.time_all_fast | 1.0901130735874176e-06 | s | 越小越好 |
| bench_reduce.AnyAll.time_all_slow | 2.5602057576179504e-06 | s | 越小越好 |
| bench_reduce.AnyAll.time_any_fast | 1.0901130735874176e-06 | s | 越小越好 |
| bench_reduce.AnyAll.time_any_slow | 2.5900080800056458e-06 | s | 越小越好 |

#### bench_reduce.ArgMin

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.ArgMin.time_argmin(<class 'bool'>) | 2.920161932706833e-06 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.float32'>) | 1.4489982277154922e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.float64'>) | 2.800021320581436e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.int8'>) | 4.270114004611969e-06 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.int16'>) | 5.610287189483643e-06 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.int32'>) | 1.074979081749916e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.int64'>) | 1.890026032924652e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.uint8'>) | 4.169996827840805e-06 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.uint16'>) | 6.739981472492218e-06 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.uint32'>) | 1.0939780622720718e-05 | s | 越小越好 |
| bench_reduce.ArgMin.time_argmin(<class 'numpy.uint64'>) | 2.621905878186226e-05 | s | 越小越好 |

#### bench_reduce.FMinMax

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.FMinMax.time_max(<class 'numpy.float32'>) | 2.0400620996952057e-06 | s | 越小越好 |
| bench_reduce.FMinMax.time_min(<class 'numpy.float32'>) | 2.050306648015976e-06 | s | 越小越好 |
| bench_reduce.FMinMax.time_min(<class 'numpy.float64'>) | 2.919696271419525e-06 | s | 越小越好 |

#### bench_reduce.StatsReductions

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_reduce.StatsReductions.time_max('bool_') | 1.8598511815071106e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_max('float32') | 1.9399449229240417e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_max('uint64') | 2.0400620996952057e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_min('bool_') | 1.8598511815071106e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_min('float32') | 1.9399449229240417e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_min('float64') | 1.9497238099575043e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_min('int64') | 1.979060471057892e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_min('uint64') | 2.030283212661743e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_prod('bool_') | 2.219807356595993e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_prod('float32') | 2.0298175513744354e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_prod('float64') | 2.020038664340973e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_prod('int64') | 1.9599683582782745e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_prod('uint64') | 1.9902363419532776e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_var('bool_') | 9.369570761919022e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_var('float32') | 9.329989552497864e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_var('float64') | 9.319745004177094e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_var('int64') | 8.579809218645096e-06 | s | 越小越好 |
| bench_reduce.StatsReductions.time_var('uint64') | 8.780043572187424e-06 | s | 越小越好 |

#### bench_ufunc.CustomComparison

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.bool'>) | 2.0600855350494385e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.float32'>) | 5.290377885103226e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.float64'>) | 1.014024019241333e-05 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.int8'>) | 2.0400620996952057e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.int16'>) | 3.119930624961853e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.int32'>) | 5.059875547885895e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.int64'>) | 1.0249670594930649e-05 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.uint8'>) | 2.0796433091163635e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.uint16'>) | 3.039836883544922e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.uint32'>) | 5.660112947225571e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_binary(<class 'numpy.uint64'>) | 1.1430121958255768e-05 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.bool'>) | 2.1299347281455994e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.float32'>) | 3.769993782043457e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.float64'>) | 6.979797035455704e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.int8'>) | 2.8400681912899017e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.int16'>) | 2.8801150619983673e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.int32'>) | 4.169996827840805e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.int64'>) | 7.770024240016937e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.uint8'>) | 2.1597370505332947e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.uint16'>) | 2.869870513677597e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.uint32'>) | 4.6300701797008514e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar1(<class 'numpy.uint64'>) | 8.74977558851242e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.bool'>) | 2.800021320581436e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.float32'>) | 3.919936716556549e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.float64'>) | 6.750226020812988e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.int8'>) | 2.8102658689022064e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.int16'>) | 2.869870513677597e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.int32'>) | 4.4996850192546844e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.int64'>) | 7.909722626209259e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.uint8'>) | 2.2798776626586914e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.uint16'>) | 3.000255674123764e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.uint32'>) | 4.88990917801857e-06 | s | 越小越好 |
| bench_ufunc.CustomComparison.time_less_than_scalar2(<class 'numpy.uint64'>) | 8.929986506700516e-06 | s | 越小越好 |

#### bench_ufunc.CustomScalarFloorDivideInt

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int8'>, 8) | 1.850072294473648e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int8'>, 43) | 1.8402934074401855e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int8'>, -8) | 1.8803402781486511e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int8'>, -43) | 1.8398277461528778e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int16'>, 8) | 1.9599683582782745e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int16'>, 43) | 1.919921487569809e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int16'>, -8) | 1.9399449229240417e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int16'>, -43) | 1.9902363419532776e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int32'>, 8) | 3.070104867219925e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int32'>, 43) | 3.1301751732826233e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int32'>, -8) | 3.0598603188991547e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int32'>, -43) | 3.2102689146995544e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int64'>, 8) | 7.400289177894592e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int64'>, 43) | 7.419846951961517e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int64'>, -8) | 7.329974323511124e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.int64'>, -43) | 7.459893822669983e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.longlong'>, 8) | 7.359776645898819e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.longlong'>, 43) | 7.320195436477661e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.longlong'>, -8) | 7.400289177894592e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideInt.time_floor_divide_int(<class 'numpy.longlong'>, -43) | 7.4803829193115234e-06 | s | 越小越好 |

#### bench_ufunc.CustomScalarFloorDivideUInt

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint8'>, 8) | 1.3899989426136017e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint8'>, 43) | 1.419801265001297e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint16'>, 8) | 1.5003606677055359e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint16'>, 43) | 1.5096738934516907e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint32'>, 8) | 2.1900050342082977e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint32'>, 43) | 2.219807356595993e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint64'>, 8) | 4.319939762353897e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.uint64'>, 43) | 4.33996319770813e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.ulonglong'>, 8) | 4.359986633062363e-06 | s | 越小越好 |
| bench_ufunc.CustomScalarFloorDivideUInt.time_floor_divide_uint(<class 'numpy.ulonglong'>, 43) | 4.319939762353897e-06 | s | 越小越好 |

#### bench_ufunc.MethodsV0

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.MethodsV0.time_ndarray_meth('__abs__', 'float32') | 6.100162863731384e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__abs__', 'float64') | 6.398186087608337e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__abs__', 'int16') | 5.997717380523682e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__abs__', 'int32') | 6.100162863731384e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__abs__', 'int64') | 6.300397217273712e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__neg__', 'float32') | 6.202608346939087e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__neg__', 'float64') | 5.899928510189056e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__neg__', 'int16') | 5.699694156646729e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__neg__', 'int32') | 6.100162863731384e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__neg__', 'int64') | 6.002373993396759e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__pos__', 'float32') | 6.100162863731384e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__pos__', 'float64') | 6.402842700481415e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__pos__', 'int16') | 5.802139639854431e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__pos__', 'int32') | 5.997717380523682e-07 | s | 越小越好 |
| bench_ufunc.MethodsV0.time_ndarray_meth('__pos__', 'int64') | 6.300397217273712e-07 | s | 越小越好 |

#### bench_ufunc.MethodsV1

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.MethodsV1.time_ndarray_meth('__add__', 'float32') | 7.199123501777649e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__add__', 'float64') | 7.301568984985352e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__add__', 'int16') | 7.003545761108398e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__add__', 'int32') | 7.199123501777649e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__add__', 'int64') | 7.199123501777649e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__eq__', 'float32') | 6.998889148235321e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__eq__', 'float64') | 7.296912372112274e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__eq__', 'int16') | 6.798654794692993e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__eq__', 'int32') | 6.901100277900696e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__eq__', 'int64') | 6.998889148235321e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ge__', 'float32') | 7.199123501777649e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ge__', 'float64') | 7.101334631443024e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ge__', 'int16') | 7.199123501777649e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ge__', 'int32') | 6.901100277900696e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ge__', 'int64') | 7.101334631443024e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__gt__', 'float32') | 7.301568984985352e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__gt__', 'float64') | 7.101334631443024e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__gt__', 'int16') | 6.798654794692993e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__gt__', 'int32') | 7.203780114650726e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__gt__', 'int64') | 7.296912372112274e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__le__', 'float32') | 6.998889148235321e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__le__', 'float64') | 7.399357855319977e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__le__', 'int16') | 7.096678018569946e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__le__', 'int32') | 7.003545761108398e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__le__', 'int64') | 7.101334631443024e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__lt__', 'float32') | 7.199123501777649e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__lt__', 'float64') | 7.301568984985352e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__lt__', 'int16') | 7.101334631443024e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__lt__', 'int32') | 7.399357855319977e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__lt__', 'int64') | 7.199123501777649e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__mul__', 'float32') | 7.199123501777649e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__mul__', 'float64') | 7.101334631443024e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__mul__', 'int16') | 7.203780114650726e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__mul__', 'int32') | 7.199123501777649e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__mul__', 'int64') | 7.501803338527679e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ne__', 'float32') | 7.199123501777649e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ne__', 'float64') | 7.101334631443024e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ne__', 'int16') | 7.301568984985352e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ne__', 'int32') | 7.599592208862305e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__ne__', 'int64') | 7.688067853450775e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__sub__', 'float32') | 6.998889148235321e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__sub__', 'float64') | 7.199123501777649e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__sub__', 'int16') | 7.003545761108398e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__sub__', 'int32') | 7.096678018569946e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__sub__', 'int64') | 7.101334631443024e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__truediv__', 'float32') | 1.2703239917755127e-06 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__truediv__', 'float64') | 1.3299286365509033e-06 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__truediv__', 'int16') | 1.169741153717041e-06 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__truediv__', 'int32') | 1.1599622666835785e-06 | s | 越小越好 |
| bench_ufunc.MethodsV1.time_ndarray_meth('__truediv__', 'int64') | 1.2097880244255066e-06 | s | 越小越好 |

#### bench_ufunc.MethodsV1IntOnly

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__and__', 'int16') | 7.203780114650726e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__and__', 'int32') | 6.998889148235321e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__and__', 'int64') | 6.896443665027618e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__or__', 'int16') | 6.798654794692993e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__or__', 'int32') | 6.803311407566071e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__or__', 'int64') | 6.998889148235321e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__xor__', 'int16') | 7.301568984985352e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__xor__', 'int32') | 6.998889148235321e-07 | s | 越小越好 |
| bench_ufunc.MethodsV1IntOnly.time_ndarray_meth('__xor__', 'int64') | 6.901100277900696e-07 | s | 越小越好 |

#### bench_ufunc.NDArrayGetItem

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.NDArrayGetItem.time_methods_getitem(0, 'big') | 3.902241587638855e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem(0, 'small') | 4.00003045797348e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem((0, 0), 'big') | 4.2980536818504333e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem((0, 0), 'small') | 4.00003045797348e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem((-1, 0), 'big') | 3.702007234096527e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem((-1, 0), 'small') | 3.702007234096527e-07 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem([0, -1], 'big') | 1.700129359960556e-06 | s | 越小越好 |
| bench_ufunc.NDArrayGetItem.time_methods_getitem([0, -1], 'small') | 1.7099082469940186e-06 | s | 越小越好 |

#### bench_ufunc.NDArrayLRShifts

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'int8') | 1.1301599442958832e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'int16') | 1.2097880244255066e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'int32') | 1.269858330488205e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'int64') | 1.300126314163208e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'intp') | 1.2898817658424377e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'uint8') | 1.1799857020378113e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'uint16') | 1.2102536857128143e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'uint32') | 1.2703239917755127e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__lshift__', 'uint64') | 1.3397075235843658e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'int8') | 1.200009137392044e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'int16') | 1.2898817658424377e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'int32') | 1.2600794434547424e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'int64') | 1.3499520719051361e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'intp') | 1.3201497495174408e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'uint8') | 1.1599622666835785e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'uint16') | 1.2600794434547424e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'uint32') | 1.2400560081005096e-06 | s | 越小越好 |
| bench_ufunc.NDArrayLRShifts.time_ndarray_meth('__rshift__', 'uint64') | 1.3499520719051361e-06 | s | 越小越好 |

#### bench_ufunc.NDArraySetItem

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.NDArraySetItem.time_methods_setitem(0, 'big') | 7.101334631443024e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem(0, 'small') | 2.598389983177185e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem((0, 0), 'big') | 4.00003045797348e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem((0, 0), 'small') | 2.6030465960502625e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem((-1, 0), 'big') | 4.00003045797348e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem((-1, 0), 'small') | 2.9010698199272156e-07 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem([0, -1], 'big') | 2.100132405757904e-06 | s | 越小越好 |
| bench_ufunc.NDArraySetItem.time_methods_setitem([0, -1], 'small') | 2.798624336719513e-07 | s | 越小越好 |

#### bench_ufunc.UFunc

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc.UFunc.time_ufunc_types('absolute') | 4.1740015149116516e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('bitwise_and') | 1.4839228242635727e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('bitwise_count') | 2.2099819034337997e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('bitwise_not') | 9.378883987665176e-06 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('bitwise_or') | 1.4670193195343018e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('bitwise_xor') | 1.4769844710826874e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('cbrt') | 5.8508943766355515e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('ceil') | 7.468881085515022e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('deg2rad') | 0.00013277912512421608 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('degrees') | 0.0001336401328444481 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('equal') | 7.670978084206581e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('exp2') | 0.0009748437441885471 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('fabs') | 0.00016481894999742508 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('floor') | 7.54399225115776e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('floor_divide') | 0.0002566678449511528 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('fmax') | 0.0001005600206553936 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('fmin') | 0.00010202918201684952 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('greater') | 8.436013013124466e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('greater_equal') | 8.314009755849838e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('invert') | 9.200070053339005e-06 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('isfinite') | 5.34597784280777e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('isinf') | 5.288003012537956e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('isnan') | 5.058012902736664e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('isnat') | 2.0023435354232788e-07 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('left_shift') | 1.5120021998882294e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('less') | 8.29789787530899e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('less_equal') | 8.411984890699387e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('log2') | 0.0010964442044496536 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('logical_and') | 0.00012119906023144722 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('logical_not') | 6.906921043992043e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('logical_or') | 0.00010770978406071663 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('logical_xor') | 0.00012379931285977364 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('minimum') | 9.793974459171295e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('negative') | 6.558001041412354e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('positive') | 7.930910214781761e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('rad2deg') | 0.00013301894068717957 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('radians') | 0.0001333090476691723 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('reciprocal') | 0.00013506924733519554 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('right_shift') | 1.5190336853265762e-05 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('rint') | 0.00011503929272294044 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('true_divide') | 0.00015792902559041977 | s | 越小越好 |
| bench_ufunc.UFunc.time_ufunc_types('trunc') | 7.573002949357033e-05 | s | 越小越好 |

#### bench_ufunc_strides.BinaryFP

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 1, 'd') | 0.0002920478582382202 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 1, 'f') | 0.00013437867164611816 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 2, 'd') | 0.0005976958200335503 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 2, 'f') | 0.00045081693679094315 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 4, 'd') | 0.0013719219714403152 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 1, 4, 'f') | 0.00048240693286061287 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 1, 'd') | 0.0016318499110639095 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 1, 'f') | 0.00040475791320204735 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 2, 'd') | 0.002087697386741638 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 2, 'f') | 0.0008749938569962978 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 4, 'd') | 0.002319064922630787 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 1, 4, 4, 'f') | 0.0010548029094934464 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 1, 'd') | 0.00060291588306427 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 1, 'f') | 0.0003926381468772888 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 2, 'd') | 0.0012013120576739311 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 2, 'f') | 0.0008636447601020336 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 4, 'd') | 0.0016892491839826107 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 1, 4, 'f') | 0.000878515187650919 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 1, 'd') | 0.0019895178265869617 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 1, 'f') | 0.0007825451903045177 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 2, 'd') | 0.0023360359482467175 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 2, 'f') | 0.0012902719900012016 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 4, 'd') | 0.002513654064387083 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmax'>, 2, 4, 4, 'f') | 0.0014305212534964085 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 1, 'd') | 0.0002856277860701084 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 1, 'f') | 0.00013453885912895203 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 2, 'd') | 0.0005621267482638359 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 2, 'f') | 0.0004506469704210758 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 4, 'd') | 0.0013709720224142075 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 1, 4, 'f') | 0.00048469798639416695 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 1, 'd') | 0.0016490300185978413 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 1, 'f') | 0.0004182984121143818 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 2, 'd') | 0.002122987061738968 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 2, 'f') | 0.0009002252481877804 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 4, 'd') | 0.0023129358887672424 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 1, 4, 4, 'f') | 0.0010621137917041779 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 1, 'd') | 0.0006482256576418877 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 1, 'f') | 0.00040359795093536377 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 2, 'd') | 0.001205342821776867 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 2, 'f') | 0.0008634547702968121 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 4, 'd') | 0.0016511501744389534 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 1, 4, 'f') | 0.0008774637244641781 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 1, 'd') | 0.0019699479453265667 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 1, 'f') | 0.0007763649336993694 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 2, 'd') | 0.0023331749252974987 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 2, 'f') | 0.0012686722911894321 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 4, 'd') | 0.0025239940732717514 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'fmin'>, 2, 4, 4, 'f') | 0.0014599612914025784 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'd') | 0.0005686967633664608 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'f') | 0.0004468369297683239 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 1, 4, 'd') | 0.0013939808122813702 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 1, 4, 'f') | 0.0004808371886610985 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 1, 'd') | 0.0016156099736690521 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 1, 'f') | 0.0004087379202246666 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 2, 'd') | 0.002095567062497139 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 2, 'f') | 0.000933885108679533 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 4, 'd') | 0.002314794808626175 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 1, 4, 4, 'f') | 0.001063093077391386 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'd') | 0.0007115448825061321 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'f') | 0.000413358211517334 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'd') | 0.001226021908223629 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'f') | 0.0008620037697255611 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 4, 'd') | 0.001705000177025795 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 1, 4, 'f') | 0.0008831950835883617 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 1, 'd') | 0.002000608015805483 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 1, 'f') | 0.000776585191488266 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 2, 'd') | 0.0023811860010027885 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 2, 'f') | 0.0012799520045518875 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 4, 'd') | 0.0026739039458334446 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'maximum'>, 2, 4, 4, 'f') | 0.0014835209585726261 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'd') | 0.0002945377491414547 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'f') | 0.00013987859711050987 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'd') | 0.000578826293349266 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'f') | 0.00045241694897413254 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 4, 'd') | 0.00141157116740942 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 1, 4, 'f') | 0.0004784967750310898 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 1, 'd') | 0.0016154698096215725 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 1, 'f') | 0.00040539680048823357 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 2, 'd') | 0.002090528141707182 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 2, 'f') | 0.0008832649327814579 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 4, 'd') | 0.0022714859806001186 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 1, 4, 4, 'f') | 0.0010712342336773872 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'd') | 0.0007102862000465393 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'f') | 0.00042386725544929504 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'd') | 0.0012424029409885406 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'f') | 0.0008711647242307663 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 4, 'd') | 0.0016846098005771637 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 1, 4, 'f') | 0.0008765538223087788 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 1, 'd') | 0.002043277956545353 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 1, 'f') | 0.0007822453044354916 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 2, 'd') | 0.0023692757822573185 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 2, 'f') | 0.0012667528353631496 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 4, 'd') | 0.0025626239366829395 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary(<ufunc 'minimum'>, 2, 4, 4, 'f') | 0.0014824909158051014 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 1, 'd') | 0.0004905466921627522 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 1, 'f') | 0.0003678780049085617 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 2, 'd') | 0.0008493252098560333 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 2, 'f') | 0.0008391952142119408 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 4, 'd') | 0.001383940689265728 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 1, 4, 'f') | 0.0008414052426815033 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 1, 'd') | 0.0016711601056158543 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 1, 'f') | 0.000729304738342762 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 2, 'd') | 0.002163077238947153 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 2, 'f') | 0.0011955620720982552 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 4, 'd') | 0.0024338350631296635 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 1, 4, 4, 'f') | 0.00123654305934906 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 1, 'd') | 0.000486746896058321 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 1, 'f') | 0.00036810804158449173 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 2, 'd') | 0.0008471147157251835 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 2, 'f') | 0.0008380450308322906 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 4, 'd') | 0.001396232284605503 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 1, 4, 'f') | 0.0008400650694966316 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 1, 'd') | 0.0016910689882934093 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 1, 'f') | 0.0007287650369107723 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 2, 'd') | 0.002150577027350664 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 2, 'f') | 0.001191343180835247 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 4, 'd') | 0.0024555549025535583 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmax'>, 2, 4, 4, 'f') | 0.0012634419836103916 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 1, 'd') | 0.0004897173494100571 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 1, 'f') | 0.0003684479743242264 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 2, 'd') | 0.0008478150703012943 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 2, 'f') | 0.0008394941687583923 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 4, 'd') | 0.0013887220993638039 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 1, 4, 'f') | 0.0008410238660871983 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 1, 'd') | 0.0016736900433897972 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 1, 'f') | 0.0007286248728632927 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 2, 'd') | 0.002141767181456089 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 2, 'f') | 0.0011941730044782162 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 4, 'd') | 0.0024596350267529488 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 1, 4, 4, 'f') | 0.00123504176735878 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 1, 'd') | 0.0004894770681858063 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 1, 'f') | 0.00036871712654829025 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 2, 'd') | 0.0008451240137219429 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 2, 'f') | 0.0008386247791349888 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 4, 'd') | 0.001392832025885582 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 1, 4, 'f') | 0.0008424348197877407 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 1, 'd') | 0.0016600401140749454 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 1, 'f') | 0.0007276050746440887 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 2, 'd') | 0.0021439669653773308 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 2, 'f') | 0.0011919629760086536 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 4, 'd') | 0.002504854928702116 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'fmin'>, 2, 4, 4, 'f') | 0.001239921897649765 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 1, 2, 'd') | 0.0008647250942885876 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 1, 2, 'f') | 0.0008372548036277294 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 1, 4, 'd') | 0.001380720641463995 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 1, 4, 'f') | 0.0008385949768126011 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 1, 'd') | 0.0017373589798808098 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 1, 'f') | 0.0007483148947358131 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 2, 'd') | 0.002197297289967537 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 2, 'f') | 0.0012285229749977589 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 4, 'd') | 0.0024783750995993614 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 1, 4, 4, 'f') | 0.0012656822800636292 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 1, 'd') | 0.0006286459974944592 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 1, 'f') | 0.00039546703919768333 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 2, 'd') | 0.0008819242939352989 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 2, 'f') | 0.0008371151052415371 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 4, 'd') | 0.0014381008222699165 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 1, 4, 'f') | 0.0008383649401366711 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 1, 'd') | 0.0017243600450456142 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 1, 'f') | 0.000759664922952652 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 2, 'd') | 0.0021878271363675594 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 2, 'f') | 0.0012268428690731525 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 4, 'd') | 0.002524404786527157 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'maximum'>, 2, 4, 4, 'f') | 0.0012763720005750656 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 1, 'd') | 0.0006270860321819782 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 1, 'f') | 0.00039555784314870834 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 2, 'd') | 0.0008694948628544807 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 2, 'f') | 0.0008362950757145882 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 4, 'd') | 0.0013990923762321472 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 1, 4, 'f') | 0.0008384138345718384 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 1, 'd') | 0.0017169201746582985 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 1, 'f') | 0.0007496359758079052 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 2, 'd') | 0.0021952870301902294 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 2, 'f') | 0.0012147626839578152 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 4, 'd') | 0.002514745108783245 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 1, 4, 4, 'f') | 0.0012656222097575665 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 1, 'd') | 0.0006272359751164913 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 1, 'f') | 0.00039700698107481003 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 2, 'd') | 0.0008668247610330582 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 2, 'f') | 0.0008382750675082207 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 4, 'd') | 0.0014148210175335407 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 1, 4, 'f') | 0.0008404147811233997 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 1, 'd') | 0.0017618290148675442 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 1, 'f') | 0.0007501058280467987 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 2, 'd') | 0.0022011571563780308 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 2, 'f') | 0.001219733152538538 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 4, 'd') | 0.0024799248203635216 | s | 越小越好 |
| bench_ufunc_strides.BinaryFP.time_binary_scalar_in0(<ufunc 'minimum'>, 2, 4, 4, 'f') | 0.0012679621577262878 | s | 越小越好 |

#### bench_ufunc_strides.BinaryInt

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'B') | 4.268903285264969e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'b') | 4.2910221964120865e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'H') | 4.317937418818474e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'h') | 4.241010174155235e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'I') | 3.3460091799497604e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'i') | 3.3659860491752625e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'L') | 4.1190069168806076e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'l') | 4.129018634557724e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'Q') | 4.245992749929428e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 1, 2, 'q') | 4.090974107384682e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'B') | 4.2499974370002747e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'b') | 4.290882498025894e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'H') | 4.117004573345184e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'h') | 4.165014252066612e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'I') | 3.3488962799310684e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'i') | 3.342004492878914e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'L') | 4.188995808362961e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'l') | 4.2248982936143875e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'Q') | 4.184897989034653e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 1, 'q') | 4.2140018194913864e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'B') | 4.2990315705537796e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'b') | 4.301872104406357e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'H') | 4.2100436985492706e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'h') | 4.2419880628585815e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'I') | 3.647897392511368e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'i') | 3.599002957344055e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'L') | 4.930002614855766e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'l') | 4.9180351197719574e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'Q') | 4.931958392262459e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 1, 2, 2, 'q') | 4.914868623018265e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'B') | 4.251999780535698e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'b') | 4.298985004425049e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'H') | 4.114024341106415e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'h') | 4.17390838265419e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'I') | 3.382004797458649e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'i') | 3.418978303670883e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'L') | 4.1599851101636887e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'l') | 4.237005487084389e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'Q') | 4.150019958615303e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 1, 'q') | 4.2010098695755005e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'B') | 4.2689964175224304e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'b') | 4.329020157456398e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'H') | 4.218006506562233e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'h') | 4.210928454995155e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'I') | 3.639981150627136e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'i') | 3.630993887782097e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'L') | 4.9029942601919174e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'l') | 4.938989877700806e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'Q') | 4.92301769554615e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 1, 2, 'q') | 4.913005977869034e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'B') | 4.3040141463279724e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'b') | 4.329998046159744e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'H') | 4.150019958615303e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'h') | 4.1389837861061096e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'I') | 3.5929959267377853e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'i') | 3.5999808460474014e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'L') | 5.092984065413475e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'l') | 4.8998743295669556e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'Q') | 4.927022382616997e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 1, 'q') | 4.905974492430687e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'B') | 4.287995398044586e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'b') | 4.3289270251989365e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'H') | 4.366040229797363e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'h') | 4.400033503770828e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'I') | 3.603985533118248e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'i') | 3.663916140794754e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'L') | 5.829986184835434e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'l') | 5.8209989219903946e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'Q') | 5.894014611840248e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'maximum'>, 2, 2, 2, 'q') | 5.825003609061241e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'B') | 4.480127245187759e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'b') | 4.569999873638153e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'H') | 8.23894515633583e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'h') | 8.150003850460052e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'I') | 1.6650184988975525e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'i') | 1.621013507246971e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'L') | 2.92300246655941e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'l') | 2.9330141842365265e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'Q') | 2.9259826987981796e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 1, 'q') | 2.935994416475296e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'B') | 4.2640138417482376e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'b') | 4.292000085115433e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'H') | 4.218006506562233e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'h') | 4.230998456478119e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'I') | 3.3400021493434906e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'i') | 3.3908989280462265e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'L') | 4.121987149119377e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'l') | 4.1750259697437286e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'Q') | 4.122033715248108e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 1, 2, 'q') | 4.101032391190529e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'B') | 4.254002124071121e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'b') | 4.308996722102165e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'H') | 4.10890206694603e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'h') | 4.14801761507988e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'I') | 3.520911559462547e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'i') | 3.400025889277458e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'L') | 4.220008850097656e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'l') | 4.366878420114517e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'Q') | 4.202965646982193e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 1, 'q') | 4.1919760406017303e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'B') | 4.2829662561416626e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'b') | 4.303036257624626e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'H') | 4.2350031435489655e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'h') | 4.2289961129426956e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'I') | 3.728969022631645e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'i') | 3.550993278622627e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'L') | 4.932982847094536e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'l') | 4.914030432701111e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'Q') | 4.9170106649398804e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 1, 2, 2, 'q') | 4.9179885536432266e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'B') | 4.2658764868974686e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'b') | 4.2879022657871246e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'H') | 4.1180290281772614e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'h') | 4.115886986255646e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'I') | 3.466010093688965e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'i') | 3.542006015777588e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'L') | 4.344014450907707e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'l') | 4.165899008512497e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'Q') | 4.294980317354202e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 1, 'q') | 4.202965646982193e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'B') | 4.291906952857971e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'b') | 4.335865378379822e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'H') | 4.205899313092232e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'h') | 4.24189493060112e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'I') | 3.6079902201890945e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'i') | 3.805896267294884e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'L') | 4.936009645462036e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'l') | 4.9180351197719574e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'Q') | 4.927022382616997e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 1, 2, 'q') | 4.921993240714073e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'B') | 4.274025559425354e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'b') | 4.346994683146477e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'H') | 4.2858999222517014e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'h') | 4.1789840906858444e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'I') | 3.5068951547145844e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'i') | 3.6230310797691345e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'L') | 4.952913150191307e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'l') | 4.942016676068306e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'Q') | 4.9190130084753036e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 1, 'q') | 4.937034100294113e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'B') | 4.2759813368320465e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'b') | 4.317006096243858e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'H') | 4.383036866784096e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'h') | 4.359893500804901e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'I') | 3.624986857175827e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'i') | 3.6349985748529434e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'L') | 5.8480072766542435e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'l') | 5.882931873202324e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'Q') | 5.824025720357895e-05 | s | 越小越好 |
| bench_ufunc_strides.BinaryInt.time_binary(<ufunc 'minimum'>, 2, 2, 2, 'q') | 5.8459118008613586e-05 | s | 越小越好 |

#### bench_ufunc_strides.BinaryIntContig

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'B') | 9.103678166866302e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'b') | 9.397044777870178e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'H') | 1.1599622666835785e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'h') | 1.2097880244255066e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'I') | 1.700129359960556e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'i') | 1.6898848116397858e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'L') | 2.770218998193741e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'l') | 2.769753336906433e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'Q') | 2.7799978852272034e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'add'>, 1, 1, 1, 'q') | 2.7902424335479736e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'B') | 9.299255907535553e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'b') | 9.099021553993225e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'H') | 1.200009137392044e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'h') | 1.1902302503585815e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'I') | 1.7201527953147888e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'i') | 1.6996636986732483e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'L') | 2.7599744498729706e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'l') | 2.8298236429691315e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'Q') | 2.7599744498729706e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_and'>, 1, 1, 1, 'q') | 2.800021320581436e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'B') | 9.201467037200928e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'b') | 9.401701390743256e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'H') | 1.169741153717041e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'h') | 1.1599622666835785e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'I') | 1.700129359960556e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'i') | 1.7299316823482513e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'L') | 2.7497299015522003e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'l') | 2.7599744498729706e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'Q') | 2.8102658689022064e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_or'>, 1, 1, 1, 'q') | 2.819579094648361e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'B') | 9.299255907535553e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'b') | 9.401701390743256e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'H') | 1.1599622666835785e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'h') | 1.1799857020378113e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'I') | 1.7201527953147888e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'i') | 1.7299316823482513e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'L') | 2.8400681912899017e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'l') | 2.750195562839508e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'Q') | 2.739951014518738e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'bitwise_xor'>, 1, 1, 1, 'q') | 2.7902424335479736e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'B') | 1.8598511815071106e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'b') | 1.8300488591194153e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'H') | 1.6102567315101624e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'h') | 1.5296973288059235e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'I') | 1.819804310798645e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'i') | 1.769978553056717e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'L') | 2.9797665774822235e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'l') | 3.0100345611572266e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'Q') | 3.050081431865692e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'left_shift'>, 1, 1, 1, 'q') | 3.0403025448322296e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'B') | 9.201467037200928e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'b') | 9.601935744285583e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'H') | 1.1399388313293457e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'h') | 1.1399388313293457e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'I') | 1.6600824892520905e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'i') | 1.6498379409313202e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'L') | 3.039836883544922e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'l') | 2.969987690448761e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'Q') | 2.9802322387695312e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_and'>, 1, 1, 1, 'q') | 2.939719706773758e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'B') | 9.997747838497162e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'b') | 9.797513484954834e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'H') | 1.1599622666835785e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'h') | 1.1599622666835785e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'I') | 1.4798715710639954e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'i') | 1.519918441772461e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'L') | 2.5103799998760223e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'l') | 2.469867467880249e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'Q') | 2.419576048851013e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_or'>, 1, 1, 1, 'q') | 2.4102628231048584e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'B') | 9.499490261077881e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'b') | 9.499490261077881e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'H') | 1.1702068150043488e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'h') | 1.150183379650116e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'I') | 1.5902332961559296e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'i') | 1.6400590538978577e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'L') | 2.949964255094528e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'l') | 2.9802322387695312e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'Q') | 2.9997900128364563e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'logical_xor'>, 1, 1, 1, 'q') | 2.9597431421279907e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'B') | 9.299255907535553e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'b') | 9.499490261077881e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'H') | 1.1799857020378113e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'h') | 1.2796372175216675e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'I') | 1.7201527953147888e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'i') | 1.6898848116397858e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'L') | 3.0100345611572266e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'l') | 3.0603259801864624e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'Q') | 3.0798837542533875e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'multiply'>, 1, 1, 1, 'q') | 3.119930624961853e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'B') | 1.8402934074401855e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'b') | 1.8700957298278809e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'H') | 1.519918441772461e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'h') | 1.6796402633190155e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'I') | 1.769978553056717e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'i') | 1.7900019884109497e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'L') | 2.9900111258029938e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'l') | 3.070104867219925e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'Q') | 3.0100345611572266e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'right_shift'>, 1, 1, 1, 'q') | 3.0403025448322296e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'B') | 9.099021553993225e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'b') | 9.103678166866302e-07 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'H') | 1.200009137392044e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'h') | 1.2796372175216675e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'I') | 1.6898848116397858e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'i') | 1.7099082469940186e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'L') | 2.7799978852272034e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'l') | 2.8098002076148987e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'Q') | 2.9099173843860626e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary(<ufunc 'subtract'>, 1, 1, 1, 'q') | 2.7902424335479736e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'B') | 1.319684088230133e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'b') | 1.3401731848716736e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'H') | 1.5301629900932312e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'h') | 1.5497207641601562e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'I') | 1.8700957298278809e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'i') | 1.8901191651821136e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'L') | 2.6901252567768097e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'l') | 2.7101486921310425e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'Q') | 2.7203932404518127e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'add'>, 1, 1, 1, 'q') | 2.669636160135269e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'B') | 1.3099052011966705e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'b') | 1.3201497495174408e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'H') | 1.5101395547389984e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'h') | 1.519918441772461e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'I') | 1.950189471244812e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'i') | 1.919921487569809e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'L') | 2.670101821422577e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'l') | 2.6901252567768097e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'Q') | 2.6901252567768097e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_and'>, 1, 1, 1, 'q') | 2.6798807084560394e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'B') | 1.3499520719051361e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'b') | 1.400243490934372e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'H') | 1.5399418771266937e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'h') | 1.5101395547389984e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'I') | 1.919921487569809e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'i') | 1.950189471244812e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'L') | 2.650078386068344e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'l') | 2.650078386068344e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'Q') | 2.6598572731018066e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_or'>, 1, 1, 1, 'q') | 2.7096830308437347e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'B') | 1.5399418771266937e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'b') | 1.3299286365509033e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'H') | 1.5101395547389984e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'h') | 1.550186425447464e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'I') | 1.8803402781486511e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'i') | 1.9101426005363464e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'L') | 2.6901252567768097e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'l') | 2.6901252567768097e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'Q') | 2.6798807084560394e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'bitwise_xor'>, 1, 1, 1, 'q') | 2.6901252567768097e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'B') | 1.9799917936325073e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'b') | 1.9799917936325073e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'H') | 1.8202699720859528e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'h') | 1.8398277461528778e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'I') | 1.9599683582782745e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'i') | 1.9399449229240417e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'L') | 2.9401853680610657e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'l') | 2.8796494007110596e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'Q') | 2.9401853680610657e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'left_shift'>, 1, 1, 1, 'q') | 2.8801150619983673e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'B') | 1.3401731848716736e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'b') | 1.6498379409313202e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'H') | 1.4798715710639954e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'h') | 1.5101395547389984e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'I') | 1.8798746168613434e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'i') | 1.8998980522155762e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'L') | 2.9299408197402954e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'l') | 2.8600916266441345e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'Q') | 2.88989394903183e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_and'>, 1, 1, 1, 'q') | 2.8600916266441345e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'B') | 1.3401731848716736e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'b') | 1.3601966202259064e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'H') | 1.4700926840305328e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'h') | 1.4798715710639954e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'I') | 1.7499551177024841e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'i') | 1.7802231013774872e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'L') | 2.6999041438102722e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'l') | 2.639833837747574e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'Q') | 2.6598572731018066e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_or'>, 1, 1, 1, 'q') | 2.7096830308437347e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'B') | 1.3797543942928314e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'b') | 1.3201497495174408e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'H') | 1.5096738934516907e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'h') | 1.4896504580974579e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'I') | 1.8402934074401855e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'i') | 1.8402934074401855e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'L') | 2.8298236429691315e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'l') | 2.9099173843860626e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'Q') | 2.8298236429691315e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'logical_xor'>, 1, 1, 1, 'q') | 2.8801150619983673e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'B') | 1.3499520719051361e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'b') | 1.369975507259369e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'H') | 1.5399418771266937e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'h') | 1.5599653124809265e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'I') | 1.8798746168613434e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'i') | 1.950189471244812e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'L') | 2.8600916266441345e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'l') | 2.8498470783233643e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'Q') | 2.8102658689022064e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'multiply'>, 1, 1, 1, 'q') | 2.850312739610672e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'B') | 2.0097941160202026e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'b') | 2.0400620996952057e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'H') | 1.8398277461528778e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'h') | 1.8598511815071106e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'I') | 1.9101426005363464e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'i') | 2.020038664340973e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'L') | 2.8498470783233643e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'l') | 2.949964255094528e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'Q') | 2.869870513677597e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'right_shift'>, 1, 1, 1, 'q') | 3.019813448190689e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'B') | 1.369975507259369e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'b') | 1.3299286365509033e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'H') | 1.5189871191978455e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'h') | 1.5301629900932312e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'I') | 1.919921487569809e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'i') | 1.919921487569809e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'L') | 2.670101821422577e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'l') | 2.6598572731018066e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'Q') | 2.7599744498729706e-06 | s | 越小越好 |
| bench_ufunc_strides.BinaryIntContig.time_binary_scalar_in0(<ufunc 'subtract'>, 1, 1, 1, 'q') | 2.670101821422577e-06 | s | 越小越好 |

#### bench_ufunc_strides.UnaryFP

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 1, 'd') | 0.00027707871049642563 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 1, 'e') | 0.0005462169647216797 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 1, 'f') | 0.0002807183191180229 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 2, 'd') | 0.00028587784618139267 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 2, 'e') | 0.0005471264012157917 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 1, 2, 'f') | 0.0002809385769069195 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 1, 'd') | 0.00028126779943704605 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 1, 'e') | 0.0005471971817314625 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 1, 'f') | 0.0002719089388847351 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 2, 'd') | 0.00029257824644446373 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 2, 'e') | 0.000542796216905117 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc '_ones_like'>, 4, 2, 'f') | 0.0002797478809952736 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 1, 'd') | 0.0001809387467801571 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 1, 'e') | 4.578009247779846e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 1, 'f') | 8.186930790543556e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 2, 'd') | 0.0002783993259072304 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 2, 'e') | 0.00036658765748143196 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 1, 2, 'f') | 0.0002727680839598179 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 1, 'd') | 0.0007975148037075996 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 1, 'e') | 0.00036652805283665657 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 1, 'f') | 0.0002114987000823021 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 2, 'd') | 0.0010288744233548641 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 2, 'e') | 0.00036919768899679184 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'absolute'>, 4, 2, 'f') | 0.00027753785252571106 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 1, 'd') | 0.0010184338316321373 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 1, 'e') | 0.00034115836024284363 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 1, 'f') | 0.00033437786623835564 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 2, 'd') | 0.0013190717436373234 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 2, 'e') | 0.018770324997603893 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 1, 2, 'f') | 0.000641165766865015 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 1, 'd') | 0.002453115303069353 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 1, 'e') | 0.018783335108309984 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 1, 'f') | 0.0009261439554393291 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 2, 'd') | 0.0028911633417010307 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 2, 'e') | 0.01876490470021963 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'cbrt'>, 4, 2, 'f') | 0.0011747428216040134 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 1, 'd') | 0.00018330896273255348 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 1, 'e') | 0.0046270121820271015 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 1, 'f') | 8.461019024252892e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 2, 'd') | 0.0002943379804491997 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 2, 'e') | 0.004618771839886904 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 1, 2, 'f') | 0.00027230894193053246 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 1, 'd') | 0.0007998249493539333 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 1, 'e') | 0.0046294922940433025 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 1, 'f') | 0.00021118903532624245 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 2, 'd') | 0.0010490831919014454 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 2, 'e') | 0.004630882292985916 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'ceil'>, 4, 2, 'f') | 0.0002779681235551834 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 1, 'd') | 0.0013637109659612179 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 1, 'e') | 0.004871940240263939 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 1, 'f') | 0.0013611824251711369 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 2, 'd') | 0.00136207090690732 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 2, 'e') | 0.004877530038356781 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 1, 2, 'f') | 0.0013613421469926834 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 1, 'd') | 0.0014097122475504875 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 1, 'e') | 0.004868110176175833 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 1, 'f') | 0.001360171940177679 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 2, 'd') | 0.0014621210284531116 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 2, 'e') | 0.004864699672907591 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'deg2rad'>, 4, 2, 'f') | 0.0013619917444884777 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 1, 'd') | 0.001363131683319807 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 1, 'e') | 0.004620851017534733 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 1, 'f') | 0.0013614017516374588 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 2, 'd') | 0.001361371949315071 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 2, 'e') | 0.004619800951331854 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 1, 2, 'f') | 0.0013606022112071514 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 1, 'd') | 0.0014085010625422 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 1, 'e') | 0.0046211411245167255 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 1, 'f') | 0.0013630022294819355 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 2, 'd') | 0.0014703408814966679 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 2, 'e') | 0.004625512287020683 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'degrees'>, 4, 2, 'f') | 0.0013604611158370972 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 1, 'd') | 0.0007116449996829033 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 1, 'e') | 0.00019870931282639503 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 1, 'f') | 0.00025272928178310394 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 2, 'd') | 0.0009935637935996056 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 2, 'e') | 0.005440516863018274 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 1, 2, 'f') | 0.0005797473713755608 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 1, 'd') | 0.0020137480460107327 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 1, 'e') | 0.005439586937427521 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 1, 'f') | 0.0006696661002933979 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 2, 'd') | 0.0024160947650671005 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 2, 'e') | 0.0054436069913208485 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'exp2'>, 4, 2, 'f') | 0.0010224930010735989 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 1, 'd') | 0.0013633319176733494 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 1, 'e') | 0.004624051973223686 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 1, 'f') | 0.0013607917353510857 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 2, 'd') | 0.0021771062165498734 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 2, 'e') | 0.005435657221823931 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 1, 2, 'f') | 0.002174186985939741 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 1, 'd') | 0.002180656883865595 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 1, 'e') | 0.0046237618662416935 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 1, 'f') | 0.0013610310852527618 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 2, 'd') | 0.0021859370172023773 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 2, 'e') | 0.0046255020424723625 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'fabs'>, 4, 2, 'f') | 0.0013606310822069645 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 1, 'd') | 0.0001849588006734848 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 1, 'e') | 0.005436326842755079 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 1, 'f') | 8.478900417685509e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 2, 'd') | 0.0002785883843898773 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 2, 'e') | 0.00544017693027854 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 1, 2, 'f') | 0.0002731787972152233 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 1, 'd') | 0.0007989946752786636 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 1, 'e') | 0.005438916850835085 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 1, 'f') | 0.00021191919222474098 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 2, 'd') | 0.0010278141126036644 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 2, 'e') | 0.0054403068497776985 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'floor'>, 4, 2, 'f') | 0.00028165802359580994 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 1, 'd') | 0.0008916649967432022 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 1, 'e') | 0.00022904900833964348 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 1, 'f') | 0.0002629077062010765 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 2, 'd') | 0.001193671952933073 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 2, 'e') | 0.005716335028409958 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 1, 2, 'f') | 0.0005783159285783768 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 1, 'd') | 0.0022993851453065872 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 1, 'e') | 0.0057231648825109005 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 1, 'f') | 0.0007860050536692142 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 2, 'd') | 0.0027237338945269585 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 2, 'e') | 0.005715665407478809 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'log2'>, 4, 2, 'f') | 0.0010631443001329899 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 1, 'd') | 0.0005776570178568363 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 1, 'e') | 0.0013629919849336147 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 1, 'f') | 0.0006266660057008266 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 2, 'd') | 0.0006324560381472111 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 2, 'e') | 0.0013589318841695786 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 1, 2, 'f') | 0.0005884259007871151 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 1, 'd') | 0.0006660460494458675 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 1, 'e') | 0.0013628019951283932 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 1, 'f') | 0.0006316658109426498 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 2, 'd') | 0.0007113763131201267 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 2, 'e') | 0.0013605118729174137 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'logical_not'>, 4, 2, 'f') | 0.0005993973463773727 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 1, 'd') | 0.0001915888860821724 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 1, 'e') | 0.0005430672317743301 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 1, 'f') | 9.067915380001068e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 2, 'd') | 0.0005616070702672005 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 2, 'e') | 0.0005469769239425659 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 1, 2, 'f') | 0.0005601560696959496 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 1, 'd') | 0.0014479910023510456 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 1, 'e') | 0.0005439571104943752 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 1, 'f') | 0.00040122726932168007 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 2, 'd') | 0.0010838131420314312 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 2, 'e') | 0.0005447166040539742 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'negative'>, 4, 2, 'f') | 0.0004338780418038368 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 1, 'd') | 0.0002727080136537552 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 1, 'e') | 0.0005479371175169945 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 1, 'f') | 0.00027233874425292015 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 2, 'd') | 0.0002766689285635948 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 2, 'e') | 0.0005484367720782757 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 1, 2, 'f') | 0.00028313789516687393 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 1, 'd') | 0.0009532440453767776 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 1, 'e') | 0.0005434867925941944 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 1, 'f') | 0.00027988897636532784 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 2, 'd') | 0.0010540629737079144 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 2, 'e') | 0.0005479971878230572 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'positive'>, 4, 2, 'f') | 0.0002756579779088497 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 1, 'd') | 0.0013618809171020985 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 1, 'e') | 0.004626271314918995 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 1, 'f') | 0.0013593919575214386 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 2, 'd') | 0.001360301859676838 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 2, 'e') | 0.004621472209692001 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 1, 2, 'f') | 0.0013600615784525871 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 1, 'd') | 0.001409952063113451 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 1, 'e') | 0.0046212319284677505 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 1, 'f') | 0.0013596918433904648 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 2, 'd') | 0.0014621010050177574 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 2, 'e') | 0.004624502267688513 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rad2deg'>, 4, 2, 'f') | 0.0013619312085211277 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 1, 'd') | 0.0013652420602738857 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 1, 'e') | 0.004870350006967783 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 1, 'f') | 0.00136196194216609 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 2, 'd') | 0.0013617421500384808 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 2, 'e') | 0.004876701161265373 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 1, 2, 'f') | 0.0013620718382298946 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 1, 'd') | 0.001442180946469307 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 1, 'e') | 0.0048738201148808 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 1, 'f') | 0.0013710209168493748 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 2, 'd') | 0.0014597410336136818 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 2, 'e') | 0.004865890368819237 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'radians'>, 4, 2, 'f') | 0.0013620317913591862 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 1, 'd') | 0.0006775259971618652 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 1, 'e') | 0.0038097472861409187 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 1, 'f') | 0.00020711775869131088 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 2, 'd') | 0.0006535360589623451 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 2, 'e') | 0.0038083060644567013 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 1, 2, 'f') | 0.0002792077139019966 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 1, 'd') | 0.0008013350889086723 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 1, 'e') | 0.0038113868795335293 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 1, 'f') | 0.00021982938051223755 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 2, 'd') | 0.0010534138418734074 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 2, 'e') | 0.003811516799032688 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'reciprocal'>, 4, 2, 'f') | 0.00027724774554371834 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 1, 'd') | 0.000183038879185915 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 1, 'e') | 0.008711296133697033 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 1, 'f') | 8.292915299534798e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 2, 'd') | 0.0002835080958902836 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 2, 'e') | 0.00871804729104042 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 1, 2, 'f') | 0.00027345819398760796 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 1, 'd') | 0.0008223750628530979 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 1, 'e') | 0.008736676070839167 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 1, 'f') | 0.00021126912906765938 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 2, 'd') | 0.0010309242643415928 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 2, 'e') | 0.008723475970327854 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'rint'>, 4, 2, 'f') | 0.0002779979258775711 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 1, 'd') | 0.00019248900935053825 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 1, 'e') | 0.004622091073542833 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 1, 'f') | 8.511915802955627e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 2, 'd') | 0.00027892831712961197 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 2, 'e') | 0.005436696112155914 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 1, 2, 'f') | 0.0002727983519434929 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 1, 'd') | 0.0008039246313273907 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 1, 'e') | 0.005446017254143953 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 1, 'f') | 0.0002253190614283085 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 2, 'd') | 0.001039964146912098 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 2, 'e') | 0.004627722315490246 | s | 越小越好 |
| bench_ufunc_strides.UnaryFP.time_unary(<ufunc 'trunc'>, 4, 2, 'f') | 0.00027825916185975075 | s | 越小越好 |

#### bench_ufunc_strides.UnaryFPSpecial

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 1, 'd') | 0.0002819579094648361 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 1, 'e') | 0.0005420767702162266 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 1, 'f') | 0.0002719378098845482 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 2, 'd') | 0.0002837381325662136 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 2, 'e') | 0.0005423869006335735 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 1, 2, 'f') | 0.00028292788192629814 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 1, 'd') | 0.0002848678268492222 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 1, 'e') | 0.0005467860028147697 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 1, 'f') | 0.0002829991281032562 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 2, 'd') | 0.0002831290476024151 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 2, 'e') | 0.0005470570176839828 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc '_ones_like'>, 4, 2, 'f') | 0.00027880771085619926 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 1, 'd') | 0.00018431805074214935 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 1, 'e') | 4.5740045607089996e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 1, 'f') | 8.175894618034363e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 2, 'd') | 0.00027827778831124306 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 2, 'e') | 0.0003667478449642658 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 1, 2, 'f') | 0.0002728779800236225 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 1, 'd') | 0.0008049248717725277 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 1, 'e') | 0.0003669080324470997 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 1, 'f') | 0.00022171763703227043 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 2, 'd') | 0.001043303869664669 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 2, 'e') | 0.0003692083992063999 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'absolute'>, 4, 2, 'f') | 0.0002777981571853161 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 1, 'd') | 0.0010294131934642792 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 1, 'e') | 0.0003430279903113842 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 1, 'f') | 0.00033354759216308594 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 2, 'd') | 0.001322742085903883 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 2, 'e') | 0.01219026604667306 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 1, 2, 'f') | 0.0006410563364624977 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 1, 'd') | 0.0024510747753083706 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 1, 'e') | 0.012348983902484179 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 1, 'f') | 0.0009324550628662109 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 2, 'd') | 0.0029642716981470585 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 2, 'e') | 0.012247545178979635 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'cbrt'>, 4, 2, 'f') | 0.0011752629652619362 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 1, 'd') | 0.00018249917775392532 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 1, 'e') | 0.00522652780637145 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 1, 'f') | 9.150896221399307e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 2, 'd') | 0.000284567940980196 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 2, 'e') | 0.005228437948971987 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 1, 2, 'f') | 0.0002728779800236225 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 1, 'd') | 0.000816594809293747 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 1, 'e') | 0.005227548070251942 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 1, 'f') | 0.00021378882229328156 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 2, 'd') | 0.0010675536468625069 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 2, 'e') | 0.005229548085480928 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'ceil'>, 4, 2, 'f') | 0.0002855979837477207 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 1, 'd') | 0.0017220093868672848 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 1, 'e') | 0.017670131754130125 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 1, 'f') | 0.0017222389578819275 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 2, 'd') | 0.0017224391922354698 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 2, 'e') | 0.017685811035335064 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 1, 2, 'f') | 0.0017254301346838474 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 1, 'd') | 0.0017534904181957245 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 1, 'e') | 0.017692212015390396 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 1, 'f') | 0.0017235400155186653 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 2, 'd') | 0.001794768963009119 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 2, 'e') | 0.017709562089294195 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'deg2rad'>, 4, 2, 'f') | 0.0017272192053496838 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 1, 'd') | 0.0017259689047932625 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 1, 'e') | 0.017729192040860653 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 1, 'f') | 0.0017234589904546738 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 2, 'd') | 0.001648319885134697 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 2, 'e') | 0.01770257204771042 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 1, 2, 'f') | 0.0016665398143231869 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 1, 'd') | 0.001698940061032772 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 1, 'e') | 0.017702800687402487 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 1, 'f') | 0.0017013601027429104 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 2, 'd') | 0.001786768902093172 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 2, 'e') | 0.017696240916848183 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'degrees'>, 4, 2, 'f') | 0.0017372802831232548 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 1, 'd') | 0.0021008681505918503 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 1, 'e') | 0.0008758250623941422 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 1, 'f') | 0.0013917908072471619 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 2, 'd') | 0.0026636337861418724 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 2, 'e') | 0.0058716642670333385 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 1, 2, 'f') | 0.002229626290500164 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 1, 'd') | 0.004271893762052059 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 1, 'e') | 0.005919293034821749 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 1, 'f') | 0.002048347145318985 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 2, 'd') | 0.004162263590842485 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 2, 'e') | 0.005877053830772638 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'exp2'>, 4, 2, 'f') | 0.0026677041314542294 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 1, 'd') | 0.0013663619756698608 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 1, 'e') | 0.005274987779557705 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 1, 'f') | 0.0013621612451970577 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 2, 'd') | 0.0013605221174657345 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 2, 'e') | 0.005611935630440712 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 1, 2, 'f') | 0.0013615922071039677 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 1, 'd') | 0.0021852469071745872 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 1, 'e') | 0.005301377736032009 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 1, 'f') | 0.0021755769848823547 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 2, 'd') | 0.002191436942666769 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 2, 'e') | 0.005607375875115395 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'fabs'>, 4, 2, 'f') | 0.002180047333240509 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 1, 'd') | 0.00018065888434648514 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 1, 'e') | 0.0058232638984918594 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 1, 'f') | 8.202996104955673e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 2, 'd') | 0.00027762865647673607 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 2, 'e') | 0.005659355781972408 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 1, 2, 'f') | 0.0002728886902332306 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 1, 'd') | 0.0008114050142467022 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 1, 'e') | 0.005821714177727699 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 1, 'f') | 0.0002109389752149582 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 2, 'd') | 0.0010419031605124474 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 2, 'e') | 0.005499326158314943 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'floor'>, 4, 2, 'f') | 0.0002775588072836399 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 1, 'd') | 0.0022468166425824165 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 1, 'e') | 0.0013234317302703857 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 1, 'f') | 0.001311042346060276 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 2, 'd') | 0.002591694239526987 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 2, 'e') | 0.006367910653352737 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 1, 2, 'f') | 0.0013571321032941341 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 1, 'd') | 0.0038057370111346245 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 1, 'e') | 0.0063097719103097916 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 1, 'f') | 0.0017052702605724335 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 2, 'd') | 0.004153415095061064 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 2, 'e') | 0.006316320970654488 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'log2'>, 4, 2, 'f') | 0.001979548018425703 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 1, 'd') | 0.0016717100515961647 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 1, 'e') | 0.017706402111798525 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 1, 'f') | 0.0016647200100123882 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 2, 'd') | 0.001650140155106783 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 2, 'e') | 0.01770096179097891 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 1, 2, 'f') | 0.0016689100302755833 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 1, 'd') | 0.001747718546539545 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 1, 'e') | 0.017705552279949188 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 1, 'f') | 0.0016839602030813694 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 2, 'd') | 0.0017289998941123486 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 2, 'e') | 0.017698312178254128 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rad2deg'>, 4, 2, 'f') | 0.0016652001067996025 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 1, 'd') | 0.0016748500056564808 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 1, 'e') | 0.01769652171060443 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 1, 'f') | 0.0016723903827369213 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 2, 'd') | 0.0015666498802602291 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 2, 'e') | 0.01769187208265066 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 1, 2, 'f') | 0.0016752197407186031 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 1, 'd') | 0.0017201690934598446 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 1, 'e') | 0.01769473124295473 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 1, 'f') | 0.0016864989884197712 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 2, 'd') | 0.0017354488372802734 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 2, 'e') | 0.01769187208265066 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'radians'>, 4, 2, 'f') | 0.0016837702132761478 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 1, 'd') | 0.0018600593321025372 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 1, 'e') | 0.01709386520087719 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 1, 'f') | 0.0006339163519442081 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 2, 'd') | 0.0020240582525730133 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 2, 'e') | 0.017135105095803738 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 1, 2, 'f') | 0.0008705551736056805 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 1, 'd') | 0.0019247783347964287 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 1, 'e') | 0.017199045047163963 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 1, 'f') | 0.0007193759083747864 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 2, 'd') | 0.002139326650649309 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 2, 'e') | 0.017126545310020447 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'reciprocal'>, 4, 2, 'f') | 0.0010417629964649677 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 1, 'd') | 0.00018216902390122414 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 1, 'e') | 0.006075533106923103 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 1, 'f') | 8.17389227449894e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 2, 'd') | 0.0002928576432168484 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 2, 'e') | 0.006060831714421511 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 1, 2, 'f') | 0.0002726181410253048 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 1, 'd') | 0.0007873950526118279 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 1, 'e') | 0.006395981181412935 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 1, 'f') | 0.00021611899137496948 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 2, 'd') | 0.0010403040796518326 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 2, 'e') | 0.006111042574048042 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'rint'>, 4, 2, 'f') | 0.0002789590507745743 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 1, 'd') | 0.00018082931637763977 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 1, 'e') | 0.005325156729668379 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 1, 'f') | 8.171005174517632e-05 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 2, 'd') | 0.00027919793501496315 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 2, 'e') | 0.005335547029972076 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 1, 2, 'f') | 0.00027262838557362556 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 1, 'd') | 0.0007855049334466457 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 1, 'e') | 0.0054992372170090675 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 1, 'f') | 0.00022026896476745605 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 2, 'd') | 0.0010374132543802261 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 2, 'e') | 0.005667455028742552 | s | 越小越好 |
| bench_ufunc_strides.UnaryFPSpecial.time_unary(<ufunc 'trunc'>, 4, 2, 'f') | 0.0002927379682660103 | s | 越小越好 |

#### 分组单项指标

| 指标 | 分组 | 数值 | 单位 | 优化方向 |
|---|---|---|---|---|
| aggregate_950.bench_reduce3.AddReduce.time_aggregate | aggregate_950.bench_reduce3.AddReduce | 0.021331059280782938 | s | 越小越好 |
| aggregate_950.bench_reduce3.AnyAll.time_aggregate | aggregate_950.bench_reduce3.AnyAll | 0.0030236910097301006 | s | 越小越好 |
| aggregate_950.bench_reduce3.Argmin.time_aggregate | aggregate_950.bench_reduce3.Argmin | 0.004872680176049471 | s | 越小越好 |
| aggregate_950.bench_reduce3.Max.time_aggregate | aggregate_950.bench_reduce3.Max | 0.003285279031842947 | s | 越小越好 |
| aggregate_950.bench_reduce3.Min.time_aggregate | aggregate_950.bench_reduce3.Min | 0.005758164916187525 | s | 越小越好 |
| aggregate_950.bench_reduce3.Prod.time_aggregate | aggregate_950.bench_reduce3.Prod | 0.003984146285802126 | s | 越小越好 |
| aggregate_950.bench_reduce3.Var.time_aggregate | aggregate_950.bench_reduce3.Var | 0.004918590188026428 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Abs.time_aggregate | aggregate_950.bench_ufunc3.Abs | 0.11064379196614027 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Add.time_aggregate | aggregate_950.bench_ufunc3.Add | 0.01749900309368968 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Bitwise.time_aggregate | aggregate_950.bench_ufunc3.Bitwise | 0.05386797012761235 | s | 越小越好 |
| aggregate_950.bench_ufunc3.BitwiseCount.time_aggregate | aggregate_950.bench_ufunc3.BitwiseCount | 2.253009006381035e-05 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Broadcast.time_aggregate | aggregate_950.bench_ufunc3.Broadcast | 0.006015223916620016 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Cbrt.time_aggregate | aggregate_950.bench_ufunc3.Cbrt | 0.12335429480299354 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Ceil.time_aggregate | aggregate_950.bench_ufunc3.Ceil | 0.06311255367472768 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Comparison.time_aggregate | aggregate_950.bench_ufunc3.Comparison | 0.042119752150028944 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Deg.time_aggregate | aggregate_950.bench_ufunc3.Deg | 0.2669428652152419 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Exp2.time_aggregate | aggregate_950.bench_ufunc3.Exp2 | 0.07494405098259449 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Floor.time_aggregate | aggregate_950.bench_ufunc3.Floor | 0.06629311433061957 | s | 越小越好 |
| aggregate_950.bench_ufunc3.FloorDivide.time_aggregate | aggregate_950.bench_ufunc3.FloorDivide | 0.013037760276347399 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Fmax.time_aggregate | aggregate_950.bench_ufunc3.Fmax | 0.15861097862944007 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Fmin.time_aggregate | aggregate_950.bench_ufunc3.Fmin | 0.1582345711067319 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Getitem.time_aggregate | aggregate_950.bench_ufunc3.Getitem | 0.002681152895092964 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Invert.time_aggregate | aggregate_950.bench_ufunc3.Invert | 9.609851986169815e-06 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Is.time_aggregate | aggregate_950.bench_ufunc3.Is | 0.0031192810274660587 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Log2.time_aggregate | aggregate_950.bench_ufunc3.Log2 | 0.0769563177600503 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Logical.time_aggregate | aggregate_950.bench_ufunc3.Logical | 0.06007406208664179 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Minimum.time_aggregate | aggregate_950.bench_ufunc3.Minimum | 0.20843535289168358 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Mul.time_aggregate | aggregate_950.bench_ufunc3.Mul | 0.015372176188975573 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Neg.time_aggregate | aggregate_950.bench_ufunc3.Neg | 0.027809590101242065 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Pos.time_aggregate | aggregate_950.bench_ufunc3.Pos | 0.024308381136506796 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Rad.time_aggregate | aggregate_950.bench_ufunc3.Rad | 0.26270728139206767 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Reciprocal.time_aggregate | aggregate_950.bench_ufunc3.Reciprocal | 0.1283928332850337 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Rint.time_aggregate | aggregate_950.bench_ufunc3.Rint | 0.0833625397644937 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Setitem.time_aggregate | aggregate_950.bench_ufunc3.Setitem | 0.001645709853619337 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Shift.time_aggregate | aggregate_950.bench_ufunc3.Shift | 0.042294621001929045 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Sub.time_aggregate | aggregate_950.bench_ufunc3.Sub | 0.017575721722096205 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Truediv.time_aggregate | aggregate_950.bench_ufunc3.Truediv | 0.0041199647821486 | s | 越小越好 |
| aggregate_950.bench_ufunc3.Trunc.time_aggregate | aggregate_950.bench_ufunc3.Trunc | 0.0651991106569767 | s | 越小越好 |
| aggregate_950.bench_ufunc_strides3.Maximum.time_aggregate | aggregate_950.bench_ufunc_strides3.Maximum | 0.2296150028705597 | s | 越小越好 |
| aggregate_950.bench_ufunc_strides3.OnesLike.time_aggregate | aggregate_950.bench_ufunc_strides3.OnesLike | 0.049395367968827486 | s | 越小越好 |
| bench_ufunc.Broadcast.time_broadcast | bench_ufunc.Broadcast | 0.006169261876493692 | s | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->
