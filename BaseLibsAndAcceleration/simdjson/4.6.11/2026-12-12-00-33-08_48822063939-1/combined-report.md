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
      <td width="180">HPC</td>
      <td width="220">simdjson</td>
      <td width="160">4.6.11</td>
      <td width="220">x86_64</td>
      <td width="240">passed</td>
      <td width="360">passed</td>
    </tr>
  </tbody>
</table>

## 测试环境

### simdjson 4.6.11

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
      <td width="600">4.6.11</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">实际软件版本</td>
      <td width="600">4.6.11</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">构建信息记录时间</td>
      <td width="600">2026-12-11T16:12:54Z</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">系统架构</td>
      <td width="600">x86_64</td>
      <td width="600">N/A</td>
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
      <td width="600">2026-12-11T16:11:54Z</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">系统架构</td>
      <td width="600">x86_64</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">CPU 型号</td>
      <td width="600">AMD EPYC 9654 96-Core Processor</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">CPU 核数</td>
      <td width="600">384</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">操作系统</td>
      <td width="600">openEuler 24.03 (LTS-SP3)</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">内核</td>
      <td width="600">6.6.0-132.0.0.111.oe2403sp3.x86_64</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">Python 版本</td>
      <td width="600">3.11.6</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">GCC 版本</td>
      <td width="600">12.3.1</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">glibc 版本</td>
      <td width="600">glibc 2.38</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">NUMA</td>
      <td width="600">available: 8 nodes (0-7)<br>node 0 cpus: 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215<br>node 0 size: 128122 MB<br>node 0 free: 117037 MB<br>node 1 cpus: 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239<br>node 1 size: 129011 MB<br>node 1 free: 124500 MB<br>node 2 cpus: 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263<br>node 2 size: 128969 MB<br>node 2 free: 121182 MB<br>node 3 cpus: 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287<br>node 3 size: 129011 MB<br>node 3 free: 41241 MB<br>node 4 cpus: 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311<br>node 4 size: 129011 MB<br>node 4 free: 114269 MB<br>node 5 cpus: 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335<br>node 5 size: 129011 MB<br>node 5 free: 120432 MB<br>node 6 cpus: 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359<br>node 6 size: 129011 MB<br>node 6 free: 121710 MB<br>node 7 cpus: 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191 360 361 362 363 364 365 366 367 368 369 370 371 372 373 374 375 376 377 378 379 380 381 382 383<br>node 7 size: 128943 MB<br>node 7 free: 121802 MB<br>node distances:<br>node   0   1   2   3   4   5   6   7 <br>  0:  10  12  12  12  32  32  32  32 <br>  1:  12  10  12  12  32  32  32  32 <br>  2:  12  12  10  12  32  32  32  32 <br>  3:  12  12  12  10  32  32  32  32 <br>  4:  32  32  32  32  10  12  12  12 <br>  5:  32  32  32  32  12  10  12  12 <br>  6:  32  32  32  32  12  12  10  12 <br>  7:  32  32  32  32  12  12  12  10</td>
      <td width="600">N/A</td>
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
      <td width="500">simdjson</td>
      <td width="880">4.6.11</td>
    </tr>
    <tr>
      <td width="500">google_benchmark</td>
      <td width="880">1.9.5</td>
    </tr>
    <tr>
      <td width="500">simdjson_data</td>
      <td width="880">351949906abde446f0314bf79606fb5d884f5be7</td>
    </tr>
  </tbody>
</table>

## 单架构指标

### x86_64

#### simdjson 4.6.11

##### bench_dom_api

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
      <td width="500">bench_dom_api_error_code_twitter_count_ns</td>
      <td width="280">20.824285</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_error_code_twitter_default_profile_ns</td>
      <td width="280">12435.128817</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_error_code_twitter_image_sizes_ns</td>
      <td width="280">6181.715784</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_exceptions_load_scan_ns</td>
      <td width="280">133297.2526</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_exceptions_load_size_scan_ns</td>
      <td width="280">120428.532582</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_exceptions_scan_ns</td>
      <td width="280">15981.167251</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_exceptions_size_scan_ns</td>
      <td width="280">3968.113089</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_load_scan_ns</td>
      <td width="280">187491.66121</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_load_size_scan_ns</td>
      <td width="280">182425.457426</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_scan_ns</td>
      <td width="280">70100.48981</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_size_scan_ns</td>
      <td width="280">68365.959762</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_type_exceptions_scan_ns</td>
      <td width="280">13213.969366</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_type_exceptions_size_scan_ns</td>
      <td width="280">6213.526471</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_type_scan_ns</td>
      <td width="280">64605.777665</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_numbers_type_size_scan_ns</td>
      <td width="280">60221.413971</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_parse_surrogate_pairs_ns</td>
      <td width="280">122.442308</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_recover_one_string_ns</td>
      <td width="280">1.622406</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_serialize_big_string_to_string_ns</td>
      <td width="280">24347.706658</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_serialize_twitter_ns</td>
      <td width="280">318654.853846</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_serialize_twitter_string_builder_ns</td>
      <td width="280">307219.578502</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_serialize_twitter_to_string_ns</td>
      <td width="280">317051.74683</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_twitter_count_ns</td>
      <td width="280">15.707885</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_twitter_default_profile_ns</td>
      <td width="280">8912.825855</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_dom_api_twitter_image_sizes_ns</td>
      <td width="280">4352.334765</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### bench_ondemand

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
      <td width="500">bench_ondemand_accessor_deep_runtime_at_path_deep_ns</td>
      <td width="280">291.097734</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_accessor_nested_runtime_at_path_nested_ns</td>
      <td width="280">242.193314</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_accessor_simple_runtime_at_path_simple_ns</td>
      <td width="280">201.112409</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_amazon_cellphones_simdjson_dom_THREADED_ns</td>
      <td width="280">83409.163703</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_amazon_cellphones_simdjson_dom_UNTHREADED_ns</td>
      <td width="280">83092.843877</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_amazon_cellphones_simdjson_ondemand_THREADED_ns</td>
      <td width="280">67002.368903</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_amazon_cellphones_simdjson_ondemand_UNTHREADED_ns</td>
      <td width="280">67500.227454</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_distinct_user_id_simdjson_dom_json_pointer_ns</td>
      <td width="280">171967.809712</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_distinct_user_id_simdjson_dom_ns</td>
      <td width="280">163755.514818</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_distinct_user_id_simdjson_ondemand_json_pointer_ns</td>
      <td width="280">114511.326824</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_distinct_user_id_simdjson_ondemand_ns</td>
      <td width="280">99252.071342</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_find_tweet_simdjson_dom_ns</td>
      <td width="280">156180.13251</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_find_tweet_simdjson_ondemand_ns</td>
      <td width="280">67467.496566</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_json2msgpack_simdjson_dom_ns</td>
      <td width="280">308334.146967</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_json2msgpack_simdjson_ondemand_ns</td>
      <td width="280">242252.64449</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_kostya_simdjson_dom_ns</td>
      <td width="280">62787381.153846</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_kostya_simdjson_ondemand_ns</td>
      <td width="280">41315876.738095</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_large_amazon_cellphones_simdjson_dom_THREADED_ns</td>
      <td width="280">5749456.877907</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_large_amazon_cellphones_simdjson_dom_UNTHREADED_ns</td>
      <td width="280">3603643.454327</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_large_amazon_cellphones_simdjson_ondemand_THREADED_ns</td>
      <td width="280">5210034.948424</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_large_amazon_cellphones_simdjson_ondemand_UNTHREADED_ns</td>
      <td width="280">3028068.09761</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_large_random_simdjson_dom_ns</td>
      <td width="280">64778331.260869</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_large_random_simdjson_ondemand_ns</td>
      <td width="280">40323430.783784</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_partial_tweets_simdjson_dom_ns</td>
      <td width="280">166059.510847</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_partial_tweets_simdjson_ondemand_ns</td>
      <td width="280">105915.216541</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_top_tweet_simdjson_dom_ns</td>
      <td width="280">159069.230464</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_top_tweet_simdjson_ondemand_forward_only_ns</td>
      <td width="280">106504.741361</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_ondemand_top_tweet_simdjson_ondemand_ns</td>
      <td width="280">104018.917566</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### bench_parse_call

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
      <td width="500">bench_parse_call_document_parse_error_code_ns</td>
      <td width="280">113.198003</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_parse_call_document_parse_exception_ns</td>
      <td width="280">110.92193</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_parse_call_fast_minify_gsoc_ns</td>
      <td width="280">169363.897863</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_parse_call_fast_minify_twitter_ns</td>
      <td width="280">29624.336511</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_parse_call_parse_gsoc_ns</td>
      <td width="280">515789.912818</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_parse_call_parse_twitter_ns</td>
      <td width="280">140292.179262</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_parse_call_parser_parse_error_code_ns</td>
      <td width="280">33.793118</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_parse_call_parser_parse_exception_ns</td>
      <td width="280">33.458032</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">bench_parse_call_unicode_validate_twitter_ns</td>
      <td width="280">14058.550194</td>
      <td width="200">ns</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### dom_parse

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
      <td width="500">dom_parse_citm_catalog_gb_per_s</td>
      <td width="280">4.077431</td>
      <td width="200">GB/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">dom_parse_citm_catalog_stage1_gb_per_s</td>
      <td width="280">15.177806</td>
      <td width="200">GB/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">dom_parse_twitter_gb_per_s</td>
      <td width="280">4.508664</td>
      <td width="200">GB/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">dom_parse_twitter_stage1_gb_per_s</td>
      <td width="280">13.388348</td>
      <td width="200">GB/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### dom_parse_stream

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
      <td width="500">dom_parse_stream_amazon_cellphones_gb_per_s</td>
      <td width="280">4.61182</td>
      <td width="200">GB/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>
