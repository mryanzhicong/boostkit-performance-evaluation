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
      <td width="180">Database</td>
      <td width="220">oceanbase</td>
      <td width="160">4.2.5.6</td>
      <td width="220">x86_64</td>
      <td width="240">passed</td>
      <td width="360">passed</td>
    </tr>
  </tbody>
</table>

## 测试环境

### oceanbase 4.2.5.6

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
      <td width="600">4.2.5.6</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">实际软件版本</td>
      <td width="600">4.2.5.6</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">构建信息记录时间</td>
      <td width="600">2026-12-09T11:10:25Z</td>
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
      <td width="600">2026-12-09T11:07:16Z</td>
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
      <td width="600">available: 8 nodes (0-7)<br>node 0 cpus: 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215<br>node 0 size: 128122 MB<br>node 0 free: 127394 MB<br>node 1 cpus: 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239<br>node 1 size: 129011 MB<br>node 1 free: 127368 MB<br>node 2 cpus: 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263<br>node 2 size: 128969 MB<br>node 2 free: 127348 MB<br>node 3 cpus: 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287<br>node 3 size: 129011 MB<br>node 3 free: 126756 MB<br>node 4 cpus: 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311<br>node 4 size: 129011 MB<br>node 4 free: 127449 MB<br>node 5 cpus: 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335<br>node 5 size: 129011 MB<br>node 5 free: 127435 MB<br>node 6 cpus: 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359<br>node 6 size: 129011 MB<br>node 6 free: 127346 MB<br>node 7 cpus: 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191 360 361 362 363 364 365 366 367 368 369 370 371 372 373 374 375 376 377 378 379 380 381 382 383<br>node 7 size: 128943 MB<br>node 7 free: 127728 MB<br>node distances:<br>node   0   1   2   3   4   5   6   7 <br>  0:  10  12  12  12  32  32  32  32 <br>  1:  12  10  12  12  32  32  32  32 <br>  2:  12  12  10  12  32  32  32  32 <br>  3:  12  12  12  10  32  32  32  32 <br>  4:  32  32  32  32  10  12  12  12 <br>  5:  32  32  32  32  12  10  12  12 <br>  6:  32  32  32  32  12  12  10  12 <br>  7:  32  32  32  32  12  12  12  10</td>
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
      <td width="500">sysbench</td>
      <td width="880">1.0.20</td>
    </tr>
    <tr>
      <td width="500">obproxy</td>
      <td width="880">4.3.6.1</td>
    </tr>
  </tbody>
</table>

## 单架构指标

### x86_64

#### oceanbase 4.2.5.6

##### insert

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
      <td width="500">insert :: threads=1 :: avg_latency_ms</td>
      <td width="280">0.64</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">insert :: threads=1 :: p95_latency_ms</td>
      <td width="280">0.83</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">insert :: threads=1 :: qps</td>
      <td width="280">1569.33</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">insert :: threads=1 :: tps</td>
      <td width="280">1569.33</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">insert :: threads=256 :: avg_latency_ms</td>
      <td width="280">2.03</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">insert :: threads=256 :: p95_latency_ms</td>
      <td width="280">2.71</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">insert :: threads=256 :: qps</td>
      <td width="280">125944.73</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">insert :: threads=256 :: tps</td>
      <td width="280">125944.73</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">insert :: threads=64 :: avg_latency_ms</td>
      <td width="280">1.06</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">insert :: threads=64 :: p95_latency_ms</td>
      <td width="280">1.14</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">insert :: threads=64 :: qps</td>
      <td width="280">60326.97</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">insert :: threads=64 :: tps</td>
      <td width="280">60326.97</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### read_only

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
      <td width="500">read_only :: threads=1 :: avg_latency_ms</td>
      <td width="280">1.75</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_only :: threads=1 :: p95_latency_ms</td>
      <td width="280">1.93</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_only :: threads=1 :: qps</td>
      <td width="280">9128.28</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">read_only :: threads=1 :: tps</td>
      <td width="280">570.52</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">read_only :: threads=256 :: avg_latency_ms</td>
      <td width="280">7.37</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_only :: threads=256 :: p95_latency_ms</td>
      <td width="280">8.58</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_only :: threads=256 :: qps</td>
      <td width="280">555264.32</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">read_only :: threads=256 :: tps</td>
      <td width="280">34704.02</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">read_only :: threads=64 :: avg_latency_ms</td>
      <td width="280">2.57</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_only :: threads=64 :: p95_latency_ms</td>
      <td width="280">2.86</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_only :: threads=64 :: qps</td>
      <td width="280">398959.4</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">read_only :: threads=64 :: tps</td>
      <td width="280">24934.96</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### read_write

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
      <td width="500">read_write :: threads=1 :: avg_latency_ms</td>
      <td width="280">3.53</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_write :: threads=1 :: p95_latency_ms</td>
      <td width="280">3.89</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_write :: threads=1 :: qps</td>
      <td width="280">5670.18</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">read_write :: threads=1 :: tps</td>
      <td width="280">283.51</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">read_write :: threads=256 :: avg_latency_ms</td>
      <td width="280">11.45</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_write :: threads=256 :: p95_latency_ms</td>
      <td width="280">14.21</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_write :: threads=256 :: qps</td>
      <td width="280">446618.28</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">read_write :: threads=256 :: tps</td>
      <td width="280">22330.91</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">read_write :: threads=64 :: avg_latency_ms</td>
      <td width="280">4.98</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_write :: threads=64 :: p95_latency_ms</td>
      <td width="280">5.57</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">read_write :: threads=64 :: qps</td>
      <td width="280">256767.07</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">read_write :: threads=64 :: tps</td>
      <td width="280">12838.35</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### write_only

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
      <td width="500">write_only :: threads=1 :: avg_latency_ms</td>
      <td width="280">1.49</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">write_only :: threads=1 :: p95_latency_ms</td>
      <td width="280">1.76</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">write_only :: threads=1 :: qps</td>
      <td width="280">4033.16</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">write_only :: threads=1 :: tps</td>
      <td width="280">672.19</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">write_only :: threads=256 :: avg_latency_ms</td>
      <td width="280">5.22</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">write_only :: threads=256 :: p95_latency_ms</td>
      <td width="280">10.09</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">write_only :: threads=256 :: qps</td>
      <td width="280">294211.66</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">write_only :: threads=256 :: tps</td>
      <td width="280">49035.28</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">write_only :: threads=64 :: avg_latency_ms</td>
      <td width="280">2.39</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">write_only :: threads=64 :: p95_latency_ms</td>
      <td width="280">3.25</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">write_only :: threads=64 :: qps</td>
      <td width="280">160619.4</td>
      <td width="200">queries/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">write_only :: threads=64 :: tps</td>
      <td width="280">26769.9</td>
      <td width="200">transactions/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>
