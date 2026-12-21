# Gluten 1.3.0（Velox 后端）调优版（optimized）

本文件只描述调优版与基础版的差异；环境、数据集与运行方式见 [README.md](README.md)。

## 调优输入与来源

- 调优目标只有 **aarch64**，对应的 Velox 与 Gluten 调优源码分支是
  - Velox：`https://gitcode.com/boostkit/velox` 分支 `gluten_1.3.0_velox_1230`
  - Gluten：`https://gitcode.com/openeuler/Gluten` 分支 `gluten_1.3.0_velox_930`
- **x86_64 没有厂商调优构建**，按约定直接复用基础版 x86_64 bundle（与基础版逐字节相同），并在
  `build_provenance.json` 中记为 `variant=optimized`、`build=x86_64-base-equivalent` 并附说明与
  bundle sha256，随后由 `verify_optimized` 校验安装包摘要与基础版一致。
- 当前分支只实现了上述 x86_64 等价路径；aarch64 调优构建未接入，`build_velox_optimized` 对非 x86_64
  返回退出码 10，不会退回基础版、不会产出指标。

## 构建

```bash
PERF_VARIANT=optimized ./velox_test.sh --version 1.3.0 --variant optimized --results-dir /tmp/velox-optimized
```

- `scripts/common.sh:configure_runtime_paths` 只接受 `base|optimized`。
- `scripts/builders/dispatch.sh:build_velox` 按 `PERF_VARIANT` 分流到 `base.sh` / `optimized.sh`，构建后统一
  写 `build_variant.json`（含 `variant`、`architecture`、`build`、`bundle_sha256`、`note`）。
- x86_64 的 `optimized.sh` 调用基础版构建、写入等价性 provenance，再在容器内 `verify_optimized` 校验；
  校验失败返回 30。

## 运行与结果

- 指标解析读取 `runtime-context.json` 的 `variant` 写入结果 `parameters.variant`。
- `velox-libraries.json` / `versions.json` / `runtime-context.json` 都记录 `variant`，构建 provenance
  写入 `build_provenance.json`，校验结论写入 `optimized-verification.json`。
- 结果目录与基础版按变体隔离；流水线通过 `performance-test-blue.yml` 的 `variant=optimized` 触发。

## 证据与验证

- 本地静态验证：`pytest tests/test_lifecycle.py tests/test_results.py`
- 流水线验证：x86_64 执行 base 与 optimized 两个 variant，比较 `parameters.variant` 与
  `optimized-verification.json`，确认 optimized 的 bundle sha256 与 base 相同。
