# openvino `2026.2.1` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`Others` / 其他
> - **当前 Base 基线**：🟢&nbsp;**1.0327**（较上次：+0.1%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 3 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 13:38:22 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "openvino 2026.2.1 Overall Base Score"
    x-axis ["11-12", "11-19"]
    y-axis "Score (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0315, 1.0327]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 3 项）

<a id="metric-bqterrace-resnet18-fp32-b1-c1"></a>
<details>
<summary><code>BQTerrace_resnet18_fp32_b1_c1</code>（单位：<code>ms/image</code>） — 最新 1.0356（较上次 -0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "BQTerrace_resnet18_fp32_b1_c1"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0402, 1.0356]
```

</details>

<a id="metric-film2012-resnet18-fp32-b1-c1"></a>
<details>
<summary><code>Film2012_resnet18_fp32_b1_c1</code>（单位：<code>ms/image</code>） — 最新 1.0233（较上次 +0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "Film2012_resnet18_fp32_b1_c1"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0218, 1.0233]
```

</details>

<a id="metric-messi-resnet18-fp32-b1-c1"></a>
<details>
<summary><code>messi_resnet18_fp32_b1_c1</code>（单位：<code>ms/image</code>） — 最新 1.0392（较上次 +0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "messi_resnet18_fp32_b1_c1"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0326, 1.0392]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-20 09:31` | — | `base` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/openvino/2026.2.1/2026-12-20-09-31-18_50541050867-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/50541050867) |
| `2026-11-19 21:03` | [`11-19`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0327** | +0.1% | 3 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/openvino/2026.2.1/2026-11-19-21-03-16_44524732389-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44524732389) |
| `2026-11-12 16:09` | [`11-12`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0315** | — | 3 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/openvino/2026.2.1/2026-11-12-16-09-30_43180038271-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43180038271) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
