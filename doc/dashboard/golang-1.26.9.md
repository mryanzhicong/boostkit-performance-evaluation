# golang `1.26.9` 历史性能趋势

> [← 返回总览看板](../../DASHBOARD.md)
> - **领域**：`BaseLibsAndAcceleration` / 基础库&加速库
> - **当前 Base 基线**：🟠&nbsp;**0.9454**（较上次：+1.2%）
> - **当前 Optimized 基线**：—（相对 Base：—）
> - **历史记录数**：共 6 次（有效 Base 双架构对比 2 次）
> - **更新时间**：`2026-12-26 19:11:25 UTC+8`

<a id="overall-trend"></a>
## 总体 Base 基线变化趋势（`aarch64 / x86_64`）

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "golang 1.26.9 Overall Base Score"
    x-axis ["10-14", "11-13"]
    y-axis "Score (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9339, 0.9454]
```

> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。

## 单个指标变化趋势（共 20 项）

<a id="metric-bloom-bits-bitsetextractdeposit-2fsize-3d64-2ffn-3ddepositto-benchmarkbitsetextractdeposit-size-64-fn-depositto-384-ns-op"></a>
<details>
<summary><code>bloom_bits-BitSetExtractDeposit%2Fsize%3D64%2Ffn%3DDepositTo :: BenchmarkBitSetExtractDeposit/size=64/fn=DepositTo-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.9762（较上次 +0.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "bloom_bits-BitSetExtractDeposit%2Fsize%3D64%2Ffn%3DDepositTo :: BenchmarkBitSetExtractDeposit/size=64/fn=DepositTo-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9761, 0.9762]
```

</details>

<a id="metric-commonmark-markdown-renderspecnohtml-benchmarkrenderspecnohtml-384-ns-op"></a>
<details>
<summary><code>commonmark_markdown-RenderSpecNoHTML :: BenchmarkRenderSpecNoHTML-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 1.0496（较上次 +3.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "commonmark_markdown-RenderSpecNoHTML :: BenchmarkRenderSpecNoHTML-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0174, 1.0496]
```

</details>

<a id="metric-dustin-humanize-bigcommas-benchmarkbigcommas-384-ns-op"></a>
<details>
<summary><code>dustin_humanize-BigCommas :: BenchmarkBigCommas-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.6809（较上次 +7.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "dustin_humanize-BigCommas :: BenchmarkBigCommas-384 :: ns/op"
    x-axis ["10-14", "11-13"]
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
    line [0.6353, 0.6809]
```

</details>

<a id="metric-ericlagergren-decimal-mandelbrot-decimal-gda-9-benchmarkmandelbrot-decimal-gda-9-384-ns-op"></a>
<details>
<summary><code>ericlagergren_decimal-Mandelbrot_decimal_GDA_9 :: BenchmarkMandelbrot_decimal_GDA_9-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 1.3614（较上次 +0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-10 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-11 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "ericlagergren_decimal-Mandelbrot_decimal_GDA_9 :: BenchmarkMandelbrot_decimal_GDA_9-384 :: ns/op"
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
    line [1.3567, 1.3614]
```

</details>

<a id="metric-ethereum-trie-decodeshortnodeunsafe-benchmarkdecodeshortnodeunsafe-384-ns-op"></a>
<details>
<summary><code>ethereum_trie-DecodeShortNodeUnsafe :: BenchmarkDecodeShortNodeUnsafe-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.7630（较上次 -0.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "ethereum_trie-DecodeShortNodeUnsafe :: BenchmarkDecodeShortNodeUnsafe-384 :: ns/op"
    x-axis ["10-14", "11-13"]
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
    line [0.7677, 0.7630]
```

</details>

<a id="metric-gonum-lapack-native-dgeev-2fcirculant5-benchmarkdgeev-circulant5-384-ns-op"></a>
<details>
<summary><code>gonum_lapack_native-Dgeev%2FCirculant5 :: BenchmarkDgeev/Circulant5-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 1.1426（较上次 +1.8%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gonum_lapack_native-Dgeev%2FCirculant5 :: BenchmarkDgeev/Circulant5-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.30
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.2000, 1.2000]
    line [1.2500, 1.2500]
    line [1.0000, 1.0000]
    line [1.1219, 1.1426]
```

</details>

<a id="metric-gonum-lapack-native-dlantb-2ffrobeniuslowernonunitn-3d10000k-3d2-benchmarkdlantb-frobeniuslowernonunitn-10000k-2-384-ns-op"></a>
<details>
<summary><code>gonum_lapack_native-Dlantb%2FFrobeniusLowerNonUnitN%3D10000K%3D2 :: BenchmarkDlantb/FrobeniusLowerNonUnitN=10000K=2-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.7458（较上次 +0.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gonum_lapack_native-Dlantb%2FFrobeniusLowerNonUnitN%3D10000K%3D2 :: BenchmarkDlantb/FrobeniusLowerNonUnitN=10000K=2-384 :: ns/op"
    x-axis ["10-14", "11-13"]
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
    line [0.7391, 0.7458]
```

</details>

<a id="metric-gonum-mat-choleskyfactorize-2fn-3d10-benchmarkcholeskyfactorize-n-10-384-ns-op"></a>
<details>
<summary><code>gonum_mat-CholeskyFactorize%2Fn%3D10 :: BenchmarkCholeskyFactorize/n=10-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.9274（较上次 -0.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gonum_mat-CholeskyFactorize%2Fn%3D10 :: BenchmarkCholeskyFactorize/n=10-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9361, 0.9274]
```

</details>

<a id="metric-gonum-mat-marshaltovecdense10-benchmarkmarshaltovecdense10-384-ns-op"></a>
<details>
<summary><code>gonum_mat-MarshalToVecDense10 :: BenchmarkMarshalToVecDense10-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.8521（较上次 -2.0%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gonum_mat-MarshalToVecDense10 :: BenchmarkMarshalToVecDense10-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8697, 0.8521]
```

</details>

<a id="metric-gonum-mat-pool100by100uncleared-benchmarkpool100by100uncleared-384-ns-op"></a>
<details>
<summary><code>gonum_mat-Pool100by100Uncleared :: BenchmarkPool100by100Uncleared-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.8403（较上次 +2.6%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gonum_mat-Pool100by100Uncleared :: BenchmarkPool100by100Uncleared-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8187, 0.8403]
```

</details>

<a id="metric-gonum-mat-unmarshalvecdense10-benchmarkunmarshalvecdense10-384-ns-op"></a>
<details>
<summary><code>gonum_mat-UnmarshalVecDense10 :: BenchmarkUnmarshalVecDense10-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.7827（较上次 -1.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gonum_mat-UnmarshalVecDense10 :: BenchmarkUnmarshalVecDense10-384 :: ns/op"
    x-axis ["10-14", "11-13"]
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
    line [0.7924, 0.7827]
```

</details>

<a id="metric-gproto-json-bool-benchmarkbool-384-ns-op"></a>
<details>
<summary><code>gproto_json-Bool :: BenchmarkBool-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 1.0986（较上次 +1.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gproto_json-Bool :: BenchmarkBool-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.20
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.1000, 1.1000]
    line [1.1500, 1.1500]
    line [1.0000, 1.0000]
    line [1.0848, 1.0986]
```

</details>

<a id="metric-gproto-micro-extension-2fget-2fset-benchmarkextension-get-set-384-ns-op"></a>
<details>
<summary><code>gproto_micro-Extension%2FGet%2FSet :: BenchmarkExtension/Get/Set-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.9141（较上次 +2.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gproto_micro-Extension%2FGet%2FSet :: BenchmarkExtension/Get/Set-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8954, 0.9141]
```

</details>

<a id="metric-gproto-proto-equalwithdeeplynestedequal-benchmarkequalwithdeeplynestedequal-384-ns-op"></a>
<details>
<summary><code>gproto_proto-EqualWithDeeplyNestedEqual :: BenchmarkEqualWithDeeplyNestedEqual-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.8744（较上次 -0.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gproto_proto-EqualWithDeeplyNestedEqual :: BenchmarkEqualWithDeeplyNestedEqual-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8749, 0.8744]
```

</details>

<a id="metric-gproto-reflect-value-2finterface-benchmarkvalue-interface-384-ns-op"></a>
<details>
<summary><code>gproto_reflect-Value%2FInterface :: BenchmarkValue/Interface-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.8788（较上次 +0.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "gproto_reflect-Value%2FInterface :: BenchmarkValue/Interface-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.8758, 0.8788]
```

</details>

<a id="metric-minio-appendmsgbucketstats-benchmarkappendmsgbucketstats-384-ns-op"></a>
<details>
<summary><code>minio-AppendMsgBucketStats :: BenchmarkAppendMsgBucketStats-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.7950（较上次 -0.9%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-8 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-9 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "minio-AppendMsgBucketStats :: BenchmarkAppendMsgBucketStats-384 :: ns/op"
    x-axis ["10-14", "11-13"]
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
    line [0.8020, 0.7950]
```

</details>

<a id="metric-minio-unmarshalbatchjobkeyrotatev1-benchmarkunmarshalbatchjobkeyrotatev1-384-ns-op"></a>
<details>
<summary><code>minio-UnmarshalBatchJobKeyRotateV1 :: BenchmarkUnmarshalBatchJobKeyRotateV1-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.9233（较上次 +0.4%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "minio-UnmarshalBatchJobKeyRotateV1 :: BenchmarkUnmarshalBatchJobKeyRotateV1-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9192, 0.9233]
```

</details>

<a id="metric-semver-checkversionrange-benchmarkcheckversionrange-384-ns-op"></a>
<details>
<summary><code>semver-CheckVersionRange :: BenchmarkCheckVersionRange-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.8779（较上次 -4.3%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-6 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-7 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "semver-CheckVersionRange :: BenchmarkCheckVersionRange-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.70 --> 1.10
    line [0.7500, 0.7500]
    line [0.8000, 0.8000]
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9176, 0.8779]
```

</details>

<a id="metric-shopify-sarama-zstdmemoryconsumption-2fno-drain-benchmarkzstdmemoryconsumption-no-drain-384-ns-op"></a>
<details>
<summary><code>shopify_sarama-ZstdMemoryConsumption%2Fno_drain :: BenchmarkZstdMemoryConsumption/no_drain-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 0.9741（较上次 +0.2%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-4 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-5 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "shopify_sarama-ZstdMemoryConsumption%2Fno_drain :: BenchmarkZstdMemoryConsumption/no_drain-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.80 --> 1.10
    line [0.8500, 0.8500]
    line [0.9000, 0.9000]
    line [0.9500, 0.9500]
    line [1.0500, 1.0500]
    line [1.0000, 1.0000]
    line [0.9718, 0.9741]
```

</details>

<a id="metric-uuid-new-benchmarknew-384-ns-op"></a>
<details>
<summary><code>uuid-New :: BenchmarkNew-384 :: ns/op</code>（单位：<code>ns/op</code>） — 最新 1.4490（较上次 +11.1%）</summary>

```mermaid
%%{init: {'themeVariables': {'xyChart': {'plotColorPalette': '#d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #d1d5db, #dc2626, #1d4ed8'}}, 'themeCSS': 'g.line-plot-0 path, g.line-plot-1 path, g.line-plot-2 path, g.line-plot-3 path, g.line-plot-4 path, g.line-plot-5 path, g.line-plot-6 path, g.line-plot-7 path, g.line-plot-8 path, g.line-plot-9 path, g.line-plot-10 path, g.line-plot-11 path { stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; } g.line-plot-12 path { stroke-width: 1.5px !important; stroke-dasharray: 6 3; } g.line-plot-13 path { stroke-width: 2.5px !important; }'}}%%
xychart-beta
    title "uuid-New :: BenchmarkNew-384 :: ns/op"
    x-axis ["10-14", "11-13"]
    y-axis "Ratio (aarch64 / x86_64)" 0.90 --> 1.60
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
    line [1.5000, 1.5000]
    line [1.5500, 1.5500]
    line [1.0000, 1.0000]
    line [1.3045, 1.4490]
```

</details>

## 历次跑测记录

| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |
| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| `2026-12-15 11:24` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/golang/1.26.9/optimized/2026-12-15-11-24-29_49451254666-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/49451254666) |
| `2026-12-09 21:22` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/golang/1.26.9/optimized/2026-12-09-21-22-26_48269555998-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/48269555998) |
| `2026-12-04 03:03` | — | `optimized` | `x86_64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/golang/1.26.9/optimized/2026-12-04-03-03-05_47175475807-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/47175475807) |
| `2026-12-02 17:45` | — | `optimized` | `aarch64` | — | — | — | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/golang/1.26.9/optimized/2026-12-02-17-45-58_46847759629-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/46847759629) |
| `2026-11-13 12:15` | [`11-13`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9454** | +1.2% | 20 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/golang/1.26.9/2026-11-13-12-15-38_43360793600-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/43360793600) |
| `2026-10-14 12:53` | [`10-14`](#overall-trend) | `base` | `aarch64, x86_64` | 🟠&nbsp;**0.9339** | — | 20 | [报告](https://github.com/mryanzhicong/boostkit-performance-evaluation/blob/performance-results/BaseLibsAndAcceleration/golang/1.26.9/2026-10-14-12-53-28_38513263271-1/combined-report.md)&nbsp;·&nbsp;[CI](https://github.com/mryanzhicong/boostkit-performance-evaluation/actions/runs/38513263271) |

---

由 `python3 framework/generate_dashboard.py` 自动生成。
