# ray `2.55.1` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`Bigdata` / 大数据
> - **当前 Base 基线**：🟠&nbsp;**0.9144**（较上次：-0.1%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 5 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-01 09:12:51 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "ray 2.55.1 Overall Base Score"
    x-axis ["11-05", "11-08"]
    y-axis "Score (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9150, 0.9144]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 1 项）

<a id="metric-shuffle-time"></a>
<details>
<summary><code>shuffle_time</code>（单位：<code>s</code>） — 最新 0.9144（较上次 -0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "shuffle_time"
    x-axis ["11-05", "11-08"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9150, 0.9144]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-12 16:36` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/ray/2.55.1/2026-11-12-16-36-48_43181172123-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43181172123) |
| `2026-11-11 04:33` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/ray/2.55.1/2026-11-11-04-33-13_42895773419-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42895773419) |
| `2026-11-08 09:16` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9144** | -0.1% | 1 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/ray/2.55.1/2026-11-08-09-16-31_42432702728-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42432702728) |
| `2026-11-05 12:12` | [`11-05`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9150** | — | 1 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/ray/2.55.1/2026-11-05-12-12-55_41965083350-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41965083350) |
| `2026-11-03 08:56` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/ray/2.55.1/2026-11-03-08-56-51_41555613817-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41555613817) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
