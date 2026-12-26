# uavs3d `1.2` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`Others` / 其他
> - **当前 Base 基线**：🟢&nbsp;**1.0713**（较上次：+10.5%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 4 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "uavs3d 1.2 Overall Base Score"
    x-axis ["11-12", "11-19"]
    y-axis "Score (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9696, 1.0713]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 2 项）

<a id="metric-film2012-1080p-q32-decode-c16"></a>
<details>
<summary><code>Film2012_1080p_q32_decode_c16</code>（单位：<code>ms/frame</code>） — 最新 1.0627（较上次 +9.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "Film2012_1080p_q32_decode_c16"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9744, 1.0627]
```

</details>

<a id="metric-film2012-1080p-q32-decode-c24"></a>
<details>
<summary><code>Film2012_1080p_q32_decode_c24</code>（单位：<code>ms/frame</code>） — 最新 1.0799（较上次 +11.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "Film2012_1080p_q32_decode_c24"
    x-axis ["11-12", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9648, 1.0799]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-21 08:25` | — | `base` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/uavs3d/1.2/2026-12-21-08-25-23_50666772752-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/50666772752) |
| `2026-11-19 21:26` | [`11-19`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0713** | +10.5% | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/uavs3d/1.2/2026-11-19-21-26-38_44531224351-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44531224351) |
| `2026-11-12 09:42` | [`11-12`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9696** | — | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/uavs3d/1.2/2026-11-12-09-42-35_43135676617-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43135676617) |
| `2026-11-12 09:19` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Others/uavs3d/1.2/2026-11-12-09-19-58_43133008380-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43133008380) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
