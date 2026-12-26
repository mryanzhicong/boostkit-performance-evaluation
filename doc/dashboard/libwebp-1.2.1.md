# libwebp `1.2.1` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`ArmNative` / ARM原生
> - **当前 Base 基线**：🟠&nbsp;**0.9763**（较上次：+46.2%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 6 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "libwebp 1.2.1 Overall Base Score"
    x-axis ["11-06", "11-11"]
    y-axis "Score (aarch64 / x86_64)" 0.50 --> 1.10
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
    line [0.6678, 0.9763]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-15 15:51` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libwebp/1.2.1/optimized/2026-12-15-15-51-18_49491267762-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49491267762) |
| `2026-12-09 21:44` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libwebp/1.2.1/optimized/2026-12-09-21-44-00_48271248649-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/48271248649) |
| `2026-12-01 15:03` | — | `optimized` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libwebp/1.2.1/optimized/2026-12-01-15-03-10_46594903201-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46594903201) |
| `2026-12-01 14:58` | — | `optimized` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libwebp/1.2.1/optimized/2026-12-01-14-58-44_46593283781-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46593283781) |
| `2026-11-11 09:22` | [`11-11`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9763** | +46.2% | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libwebp/1.2.1/2026-11-11-09-22-45_42937534929-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42937534929) |
| `2026-11-06 20:35` | [`11-06`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.6678** | — | 1 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/ArmNative/libwebp/1.2.1/2026-11-06-20-35-02_42218210771-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42218210771) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
