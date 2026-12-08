# 性能测试汇总

- 任务总数：1
- 成功：1
- 失败：0
- 跨架构对比：0

<table width="1380">
  <thead>
    <tr>
      <th width="180">分类</th>
      <th width="220">软件</th>
      <th width="160">版本</th>
      <th width="220">架构</th>
      <th width="240">状态</th>
      <th width="360">环境清理</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">Bigdata</td>
      <td width="220">elasticsearch</td>
      <td width="160">7.10.2</td>
      <td width="220">aarch64</td>
      <td width="240">passed</td>
      <td width="360">passed</td>
    </tr>
  </tbody>
</table>

## 测试环境

### elasticsearch 7.10.2

#### 构建信息

<table width="1380">
  <thead>
    <tr>
      <th width="180">项目</th>
      <th width="600">x86_64</th>
      <th width="600">aarch64</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">请求软件版本</td>
      <td width="600">N/A</td>
      <td width="600">7.10.2</td>
    </tr>
    <tr>
      <td width="180">实际软件版本</td>
      <td width="600">N/A</td>
      <td width="600">7.10.2</td>
    </tr>
    <tr>
      <td width="180">构建信息记录时间</td>
      <td width="600">N/A</td>
      <td width="600">2026-12-08T03:12:54Z</td>
    </tr>
    <tr>
      <td width="180">系统架构</td>
      <td width="600">N/A</td>
      <td width="600">aarch64</td>
    </tr>
  </tbody>
</table>

#### 系统信息

<table width="1380">
  <thead>
    <tr>
      <th width="180">项目</th>
      <th width="600">x86_64</th>
      <th width="600">aarch64</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">采集时间</td>
      <td width="600">N/A</td>
      <td width="600">2026-12-08T03:11:46Z</td>
    </tr>
    <tr>
      <td width="180">系统架构</td>
      <td width="600">N/A</td>
      <td width="600">aarch64</td>
    </tr>
    <tr>
      <td width="180">CPU 型号</td>
      <td width="600">N/A</td>
      <td width="600">Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz</td>
    </tr>
    <tr>
      <td width="180">CPU 核数</td>
      <td width="600">N/A</td>
      <td width="600">384</td>
    </tr>
    <tr>
      <td width="180">操作系统</td>
      <td width="600">N/A</td>
      <td width="600">openEuler 24.03 (LTS-SP3)</td>
    </tr>
    <tr>
      <td width="180">内核</td>
      <td width="600">N/A</td>
      <td width="600">6.6.0-132.0.0.111.oe2403sp3.aarch64</td>
    </tr>
    <tr>
      <td width="180">Python 版本</td>
      <td width="600">N/A</td>
      <td width="600">3.11.6</td>
    </tr>
    <tr>
      <td width="180">GCC 版本</td>
      <td width="600">N/A</td>
      <td width="600">12.3.1</td>
    </tr>
    <tr>
      <td width="180">glibc 版本</td>
      <td width="600">N/A</td>
      <td width="600">glibc 2.38</td>
    </tr>
    <tr>
      <td width="180">NUMA</td>
      <td width="600">N/A</td>
      <td width="600">available: 4 nodes (0-3)<br>node 0 cpus: 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95<br>node 0 size: 381404 MB<br>node 0 free: 288841 MB<br>node 1 cpus: 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191<br>node 1 size: 387001 MB<br>node 1 free: 291628 MB<br>node 2 cpus: 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287<br>node 2 size: 387058 MB<br>node 2 free: 269791 MB<br>node 3 cpus: 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359 360 361 362 363 364 365 366 367 368 369 370 371 372 373 374 375 376 377 378 379 380 381 382 383<br>node 3 size: 386014 MB<br>node 3 free: 287210 MB<br>node distances:<br>node   0   1   2   3 <br>  0:  10  15  20  20 <br>  1:  15  10  20  20 <br>  2:  20  20  10  15 <br>  3:  20  20  15  10</td>
    </tr>
  </tbody>
</table>

#### 测试工具

<table width="1380">
  <thead>
    <tr>
      <th width="500">工具</th>
      <th width="880">版本</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="500">esrally</td>
      <td width="880">2.13.0</td>
    </tr>
  </tbody>
</table>

## 单架构指标

### aarch64

#### elasticsearch 7.10.2

##### search_sort

<table width="1380">
  <thead>
    <tr>
      <th width="500">指标</th>
      <th width="280">数值</th>
      <th width="200">单位</th>
      <th width="400">优化方向</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="500">asc_sort_geonameid/latency_mean_ms</td>
      <td width="280">4.411</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_geonameid/latency_p50_ms</td>
      <td width="280">4.397</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_geonameid/latency_p90_ms</td>
      <td width="280">4.805</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_geonameid/latency_p99_ms</td>
      <td width="280">4.945</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_geonameid/throughput_ops_s</td>
      <td width="280">6.02</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_population/latency_mean_ms</td>
      <td width="280">54.42</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_population/latency_p50_ms</td>
      <td width="280">54.239</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_population/latency_p90_ms</td>
      <td width="280">55.846</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_population/latency_p99_ms</td>
      <td width="280">57.742</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_population/throughput_ops_s</td>
      <td width="280">1.51</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_with_after_geonameid/latency_mean_ms</td>
      <td width="280">73.416</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_with_after_geonameid/latency_p50_ms</td>
      <td width="280">72.892</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_with_after_geonameid/latency_p90_ms</td>
      <td width="280">74.752</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_with_after_geonameid/latency_p99_ms</td>
      <td width="280">79.85</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_with_after_geonameid/throughput_ops_s</td>
      <td width="280">6.01</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_with_after_population/latency_mean_ms</td>
      <td width="280">80.082</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_with_after_population/latency_p50_ms</td>
      <td width="280">79.588</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_with_after_population/latency_p90_ms</td>
      <td width="280">81.996</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_with_after_population/latency_p99_ms</td>
      <td width="280">84.864</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">asc_sort_with_after_population/throughput_ops_s</td>
      <td width="280">1.5</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_geonameid/latency_mean_ms</td>
      <td width="280">5.067</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_geonameid/latency_p50_ms</td>
      <td width="280">5.134</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_geonameid/latency_p90_ms</td>
      <td width="280">5.473</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_geonameid/latency_p99_ms</td>
      <td width="280">5.767</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_geonameid/throughput_ops_s</td>
      <td width="280">6.02</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_population/latency_mean_ms</td>
      <td width="280">52.495</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_population/latency_p50_ms</td>
      <td width="280">52.352</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_population/latency_p90_ms</td>
      <td width="280">53.193</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_population/latency_p99_ms</td>
      <td width="280">55.009</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_population/throughput_ops_s</td>
      <td width="280">1.51</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_with_after_geonameid/latency_mean_ms</td>
      <td width="280">78.243</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_with_after_geonameid/latency_p50_ms</td>
      <td width="280">77.326</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_with_after_geonameid/latency_p90_ms</td>
      <td width="280">79.614</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_with_after_geonameid/latency_p99_ms</td>
      <td width="280">102.147</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">desc_sort_with_after_geonameid/throughput_ops_s</td>
      <td width="280">6.01</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### search_agg

<table width="1380">
  <thead>
    <tr>
      <th width="500">指标</th>
      <th width="280">数值</th>
      <th width="200">单位</th>
      <th width="400">优化方向</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="500">country_agg_cached/latency_mean_ms</td>
      <td width="280">2.068</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">country_agg_cached/latency_p50_ms</td>
      <td width="280">2.006</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">country_agg_cached/latency_p90_ms</td>
      <td width="280">2.873</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">country_agg_cached/latency_p99_ms</td>
      <td width="280">3.117</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">country_agg_cached/throughput_ops_s</td>
      <td width="280">98.99</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">country_agg_uncached/latency_mean_ms</td>
      <td width="280">161.591</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">country_agg_uncached/latency_p50_ms</td>
      <td width="280">161.018</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">country_agg_uncached/latency_p90_ms</td>
      <td width="280">164.315</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">country_agg_uncached/latency_p99_ms</td>
      <td width="280">173.489</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">country_agg_uncached/throughput_ops_s</td>
      <td width="280">3.0</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">large_filtered_terms/latency_mean_ms</td>
      <td width="280">356.708</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_filtered_terms/latency_p50_ms</td>
      <td width="280">356.182</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_filtered_terms/latency_p90_ms</td>
      <td width="280">359.151</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_filtered_terms/latency_p99_ms</td>
      <td width="280">364.23</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_filtered_terms/throughput_ops_s</td>
      <td width="280">1.1</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">large_prohibited_terms/latency_mean_ms</td>
      <td width="280">342.642</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_prohibited_terms/latency_p50_ms</td>
      <td width="280">341.935</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_prohibited_terms/latency_p90_ms</td>
      <td width="280">345.818</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_prohibited_terms/latency_p99_ms</td>
      <td width="280">349.613</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_prohibited_terms/throughput_ops_s</td>
      <td width="280">1.1</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">large_terms/latency_mean_ms</td>
      <td width="280">352.596</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_terms/latency_p50_ms</td>
      <td width="280">352.223</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_terms/latency_p90_ms</td>
      <td width="280">354.956</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_terms/latency_p99_ms</td>
      <td width="280">358.523</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">large_terms/throughput_ops_s</td>
      <td width="280">1.1</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### search_script

<table width="1380">
  <thead>
    <tr>
      <th width="500">指标</th>
      <th width="280">数值</th>
      <th width="200">单位</th>
      <th width="400">优化方向</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="500">decay_geo_gauss_function_score/latency_mean_ms</td>
      <td width="280">343.007</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">decay_geo_gauss_function_score/latency_p50_ms</td>
      <td width="280">342.684</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">decay_geo_gauss_function_score/latency_p90_ms</td>
      <td width="280">345.508</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">decay_geo_gauss_function_score/latency_p99_ms</td>
      <td width="280">348.994</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">decay_geo_gauss_function_score/throughput_ops_s</td>
      <td width="280">1.0</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">decay_geo_gauss_script_score/latency_mean_ms</td>
      <td width="280">341.28</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">decay_geo_gauss_script_score/latency_p50_ms</td>
      <td width="280">340.213</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">decay_geo_gauss_script_score/latency_p90_ms</td>
      <td width="280">345.195</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">decay_geo_gauss_script_score/latency_p99_ms</td>
      <td width="280">348.73</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">decay_geo_gauss_script_score/throughput_ops_s</td>
      <td width="280">1.0</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">expression/latency_mean_ms</td>
      <td width="280">257.827</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">expression/latency_p50_ms</td>
      <td width="280">256.992</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">expression/latency_p90_ms</td>
      <td width="280">262.23</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">expression/latency_p99_ms</td>
      <td width="280">274.239</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">expression/throughput_ops_s</td>
      <td width="280">1.5</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">field_value_function_score/latency_mean_ms</td>
      <td width="280">104.834</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">field_value_function_score/latency_p50_ms</td>
      <td width="280">103.754</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">field_value_function_score/latency_p90_ms</td>
      <td width="280">108.093</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">field_value_function_score/latency_p99_ms</td>
      <td width="280">123.066</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">field_value_function_score/throughput_ops_s</td>
      <td width="280">1.5</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">field_value_script_score/latency_mean_ms</td>
      <td width="280">156.263</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">field_value_script_score/latency_p50_ms</td>
      <td width="280">155.653</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">field_value_script_score/latency_p90_ms</td>
      <td width="280">158.611</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">field_value_script_score/latency_p99_ms</td>
      <td width="280">163.848</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">field_value_script_score/throughput_ops_s</td>
      <td width="280">1.5</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">painless_dynamic/latency_mean_ms</td>
      <td width="280">325.595</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">painless_dynamic/latency_p50_ms</td>
      <td width="280">324.482</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">painless_dynamic/latency_p90_ms</td>
      <td width="280">330.8</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">painless_dynamic/latency_p99_ms</td>
      <td width="280">339.944</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">painless_dynamic/throughput_ops_s</td>
      <td width="280">1.4</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">painless_static/latency_mean_ms</td>
      <td width="280">322.961</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">painless_static/latency_p50_ms</td>
      <td width="280">322.248</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">painless_static/latency_p90_ms</td>
      <td width="280">326.765</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">painless_static/latency_p99_ms</td>
      <td width="280">338.676</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">painless_static/throughput_ops_s</td>
      <td width="280">1.4</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### search_query

<table width="1380">
  <thead>
    <tr>
      <th width="500">指标</th>
      <th width="280">数值</th>
      <th width="200">单位</th>
      <th width="400">优化方向</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="500">default/latency_mean_ms</td>
      <td width="280">3.066</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">default/latency_p50_ms</td>
      <td width="280">3.032</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">default/latency_p90_ms</td>
      <td width="280">3.924</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">default/latency_p99_ms</td>
      <td width="280">4.364</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">default/throughput_ops_s</td>
      <td width="280">49.91</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">phrase/latency_mean_ms</td>
      <td width="280">1.911</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">phrase/latency_p50_ms</td>
      <td width="280">1.919</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">phrase/latency_p90_ms</td>
      <td width="280">2.32</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">phrase/latency_p99_ms</td>
      <td width="280">2.549</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">phrase/throughput_ops_s</td>
      <td width="280">109.88</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">scroll/latency_mean_ms</td>
      <td width="280">255.008</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">scroll/latency_p50_ms</td>
      <td width="280">253.381</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">scroll/latency_p90_ms</td>
      <td width="280">260.082</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">scroll/latency_p99_ms</td>
      <td width="280">282.39</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">scroll/throughput_ops_s</td>
      <td width="280">20.06</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">term/latency_mean_ms</td>
      <td width="280">2.467</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">term/latency_p50_ms</td>
      <td width="280">2.203</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">term/latency_p90_ms</td>
      <td width="280">3.541</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">term/latency_p99_ms</td>
      <td width="280">3.841</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">term/throughput_ops_s</td>
      <td width="280">99.94</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### cluster_stats

<table width="1380">
  <thead>
    <tr>
      <th width="500">指标</th>
      <th width="280">数值</th>
      <th width="200">单位</th>
      <th width="400">优化方向</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="500">index-stats/latency_mean_ms</td>
      <td width="280">1.955</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">index-stats/latency_p50_ms</td>
      <td width="280">1.901</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">index-stats/latency_p90_ms</td>
      <td width="280">2.76</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">index-stats/latency_p99_ms</td>
      <td width="280">3.052</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">index-stats/throughput_ops_s</td>
      <td width="280">90.05</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">node-stats/latency_mean_ms</td>
      <td width="280">2.323</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">node-stats/latency_p50_ms</td>
      <td width="280">2.281</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">node-stats/latency_p90_ms</td>
      <td width="280">3.094</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">node-stats/latency_p99_ms</td>
      <td width="280">5.835</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">node-stats/throughput_ops_s</td>
      <td width="280">89.99</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### write

<table width="1380">
  <thead>
    <tr>
      <th width="500">指标</th>
      <th width="280">数值</th>
      <th width="200">单位</th>
      <th width="400">优化方向</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="500">write/force_merge_duration_s</td>
      <td width="280">0.913</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">write/index_append_docs_per_sec</td>
      <td width="280">162695.9</td>
      <td width="200">docs/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">write/index_append_duration_s</td>
      <td width="280">70.048</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">write/index_append_mb_per_sec</td>
      <td width="280">48.3</td>
      <td width="200">MB/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>
