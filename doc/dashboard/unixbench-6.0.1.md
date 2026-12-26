# unixbench `6.0.1` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`BaseLibsAndAcceleration` / 基础库&加速库
> - **当前 Base 基线**：🟢&nbsp;**1.2516**（较上次：+34.4%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 11 次（有效 Base 双架构对比 3 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "unixbench 6.0.1 Overall Base Score"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Score (aarch64 / x86_64)" 0.80 --> 1.40
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.2000, 1.2000, 1.2000]
    line [1.2500, 1.2500, 1.2500]
    line [1.3000, 1.3000, 1.3000]
    line [1.3500, 1.3500, 1.3500]
    line [1.0000, 1.0000, 1.0000]
    line [0.9300, 0.9310, 1.2516]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 13 项）

<a id="metric-1-copy-dhrystone-2-using-register-variables-index"></a>
<details>
<summary><code>1 copy/Dhrystone 2 using register variables/index</code>（单位：<code>index</code>） — 最新 1.3328（较上次 +49.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/Dhrystone 2 using register variables/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.50
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.0000, 1.0000, 1.0000]
    line [0.9012, 0.8944, 1.3328]
```

</details>

<a id="metric-1-copy-double-precision-whetstone-index"></a>
<details>
<summary><code>1 copy/Double-Precision Whetstone/index</code>（单位：<code>index</code>） — 最新 0.8585（较上次 +16.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/Double-Precision Whetstone/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.10
    line [0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.0000, 1.0000, 1.0000]
    line [0.7406, 0.7398, 0.8585]
```

</details>

<a id="metric-1-copy-execl-throughput-index"></a>
<details>
<summary><code>1 copy/Execl Throughput/index</code>（单位：<code>index</code>） — 最新 1.5408（较上次 +84.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/Execl Throughput/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.70
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.0000, 1.0000, 1.0000]
    line [0.8429, 0.8350, 1.5408]
```

</details>

<a id="metric-1-copy-file-copy-1024-bufsize-2000-maxblocks-index"></a>
<details>
<summary><code>1 copy/File Copy 1024 bufsize 2000 maxblocks/index</code>（单位：<code>index</code>） — 最新 1.6445（较上次 +27.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/File Copy 1024 bufsize 2000 maxblocks/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.0000, 1.0000, 1.0000]
    line [1.2931, 1.2922, 1.6445]
```

</details>

<a id="metric-1-copy-file-copy-256-bufsize-500-maxblocks-index"></a>
<details>
<summary><code>1 copy/File Copy 256 bufsize 500 maxblocks/index</code>（单位：<code>index</code>） — 最新 1.8695（较上次 +26.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/File Copy 256 bufsize 500 maxblocks/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.00
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.8000, 1.8000, 1.8000]
    line [1.9000, 1.9000, 1.9000]
    line [1.0000, 1.0000, 1.0000]
    line [1.4809, 1.4755, 1.8695]
```

</details>

<a id="metric-1-copy-file-copy-4096-bufsize-8000-maxblocks-index"></a>
<details>
<summary><code>1 copy/File Copy 4096 bufsize 8000 maxblocks/index</code>（单位：<code>index</code>） — 最新 1.1947（较上次 +21.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/File Copy 4096 bufsize 8000 maxblocks/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.30
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.2000, 1.2000, 1.2000]
    line [1.2500, 1.2500, 1.2500]
    line [1.0000, 1.0000, 1.0000]
    line [0.9979, 0.9859, 1.1947]
```

</details>

<a id="metric-1-copy-pipe-throughput-index"></a>
<details>
<summary><code>1 copy/Pipe Throughput/index</code>（单位：<code>index</code>） — 最新 1.7981（较上次 +27.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/Pipe Throughput/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.90
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.8000, 1.8000, 1.8000]
    line [1.0000, 1.0000, 1.0000]
    line [1.4048, 1.4080, 1.7981]
```

</details>

<a id="metric-1-copy-pipe-based-context-switching-index"></a>
<details>
<summary><code>1 copy/Pipe-based Context Switching/index</code>（单位：<code>index</code>） — 最新 1.2669（较上次 +37.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/Pipe-based Context Switching/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.40
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.2000, 1.2000, 1.2000]
    line [1.2500, 1.2500, 1.2500]
    line [1.3000, 1.3000, 1.3000]
    line [1.3500, 1.3500, 1.3500]
    line [1.0000, 1.0000, 1.0000]
    line [0.9131, 0.9205, 1.2669]
```

</details>

<a id="metric-1-copy-process-creation-index"></a>
<details>
<summary><code>1 copy/Process Creation/index</code>（单位：<code>index</code>） — 最新 0.9521（较上次 +161.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/Process Creation/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000]
    line [0.3870, 0.3641, 0.9521]
```

</details>

<a id="metric-1-copy-shell-scripts-1-concurrent-index"></a>
<details>
<summary><code>1 copy/Shell Scripts (1 concurrent)/index</code>（单位：<code>index</code>） — 最新 0.9611（较上次 +112.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/Shell Scripts (1 concurrent)/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000]
    line [0.4521, 0.4518, 0.9611]
```

</details>

<a id="metric-1-copy-shell-scripts-8-concurrent-index"></a>
<details>
<summary><code>1 copy/Shell Scripts (8 concurrent)/index</code>（单位：<code>index</code>） — 最新 0.9572（较上次 +162.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/Shell Scripts (8 concurrent)/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000]
    line [0.3749, 0.3645, 0.9572]
```

</details>

<a id="metric-1-copy-system-benchmarks-index-score"></a>
<details>
<summary><code>1 copy/System Benchmarks Index Score</code>（单位：<code>index</code>） — 最新 1.2744（较上次 +54.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/System Benchmarks Index Score"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.40
    line [0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.2000, 1.2000, 1.2000]
    line [1.2500, 1.2500, 1.2500]
    line [1.3000, 1.3000, 1.3000]
    line [1.3500, 1.3500, 1.3500]
    line [1.0000, 1.0000, 1.0000]
    line [0.8325, 0.8246, 1.2744]
```

</details>

<a id="metric-1-copy-system-call-overhead-index"></a>
<details>
<summary><code>1 copy/System Call Overhead/index</code>（单位：<code>index</code>） — 最新 1.4203（较上次 +16.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "1 copy/System Call Overhead/index"
    x-axis ["11-06", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.60
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.2000, 1.2000, 1.2000]
    line [1.2500, 1.2500, 1.2500]
    line [1.3000, 1.3000, 1.3000]
    line [1.3500, 1.3500, 1.3500]
    line [1.4000, 1.4000, 1.4000]
    line [1.4500, 1.4500, 1.4500]
    line [1.5000, 1.5000, 1.5000]
    line [1.5500, 1.5500, 1.5500]
    line [1.0000, 1.0000, 1.0000]
    line [1.2248, 1.2245, 1.4203]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-06 00:02` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/unixbench/6.0.1/2026-12-06-00-02-05_47533765381-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47533765381) |
| `2026-12-05 22:44` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/unixbench/6.0.1/2026-12-05-22-44-04_47526042824-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47526042824) |
| `2026-12-05 21:30` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/unixbench/6.0.1/2026-12-05-21-30-01_47520166002-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47520166002) |
| `2026-12-05 20:21` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/unixbench/6.0.1/2026-12-05-20-21-27_47514229038-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47514229038) |
| `2026-11-12 20:53` | [`11-12`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.2516** | +34.4% | 26 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/unixbench/6.0.1/2026-11-12-20-53-41_43213001323-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43213001323) |
| `2026-11-11 20:16` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/unixbench/6.0.1/2026-11-11-20-16-55_43010641428-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43010641428) |
| `2026-11-11 01:14` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/unixbench/6.0.1/2026-11-11-01-14-10_42852183253-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42852183253) |
| `2026-11-11 00:07` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/unixbench/6.0.1/2026-11-11-00-07-16_42839904386-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42839904386) |
| `2026-11-08 18:30` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9310** | +0.1% | 26 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/unixbench/6.0.1/2026-11-08-18-30-29_42467420068-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42467420068) |
| `2026-11-06 04:56` | [`11-06`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9300** | — | 26 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/unixbench/6.0.1/2026-11-06-04-56-53_42066487970-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42066487970) |
| `2026-11-02 15:16` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/unixbench/6.0.1/2026-11-02-15-16-50_41397610662-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41397610662) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
