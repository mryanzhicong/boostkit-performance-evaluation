# scann `1.4.2` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`SearchRec` / 搜广推
> - **当前 Base 基线**：🔴&nbsp;**0.7612**（较上次：-3.5%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 4 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 13:38:22 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "scann 1.4.2 Overall Base Score"
    x-axis ["11-05", "11-08"]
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
    line [0.7889, 0.7612]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 15 项）

<a id="metric-deep-image-96-angular-build-time-s"></a>
<details>
<summary><code>deep-image-96-angular/build_time_s</code>（单位：<code>s</code>） — 最新 0.8469（较上次 -3.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "deep-image-96-angular/build_time_s"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8732, 0.8469]
```

</details>

<a id="metric-deep-image-96-angular-qps"></a>
<details>
<summary><code>deep-image-96-angular/qps</code>（单位：<code>queries/s</code>） — 最新 0.5408（较上次 +22.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "deep-image-96-angular/qps"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4421, 0.5408]
```

</details>

<a id="metric-deep-image-96-angular-recall-at-10"></a>
<details>
<summary><code>deep-image-96-angular/recall_at_10</code>（单位：<code>ratio</code>） — 最新 0.9999（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "deep-image-96-angular/recall_at_10"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9999, 0.9999]
```

</details>

<a id="metric-fashion-mnist-784-euclidean-build-time-s"></a>
<details>
<summary><code>fashion-mnist-784-euclidean/build_time_s</code>（单位：<code>s</code>） — 最新 0.7313（较上次 +7.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "fashion-mnist-784-euclidean/build_time_s"
    x-axis ["11-05", "11-08"]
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
    line [0.6833, 0.7313]
```

</details>

<a id="metric-fashion-mnist-784-euclidean-qps"></a>
<details>
<summary><code>fashion-mnist-784-euclidean/qps</code>（单位：<code>queries/s</code>） — 最新 0.3969（较上次 -19.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "fashion-mnist-784-euclidean/qps"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000]
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.4919, 0.3969]
```

</details>

<a id="metric-fashion-mnist-784-euclidean-recall-at-10"></a>
<details>
<summary><code>fashion-mnist-784-euclidean/recall_at_10</code>（单位：<code>ratio</code>） — 最新 0.9991（较上次 -0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "fashion-mnist-784-euclidean/recall_at_10"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0009, 0.9991]
```

</details>

<a id="metric-gist-960-euclidean-build-time-s"></a>
<details>
<summary><code>gist-960-euclidean/build_time_s</code>（单位：<code>s</code>） — 最新 0.7001（较上次 -4.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gist-960-euclidean/build_time_s"
    x-axis ["11-05", "11-08"]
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
    line [0.7341, 0.7001]
```

</details>

<a id="metric-gist-960-euclidean-qps"></a>
<details>
<summary><code>gist-960-euclidean/qps</code>（单位：<code>queries/s</code>） — 最新 0.9112（较上次 -4.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gist-960-euclidean/qps"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9577, 0.9112]
```

</details>

<a id="metric-gist-960-euclidean-recall-at-10"></a>
<details>
<summary><code>gist-960-euclidean/recall_at_10</code>（单位：<code>ratio</code>） — 最新 1.0009（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gist-960-euclidean/recall_at_10"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0010, 1.0009]
```

</details>

<a id="metric-glove-100-angular-build-time-s"></a>
<details>
<summary><code>glove-100-angular/build_time_s</code>（单位：<code>s</code>） — 最新 0.8160（较上次 +0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "glove-100-angular/build_time_s"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8126, 0.8160]
```

</details>

<a id="metric-glove-100-angular-qps"></a>
<details>
<summary><code>glove-100-angular/qps</code>（单位：<code>queries/s</code>） — 最新 0.4599（较上次 -14.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "glove-100-angular/qps"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.5372, 0.4599]
```

</details>

<a id="metric-glove-100-angular-recall-at-10"></a>
<details>
<summary><code>glove-100-angular/recall_at_10</code>（单位：<code>ratio</code>） — 最新 0.9998（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "glove-100-angular/recall_at_10"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [1.0000, 0.9998]
```

</details>

<a id="metric-sift-128-euclidean-build-time-s"></a>
<details>
<summary><code>sift-128-euclidean/build_time_s</code>（单位：<code>s</code>） — 最新 0.5800（较上次 -17.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sift-128-euclidean/build_time_s"
    x-axis ["11-05", "11-08"]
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
    line [0.7010, 0.5800]
```

</details>

<a id="metric-sift-128-euclidean-qps"></a>
<details>
<summary><code>sift-128-euclidean/qps</code>（单位：<code>queries/s</code>） — 最新 0.4352（较上次 -27.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sift-128-euclidean/qps"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000]
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.0000, 1.0000]
    line [0.5992, 0.4352]
```

</details>

<a id="metric-sift-128-euclidean-recall-at-10"></a>
<details>
<summary><code>sift-128-euclidean/recall_at_10</code>（单位：<code>ratio</code>） — 最新 1.0000（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "sift-128-euclidean/recall_at_10"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9997, 1.0000]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-10 15:28` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/scann/1.4.2/2026-11-10-15-28-21_42773711521-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42773711521) |
| `2026-11-08 04:50` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7612** | -3.5% | 15 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/scann/1.4.2/2026-11-08-04-50-25_42412532819-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42412532819) |
| `2026-11-05 13:08` | [`11-05`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7889** | — | 15 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/scann/1.4.2/2026-11-05-13-08-26_41969927708-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41969927708) |
| `2026-11-04 11:26` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/SearchRec/scann/1.4.2/2026-11-04-11-26-10_41765878832-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41765878832) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
