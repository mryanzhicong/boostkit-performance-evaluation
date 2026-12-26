# lance `13.0.0` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`Bigdata` / 大数据
> - **当前 Base 基线**：🔴&nbsp;**0.6082**（较上次：+3.2%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 4 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 13:38:22 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "lance 13.0.0 Overall Base Score"
    x-axis ["11-06", "11-08"]
    y-axis "Score (aarch64 / x86_64)" 0.40 --> 1.10
    line [0.4500, 0.4500]
    line [0.5000, 0.5000]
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
    line [0.5896, 0.6082]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 84 项）

<a id="metric-nprobes-1-refine-factor-1-mean-query-time"></a>
<details>
<summary><code>nprobes=1,refine_factor=1/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2892（较上次 +85.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=1/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1558, 0.2892]
```

</details>

<a id="metric-nprobes-1-refine-factor-1-recall-at-1"></a>
<details>
<summary><code>nprobes=1,refine_factor=1/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0381（较上次 +16.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=1/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.20
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.8879, 1.0381]
```

</details>

<a id="metric-nprobes-1-refine-factor-10-mean-query-time"></a>
<details>
<summary><code>nprobes=1,refine_factor=10/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1796（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=10/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1796, 0.1796]
```

</details>

<a id="metric-nprobes-1-refine-factor-10-recall-at-1"></a>
<details>
<summary><code>nprobes=1,refine_factor=10/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0647（较上次 +13.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=10/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9353, 1.0647]
```

</details>

<a id="metric-nprobes-1-refine-factor-20-mean-query-time"></a>
<details>
<summary><code>nprobes=1,refine_factor=20/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1552（较上次 +32.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=20/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1171, 0.1552]
```

</details>

<a id="metric-nprobes-1-refine-factor-20-recall-at-1"></a>
<details>
<summary><code>nprobes=1,refine_factor=20/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0691（较上次 +14.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=20/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9382, 1.0691]
```

</details>

<a id="metric-nprobes-1-refine-factor-30-mean-query-time"></a>
<details>
<summary><code>nprobes=1,refine_factor=30/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1241（较上次 -5.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=30/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1309, 0.1241]
```

</details>

<a id="metric-nprobes-1-refine-factor-30-recall-at-1"></a>
<details>
<summary><code>nprobes=1,refine_factor=30/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0625（较上次 +13.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=30/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9402, 1.0625]
```

</details>

<a id="metric-nprobes-1-refine-factor-40-mean-query-time"></a>
<details>
<summary><code>nprobes=1,refine_factor=40/mean_query_time</code>（单位：<code>s</code>） — 最新 0.0821（较上次 -29.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=40/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1167, 0.0821]
```

</details>

<a id="metric-nprobes-1-refine-factor-40-recall-at-1"></a>
<details>
<summary><code>nprobes=1,refine_factor=40/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0685（较上次 +13.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=40/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9438, 1.0685]
```

</details>

<a id="metric-nprobes-1-refine-factor-50-mean-query-time"></a>
<details>
<summary><code>nprobes=1,refine_factor=50/mean_query_time</code>（单位：<code>s</code>） — 最新 0.0898（较上次 +1.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=50/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.0883, 0.0898]
```

</details>

<a id="metric-nprobes-1-refine-factor-50-recall-at-1"></a>
<details>
<summary><code>nprobes=1,refine_factor=50/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0621（较上次 +12.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=50/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9438, 1.0621]
```

</details>

<a id="metric-nprobes-1-refine-factor-none-mean-query-time"></a>
<details>
<summary><code>nprobes=1,refine_factor=none/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2718（较上次 +23.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=none/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2210, 0.2718]
```

</details>

<a id="metric-nprobes-1-refine-factor-none-recall-at-1"></a>
<details>
<summary><code>nprobes=1,refine_factor=none/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0381（较上次 +16.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=1,refine_factor=none/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.20
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.8879, 1.0381]
```

</details>

<a id="metric-nprobes-10-refine-factor-1-mean-query-time"></a>
<details>
<summary><code>nprobes=10,refine_factor=1/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2442（较上次 -10.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=1/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2719, 0.2442]
```

</details>

<a id="metric-nprobes-10-refine-factor-1-recall-at-1"></a>
<details>
<summary><code>nprobes=10,refine_factor=1/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9626（较上次 -2.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=1/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9828, 0.9626]
```

</details>

<a id="metric-nprobes-10-refine-factor-10-mean-query-time"></a>
<details>
<summary><code>nprobes=10,refine_factor=10/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1602（较上次 -18.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=10/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1976, 0.1602]
```

</details>

<a id="metric-nprobes-10-refine-factor-10-recall-at-1"></a>
<details>
<summary><code>nprobes=10,refine_factor=10/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0115（较上次 +3.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=10/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9787, 1.0115]
```

</details>

<a id="metric-nprobes-10-refine-factor-20-mean-query-time"></a>
<details>
<summary><code>nprobes=10,refine_factor=20/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1685（较上次 +6.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=20/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1580, 0.1685]
```

</details>

<a id="metric-nprobes-10-refine-factor-20-recall-at-1"></a>
<details>
<summary><code>nprobes=10,refine_factor=20/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0151（较上次 +2.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=20/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9947, 1.0151]
```

</details>

<a id="metric-nprobes-10-refine-factor-30-mean-query-time"></a>
<details>
<summary><code>nprobes=10,refine_factor=30/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1325（较上次 +4.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=30/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1272, 0.1325]
```

</details>

<a id="metric-nprobes-10-refine-factor-30-recall-at-1"></a>
<details>
<summary><code>nprobes=10,refine_factor=30/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0084（较上次 +1.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=30/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9959, 1.0084]
```

</details>

<a id="metric-nprobes-10-refine-factor-40-mean-query-time"></a>
<details>
<summary><code>nprobes=10,refine_factor=40/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1234（较上次 -9.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=40/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1361, 0.1234]
```

</details>

<a id="metric-nprobes-10-refine-factor-40-recall-at-1"></a>
<details>
<summary><code>nprobes=10,refine_factor=40/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0021（较上次 +0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=40/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9959, 1.0021]
```

</details>

<a id="metric-nprobes-10-refine-factor-50-mean-query-time"></a>
<details>
<summary><code>nprobes=10,refine_factor=50/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1109（较上次 +0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=50/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1105, 0.1109]
```

</details>

<a id="metric-nprobes-10-refine-factor-50-recall-at-1"></a>
<details>
<summary><code>nprobes=10,refine_factor=50/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9990（较上次 +0.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=50/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9938, 0.9990]
```

</details>

<a id="metric-nprobes-10-refine-factor-none-mean-query-time"></a>
<details>
<summary><code>nprobes=10,refine_factor=none/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2104（较上次 -4.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=none/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2209, 0.2104]
```

</details>

<a id="metric-nprobes-10-refine-factor-none-recall-at-1"></a>
<details>
<summary><code>nprobes=10,refine_factor=none/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9626（较上次 -2.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=10,refine_factor=none/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9828, 0.9626]
```

</details>

<a id="metric-nprobes-100-refine-factor-1-mean-query-time"></a>
<details>
<summary><code>nprobes=100,refine_factor=1/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2889（较上次 -3.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=1/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2993, 0.2889]
```

</details>

<a id="metric-nprobes-100-refine-factor-1-recall-at-1"></a>
<details>
<summary><code>nprobes=100,refine_factor=1/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9717（较上次 -1.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=1/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9851, 0.9717]
```

</details>

<a id="metric-nprobes-100-refine-factor-10-mean-query-time"></a>
<details>
<summary><code>nprobes=100,refine_factor=10/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2867（较上次 +6.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=10/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2703, 0.2867]
```

</details>

<a id="metric-nprobes-100-refine-factor-10-recall-at-1"></a>
<details>
<summary><code>nprobes=100,refine_factor=10/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0079（较上次 +2.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=10/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9834, 1.0079]
```

</details>

<a id="metric-nprobes-100-refine-factor-20-mean-query-time"></a>
<details>
<summary><code>nprobes=100,refine_factor=20/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2475（较上次 +1.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=20/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2443, 0.2475]
```

</details>

<a id="metric-nprobes-100-refine-factor-20-recall-at-1"></a>
<details>
<summary><code>nprobes=100,refine_factor=20/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0084（较上次 +1.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=20/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9969, 1.0084]
```

</details>

<a id="metric-nprobes-100-refine-factor-30-mean-query-time"></a>
<details>
<summary><code>nprobes=100,refine_factor=30/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2256（较上次 -11.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=30/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2556, 0.2256]
```

</details>

<a id="metric-nprobes-100-refine-factor-30-recall-at-1"></a>
<details>
<summary><code>nprobes=100,refine_factor=30/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0031（较上次 +0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=30/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9990, 1.0031]
```

</details>

<a id="metric-nprobes-100-refine-factor-40-mean-query-time"></a>
<details>
<summary><code>nprobes=100,refine_factor=40/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1887（较上次 -9.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=40/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2090, 0.1887]
```

</details>

<a id="metric-nprobes-100-refine-factor-40-recall-at-1"></a>
<details>
<summary><code>nprobes=100,refine_factor=40/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9959（较上次 -0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=40/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9990, 0.9959]
```

</details>

<a id="metric-nprobes-100-refine-factor-50-mean-query-time"></a>
<details>
<summary><code>nprobes=100,refine_factor=50/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2342（较上次 +23.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=50/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1893, 0.2342]
```

</details>

<a id="metric-nprobes-100-refine-factor-50-recall-at-1"></a>
<details>
<summary><code>nprobes=100,refine_factor=50/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9930（较上次 -0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=50/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9960, 0.9930]
```

</details>

<a id="metric-nprobes-100-refine-factor-none-mean-query-time"></a>
<details>
<summary><code>nprobes=100,refine_factor=none/mean_query_time</code>（单位：<code>s</code>） — 最新 0.3187（较上次 +5.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=none/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3036, 0.3187]
```

</details>

<a id="metric-nprobes-100-refine-factor-none-recall-at-1"></a>
<details>
<summary><code>nprobes=100,refine_factor=none/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9717（较上次 -1.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=100,refine_factor=none/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9851, 0.9717]
```

</details>

<a id="metric-nprobes-25-refine-factor-1-mean-query-time"></a>
<details>
<summary><code>nprobes=25,refine_factor=1/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2771（较上次 +4.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=1/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2648, 0.2771]
```

</details>

<a id="metric-nprobes-25-refine-factor-1-recall-at-1"></a>
<details>
<summary><code>nprobes=25,refine_factor=1/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9696（较上次 -1.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=1/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9829, 0.9696]
```

</details>

<a id="metric-nprobes-25-refine-factor-10-mean-query-time"></a>
<details>
<summary><code>nprobes=25,refine_factor=10/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2436（较上次 +23.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=10/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1975, 0.2436]
```

</details>

<a id="metric-nprobes-25-refine-factor-10-recall-at-1"></a>
<details>
<summary><code>nprobes=25,refine_factor=10/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0068（较上次 +2.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=10/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9823, 1.0068]
```

</details>

<a id="metric-nprobes-25-refine-factor-20-mean-query-time"></a>
<details>
<summary><code>nprobes=25,refine_factor=20/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2441（较上次 +52.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=20/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1599, 0.2441]
```

</details>

<a id="metric-nprobes-25-refine-factor-20-recall-at-1"></a>
<details>
<summary><code>nprobes=25,refine_factor=20/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0073（较上次 +1.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=20/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9969, 1.0073]
```

</details>

<a id="metric-nprobes-25-refine-factor-30-mean-query-time"></a>
<details>
<summary><code>nprobes=25,refine_factor=30/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1569（较上次 -7.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=30/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1697, 0.1569]
```

</details>

<a id="metric-nprobes-25-refine-factor-30-recall-at-1"></a>
<details>
<summary><code>nprobes=25,refine_factor=30/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0021（较上次 +0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=30/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0021]
```

</details>

<a id="metric-nprobes-25-refine-factor-40-mean-query-time"></a>
<details>
<summary><code>nprobes=25,refine_factor=40/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1375（较上次 -19.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=40/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1704, 0.1375]
```

</details>

<a id="metric-nprobes-25-refine-factor-40-recall-at-1"></a>
<details>
<summary><code>nprobes=25,refine_factor=40/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9949（较上次 -0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=40/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9990, 0.9949]
```

</details>

<a id="metric-nprobes-25-refine-factor-50-mean-query-time"></a>
<details>
<summary><code>nprobes=25,refine_factor=50/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1565（较上次 +20.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=50/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1301, 0.1565]
```

</details>

<a id="metric-nprobes-25-refine-factor-50-recall-at-1"></a>
<details>
<summary><code>nprobes=25,refine_factor=50/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9919（较上次 -0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=50/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9960, 0.9919]
```

</details>

<a id="metric-nprobes-25-refine-factor-none-mean-query-time"></a>
<details>
<summary><code>nprobes=25,refine_factor=none/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2699（较上次 +30.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=none/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2063, 0.2699]
```

</details>

<a id="metric-nprobes-25-refine-factor-none-recall-at-1"></a>
<details>
<summary><code>nprobes=25,refine_factor=none/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9696（较上次 -1.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=25,refine_factor=none/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9829, 0.9696]
```

</details>

<a id="metric-nprobes-50-refine-factor-1-mean-query-time"></a>
<details>
<summary><code>nprobes=50,refine_factor=1/mean_query_time</code>（单位：<code>s</code>） — 最新 0.3098（较上次 +5.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=1/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2941, 0.3098]
```

</details>

<a id="metric-nprobes-50-refine-factor-1-recall-at-1"></a>
<details>
<summary><code>nprobes=50,refine_factor=1/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9717（较上次 -1.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=1/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9851, 0.9717]
```

</details>

<a id="metric-nprobes-50-refine-factor-10-mean-query-time"></a>
<details>
<summary><code>nprobes=50,refine_factor=10/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2368（较上次 -9.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=10/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2626, 0.2368]
```

</details>

<a id="metric-nprobes-50-refine-factor-10-recall-at-1"></a>
<details>
<summary><code>nprobes=50,refine_factor=10/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0079（较上次 +2.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=10/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9834, 1.0079]
```

</details>

<a id="metric-nprobes-50-refine-factor-20-mean-query-time"></a>
<details>
<summary><code>nprobes=50,refine_factor=20/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2360（较上次 +8.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=20/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2185, 0.2360]
```

</details>

<a id="metric-nprobes-50-refine-factor-20-recall-at-1"></a>
<details>
<summary><code>nprobes=50,refine_factor=20/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0084（较上次 +1.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=20/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9969, 1.0084]
```

</details>

<a id="metric-nprobes-50-refine-factor-30-mean-query-time"></a>
<details>
<summary><code>nprobes=50,refine_factor=30/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1887（较上次 +12.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=30/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1675, 0.1887]
```

</details>

<a id="metric-nprobes-50-refine-factor-30-recall-at-1"></a>
<details>
<summary><code>nprobes=50,refine_factor=30/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0031（较上次 +0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=30/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9990, 1.0031]
```

</details>

<a id="metric-nprobes-50-refine-factor-40-mean-query-time"></a>
<details>
<summary><code>nprobes=50,refine_factor=40/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2057（较上次 +28.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=40/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1600, 0.2057]
```

</details>

<a id="metric-nprobes-50-refine-factor-40-recall-at-1"></a>
<details>
<summary><code>nprobes=50,refine_factor=40/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9959（较上次 -0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=40/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9990, 0.9959]
```

</details>

<a id="metric-nprobes-50-refine-factor-50-mean-query-time"></a>
<details>
<summary><code>nprobes=50,refine_factor=50/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1567（较上次 +4.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=50/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1495, 0.1567]
```

</details>

<a id="metric-nprobes-50-refine-factor-50-recall-at-1"></a>
<details>
<summary><code>nprobes=50,refine_factor=50/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9930（较上次 -0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=50/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9960, 0.9930]
```

</details>

<a id="metric-nprobes-50-refine-factor-none-mean-query-time"></a>
<details>
<summary><code>nprobes=50,refine_factor=none/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2670（较上次 +4.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=none/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2558, 0.2670]
```

</details>

<a id="metric-nprobes-50-refine-factor-none-recall-at-1"></a>
<details>
<summary><code>nprobes=50,refine_factor=none/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9717（较上次 -1.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=50,refine_factor=none/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9851, 0.9717]
```

</details>

<a id="metric-nprobes-75-refine-factor-1-mean-query-time"></a>
<details>
<summary><code>nprobes=75,refine_factor=1/mean_query_time</code>（单位：<code>s</code>） — 最新 0.3005（较上次 +8.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=1/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2783, 0.3005]
```

</details>

<a id="metric-nprobes-75-refine-factor-1-recall-at-1"></a>
<details>
<summary><code>nprobes=75,refine_factor=1/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9717（较上次 -1.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=1/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9851, 0.9717]
```

</details>

<a id="metric-nprobes-75-refine-factor-10-mean-query-time"></a>
<details>
<summary><code>nprobes=75,refine_factor=10/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2613（较上次 -0.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=10/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2634, 0.2613]
```

</details>

<a id="metric-nprobes-75-refine-factor-10-recall-at-1"></a>
<details>
<summary><code>nprobes=75,refine_factor=10/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0079（较上次 +2.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=10/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9834, 1.0079]
```

</details>

<a id="metric-nprobes-75-refine-factor-20-mean-query-time"></a>
<details>
<summary><code>nprobes=75,refine_factor=20/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2517（较上次 +26.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=20/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1993, 0.2517]
```

</details>

<a id="metric-nprobes-75-refine-factor-20-recall-at-1"></a>
<details>
<summary><code>nprobes=75,refine_factor=20/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0084（较上次 +1.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=20/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9969, 1.0084]
```

</details>

<a id="metric-nprobes-75-refine-factor-30-mean-query-time"></a>
<details>
<summary><code>nprobes=75,refine_factor=30/mean_query_time</code>（单位：<code>s</code>） — 最新 0.1975（较上次 -0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=30/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1977, 0.1975]
```

</details>

<a id="metric-nprobes-75-refine-factor-30-recall-at-1"></a>
<details>
<summary><code>nprobes=75,refine_factor=30/recall_at_1</code>（单位：<code>ratio</code>） — 最新 1.0031（较上次 +0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=30/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9990, 1.0031]
```

</details>

<a id="metric-nprobes-75-refine-factor-40-mean-query-time"></a>
<details>
<summary><code>nprobes=75,refine_factor=40/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2028（较上次 +18.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=40/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1705, 0.2028]
```

</details>

<a id="metric-nprobes-75-refine-factor-40-recall-at-1"></a>
<details>
<summary><code>nprobes=75,refine_factor=40/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9959（较上次 -0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=40/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9990, 0.9959]
```

</details>

<a id="metric-nprobes-75-refine-factor-50-mean-query-time"></a>
<details>
<summary><code>nprobes=75,refine_factor=50/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2067（较上次 +37.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=50/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000]
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.1505, 0.2067]
```

</details>

<a id="metric-nprobes-75-refine-factor-50-recall-at-1"></a>
<details>
<summary><code>nprobes=75,refine_factor=50/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9930（较上次 -0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=50/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9960, 0.9930]
```

</details>

<a id="metric-nprobes-75-refine-factor-none-mean-query-time"></a>
<details>
<summary><code>nprobes=75,refine_factor=none/mean_query_time</code>（单位：<code>s</code>） — 最新 0.2903（较上次 +3.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=none/mean_query_time"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.10
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.2812, 0.2903]
```

</details>

<a id="metric-nprobes-75-refine-factor-none-recall-at-1"></a>
<details>
<summary><code>nprobes=75,refine_factor=none/recall_at_1</code>（单位：<code>ratio</code>） — 最新 0.9717（较上次 -1.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "nprobes=75,refine_factor=none/recall_at_1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9851, 0.9717]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-10 19:49` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/lance/13.0.0/2026-11-10-19-49-11_42801897757-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42801897757) |
| `2026-11-08 04:43` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.6082** | +3.2% | 84 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/lance/13.0.0/2026-11-08-04-43-19_42409336909-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42409336909) |
| `2026-11-06 09:39` | [`11-06`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.5896** | — | 84 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/lance/13.0.0/2026-11-06-09-39-09_42139300541-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42139300541) |
| `2026-11-04 09:18` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/lance/13.0.0/2026-11-04-09-18-49_41724566527-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41724566527) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
