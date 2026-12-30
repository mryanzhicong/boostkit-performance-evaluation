# bcrypt 6.0.0 performance case

This case measures the **pinned node.bcrypt.js 6.0.0** native module with the
representative load from its release manual: cost=10 hashing and comparison of a
fixed password, executed single threaded in fresh Node.js processes.  The
asynchronous API and a cost=12 hashing scenario extend the same load so the API
path and the work-factor scaling are covered.

## 1. Pinned inputs

| Item | Pinned value | Verification |
| --- | --- | --- |
| bcrypt | `6.0.0` (npm release tarball) | `tarball sha256 3b2478cd鈥5ae20`; `package.json`, `bcrypt.js`, `binding.gyp` hash-pinned; version re-read before the measurement |
| Node.js | `v22.23.4` (official archive) | x86_64 `1805bcd3鈥?7e9ce`, aarch64 `6287aa46鈥2f4b`; `node --version` checked at build/start |
| Native module | prebuilt N-API binary shipped in the release | linux-x64 `prebuilds/linux-x64/bcrypt.glibc.node` `d6406498鈥b5e3`, linux-arm64 `prebuilds/linux-arm64/bcrypt.glibc.node` `68f3cf61鈥cc52` |
| Dependencies | `node-addon-api 8.9.2`, `node-gyp-build 4.8.4` | vendored `bcrypt-node_modules-6.0.0.tar.gz` `ac85950f鈥?49329`, every version re-read at build/start |
| Password | fixed literal `BoostKit-bcrypt-benchmark-2026` | defined in `fixtures/scenarios.json` and copied into `parameters` |
| Salt | generated once per sample, **before** the timed window | recorded as `salt_seconds` in every sample, never inside the timing |
| Samples | 1 warm-up + `PERF_REPS` samples (default 5) | one isolated Node.js process per sample |
| Network during measurement | offline (proxies point at `127.0.0.1:9`) | exported by the test stage |

The release ships prebuilt N-API binaries for both target architectures, so no
compilation and no `node-gyp` toolchain download happens during the build.  The
build stage verifies that the binary for the target architecture loads, hashes
and compares correctly; the prebuilt-binary hash is pinned per architecture.

## 2. Offline layout

```
/home/runner/software/bcrypt/
鈹溾攢鈹€ node-v22.23.4-linux-x64.tar.xz     # sha256 1805bcd3鈥?7e9ce
鈹斺攢鈹€ node-v22.23.4-linux-arm64.tar.xz   # sha256 6287aa46鈥2f4b
```

`PERF_BCRYPT_OFFLINE_DIR` overrides the directory.  The bcrypt tarball and the
dependency tree are shipped inside the case (`fixtures/`), so the build stage
never needs the npm registry; only a missing Node.js archive falls back to the
Huawei Cloud and npmmirror node distributions (each must match the pinned
SHA-256; a build returns 30 when every URL failed).

## 3. Scenarios

| Scenario | Operation | API | Cost | Operations per sample | Timeout |
| --- | --- | --- | --- | --- | --- |
| `hash_sync_cost10` | hash | synchronous | 10 | 10 | 180 s |
| `hash_async_cost10` | hash | asynchronous (callback) | 10 | 10 | 180 s |
| `compare_sync_cost10` | compare | synchronous | 10 | 10 | 180 s |
| `compare_async_cost10` | compare | asynchronous (callback) | 10 | 10 | 180 s |
| `hash_sync_cost12` | hash | synchronous | 12 | 10 | 300 s |
| `compare_async_cost12` | compare | asynchronous (callback) | 12 | 10 | 300 s |

Each sample is one Node.js process that creates the salt (and, for the compare
scenarios, one reference hash) outside the timed window, performs one warm-up
operation, then times every operation individually with
`process.hrtime.bigint()`.  `UV_THREADPOOL_SIZE=1` keeps the asynchronous path
single threaded, so sync and async scenarios perform the same amount of C++ work.

Correctness gates (enforced by the runner and re-checked by the parser):

- every `compare` must return `true` (and the async callback must not report an
  error);
- every produced hash is verified once more with `compareSync` outside the timed
  window;
- a sample with a wrong boolean, a missing value or a non-positive duration is
  rejected.

## 4. Stages and exit codes

| Stage | Function | Failure exit code | Purpose |
| --- | --- | --- | --- |
| prepare | Framework built-in | 鈥?| records the system and pre-run runtime information |
| build | `build_bcrypt` | 30 | installs Node.js, stages bcrypt and its dependencies, verifies the prebuilt N-API binary, loads the module, prefetches every scenario |
| start | `start_bcrypt_runtime` | 40 | re-verifies the runtime, the native binary hash and a hash/compare self-check |
| test | `run_bcrypt_benchmarks` | 50 | runs warm-up + `PERF_REPS` samples per scenario and parses them strictly |
| stop | `stop_bcrypt_runtime` | 50 | terminates leftover processes of the staged app |
| finalize | Framework built-in | 60 | normalizes the metrics and writes `report.md` / `status.json` |

`PERF_VARIANT=optimized` is reserved: the build stage returns 30 immediately and
writes no `build_variant.json`.

## 5. Artifacts and validation

Every run writes to `.perf-output/Toolchain/bcrypt/<version>/<arch>/<run_id>/`:

- `build_variant.json`: Node.js version and archive hash, bcrypt tarball hash,
  dependency-tree hash, native-binary hash, measurement protocol, scenario list.
- `results.json`: 18 metrics (6 scenarios 脳 ms/op, op/s, peak RSS) plus full
  sample statistics.
- `runs/<scenario>/{warmup.log,rep<i>.log}`: environment line, per-operation
  timings, batch/salt/warm-up durations and the correctness record.

`scripts/results/parse_benchmark.py` is the only component that can declare the
measurement successful.  It rejects missing/extra sample logs, a count different
from `PERF_REPS`, missing environment or evidence lines, a runtime or package
drift, a modified native binary or staged package file, a scenario parameter
mismatch, a timing that disagrees with the recorded per-operation durations, a
failed correctness gate, and non-positive metric values.

## 6. Metric semantics

- `<scenario>.ms_per_op`: mean cost of one hash/compare operation over the
  samples (total operation time / operations), median over the samples,
  `lower_is_better`.
- `<scenario>.ops_per_second`: operations per second (`operations / total
  operation time`), median over the samples, `higher_is_better`.
- `<scenario>.peak_rss_mib`: peak RSS of the Node.js process (`VmHWM`), median
  over the samples, `lower_is_better`.

## 7. Determinism and cross-architecture comparability

- The password and the scenario parameters are constants; the salt is random by
  design (bcrypt requires a random salt), but it is generated before the timed
  window and its generation time is recorded separately, so the measured
  operation cost is comparable.
- Node.js, the bcrypt tarball, the dependency tree and the prebuilt native
  binaries are pinned by SHA-256; `parameters` only contains architecture-neutral
  values (versions, hashes, costs, operation counts, environment), no host name,
  path or timestamp.

## 8. Containerized execution

姣忎竴涓樁娈甸兘鍦?*鏈浠诲姟涓撳睘鐨?openEuler 24.03 LTS SP4 瀹瑰櫒**鍐呮墽琛岋紙瀹瑰櫒杩愯鏃跺潡鐢?`adaptation/scripts/add-container-block.py` 鍐欏叆 `scripts/common.sh`锛屽嬁鎵嬫敼鏍囪鍖猴級锛?
- **闀滃儚**锛歚/home/runner/software/openEuler-24.03-LTS-SP4/openEuler-docker.<arch>.tar.xz`锛?  鏈湴褰掓。浼樺厛锛岀己澶辨椂鎵嶄粠 `repo.openeuler.org` 涓嬭浇锛涘姞杞藉墠鏍￠獙 `.sha256sum`銆侀暅鍍忔灦鏋?  锛坄x86_64`鈫抈amd64`銆乣aarch64`鈫抈arm64`锛変笌 `/etc/os-release` 鐨?`24.03`銆?- **瀹瑰櫒鍚?鏍囩**锛歚boostkit-bcrypt-<arch>-<run-id>`锛屾爣绛?`boostkit.bcrypt.run-id=<run-id>`锛?  鍒犻櫎鍓嶆牎楠屾爣绛撅紝鎷掔粷鍒犻櫎鍏朵粬浠诲姟鐨勫鍣紙杩斿洖 60锛夛紱鍚姩鏃舵竻鐞嗗悓鍓嶇紑銆乺un-id 涓嶅悓鐨勯檲鏃у鍣ㄣ€?- **鎸傝浇**锛歚PERF_WORK_DIR`銆乣RESULTS_DIR`銆佺敤渚嬬洰褰曪紙鍙锛夋寜鐩稿悓缁濆璺緞鎸傚叆锛屽鍣ㄥ唴澶?  璺緞涓€鑷达紱鍙︽寕 `/etc/passwd`銆乣/etc/group`銆傚鍣ㄥ唴浠?`dnf` 瀹夎 `tar`銆乣xz`銆乣gzip`銆?  `coreutils`銆乣findutils`銆乣glibc`銆乣libstdc++`銆乣python3`锛屽涓绘満鍙繚鐣?Docker 涓?  涓嬭浇/SHA-256 鏍￠獙宸ュ叿銆?- **鑱岃矗鍒掑垎**锛氬涓绘満鍋?Node.js/bcrypt/渚濊禆褰掓。鐨勪笅杞戒笌 SHA-256 鏍￠獙銆佷弗鏍艰В鏋愬櫒涓庣粨鏋?  鏍￠獙锛涘鍣ㄥ唴鍋氬綊妗ｈВ鍖呫€佹殏瀛?`node_modules`銆乣node --version`銆佸師鐢熸ā鍧楀姞杞借嚜妫€銆?  鍦烘櫙 prefetch銆佽繍琛屾椂璁板綍锛坄write_runtime.py`锛夛紝浠ュ強**鍏ㄩ儴璁℃椂鏍锋湰**鈥斺€擿test` 闃舵鐢?  `docker exec` 鍦ㄥ鍣ㄥ唴鍚姩 `node`锛屽苟鎶?`UV_THREADPOOL_SIZE=1`銆乣TZ=UTC`銆乣LANG=C`銆?  `HOME`/`TMPDIR`銆佺绾夸唬鐞嗭紙`127.0.0.1:9`锛夌瓑鐜閲嶆柊鏄惧紡浼犵粰琚祴閲忚繘绋嬨€?- **娓呯悊**锛歚stop` 鍏堝湪 `initialize_runtime` 涔嬪悗璋冪敤 `remove_bcrypt_container`锛堝箓绛夛紝
  瀹瑰櫒涓嶅瓨鍦ㄨ繑鍥?0锛夛紝鍐嶇粓姝㈡湰鐢ㄤ緥 `APP_DIR` 涓嬬殑娈嬬暀杩涚▼銆?- **鐙珛杩愯**锛氬繀椤昏兘璁块棶 Docker daemon锛涗笉鍐嶉渶瑕佸湪瀹夸富鏈哄畨瑁?Node.js 鎴栫紪璇戝伐鍏枫€?
## 9. Local validation

```bash
SOFTWARE_VERSION=6.0.0 PERF_REPS=1 PERF_BUILD_JOBS=4 \
  python3 framework/run_case.py --case software/Toolchain/bcrypt/case.yaml \
  --version 6.0.0 --architecture x86_64 --run-id local-bcrypt --stage prepare
# then build / start / test / stop / finalize

# Standalone entry point (equivalent to the six stages):
SOFTWARE_VERSION=6.0.0 PERF_REPS=1 python3 \
  software/Toolchain/bcrypt/bcrypt_test.sh --results-dir /tmp/bcrypt-run
```

Negative check for the reserved variant:

```bash
PERF_VARIANT=optimized python3 framework/run_case.py \
  --case software/Toolchain/bcrypt/case.yaml --version 6.0.0 \
  --architecture x86_64 --run-id local-bcrypt-neg --stage build
# expects exit code 30 and no build_variant.json in the output directory
```

## 10. Known limitations

- node.bcrypt.js ships no benchmark suite, so the release manual's fixed cost=10
  hash/compare load is the reference; this case keeps that load and adds the
  asynchronous API and cost=12 hashing.
- The native module is not recompiled: bcrypt 6.0.0 ships prebuilt N-API binaries
  for linux-x64 and linux-arm64, which the case hash-pins and verifies.  If a
  future release drops them, the build must add a pinned `node-gyp` toolchain and
  Node.js headers to the offline directory.
- The salt is random by design, so the raw timings vary slightly more than a pure
  integer workload; the median over five processes is used instead of a single
  sample.
- On a shared Runner other build jobs can inflate timings; a dedicated CI Runner
  should be more stable.

<!-- MEASURED-RESULTS:BEGIN -->
## 实测结果

> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`
> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。

### aarch64 · base 变体

- 运行：`43600949976-1`（结果目录时间 2026-11-14 21:45:11 (UTC+8)）
- 工作流：https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43600949976（attempt 1）
- 版本记录时间：`2026-11-14T13:42:52Z`
- 版本：请求 `6.0.0` / 实际 `6.0.0`
- 状态：status=`passed`，cleanup_status=`passed`
- 架构：`aarch64`
- 环境：CPU Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz；384 逻辑核；NUMA available: 4 nodes (0-3)；openEuler 24.03 (LTS-SP3)；内核 6.6.0-132.0.0.111.oe2403sp3.aarch64
- 测试工具：bcrypt 6.0.0、node 22.23.4
- 数据出处：`normalized_result.json`（results 分支 performance-results：BaseLibsAndAcceleration/bcrypt/6.0.0/2026-11-14-21-45-11_43600949976-1/aarch64/normalized_result.json）

指标总数：18 项（全部列出，无截断）

#### compare_async_cost10

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| compare_async_cost10.ms_per_op | 73.763157 | ms | 越小越好 |
| compare_async_cost10.ops_per_second | 13.556904 | op/s | 越大越好 |
| compare_async_cost10.peak_rss_mib | 46.996 | MiB | 越小越好 |

#### compare_async_cost12

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| compare_async_cost12.ms_per_op | 293.880686 | ms | 越小越好 |
| compare_async_cost12.ops_per_second | 3.402741 | op/s | 越大越好 |
| compare_async_cost12.peak_rss_mib | 46.996 | MiB | 越小越好 |

#### compare_sync_cost10

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| compare_sync_cost10.ms_per_op | 71.785143 | ms | 越小越好 |
| compare_sync_cost10.ops_per_second | 13.930459 | op/s | 越大越好 |
| compare_sync_cost10.peak_rss_mib | 46.996 | MiB | 越小越好 |

#### hash_async_cost10

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| hash_async_cost10.ms_per_op | 71.900656 | ms | 越小越好 |
| hash_async_cost10.ops_per_second | 13.908079 | op/s | 越大越好 |
| hash_async_cost10.peak_rss_mib | 46.996 | MiB | 越小越好 |

#### hash_sync_cost10

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| hash_sync_cost10.ms_per_op | 72.780815 | ms | 越小越好 |
| hash_sync_cost10.ops_per_second | 13.739885 | op/s | 越大越好 |
| hash_sync_cost10.peak_rss_mib | 46.988 | MiB | 越小越好 |

#### hash_sync_cost12

| 指标 | 数值 | 单位 | 优化方向 |
|---|---|---|---|
| hash_sync_cost12.ms_per_op | 287.750966 | ms | 越小越好 |
| hash_sync_cost12.ops_per_second | 3.475227 | op/s | 越大越好 |
| hash_sync_cost12.peak_rss_mib | 46.996 | MiB | 越小越好 |


重新生成：

```bash
python3 framework/render_readme_results.py --case <用例目录> \
  --results <运行目录>/normalized_result.json \
  --repo <owner/name>
```
<!-- MEASURED-RESULTS:END -->

