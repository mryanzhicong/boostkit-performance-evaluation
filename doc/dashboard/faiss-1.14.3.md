# faiss `1.14.3` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`SearchRec` / 搜广推
> - **当前 Base 基线**：🟢&nbsp;**1.5809**（较上次：+58.7%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 4 次（有效 Base 双架构对比 3 次）
> - **更新时间**：`2026-12-26 13:38:22 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "faiss 1.14.3 Overall Base Score"
    x-axis ["08-19", "10-10", "11-08"]
    y-axis "Score (aarch64 / x86_64)" 0.80 --> 1.70
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.4000, 1.4000, 1.4000]
    line [1.5000, 1.5000, 1.5000]
    line [1.6000, 1.6000, 1.6000]
    line [1.0000, 1.0000, 1.0000]
    line [1.5785, 0.9964, 1.5809]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 15 项）

<a id="metric-hnsw-deep-image-96-angular-build-time-s"></a>
<details>
<summary><code>hnsw/deep-image-96-angular/build_time_s</code>（单位：<code>s</code>） — 最新 1.9632（较上次 +320.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/deep-image-96-angular/build_time_s"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 2.10
    line [0.4000, 0.4000]
    line [0.6000, 0.6000]
    line [0.8000, 0.8000]
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [1.0000, 1.0000]
    line [0.4664, 1.9632]
```

</details>

<a id="metric-hnsw-deep-image-96-angular-qps-wall"></a>
<details>
<summary><code>hnsw/deep-image-96-angular/qps_wall</code>（单位：<code>queries/s</code>） — 最新 2.3439（较上次 +165.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/deep-image-96-angular/qps_wall"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 2.50
    line [0.8000, 0.8000]
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [2.2000, 2.2000]
    line [2.4000, 2.4000]
    line [1.0000, 1.0000]
    line [0.8822, 2.3439]
```

</details>

<a id="metric-hnsw-deep-image-96-angular-recall"></a>
<details>
<summary><code>hnsw/deep-image-96-angular/recall</code>（单位：<code>ratio</code>） — 最新 1.0000（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/deep-image-96-angular/recall"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0004, 1.0000]
```

</details>

<a id="metric-hnsw-fashion-mnist-784-euclidean-build-time-s"></a>
<details>
<summary><code>hnsw/fashion-mnist-784-euclidean/build_time_s</code>（单位：<code>s</code>） — 最新 2.6203（较上次 +52.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/fashion-mnist-784-euclidean/build_time_s"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.80
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [2.2000, 2.2000]
    line [2.4000, 2.4000]
    line [2.6000, 2.6000]
    line [1.0000, 1.0000]
    line [1.7153, 2.6203]
```

</details>

<a id="metric-hnsw-fashion-mnist-784-euclidean-qps-wall"></a>
<details>
<summary><code>hnsw/fashion-mnist-784-euclidean/qps_wall</code>（单位：<code>queries/s</code>） — 最新 1.3542（较上次 +0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/fashion-mnist-784-euclidean/qps_wall"
    x-axis ["10-10", "11-08"]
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
    line [1.3456, 1.3542]
```

</details>

<a id="metric-hnsw-fashion-mnist-784-euclidean-recall"></a>
<details>
<summary><code>hnsw/fashion-mnist-784-euclidean/recall</code>（单位：<code>ratio</code>） — 最新 0.9999（较上次 -0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/fashion-mnist-784-euclidean/recall"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0005, 0.9999]
```

</details>

<a id="metric-hnsw-gist-960-euclidean-build-time-s"></a>
<details>
<summary><code>hnsw/gist-960-euclidean/build_time_s</code>（单位：<code>s</code>） — 最新 1.7545（较上次 +238.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-13 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-14 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/gist-960-euclidean/build_time_s"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.90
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
    line [1.8000, 1.8000]
    line [1.0000, 1.0000]
    line [0.5189, 1.7545]
```

</details>

<a id="metric-hnsw-gist-960-euclidean-qps-wall"></a>
<details>
<summary><code>hnsw/gist-960-euclidean/qps_wall</code>（单位：<code>queries/s</code>） — 最新 1.3220（较上次 +95.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/gist-960-euclidean/qps_wall"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.50
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.0000, 1.0000]
    line [0.6751, 1.3220]
```

</details>

<a id="metric-hnsw-gist-960-euclidean-recall"></a>
<details>
<summary><code>hnsw/gist-960-euclidean/recall</code>（单位：<code>ratio</code>） — 最新 0.9987（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/gist-960-euclidean/recall"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9986, 0.9987]
```

</details>

<a id="metric-hnsw-glove-100-angular-build-time-s"></a>
<details>
<summary><code>hnsw/glove-100-angular/build_time_s</code>（单位：<code>s</code>） — 最新 2.2171（较上次 +202.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/glove-100-angular/build_time_s"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 2.40
    line [0.8000, 0.8000]
    line [1.2000, 1.2000]
    line [1.4000, 1.4000]
    line [1.6000, 1.6000]
    line [1.8000, 1.8000]
    line [2.0000, 2.0000]
    line [2.2000, 2.2000]
    line [1.0000, 1.0000]
    line [0.7333, 2.2171]
```

</details>

<a id="metric-hnsw-glove-100-angular-qps-wall"></a>
<details>
<summary><code>hnsw/glove-100-angular/qps_wall</code>（单位：<code>queries/s</code>） — 最新 1.1412（较上次 +24.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/glove-100-angular/qps_wall"
    x-axis ["10-10", "11-08"]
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
    line [0.9186, 1.1412]
```

</details>

<a id="metric-hnsw-glove-100-angular-recall"></a>
<details>
<summary><code>hnsw/glove-100-angular/recall</code>（单位：<code>ratio</code>） — 最新 1.0001（较上次 +0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/glove-100-angular/recall"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9996, 1.0001]
```

</details>

<a id="metric-hnsw-sift-128-euclidean-build-time-s"></a>
<details>
<summary><code>hnsw/sift-128-euclidean/build_time_s</code>（单位：<code>s</code>） — 最新 2.9428（较上次 +206.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/sift-128-euclidean/build_time_s"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 3.10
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
    line [1.0000, 1.0000]
    line [0.9599, 2.9428]
```

</details>

<a id="metric-hnsw-sift-128-euclidean-qps-wall"></a>
<details>
<summary><code>hnsw/sift-128-euclidean/qps_wall</code>（单位：<code>queries/s</code>） — 最新 1.0557（较上次 -39.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/sift-128-euclidean/qps_wall"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.90
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.7000, 1.7000]
    line [1.8000, 1.8000]
    line [1.0000, 1.0000]
    line [1.7315, 1.0557]
```

</details>

<a id="metric-hnsw-sift-128-euclidean-recall"></a>
<details>
<summary><code>hnsw/sift-128-euclidean/recall</code>（单位：<code>ratio</code>） — 最新 0.9998（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "hnsw/sift-128-euclidean/recall"
    x-axis ["10-10", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0002, 0.9998]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-10 17:25` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/faiss/1.14.3/2026-11-10-17-25-55_42786170073-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42786170073) |
| `2026-11-08 03:13` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.5809** | +58.7% | 15 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/faiss/1.14.3/2026-11-08-03-13-22_42362468077-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42362468077) |
| `2026-10-10 19:10` | [`10-10`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9964** | -36.9% | 15 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/faiss/1.14.3/2026-10-10-19-10-30_38043065570-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/38043065570) |
| `2026-08-19 11:38` | [`08-19`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.5785** | — | 18 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/faiss/1.14.3/2026-08-19-11-38-34_32212490807-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32212490807) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
