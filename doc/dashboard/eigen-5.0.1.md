# eigen `5.0.1` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`BaseLibsAndAcceleration` / 基础库&加速库
> - **当前 Base 基线**：🟢&nbsp;**1.0405**（较上次：+0.2%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 9 次（有效 Base 双架构对比 3 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "eigen 5.0.1 Overall Base Score"
    x-axis ["11-05", "11-06", "11-08"]
    y-axis "Score (aarch64 / x86_64)" 0.60 --> 1.20
    line [0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.0000, 1.0000, 1.0000]
    line [0.7386, 1.0381, 1.0405]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 44 项）

<a id="metric-gemm-gflops-m14-k28-n16"></a>
<details>
<summary><code>gemm_gflops_m14_k28_n16</code>（单位：<code>GFLOP/s</code>） — 最新 1.1243（较上次 +0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m14_k28_n16"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1200, 1.1243]
```

</details>

<a id="metric-gemm-gflops-m16-k8-n4"></a>
<details>
<summary><code>gemm_gflops_m16_k8_n4</code>（单位：<code>GFLOP/s</code>） — 最新 0.8158（较上次 +0.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m16_k8_n4"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8105, 0.8158]
```

</details>

<a id="metric-gemm-gflops-m19-k8-n4"></a>
<details>
<summary><code>gemm_gflops_m19_k8_n4</code>（单位：<code>GFLOP/s</code>） — 最新 0.8054（较上次 +0.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m19_k8_n4"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8000, 0.8054]
```

</details>

<a id="metric-gemm-gflops-m1-k16-n16"></a>
<details>
<summary><code>gemm_gflops_m1_k16_n16</code>（单位：<code>GFLOP/s</code>） — 最新 1.1951（较上次 +1.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m1_k16_n16"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1807, 1.1951]
```

</details>

<a id="metric-gemm-gflops-m1-k24-n16"></a>
<details>
<summary><code>gemm_gflops_m1_k24_n16</code>（单位：<code>GFLOP/s</code>） — 最新 1.2045（较上次 +0.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m1_k24_n16"
    x-axis ["11-06", "11-08"]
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
    line [1.1932, 1.2045]
```

</details>

<a id="metric-gemm-gflops-m32-k16-n8"></a>
<details>
<summary><code>gemm_gflops_m32_k16_n8</code>（单位：<code>GFLOP/s</code>） — 最新 0.9777（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m32_k16_n8"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9777, 0.9777]
```

</details>

<a id="metric-gemm-gflops-m32-k32-n8"></a>
<details>
<summary><code>gemm_gflops_m32_k32_n8</code>（单位：<code>GFLOP/s</code>） — 最新 1.0256（较上次 +1.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m32_k32_n8"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0067, 1.0256]
```

</details>

<a id="metric-gemm-gflops-m32-k8-n4"></a>
<details>
<summary><code>gemm_gflops_m32_k8_n4</code>（单位：<code>GFLOP/s</code>） — 最新 0.8376（较上次 -0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m32_k8_n4"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8426, 0.8376]
```

</details>

<a id="metric-gemm-gflops-m35-k400-n400"></a>
<details>
<summary><code>gemm_gflops_m35_k400_n400</code>（单位：<code>GFLOP/s</code>） — 最新 1.0660（较上次 +0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m35_k400_n400"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0644, 1.0660]
```

</details>

<a id="metric-gemm-gflops-m35-k800-n1"></a>
<details>
<summary><code>gemm_gflops_m35_k800_n1</code>（单位：<code>GFLOP/s</code>） — 最新 0.9487（较上次 +0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m35_k800_n1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9459, 0.9487]
```

</details>

<a id="metric-gemm-gflops-m39-k400-n400"></a>
<details>
<summary><code>gemm_gflops_m39_k400_n400</code>（单位：<code>GFLOP/s</code>） — 最新 1.1064（较上次 -0.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m39_k400_n400"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1116, 1.1064]
```

</details>

<a id="metric-gemm-gflops-m39-k492-n1"></a>
<details>
<summary><code>gemm_gflops_m39_k492_n1</code>（单位：<code>GFLOP/s</code>） — 最新 0.9013（较上次 -0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m39_k492_n1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9032, 0.9013]
```

</details>

<a id="metric-gemm-gflops-m39-k5-n1"></a>
<details>
<summary><code>gemm_gflops_m39_k5_n1</code>（单位：<code>GFLOP/s</code>） — 最新 1.1304（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m39_k5_n1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1304, 1.1304]
```

</details>

<a id="metric-gemm-gflops-m39-k800-n1"></a>
<details>
<summary><code>gemm_gflops_m39_k800_n1</code>（单位：<code>GFLOP/s</code>） — 最新 0.9228（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m39_k800_n1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9228, 0.9228]
```

</details>

<a id="metric-gemm-gflops-m4130-k104-n32"></a>
<details>
<summary><code>gemm_gflops_m4130_k104_n32</code>（单位：<code>GFLOP/s</code>） — 最新 1.1296（较上次 +0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m4130_k104_n32"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1232, 1.1296]
```

</details>

<a id="metric-gemm-gflops-m4130-k116-n32"></a>
<details>
<summary><code>gemm_gflops_m4130_k116_n32</code>（单位：<code>GFLOP/s</code>） — 最新 1.1135（较上次 -1.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m4130_k116_n32"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1291, 1.1135]
```

</details>

<a id="metric-gemm-gflops-m4130-k16-n1"></a>
<details>
<summary><code>gemm_gflops_m4130_k16_n1</code>（单位：<code>GFLOP/s</code>） — 最新 0.7114（较上次 +0.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m4130_k16_n1"
    x-axis ["11-06", "11-08"]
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
    line [0.7053, 0.7114]
```

</details>

<a id="metric-gemm-gflops-m4130-k32-n16"></a>
<details>
<summary><code>gemm_gflops_m4130_k32_n16</code>（单位：<code>GFLOP/s</code>） — 最新 1.0412（较上次 -1.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m4130_k32_n16"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0524, 1.0412]
```

</details>

<a id="metric-gemm-gflops-m46-k492-n1"></a>
<details>
<summary><code>gemm_gflops_m46_k492_n1</code>（单位：<code>GFLOP/s</code>） — 最新 0.9528（较上次 -0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m46_k492_n1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9541, 0.9528]
```

</details>

<a id="metric-gemm-gflops-m46-k5-n1"></a>
<details>
<summary><code>gemm_gflops_m46_k5_n1</code>（单位：<code>GFLOP/s</code>） — 最新 1.1304（较上次 -1.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m46_k5_n1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1471, 1.1304]
```

</details>

<a id="metric-gemm-gflops-m48-k18-n16"></a>
<details>
<summary><code>gemm_gflops_m48_k18_n16</code>（单位：<code>GFLOP/s</code>） — 最新 1.0859（较上次 -0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m48_k18_n16"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0896, 1.0859]
```

</details>

<a id="metric-gemm-gflops-m50-k100-n1"></a>
<details>
<summary><code>gemm_gflops_m50_k100_n1</code>（单位：<code>GFLOP/s</code>） — 最新 1.0353（较上次 +0.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m50_k100_n1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0305, 1.0353]
```

</details>

<a id="metric-gemm-gflops-m50-k1298-n250"></a>
<details>
<summary><code>gemm_gflops_m50_k1298_n250</code>（单位：<code>GFLOP/s</code>） — 最新 1.1883（较上次 +1.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m50_k1298_n250"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1697, 1.1883]
```

</details>

<a id="metric-gemm-gflops-m50-k250-n100"></a>
<details>
<summary><code>gemm_gflops_m50_k250_n100</code>（单位：<code>GFLOP/s</code>） — 最新 1.1606（较上次 -0.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m50_k250_n100"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1661, 1.1606]
```

</details>

<a id="metric-gemm-gflops-m50-k250-n250"></a>
<details>
<summary><code>gemm_gflops_m50_k250_n250</code>（单位：<code>GFLOP/s</code>） — 最新 1.1661（较上次 +1.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m50_k250_n250"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1460, 1.1661]
```

</details>

<a id="metric-gemm-gflops-m59-k128-n64"></a>
<details>
<summary><code>gemm_gflops_m59_k128_n64</code>（单位：<code>GFLOP/s</code>） — 最新 1.1314（较上次 +1.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k128_n64"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1110, 1.1314]
```

</details>

<a id="metric-gemm-gflops-m59-k1316-n2"></a>
<details>
<summary><code>gemm_gflops_m59_k1316_n2</code>（单位：<code>GFLOP/s</code>） — 最新 1.0296（较上次 +0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k1316_n2"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0232, 1.0296]
```

</details>

<a id="metric-gemm-gflops-m59-k1316-n256"></a>
<details>
<summary><code>gemm_gflops_m59_k1316_n256</code>（单位：<code>GFLOP/s</code>） — 最新 1.1276（较上次 +0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k1316_n256"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1230, 1.1276]
```

</details>

<a id="metric-gemm-gflops-m59-k1540-n64"></a>
<details>
<summary><code>gemm_gflops_m59_k1540_n64</code>（单位：<code>GFLOP/s</code>） — 最新 1.1366（较上次 +3.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k1540_n64"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1010, 1.1366]
```

</details>

<a id="metric-gemm-gflops-m59-k1570-n128"></a>
<details>
<summary><code>gemm_gflops_m59_k1570_n128</code>（单位：<code>GFLOP/s</code>） — 最新 1.1095（较上次 +1.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k1570_n128"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.0887, 1.1095]
```

</details>

<a id="metric-gemm-gflops-m59-k1570-n256"></a>
<details>
<summary><code>gemm_gflops_m59_k1570_n256</code>（单位：<code>GFLOP/s</code>） — 最新 1.1272（较上次 +0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k1570_n256"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1228, 1.1272]
```

</details>

<a id="metric-gemm-gflops-m59-k16-n8"></a>
<details>
<summary><code>gemm_gflops_m59_k16_n8</code>（单位：<code>GFLOP/s</code>） — 最新 0.9269（较上次 -0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k16_n8"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9280, 0.9269]
```

</details>

<a id="metric-gemm-gflops-m59-k256-n128"></a>
<details>
<summary><code>gemm_gflops_m59_k256_n128</code>（单位：<code>GFLOP/s</code>） — 最新 1.1271（较上次 -0.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k256_n128"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1375, 1.1271]
```

</details>

<a id="metric-gemm-gflops-m59-k30-n16"></a>
<details>
<summary><code>gemm_gflops_m59_k30_n16</code>（单位：<code>GFLOP/s</code>） — 最新 1.0482（较上次 -0.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k30_n16"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0530, 1.0482]
```

</details>

<a id="metric-gemm-gflops-m59-k32-n2"></a>
<details>
<summary><code>gemm_gflops_m59_k32_n2</code>（单位：<code>GFLOP/s</code>） — 最新 0.8051（较上次 -0.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k32_n2"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8091, 0.8051]
```

</details>

<a id="metric-gemm-gflops-m59-k48-n48"></a>
<details>
<summary><code>gemm_gflops_m59_k48_n48</code>（单位：<code>GFLOP/s</code>） — 最新 1.1358（较上次 +0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k48_n48"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1289, 1.1358]
```

</details>

<a id="metric-gemm-gflops-m59-k48-n80"></a>
<details>
<summary><code>gemm_gflops_m59_k48_n80</code>（单位：<code>GFLOP/s</code>） — 最新 1.1366（较上次 -1.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k48_n80"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1512, 1.1366]
```

</details>

<a id="metric-gemm-gflops-m59-k64-n1"></a>
<details>
<summary><code>gemm_gflops_m59_k64_n1</code>（单位：<code>GFLOP/s</code>） — 最新 0.9923（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k64_n1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9923, 0.9923]
```

</details>

<a id="metric-gemm-gflops-m59-k64-n2"></a>
<details>
<summary><code>gemm_gflops_m59_k64_n2</code>（单位：<code>GFLOP/s</code>） — 最新 0.8273（较上次 -1.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k64_n2"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8355, 0.8273]
```

</details>

<a id="metric-gemm-gflops-m59-k64-n32"></a>
<details>
<summary><code>gemm_gflops_m59_k64_n32</code>（单位：<code>GFLOP/s</code>） — 最新 1.1373（较上次 +0.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k64_n32"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1270, 1.1373]
```

</details>

<a id="metric-gemm-gflops-m59-k64-n6"></a>
<details>
<summary><code>gemm_gflops_m59_k64_n6</code>（单位：<code>GFLOP/s</code>） — 最新 0.9691（较上次 -1.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k64_n6"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9801, 0.9691]
```

</details>

<a id="metric-gemm-gflops-m59-k8-n1"></a>
<details>
<summary><code>gemm_gflops_m59_k8_n1</code>（单位：<code>GFLOP/s</code>） — 最新 1.0319（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m59_k8_n1"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0319, 1.0319]
```

</details>

<a id="metric-gemm-gflops-m77-k20-n16"></a>
<details>
<summary><code>gemm_gflops_m77_k20_n16</code>（单位：<code>GFLOP/s</code>） — 最新 1.0724（较上次 -0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m77_k20_n16"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0788, 1.0724]
```

</details>

<a id="metric-gemm-gflops-m80-k36-n16"></a>
<details>
<summary><code>gemm_gflops_m80_k36_n16</code>（单位：<code>GFLOP/s</code>） — 最新 1.1339（较上次 +0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gemm_gflops_m80_k36_n16"
    x-axis ["11-06", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1320, 1.1339]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-11 17:59` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/eigen/5.0.1/2026-11-11-17-59-08_42999178817-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42999178817) |
| `2026-11-11 00:13` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/eigen/5.0.1/2026-11-11-00-13-29_42851606950-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42851606950) |
| `2026-11-08 22:57` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0405** | +0.2% | 44 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/eigen/5.0.1/2026-11-08-22-57-29_42492014913-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42492014913) |
| `2026-11-06 11:06` | [`11-06`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0381** | +40.6% | 44 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/eigen/5.0.1/2026-11-06-11-06-47_42147650637-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42147650637) |
| `2026-11-05 22:52` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/eigen/5.0.1/2026-11-05-22-52-25_42048464852-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42048464852) |
| `2026-11-05 13:00` | [`11-05`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7386** | — | 50 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/eigen/5.0.1/2026-11-05-13-00-56_41967737004-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41967737004) |
| `2026-11-03 21:27` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/eigen/5.0.1/2026-11-03-21-27-11_41642096608-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41642096608) |
| `2026-11-03 13:12` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/eigen/5.0.1/2026-11-03-13-12-23_41580960212-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41580960212) |
| `2026-11-02 13:48` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/eigen/5.0.1/2026-11-02-13-48-18_41394762525-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41394762525) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
