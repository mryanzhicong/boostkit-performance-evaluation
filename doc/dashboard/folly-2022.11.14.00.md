# folly `2022.11.14.00` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`BaseLibsAndAcceleration` / 基础库&加速库
> - **当前 Base 基线**：🔴&nbsp;**0.8048**（较上次：+6.7%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 2 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "folly 2022.11.14.00 Overall Base Score"
    x-axis ["11-07", "11-13"]
    y-axis "Score (aarch64 / x86_64)" 0.60 --> 1.10
    line [0.6500, 0.6500]
    line [0.7000, 0.7000]
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.7543, 0.8048]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 560 项）

<a id="metric-binary-payload-payload-1024b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 1.0588（较上次 -6.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1282, 1.0588]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 1.0588（较上次 -6.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1282, 1.0588]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 1.0657（较上次 -5.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1238, 1.0657]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.5668（较上次 -38.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.9277, 0.5668]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5076（较上次 -39.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.8429, 0.5076]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5075（较上次 -39.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.8429, 0.5075]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5087（较上次 -39.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.8439, 0.5087]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6303（较上次 -25.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.8444, 0.6303]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5810（较上次 -5.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.6172, 0.5810]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5810（较上次 -5.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.6172, 0.5810]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5811（较上次 -4.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.6058, 0.5811]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6802（较上次 +561.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1029, 0.6802]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5725（较上次 -8.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.6262, 0.5725]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5725（较上次 -8.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.6262, 0.5725]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5596（较上次 -10.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.6260, 0.5596]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.2842（较上次 -39.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.4658, 0.2842]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.8078（较上次 +233.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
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
    line [0.2420, 0.8078]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.8078（较上次 +233.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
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
    line [0.2420, 0.8078]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.8133（较上次 +247.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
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
    line [0.2339, 0.8133]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9674（较上次 +643.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1301, 0.9674]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.8175（较上次 +67.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4881, 0.8175]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.8175（较上次 +67.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4881, 0.8175]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.8195（较上次 +73.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4723, 0.8195]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9422（较上次 +223.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.2909, 0.9422]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.4884（较上次 +17.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4145, 0.4884]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 0.9999（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 0.9999]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.4884（较上次 +17.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4145, 0.4884]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.4874（较上次 +18.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4103, 0.4874]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9753（较上次 +2.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9540, 0.9753]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6137（较上次 +3.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5946, 0.6137]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6137（较上次 +3.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5946, 0.6137]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6065（较上次 -0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6078, 0.6065]
```

</details>

<a id="metric-binary-payload-payload-1024b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9681（较上次 +1.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9503, 0.9681]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9719（较上次 -40.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.80
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.0000, 1.0000]
    line [1.6448, 0.9719]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9719（较上次 -40.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.80
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.0000, 1.0000]
    line [1.6448, 0.9719]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9718（较上次 -40.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.80
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.0000, 1.0000]
    line [1.6450, 0.9718]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.8316（较上次 -43.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.60
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.0000, 1.0000]
    line [1.4772, 0.8316]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 1.2026（较上次 -13.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.50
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
    line [1.3939, 1.2026]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 1.2026（较上次 -13.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.50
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
    line [1.3939, 1.2026]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 1.2025（较上次 -13.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.50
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
    line [1.3938, 1.2025]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9521（较上次 -30.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.50
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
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
    line [1.3722, 0.9521]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9753（较上次 +12.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8702, 0.9753]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9753（较上次 +12.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8702, 0.9753]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9752（较上次 +12.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8703, 0.9752]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6821（较上次 -10.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.7623, 0.6821]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 1.0085（较上次 +8.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9316, 1.0085]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 1.0085（较上次 +8.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9316, 1.0085]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 1.0085（较上次 +8.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9314, 1.0085]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.3568（较上次 +3.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3453, 0.3568]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5089（较上次 +43.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3554, 0.5089]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5089（较上次 +43.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3554, 0.5089]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5089（较上次 +43.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3551, 0.5089]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.4281（较上次 +226.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1312, 0.4281]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6791（较上次 +24.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5462, 0.6791]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6791（较上次 +24.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5462, 0.6791]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6795（较上次 +24.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5458, 0.6795]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.7805（较上次 +187.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.2715, 0.7805]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.4559（较上次 +21.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3763, 0.4559]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.4559（较上次 +21.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3763, 0.4559]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.4563（较上次 +21.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3761, 0.4563]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9240（较上次 +1.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9119, 0.9240]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6773（较上次 +39.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4868, 0.6773]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6773（较上次 +39.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4868, 0.6773]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6781（较上次 +39.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4868, 0.6781]
```

</details>

<a id="metric-binary-payload-payload-16384b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 1.0479（较上次 +15.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9073, 1.0479]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9498（较上次 -11.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0774, 0.9498]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9499（较上次 -11.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0772, 0.9499]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9502（较上次 -11.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0728, 0.9502]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9507（较上次 -4.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9986, 0.9507]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 1.0198（较上次 +101.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.20
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.0000, 1.0000]
    line [0.5060, 1.0198]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 1.0201（较上次 +101.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.20
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.0000, 1.0000]
    line [0.5058, 1.0201]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 1.0197（较上次 +101.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.20
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.0000, 1.0000]
    line [0.5065, 1.0197]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 1.0192（较上次 +92.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.20
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.0000, 1.0000]
    line [0.5309, 1.0192]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6574（较上次 +7.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6109, 0.6574]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6574（较上次 +7.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6109, 0.6574]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6574（较上次 +6.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6163, 0.6574]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.1270（较上次 -62.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.3406, 0.1270]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5979（较上次 -20.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.7523, 0.5979]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5978（较上次 -20.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.7523, 0.5978]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5979（较上次 -20.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.7522, 0.5979]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6868（较上次 -65.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 2.10
    line [0.6000, 0.6000]
    line [0.8000, 0.8000]
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [1.0000, 1.0000]
    line [1.9782, 0.6868]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6835（较上次 +142.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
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
    line [0.2818, 0.6835]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6834（较上次 +142.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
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
    line [0.2818, 0.6834]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6696（较上次 +146.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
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
    line [0.2713, 0.6696]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9747（较上次 +665.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1273, 0.9747]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6189（较上次 +2.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6054, 0.6189]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6189（较上次 +2.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6055, 0.6189]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6095（较上次 +0.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6048, 0.6095]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9639（较上次 +6.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9097, 0.9639]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6104（较上次 +39.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4375, 0.6104]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6105（较上次 +39.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4375, 0.6105]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6105（较上次 +41.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4324, 0.6105]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9791（较上次 +1.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9646, 0.9791]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7656（较上次 +25.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6103, 0.7656]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7656（较上次 +25.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6103, 0.7656]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7879（较上次 +30.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6045, 0.7879]
```

</details>

<a id="metric-binary-payload-payload-256b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9685（较上次 +3.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=256B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9338, 0.9685]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7462（较上次 -37.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.30
    line [0.6500, 0.6500]
    line [0.7000, 0.7000]
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1911, 0.7462]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7462（较上次 -37.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.30
    line [0.6500, 0.6500]
    line [0.7000, 0.7000]
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1911, 0.7462]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7460（较上次 -37.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.30
    line [0.6500, 0.6500]
    line [0.7000, 0.7000]
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1907, 0.7460]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.7037（较上次 -35.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.20
    line [0.6500, 0.6500]
    line [0.7000, 0.7000]
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0833, 0.7037]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7998（较上次 -34.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.40
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2158, 0.7998]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7998（较上次 -34.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.40
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2158, 0.7998]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7998（较上次 -34.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.40
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2159, 0.7998]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.7462（较上次 -22.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.9573, 0.7462]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6371（较上次 +58.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4013, 0.6371]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6371（较上次 +58.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4013, 0.6371]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6370（较上次 +58.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4010, 0.6370]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6852（较上次 +191.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.2347, 0.6852]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5476（较上次 +13.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4845, 0.5476]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5476（较上次 +13.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4845, 0.5476]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5474（较上次 +13.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4840, 0.5474]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.1982（较上次 -52.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.4146, 0.1982]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.4545（较上次 +3.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4391, 0.4545]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.4545（较上次 +3.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4391, 0.4545]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.4543（较上次 +3.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4387, 0.4543]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9167（较上次 +8.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8417, 0.9167]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7297（较上次 +11.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6549, 0.7297]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7297（较上次 +11.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6549, 0.7297]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7293（较上次 +11.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6555, 0.7293]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9166（较上次 +1.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8999, 0.9166]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5107（较上次 +18.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4307, 0.5107]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5107（较上次 +18.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4307, 0.5107]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5103（较上次 +18.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4302, 0.5103]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9666（较上次 +4.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9246, 0.9666]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6744（较上次 +6.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6351, 0.6744]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6744（较上次 +6.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6351, 0.6744]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6744（较上次 +6.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6348, 0.6744]
```

</details>

<a id="metric-binary-payload-payload-4096b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9694（较上次 +4.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9251, 0.9694]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9319（较上次 -27.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.40
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2922, 0.9319]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9319（较上次 -27.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.40
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2922, 0.9319]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9320（较上次 -27.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.40
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2918, 0.9320]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.7680（较上次 -33.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.30
    line [0.6500, 0.6500]
    line [0.7000, 0.7000]
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1501, 0.7680]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 1.2149（较上次 -15.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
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
    line [1.4442, 1.2149]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 1.2149（较上次 -15.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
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
    line [1.4442, 1.2149]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 1.2149（较上次 -15.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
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
    line [1.4441, 1.2149]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.7847（较上次 -39.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.50
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.0000, 1.0000]
    line [1.3067, 0.7847]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7803（较上次 +14.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6830, 0.7803]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7803（较上次 +14.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6830, 0.7803]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7803（较上次 +14.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6830, 0.7803]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.7209（较上次 +38.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5212, 0.7209]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.8598（较上次 +6.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8042, 0.8598]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.8598（较上次 +6.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8042, 0.8598]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.8598（较上次 +6.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8041, 0.8598]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6621（较上次 +0.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6560, 0.6621]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.4080（较上次 -7.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4422, 0.4080]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.4080（较上次 -7.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4422, 0.4080]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.4077（较上次 -7.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4416, 0.4077]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.5719（较上次 -30.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.8264, 0.5719]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9676（较上次 +85.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5229, 0.9676]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9966, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9676（较上次 +85.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5229, 0.9676]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9677（较上次 +83.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5274, 0.9677]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 1.1482（较上次 +49.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.30
    line [0.6500, 0.6500]
    line [0.7000, 0.7000]
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [0.7668, 1.1482]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5000（较上次 +30.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3834, 0.5000]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5000（较上次 +30.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3834, 0.5000]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.4990（较上次 +30.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3829, 0.4990]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9509（较上次 +4.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9113, 0.9509]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6711（较上次 +19.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5627, 0.6711]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6711（较上次 +19.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5627, 0.6711]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6715（较上次 +19.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5626, 0.6715]
```

</details>

<a id="metric-binary-payload-payload-8192b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9751（较上次 +5.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "binary payload / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9277, 0.9751]
```

</details>

<a id="metric-double-payload-512b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9333（较上次 -22.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.40
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2028, 0.9333]
```

</details>

<a id="metric-double-payload-512b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-double-payload-512b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9333（较上次 -22.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.40
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2028, 0.9333]
```

</details>

<a id="metric-double-payload-512b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9359（较上次 -22.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.40
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2045, 0.9359]
```

</details>

<a id="metric-double-payload-512b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6126（较上次 -37.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.9867, 0.6126]
```

</details>

<a id="metric-double-payload-512b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7336（较上次 -40.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.40
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2260, 0.7336]
```

</details>

<a id="metric-double-payload-512b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-double-payload-512b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7336（较上次 -40.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.40
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2259, 0.7336]
```

</details>

<a id="metric-double-payload-512b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7344（较上次 -40.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.40
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2263, 0.7344]
```

</details>

<a id="metric-double-payload-512b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6534（较上次 -47.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.40
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2456, 0.6534]
```

</details>

<a id="metric-double-payload-512b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 1.2692（较上次 +235.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.40
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [0.3781, 1.2692]
```

</details>

<a id="metric-double-payload-512b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-double-payload-512b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 1.2692（较上次 +235.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.40
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [0.3781, 1.2692]
```

</details>

<a id="metric-double-payload-512b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 1.2813（较上次 +244.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.40
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [0.3723, 1.2813]
```

</details>

<a id="metric-double-payload-512b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 2.2844（较上次 +2603.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 2.40
    line [0.2000, 0.2000]
    line [0.4000, 0.4000]
    line [0.6000, 0.6000]
    line [0.8000, 0.8000]
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [2.2000, 2.2000]
    line [1.0000, 1.0000]
    line [0.0845, 2.2844]
```

</details>

<a id="metric-double-payload-512b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 1.6816（较上次 +212.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.80
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.0000, 1.0000]
    line [0.5385, 1.6816]
```

</details>

<a id="metric-double-payload-512b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-double-payload-512b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 1.6816（较上次 +212.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.80
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.0000, 1.0000]
    line [0.5385, 1.6816]
```

</details>

<a id="metric-double-payload-512b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 1.6985（较上次 +215.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.80
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.0000, 1.0000]
    line [0.5382, 1.6985]
```

</details>

<a id="metric-double-payload-512b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 2.6088（较上次 +1260.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.00 --> 2.80
    line [0.2000, 0.2000]
    line [0.4000, 0.4000]
    line [0.6000, 0.6000]
    line [0.8000, 0.8000]
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [2.2000, 2.2000]
    line [2.4000, 2.4000]
    line [2.6000, 2.6000]
    line [1.0000, 1.0000]
    line [0.1918, 2.6088]
```

</details>

<a id="metric-double-payload-512b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6175（较上次 +243.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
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
    line [0.1798, 0.6175]
```

</details>

<a id="metric-double-payload-512b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-double-payload-512b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6174（较上次 +243.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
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
    line [0.1798, 0.6174]
```

</details>

<a id="metric-double-payload-512b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6008（较上次 +244.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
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
    line [0.1746, 0.6008]
```

</details>

<a id="metric-double-payload-512b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6784（较上次 +489.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1150, 0.6784]
```

</details>

<a id="metric-double-payload-512b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 1.2261（较上次 +176.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.40
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [0.4431, 1.2261]
```

</details>

<a id="metric-double-payload-512b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-double-payload-512b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 1.2262（较上次 +176.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.40
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [0.4431, 1.2262]
```

</details>

<a id="metric-double-payload-512b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 1.1944（较上次 +178.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.30
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [0.4296, 1.1944]
```

</details>

<a id="metric-double-payload-512b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 1.4694（较上次 +428.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-13 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-14 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.60
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.0000, 1.0000]
    line [0.2783, 1.4694]
```

</details>

<a id="metric-double-payload-512b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5415（较上次 +35.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3993, 0.5415]
```

</details>

<a id="metric-double-payload-512b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-double-payload-512b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5415（较上次 +35.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3993, 0.5415]
```

</details>

<a id="metric-double-payload-512b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5397（较上次 +35.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3995, 0.5397]
```

</details>

<a id="metric-double-payload-512b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9767（较上次 +3.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9471, 0.9767]
```

</details>

<a id="metric-double-payload-512b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6450（较上次 +6.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6055, 0.6450]
```

</details>

<a id="metric-double-payload-512b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-double-payload-512b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6450（较上次 +6.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6055, 0.6450]
```

</details>

<a id="metric-double-payload-512b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6394（较上次 +4.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6118, 0.6394]
```

</details>

<a id="metric-double-payload-512b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 1.0741（较上次 +15.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "double / payload=512B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9285, 1.0741]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6536（较上次 -43.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.30
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [1.1634, 0.6536]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6536（较上次 -43.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.30
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [1.1634, 0.6536]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6548（较上次 -43.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.30
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [1.1616, 0.6548]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.4546（较上次 -46.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.8492, 0.4546]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6605（较上次 -21.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.8382, 0.6605]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6605（较上次 -21.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.8382, 0.6605]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6622（较上次 -21.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.8389, 0.6622]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.4869（较上次 -42.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.8396, 0.4869]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6825（较上次 +101.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3391, 0.6825]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6825（较上次 +101.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3391, 0.6825]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6825（较上次 +108.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3279, 0.6825]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.8784（较上次 +168.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3278, 0.8784]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9455（较上次 +132.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4073, 0.9455]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9456（较上次 +132.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4073, 0.9456]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9551（较上次 +143.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3923, 0.9551]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 2.5834（较上次 +1059.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 2.70
    line [0.2000, 0.2000]
    line [0.4000, 0.4000]
    line [0.6000, 0.6000]
    line [0.8000, 0.8000]
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [2.2000, 2.2000]
    line [2.4000, 2.4000]
    line [2.6000, 2.6000]
    line [1.0000, 1.0000]
    line [0.2228, 2.5834]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9035（较上次 +286.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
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
    line [0.2338, 0.9035]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9035（较上次 +286.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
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
    line [0.2338, 0.9035]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9020（较上次 +293.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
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
    line [0.2295, 0.9020]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9689（较上次 +627.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1331, 0.9689]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5249（较上次 +14.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4587, 0.5249]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5249（较上次 +14.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4587, 0.5249]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5195（较上次 +15.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4515, 0.5195]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9540（较上次 +241.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.2793, 0.9540]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.4527（较上次 +34.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3357, 0.4527]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.4527（较上次 +34.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3357, 0.4527]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.4486（较上次 +34.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3341, 0.4486]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9808（较上次 +3.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9458, 0.9808]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7211（较上次 +14.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6325, 0.7211]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7211（较上次 +14.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6325, 0.7211]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7170（较上次 +13.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6324, 0.7170]
```

</details>

<a id="metric-i32-int-payload-2048b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9797（较上次 +5.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i32 int / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9254, 0.9797]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.8720（较上次 -28.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.40
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2236, 0.8720]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.8720（较上次 -28.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.40
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2236, 0.8720]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.8758（较上次 -28.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.40
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2235, 0.8758]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 1.0637（较上次 +4.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0150, 1.0637]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7987（较上次 -32.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.30
    line [0.6500, 0.6500]
    line [0.7000, 0.7000]
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1912, 0.7987]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7987（较上次 -32.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.30
    line [0.6500, 0.6500]
    line [0.7000, 0.7000]
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1911, 0.7987]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.8011（较上次 -32.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.30
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1914, 0.8011]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.5648（较上次 -52.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.30
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [1.1963, 0.5648]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6782（较上次 +10.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6132, 0.6782]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6782（较上次 +10.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6132, 0.6782]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6784（较上次 +10.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6130, 0.6784]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6324（较上次 -14.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.7351, 0.6324]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6009（较上次 +3.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5785, 0.6009]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6009（较上次 +3.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5785, 0.6009]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6067（较上次 +4.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5783, 0.6067]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9422（较上次 +2.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9239, 0.9422]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.3065（较上次 -3.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3177, 0.3065]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.3065（较上次 -3.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3177, 0.3065]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.3095（较上次 +0.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3068, 0.3095]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9515（较上次 +683.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1215, 0.9515]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6224（较上次 +34.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4640, 0.6224]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6224（较上次 +34.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4640, 0.6224]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6072（较上次 +32.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4574, 0.6072]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 1.3118（较上次 +370.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.50
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.0000, 1.0000]
    line [0.2786, 1.3118]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5274（较上次 +39.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3786, 0.5274]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5274（较上次 +39.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3785, 0.5274]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5294（较上次 +39.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3787, 0.5294]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9699（较上次 +2.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9466, 0.9699]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6070（较上次 +3.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5896, 0.6070]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6070（较上次 +3.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5896, 0.6070]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6089（较上次 +4.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5824, 0.6089]
```

</details>

<a id="metric-i64-long-payload-1024b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9795（较上次 +5.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "i64 long / payload=1024B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9327, 0.9795]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6817（较上次 -40.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.30
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [1.1360, 0.6817]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6817（较上次 -40.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.30
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [1.1360, 0.6817]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6816（较上次 -40.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.30
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [1.1357, 0.6816]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6288（较上次 -42.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.20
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
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0963, 0.6288]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5383（较上次 +11.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4835, 0.5383]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5383（较上次 +11.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4835, 0.5383]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5383（较上次 +11.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4834, 0.5383]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.5643（较上次 -3.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5870, 0.5643]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7542（较上次 +47.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5128, 0.7542]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7542（较上次 +47.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5128, 0.7542]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7541（较上次 +47.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5128, 0.7541]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.5850（较上次 +471.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1023, 0.5850]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 1.5825（较上次 +195.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.70
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [0.5352, 1.5825]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 1.5825（较上次 +195.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.70
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [0.5352, 1.5825]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 1.5816（较上次 +195.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.70
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [0.5348, 1.5816]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.7809（较上次 +264.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.2143, 0.7809]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.4745（较上次 +60.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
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
    line [0.2966, 0.4745]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.4745（较上次 +60.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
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
    line [0.2966, 0.4745]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.4743（较上次 +60.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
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
    line [0.2960, 0.4743]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.5590（较上次 +349.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1244, 0.5590]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6669（较上次 +30.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5123, 0.6669]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6669（较上次 +30.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5123, 0.6669]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6670（较上次 +30.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5116, 0.6670]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 1.1251（较上次 +281.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.30
    line [0.2000, 0.2000]
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [0.2951, 1.1251]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6464（较上次 +64.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3935, 0.6464]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6464（较上次 +64.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3935, 0.6464]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6465（较上次 +64.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3937, 0.6465]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9642（较上次 +5.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9158, 0.9642]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7470（较上次 +18.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6305, 0.7470]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7470（较上次 +18.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6305, 0.7470]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7472（较上次 +18.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6305, 0.7472]
```

</details>

<a id="metric-list-i32-payload-4096b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9613（较上次 +3.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i32> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9249, 0.9613]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6878（较上次 -45.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.40
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2535, 0.6878]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6878（较上次 -45.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.40
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2536, 0.6878]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6896（较上次 -45.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.40
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2539, 0.6896]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.4348（较上次 -54.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.9622, 0.4348]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7597（较上次 -10.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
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
    line [0.8448, 0.7597]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7597（较上次 -10.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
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
    line [0.8448, 0.7597]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7624（较上次 -9.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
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
    line [0.8447, 0.7624]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.5356（较上次 -38.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.8632, 0.5356]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.8017（较上次 +28.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6243, 0.8017]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.8017（较上次 +28.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6243, 0.8017]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.8017（较上次 +28.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6239, 0.8017]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6235（较上次 +348.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1389, 0.6235]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7713（较上次 +22.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6310, 0.7713]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7713（较上次 +22.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6310, 0.7713]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7712（较上次 +22.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6307, 0.7712]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.2036（较上次 -65.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.5934, 0.2036]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.3499（较上次 -61.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.9093, 0.3499]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.3499（较上次 -61.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.9093, 0.3499]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.3421（较上次 -60.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.8738, 0.3421]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6515（较上次 -30.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.9375, 0.6515]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7422（较上次 +23.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5995, 0.7422]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7422（较上次 +23.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5995, 0.7422]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7420（较上次 +25.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5920, 0.7420]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9331（较上次 +15.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8061, 0.9331]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6096（较上次 +37.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4423, 0.6096]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6096（较上次 +37.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4423, 0.6096]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6019（较上次 +39.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4324, 0.6019]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9748（较上次 +3.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9452, 0.9748]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7174（较上次 +13.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6309, 0.7174]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7174（较上次 +13.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6309, 0.7174]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7079（较上次 +11.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6344, 0.7079]
```

</details>

<a id="metric-list-i64-payload-2048b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9581（较上次 +3.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<i64> / payload=2048B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9265, 0.9581]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9427（较上次 -38.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.70
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [1.5209, 0.9427]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9427（较上次 -38.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.70
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [1.5209, 0.9427]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9426（较上次 -38.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.70
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [1.5206, 0.9426]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.8012（较上次 -27.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.30
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1036, 0.8012]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9068（较上次 -29.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.40
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2872, 0.9068]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9068（较上次 -29.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.40
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2872, 0.9068]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9067（较上次 -29.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.40
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.3000, 1.3000]
    line [1.3500, 1.3500]
    line [1.0000, 1.0000]
    line [1.2872, 0.9067]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6571（较上次 -13.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.7626, 0.6571]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9297（较上次 +34.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6913, 0.9297]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9297（较上次 +34.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6913, 0.9297]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9296（较上次 +34.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6912, 0.9296]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.8144（较上次 +468.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1433, 0.8144]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.8893（较上次 -1.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9039, 0.8893]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.8893（较上次 -1.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9039, 0.8893]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.8892（较上次 -1.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9038, 0.8892]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.8422（较上次 +33.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6313, 0.8422]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.4086（较上次 +4.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3926, 0.4086]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.4086（较上次 +4.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3926, 0.4086]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.4086（较上次 +4.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3920, 0.4086]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6879（较上次 +387.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1410, 0.6879]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6674（较上次 +27.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5226, 0.6674]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6674（较上次 +27.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5226, 0.6674]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6673（较上次 +27.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5224, 0.6673]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.7208（较上次 +158.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.2784, 0.7208]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.4668（较上次 +32.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3515, 0.4668]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.4668（较上次 +32.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3515, 0.4668]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.4661（较上次 +32.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3512, 0.4661]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9224（较上次 +1.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9054, 0.9224]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.5146（较上次 +5.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4891, 0.5146]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.5146（较上次 +5.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4891, 0.5146]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.5150（较上次 +5.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4891, 0.5150]
```

</details>

<a id="metric-list-string-payload-16384b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9213（较上次 +1.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "list<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9069, 0.9213]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.8178（较上次 -41.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.60
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.0000, 1.0000]
    line [1.4069, 0.8178]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.8178（较上次 -41.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.60
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.0000, 1.0000]
    line [1.4069, 0.8178]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.8179（较上次 -41.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.60
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.0000, 1.0000]
    line [1.4066, 0.8179]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6802（较上次 -40.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.30
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [1.1455, 0.6802]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7801（较上次 -37.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.40
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2403, 0.7801]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7801（较上次 -37.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.40
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2403, 0.7801]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7800（较上次 -37.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.40
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2404, 0.7800]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6725（较上次 -9.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.7455, 0.6725]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6700（较上次 -0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6740, 0.6700]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6700（较上次 -0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6740, 0.6700]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6699（较上次 -0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6740, 0.6699]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.1035（较上次 -15.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1219, 0.1035]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.8293（较上次 +37.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6043, 0.8293]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.8293（较上次 +37.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6043, 0.8293]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.8287（较上次 +37.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6042, 0.8287]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.2210（较上次 -60.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.5565, 0.2210]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.4068（较上次 -7.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4409, 0.4068]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.4068（较上次 -7.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4409, 0.4068]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.4066（较上次 -7.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4405, 0.4066]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.4063（较上次 +216.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1285, 0.4063]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7143（较上次 +5.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6787, 0.7143]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7143（较上次 +5.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6786, 0.7143]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7143（较上次 +5.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6791, 0.7143]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9015（较上次 -1.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9158, 0.9015]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6831（较上次 +57.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4342, 0.6831]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6831（较上次 +57.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4342, 0.6831]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6821（较上次 +56.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4346, 0.6821]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9787（较上次 +5.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9292, 0.9787]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6646（较上次 -3.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6916, 0.6646]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6646（较上次 -3.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6916, 0.6646]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6646（较上次 -3.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6915, 0.6646]
```

</details>

<a id="metric-map-string-i64-payload-4096b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9749（较上次 +5.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "map<string, i64> / payload=4096B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9257, 0.9749]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 1.0059（较上次 -38.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.0000, 1.0000]
    line [1.6328, 1.0059]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 1.0059（较上次 -38.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.0000, 1.0000]
    line [1.6328, 1.0059]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 1.0059（较上次 -38.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.0000, 1.0000]
    line [1.6328, 1.0059]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.8417（较上次 -26.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.30
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1396, 0.8417]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.8996（较上次 -24.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.30
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1953, 0.8996]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.8996（较上次 -24.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.30
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1953, 0.8996]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.8995（较上次 -24.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.30
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1953, 0.8995]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6838（较上次 -15.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.8062, 0.6838]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.8937（较上次 -8.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9720, 0.8937]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.8937（较上次 -8.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9720, 0.8937]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.8936（较上次 -8.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9720, 0.8936]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.7952（较上次 +365.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1709, 0.7952]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9653（较上次 +31.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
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
    line [0.7335, 0.9653]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9653（较上次 +31.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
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
    line [0.7335, 0.9653]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9652（较上次 +31.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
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
    line [0.7334, 0.9652]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.7391（较上次 -6.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.7902, 0.7391]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.3972（较上次 +8.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3671, 0.3972]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.3972（较上次 +8.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3671, 0.3972]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.3968（较上次 +8.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3668, 0.3968]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.1321（较上次 +0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1319, 0.1321]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6361（较上次 +25.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5052, 0.6361]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6361（较上次 +25.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5052, 0.6361]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6355（较上次 +25.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5047, 0.6355]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.2986（较上次 +7.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.2774, 0.2986]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.3980（较上次 +12.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3555, 0.3980]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.3980（较上次 +12.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3555, 0.3980]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.3978（较上次 +11.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3560, 0.3978]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9159（较上次 +0.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9077, 0.9159]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.4928（较上次 -5.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.5218, 0.4928]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.4928（较上次 -5.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.5218, 0.4928]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.4926（较上次 -5.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.5220, 0.4926]
```

</details>

<a id="metric-set-string-payload-16384b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9113（较上次 +0.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "set<string> / payload=16384B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9045, 0.9113]
```

</details>

<a id="metric-string-payload-8192b-cpu-1-io-1-connections-50-qd-10-qps"></a>
<details>
<summary><code>string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.9636（较上次 -31.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.60
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.0000, 1.0000]
    line [1.4157, 0.9636]
```

</details>

<a id="metric-string-payload-8192b-cpu-1-io-1-connections-50-qd-10-success-rate"></a>
<details>
<summary><code>string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-string-payload-8192b-cpu-1-io-1-connections-50-qd-10-throughput"></a>
<details>
<summary><code>string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.9636（较上次 -31.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.60
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.0000, 1.0000]
    line [1.4158, 0.9636]
```

</details>

<a id="metric-string-payload-8192b-cpu-1-io-1-connections-50-qd-10-latencyavg"></a>
<details>
<summary><code>string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.9635（较上次 -31.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.60
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.0000, 1.0000]
    line [1.4157, 0.9635]
```

</details>

<a id="metric-string-payload-8192b-cpu-1-io-1-connections-50-qd-10-latencyp99"></a>
<details>
<summary><code>string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.8019（较上次 -32.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.30
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1860, 0.8019]
```

</details>

<a id="metric-string-payload-8192b-cpu-1-io-1-connections-50-qd-25-qps"></a>
<details>
<summary><code>string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 1.1851（较上次 -13.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.50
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
    line [1.3639, 1.1851]
```

</details>

<a id="metric-string-payload-8192b-cpu-1-io-1-connections-50-qd-25-success-rate"></a>
<details>
<summary><code>string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-string-payload-8192b-cpu-1-io-1-connections-50-qd-25-throughput"></a>
<details>
<summary><code>string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 1.1851（较上次 -13.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.50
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
    line [1.3639, 1.1851]
```

</details>

<a id="metric-string-payload-8192b-cpu-1-io-1-connections-50-qd-25-latencyavg"></a>
<details>
<summary><code>string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 1.1852（较上次 -13.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.50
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
    line [1.3639, 1.1852]
```

</details>

<a id="metric-string-payload-8192b-cpu-1-io-1-connections-50-qd-25-latencyp99"></a>
<details>
<summary><code>string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.8467（较上次 +5.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=1 / io=1 / connections=50 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8006, 0.8467]
```

</details>

<a id="metric-string-payload-8192b-cpu-10-io-10-connections-500-qd-10-qps"></a>
<details>
<summary><code>string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6339（较上次 -8.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6900, 0.6339]
```

</details>

<a id="metric-string-payload-8192b-cpu-10-io-10-connections-500-qd-10-success-rate"></a>
<details>
<summary><code>string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-string-payload-8192b-cpu-10-io-10-connections-500-qd-10-throughput"></a>
<details>
<summary><code>string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6339（较上次 -8.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6900, 0.6339]
```

</details>

<a id="metric-string-payload-8192b-cpu-10-io-10-connections-500-qd-10-latencyavg"></a>
<details>
<summary><code>string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6339（较上次 -8.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6899, 0.6339]
```

</details>

<a id="metric-string-payload-8192b-cpu-10-io-10-connections-500-qd-10-latencyp99"></a>
<details>
<summary><code>string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.6626（较上次 +445.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1215, 0.6626]
```

</details>

<a id="metric-string-payload-8192b-cpu-10-io-10-connections-500-qd-25-qps"></a>
<details>
<summary><code>string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7343（较上次 +3.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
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
    line [0.7083, 0.7343]
```

</details>

<a id="metric-string-payload-8192b-cpu-10-io-10-connections-500-qd-25-success-rate"></a>
<details>
<summary><code>string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-string-payload-8192b-cpu-10-io-10-connections-500-qd-25-throughput"></a>
<details>
<summary><code>string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7343（较上次 +3.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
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
    line [0.7083, 0.7343]
```

</details>

<a id="metric-string-payload-8192b-cpu-10-io-10-connections-500-qd-25-latencyavg"></a>
<details>
<summary><code>string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7343（较上次 +3.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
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
    line [0.7080, 0.7343]
```

</details>

<a id="metric-string-payload-8192b-cpu-10-io-10-connections-500-qd-25-latencyp99"></a>
<details>
<summary><code>string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.2414（较上次 +2.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=10 / io=10 / connections=500 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.2355, 0.2414]
```

</details>

<a id="metric-string-payload-8192b-cpu-20-io-20-connections-1000-qd-10-qps"></a>
<details>
<summary><code>string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7789（较上次 +94.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3999, 0.7789]
```

</details>

<a id="metric-string-payload-8192b-cpu-20-io-20-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-string-payload-8192b-cpu-20-io-20-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7789（较上次 +94.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3999, 0.7789]
```

</details>

<a id="metric-string-payload-8192b-cpu-20-io-20-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7797（较上次 +95.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3998, 0.7797]
```

</details>

<a id="metric-string-payload-8192b-cpu-20-io-20-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9391（较上次 +615.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.1313, 0.9391]
```

</details>

<a id="metric-string-payload-8192b-cpu-20-io-20-connections-1000-qd-25-qps"></a>
<details>
<summary><code>string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.7201（较上次 +22.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5861, 0.7201]
```

</details>

<a id="metric-string-payload-8192b-cpu-20-io-20-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-string-payload-8192b-cpu-20-io-20-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.7201（较上次 +22.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5861, 0.7201]
```

</details>

<a id="metric-string-payload-8192b-cpu-20-io-20-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.7201（较上次 +22.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5861, 0.7201]
```

</details>

<a id="metric-string-payload-8192b-cpu-20-io-20-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.8948（较上次 +234.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=20 / io=20 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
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
    line [0.2676, 0.8948]
```

</details>

<a id="metric-string-payload-8192b-cpu-40-io-40-connections-1000-qd-10-qps"></a>
<details>
<summary><code>string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6331（较上次 +88.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3363, 0.6331]
```

</details>

<a id="metric-string-payload-8192b-cpu-40-io-40-connections-1000-qd-10-success-rate"></a>
<details>
<summary><code>string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-string-payload-8192b-cpu-40-io-40-connections-1000-qd-10-throughput"></a>
<details>
<summary><code>string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6331（较上次 +88.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3363, 0.6331]
```

</details>

<a id="metric-string-payload-8192b-cpu-40-io-40-connections-1000-qd-10-latencyavg"></a>
<details>
<summary><code>string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6333（较上次 +88.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.3365, 0.6333]
```

</details>

<a id="metric-string-payload-8192b-cpu-40-io-40-connections-1000-qd-10-latencyp99"></a>
<details>
<summary><code>string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9772（较上次 +7.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=10 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9070, 0.9772]
```

</details>

<a id="metric-string-payload-8192b-cpu-40-io-40-connections-1000-qd-25-qps"></a>
<details>
<summary><code>string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS</code>（单位：<code>ops/s</code>） — 最新 0.6735（较上次 +15.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / QPS"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5857, 0.6735]
```

</details>

<a id="metric-string-payload-8192b-cpu-40-io-40-connections-1000-qd-25-success-rate"></a>
<details>
<summary><code>string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate</code>（单位：<code>%</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Success Rate"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-string-payload-8192b-cpu-40-io-40-connections-1000-qd-25-throughput"></a>
<details>
<summary><code>string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput</code>（单位：<code>MB/s</code>） — 最新 0.6735（较上次 +15.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / Throughput"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5857, 0.6735]
```

</details>

<a id="metric-string-payload-8192b-cpu-40-io-40-connections-1000-qd-25-latencyavg"></a>
<details>
<summary><code>string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg</code>（单位：<code>us</code>） — 最新 0.6732（较上次 +14.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyAvg"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.10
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
    line [0.5861, 0.6732]
```

</details>

<a id="metric-string-payload-8192b-cpu-40-io-40-connections-1000-qd-25-latencyp99"></a>
<details>
<summary><code>string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99</code>（单位：<code>us</code>） — 最新 0.9538（较上次 +2.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "string / payload=8192B / cpu=40 / io=40 / connections=1000 / qd=25 / latencyP99"
    x-axis ["11-07", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9282, 0.9538]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-13 08:52` | [`11-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.8048** | +6.7% | 560 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/folly/2022.11.14.00/2026-11-13-08-52-04_43309743549-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43309743549) |
| `2026-11-07 02:13` | [`11-07`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7543** | — | 560 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/folly/2022.11.14.00/2026-11-07-02-13-54_42238964705-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42238964705) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
