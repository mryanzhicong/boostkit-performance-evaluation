# brpc `1.17.0` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`BaseLibsAndAcceleration` / 基础库&加速库
> - **当前 Base 基线**：🟢&nbsp;**1.2745**（较上次：+40.5%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 7 次（有效 Base 双架构对比 6 次）
> - **更新时间**：`2026-12-26 13:38:22 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "brpc 1.17.0 Overall Base Score"
    x-axis ["08-24", "08-26", "09-08", "10-12", "11-08", "11-13"]
    y-axis "Score (aarch64 / x86_64)" 0.10 --> 1.90
    line [0.2000, 0.2000, 0.2000, 0.2000, 0.2000, 0.2000]
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000, 1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000, 1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000, 1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000, 1.8000, 1.8000, 1.8000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7192, 0.7250, 0.2543, 1.7533, 0.9071, 1.2745]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 47 项）

<a id="metric-attachment-0b-avg-latency"></a>
<details>
<summary><code>attachment_0B_avg_latency</code>（单位：<code>us</code>） — 最新 0.7644（较上次 +37.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_0B_avg_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
    line [0.4500, 0.4500, 0.4500]
    line [0.5000, 0.5000, 0.5000]
    line [0.5500, 0.5500, 0.5500]
    line [0.6000, 0.6000, 0.6000]
    line [0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.0000, 1.0000, 1.0000]
    line [0.8910, 0.5566, 0.7644]
```

</details>

<a id="metric-attachment-0b-p90-latency"></a>
<details>
<summary><code>attachment_0B_p90_latency</code>（单位：<code>us</code>） — 最新 0.7545（较上次 +50.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_0B_p90_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
    line [0.4500, 0.4500, 0.4500]
    line [0.5000, 0.5000, 0.5000]
    line [0.5500, 0.5500, 0.5500]
    line [0.6000, 0.6000, 0.6000]
    line [0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.0000, 1.0000, 1.0000]
    line [0.9142, 0.5008, 0.7545]
```

</details>

<a id="metric-attachment-0b-p999-latency"></a>
<details>
<summary><code>attachment_0B_p999_latency</code>（单位：<code>us</code>） — 最新 0.6729（较上次 +81.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_0B_p999_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.40
    line [0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.0000, 1.0000, 1.0000]
    line [1.2256, 0.3716, 0.6729]
```

</details>

<a id="metric-attachment-0b-p99-latency"></a>
<details>
<summary><code>attachment_0B_p99_latency</code>（单位：<code>us</code>） — 最新 0.7482（较上次 +66.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_0B_p99_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.20
    line [0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.0000, 1.0000, 1.0000]
    line [1.0241, 0.4500, 0.7482]
```

</details>

<a id="metric-attachment-0b-qps"></a>
<details>
<summary><code>attachment_0B_qps</code>（单位：<code>requests/s</code>） — 最新 0.8105（较上次 +38.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_0B_qps"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
    line [0.4500, 0.4500, 0.4500]
    line [0.5000, 0.5000, 0.5000]
    line [0.5500, 0.5500, 0.5500]
    line [0.6000, 0.6000, 0.6000]
    line [0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.0000, 1.0000, 1.0000]
    line [0.9247, 0.5842, 0.8105]
```

</details>

<a id="metric-attachment-102400b-avg-latency"></a>
<details>
<summary><code>attachment_102400B_avg_latency</code>（单位：<code>us</code>） — 最新 1.3622（较上次 +18.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_102400B_avg_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.0000, 1.0000, 1.0000]
    line [1.6891, 1.1455, 1.3622]
```

</details>

<a id="metric-attachment-102400b-p90-latency"></a>
<details>
<summary><code>attachment_102400B_p90_latency</code>（单位：<code>us</code>） — 最新 1.3294（较上次 +21.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_102400B_p90_latency"
    x-axis ["10-12", "11-08", "11-13"]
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
    line [1.8669, 1.0906, 1.3294]
```

</details>

<a id="metric-attachment-102400b-p999-latency"></a>
<details>
<summary><code>attachment_102400B_p999_latency</code>（单位：<code>us</code>） — 最新 1.6026（较上次 +65.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_102400B_p999_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 2.70
    line [1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000]
    line [1.0000, 1.0000, 1.0000]
    line [2.5856, 0.9690, 1.6026]
```

</details>

<a id="metric-attachment-102400b-p99-latency"></a>
<details>
<summary><code>attachment_102400B_p99_latency</code>（单位：<code>us</code>） — 最新 1.4324（较上次 +27.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-13 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-14 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_102400B_p99_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.40
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.8000, 1.8000, 1.8000]
    line [1.9000, 1.9000, 1.9000]
    line [2.0000, 2.0000, 2.0000]
    line [2.1000, 2.1000, 2.1000]
    line [2.2000, 2.2000, 2.2000]
    line [2.3000, 2.3000, 2.3000]
    line [1.0000, 1.0000, 1.0000]
    line [2.2223, 1.1221, 1.4324]
```

</details>

<a id="metric-attachment-102400b-qps"></a>
<details>
<summary><code>attachment_102400B_qps</code>（单位：<code>requests/s</code>） — 最新 1.2966（较上次 +13.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_102400B_qps"
    x-axis ["10-12", "11-08", "11-13"]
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
    line [1.7835, 1.1456, 1.2966]
```

</details>

<a id="metric-attachment-102400b-throughput"></a>
<details>
<summary><code>attachment_102400B_throughput</code>（单位：<code>MB/s</code>） — 最新 1.2966（较上次 +13.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_102400B_throughput"
    x-axis ["10-12", "11-08", "11-13"]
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
    line [1.7835, 1.1456, 1.2966]
```

</details>

<a id="metric-attachment-1024b-avg-latency"></a>
<details>
<summary><code>attachment_1024B_avg_latency</code>（单位：<code>us</code>） — 最新 1.0697（较上次 +61.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1024B_avg_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.90
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.8000, 1.8000, 1.8000]
    line [1.0000, 1.0000, 1.0000]
    line [1.7128, 0.6621, 1.0697]
```

</details>

<a id="metric-attachment-1024b-p90-latency"></a>
<details>
<summary><code>attachment_1024B_p90_latency</code>（单位：<code>us</code>） — 最新 1.0865（较上次 +91.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1024B_p90_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 2.30
    line [0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000]
    line [1.0000, 1.0000, 1.0000]
    line [2.1264, 0.5681, 1.0865]
```

</details>

<a id="metric-attachment-1024b-p999-latency"></a>
<details>
<summary><code>attachment_1024B_p999_latency</code>（单位：<code>us</code>） — 最新 0.6523（较上次 +42.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-13 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-14 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1024B_p999_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 3.20
    line [0.4000, 0.4000, 0.4000]
    line [0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000]
    line [2.8000, 2.8000, 2.8000]
    line [3.0000, 3.0000, 3.0000]
    line [1.0000, 1.0000, 1.0000]
    line [3.0272, 0.4574, 0.6523]
```

</details>

<a id="metric-attachment-1024b-p99-latency"></a>
<details>
<summary><code>attachment_1024B_p99_latency</code>（单位：<code>us</code>） — 最新 1.0652（较上次 +105.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1024B_p99_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 2.80
    line [0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000]
    line [1.0000, 1.0000, 1.0000]
    line [2.6356, 0.5174, 1.0652]
```

</details>

<a id="metric-attachment-1024b-qps"></a>
<details>
<summary><code>attachment_1024B_qps</code>（单位：<code>requests/s</code>） — 最新 1.0508（较上次 +59.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1024B_qps"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.70
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.0000, 1.0000, 1.0000]
    line [1.5423, 0.6596, 1.0508]
```

</details>

<a id="metric-attachment-1024b-throughput"></a>
<details>
<summary><code>attachment_1024B_throughput</code>（单位：<code>MB/s</code>） — 最新 1.0508（较上次 +59.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1024B_throughput"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.70
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.0000, 1.0000, 1.0000]
    line [1.5423, 0.6596, 1.0508]
```

</details>

<a id="metric-attachment-1048576b-avg-latency"></a>
<details>
<summary><code>attachment_1048576B_avg_latency</code>（单位：<code>us</code>） — 最新 1.1194（较上次 +44.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1048576B_avg_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.60
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.0000, 1.0000, 1.0000]
    line [1.4548, 0.7730, 1.1194]
```

</details>

<a id="metric-attachment-1048576b-p90-latency"></a>
<details>
<summary><code>attachment_1048576B_p90_latency</code>（单位：<code>us</code>） — 最新 1.0381（较上次 +50.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1048576B_p90_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.70
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.0000, 1.0000, 1.0000]
    line [1.5364, 0.6883, 1.0381]
```

</details>

<a id="metric-attachment-1048576b-p999-latency"></a>
<details>
<summary><code>attachment_1048576B_p999_latency</code>（单位：<code>us</code>） — 最新 0.9742（较上次 +20.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1048576B_p999_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.80
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.0000, 1.0000, 1.0000]
    line [1.6543, 0.8065, 0.9742]
```

</details>

<a id="metric-attachment-1048576b-p99-latency"></a>
<details>
<summary><code>attachment_1048576B_p99_latency</code>（单位：<code>us</code>） — 最新 0.9802（较上次 +41.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1048576B_p99_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.80
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.0000, 1.0000, 1.0000]
    line [1.6907, 0.6906, 0.9802]
```

</details>

<a id="metric-attachment-1048576b-qps"></a>
<details>
<summary><code>attachment_1048576B_qps</code>（单位：<code>requests/s</code>） — 最新 1.0912（较上次 +41.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1048576B_qps"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.60
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.0000, 1.0000, 1.0000]
    line [1.4903, 0.7736, 1.0912]
```

</details>

<a id="metric-attachment-1048576b-throughput"></a>
<details>
<summary><code>attachment_1048576B_throughput</code>（单位：<code>MB/s</code>） — 最新 1.0912（较上次 +41.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_1048576B_throughput"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.60
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.0000, 1.0000, 1.0000]
    line [1.4903, 0.7736, 1.0912]
```

</details>

<a id="metric-attachment-204800b-avg-latency"></a>
<details>
<summary><code>attachment_204800B_avg_latency</code>（单位：<code>us</code>） — 最新 1.5037（较上次 +27.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_204800B_avg_latency"
    x-axis ["10-12", "11-08", "11-13"]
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
    line [1.7798, 1.1804, 1.5037]
```

</details>

<a id="metric-attachment-204800b-p90-latency"></a>
<details>
<summary><code>attachment_204800B_p90_latency</code>（单位：<code>us</code>） — 最新 1.5706（较上次 +32.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_204800B_p90_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.10
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.8000, 1.8000, 1.8000]
    line [1.9000, 1.9000, 1.9000]
    line [2.0000, 2.0000, 2.0000]
    line [1.0000, 1.0000, 1.0000]
    line [1.9534, 1.1829, 1.5706]
```

</details>

<a id="metric-attachment-204800b-p999-latency"></a>
<details>
<summary><code>attachment_204800B_p999_latency</code>（单位：<code>us</code>） — 最新 1.4437（较上次 +18.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_204800B_p999_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.80
    line [1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000]
    line [1.0000, 1.0000, 1.0000]
    line [2.6575, 1.2232, 1.4437]
```

</details>

<a id="metric-attachment-204800b-p99-latency"></a>
<details>
<summary><code>attachment_204800B_p99_latency</code>（单位：<code>us</code>） — 最新 1.6110（较上次 +36.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-13 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-14 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_204800B_p99_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.40
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.8000, 1.8000, 1.8000]
    line [1.9000, 1.9000, 1.9000]
    line [2.0000, 2.0000, 2.0000]
    line [2.1000, 2.1000, 2.1000]
    line [2.2000, 2.2000, 2.2000]
    line [2.3000, 2.3000, 2.3000]
    line [1.0000, 1.0000, 1.0000]
    line [2.2837, 1.1782, 1.6110]
```

</details>

<a id="metric-attachment-204800b-qps"></a>
<details>
<summary><code>attachment_204800B_qps</code>（单位：<code>requests/s</code>） — 最新 1.5933（较上次 +36.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_204800B_qps"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.0000, 1.0000, 1.0000]
    line [1.6991, 1.1690, 1.5933]
```

</details>

<a id="metric-attachment-204800b-throughput"></a>
<details>
<summary><code>attachment_204800B_throughput</code>（单位：<code>MB/s</code>） — 最新 1.5933（较上次 +36.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_204800B_throughput"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.0000, 1.0000, 1.0000]
    line [1.6991, 1.1690, 1.5933]
```

</details>

<a id="metric-attachment-4096b-avg-latency"></a>
<details>
<summary><code>attachment_4096B_avg_latency</code>（单位：<code>us</code>） — 最新 1.4008（较上次 +38.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_4096B_avg_latency"
    x-axis ["10-12", "11-08", "11-13"]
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
    line [1.3336, 1.0133, 1.4008]
```

</details>

<a id="metric-attachment-4096b-p90-latency"></a>
<details>
<summary><code>attachment_4096B_p90_latency</code>（单位：<code>us</code>） — 最新 1.4255（较上次 +53.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_4096B_p90_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.60
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.0000, 1.0000, 1.0000]
    line [1.4131, 0.9293, 1.4255]
```

</details>

<a id="metric-attachment-4096b-p999-latency"></a>
<details>
<summary><code>attachment_4096B_p999_latency</code>（单位：<code>us</code>） — 最新 1.4682（较上次 +81.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_4096B_p999_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 2.00
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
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
    line [1.8094, 0.8086, 1.4682]
```

</details>

<a id="metric-attachment-4096b-p99-latency"></a>
<details>
<summary><code>attachment_4096B_p99_latency</code>（单位：<code>us</code>） — 最新 1.4320（较上次 +62.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_4096B_p99_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.80
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.0000, 1.0000, 1.0000]
    line [1.6923, 0.8809, 1.4320]
```

</details>

<a id="metric-attachment-4096b-qps"></a>
<details>
<summary><code>attachment_4096B_qps</code>（单位：<code>requests/s</code>） — 最新 1.4068（较上次 +39.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_4096B_qps"
    x-axis ["10-12", "11-08", "11-13"]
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
    line [1.3218, 1.0107, 1.4068]
```

</details>

<a id="metric-attachment-4096b-throughput"></a>
<details>
<summary><code>attachment_4096B_throughput</code>（单位：<code>MB/s</code>） — 最新 1.4068（较上次 +39.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_4096B_throughput"
    x-axis ["10-12", "11-08", "11-13"]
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
    line [1.3218, 1.0107, 1.4068]
```

</details>

<a id="metric-attachment-8192b-avg-latency"></a>
<details>
<summary><code>attachment_8192B_avg_latency</code>（单位：<code>us</code>） — 最新 2.0101（较上次 +55.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8192B_avg_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.20
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.8000, 1.8000, 1.8000]
    line [1.9000, 1.9000, 1.9000]
    line [2.0000, 2.0000, 2.0000]
    line [2.1000, 2.1000, 2.1000]
    line [1.0000, 1.0000, 1.0000]
    line [1.5872, 1.2908, 2.0101]
```

</details>

<a id="metric-attachment-8192b-p90-latency"></a>
<details>
<summary><code>attachment_8192B_p90_latency</code>（单位：<code>us</code>） — 最新 1.7210（较上次 +47.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8192B_p90_latency"
    x-axis ["10-12", "11-08", "11-13"]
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
    line [1.6326, 1.1689, 1.7210]
```

</details>

<a id="metric-attachment-8192b-p999-latency"></a>
<details>
<summary><code>attachment_8192B_p999_latency</code>（单位：<code>us</code>） — 最新 1.6201（较上次 +139.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8192B_p999_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 2.10
    line [0.6000, 0.6000, 0.6000]
    line [0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000]
    line [1.0000, 1.0000, 1.0000]
    line [1.9702, 0.6762, 1.6201]
```

</details>

<a id="metric-attachment-8192b-p99-latency"></a>
<details>
<summary><code>attachment_8192B_p99_latency</code>（单位：<code>us</code>） — 最新 1.6696（较上次 +53.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8192B_p99_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.10
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.8000, 1.8000, 1.8000]
    line [1.9000, 1.9000, 1.9000]
    line [2.0000, 2.0000, 2.0000]
    line [1.0000, 1.0000, 1.0000]
    line [1.9285, 1.0903, 1.6696]
```

</details>

<a id="metric-attachment-8192b-qps"></a>
<details>
<summary><code>attachment_8192B_qps</code>（单位：<code>requests/s</code>） — 最新 1.9850（较上次 +55.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8192B_qps"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.10
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.8000, 1.8000, 1.8000]
    line [1.9000, 1.9000, 1.9000]
    line [2.0000, 2.0000, 2.0000]
    line [1.0000, 1.0000, 1.0000]
    line [1.5273, 1.2732, 1.9850]
```

</details>

<a id="metric-attachment-8192b-throughput"></a>
<details>
<summary><code>attachment_8192B_throughput</code>（单位：<code>MB/s</code>） — 最新 1.9850（较上次 +55.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8192B_throughput"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.10
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.8000, 1.8000, 1.8000]
    line [1.9000, 1.9000, 1.9000]
    line [2.0000, 2.0000, 2.0000]
    line [1.0000, 1.0000, 1.0000]
    line [1.5273, 1.2732, 1.9850]
```

</details>

<a id="metric-attachment-8388608b-avg-latency"></a>
<details>
<summary><code>attachment_8388608B_avg_latency</code>（单位：<code>us</code>） — 最新 1.1962（较上次 +11.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8388608B_avg_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.0000, 1.0000, 1.0000]
    line [1.6630, 1.0753, 1.1962]
```

</details>

<a id="metric-attachment-8388608b-p90-latency"></a>
<details>
<summary><code>attachment_8388608B_p90_latency</code>（单位：<code>us</code>） — 最新 1.1460（较上次 +10.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8388608B_p90_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.30
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.8000, 1.8000, 1.8000]
    line [1.9000, 1.9000, 1.9000]
    line [2.0000, 2.0000, 2.0000]
    line [2.1000, 2.1000, 2.1000]
    line [2.2000, 2.2000, 2.2000]
    line [1.0000, 1.0000, 1.0000]
    line [2.1894, 1.0331, 1.1460]
```

</details>

<a id="metric-attachment-8388608b-p999-latency"></a>
<details>
<summary><code>attachment_8388608B_p999_latency</code>（单位：<code>us</code>） — 最新 0.9691（较上次 +10.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8388608B_p999_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 2.70
    line [0.8000, 0.8000, 0.8000]
    line [1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000]
    line [1.0000, 1.0000, 1.0000]
    line [2.5796, 0.8759, 0.9691]
```

</details>

<a id="metric-attachment-8388608b-p99-latency"></a>
<details>
<summary><code>attachment_8388608B_p99_latency</code>（单位：<code>us</code>） — 最新 1.0416（较上次 +9.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8388608B_p99_latency"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 2.80
    line [1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000]
    line [1.0000, 1.0000, 1.0000]
    line [2.6900, 0.9549, 1.0416]
```

</details>

<a id="metric-attachment-8388608b-qps"></a>
<details>
<summary><code>attachment_8388608B_qps</code>（单位：<code>requests/s</code>） — 最新 1.1802（较上次 +14.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8388608B_qps"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.0000, 1.0000, 1.0000]
    line [1.6655, 1.0278, 1.1802]
```

</details>

<a id="metric-attachment-8388608b-throughput"></a>
<details>
<summary><code>attachment_8388608B_throughput</code>（单位：<code>MB/s</code>） — 最新 1.1802（较上次 +14.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "attachment_8388608B_throughput"
    x-axis ["10-12", "11-08", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.7000, 1.7000, 1.7000]
    line [1.0000, 1.0000, 1.0000]
    line [1.6655, 1.0278, 1.1802]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-13 09:08` | [`11-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.2745** | +40.5% | 47 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/brpc/1.17.0/2026-11-13-09-08-34_43340642247-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43340642247) |
| `2026-11-08 17:24` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9071** | -48.3% | 47 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/brpc/1.17.0/2026-11-08-17-24-44_42465954471-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42465954471) |
| `2026-10-12 09:24` | [`10-12`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.7533** | +589.4% | 47 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/brpc/1.17.0/2026-10-12-09-24-39_38190713660-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/38190713660) |
| `2026-09-08 17:32` | — | `base` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/brpc/1.17.0/2026-09-08-17-32-01_34210279072-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/34210279072) |
| `2026-09-08 10:54` | [`09-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.2543** | -64.9% | 9 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/brpc/1.17.0/2026-09-08-10-54-26_34180106200-2/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/34180106200) |
| `2026-08-26 15:01` | [`08-26`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7250** | +0.8% | 9 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/brpc/1.17.0/2026-08-26-15-01-00_32940485660-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32940485660) |
| `2026-08-24 11:33` | [`08-24`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7192** | — | 9 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/brpc/1.17.0/2026-08-24-11-33-13_32686678518-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32686678518) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
