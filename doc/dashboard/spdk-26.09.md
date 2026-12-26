# spdk `26.09` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`BaseLibsAndAcceleration` / 基础库&加速库
> - **当前 Base 基线**：🔴&nbsp;**0.7150**（较上次：-61.7%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 7 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "spdk 26.09 Overall Base Score"
    x-axis ["11-05", "11-08"]
    y-axis "Score (aarch64 / x86_64)" 0.60 --> 2.00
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
    line [1.9000, 1.9000]
    line [1.0000, 1.0000]
    line [1.8692, 0.7150]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 40 项）

<a id="metric-randread-bs128k-qd32-single-iops"></a>
<details>
<summary><code>randread_bs128k_qd32_single / IOPS</code>（单位：<code>IOPS</code>） — 最新 0.5985（较上次 -43.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs128k_qd32_single / IOPS"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.20
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.0000, 1.0000]
    line [1.0571, 0.5985]
```

</details>

<a id="metric-randread-bs128k-qd32-single-mib-s"></a>
<details>
<summary><code>randread_bs128k_qd32_single / MiB/s</code>（单位：<code>MiB/s</code>） — 最新 0.5985（较上次 -43.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs128k_qd32_single / MiB/s"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.20
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.0000, 1.0000]
    line [1.0571, 0.5985]
```

</details>

<a id="metric-randread-bs128k-qd32-single-avg-latency-us"></a>
<details>
<summary><code>randread_bs128k_qd32_single / avg_latency_us</code>（单位：<code>us</code>） — 最新 0.5985（较上次 -43.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs128k_qd32_single / avg_latency_us"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.40 --> 1.20
    line [0.5000, 0.5000]
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.0000, 1.0000]
    line [1.0572, 0.5985]
```

</details>

<a id="metric-randread-bs128k-qd32-single-p99-latency-us"></a>
<details>
<summary><code>randread_bs128k_qd32_single / p99_latency_us</code>（单位：<code>us</code>） — 最新 0.6014（较上次 -97.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path, g.line-plot-13 path, g.line-plot-14 path, g.line-plot-15 path, g.line-plot-16 path, g.line-plot-17 path, g.line-plot-18 path, g.line-plot-19 path, g.line-plot-20 path, g.line-plot-21 path, g.line-plot-22 path, g.line-plot-23 path, g.line-plot-24 path, g.line-plot-25 path, g.line-plot-26 path, g.line-plot-27 path, g.line-plot-28 path, g.line-plot-29 path, g.line-plot-30 path, g.line-plot-31 path, g.line-plot-32 path, g.line-plot-33 path, g.line-plot-34 path, g.line-plot-35 path, g.line-plot-36 path, g.line-plot-37 path, g.line-plot-38 path, g.line-plot-39 path, g.line-plot-40 path, g.line-plot-41 path, g.line-plot-42 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-43 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-44 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs128k_qd32_single / p99_latency_us"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 22.80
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
    line [6.5000, 6.5000]
    line [7.0000, 7.0000]
    line [7.5000, 7.5000]
    line [8.0000, 8.0000]
    line [8.5000, 8.5000]
    line [9.0000, 9.0000]
    line [9.5000, 9.5000]
    line [10.0000, 10.0000]
    line [10.5000, 10.5000]
    line [11.0000, 11.0000]
    line [11.5000, 11.5000]
    line [12.0000, 12.0000]
    line [12.5000, 12.5000]
    line [13.0000, 13.0000]
    line [13.5000, 13.5000]
    line [14.0000, 14.0000]
    line [14.5000, 14.5000]
    line [15.0000, 15.0000]
    line [15.5000, 15.5000]
    line [16.0000, 16.0000]
    line [16.5000, 16.5000]
    line [17.0000, 17.0000]
    line [17.5000, 17.5000]
    line [18.0000, 18.0000]
    line [18.5000, 18.5000]
    line [19.0000, 19.0000]
    line [19.5000, 19.5000]
    line [20.0000, 20.0000]
    line [20.5000, 20.5000]
    line [21.0000, 21.0000]
    line [21.5000, 21.5000]
    line [22.0000, 22.0000]
    line [22.5000, 22.5000]
    line [1.0000, 1.0000]
    line [22.6760, 0.6014]
```

</details>

<a id="metric-randread-bs128k-qd32-single-peak-rss-mib"></a>
<details>
<summary><code>randread_bs128k_qd32_single / peak_rss_mib</code>（单位：<code>MiB</code>） — 最新 0.9042（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs128k_qd32_single / peak_rss_mib"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9039, 0.9042]
```

</details>

<a id="metric-randread-bs4k-qd128-single-iops"></a>
<details>
<summary><code>randread_bs4k_qd128_single / IOPS</code>（单位：<code>IOPS</code>） — 最新 0.6624（较上次 -49.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd128_single / IOPS"
    x-axis ["11-05", "11-08"]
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
    line [1.3174, 0.6624]
```

</details>

<a id="metric-randread-bs4k-qd128-single-mib-s"></a>
<details>
<summary><code>randread_bs4k_qd128_single / MiB/s</code>（单位：<code>MiB/s</code>） — 最新 0.6624（较上次 -49.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd128_single / MiB/s"
    x-axis ["11-05", "11-08"]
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
    line [1.3174, 0.6624]
```

</details>

<a id="metric-randread-bs4k-qd128-single-avg-latency-us"></a>
<details>
<summary><code>randread_bs4k_qd128_single / avg_latency_us</code>（单位：<code>us</code>） — 最新 0.6625（较上次 -49.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd128_single / avg_latency_us"
    x-axis ["11-05", "11-08"]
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
    line [1.3177, 0.6625]
```

</details>

<a id="metric-randread-bs4k-qd128-single-p99-latency-us"></a>
<details>
<summary><code>randread_bs4k_qd128_single / p99_latency_us</code>（单位：<code>us</code>） — 最新 0.6920（较上次 -27.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd128_single / p99_latency_us"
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
    line [0.9512, 0.6920]
```

</details>

<a id="metric-randread-bs4k-qd128-single-peak-rss-mib"></a>
<details>
<summary><code>randread_bs4k_qd128_single / peak_rss_mib</code>（单位：<code>MiB</code>） — 最新 0.8974（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd128_single / peak_rss_mib"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8974, 0.8974]
```

</details>

<a id="metric-randread-bs4k-qd1-single-iops"></a>
<details>
<summary><code>randread_bs4k_qd1_single / IOPS</code>（单位：<code>IOPS</code>） — 最新 0.6413（较上次 -48.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd1_single / IOPS"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.40
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2491, 0.6413]
```

</details>

<a id="metric-randread-bs4k-qd1-single-mib-s"></a>
<details>
<summary><code>randread_bs4k_qd1_single / MiB/s</code>（单位：<code>MiB/s</code>） — 最新 0.6413（较上次 -48.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd1_single / MiB/s"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.40
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2491, 0.6413]
```

</details>

<a id="metric-randread-bs4k-qd1-single-avg-latency-us"></a>
<details>
<summary><code>randread_bs4k_qd1_single / avg_latency_us</code>（单位：<code>us</code>） — 最新 0.6207（较上次 -50.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd1_single / avg_latency_us"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.40
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2414, 0.6207]
```

</details>

<a id="metric-randread-bs4k-qd1-single-p99-latency-us"></a>
<details>
<summary><code>randread_bs4k_qd1_single / p99_latency_us</code>（单位：<code>us</code>） — 最新 0.9050（较上次 -5.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd1_single / p99_latency_us"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9561, 0.9050]
```

</details>

<a id="metric-randread-bs4k-qd1-single-peak-rss-mib"></a>
<details>
<summary><code>randread_bs4k_qd1_single / peak_rss_mib</code>（单位：<code>MiB</code>） — 最新 0.8911（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd1_single / peak_rss_mib"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8912, 0.8911]
```

</details>

<a id="metric-randread-bs4k-qd32-multi4-iops"></a>
<details>
<summary><code>randread_bs4k_qd32_multi4 / IOPS</code>（单位：<code>IOPS</code>） — 最新 0.5855（较上次 -12.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd32_multi4 / IOPS"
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
    line [0.6710, 0.5855]
```

</details>

<a id="metric-randread-bs4k-qd32-multi4-mib-s"></a>
<details>
<summary><code>randread_bs4k_qd32_multi4 / MiB/s</code>（单位：<code>MiB/s</code>） — 最新 0.5855（较上次 -12.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd32_multi4 / MiB/s"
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
    line [0.6710, 0.5855]
```

</details>

<a id="metric-randread-bs4k-qd32-multi4-avg-latency-us"></a>
<details>
<summary><code>randread_bs4k_qd32_multi4 / avg_latency_us</code>（单位：<code>us</code>） — 最新 0.5862（较上次 -12.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd32_multi4 / avg_latency_us"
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
    line [0.6719, 0.5862]
```

</details>

<a id="metric-randread-bs4k-qd32-multi4-p99-latency-us"></a>
<details>
<summary><code>randread_bs4k_qd32_multi4 / p99_latency_us</code>（单位：<code>us</code>） — 最新 0.7866（较上次 -23.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd32_multi4 / p99_latency_us"
    x-axis ["11-05", "11-08"]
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
    line [1.0312, 0.7866]
```

</details>

<a id="metric-randread-bs4k-qd32-multi4-peak-rss-mib"></a>
<details>
<summary><code>randread_bs4k_qd32_multi4 / peak_rss_mib</code>（单位：<code>MiB</code>） — 最新 0.9017（较上次 -0.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd32_multi4 / peak_rss_mib"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9084, 0.9017]
```

</details>

<a id="metric-randread-bs4k-qd32-single-iops"></a>
<details>
<summary><code>randread_bs4k_qd32_single / IOPS</code>（单位：<code>IOPS</code>） — 最新 0.6514（较上次 -49.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd32_single / IOPS"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.40
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2991, 0.6514]
```

</details>

<a id="metric-randread-bs4k-qd32-single-mib-s"></a>
<details>
<summary><code>randread_bs4k_qd32_single / MiB/s</code>（单位：<code>MiB/s</code>） — 最新 0.6514（较上次 -49.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd32_single / MiB/s"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.40
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2991, 0.6514]
```

</details>

<a id="metric-randread-bs4k-qd32-single-avg-latency-us"></a>
<details>
<summary><code>randread_bs4k_qd32_single / avg_latency_us</code>（单位：<code>us</code>） — 最新 0.6507（较上次 -49.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd32_single / avg_latency_us"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.40
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.0000, 1.0000]
    line [1.2993, 0.6507]
```

</details>

<a id="metric-randread-bs4k-qd32-single-p99-latency-us"></a>
<details>
<summary><code>randread_bs4k_qd32_single / p99_latency_us</code>（单位：<code>us</code>） — 最新 0.7012（较上次 -16.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd32_single / p99_latency_us"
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
    line [0.8395, 0.7012]
```

</details>

<a id="metric-randread-bs4k-qd32-single-peak-rss-mib"></a>
<details>
<summary><code>randread_bs4k_qd32_single / peak_rss_mib</code>（单位：<code>MiB</code>） — 最新 0.8975（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs4k_qd32_single / peak_rss_mib"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8977, 0.8975]
```

</details>

<a id="metric-randread-bs64k-qd32-single-iops"></a>
<details>
<summary><code>randread_bs64k_qd32_single / IOPS</code>（单位：<code>IOPS</code>） — 最新 0.6111（较上次 -42.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs64k_qd32_single / IOPS"
    x-axis ["11-05", "11-08"]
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
    line [1.0561, 0.6111]
```

</details>

<a id="metric-randread-bs64k-qd32-single-mib-s"></a>
<details>
<summary><code>randread_bs64k_qd32_single / MiB/s</code>（单位：<code>MiB/s</code>） — 最新 0.6111（较上次 -42.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs64k_qd32_single / MiB/s"
    x-axis ["11-05", "11-08"]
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
    line [1.0561, 0.6111]
```

</details>

<a id="metric-randread-bs64k-qd32-single-avg-latency-us"></a>
<details>
<summary><code>randread_bs64k_qd32_single / avg_latency_us</code>（单位：<code>us</code>） — 最新 0.6111（较上次 -42.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs64k_qd32_single / avg_latency_us"
    x-axis ["11-05", "11-08"]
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
    line [1.0562, 0.6111]
```

</details>

<a id="metric-randread-bs64k-qd32-single-p99-latency-us"></a>
<details>
<summary><code>randread_bs64k_qd32_single / p99_latency_us</code>（单位：<code>us</code>） — 最新 0.6038（较上次 -94.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path, g.line-plot-13 path, g.line-plot-14 path, g.line-plot-15 path, g.line-plot-16 path, g.line-plot-17 path, g.line-plot-18 path, g.line-plot-19 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-20 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-21 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs64k_qd32_single / p99_latency_us"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 11.40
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
    line [6.5000, 6.5000]
    line [7.0000, 7.0000]
    line [7.5000, 7.5000]
    line [8.0000, 8.0000]
    line [8.5000, 8.5000]
    line [9.0000, 9.0000]
    line [9.5000, 9.5000]
    line [10.0000, 10.0000]
    line [10.5000, 10.5000]
    line [11.0000, 11.0000]
    line [1.0000, 1.0000]
    line [11.2102, 0.6038]
```

</details>

<a id="metric-randread-bs64k-qd32-single-peak-rss-mib"></a>
<details>
<summary><code>randread_bs64k_qd32_single / peak_rss_mib</code>（单位：<code>MiB</code>） — 最新 0.8977（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randread_bs64k_qd32_single / peak_rss_mib"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8973, 0.8977]
```

</details>

<a id="metric-randrw-bs4k-qd32-single-iops"></a>
<details>
<summary><code>randrw_bs4k_qd32_single / IOPS</code>（单位：<code>IOPS</code>） — 最新 0.6195（较上次 -47.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randrw_bs4k_qd32_single / IOPS"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.30
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [1.1828, 0.6195]
```

</details>

<a id="metric-randrw-bs4k-qd32-single-mib-s"></a>
<details>
<summary><code>randrw_bs4k_qd32_single / MiB/s</code>（单位：<code>MiB/s</code>） — 最新 0.6195（较上次 -47.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randrw_bs4k_qd32_single / MiB/s"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.30
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [1.1827, 0.6195]
```

</details>

<a id="metric-randrw-bs4k-qd32-single-avg-latency-us"></a>
<details>
<summary><code>randrw_bs4k_qd32_single / avg_latency_us</code>（单位：<code>us</code>） — 最新 0.6193（较上次 -47.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randrw_bs4k_qd32_single / avg_latency_us"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.50 --> 1.30
    line [0.6000, 0.6000]
    line [0.7000, 0.7000]
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.0000, 1.0000]
    line [1.1822, 0.6193]
```

</details>

<a id="metric-randrw-bs4k-qd32-single-p99-latency-us"></a>
<details>
<summary><code>randrw_bs4k_qd32_single / p99_latency_us</code>（单位：<code>us</code>） — 最新 0.6625（较上次 -8.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randrw_bs4k_qd32_single / p99_latency_us"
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
    line [0.7211, 0.6625]
```

</details>

<a id="metric-randrw-bs4k-qd32-single-peak-rss-mib"></a>
<details>
<summary><code>randrw_bs4k_qd32_single / peak_rss_mib</code>（单位：<code>MiB</code>） — 最新 0.8975（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randrw_bs4k_qd32_single / peak_rss_mib"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8976, 0.8975]
```

</details>

<a id="metric-randwrite-bs4k-qd32-single-iops"></a>
<details>
<summary><code>randwrite_bs4k_qd32_single / IOPS</code>（单位：<code>IOPS</code>） — 最新 0.8281（较上次 -46.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randwrite_bs4k_qd32_single / IOPS"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.70
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [1.5579, 0.8281]
```

</details>

<a id="metric-randwrite-bs4k-qd32-single-mib-s"></a>
<details>
<summary><code>randwrite_bs4k_qd32_single / MiB/s</code>（单位：<code>MiB/s</code>） — 最新 0.8281（较上次 -46.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randwrite_bs4k_qd32_single / MiB/s"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.70
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [1.5579, 0.8281]
```

</details>

<a id="metric-randwrite-bs4k-qd32-single-avg-latency-us"></a>
<details>
<summary><code>randwrite_bs4k_qd32_single / avg_latency_us</code>（单位：<code>us</code>） — 最新 0.8297（较上次 -46.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randwrite_bs4k_qd32_single / avg_latency_us"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.70
    line [0.8000, 0.8000]
    line [0.9000, 0.9000]
    line [1.1000, 1.1000]
    line [1.2000, 1.2000]
    line [1.3000, 1.3000]
    line [1.4000, 1.4000]
    line [1.5000, 1.5000]
    line [1.6000, 1.6000]
    line [1.0000, 1.0000]
    line [1.5600, 0.8297]
```

</details>

<a id="metric-randwrite-bs4k-qd32-single-p99-latency-us"></a>
<details>
<summary><code>randwrite_bs4k_qd32_single / p99_latency_us</code>（单位：<code>us</code>） — 最新 0.8889（较上次 -13.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randwrite_bs4k_qd32_single / p99_latency_us"
    x-axis ["11-05", "11-08"]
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
    line [1.0256, 0.8889]
```

</details>

<a id="metric-randwrite-bs4k-qd32-single-peak-rss-mib"></a>
<details>
<summary><code>randwrite_bs4k_qd32_single / peak_rss_mib</code>（单位：<code>MiB</code>） — 最新 0.8976（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "randwrite_bs4k_qd32_single / peak_rss_mib"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8977, 0.8976]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-11 01:17` | — | `base` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/spdk/26.09/2026-12-11-01-17-58_48600918861-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/48600918861) |
| `2026-11-26 14:48` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/spdk/26.09/2026-11-26-14-48-03_45769431633-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/45769431633) |
| `2026-11-11 01:49` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/spdk/26.09/2026-11-11-01-49-21_42867162660-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42867162660) |
| `2026-11-08 23:09` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7150** | -61.7% | 40 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/spdk/26.09/2026-11-08-23-09-32_42492508815-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42492508815) |
| `2026-11-05 15:27` | [`11-05`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.8692** | — | 40 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/spdk/26.09/2026-11-05-15-27-50_41984521740-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41984521740) |
| `2026-11-03 20:44` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/spdk/26.09/2026-11-03-20-44-43_41633341191-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41633341191) |
| `2026-11-02 23:25` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/spdk/26.09/2026-11-02-23-25-11_41469916194-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41469916194) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
