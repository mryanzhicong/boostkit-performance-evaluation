# redis `7.0.15` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`Database` / 数据库
> - **当前 Base 基线**：🟢&nbsp;**2.2921**（较上次：+12.1%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 4 次（有效 Base 双架构对比 3 次）
> - **更新时间**：`2026-12-01 09:12:51 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-13 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-14 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "redis 7.0.15 Overall Base Score"
    x-axis ["10-12", "11-08", "11-12"]
    y-axis "Score (aarch64 / x86_64)" 0.90 --> 2.40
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
    line [1.0353, 2.0453, 2.2921]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 6 项）

<a id="metric-40-clients-get-requests-per-second"></a>
<details>
<summary><code>40 clients GET: requests per second</code>（单位：<code>requests/s</code>） — 最新 2.2878（较上次 +13.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path, g.line-plot-12 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-13 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-14 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "40 clients GET: requests per second"
    x-axis ["10-12", "11-08", "11-12"]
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
    line [1.0461, 2.0232, 2.2878]
```

</details>

<a id="metric-40-clients-set-requests-per-second"></a>
<details>
<summary><code>40 clients SET: requests per second</code>（单位：<code>requests/s</code>） — 最新 2.3594（较上次 +16.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "40 clients SET: requests per second"
    x-axis ["10-12", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.50
    line [1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000]
    line [1.0000, 1.0000, 1.0000]
    line [1.0444, 2.0278, 2.3594]
```

</details>

<a id="metric-60-clients-get-requests-per-second"></a>
<details>
<summary><code>60 clients GET: requests per second</code>（单位：<code>requests/s</code>） — 最新 2.1487（较上次 +0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "60 clients GET: requests per second"
    x-axis ["10-12", "11-08", "11-12"]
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
    line [1.0172, 2.1357, 2.1487]
```

</details>

<a id="metric-60-clients-set-requests-per-second"></a>
<details>
<summary><code>60 clients SET: requests per second</code>（单位：<code>requests/s</code>） — 最新 2.1214（较上次 +8.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "60 clients SET: requests per second"
    x-axis ["10-12", "11-08", "11-12"]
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
    line [1.0162, 1.9498, 2.1214]
```

</details>

<a id="metric-80-clients-get-requests-per-second"></a>
<details>
<summary><code>80 clients GET: requests per second</code>（单位：<code>requests/s</code>） — 最新 2.3160（较上次 +14.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "80 clients GET: requests per second"
    x-axis ["10-12", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.50
    line [1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000]
    line [1.0000, 1.0000, 1.0000]
    line [1.0474, 2.0193, 2.3160]
```

</details>

<a id="metric-80-clients-set-requests-per-second"></a>
<details>
<summary><code>80 clients SET: requests per second</code>（单位：<code>requests/s</code>） — 最新 2.5191（较上次 +19.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "80 clients SET: requests per second"
    x-axis ["10-12", "11-08", "11-12"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 2.70
    line [1.2000, 1.2000, 1.2000]
    line [1.4000, 1.4000, 1.4000]
    line [1.6000, 1.6000, 1.6000]
    line [1.8000, 1.8000, 1.8000]
    line [2.0000, 2.0000, 2.0000]
    line [2.2000, 2.2000, 2.2000]
    line [2.4000, 2.4000, 2.4000]
    line [2.6000, 2.6000, 2.6000]
    line [1.0000, 1.0000, 1.0000]
    line [1.0406, 2.1161, 2.5191]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-12 19:43` | [`11-12`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**2.2921** | +12.1% | 6 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/redis/7.0.15/2026-11-12-19-43-21_43208739438-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43208739438) |
| `2026-11-11 07:42` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/redis/7.0.15/2026-11-11-07-42-13_42924244305-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42924244305) |
| `2026-11-08 14:06` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**2.0453** | +97.6% | 6 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/redis/7.0.15/2026-11-08-14-06-22_42452300986-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42452300986) |
| `2026-10-12 21:08` | [`10-12`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0353** | — | 6 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Database/redis/7.0.15/2026-10-12-21-08-21_38252630782-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/38252630782) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
