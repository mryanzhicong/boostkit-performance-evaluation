# zstd `1.5.7` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`BaseLibsAndAcceleration` / 基础库&加速库
> - **当前 Base 基线**：🟠&nbsp;**0.8818**（较上次：-0.1%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 10 次（有效 Base 双架构对比 5 次）
> - **更新时间**：`2026-12-26 13:38:22 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "zstd 1.5.7 Overall Base Score"
    x-axis ["08-18", "08-26", "09-04", "10-10", "11-13"]
    y-axis "Score (aarch64 / x86_64)" 0.50 --> 1.10
    line [0.5500, 0.5500, 0.5500, 0.5500, 0.5500]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.6500, 0.6500, 0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500, 1.0500, 1.0500]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7563, 0.7584, 0.6578, 0.8824, 0.8818]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 3 项）

<a id="metric-compressed-size-ratio"></a>
<details>
<summary><code>compressed_size_ratio</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "compressed_size_ratio"
    x-axis ["10-10", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-compression-throughput"></a>
<details>
<summary><code>compression_throughput</code>（单位：<code>MB/s</code>） — 最新 0.9028（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "compression_throughput"
    x-axis ["10-10", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9028, 0.9028]
```

</details>

<a id="metric-decompression-throughput"></a>
<details>
<summary><code>decompression_throughput</code>（单位：<code>MB/s</code>） — 最新 0.7426（较上次 -0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decompression_throughput"
    x-axis ["10-10", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.10
    line [0.6500, 0.6500]
    line [0.7000, 0.7000]
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.7445, 0.7426]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-15 10:36` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/zstd/1.5.7/optimized/2026-12-15-10-36-16_49447124897-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49447124897) |
| `2026-12-09 21:21` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/zstd/1.5.7/optimized/2026-12-09-21-21-58_48271263968-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/48271263968) |
| `2026-12-04 00:14` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/zstd/1.5.7/optimized/2026-12-04-00-14-08_47146604288-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47146604288) |
| `2026-12-01 12:57` | — | `optimized` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/zstd/1.5.7/optimized/2026-12-01-12-57-45_46579129264-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46579129264) |
| `2026-11-13 04:40` | [`11-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.8818** | -0.1% | 3 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/zstd/1.5.7/2026-11-13-04-40-44_43299239650-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43299239650) |
| `2026-11-12 17:50` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/zstd/1.5.7/2026-11-12-17-50-22_43194582162-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43194582162) |
| `2026-10-10 17:49` | [`10-10`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.8824** | +34.2% | 3 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/zstd/1.5.7/2026-10-10-17-49-32_38042354516-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/38042354516) |
| `2026-09-04 17:45` | [`09-04`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.6578** | -13.3% | 23 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/zstd/1.5.7/2026-09-04-17-45-45_33859468843-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/33859468843) |
| `2026-08-26 11:55` | [`08-26`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7584** | +0.3% | 23 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/zstd/1.5.7/2026-08-26-11-55-13_32928002295-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32928002295) |
| `2026-08-18 17:29` | [`08-18`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7563** | — | 23 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/zstd/1.5.7/2026-08-18-17-29-17_32121479490-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32121479490) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
