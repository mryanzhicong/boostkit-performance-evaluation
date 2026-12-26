# mysql `8.0.43` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`Database` / 数据库
> - **当前 Base 基线**：🟢&nbsp;**3.8658**（较上次：+519.0%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 12 次（有效 Base 双架构对比 4 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "mysql 8.0.43 Overall Base Score"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Score (aarch64 / x86_64)" 0.40 --> 4.00
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5932, 0.5766, 0.6245, 3.8658]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 36 项）

<a id="metric-sysbench-read-only-threads-128-p95-latency"></a>
<details>
<summary><code>sysbench read_only --threads=128: P95 latency</code>（单位：<code>ms</code>） — 最新 0.8818（较上次 +550.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=128: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000, 0.1000, 0.1000]
    line [0.2000, 0.2000, 0.2000, 0.2000]
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5520, 0.1380, 0.1355, 0.8818]
```

</details>

<a id="metric-sysbench-read-only-threads-128-qps"></a>
<details>
<summary><code>sysbench read_only --threads=128: QPS</code>（单位：<code>queries/s</code>） — 最新 0.6985（较上次 +709.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=128: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000, 0.1000, 0.1000]
    line [0.2000, 0.2000, 0.2000, 0.2000]
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5584, 0.0869, 0.0863, 0.6985]
```

</details>

<a id="metric-sysbench-read-only-threads-128-tps"></a>
<details>
<summary><code>sysbench read_only --threads=128: TPS</code>（单位：<code>transactions/s</code>） — 最新 0.6985（较上次 +709.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=128: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000, 0.1000, 0.1000]
    line [0.2000, 0.2000, 0.2000, 0.2000]
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5584, 0.0869, 0.0863, 0.6985]
```

</details>

<a id="metric-sysbench-read-only-threads-1-p95-latency"></a>
<details>
<summary><code>sysbench read_only --threads=1: P95 latency</code>（单位：<code>ms</code>） — 最新 1.3584（较上次 +48.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=1: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.50
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000, 1.4000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.8056, 0.7961, 0.9137, 1.3584]
```

</details>

<a id="metric-sysbench-read-only-threads-1-qps"></a>
<details>
<summary><code>sysbench read_only --threads=1: QPS</code>（单位：<code>queries/s</code>） — 最新 1.2037（较上次 +26.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=1: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.40
    line [0.7500, 0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500, 1.1500]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.2500, 1.2500, 1.2500, 1.2500]
    line [1.3000, 1.3000, 1.3000, 1.3000]
    line [1.3500, 1.3500, 1.3500, 1.3500]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.8282, 0.8354, 0.9500, 1.2037]
```

</details>

<a id="metric-sysbench-read-only-threads-1-tps"></a>
<details>
<summary><code>sysbench read_only --threads=1: TPS</code>（单位：<code>transactions/s</code>） — 最新 1.2037（较上次 +26.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=1: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.40
    line [0.7500, 0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500, 1.1500]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.2500, 1.2500, 1.2500, 1.2500]
    line [1.3000, 1.3000, 1.3000, 1.3000]
    line [1.3500, 1.3500, 1.3500, 1.3500]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.8282, 0.8354, 0.9500, 1.2037]
```

</details>

<a id="metric-sysbench-read-only-threads-256-p95-latency"></a>
<details>
<summary><code>sysbench read_only --threads=256: P95 latency</code>（单位：<code>ms</code>） — 最新 1.1344（较上次 +1286.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=256: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.30
    line [0.1000, 0.1000, 0.1000, 0.1000]
    line [0.2000, 0.2000, 0.2000, 0.2000]
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5722, 0.0833, 0.0818, 1.1344]
```

</details>

<a id="metric-sysbench-read-only-threads-256-qps"></a>
<details>
<summary><code>sysbench read_only --threads=256: QPS</code>（单位：<code>queries/s</code>） — 最新 0.6855（较上次 +789.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=256: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000, 0.1000, 0.1000]
    line [0.2000, 0.2000, 0.2000, 0.2000]
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5887, 0.0778, 0.0771, 0.6855]
```

</details>

<a id="metric-sysbench-read-only-threads-256-tps"></a>
<details>
<summary><code>sysbench read_only --threads=256: TPS</code>（单位：<code>transactions/s</code>） — 最新 0.6855（较上次 +789.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=256: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 1.10
    line [0.1000, 0.1000, 0.1000, 0.1000]
    line [0.2000, 0.2000, 0.2000, 0.2000]
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5887, 0.0778, 0.0771, 0.6855]
```

</details>

<a id="metric-sysbench-read-only-threads-32-p95-latency"></a>
<details>
<summary><code>sysbench read_only --threads=32: P95 latency</code>（单位：<code>ms</code>） — 最新 0.8819（较上次 -6.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=32: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.3276, 0.9647, 0.9475, 0.8819]
```

</details>

<a id="metric-sysbench-read-only-threads-32-qps"></a>
<details>
<summary><code>sysbench read_only --threads=32: QPS</code>（单位：<code>queries/s</code>） — 最新 0.7666（较上次 +34.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=32: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.3566, 0.6596, 0.5686, 0.7666]
```

</details>

<a id="metric-sysbench-read-only-threads-32-tps"></a>
<details>
<summary><code>sysbench read_only --threads=32: TPS</code>（单位：<code>transactions/s</code>） — 最新 0.7666（较上次 +34.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_only --threads=32: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.3566, 0.6596, 0.5686, 0.7666]
```

</details>

<a id="metric-sysbench-read-write-threads-128-p95-latency"></a>
<details>
<summary><code>sysbench read_write --threads=128: P95 latency</code>（单位：<code>ms</code>） — 最新 2.9460（较上次 +832.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-13 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-14 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=128: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 3.10
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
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
    line [0.6040, 0.3648, 0.3159, 2.9460]
```

</details>

<a id="metric-sysbench-read-write-threads-128-qps"></a>
<details>
<summary><code>sysbench read_write --threads=128: QPS</code>（单位：<code>queries/s</code>） — 最新 2.2877（较上次 +649.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=128: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 2.40
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000, 2.2000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5414, 0.3764, 0.3054, 2.2877]
```

</details>

<a id="metric-sysbench-read-write-threads-128-tps"></a>
<details>
<summary><code>sysbench read_write --threads=128: TPS</code>（单位：<code>transactions/s</code>） — 最新 2.2877（较上次 +649.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=128: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 2.40
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000, 2.2000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5414, 0.3764, 0.3054, 2.2877]
```

</details>

<a id="metric-sysbench-read-write-threads-1-p95-latency"></a>
<details>
<summary><code>sysbench read_write --threads=1: P95 latency</code>（单位：<code>ms</code>） — 最新 4.1493（较上次 +189.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=1: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 4.30
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.8198, 1.0359, 1.4340, 4.1493]
```

</details>

<a id="metric-sysbench-read-write-threads-1-qps"></a>
<details>
<summary><code>sysbench read_write --threads=1: QPS</code>（单位：<code>queries/s</code>） — 最新 4.3372（较上次 +254.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=1: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 4.50
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [1.0577, 0.9406, 1.2233, 4.3372]
```

</details>

<a id="metric-sysbench-read-write-threads-1-tps"></a>
<details>
<summary><code>sysbench read_write --threads=1: TPS</code>（单位：<code>transactions/s</code>） — 最新 4.3370（较上次 +254.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=1: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 4.50
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [1.0577, 0.9406, 1.2233, 4.3370]
```

</details>

<a id="metric-sysbench-read-write-threads-256-p95-latency"></a>
<details>
<summary><code>sysbench read_write --threads=256: P95 latency</code>（单位：<code>ms</code>） — 最新 2.9993（较上次 +996.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path, g.line-plot-13 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-14 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-15 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=256: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 3.10
    line [0.2000, 0.2000, 0.2000, 0.2000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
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
    line [0.5520, 0.2835, 0.2735, 2.9993]
```

</details>

<a id="metric-sysbench-read-write-threads-256-qps"></a>
<details>
<summary><code>sysbench read_write --threads=256: QPS</code>（单位：<code>queries/s</code>） — 最新 2.1556（较上次 +786.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=256: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 2.30
    line [0.2000, 0.2000, 0.2000, 0.2000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000, 2.2000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5416, 0.2553, 0.2431, 2.1556]
```

</details>

<a id="metric-sysbench-read-write-threads-256-tps"></a>
<details>
<summary><code>sysbench read_write --threads=256: TPS</code>（单位：<code>transactions/s</code>） — 最新 2.1556（较上次 +786.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=256: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 2.30
    line [0.2000, 0.2000, 0.2000, 0.2000]
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000, 2.2000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5416, 0.2553, 0.2431, 2.1556]
```

</details>

<a id="metric-sysbench-read-write-threads-32-p95-latency"></a>
<details>
<summary><code>sysbench read_write --threads=32: P95 latency</code>（单位：<code>ms</code>） — 最新 2.7910（较上次 +265.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=32: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 2.90
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000, 2.6000]
    line [2.8000, 2.8000, 2.8000, 2.8000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4137, 0.8816, 0.7633, 2.7910]
```

</details>

<a id="metric-sysbench-read-write-threads-32-qps"></a>
<details>
<summary><code>sysbench read_write --threads=32: QPS</code>（单位：<code>queries/s</code>） — 最新 2.5467（较上次 +341.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=32: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 2.70
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000, 2.6000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4022, 0.6746, 0.5768, 2.5467]
```

</details>

<a id="metric-sysbench-read-write-threads-32-tps"></a>
<details>
<summary><code>sysbench read_write --threads=32: TPS</code>（单位：<code>transactions/s</code>） — 最新 2.5467（较上次 +341.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench read_write --threads=32: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 2.70
    line [0.4000, 0.4000, 0.4000, 0.4000]
    line [0.6000, 0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000, 2.6000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4022, 0.6746, 0.5768, 2.5467]
```

</details>

<a id="metric-sysbench-write-only-threads-128-p95-latency"></a>
<details>
<summary><code>sysbench write_only --threads=128: P95 latency</code>（单位：<code>ms</code>） — 最新 7.9318（较上次 +2503.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path, g.line-plot-13 path, g.line-plot-14 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-15 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-16 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=128: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 8.10
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [6.0000, 6.0000, 6.0000, 6.0000]
    line [6.5000, 6.5000, 6.5000, 6.5000]
    line [7.0000, 7.0000, 7.0000, 7.0000]
    line [7.5000, 7.5000, 7.5000, 7.5000]
    line [8.0000, 8.0000, 8.0000, 8.0000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.8504, 0.3456, 0.3047, 7.9318]
```

</details>

<a id="metric-sysbench-write-only-threads-128-qps"></a>
<details>
<summary><code>sysbench write_only --threads=128: QPS</code>（单位：<code>queries/s</code>） — 最新 6.2002（较上次 +1745.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=128: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 6.40
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [6.0000, 6.0000, 6.0000, 6.0000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4920, 0.4131, 0.3360, 6.2002]
```

</details>

<a id="metric-sysbench-write-only-threads-128-tps"></a>
<details>
<summary><code>sysbench write_only --threads=128: TPS</code>（单位：<code>transactions/s</code>） — 最新 6.2003（较上次 +1745.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=128: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 6.40
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [6.0000, 6.0000, 6.0000, 6.0000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4920, 0.4131, 0.3360, 6.2003]
```

</details>

<a id="metric-sysbench-write-only-threads-1-p95-latency"></a>
<details>
<summary><code>sysbench write_only --threads=1: P95 latency</code>（单位：<code>ms</code>） — 最新 8.5320（较上次 +323.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path, g.line-plot-13 path, g.line-plot-14 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-15 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-16 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=1: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 8.70
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [6.0000, 6.0000, 6.0000, 6.0000]
    line [6.5000, 6.5000, 6.5000, 6.5000]
    line [7.0000, 7.0000, 7.0000, 7.0000]
    line [7.5000, 7.5000, 7.5000, 7.5000]
    line [8.0000, 8.0000, 8.0000, 8.0000]
    line [8.5000, 8.5000, 8.5000, 8.5000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.6992, 1.0726, 2.0161, 8.5320]
```

</details>

<a id="metric-sysbench-write-only-threads-1-qps"></a>
<details>
<summary><code>sysbench write_only --threads=1: QPS</code>（单位：<code>queries/s</code>） — 最新 8.4945（较上次 +391.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path, g.line-plot-13 path, g.line-plot-14 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-15 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-16 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=1: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 8.60
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [6.0000, 6.0000, 6.0000, 6.0000]
    line [6.5000, 6.5000, 6.5000, 6.5000]
    line [7.0000, 7.0000, 7.0000, 7.0000]
    line [7.5000, 7.5000, 7.5000, 7.5000]
    line [8.0000, 8.0000, 8.0000, 8.0000]
    line [8.5000, 8.5000, 8.5000, 8.5000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7374, 1.1931, 1.7293, 8.4945]
```

</details>

<a id="metric-sysbench-write-only-threads-1-tps"></a>
<details>
<summary><code>sysbench write_only --threads=1: TPS</code>（单位：<code>transactions/s</code>） — 最新 8.4943（较上次 +391.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path, g.line-plot-13 path, g.line-plot-14 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-15 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-16 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=1: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 8.60
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [6.0000, 6.0000, 6.0000, 6.0000]
    line [6.5000, 6.5000, 6.5000, 6.5000]
    line [7.0000, 7.0000, 7.0000, 7.0000]
    line [7.5000, 7.5000, 7.5000, 7.5000]
    line [8.0000, 8.0000, 8.0000, 8.0000]
    line [8.5000, 8.5000, 8.5000, 8.5000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7374, 1.1931, 1.7293, 8.4943]
```

</details>

<a id="metric-sysbench-write-only-threads-256-p95-latency"></a>
<details>
<summary><code>sysbench write_only --threads=256: P95 latency</code>（单位：<code>ms</code>） — 最新 5.7350（较上次 +2074.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=256: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 5.90
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5826, 0.3159, 0.2638, 5.7350]
```

</details>

<a id="metric-sysbench-write-only-threads-256-qps"></a>
<details>
<summary><code>sysbench write_only --threads=256: QPS</code>（单位：<code>queries/s</code>） — 最新 11.4223（较上次 +3998.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path, g.line-plot-13 path, g.line-plot-14 path, g.line-plot-15 path, g.line-plot-16 path, g.line-plot-17 path, g.line-plot-18 path, g.line-plot-19 path, g.line-plot-20 path, g.line-plot-21 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-22 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-23 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=256: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 11.60
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [6.0000, 6.0000, 6.0000, 6.0000]
    line [6.5000, 6.5000, 6.5000, 6.5000]
    line [7.0000, 7.0000, 7.0000, 7.0000]
    line [7.5000, 7.5000, 7.5000, 7.5000]
    line [8.0000, 8.0000, 8.0000, 8.0000]
    line [8.5000, 8.5000, 8.5000, 8.5000]
    line [9.0000, 9.0000, 9.0000, 9.0000]
    line [9.5000, 9.5000, 9.5000, 9.5000]
    line [10.0000, 10.0000, 10.0000, 10.0000]
    line [10.5000, 10.5000, 10.5000, 10.5000]
    line [11.0000, 11.0000, 11.0000, 11.0000]
    line [11.5000, 11.5000, 11.5000, 11.5000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5107, 0.3426, 0.2787, 11.4223]
```

</details>

<a id="metric-sysbench-write-only-threads-256-tps"></a>
<details>
<summary><code>sysbench write_only --threads=256: TPS</code>（单位：<code>transactions/s</code>） — 最新 11.4223（较上次 +3998.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path, g.line-plot-13 path, g.line-plot-14 path, g.line-plot-15 path, g.line-plot-16 path, g.line-plot-17 path, g.line-plot-18 path, g.line-plot-19 path, g.line-plot-20 path, g.line-plot-21 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-22 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-23 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=256: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 11.60
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [6.0000, 6.0000, 6.0000, 6.0000]
    line [6.5000, 6.5000, 6.5000, 6.5000]
    line [7.0000, 7.0000, 7.0000, 7.0000]
    line [7.5000, 7.5000, 7.5000, 7.5000]
    line [8.0000, 8.0000, 8.0000, 8.0000]
    line [8.5000, 8.5000, 8.5000, 8.5000]
    line [9.0000, 9.0000, 9.0000, 9.0000]
    line [9.5000, 9.5000, 9.5000, 9.5000]
    line [10.0000, 10.0000, 10.0000, 10.0000]
    line [10.5000, 10.5000, 10.5000, 10.5000]
    line [11.0000, 11.0000, 11.0000, 11.0000]
    line [11.5000, 11.5000, 11.5000, 11.5000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.5107, 0.3426, 0.2787, 11.4223]
```

</details>

<a id="metric-sysbench-write-only-threads-32-p95-latency"></a>
<details>
<summary><code>sysbench write_only --threads=32: P95 latency</code>（单位：<code>ms</code>） — 最新 6.9866（较上次 +1165.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-13 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-14 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=32: P95 latency"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 7.10
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [6.0000, 6.0000, 6.0000, 6.0000]
    line [6.5000, 6.5000, 6.5000, 6.5000]
    line [7.0000, 7.0000, 7.0000, 7.0000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4528, 0.8353, 0.5520, 6.9866]
```

</details>

<a id="metric-sysbench-write-only-threads-32-qps"></a>
<details>
<summary><code>sysbench write_only --threads=32: QPS</code>（单位：<code>queries/s</code>） — 最新 5.6216（较上次 +549.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=32: QPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 5.80
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4466, 0.9646, 0.8653, 5.6216]
```

</details>

<a id="metric-sysbench-write-only-threads-32-tps"></a>
<details>
<summary><code>sysbench write_only --threads=32: TPS</code>（单位：<code>transactions/s</code>） — 最新 5.6216（较上次 +549.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sysbench write_only --threads=32: TPS"
    x-axis ["10-13", "10-29", "11-13", "12-14"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 5.80
    line [0.5000, 0.5000, 0.5000, 0.5000]
    line [1.5000, 1.5000, 1.5000, 1.5000]
    line [2.0000, 2.0000, 2.0000, 2.0000]
    line [2.5000, 2.5000, 2.5000, 2.5000]
    line [3.0000, 3.0000, 3.0000, 3.0000]
    line [3.5000, 3.5000, 3.5000, 3.5000]
    line [4.0000, 4.0000, 4.0000, 4.0000]
    line [4.5000, 4.5000, 4.5000, 4.5000]
    line [5.0000, 5.0000, 5.0000, 5.0000]
    line [5.5000, 5.5000, 5.5000, 5.5000]
    line [1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4466, 0.9646, 0.8653, 5.6216]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-23 00:33` | — | `optimized` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/optimized/2026-12-23-00-33-03_51072049833-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/51072049833) |
| `2026-12-22 21:26` | — | `optimized` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/optimized/2026-12-22-21-26-37_51034895985-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/51034895985) |
| `2026-12-17 04:24` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/optimized/2026-12-17-04-24-31_49880009840-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49880009840) |
| `2026-12-14 11:32` | [`12-14`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**3.8658** | +519.0% | 36 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/2026-12-14-11-32-53_49192191463-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49192191463) |
| `2026-12-10 04:45` | — | `optimized` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/optimized/2026-12-10-04-45-39_48333229845-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/48333229845) |
| `2026-12-03 17:27` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/2026-12-03-17-27-56_47063510718-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47063510718) |
| `2026-11-26 18:23` | — | `optimized` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/optimized/2026-11-26-18-23-21_45773296271-2/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/45773296271) |
| `2026-11-13 16:32` | [`11-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.6245** | +8.3% | 36 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/2026-11-13-16-32-01_43380442396-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43380442396) |
| `2026-10-29 09:02` | [`10-29`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.5766** | -2.8% | 36 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/2026-10-29-09-02-40_40797799083-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/40797799083) |
| `2026-10-29 08:54` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/2026-10-29-08-54-41_40652804056-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/40652804056) |
| `2026-10-28 14:57` | — | `base` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/2026-10-28-14-57-35_40628396799-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/40628396799) |
| `2026-10-13 19:22` | [`10-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.5932** | — | 36 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/mysql/8.0.43/2026-10-13-19-22-04_38382776346-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/38382776346) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
