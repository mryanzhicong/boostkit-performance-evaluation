# libavif `0.9.3` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`ArmNative` / ARM原生
> - **当前 Base 基线**：🟠&nbsp;**0.9629**（较上次：+14.7%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 7 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "libavif 0.9.3 Overall Base Score"
    x-axis ["11-06", "11-11"]
    y-axis "Score (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8397, 0.9629]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 6 项）

<a id="metric-bqterrace-qp20-c8"></a>
<details>
<summary><code>BQTerrace_qp20_c8</code>（单位：<code>ms</code>） — 最新 0.9514（较上次 +16.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "BQTerrace_qp20_c8"
    x-axis ["11-06", "11-11"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8153, 0.9514]
```

</details>

<a id="metric-bqterrace-qp32-c8"></a>
<details>
<summary><code>BQTerrace_qp32_c8</code>（单位：<code>ms</code>） — 最新 0.9620（较上次 +15.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "BQTerrace_qp32_c8"
    x-axis ["11-06", "11-11"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8338, 0.9620]
```

</details>

<a id="metric-film2012-qp20-c8"></a>
<details>
<summary><code>Film2012_qp20_c8</code>（单位：<code>ms</code>） — 最新 0.9557（较上次 +12.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "Film2012_qp20_c8"
    x-axis ["11-06", "11-11"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8489, 0.9557]
```

</details>

<a id="metric-film2012-qp32-c8"></a>
<details>
<summary><code>Film2012_qp32_c8</code>（单位：<code>ms</code>） — 最新 0.9757（较上次 +9.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "Film2012_qp32_c8"
    x-axis ["11-06", "11-11"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8943, 0.9757]
```

</details>

<a id="metric-messi-qp20-c8"></a>
<details>
<summary><code>messi_qp20_c8</code>（单位：<code>ms</code>） — 最新 0.9644（较上次 +18.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "messi_qp20_c8"
    x-axis ["11-06", "11-11"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8173, 0.9644]
```

</details>

<a id="metric-messi-qp32-c8"></a>
<details>
<summary><code>messi_qp32_c8</code>（单位：<code>ms</code>） — 最新 0.9682（较上次 +16.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "messi_qp32_c8"
    x-axis ["11-06", "11-11"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8287, 0.9682]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-16 05:25` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libavif/0.9.3/optimized/2026-12-16-05-25-45_49650385058-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49650385058) |
| `2026-12-12 10:27` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libavif/0.9.3/optimized/2026-12-12-10-27-45_48918964370-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/48918964370) |
| `2026-12-01 14:04` | — | `optimized` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libavif/0.9.3/optimized/2026-12-01-14-04-29_46587230487-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46587230487) |
| `2026-12-01 13:56` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libavif/0.9.3/2026-12-01-13-56-03_46586043936-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46586043936) |
| `2026-12-01 13:32` | — | `optimized` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libavif/0.9.3/optimized/2026-12-01-13-32-26_46583276164-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46583276164) |
| `2026-11-11 09:28` | [`11-11`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9629** | +14.7% | 6 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libavif/0.9.3/2026-11-11-09-28-08_42938650263-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42938650263) |
| `2026-11-06 20:47` | [`11-06`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.8397** | — | 6 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libavif/0.9.3/2026-11-06-20-47-36_42219823799-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42219823799) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
