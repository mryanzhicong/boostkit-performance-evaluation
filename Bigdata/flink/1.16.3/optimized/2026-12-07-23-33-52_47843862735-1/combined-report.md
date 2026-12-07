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
      <td width="220">aarch64</td>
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
      <td width="600">N/A</td>
      <td width="600">1.16.3</td>
    </tr>
    <tr>
      <td width="180">实际软件版本</td>
      <td width="600">N/A</td>
      <td width="600">1.16.3</td>
    </tr>
    <tr>
      <td width="180">构建信息记录时间</td>
      <td width="600">N/A</td>
      <td width="600">2026-12-07T14:45:45Z</td>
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
      <td width="600">2026-12-07T14:36:52Z</td>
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
      <td width="600">available: 4 nodes (0-3)<br>node 0 cpus: 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95<br>node 0 size: 381404 MB<br>node 0 free: 289560 MB<br>node 1 cpus: 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191<br>node 1 size: 387001 MB<br>node 1 free: 293356 MB<br>node 2 cpus: 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287<br>node 2 size: 387058 MB<br>node 2 free: 284826 MB<br>node 3 cpus: 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359 360 361 362 363 364 365 366 367 368 369 370 371 372 373 374 375 376 377 378 379 380 381 382 383<br>node 3 size: 386014 MB<br>node 3 free: 291637 MB<br>node distances:<br>node   0   1   2   3 <br>  0:  10  15  20  20 <br>  1:  15  10  20  20 <br>  2:  20  20  10  15 <br>  3:  20  20  15  10</td>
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

### aarch64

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
      <td width="280">17.788</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q0/cores</td>
      <td width="280">1.84</td>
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
      <td width="280">1030000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q0/throughput_per_core</td>
      <td width="280">562160.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q0/time</td>
      <td width="280">9.689</td>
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
      <td width="280">17.845</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q1/cores</td>
      <td width="280">1.84</td>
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
      <td width="280">1030000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q1/throughput_per_core</td>
      <td width="280">560390.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q1/time</td>
      <td width="280">9.676</td>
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
      <td width="280">87.618</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q10/cores</td>
      <td width="280">7.17</td>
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
      <td width="280">817930.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q10/throughput_per_core</td>
      <td width="280">114130.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q10/time</td>
      <td width="280">12.226</td>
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
      <td width="280">137.628</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q11/cores</td>
      <td width="280">8.7</td>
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
      <td width="280">631990.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q11/throughput_per_core</td>
      <td width="280">72660.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q11/time</td>
      <td width="280">15.823</td>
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
      <td width="280">50.159</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q12/cores</td>
      <td width="280">10.39</td>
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
      <td width="280">2069999.9999999998</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q12/throughput_per_core</td>
      <td width="280">199370.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q12/time</td>
      <td width="280">4.828</td>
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
      <td width="280">6.37</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q13/cores</td>
      <td width="280">0.66</td>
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
      <td width="280">1030000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q13/throughput_per_core</td>
      <td width="280">1570000.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q13/time</td>
      <td width="280">9.673</td>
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
      <td width="280">10.903</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q14/cores</td>
      <td width="280">1.12</td>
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
      <td width="280">1020000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q14/throughput_per_core</td>
      <td width="280">917190.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q14/time</td>
      <td width="280">9.768</td>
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
      <td width="280">170.817</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q15/cores</td>
      <td width="280">16.96</td>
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
      <td width="280">992650.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q15/throughput_per_core</td>
      <td width="280">58540.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q15/time</td>
      <td width="280">10.074</td>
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
      <td width="280">690.545</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q16/cores</td>
      <td width="280">16.96</td>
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
      <td width="280">245640.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q16/throughput_per_core</td>
      <td width="280">14480.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q16/time</td>
      <td width="280">40.71</td>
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
      <td width="280">86.969</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q17/cores</td>
      <td width="280">8.89</td>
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
      <td width="280">1020000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q17/throughput_per_core</td>
      <td width="280">114980.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q17/time</td>
      <td width="280">9.782</td>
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
      <td width="280">87.042</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q18/cores</td>
      <td width="280">9.0</td>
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
      <td width="280">1030000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q18/throughput_per_core</td>
      <td width="280">114890.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q18/time</td>
      <td width="280">9.67</td>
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
      <td width="280">89.27</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q19/cores</td>
      <td width="280">9.22</td>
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
      <td width="280">1030000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q19/throughput_per_core</td>
      <td width="280">112020.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q19/time</td>
      <td width="280">9.679</td>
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
      <td width="280">5.835</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q2/cores</td>
      <td width="280">0.6</td>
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
      <td width="280">1030000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q2/throughput_per_core</td>
      <td width="280">1710000.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q2/time</td>
      <td width="280">9.663</td>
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
      <td width="280">128.384</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q20/cores</td>
      <td width="280">5.54</td>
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
      <td width="280">431690.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q20/throughput_per_core</td>
      <td width="280">77890.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q20/time</td>
      <td width="280">23.165</td>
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
      <td width="280">25.627</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q21/cores</td>
      <td width="280">2.65</td>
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
      <td width="280">1030000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q21/throughput_per_core</td>
      <td width="280">390220.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q21/time</td>
      <td width="280">9.685</td>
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
      <td width="280">17.248</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q22/cores</td>
      <td width="280">1.77</td>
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
      <td width="280">1020000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q22/throughput_per_core</td>
      <td width="280">579770.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q22/time</td>
      <td width="280">9.766</td>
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
      <td width="280">414.408</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q23/cores</td>
      <td width="280">8.06</td>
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
      <td width="280">194420.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q23/throughput_per_core</td>
      <td width="280">24130.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q23/time</td>
      <td width="280">51.436</td>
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
      <td width="280">85.549</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q3/cores</td>
      <td width="280">8.67</td>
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
      <td width="280">1010000.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q3/throughput_per_core</td>
      <td width="280">116890.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q3/time</td>
      <td width="280">9.862</td>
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
      <td width="280">303.176</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q4/cores</td>
      <td width="280">24.89</td>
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
      <td width="280">820820.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q4/throughput_per_core</td>
      <td width="280">32980.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q4/time</td>
      <td width="280">12.183</td>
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
      <td width="280">218.437</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q5/cores</td>
      <td width="280">5.36</td>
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
      <td width="280">245360.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q5/throughput_per_core</td>
      <td width="280">45780.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q5/time</td>
      <td width="280">40.756</td>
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
      <td width="280">176.446</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q7/cores</td>
      <td width="280">9.18</td>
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
      <td width="280">520049.99999999994</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q7/throughput_per_core</td>
      <td width="280">56670.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q7/time</td>
      <td width="280">19.229</td>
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
      <td width="280">292.203</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q8/cores</td>
      <td width="280">24.19</td>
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
      <td width="280">827750.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q8/throughput_per_core</td>
      <td width="280">34220.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q8/time</td>
      <td width="280">12.081</td>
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
      <td width="280">313.462</td>
      <td width="200">core*s</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">q9/cores</td>
      <td width="280">12.4</td>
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
      <td width="280">395600.0</td>
      <td width="200">events/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q9/throughput_per_core</td>
      <td width="280">31900.0</td>
      <td width="200">events/s/core</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">q9/time</td>
      <td width="280">25.278</td>
      <td width="200">s</td>
      <td width="400">越小越好</td>
    </tr>
  </tbody>
</table>
