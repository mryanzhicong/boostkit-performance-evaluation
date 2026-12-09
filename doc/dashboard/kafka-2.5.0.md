# kafka `2.5.0` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`Bigdata` / 大数据
> - **当前 Base 基线**：🟠&nbsp;**0.8541**（较上次：-0.7%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 9 次（有效 Base 双架构对比 7 次）
> - **更新时间**：`2026-12-09 14:05:57 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-7 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-8 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "kafka 2.5.0 Overall Base Score"
    x-axis ["11-05 #1", "11-05 #2", "11-08", "11-13 #1", "11-13 #2", "11-13 #3", "11-20"]
    y-axis "Score (aarch64 / x86_64)" 0.20 --> 1.10
    line [0.3000, 0.3000, 0.3000, 0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4728, 0.8457, 0.3585, 0.9703, 0.7623, 0.8605, 0.8541]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 2 项）

<a id="metric-consumer-throughput"></a>
<details>
<summary><code>consumer/throughput</code>（单位：<code>MB/s</code>） — 最新 0.8014（较上次 -12.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "consumer/throughput"
    x-axis ["11-05 #1", "11-05 #2", "11-08", "11-13 #1", "11-13 #2", "11-13 #3", "11-20"]
    y-axis "Ratio (aarch64 / x86_64)" 0.10 --> 1.30
    line [0.2000, 0.2000, 0.2000, 0.2000, 0.2000, 0.2000, 0.2000]
    line [0.3000, 0.3000, 0.3000, 0.3000, 0.3000, 0.3000, 0.3000]
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000, 1.1000, 1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000, 1.2000, 1.2000, 1.2000, 1.2000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4849, 1.1939, 0.2382, 0.9748, 0.7482, 0.9204, 0.8014]
```

</details>

<a id="metric-producer-throughput"></a>
<details>
<summary><code>producer/throughput</code>（单位：<code>MB/s</code>） — 最新 0.9068（较上次 +13.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "producer/throughput"
    x-axis ["11-05 #1", "11-05 #2", "11-08", "11-13 #1", "11-13 #2", "11-13 #3", "11-20"]
    y-axis "Ratio (aarch64 / x86_64)" 0.30 --> 1.10
    line [0.4000, 0.4000, 0.4000, 0.4000, 0.4000, 0.4000, 0.4000]
    line [0.5000, 0.5000, 0.5000, 0.5000, 0.5000, 0.5000, 0.5000]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [0.4607, 0.4975, 0.4788, 0.9658, 0.7765, 0.8006, 0.9068]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-20 04:06` | [`11-20`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.8541** | -0.7% | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/kafka/2.5.0/2026-11-20-04-06-47_44604535352-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44604535352) |
| `2026-11-13 14:37` | [`11-13 #3`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.8605** | +12.9% | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/kafka/2.5.0/2026-11-13-14-37-04_43378905387-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43378905387) |
| `2026-11-13 14:26` | [`11-13 #2`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.7623** | -21.4% | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/kafka/2.5.0/2026-11-13-14-26-18_43369848201-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43369848201) |
| `2026-11-13 12:19` | [`11-13 #1`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9703** | +170.7% | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/kafka/2.5.0/2026-11-13-12-19-53_43364353216-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43364353216) |
| `2026-11-11 04:28` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/kafka/2.5.0/2026-11-11-04-28-14_42895078390-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42895078390) |
| `2026-11-08 09:03` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.3585** | -57.6% | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/kafka/2.5.0/2026-11-08-09-03-32_42432214663-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42432214663) |
| `2026-11-05 14:46` | [`11-05 #2`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.8457** | +78.9% | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/kafka/2.5.0/2026-11-05-14-46-55_41982336564-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41982336564) |
| `2026-11-05 13:58` | [`11-05 #1`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.4728** | — | 2 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/kafka/2.5.0/2026-11-05-13-58-30_41976995857-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41976995857) |
| `2026-11-03 15:20` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/Bigdata/kafka/2.5.0/2026-11-03-15-20-58_41594400448-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/41594400448) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
