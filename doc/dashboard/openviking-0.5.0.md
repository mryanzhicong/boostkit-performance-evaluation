# openviking `0.5.0` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`SearchRec` / 搜广推
> - **当前 Base 基线**：🟢&nbsp;**1.2117**（较上次：+6.3%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 5 次（有效 Base 双架构对比 4 次）
> - **更新时间**：`2026-12-26 13:38:22 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "openviking 0.5.0 Overall Base Score"
    x-axis ["11-06", "11-08", "11-10 #1", "11-10 #2"]
    y-axis "Score (aarch64 / x86_64)" 0.60 --> 1.40
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000, 1.3000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7360, 0.8862, 1.1396, 1.2117]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 9 项）

<a id="metric-search-query-prepare"></a>
<details>
<summary><code>search_query_prepare</code>（单位：<code>ms</code>） — 最新 2.0205（较上次 -19.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-13 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-14 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "search_query_prepare"
    x-axis ["11-06", "11-08", "11-10 #1", "11-10 #2"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 3.80
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000, 2.6000]
    line [2.8000, 2.8000, 2.8000, 2.8000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.2000, 3.2000, 3.2000, 3.2000]
    line [3.4000, 3.4000, 3.4000, 3.4000]
    line [3.6000, 3.6000, 3.6000, 3.6000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [1.5586, 3.6519, 2.4941, 2.0205]
```

</details>

<a id="metric-search-result-processing"></a>
<details>
<summary><code>search_result_processing</code>（单位：<code>ms</code>） — 最新 0.7500（较上次 -12.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "search_result_processing"
    x-axis ["11-06", "11-08", "11-10 #1", "11-10 #2"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
    line [0.5500, 0.5500, 0.5500, 0.5500]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.6500, 0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500, 1.0500]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.6316, 0.6000, 0.8571, 0.7500]
```

</details>

<a id="metric-search-vector-recall"></a>
<details>
<summary><code>search_vector_recall</code>（单位：<code>ms</code>） — 最新 2.9182（较上次 +119.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "search_vector_recall"
    x-axis ["11-06", "11-08", "11-10 #1", "11-10 #2"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 3.10
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000, 2.6000]
    line [2.8000, 2.8000, 2.8000, 2.8000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [1.4215, 1.7269, 1.3300, 2.9182]
```

</details>

<a id="metric-write-commit-prepare"></a>
<details>
<summary><code>write_commit_prepare</code>（单位：<code>ms</code>） — 最新 0.9632（较上次 -2.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "write_commit_prepare"
    x-axis ["11-06", "11-08", "11-10 #1", "11-10 #2"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000, 0.2000, 0.2000]
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.3007, 0.2625, 0.9840, 0.9632]
```

</details>

<a id="metric-write-extraction-local"></a>
<details>
<summary><code>write_extraction_local</code>（单位：<code>ms</code>） — 最新 0.8844（较上次 -0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "write_extraction_local"
    x-axis ["11-06", "11-08", "11-10 #1", "11-10 #2"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
    line [0.5500, 0.5500, 0.5500, 0.5500]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.6500, 0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500, 1.0500]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.6630, 0.6216, 0.8883, 0.8844]
```

</details>

<a id="metric-write-long-term-finalize"></a>
<details>
<summary><code>write_long_term_finalize</code>（单位：<code>ms</code>） — 最新 1.0632（较上次 +3.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "write_long_term_finalize"
    x-axis ["11-06", "11-08", "11-10 #1", "11-10 #2"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.20
    line [0.2000, 0.2000, 0.2000, 0.2000]
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000, 1.1000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.2424, 0.2028, 1.0270, 1.0632]
```

</details>

<a id="metric-write-long-term-prepare"></a>
<details>
<summary><code>write_long_term_prepare</code>（单位：<code>ms</code>） — 最新 0.9365（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "write_long_term_prepare"
    x-axis ["11-06", "11-08", "11-10 #1", "11-10 #2"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4728, 0.4173, 0.9363, 0.9365]
```

</details>

<a id="metric-write-relation-and-commit"></a>
<details>
<summary><code>write_relation_and_commit</code>（单位：<code>ms</code>） — 最新 0.8937（较上次 -10.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "write_relation_and_commit"
    x-axis ["11-06", "11-08", "11-10 #1", "11-10 #2"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
    line [0.5500, 0.5500, 0.5500, 0.5500]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.6500, 0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500, 1.0500]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.6633, 0.9515, 1.0000, 0.8937]
```

</details>

<a id="metric-write-streaming-merge-local"></a>
<details>
<summary><code>write_streaming_merge_local</code>（单位：<code>ms</code>） — 最新 0.9167（较上次 -6.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "write_streaming_merge_local"
    x-axis ["11-06", "11-08", "11-10 #1", "11-10 #2"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.3776, 0.3308, 0.9802, 0.9167]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-10 23:07` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/openviking/0.5.0/2026-11-10-23-07-13_42839590583-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42839590583) |
| `2026-11-10 20:37` | [`11-10 #2`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.2117** | +6.3% | 11 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/openviking/0.5.0/2026-11-10-20-37-31_42813872543-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42813872543) |
| `2026-11-10 19:16` | [`11-10 #1`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.1396** | +28.6% | 15 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/openviking/0.5.0/2026-11-10-19-16-27_42794255360-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42794255360) |
| `2026-11-08 22:51` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.8862** | +20.4% | 15 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/openviking/0.5.0/2026-11-08-22-51-59_42491161789-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42491161789) |
| `2026-11-06 19:25` | [`11-06`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7360** | — | 15 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/openviking/0.5.0/2026-11-06-19-25-03_42209079326-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42209079326) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
