# 性能测试汇总

- 任务总数：2
- 成功：2
- 失败：0
- 跨架构对比：1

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
      <td width="180">Database</td>
      <td width="220">mysql</td>
      <td width="160">8.0.43</td>
      <td width="220">aarch64</td>
      <td width="240">passed</td>
      <td width="360">passed</td>
    </tr>
    <tr>
      <td width="180">Database</td>
      <td width="220">mysql</td>
      <td width="160">8.0.43</td>
      <td width="220">x86_64</td>
      <td width="240">passed</td>
      <td width="360">passed</td>
    </tr>
  </tbody>
</table>

## 测试环境

### mysql 8.0.43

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
      <td width="600">8.0.43</td>
      <td width="600">8.0.43</td>
    </tr>
    <tr>
      <td width="180">实际软件版本</td>
      <td width="600">8.0.43</td>
      <td width="600">8.0.43</td>
    </tr>
    <tr>
      <td width="180">构建信息记录时间</td>
      <td width="600">2026-12-14T01:33:27Z</td>
      <td width="600">2026-12-14T01:33:33Z</td>
    </tr>
    <tr>
      <td width="180">系统架构</td>
      <td width="600">x86_64</td>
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
      <td width="600">2026-12-14T01:33:00Z</td>
      <td width="600">2026-12-14T01:33:02Z</td>
    </tr>
    <tr>
      <td width="180">系统架构</td>
      <td width="600">x86_64</td>
      <td width="600">aarch64</td>
    </tr>
    <tr>
      <td width="180">CPU 型号</td>
      <td width="600">AMD EPYC 9654 96-Core Processor</td>
      <td width="600">Kunpeng 950 7592C To Be Filled By O.E.M. CPU @ 2.3GHz</td>
    </tr>
    <tr>
      <td width="180">CPU 核数</td>
      <td width="600">384</td>
      <td width="600">384</td>
    </tr>
    <tr>
      <td width="180">操作系统</td>
      <td width="600">openEuler 24.03 (LTS-SP3)</td>
      <td width="600">openEuler 24.03 (LTS-SP3)</td>
    </tr>
    <tr>
      <td width="180">内核</td>
      <td width="600">6.6.0-132.0.0.111.oe2403sp3.x86_64</td>
      <td width="600">6.6.0-132.0.0.111.oe2403sp3.aarch64</td>
    </tr>
    <tr>
      <td width="180">Python 版本</td>
      <td width="600">3.11.6</td>
      <td width="600">3.11.6</td>
    </tr>
    <tr>
      <td width="180">GCC 版本</td>
      <td width="600">12.3.1</td>
      <td width="600">12.3.1</td>
    </tr>
    <tr>
      <td width="180">glibc 版本</td>
      <td width="600">glibc 2.38</td>
      <td width="600">glibc 2.38</td>
    </tr>
    <tr>
      <td width="180">NUMA</td>
      <td width="600">available: 8 nodes (0-7)<br>node 0 cpus: 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215<br>node 0 size: 128122 MB<br>node 0 free: 96398 MB<br>node 1 cpus: 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239<br>node 1 size: 129011 MB<br>node 1 free: 124448 MB<br>node 2 cpus: 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263<br>node 2 size: 128969 MB<br>node 2 free: 120233 MB<br>node 3 cpus: 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287<br>node 3 size: 129011 MB<br>node 3 free: 40665 MB<br>node 4 cpus: 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311<br>node 4 size: 129011 MB<br>node 4 free: 93095 MB<br>node 5 cpus: 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335<br>node 5 size: 129011 MB<br>node 5 free: 119503 MB<br>node 6 cpus: 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359<br>node 6 size: 129011 MB<br>node 6 free: 119729 MB<br>node 7 cpus: 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191 360 361 362 363 364 365 366 367 368 369 370 371 372 373 374 375 376 377 378 379 380 381 382 383<br>node 7 size: 128943 MB<br>node 7 free: 77712 MB<br>node distances:<br>node   0   1   2   3   4   5   6   7 <br>  0:  10  12  12  12  32  32  32  32 <br>  1:  12  10  12  12  32  32  32  32 <br>  2:  12  12  10  12  32  32  32  32 <br>  3:  12  12  12  10  32  32  32  32 <br>  4:  32  32  32  32  10  12  12  12 <br>  5:  32  32  32  32  12  10  12  12 <br>  6:  32  32  32  32  12  12  10  12 <br>  7:  32  32  32  32  12  12  12  10</td>
      <td width="600">available: 4 nodes (0-3)<br>node 0 cpus: 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95<br>node 0 size: 381404 MB<br>node 0 free: 346378 MB<br>node 1 cpus: 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191<br>node 1 size: 387058 MB<br>node 1 free: 346633 MB<br>node 2 cpus: 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287<br>node 2 size: 387001 MB<br>node 2 free: 351260 MB<br>node 3 cpus: 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359 360 361 362 363 364 365 366 367 368 369 370 371 372 373 374 375 376 377 378 379 380 381 382 383<br>node 3 size: 386014 MB<br>node 3 free: 321469 MB<br>node distances:<br>node   0   1   2   3 <br>  0:  10  15  20  20 <br>  1:  15  10  20  20 <br>  2:  20  20  10  15 <br>  3:  20  20  15  10</td>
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
      <td width="500">sysbench</td>
      <td width="880">1.0.20 (ebf1c90)</td>
    </tr>
    <tr>
      <td width="500">mysql_base</td>
      <td width="880">8.0.43 (mysql-8.0.43-linux-glibc2.28)</td>
    </tr>
    <tr>
      <td width="500">mysql_optimized</td>
      <td width="880">8.0.43-34 (Percona-Server-8.0.43-34 + A-FOT AutoCFGO)</td>
    </tr>
  </tbody>
</table>

## 单架构指标

### x86_64

#### mysql 8.0.43

##### read_only

<table width="1380">
  <thead>
    <tr>
      <th width="180">线程数</th>
      <th width="400">TPS（transactions/s）</th>
      <th width="400">QPS（queries/s）</th>
      <th width="400">P95 latency（ms）</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">1</td>
      <td width="400">474.08</td>
      <td width="400">7585.25</td>
      <td width="400">3.07</td>
    </tr>
    <tr>
      <td width="180">32</td>
      <td width="400">6082.81</td>
      <td width="400">97324.89</td>
      <td width="400">8.74</td>
    </tr>
    <tr>
      <td width="180">128</td>
      <td width="400">6313.37</td>
      <td width="400">101013.88</td>
      <td width="400">36.24</td>
    </tr>
    <tr>
      <td width="180">256</td>
      <td width="400">6181.21</td>
      <td width="400">98899.28</td>
      <td width="400">89.16</td>
    </tr>
  </tbody>
</table>

> TPS、QPS 越大越好；P95 延迟越小越好。

##### read_write

<table width="1380">
  <thead>
    <tr>
      <th width="180">线程数</th>
      <th width="400">TPS（transactions/s）</th>
      <th width="400">QPS（queries/s）</th>
      <th width="400">P95 latency（ms）</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">1</td>
      <td width="400">63.03</td>
      <td width="400">1260.51</td>
      <td width="400">26.68</td>
    </tr>
    <tr>
      <td width="180">32</td>
      <td width="400">933.61</td>
      <td width="400">18672.28</td>
      <td width="400">55.82</td>
    </tr>
    <tr>
      <td width="180">128</td>
      <td width="400">1157.87</td>
      <td width="400">23157.48</td>
      <td width="400">183.21</td>
    </tr>
    <tr>
      <td width="180">256</td>
      <td width="400">1097.28</td>
      <td width="400">21945.51</td>
      <td width="400">419.45</td>
    </tr>
  </tbody>
</table>

> TPS、QPS 越大越好；P95 延迟越小越好。

##### write_only

<table width="1380">
  <thead>
    <tr>
      <th width="180">线程数</th>
      <th width="400">TPS（transactions/s）</th>
      <th width="400">QPS（queries/s）</th>
      <th width="400">P95 latency（ms）</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">1</td>
      <td width="400">115.53</td>
      <td width="400">693.16</td>
      <td width="400">17.32</td>
    </tr>
    <tr>
      <td width="180">32</td>
      <td width="400">1484.8</td>
      <td width="400">8908.81</td>
      <td width="400">41.85</td>
    </tr>
    <tr>
      <td width="180">128</td>
      <td width="400">1653.99</td>
      <td width="400">9923.95</td>
      <td width="400">147.61</td>
    </tr>
    <tr>
      <td width="180">256</td>
      <td width="400">682.43</td>
      <td width="400">4094.59</td>
      <td width="400">383.33</td>
    </tr>
  </tbody>
</table>

> TPS、QPS 越大越好；P95 延迟越小越好。

### aarch64

#### mysql 8.0.43

##### read_only

<table width="1380">
  <thead>
    <tr>
      <th width="180">线程数</th>
      <th width="400">TPS（transactions/s）</th>
      <th width="400">QPS（queries/s）</th>
      <th width="400">P95 latency（ms）</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">1</td>
      <td width="400">570.64</td>
      <td width="400">9130.27</td>
      <td width="400">2.26</td>
    </tr>
    <tr>
      <td width="180">32</td>
      <td width="400">4662.84</td>
      <td width="400">74605.46</td>
      <td width="400">9.91</td>
    </tr>
    <tr>
      <td width="180">128</td>
      <td width="400">4410.07</td>
      <td width="400">70561.12</td>
      <td width="400">41.1</td>
    </tr>
    <tr>
      <td width="180">256</td>
      <td width="400">4237.35</td>
      <td width="400">67797.67</td>
      <td width="400">78.6</td>
    </tr>
  </tbody>
</table>

> TPS、QPS 越大越好；P95 延迟越小越好。

##### read_write

<table width="1380">
  <thead>
    <tr>
      <th width="180">线程数</th>
      <th width="400">TPS（transactions/s）</th>
      <th width="400">QPS（queries/s）</th>
      <th width="400">P95 latency（ms）</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">1</td>
      <td width="400">273.36</td>
      <td width="400">5467.14</td>
      <td width="400">6.43</td>
    </tr>
    <tr>
      <td width="180">32</td>
      <td width="400">2377.64</td>
      <td width="400">47552.7</td>
      <td width="400">20.0</td>
    </tr>
    <tr>
      <td width="180">128</td>
      <td width="400">2648.85</td>
      <td width="400">52976.93</td>
      <td width="400">62.19</td>
    </tr>
    <tr>
      <td width="180">256</td>
      <td width="400">2365.25</td>
      <td width="400">47305.05</td>
      <td width="400">139.85</td>
    </tr>
  </tbody>
</table>

> TPS、QPS 越大越好；P95 延迟越小越好。

##### write_only

<table width="1380">
  <thead>
    <tr>
      <th width="180">线程数</th>
      <th width="400">TPS（transactions/s）</th>
      <th width="400">QPS（queries/s）</th>
      <th width="400">P95 latency（ms）</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">1</td>
      <td width="400">981.35</td>
      <td width="400">5888.08</td>
      <td width="400">2.03</td>
    </tr>
    <tr>
      <td width="180">32</td>
      <td width="400">8346.95</td>
      <td width="400">50081.72</td>
      <td width="400">5.99</td>
    </tr>
    <tr>
      <td width="180">128</td>
      <td width="400">10255.16</td>
      <td width="400">61530.95</td>
      <td width="400">18.61</td>
    </tr>
    <tr>
      <td width="180">256</td>
      <td width="400">7794.94</td>
      <td width="400">46769.63</td>
      <td width="400">66.84</td>
    </tr>
  </tbody>
</table>

> TPS、QPS 越大越好；P95 延迟越小越好。

## 跨架构指标

### mysql 8.0.43

#### read_only

<table width="1380">
  <thead>
    <tr>
      <th width="150">线程数</th>
      <th width="300">指标</th>
      <th width="190">优化方向</th>
      <th width="190">x86_64</th>
      <th width="190">aarch64</th>
      <th width="360">aarch64 相对性能</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="150">1</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">474.08</td>
      <td width="190">570.64</td>
      <td width="360">1.2037</td>
    </tr>
    <tr>
      <td width="150">1</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">7585.25</td>
      <td width="190">9130.27</td>
      <td width="360">1.2037</td>
    </tr>
    <tr>
      <td width="150">1</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">3.07</td>
      <td width="190">2.26</td>
      <td width="360">1.3584</td>
    </tr>
    <tr>
      <td width="150">32</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">6082.81</td>
      <td width="190">4662.84</td>
      <td width="360">0.7666</td>
    </tr>
    <tr>
      <td width="150">32</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">97324.89</td>
      <td width="190">74605.46</td>
      <td width="360">0.7666</td>
    </tr>
    <tr>
      <td width="150">32</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">8.74</td>
      <td width="190">9.91</td>
      <td width="360">0.8819</td>
    </tr>
    <tr>
      <td width="150">128</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">6313.37</td>
      <td width="190">4410.07</td>
      <td width="360">0.6985</td>
    </tr>
    <tr>
      <td width="150">128</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">101013.88</td>
      <td width="190">70561.12</td>
      <td width="360">0.6985</td>
    </tr>
    <tr>
      <td width="150">128</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">36.24</td>
      <td width="190">41.1</td>
      <td width="360">0.8818</td>
    </tr>
    <tr>
      <td width="150">256</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">6181.21</td>
      <td width="190">4237.35</td>
      <td width="360">0.6855</td>
    </tr>
    <tr>
      <td width="150">256</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">98899.28</td>
      <td width="190">67797.67</td>
      <td width="360">0.6855</td>
    </tr>
    <tr>
      <td width="150">256</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">89.16</td>
      <td width="190">78.6</td>
      <td width="360">1.1344</td>
    </tr>
  </tbody>
</table>

#### read_write

<table width="1380">
  <thead>
    <tr>
      <th width="150">线程数</th>
      <th width="300">指标</th>
      <th width="190">优化方向</th>
      <th width="190">x86_64</th>
      <th width="190">aarch64</th>
      <th width="360">aarch64 相对性能</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="150">1</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">63.03</td>
      <td width="190">273.36</td>
      <td width="360">4.337</td>
    </tr>
    <tr>
      <td width="150">1</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">1260.51</td>
      <td width="190">5467.14</td>
      <td width="360">4.3372</td>
    </tr>
    <tr>
      <td width="150">1</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">26.68</td>
      <td width="190">6.43</td>
      <td width="360">4.1493</td>
    </tr>
    <tr>
      <td width="150">32</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">933.61</td>
      <td width="190">2377.64</td>
      <td width="360">2.5467</td>
    </tr>
    <tr>
      <td width="150">32</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">18672.28</td>
      <td width="190">47552.7</td>
      <td width="360">2.5467</td>
    </tr>
    <tr>
      <td width="150">32</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">55.82</td>
      <td width="190">20.0</td>
      <td width="360">2.791</td>
    </tr>
    <tr>
      <td width="150">128</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">1157.87</td>
      <td width="190">2648.85</td>
      <td width="360">2.2877</td>
    </tr>
    <tr>
      <td width="150">128</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">23157.48</td>
      <td width="190">52976.93</td>
      <td width="360">2.2877</td>
    </tr>
    <tr>
      <td width="150">128</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">183.21</td>
      <td width="190">62.19</td>
      <td width="360">2.946</td>
    </tr>
    <tr>
      <td width="150">256</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">1097.28</td>
      <td width="190">2365.25</td>
      <td width="360">2.1556</td>
    </tr>
    <tr>
      <td width="150">256</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">21945.51</td>
      <td width="190">47305.05</td>
      <td width="360">2.1556</td>
    </tr>
    <tr>
      <td width="150">256</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">419.45</td>
      <td width="190">139.85</td>
      <td width="360">2.9993</td>
    </tr>
  </tbody>
</table>

#### write_only

<table width="1380">
  <thead>
    <tr>
      <th width="150">线程数</th>
      <th width="300">指标</th>
      <th width="190">优化方向</th>
      <th width="190">x86_64</th>
      <th width="190">aarch64</th>
      <th width="360">aarch64 相对性能</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="150">1</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">115.53</td>
      <td width="190">981.35</td>
      <td width="360">8.4943</td>
    </tr>
    <tr>
      <td width="150">1</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">693.16</td>
      <td width="190">5888.08</td>
      <td width="360">8.4945</td>
    </tr>
    <tr>
      <td width="150">1</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">17.32</td>
      <td width="190">2.03</td>
      <td width="360">8.532</td>
    </tr>
    <tr>
      <td width="150">32</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">1484.8</td>
      <td width="190">8346.95</td>
      <td width="360">5.6216</td>
    </tr>
    <tr>
      <td width="150">32</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">8908.81</td>
      <td width="190">50081.72</td>
      <td width="360">5.6216</td>
    </tr>
    <tr>
      <td width="150">32</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">41.85</td>
      <td width="190">5.99</td>
      <td width="360">6.9866</td>
    </tr>
    <tr>
      <td width="150">128</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">1653.99</td>
      <td width="190">10255.16</td>
      <td width="360">6.2003</td>
    </tr>
    <tr>
      <td width="150">128</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">9923.95</td>
      <td width="190">61530.95</td>
      <td width="360">6.2002</td>
    </tr>
    <tr>
      <td width="150">128</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">147.61</td>
      <td width="190">18.61</td>
      <td width="360">7.9318</td>
    </tr>
    <tr>
      <td width="150">256</td>
      <td width="300">TPS（transactions/s）</td>
      <td width="190">越大越好</td>
      <td width="190">682.43</td>
      <td width="190">7794.94</td>
      <td width="360">11.4223</td>
    </tr>
    <tr>
      <td width="150">256</td>
      <td width="300">QPS（queries/s）</td>
      <td width="190">越大越好</td>
      <td width="190">4094.59</td>
      <td width="190">46769.63</td>
      <td width="360">11.4223</td>
    </tr>
    <tr>
      <td width="150">256</td>
      <td width="300">P95 latency（ms）</td>
      <td width="190">越小越好</td>
      <td width="190">383.33</td>
      <td width="190">66.84</td>
      <td width="360">5.735</td>
    </tr>
  </tbody>
</table>

> 相对性能大于 1 表示 aarch64 更优；越小越好的指标已经反向换算。
