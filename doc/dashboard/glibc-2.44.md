# glibc `2.44` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`BaseLibsAndAcceleration` / 基础库&加速库
> - **当前 Base 基线**：🟠&nbsp;**0.9935**（较上次：+4.5%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 12 次（有效 Base 双架构对比 8 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "glibc 2.44 Overall Base Score"
    x-axis ["08-26 #1", "08-26 #2", "08-26 #3", "08-26 #4", "08-26 #5", "11-08", "11-13", "11-19"]
    y-axis "Score (aarch64 / x86_64)" 0.50 --> 1.20
    line [0.5500, 0.5500, 0.5500, 0.5500, 0.5500, 0.5500, 0.5500, 0.5500]
    line [0.6000, 0.6000, 0.6000, 0.6000, 0.6000, 0.6000, 0.6000, 0.6000]
    line [0.6500, 0.6500, 0.6500, 0.6500, 0.6500, 0.6500, 0.6500, 0.6500]
    line [0.7000, 0.7000, 0.7000, 0.7000, 0.7000, 0.7000, 0.7000, 0.7000]
    line [0.7500, 0.7500, 0.7500, 0.7500, 0.7500, 0.7500, 0.7500, 0.7500]
    line [0.8000, 0.8000, 0.8000, 0.8000, 0.8000, 0.8000, 0.8000, 0.8000]
    line [0.8500, 0.8500, 0.8500, 0.8500, 0.8500, 0.8500, 0.8500, 0.8500]
    line [0.9000, 0.9000, 0.9000, 0.9000, 0.9000, 0.9000, 0.9000, 0.9000]
    line [0.9500, 0.9500, 0.9500, 0.9500, 0.9500, 0.9500, 0.9500, 0.9500]
    line [1.0500, 1.0500, 1.0500, 1.0500, 1.0500, 1.0500, 1.0500, 1.0500]
    line [1.1000, 1.1000, 1.1000, 1.1000, 1.1000, 1.1000, 1.1000, 1.1000]
    line [1.1500, 1.1500, 1.1500, 1.1500, 1.1500, 1.1500, 1.1500, 1.1500]
    line [1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000]
    line [1.0557, 1.0624, 1.0293, 0.9543, 0.9590, 0.6260, 0.9510, 0.9935]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 4 项）

<a id="metric-memcmp-length-2048-align1-0-align2-0-result-0"></a>
<details>
<summary><code>memcmp.length=2048.align1=0.align2=0.result=0</code>（单位：<code>ns</code>） — 最新 0.7822（较上次 +4.5%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "memcmp.length=2048.align1=0.align2=0.result=0"
    x-axis ["11-08", "11-13", "11-19"]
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
    line [0.5017, 0.7486, 0.7822]
```

</details>

<a id="metric-memcmp-length-4096-align1-0-align2-0-result-0"></a>
<details>
<summary><code>memcmp.length=4096.align1=0.align2=0.result=0</code>（单位：<code>ns</code>） — 最新 0.8250（较上次 +4.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "memcmp.length=4096.align1=0.align2=0.result=0"
    x-axis ["11-08", "11-13", "11-19"]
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
    line [0.5132, 0.7882, 0.8250]
```

</details>

<a id="metric-memcpy-length-2048-align1-0-align2-0-dst-gt-src-0"></a>
<details>
<summary><code>memcpy.length=2048.align1=0.align2=0.dst_gt_src=0</code>（单位：<code>ns</code>） — 最新 1.2305（较上次 +8.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "memcpy.length=2048.align1=0.align2=0.dst_gt_src=0"
    x-axis ["11-08", "11-13", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.40
    line [0.7000, 0.7000, 0.7000]
    line [0.8000, 0.8000, 0.8000]
    line [0.9000, 0.9000, 0.9000]
    line [1.1000, 1.1000, 1.1000]
    line [1.2000, 1.2000, 1.2000]
    line [1.3000, 1.3000, 1.3000]
    line [1.0000, 1.0000, 1.0000]
    line [0.7495, 1.1326, 1.2305]
```

</details>

<a id="metric-memcpy-length-4096-align1-0-align2-0-dst-gt-src-0"></a>
<details>
<summary><code>memcpy.length=4096.align1=0.align2=0.dst_gt_src=0</code>（单位：<code>ns</code>） — 最新 1.1365（较上次 +0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "memcpy.length=4096.align1=0.align2=0.dst_gt_src=0"
    x-axis ["11-08", "11-13", "11-19"]
    y-axis "Ratio (aarch64 / x86_64)" 0.60 --> 1.30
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
    line [1.2000, 1.2000, 1.2000]
    line [1.2500, 1.2500, 1.2500]
    line [1.0000, 1.0000, 1.0000]
    line [0.7396, 1.1344, 1.1365]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-19 22:40` | [`11-19`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9935** | +4.5% | 4 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-11-19-22-40-14_44541877111-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44541877111) |
| `2026-11-19 02:19` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-11-19-02-19-25_44367736668-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44367736668) |
| `2026-11-17 11:43` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-11-17-11-43-00_44011826149-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/44011826149) |
| `2026-11-13 04:43` | [`11-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9510** | +51.9% | 4 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-11-13-04-43-52_43300838124-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43300838124) |
| `2026-11-12 17:38` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-11-12-17-38-26_43190797701-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43190797701) |
| `2026-11-08 19:36` | [`11-08`](#overall-trend) | `base` | `aarch64, x86_64` | 🔴&nbsp;**0.6260** | -34.7% | 4 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-11-08-19-36-23_42474441185-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/42474441185) |
| `2026-09-09 16:36` | — | `base` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-09-09-16-36-01_34328075304-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/34328075304) |
| `2026-08-26 11:42` | [`08-26 #5`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9590** | +0.5% | 18 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-08-26-11-42-20_32926967640-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32926967640) |
| `2026-08-26 11:23` | [`08-26 #4`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9543** | -7.3% | 18 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-08-26-11-23-08_32925762756-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32925762756) |
| `2026-08-26 11:07` | [`08-26 #3`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0293** | -3.1% | 58 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-08-26-11-07-40_32924783194-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32924783194) |
| `2026-08-26 10:05` | [`08-26 #2`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0624** | +0.6% | 47 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-08-26-10-05-02_32921061163-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32921061163) |
| `2026-08-26 09:49` | [`08-26 #1`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.0557** | — | 47 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/glibc/2.44/2026-08-26-09-49-15_32920083359-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/32920083359) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
