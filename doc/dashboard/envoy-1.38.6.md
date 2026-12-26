# envoy `1.38.6` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`Virtualization` / 虚拟化
> - **当前 Base 基线**：🔴&nbsp;**0.4323**（较上次：-38.5%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 18 次（有效 Base 双架构对比 5 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "envoy 1.38.6 Overall Base Score"
    x-axis ["10-13", "11-11", "11-12", "11-13", "11-16"]
    y-axis "Score (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7498, 0.7074, 0.6844, 0.7029, 0.4323]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 8 项）

<a id="metric-direct-response-http-req-duration-avg"></a>
<details>
<summary><code>direct_response :: http_req_duration.avg</code>（单位：<code>ms</code>） — 最新 0.4219（较上次 -44.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "direct_response :: http_req_duration.avg"
    x-axis ["10-13", "11-11", "11-12", "11-13", "11-16"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7441, 0.7693, 0.7351, 0.7576, 0.4219]
```

</details>

<a id="metric-direct-response-http-req-duration-p-95"></a>
<details>
<summary><code>direct_response :: http_req_duration.p(95)</code>（单位：<code>ms</code>） — 最新 0.3545（较上次 -54.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "direct_response :: http_req_duration.p(95)"
    x-axis ["10-13", "11-11", "11-12", "11-13", "11-16"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7164, 0.7516, 0.7175, 0.7705, 0.3545]
```

</details>

<a id="metric-direct-response-http-reqs-count"></a>
<details>
<summary><code>direct_response :: http_reqs.count</code>（单位：<code>requests</code>） — 最新 0.4399（较上次 -30.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "direct_response :: http_reqs.count"
    x-axis ["10-13", "11-11", "11-12", "11-13", "11-16"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.6348, 0.6423, 0.6097, 0.6281, 0.4399]
```

</details>

<a id="metric-direct-response-http-reqs-rate"></a>
<details>
<summary><code>direct_response :: http_reqs.rate</code>（单位：<code>requests/s</code>） — 最新 0.4398（较上次 -30.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "direct_response :: http_reqs.rate"
    x-axis ["10-13", "11-11", "11-12", "11-13", "11-16"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.6348, 0.6421, 0.6097, 0.6281, 0.4398]
```

</details>

<a id="metric-reverse-proxy-http-req-duration-avg"></a>
<details>
<summary><code>reverse_proxy :: http_req_duration.avg</code>（单位：<code>ms</code>） — 最新 0.4724（较上次 -40.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "reverse_proxy :: http_req_duration.avg"
    x-axis ["10-13", "11-11", "11-12", "11-13", "11-16"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.8407, 0.7861, 0.7700, 0.7918, 0.4724]
```

</details>

<a id="metric-reverse-proxy-http-req-duration-p-95"></a>
<details>
<summary><code>reverse_proxy :: http_req_duration.p(95)</code>（单位：<code>ms</code>） — 最新 0.3758（较上次 -49.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "reverse_proxy :: http_req_duration.p(95)"
    x-axis ["10-13", "11-11", "11-12", "11-13", "11-16"]
    y-axis "Ratio (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.9671, 0.7518, 0.7416, 0.7502, 0.3758]
```

</details>

<a id="metric-reverse-proxy-http-reqs-count"></a>
<details>
<summary><code>reverse_proxy :: http_reqs.count</code>（单位：<code>requests</code>） — 最新 0.4770（较上次 -26.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "reverse_proxy :: http_reqs.count"
    x-axis ["10-13", "11-11", "11-12", "11-13", "11-16"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7303, 0.6579, 0.6456, 0.6486, 0.4770]
```

</details>

<a id="metric-reverse-proxy-http-reqs-rate"></a>
<details>
<summary><code>reverse_proxy :: http_reqs.rate</code>（单位：<code>requests/s</code>） — 最新 0.4768（较上次 -26.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "reverse_proxy :: http_reqs.rate"
    x-axis ["10-13", "11-11", "11-12", "11-13", "11-16"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.7302, 0.6579, 0.6457, 0.6486, 0.4768]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-16 17:31` | [`11-16`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.4323** | -38.5% | 8 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-17-31-11_43839757736-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43839757736) |
| `2026-11-16 17:09` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-17-09-07_43836567485-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43836567485) |
| `2026-11-16 16:49` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-16-49-02_43833771392-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43833771392) |
| `2026-11-16 16:41` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-16-41-53_43832928440-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43832928440) |
| `2026-11-16 15:56` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-15-56-46_43827034750-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43827034750) |
| `2026-11-16 15:53` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-15-53-01_43826470698-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43826470698) |
| `2026-11-16 15:45` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-15-45-41_43825726285-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43825726285) |
| `2026-11-16 15:16` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-15-16-46_43822325505-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43822325505) |
| `2026-11-16 15:10` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-15-10-33_43821567622-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43821567622) |
| `2026-11-16 14:57` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-14-57-57_43819942865-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43819942865) |
| `2026-11-16 14:17` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-14-17-07_43815381293-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43815381293) |
| `2026-11-16 14:06` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-16-14-06-34_43789417289-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43789417289) |
| `2026-11-14 10:58` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-14-10-58-07_43548788368-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43548788368) |
| `2026-11-13 11:11` | [`11-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7029** | +2.7% | 8 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-13-11-11-11_43356611684-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43356611684) |
| `2026-11-12 09:12` | [`11-12`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.6844** | -3.3% | 8 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-12-09-12-44_43132550825-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43132550825) |
| `2026-11-11 19:16` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-11-19-16-20_43010252150-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43010252150) |
| `2026-11-11 11:03` | [`11-11`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7074** | -5.7% | 8 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-11-11-11-03-28_42949810409-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42949810409) |
| `2026-10-13 10:55` | [`10-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7498** | — | 8 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Virtualization/envoy/1.38.6/2026-10-13-10-55-27_38338314425-2/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/38338314425) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
