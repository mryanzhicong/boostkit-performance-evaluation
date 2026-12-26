# snappy `1.2.2` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`BaseLibsAndAcceleration` / 基础库&加速库
> - **当前 Base 基线**：🟢&nbsp;**1.0793**（较上次：-0.0%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 6 次（有效 Base 双架构对比 5 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "snappy 1.2.2 Overall Base Score"
    x-axis ["08-18", "08-26", "09-04", "10-10", "11-13"]
    y-axis "Score (aarch64 / x86_64)" 0.70 --> 1.20
    line [0.7500, 0.7500, 0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500, 1.1500, 1.1500]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.9262, 0.9289, 0.8116, 1.0795, 1.0793]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 3 项）

<a id="metric-compressed-size-ratio"></a>
<details>
<summary><code>compressed_size_ratio</code>（单位：<code>%</code>） — 最新 0.9990（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "compressed_size_ratio"
    x-axis ["10-10", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9990, 0.9990]
```

</details>

<a id="metric-compression-throughput"></a>
<details>
<summary><code>compression_throughput</code>（单位：<code>MB/s</code>） — 最新 0.6857（较上次 +0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "compression_throughput"
    x-axis ["10-10", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
    line [0.5500, 0.5500]
    line [0.6000, 0.6000]
    line [0.6500, 0.6500]
    line [0.7000, 0.7000]
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.6834, 0.6857]
```

</details>

<a id="metric-decompression-throughput"></a>
<details>
<summary><code>decompression_throughput</code>（单位：<code>MB/s</code>） — 最新 1.5532（较上次 -0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decompression_throughput"
    x-axis ["10-10", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.70
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [1.5562, 1.5532]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-13 05:22` | [`11-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0793** | -0.0% | 3 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/snappy/1.2.2/2026-11-13-05-22-04_43307381728-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43307381728) |
| `2026-11-12 17:47` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/snappy/1.2.2/2026-11-12-17-47-00_43193912030-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43193912030) |
| `2026-10-10 17:54` | [`10-10`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0795** | +33.0% | 3 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/snappy/1.2.2/2026-10-10-17-54-59_38042780834-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/38042780834) |
| `2026-09-04 17:52` | [`09-04`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.8116** | -12.6% | 4 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/snappy/1.2.2/2026-09-04-17-52-08_33859586745-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/33859586745) |
| `2026-08-26 14:14` | [`08-26`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9289** | +0.3% | 4 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/snappy/1.2.2/2026-08-26-14-14-14_32936945030-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32936945030) |
| `2026-08-18 17:24` | [`08-18`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9262** | — | 4 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/snappy/1.2.2/2026-08-18-17-24-33_32121046352-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32121046352) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
