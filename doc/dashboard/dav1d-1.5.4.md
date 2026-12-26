# dav1d `1.5.4` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`Others` / 其他
> - **当前 Base 基线**：🟢&nbsp;**1.0326**（较上次：+0.6%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 3 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 13:38:22 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "dav1d 1.5.4 Overall Base Score"
    x-axis ["11-12", "11-19"]
    y-axis "Score (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0263, 1.0326]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 2 项）

<a id="metric-bqterrace-1080p-decode-c16"></a>
<details>
<summary><code>BQTerrace_1080p_decode_c16</code>（单位：<code>ms/frame</code>） — 最新 1.0355（较上次 +0.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "BQTerrace_1080p_decode_c16"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0268, 1.0355]
```

</details>

<a id="metric-messi-1080p-decode-c16"></a>
<details>
<summary><code>messi_1080p_decode_c16</code>（单位：<code>ms/frame</code>） — 最新 1.0297（较上次 +0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "messi_1080p_decode_c16"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0257, 1.0297]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-21 08:24` | — | `base` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/dav1d/1.5.4/2026-12-21-08-24-50_50662103709-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/50662103709) |
| `2026-11-19 21:20` | [`11-19`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0326** | +0.6% | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/dav1d/1.5.4/2026-11-19-21-20-06_44529825617-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44529825617) |
| `2026-11-12 10:44` | [`11-12`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0263** | — | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/dav1d/1.5.4/2026-11-12-10-44-47_43142563220-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43142563220) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
