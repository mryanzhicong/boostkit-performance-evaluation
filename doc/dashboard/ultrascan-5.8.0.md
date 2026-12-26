# ultrascan `5.8.0` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`BaseLibsAndAcceleration` / 基础库&加速库
> - **当前 Base 基线**：🟠&nbsp;**0.9387**（较上次：+29.4%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 11 次（有效 Base 双架构对比 4 次）
> - **更新时间**：`2026-12-26 13:38:22 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "ultrascan 5.8.0 Overall Base Score"
    x-axis ["11-06 #1", "11-06 #2", "11-08", "11-19"]
    y-axis "Score (aarch64 / x86_64)" 0.60 --> 1.10
    line [0.6500, 0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500, 1.0500]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7212, 0.7238, 0.7252, 0.9387]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 2 项）

<a id="metric-hsbench-rules-block-mean-throughput-mbit-s"></a>
<details>
<summary><code>hsbench_rules_block_mean_throughput_mbit_s</code>（单位：<code>Mbit/s</code>） — 最新 0.8301（较上次 +13.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hsbench_rules_block_mean_throughput_mbit_s"
    x-axis ["11-06 #1", "11-06 #2", "11-08", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.10
    line [0.6500, 0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500, 1.0500]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7253, 0.7272, 0.7320, 0.8301]
```

</details>

<a id="metric-hsbench-ubc-block-mean-throughput-mbit-s"></a>
<details>
<summary><code>hsbench_ubc_block_mean_throughput_mbit_s</code>（单位：<code>Mbit/s</code>） — 最新 0.8418（较上次 +17.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hsbench_ubc_block_mean_throughput_mbit_s"
    x-axis ["11-06 #1", "11-06 #2", "11-08", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.10
    line [0.6500, 0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500, 1.0500]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7172, 0.7205, 0.7185, 0.8418]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-19 18:27` | [`11-19`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9387** | +29.4% | 9 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/ultrascan/5.8.0/2026-11-19-18-27-16_44493874653-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44493874653) |
| `2026-11-19 01:18` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/ultrascan/5.8.0/2026-11-19-01-18-16_44342203163-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44342203163) |
| `2026-11-17 15:43` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/ultrascan/5.8.0/2026-11-17-15-43-29_44030468363-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44030468363) |
| `2026-11-11 01:56` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/ultrascan/5.8.0/2026-11-11-01-56-29_42869256105-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42869256105) |
| `2026-11-08 23:30` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7252** | +0.2% | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/ultrascan/5.8.0/2026-11-08-23-30-49_42493434999-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42493434999) |
| `2026-11-06 17:44` | [`11-06 #2`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7238** | +0.4% | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/ultrascan/5.8.0/2026-11-06-17-44-12_42192390717-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42192390717) |
| `2026-11-06 16:35` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/ultrascan/5.8.0/2026-11-06-16-35-34_42187922341-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42187922341) |
| `2026-11-06 09:49` | [`11-06 #1`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7212** | — | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/ultrascan/5.8.0/2026-11-06-09-49-50_42145364216-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42145364216) |
| `2026-11-06 00:37` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/ultrascan/5.8.0/2026-11-06-00-37-39_42065209823-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42065209823) |
| `2026-11-03 21:10` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/ultrascan/5.8.0/2026-11-03-21-10-30_41638444123-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41638444123) |
| `2026-11-02 15:31` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/ultrascan/5.8.0/2026-11-02-15-31-26_41399424876-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41399424876) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
