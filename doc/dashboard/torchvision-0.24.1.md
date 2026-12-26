# torchvision `0.24.1` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`ArmNative` / ARM原生
> - **当前 Base 基线**：🟢&nbsp;**1.3016**（较上次：-0.2%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 3 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "torchvision 0.24.1 Overall Base Score"
    x-axis ["11-12", "11-19"]
    y-axis "Score (aarch64 / x86_64)" 0.90 --> 1.50
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.4000, 1.4000]
    line [1.4500, 1.4500]
    line [1.0000, 1.0000]
    line [1.3046, 1.3016]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 6 项）

<a id="metric-bqterrace-mobilenet-v2-official-int8-b1-c1"></a>
<details>
<summary><code>BQTerrace_mobilenet_v2_official_int8_b1_c1</code>（单位：<code>ms/image</code>） — 最新 1.4159（较上次 +0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "BQTerrace_mobilenet_v2_official_int8_b1_c1"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.60
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.4000, 1.4000]
    line [1.4500, 1.4500]
    line [1.5000, 1.5000]
    line [1.5500, 1.5500]
    line [1.0000, 1.0000]
    line [1.4077, 1.4159]
```

</details>

<a id="metric-bqterrace-mobilenet-v3-large-official-int8-b1-c1"></a>
<details>
<summary><code>BQTerrace_mobilenet_v3_large_official_int8_b1_c1</code>（单位：<code>ms/image</code>） — 最新 1.1872（较上次 -1.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "BQTerrace_mobilenet_v3_large_official_int8_b1_c1"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.40
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2053, 1.1872]
```

</details>

<a id="metric-film2012-mobilenet-v2-official-int8-b1-c1"></a>
<details>
<summary><code>Film2012_mobilenet_v2_official_int8_b1_c1</code>（单位：<code>ms/image</code>） — 最新 1.4170（较上次 +0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "Film2012_mobilenet_v2_official_int8_b1_c1"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.60
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.4000, 1.4000]
    line [1.4500, 1.4500]
    line [1.5000, 1.5000]
    line [1.5500, 1.5500]
    line [1.0000, 1.0000]
    line [1.4091, 1.4170]
```

</details>

<a id="metric-film2012-mobilenet-v3-large-official-int8-b1-c1"></a>
<details>
<summary><code>Film2012_mobilenet_v3_large_official_int8_b1_c1</code>（单位：<code>ms/image</code>） — 最新 1.1867（较上次 -1.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "Film2012_mobilenet_v3_large_official_int8_b1_c1"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.40
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2003, 1.1867]
```

</details>

<a id="metric-messi-mobilenet-v2-official-int8-b1-c1"></a>
<details>
<summary><code>messi_mobilenet_v2_official_int8_b1_c1</code>（单位：<code>ms/image</code>） — 最新 1.4169（较上次 +0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "messi_mobilenet_v2_official_int8_b1_c1"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.60
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.4000, 1.4000]
    line [1.4500, 1.4500]
    line [1.5000, 1.5000]
    line [1.5500, 1.5500]
    line [1.0000, 1.0000]
    line [1.4089, 1.4169]
```

</details>

<a id="metric-messi-mobilenet-v3-large-official-int8-b1-c1"></a>
<details>
<summary><code>messi_mobilenet_v3_large_official_int8_b1_c1</code>（单位：<code>ms/image</code>） — 最新 1.1861（较上次 -0.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "messi_mobilenet_v3_large_official_int8_b1_c1"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1962, 1.1861]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-20 09:28` | — | `base` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/torchvision/0.24.1/2026-12-20-09-28-58_50541047082-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/50541047082) |
| `2026-11-19 21:11` | [`11-19`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.3016** | -0.2% | 6 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/torchvision/0.24.1/2026-11-19-21-11-40_44528964247-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44528964247) |
| `2026-11-12 13:09` | [`11-12`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.3046** | — | 6 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/torchvision/0.24.1/2026-11-12-13-09-22_43158842696-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43158842696) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
