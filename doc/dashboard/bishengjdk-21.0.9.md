# bishengjdk `21.0.9` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`BaseLibsAndAcceleration` / 基础库&加速库
> - **当前 Base 基线**：🟢&nbsp;**1.1904**（较上次：+1.9%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 3 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "bishengjdk 21.0.9 Overall Base Score"
    x-axis ["10-14", "11-13"]
    y-axis "Score (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1687, 1.1904]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 4 项）

<a id="metric-org-openjdk-bench-vm-compiler-floatingscalarvectorabsdiff-testscalarabsdiffdouble"></a>
<details>
<summary><code>org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testScalarAbsDiffDouble</code>（单位：<code>ns/op</code>） — 最新 1.3713（较上次 -0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testScalarAbsDiffDouble"
    x-axis ["10-14", "11-13"]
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
    line [1.3739, 1.3713]
```

</details>

<a id="metric-org-openjdk-bench-vm-compiler-floatingscalarvectorabsdiff-testscalarabsdifffloat"></a>
<details>
<summary><code>org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testScalarAbsDiffFloat</code>（单位：<code>ns/op</code>） — 最新 1.3757（较上次 -0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testScalarAbsDiffFloat"
    x-axis ["10-14", "11-13"]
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
    line [1.3758, 1.3757]
```

</details>

<a id="metric-org-openjdk-bench-vm-compiler-floatingscalarvectorabsdiff-testvectorabsdiffdouble"></a>
<details>
<summary><code>org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testVectorAbsDiffDouble</code>（单位：<code>ns/op</code>） — 最新 1.0067（较上次 +3.7%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testVectorAbsDiffDouble"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9707, 1.0067]
```

</details>

<a id="metric-org-openjdk-bench-vm-compiler-floatingscalarvectorabsdiff-testvectorabsdifffloat"></a>
<details>
<summary><code>org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testVectorAbsDiffFloat</code>（单位：<code>ns/op</code>） — 最新 1.0080（较上次 +5.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "org.openjdk.bench.vm.compiler.FloatingScalarVectorAbsDiff.testVectorAbsDiffFloat"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.20
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [0.9545, 1.0080]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-11-13 04:16` | [`11-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.1904** | +1.9% | 4 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/bishengjdk/21.0.9/2026-11-13-04-16-04_43261442723-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43261442723) |
| `2026-11-12 16:02` | — | `base` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/bishengjdk/21.0.9/2026-11-12-16-02-08_43178331902-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43178331902) |
| `2026-10-14 08:54` | [`10-14`](#overall-trend) | `base` | `aarch64, x86_64` | 🟢&nbsp;**1.1687** | — | 4 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/bishengjdk/21.0.9/2026-10-14-08-54-12_38491944105-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/38491944105) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
