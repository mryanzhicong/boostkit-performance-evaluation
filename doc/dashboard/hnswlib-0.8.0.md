# hnswlib `0.8.0` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`SearchRec` / 搜广推
> - **当前 Base 基线**：🟢&nbsp;**1.0804**（较上次：+28.8%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 8 次（有效 Base 双架构对比 3 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib 0.8.0 Overall Base Score"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Score (aarch64 / x86_64)" 0.70 --> 1.20
    line [0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.0000, 1.0000, 1.0000]
    line [0.9970, 0.8389, 1.0804]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 15 项）

<a id="metric-hnswlib-deep-image-96-angular-build-time-s"></a>
<details>
<summary><code>hnswlib/deep-image-96-angular/build_time_s</code>（单位：<code>s</code>） — 最新 0.5537（较上次 +6.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/deep-image-96-angular/build_time_s"
    x-axis ["10-11", "11-08", "11-12"]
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
    line [0.5354, 0.5179, 0.5537]
```

</details>

<a id="metric-hnswlib-deep-image-96-angular-qps-wall"></a>
<details>
<summary><code>hnswlib/deep-image-96-angular/qps_wall</code>（单位：<code>queries/s</code>） — 最新 0.5706（较上次 +23.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/deep-image-96-angular/qps_wall"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000]
    line [0.5590, 0.4624, 0.5706]
```

</details>

<a id="metric-hnswlib-deep-image-96-angular-recall"></a>
<details>
<summary><code>hnswlib/deep-image-96-angular/recall</code>（单位：<code>ratio</code>） — 最新 1.0000（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/deep-image-96-angular/recall"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.0000, 1.0000, 1.0000]
    line [1.0002, 1.0001, 1.0000]
```

</details>

<a id="metric-hnswlib-fashion-mnist-784-euclidean-build-time-s"></a>
<details>
<summary><code>hnswlib/fashion-mnist-784-euclidean/build_time_s</code>（单位：<code>s</code>） — 最新 2.1248（较上次 +88.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-13 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-14 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/fashion-mnist-784-euclidean/build_time_s"
    x-axis ["10-11", "11-08", "11-12"]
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
    line [2.2047, 1.1288, 2.1248]
```

</details>

<a id="metric-hnswlib-fashion-mnist-784-euclidean-qps-wall"></a>
<details>
<summary><code>hnswlib/fashion-mnist-784-euclidean/qps_wall</code>（单位：<code>queries/s</code>） — 最新 1.7362（较上次 +50.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/fashion-mnist-784-euclidean/qps_wall"
    x-axis ["10-11", "11-08", "11-12"]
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
    line [1.3486, 1.1553, 1.7362]
```

</details>

<a id="metric-hnswlib-fashion-mnist-784-euclidean-recall"></a>
<details>
<summary><code>hnswlib/fashion-mnist-784-euclidean/recall</code>（单位：<code>ratio</code>） — 最新 1.0002（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/fashion-mnist-784-euclidean/recall"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.0000, 1.0000, 1.0000]
    line [1.0003, 1.0002, 1.0002]
```

</details>

<a id="metric-hnswlib-gist-960-euclidean-build-time-s"></a>
<details>
<summary><code>hnswlib/gist-960-euclidean/build_time_s</code>（单位：<code>s</code>） — 最新 0.5527（较上次 +31.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/gist-960-euclidean/build_time_s"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000]
    line [0.5155, 0.4204, 0.5527]
```

</details>

<a id="metric-hnswlib-gist-960-euclidean-qps-wall"></a>
<details>
<summary><code>hnswlib/gist-960-euclidean/qps_wall</code>（单位：<code>queries/s</code>） — 最新 1.0415（较上次 +48.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/gist-960-euclidean/qps_wall"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.20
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
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.0000, 1.0000, 1.0000]
    line [0.6504, 0.7039, 1.0415]
```

</details>

<a id="metric-hnswlib-gist-960-euclidean-recall"></a>
<details>
<summary><code>hnswlib/gist-960-euclidean/recall</code>（单位：<code>ratio</code>） — 最新 1.0011（较上次 +0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/gist-960-euclidean/recall"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.0000, 1.0000, 1.0000]
    line [0.9999, 1.0000, 1.0011]
```

</details>

<a id="metric-hnswlib-glove-100-angular-build-time-s"></a>
<details>
<summary><code>hnswlib/glove-100-angular/build_time_s</code>（单位：<code>s</code>） — 最新 1.0885（较上次 +22.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/glove-100-angular/build_time_s"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.20
    line [0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.0000, 1.0000, 1.0000]
    line [0.9547, 0.8903, 1.0885]
```

</details>

<a id="metric-hnswlib-glove-100-angular-qps-wall"></a>
<details>
<summary><code>hnswlib/glove-100-angular/qps_wall</code>（单位：<code>queries/s</code>） — 最新 0.5220（较上次 +48.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/glove-100-angular/qps_wall"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000]
    line [0.5353, 0.3510, 0.5220]
```

</details>

<a id="metric-hnswlib-glove-100-angular-recall"></a>
<details>
<summary><code>hnswlib/glove-100-angular/recall</code>（单位：<code>ratio</code>） — 最新 1.0002（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/glove-100-angular/recall"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.0000, 1.0000, 1.0000]
    line [0.9997, 1.0002, 1.0002]
```

</details>

<a id="metric-hnswlib-sift-128-euclidean-build-time-s"></a>
<details>
<summary><code>hnswlib/sift-128-euclidean/build_time_s</code>（单位：<code>s</code>） — 最新 1.4722（较上次 +40.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/sift-128-euclidean/build_time_s"
    x-axis ["10-11", "11-08", "11-12"]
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
    line [1.2774, 1.0516, 1.4722]
```

</details>

<a id="metric-hnswlib-sift-128-euclidean-qps-wall"></a>
<details>
<summary><code>hnswlib/sift-128-euclidean/qps_wall</code>（单位：<code>queries/s</code>） — 最新 1.5421（较上次 +71.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/sift-128-euclidean/qps_wall"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.70
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.0000, 1.0000, 1.0000]
    line [1.3743, 0.9013, 1.5421]
```

</details>

<a id="metric-hnswlib-sift-128-euclidean-recall"></a>
<details>
<summary><code>hnswlib/sift-128-euclidean/recall</code>（单位：<code>ratio</code>） — 最新 1.0001（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnswlib/sift-128-euclidean/recall"
    x-axis ["10-11", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500]
    line [1.0000, 1.0000, 1.0000]
    line [1.0001, 1.0001, 1.0001]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-15 10:56` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/hnswlib/0.8.0/optimized/2026-12-15-10-56-49_49448443917-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49448443917) |
| `2026-12-09 22:23` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/hnswlib/0.8.0/optimized/2026-12-09-22-23-54_48271271219-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/48271271219) |
| `2026-12-07 09:04` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/hnswlib/0.8.0/optimized/2026-12-07-09-04-12_47724580164-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47724580164) |
| `2026-12-04 00:43` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/hnswlib/0.8.0/optimized/2026-12-04-00-43-34_47149269764-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47149269764) |
| `2026-12-03 01:46` | — | `optimized` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/hnswlib/0.8.0/optimized/2026-12-03-01-46-23_46932987563-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46932987563) |
| `2026-11-12 21:22` | [`11-12`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0804** | +28.8% | 15 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/hnswlib/0.8.0/2026-11-12-21-22-53_43214275551-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43214275551) |
| `2026-11-08 04:05` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.8389** | -15.9% | 15 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/hnswlib/0.8.0/2026-11-08-04-05-03_42399669707-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42399669707) |
| `2026-10-11 11:50` | [`10-11`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9970** | — | 15 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/hnswlib/0.8.0/2026-10-11-11-50-24_38105761079-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/38105761079) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
