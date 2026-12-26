# sonic-go `1.15.2` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`Others` / 其他
> - **当前 Base 基线**：🟢&nbsp;**1.1989**（较上次：+0.5%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 3 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sonic-go 1.15.2 Overall Base Score"
    x-axis ["10-13", "11-13"]
    y-axis "Score (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1928, 1.1989]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 72 项）

<a id="metric-decoder-default-benchmarkdecoder-binding-sonic-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Binding_Sonic :: B/op</code>（单位：<code>B/op</code>） — 最新 1.1726（较上次 -0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Binding_Sonic :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1741, 1.1726]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-binding-sonic-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Binding_Sonic :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 0.8819（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Binding_Sonic :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8819, 0.8819]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-binding-sonic-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Binding_Sonic :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.8182（较上次 -2.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Binding_Sonic :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8350, 0.8182]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-binding-sonic-fast-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Binding_Sonic_Fast :: B/op</code>（单位：<code>B/op</code>） — 最新 1.2811（较上次 +1.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Binding_Sonic_Fast :: B/op"
    x-axis ["10-13", "11-13"]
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
    line [1.2673, 1.2811]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-binding-sonic-fast-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Binding_Sonic_Fast :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 0.5854（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Binding_Sonic_Fast :: allocs/op"
    x-axis ["10-13", "11-13"]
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
    line [0.5854, 0.5854]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-binding-sonic-fast-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Binding_Sonic_Fast :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.7977（较上次 +0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Binding_Sonic_Fast :: ns/op"
    x-axis ["10-13", "11-13"]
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
    line [0.7958, 0.7977]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-binding-stdlib-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Binding_StdLib :: B/op</code>（单位：<code>B/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Binding_StdLib :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-binding-stdlib-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Binding_StdLib :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Binding_StdLib :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-binding-stdlib-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Binding_StdLib :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.8524（较上次 -0.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Binding_StdLib :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8580, 0.8524]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-generic-sonic-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Generic_Sonic :: B/op</code>（单位：<code>B/op</code>） — 最新 1.5118（较上次 -0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Generic_Sonic :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.70
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [1.5145, 1.5118]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-generic-sonic-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Generic_Sonic :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0596（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Generic_Sonic :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0596, 1.0596]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-generic-sonic-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Generic_Sonic :: ns/op</code>（单位：<code>ns/op</code>） — 最新 1.1129（较上次 -1.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Generic_Sonic :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1238, 1.1129]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-generic-sonic-fast-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Generic_Sonic_Fast :: B/op</code>（单位：<code>B/op</code>） — 最新 1.6010（较上次 +0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Generic_Sonic_Fast :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.0000, 1.0000]
    line [1.5976, 1.6010]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-generic-sonic-fast-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Generic_Sonic_Fast :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 3.2095（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Generic_Sonic_Fast :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 3.40
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [2.2000, 2.2000]
    line [2.4000, 2.4000]
    line [2.6000, 2.6000]
    line [2.8000, 2.8000]
    line [3.0000, 3.0000]
    line [3.2000, 3.2000]
    line [1.0000, 1.0000]
    line [3.2095, 3.2095]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-generic-sonic-fast-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Generic_Sonic_Fast :: ns/op</code>（单位：<code>ns/op</code>） — 最新 1.1738（较上次 -1.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Generic_Sonic_Fast :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1945, 1.1738]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-generic-stdlib-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Generic_StdLib :: B/op</code>（单位：<code>B/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Generic_StdLib :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-generic-stdlib-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Generic_StdLib :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Generic_StdLib :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-generic-stdlib-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Generic_StdLib :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.7955（较上次 -1.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Generic_StdLib :: ns/op"
    x-axis ["10-13", "11-13"]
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
    line [0.8113, 0.7955]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-binding-sonic-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic :: B/op</code>（单位：<code>B/op</code>） — 最新 1.2192（较上次 +0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic :: B/op"
    x-axis ["10-13", "11-13"]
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
    line [1.2169, 1.2192]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-binding-sonic-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 0.8819（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8819, 0.8819]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-binding-sonic-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic :: ns/op</code>（单位：<code>ns/op</code>） — 最新 2.5600（较上次 -7.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-9 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-10 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.90
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [2.2000, 2.2000]
    line [2.4000, 2.4000]
    line [2.6000, 2.6000]
    line [2.8000, 2.8000]
    line [1.0000, 1.0000]
    line [2.7742, 2.5600]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-binding-sonic-fast-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic_Fast :: B/op</code>（单位：<code>B/op</code>） — 最新 1.3296（较上次 +0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic_Fast :: B/op"
    x-axis ["10-13", "11-13"]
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
    line [1.3287, 1.3296]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-binding-sonic-fast-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic_Fast :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 0.5854（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic_Fast :: allocs/op"
    x-axis ["10-13", "11-13"]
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
    line [0.5854, 0.5854]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-binding-sonic-fast-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic_Fast :: ns/op</code>（单位：<code>ns/op</code>） — 最新 5.7824（较上次 -8.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Binding_Sonic_Fast :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 6.50
    line [1.5000, 1.5000]
    line [2.0000, 2.0000]
    line [2.5000, 2.5000]
    line [3.0000, 3.0000]
    line [3.5000, 3.5000]
    line [4.0000, 4.0000]
    line [4.5000, 4.5000]
    line [5.0000, 5.0000]
    line [5.5000, 5.5000]
    line [6.0000, 6.0000]
    line [1.0000, 1.0000]
    line [6.3099, 5.7824]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-binding-stdlib-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Binding_StdLib :: B/op</code>（单位：<code>B/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Binding_StdLib :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9999, 1.0000]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-binding-stdlib-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Binding_StdLib :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Binding_StdLib :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-binding-stdlib-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Binding_StdLib :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.6911（较上次 -5.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Binding_StdLib :: ns/op"
    x-axis ["10-13", "11-13"]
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
    line [0.7330, 0.6911]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-generic-sonic-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic :: B/op</code>（单位：<code>B/op</code>） — 最新 1.5318（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.70
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [1.5320, 1.5318]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-generic-sonic-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0596（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0596, 1.0596]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-generic-sonic-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic :: ns/op</code>（单位：<code>ns/op</code>） — 最新 2.9765（较上次 -12.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 3.50
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [2.2000, 2.2000]
    line [2.4000, 2.4000]
    line [2.6000, 2.6000]
    line [2.8000, 2.8000]
    line [3.0000, 3.0000]
    line [3.2000, 3.2000]
    line [3.4000, 3.4000]
    line [1.0000, 1.0000]
    line [3.3927, 2.9765]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-generic-sonic-fast-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic_Fast :: B/op</code>（单位：<code>B/op</code>） — 最新 1.6147（较上次 -2.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic_Fast :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.80
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.0000, 1.0000]
    line [1.6512, 1.6147]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-generic-sonic-fast-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic_Fast :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 3.2095（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-11 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-12 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic_Fast :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 3.40
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [2.2000, 2.2000]
    line [2.4000, 2.4000]
    line [2.6000, 2.6000]
    line [2.8000, 2.8000]
    line [3.0000, 3.0000]
    line [3.2000, 3.2000]
    line [1.0000, 1.0000]
    line [3.2095, 3.2095]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-generic-sonic-fast-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic_Fast :: ns/op</code>（单位：<code>ns/op</code>） — 最新 4.4102（较上次 +17.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Generic_Sonic_Fast :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 4.60
    line [1.5000, 1.5000]
    line [2.0000, 2.0000]
    line [2.5000, 2.5000]
    line [3.0000, 3.0000]
    line [3.5000, 3.5000]
    line [4.0000, 4.0000]
    line [4.5000, 4.5000]
    line [1.0000, 1.0000]
    line [3.7414, 4.4102]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-generic-stdlib-b-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Generic_StdLib :: B/op</code>（单位：<code>B/op</code>） — 最新 0.9999（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Generic_StdLib :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 0.9999]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-generic-stdlib-allocs-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Generic_StdLib :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Generic_StdLib :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-decoder-default-benchmarkdecoder-parallel-generic-stdlib-ns-op"></a>
<details>
<summary><code>decoder :: default :: BenchmarkDecoder_Parallel_Generic_StdLib :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.6007（较上次 -19.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "decoder :: default :: BenchmarkDecoder_Parallel_Generic_StdLib :: ns/op"
    x-axis ["10-13", "11-13"]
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
    line [0.7436, 0.6007]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-binding-sonic-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Binding_Sonic :: B/op</code>（单位：<code>B/op</code>） — 最新 1.0050（较上次 +0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Binding_Sonic :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0034, 1.0050]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-binding-sonic-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Binding_Sonic :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Binding_Sonic :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-binding-sonic-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Binding_Sonic :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.3885（较上次 -4.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Binding_Sonic :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4083, 0.3885]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-binding-sonic-fast-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Binding_Sonic_Fast :: B/op</code>（单位：<code>B/op</code>） — 最新 1.0101（较上次 +0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Binding_Sonic_Fast :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0092, 1.0101]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-binding-sonic-fast-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Binding_Sonic_Fast :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Binding_Sonic_Fast :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-binding-sonic-fast-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Binding_Sonic_Fast :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.3912（较上次 -6.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Binding_Sonic_Fast :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4172, 0.3912]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-binding-stdlib-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Binding_StdLib :: B/op</code>（单位：<code>B/op</code>） — 最新 0.9998（较上次 +0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Binding_StdLib :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9992, 0.9998]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-binding-stdlib-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Binding_StdLib :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Binding_StdLib :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-binding-stdlib-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Binding_StdLib :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.7561（较上次 -1.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Binding_StdLib :: ns/op"
    x-axis ["10-13", "11-13"]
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
    line [0.7710, 0.7561]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-generic-sonic-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Generic_Sonic :: B/op</code>（单位：<code>B/op</code>） — 最新 0.9980（较上次 +0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Generic_Sonic :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9975, 0.9980]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-generic-sonic-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Generic_Sonic :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Generic_Sonic :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-generic-sonic-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Generic_Sonic :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.4882（较上次 +0.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Generic_Sonic :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4845, 0.4882]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-generic-sonic-fast-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Generic_Sonic_Fast :: B/op</code>（单位：<code>B/op</code>） — 最新 0.9982（较上次 +0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Generic_Sonic_Fast :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9971, 0.9982]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-generic-sonic-fast-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Generic_Sonic_Fast :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Generic_Sonic_Fast :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-generic-sonic-fast-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Generic_Sonic_Fast :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.4105（较上次 -1.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Generic_Sonic_Fast :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4168, 0.4105]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-generic-stdlib-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Generic_StdLib :: B/op</code>（单位：<code>B/op</code>） — 最新 0.9990（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Generic_StdLib :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9990, 0.9990]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-generic-stdlib-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Generic_StdLib :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Generic_StdLib :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-generic-stdlib-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Generic_StdLib :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.6811（较上次 -1.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Generic_StdLib :: ns/op"
    x-axis ["10-13", "11-13"]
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
    line [0.6887, 0.6811]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-binding-sonic-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic :: B/op</code>（单位：<code>B/op</code>） — 最新 1.1430（较上次 +25.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.30
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [0.9145, 1.1430]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-binding-sonic-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-binding-sonic-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic :: ns/op</code>（单位：<code>ns/op</code>） — 最新 1.7876（较上次 +155.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic :: ns/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.90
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
    line [1.8000, 1.8000]
    line [1.0000, 1.0000]
    line [0.6996, 1.7876]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-binding-sonic-fast-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic_Fast :: B/op</code>（单位：<code>B/op</code>） — 最新 1.0027（较上次 +7.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic_Fast :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9373, 1.0027]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-binding-sonic-fast-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic_Fast :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic_Fast :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-binding-sonic-fast-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic_Fast :: ns/op</code>（单位：<code>ns/op</code>） — 最新 1.0303（较上次 +32.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Binding_Sonic_Fast :: ns/op"
    x-axis ["10-13", "11-13"]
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
    line [0.7791, 1.0303]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-binding-stdlib-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Binding_StdLib :: B/op</code>（单位：<code>B/op</code>） — 最新 0.9998（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Binding_StdLib :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9998, 0.9998]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-binding-stdlib-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Binding_StdLib :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Binding_StdLib :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-binding-stdlib-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Binding_StdLib :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.7972（较上次 -5.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Binding_StdLib :: ns/op"
    x-axis ["10-13", "11-13"]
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
    line [0.8471, 0.7972]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-generic-sonic-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic :: B/op</code>（单位：<code>B/op</code>） — 最新 1.0028（较上次 -2.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0283, 1.0028]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-generic-sonic-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-generic-sonic-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.6950（较上次 -11.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic :: ns/op"
    x-axis ["10-13", "11-13"]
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
    line [0.7869, 0.6950]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-generic-sonic-fast-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic_Fast :: B/op</code>（单位：<code>B/op</code>） — 最新 1.0212（较上次 -0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic_Fast :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0240, 1.0212]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-generic-sonic-fast-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic_Fast :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic_Fast :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-generic-sonic-fast-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic_Fast :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.7012（较上次 -16.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Generic_Sonic_Fast :: ns/op"
    x-axis ["10-13", "11-13"]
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
    line [0.8394, 0.7012]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-generic-stdlib-b-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Generic_StdLib :: B/op</code>（单位：<code>B/op</code>） — 最新 0.9996（较上次 +0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Generic_StdLib :: B/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9990, 0.9996]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-generic-stdlib-allocs-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Generic_StdLib :: allocs/op</code>（单位：<code>allocs/op</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-2 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-3 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Generic_StdLib :: allocs/op"
    x-axis ["10-13", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.10
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 1.0000]
```

</details>

<a id="metric-encoder-default-benchmarkencoder-parallel-generic-stdlib-ns-op"></a>
<details>
<summary><code>encoder :: default :: BenchmarkEncoder_Parallel_Generic_StdLib :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.7103（较上次 -7.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "encoder :: default :: BenchmarkEncoder_Parallel_Generic_StdLib :: ns/op"
    x-axis ["10-13", "11-13"]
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
    line [0.7644, 0.7103]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-13 14:33` | [`11-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.1989** | +0.5% | 72 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/sonic-go/1.15.2/2026-11-13-14-33-27_43378288883-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43378288883) |
| `2026-10-13 12:37` | [`10-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.1928** | — | 72 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/sonic-go/1.15.2/2026-10-13-12-37-45_38346769632-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/38346769632) |
| `2026-09-03 11:05` | — | `base` | `aarch64, x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/sonic-go/1.15.2/2026-09-03-11-05-08_33709140448-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/33709140448) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
