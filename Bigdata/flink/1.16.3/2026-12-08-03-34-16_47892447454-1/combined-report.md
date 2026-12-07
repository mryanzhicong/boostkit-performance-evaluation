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
      <td width="220">flink</td>
      <td width="160">1.16.3</td>
      <td width="220">x86_64</td>
      <td width="240">passed</td>
      <td width="360">passed</td>
    </tr>
  </tbody>
</table>

## 测试环境

### flink 1.16.3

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
      <td width="600">1.16.3</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">实际软件版本</td>
      <td width="600">1.16.3</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">构建信息记录时间</td>
      <td width="600">2026-12-07T18:37:12Z</td>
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
      <td width="600">2026-12-07T18:36:14Z</td>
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
      <td width="600">available: 8 nodes (0-7)<br>node 0 cpus: 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215<br>node 0 size: 192620 MB<br>node 0 free: 158796 MB<br>node 1 cpus: 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239<br>node 1 size: 193481 MB<br>node 1 free: 172309 MB<br>node 2 cpus: 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263<br>node 2 size: 193523 MB<br>node 2 free: 171125 MB<br>node 3 cpus: 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287<br>node 3 size: 193523 MB<br>node 3 free: 172550 MB<br>node 4 cpus: 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311<br>node 4 size: 193523 MB<br>node 4 free: 172159 MB<br>node 5 cpus: 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335<br>node 5 size: 193523 MB<br>node 5 free: 169535 MB<br>node 6 cpus: 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359<br>node 6 size: 193523 MB<br>node 6 free: 174852 MB<br>node 7 cpus: 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191 360 361 362 363 364 365 366 367 368 369 370 371 372 373 374 375 376 377 378 379 380 381 382 383<br>node 7 size: 193455 MB<br>node 7 free: 173601 MB<br>node distances:<br>node   0   1   2   3   4   5   6   7 <br>  0:  10  12  12  12  32  32  32  32 <br>  1:  12  10  12  12  32  32  32  32 <br>  2:  12  12  10  12  32  32  32  32 <br>  3:  12  12  12  10  32  32  32  32 <br>  4:  32  32  32  32  10  12  12  12 <br>  5:  32  32  32  32  12  10  12  12 <br>  6:  32  32  32  32  12  12  10  12 <br>  7:  32  32  32  32  12  12  12  10</td>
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
      <td width="500">nexmark</td>
      <td width="880">0.3-SNAPSHOT (6b3646c3baec701f1fa74baf938d235f742e5d3c)</td>
    </tr>
  </tbody>
</table>

## 单架构指标

### x86_64

#### flink 1.16.3

##### q0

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
      <td width="500">q0/core_seconds</td>
      <td width="280">48.424</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q0/cores</td>
      <td width="280">9.28</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q0/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q0/throughput</td>
      <td width="280">1920000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q0/throughput_per_core</td>
      <td width="280">206510.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q0/time</td>
      <td width="280">5.216</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q1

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
      <td width="500">q1/core_seconds</td>
      <td width="280">52.135</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q1/cores</td>
      <td width="280">11.08</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q1/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q1/throughput</td>
      <td width="280">2130000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q1/throughput_per_core</td>
      <td width="280">191810.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q1/time</td>
      <td width="280">4.704</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q10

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
      <td width="500">q10/core_seconds</td>
      <td width="280">156.107</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q10/cores</td>
      <td width="280">10.89</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q10/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q10/throughput</td>
      <td width="280">697300.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q10/throughput_per_core</td>
      <td width="280">64060.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q10/time</td>
      <td width="280">14.341</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q11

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
      <td width="500">q11/core_seconds</td>
      <td width="280">181.921</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q11/cores</td>
      <td width="280">11.81</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q11/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q11/throughput</td>
      <td width="280">649220.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q11/throughput_per_core</td>
      <td width="280">54970.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q11/time</td>
      <td width="280">15.403</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q12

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
      <td width="500">q12/core_seconds</td>
      <td width="280">79.384</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q12/cores</td>
      <td width="280">14.49</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q12/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q12/throughput</td>
      <td width="280">1820000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q12/throughput_per_core</td>
      <td width="280">125970.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q12/time</td>
      <td width="280">5.48</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q13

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
      <td width="500">q13/core_seconds</td>
      <td width="280">69.919</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q13/cores</td>
      <td width="280">12.03</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q13/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q13/throughput</td>
      <td width="280">1720000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q13/throughput_per_core</td>
      <td width="280">143020.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q13/time</td>
      <td width="280">5.814</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q14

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
      <td width="500">q14/core_seconds</td>
      <td width="280">54.974</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q14/cores</td>
      <td width="280">11.0</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q14/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q14/throughput</td>
      <td width="280">2000000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q14/throughput_per_core</td>
      <td width="280">181910.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q14/time</td>
      <td width="280">4.999</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q15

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
      <td width="500">q15/core_seconds</td>
      <td width="280">122.483</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q15/cores</td>
      <td width="280">11.14</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q15/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q15/throughput</td>
      <td width="280">909840.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q15/throughput_per_core</td>
      <td width="280">81640.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q15/time</td>
      <td width="280">10.991</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q16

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
      <td width="500">q16/core_seconds</td>
      <td width="280">1882.711</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q16/cores</td>
      <td width="280">41.14</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q16/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q16/throughput</td>
      <td width="280">218540.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q16/throughput_per_core</td>
      <td width="280">5310.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q16/time</td>
      <td width="280">45.759</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q17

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
      <td width="500">q17/core_seconds</td>
      <td width="280">112.99</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q17/cores</td>
      <td width="280">16.83</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q17/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q17/throughput</td>
      <td width="280">1490000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q17/throughput_per_core</td>
      <td width="280">88500.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q17/time</td>
      <td width="280">6.713</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q18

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
      <td width="500">q18/core_seconds</td>
      <td width="280">153.863</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q18/cores</td>
      <td width="280">12.3</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q18/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q18/throughput</td>
      <td width="280">799170.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q18/throughput_per_core</td>
      <td width="280">64989.99999999999</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q18/time</td>
      <td width="280">12.513</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q19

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
      <td width="500">q19/core_seconds</td>
      <td width="280">93.866</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q19/cores</td>
      <td width="280">8.05</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q19/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q19/throughput</td>
      <td width="280">857490.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q19/throughput_per_core</td>
      <td width="280">106530.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q19/time</td>
      <td width="280">11.662</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q2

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
      <td width="500">q2/core_seconds</td>
      <td width="280">57.122</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q2/cores</td>
      <td width="280">11.62</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q2/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q2/throughput</td>
      <td width="280">2029999.9999999998</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q2/throughput_per_core</td>
      <td width="280">175060.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q2/time</td>
      <td width="280">4.917</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q20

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
      <td width="500">q20/core_seconds</td>
      <td width="280">240.707</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q20/cores</td>
      <td width="280">10.05</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q20/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q20/throughput</td>
      <td width="280">417340.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q20/throughput_per_core</td>
      <td width="280">41540.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q20/time</td>
      <td width="280">23.961</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q21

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
      <td width="500">q21/core_seconds</td>
      <td width="280">82.49</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q21/cores</td>
      <td width="280">10.52</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q21/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q21/throughput</td>
      <td width="280">1280000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q21/throughput_per_core</td>
      <td width="280">121230.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q21/time</td>
      <td width="280">7.842</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q22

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
      <td width="500">q22/core_seconds</td>
      <td width="280">71.403</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q22/cores</td>
      <td width="280">11.11</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q22/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q22/throughput</td>
      <td width="280">1560000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q22/throughput_per_core</td>
      <td width="280">140050.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q22/time</td>
      <td width="280">6.424</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q23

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
      <td width="500">q23/core_seconds</td>
      <td width="280">5714.069</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q23/cores</td>
      <td width="280">2.48</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q23/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q23/throughput</td>
      <td width="280">4350.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q23/throughput_per_core</td>
      <td width="280">1750.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q23/time</td>
      <td width="280">2300.0</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q3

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
      <td width="500">q3/core_seconds</td>
      <td width="280">54.733</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q3/cores</td>
      <td width="280">10.93</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q3/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q3/throughput</td>
      <td width="280">2000000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q3/throughput_per_core</td>
      <td width="280">182710.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q3/time</td>
      <td width="280">5.008</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q4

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
      <td width="500">q4/core_seconds</td>
      <td width="280">244.189</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q4/cores</td>
      <td width="280">9.66</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q4/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q4/throughput</td>
      <td width="280">395520.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q4/throughput_per_core</td>
      <td width="280">40950.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q4/time</td>
      <td width="280">25.283</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q5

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
      <td width="500">q5/core_seconds</td>
      <td width="280">129.477</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q5/cores</td>
      <td width="280">8.0</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q5/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q5/throughput</td>
      <td width="280">617970.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q5/throughput_per_core</td>
      <td width="280">77230.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q5/time</td>
      <td width="280">16.182</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q7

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
      <td width="500">q7/core_seconds</td>
      <td width="280">467.759</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q7/cores</td>
      <td width="280">2.34</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q7/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q7/throughput</td>
      <td width="280">50030.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q7/throughput_per_core</td>
      <td width="280">21380.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q7/time</td>
      <td width="280">199.883</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q8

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
      <td width="500">q8/core_seconds</td>
      <td width="280">54.362</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q8/cores</td>
      <td width="280">8.64</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q8/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q8/throughput</td>
      <td width="280">1590000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q8/throughput_per_core</td>
      <td width="280">183950.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q8/time</td>
      <td width="280">6.29</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>

##### q9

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
      <td width="500">q9/core_seconds</td>
      <td width="280">609.385</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q9/cores</td>
      <td width="280">2.52</td>
      <td width="200">cores</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q9/events</td>
      <td width="280">10000000</td>
      <td width="200">events</td>
      <td width="400">仅展示</td>
    </tr>
    <tr>
      <td width="500">q9/throughput</td>
      <td width="280">41300.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q9/throughput_per_core</td>
      <td width="280">16410.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q9/time</td>
      <td width="280">242.101</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>
