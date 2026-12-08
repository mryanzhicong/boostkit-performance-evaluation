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
      <td width="220">neo4j</td>
      <td width="160">4.4.24</td>
      <td width="220">aarch64</td>
      <td width="240">passed</td>
      <td width="360">passed</td>
    </tr>
  </tbody>
</table>

## 测试环境

### neo4j 4.4.24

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
      <td width="600">4.4.24</td>
    </tr>
    <tr>
      <td width="180">实际软件版本</td>
      <td width="600">N/A</td>
      <td width="600">4.4.24</td>
    </tr>
    <tr>
      <td width="180">构建信息记录时间</td>
      <td width="600">N/A</td>
      <td width="600">2026-12-08T06:27:50Z</td>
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
      <td width="600">2026-12-08T06:21:21Z</td>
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
      <td width="600">available: 4 nodes (0-3)<br>node 0 cpus: 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95<br>node 0 size: 381404 MB<br>node 0 free: 288811 MB<br>node 1 cpus: 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191<br>node 1 size: 387001 MB<br>node 1 free: 291600 MB<br>node 2 cpus: 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287<br>node 2 size: 387058 MB<br>node 2 free: 269670 MB<br>node 3 cpus: 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359 360 361 362 363 364 365 366 367 368 369 370 371 372 373 374 375 376 377 378 379 380 381 382 383<br>node 3 size: 386014 MB<br>node 3 free: 287277 MB<br>node distances:<br>node   0   1   2   3 <br>  0:  10  15  20  20 <br>  1:  15  10  20  20 <br>  2:  20  20  10  15 <br>  3:  20  20  15  10</td>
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
      <td width="500">ldbc_snb_interactive</td>
      <td width="880">1.2.0</td>
    </tr>
    <tr>
      <td width="500">cypher_adapter</td>
      <td width="880">1.2.0-SNAPSHOT</td>
    </tr>
  </tbody>
</table>

## 单架构指标

### aarch64

#### neo4j 4.4.24

##### 16C64G/x1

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
      <td width="500">16C64G/x1/IC1/mean</td>
      <td width="280">435.4163619047619</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC1/p99</td>
      <td width="280">668.158</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC10/mean</td>
      <td width="280">725.6180366300366</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC10/p99</td>
      <td width="280">1067.146</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC11/mean</td>
      <td width="280">33.43470646766169</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC11/p99</td>
      <td width="280">54.385</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC12/mean</td>
      <td width="280">304.7708735632184</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC12/p99</td>
      <td width="280">405.631</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC13/mean</td>
      <td width="280">1.1474437810945273</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC13/p99</td>
      <td width="280">2.084</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC14/mean</td>
      <td width="280">4738.278974358974</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC14/p99</td>
      <td width="280">31399.121</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC2/mean</td>
      <td width="280">55.99931589147287</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC2/p99</td>
      <td width="280">70.028</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC3/mean</td>
      <td width="280">1290.8121666666668</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC3/p99</td>
      <td width="280">1625.145</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC4/mean</td>
      <td width="280">49.033975517890774</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC4/p99</td>
      <td width="280">65.571</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC5/mean</td>
      <td width="280">1002.3253506944445</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC5/p99</td>
      <td width="280">1654.876</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC6/mean</td>
      <td width="280">4162.220975308642</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC6/p99</td>
      <td width="280">4773.75</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC7/mean</td>
      <td width="280">1.0398841807909605</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC7/p99</td>
      <td width="280">4.184</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC8/mean</td>
      <td width="280">0.6270509803921568</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC8/p99</td>
      <td width="280">1.25</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC9/mean</td>
      <td width="280">6054.952651515151</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC9/p99</td>
      <td width="280">6532.177</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS1/mean</td>
      <td width="280">0.3097325920328187</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS1/p99</td>
      <td width="280">0.564</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS2/mean</td>
      <td width="280">1.8688057864622691</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS2/p99</td>
      <td width="280">12.995</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS3/mean</td>
      <td width="280">0.9541762927777178</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS3/p99</td>
      <td width="280">5.546</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS4/mean</td>
      <td width="280">0.31008140790326066</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS4/p99</td>
      <td width="280">0.565</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS5/mean</td>
      <td width="280">0.27599449362988554</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS5/p99</td>
      <td width="280">0.449</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS6/mean</td>
      <td width="280">0.28335877780177066</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS6/p99</td>
      <td width="280">0.435</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS7/mean</td>
      <td width="280">0.373825739581084</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS7/p99</td>
      <td width="280">0.87</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU1/mean</td>
      <td width="280">48.51616666666666</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU1/p99</td>
      <td width="280">136.452</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU2/mean</td>
      <td width="280">0.6936207010582011</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU2/p99</td>
      <td width="280">1.386</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU3/mean</td>
      <td width="280">0.6915890410958904</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU3/p99</td>
      <td width="280">1.425</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU4/mean</td>
      <td width="280">1.1302450980392158</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU4/p99</td>
      <td width="280">4.474</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU5/mean</td>
      <td width="280">0.6762091149973503</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU5/p99</td>
      <td width="280">1.387</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU6/mean</td>
      <td width="280">0.9863952049497293</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU6/p99</td>
      <td width="280">2.159</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU7/mean</td>
      <td width="280">1.0482608267716536</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU7/p99</td>
      <td width="280">2.008</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU8/mean</td>
      <td width="280">0.7317552083333334</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU8/p99</td>
      <td width="280">1.295</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput</td>
      <td width="280">18.71597792426695</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput_cv</td>
      <td width="280">0.004703935816349986</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput_max</td>
      <td width="280">18.772912823552854</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput_min</td>
      <td width="280">18.614574639807213</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### 16C64G/x2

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
      <td width="500">16C64G/x2/IC1/mean</td>
      <td width="280">446.7629959183673</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC1/p99</td>
      <td width="280">689.219</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC10/mean</td>
      <td width="280">735.2192454212454</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC10/p99</td>
      <td width="280">1089.473</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC11/mean</td>
      <td width="280">34.110260696517415</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC11/p99</td>
      <td width="280">57.333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC12/mean</td>
      <td width="280">310.9136229885058</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC12/p99</td>
      <td width="280">401.973</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC13/mean</td>
      <td width="280">1.1671800995024875</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC13/p99</td>
      <td width="280">2.017</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC14/mean</td>
      <td width="280">4781.083902564103</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC14/p99</td>
      <td width="280">31634.224</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC2/mean</td>
      <td width="280">56.672457364341085</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC2/p99</td>
      <td width="280">70.982</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC3/mean</td>
      <td width="280">1303.8943952380953</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC3/p99</td>
      <td width="280">1627.153</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC4/mean</td>
      <td width="280">49.31465913370998</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC4/p99</td>
      <td width="280">74.009</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC5/mean</td>
      <td width="280">1006.1102395833334</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC5/p99</td>
      <td width="280">1644.305</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC6/mean</td>
      <td width="280">4226.849</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC6/p99</td>
      <td width="280">4941.642</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC7/mean</td>
      <td width="280">0.8666920903954802</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC7/p99</td>
      <td width="280">3.843</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC8/mean</td>
      <td width="280">0.6379098039215686</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC8/p99</td>
      <td width="280">1.218</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC9/mean</td>
      <td width="280">6193.671227272727</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC9/p99</td>
      <td width="280">6652.095</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS1/mean</td>
      <td width="280">0.31057772972972975</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS1/p99</td>
      <td width="280">0.592</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS2/mean</td>
      <td width="280">1.8253464864864866</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS2/p99</td>
      <td width="280">12.526</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS3/mean</td>
      <td width="280">0.9633317837837837</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS3/p99</td>
      <td width="280">5.726</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS4/mean</td>
      <td width="280">0.3124562601626016</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS4/p99</td>
      <td width="280">0.614</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS5/mean</td>
      <td width="280">0.27726341463414633</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS5/p99</td>
      <td width="280">0.485</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS6/mean</td>
      <td width="280">0.287629593495935</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS6/p99</td>
      <td width="280">0.547</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS7/mean</td>
      <td width="280">0.376090298102981</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS7/p99</td>
      <td width="280">0.852</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU1/mean</td>
      <td width="280">36.35316666666667</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU1/p99</td>
      <td width="280">70.984</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU2/mean</td>
      <td width="280">0.71705291005291</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU2/p99</td>
      <td width="280">1.381</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU3/mean</td>
      <td width="280">0.7144219715283374</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU3/p99</td>
      <td width="280">1.358</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU4/mean</td>
      <td width="280">1.215</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU4/p99</td>
      <td width="280">4.501</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU5/mean</td>
      <td width="280">0.6958996290408055</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU5/p99</td>
      <td width="280">1.345</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU6/mean</td>
      <td width="280">1.0303967517401393</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU6/p99</td>
      <td width="280">2.001</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU7/mean</td>
      <td width="280">1.0736827427821523</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU7/p99</td>
      <td width="280">2.06</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU8/mean</td>
      <td width="280">0.7717161458333334</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU8/p99</td>
      <td width="280">1.518</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput</td>
      <td width="280">37.32786563004993</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput_cv</td>
      <td width="280">0.0042512613489438175</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput_max</td>
      <td width="280">37.503239555813266</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput_min</td>
      <td width="280">37.19418227225654</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### 16C64G/x4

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
      <td width="500">16C64G/x4/IC1/mean</td>
      <td width="280">438.3139673469388</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC1/p99</td>
      <td width="280">690.298</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC10/mean</td>
      <td width="280">741.3059468864469</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC10/p99</td>
      <td width="280">1125.163</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC11/mean</td>
      <td width="280">36.04213532338308</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC11/p99</td>
      <td width="280">65.578</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC12/mean</td>
      <td width="280">313.68611034482757</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC12/p99</td>
      <td width="280">419.557</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC13/mean</td>
      <td width="280">1.125478606965174</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC13/p99</td>
      <td width="280">1.831</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC14/mean</td>
      <td width="280">5016.494876923077</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC14/p99</td>
      <td width="280">33077.145</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC2/mean</td>
      <td width="280">56.32501937984496</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC2/p99</td>
      <td width="280">77.755</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC3/mean</td>
      <td width="280">1315.7913476190477</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC3/p99</td>
      <td width="280">1668.436</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC4/mean</td>
      <td width="280">51.13720338983051</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC4/p99</td>
      <td width="280">83.9</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC5/mean</td>
      <td width="280">1015.734125</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC5/p99</td>
      <td width="280">1700.419</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC6/mean</td>
      <td width="280">4295.911592592593</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC6/p99</td>
      <td width="280">4998.215</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC7/mean</td>
      <td width="280">0.8952598870056497</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC7/p99</td>
      <td width="280">3.977</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC8/mean</td>
      <td width="280">0.6494556862745099</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC8/p99</td>
      <td width="280">1.279</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC9/mean</td>
      <td width="280">6299.9321969696975</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC9/p99</td>
      <td width="280">6819.015</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS1/mean</td>
      <td width="280">0.31908652084904643</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS1/p99</td>
      <td width="280">0.637</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS2/mean</td>
      <td width="280">1.8911037603706498</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS2/p99</td>
      <td width="280">13.248</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS3/mean</td>
      <td width="280">0.9927390367417304</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS3/p99</td>
      <td width="280">5.921</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS4/mean</td>
      <td width="280">0.3222793879969831</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS4/p99</td>
      <td width="280">0.661</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS5/mean</td>
      <td width="280">0.2859254390690658</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS5/p99</td>
      <td width="280">0.539</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS6/mean</td>
      <td width="280">0.29482900549509755</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS6/p99</td>
      <td width="280">0.548</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS7/mean</td>
      <td width="280">0.38540308156448655</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS7/p99</td>
      <td width="280">0.856</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU1/mean</td>
      <td width="280">37.01983333333334</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU1/p99</td>
      <td width="280">72.634</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU2/mean</td>
      <td width="280">0.7476484788359788</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU2/p99</td>
      <td width="280">1.416</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU3/mean</td>
      <td width="280">0.7335578834273435</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU3/p99</td>
      <td width="280">1.262</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU4/mean</td>
      <td width="280">1.261764705882353</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU4/p99</td>
      <td width="280">4.614</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU5/mean</td>
      <td width="280">0.7234226815050344</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU5/p99</td>
      <td width="280">1.334</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU6/mean</td>
      <td width="280">1.0414764114462491</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU6/p99</td>
      <td width="280">1.899</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU7/mean</td>
      <td width="280">1.1090488845144357</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU7/p99</td>
      <td width="280">1.949</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU8/mean</td>
      <td width="280">0.7190026041666666</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU8/p99</td>
      <td width="280">1.291</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput</td>
      <td width="280">74.7963066394352</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput_cv</td>
      <td width="280">0.006819828702233533</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput_max</td>
      <td width="280">75.38320699598626</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput_min</td>
      <td width="280">74.45971776586816</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### 16C64G/x8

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
      <td width="500">16C64G/x8/IC1/mean</td>
      <td width="280">518.9723346938775</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC1/p99</td>
      <td width="280">933.325</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC10/mean</td>
      <td width="280">838.3192380952381</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC10/p99</td>
      <td width="280">1376.63</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC11/mean</td>
      <td width="280">47.003610945273635</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC11/p99</td>
      <td width="280">88.888</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC12/mean</td>
      <td width="280">382.8155448275862</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC12/p99</td>
      <td width="280">594.444</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC13/mean</td>
      <td width="280">1.3049810945273632</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC13/p99</td>
      <td width="280">2.429</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC14/mean</td>
      <td width="280">5634.411117948718</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC14/p99</td>
      <td width="280">36817.166</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC2/mean</td>
      <td width="280">74.67551744186046</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC2/p99</td>
      <td width="280">102.362</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC3/mean</td>
      <td width="280">1480.1337142857144</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC3/p99</td>
      <td width="280">2127.791</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC4/mean</td>
      <td width="280">67.06564595103578</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC4/p99</td>
      <td width="280">102.846</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC5/mean</td>
      <td width="280">1129.07784375</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC5/p99</td>
      <td width="280">2081.181</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC6/mean</td>
      <td width="280">4649.16550617284</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC6/p99</td>
      <td width="280">6196.591</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC7/mean</td>
      <td width="280">1.213135593220339</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC7/p99</td>
      <td width="280">7.629</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC8/mean</td>
      <td width="280">0.8206258823529412</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC8/p99</td>
      <td width="280">1.601</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC9/mean</td>
      <td width="280">6992.531227272728</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC9/p99</td>
      <td width="280">8856.578</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS1/mean</td>
      <td width="280">0.3707074491121698</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS1/p99</td>
      <td width="280">0.897</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS2/mean</td>
      <td width="280">2.318075140753573</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS2/p99</td>
      <td width="280">17.266</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS3/mean</td>
      <td width="280">1.2076029666522303</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS3/p99</td>
      <td width="280">7.759</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS4/mean</td>
      <td width="280">0.37804859307359306</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS4/p99</td>
      <td width="280">0.908</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS5/mean</td>
      <td width="280">0.33884112554112555</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS5/p99</td>
      <td width="280">0.875</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS6/mean</td>
      <td width="280">0.3433455627705628</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS6/p99</td>
      <td width="280">0.841</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS7/mean</td>
      <td width="280">0.44072326839826836</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS7/p99</td>
      <td width="280">1.033</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU1/mean</td>
      <td width="280">63.8815</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU1/p99</td>
      <td width="280">172.694</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU2/mean</td>
      <td width="280">0.9036157407407408</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU2/p99</td>
      <td width="280">1.65</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU3/mean</td>
      <td width="280">0.8751904378189632</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU3/p99</td>
      <td width="280">1.524</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU4/mean</td>
      <td width="280">1.3047549019607843</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU4/p99</td>
      <td width="280">4.536</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU5/mean</td>
      <td width="280">0.8653713831478538</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU5/p99</td>
      <td width="280">1.582</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU6/mean</td>
      <td width="280">1.2215591647331787</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU6/p99</td>
      <td width="280">2.123</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU7/mean</td>
      <td width="280">1.3106709317585303</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU7/p99</td>
      <td width="280">2.327</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU8/mean</td>
      <td width="280">0.8554088541666667</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU8/p99</td>
      <td width="280">1.491</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput</td>
      <td width="280">145.30554269875486</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput_cv</td>
      <td width="280">0.004358687698130126</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput_max</td>
      <td width="280">145.81972856738585</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput_min</td>
      <td width="280">144.5980820241686</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### 4C16G/x1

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
      <td width="500">4C16G/x1/IC1/mean</td>
      <td width="280">505.8620897959184</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC1/p99</td>
      <td width="280">970.668</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC10/mean</td>
      <td width="280">824.0501098901099</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC10/p99</td>
      <td width="280">1446.796</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC11/mean</td>
      <td width="280">44.30657611940298</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC11/p99</td>
      <td width="280">101.023</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC12/mean</td>
      <td width="280">386.6917356321839</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC12/p99</td>
      <td width="280">713.631</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC13/mean</td>
      <td width="280">2.2778159203980097</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC13/p99</td>
      <td width="280">16.07</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC14/mean</td>
      <td width="280">5615.196805128206</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC14/p99</td>
      <td width="280">40598.75</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC2/mean</td>
      <td width="280">70.08168992248062</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC2/p99</td>
      <td width="280">155.454</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC3/mean</td>
      <td width="280">1510.4181238095239</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC3/p99</td>
      <td width="280">2335.06</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC4/mean</td>
      <td width="280">62.6095065913371</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC4/p99</td>
      <td width="280">151.825</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC5/mean</td>
      <td width="280">1171.2186458333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC5/p99</td>
      <td width="280">2530.076</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC6/mean</td>
      <td width="280">4737.037530864198</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC6/p99</td>
      <td width="280">6531.281</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC7/mean</td>
      <td width="280">1.756276836158192</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC7/p99</td>
      <td width="280">11.252</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC8/mean</td>
      <td width="280">1.160190588235294</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC8/p99</td>
      <td width="280">10.99</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC9/mean</td>
      <td width="280">7031.132515151516</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC9/p99</td>
      <td width="280">9035.473</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS1/mean</td>
      <td width="280">0.6663652662274544</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS1/p99</td>
      <td width="280">11.976</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS2/mean</td>
      <td width="280">2.6159007452208662</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS2/p99</td>
      <td width="280">19.078</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS3/mean</td>
      <td width="280">1.5847700615617237</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS3/p99</td>
      <td width="280">15.42</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS4/mean</td>
      <td width="280">0.6921568289530374</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS4/p99</td>
      <td width="280">11.972</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS5/mean</td>
      <td width="280">0.6221118052563551</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS5/p99</td>
      <td width="280">11.892</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS6/mean</td>
      <td width="280">0.613973825937096</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS6/p99</td>
      <td width="280">11.648</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS7/mean</td>
      <td width="280">0.7080633347694959</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS7/p99</td>
      <td width="280">11.986</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU1/mean</td>
      <td width="280">61.18983333333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU1/p99</td>
      <td width="280">124.962</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU2/mean</td>
      <td width="280">1.0761881613756614</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU2/p99</td>
      <td width="280">8.753</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU3/mean</td>
      <td width="280">1.1200913242009132</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU3/p99</td>
      <td width="280">10.242</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU4/mean</td>
      <td width="280">1.739235294117647</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU4/p99</td>
      <td width="280">9.009</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU5/mean</td>
      <td width="280">1.099551987281399</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU5/p99</td>
      <td width="280">10.054</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU6/mean</td>
      <td width="280">1.5715282289249806</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU6/p99</td>
      <td width="280">13.18</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU7/mean</td>
      <td width="280">1.5494721128608924</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU7/p99</td>
      <td width="280">10.356</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU8/mean</td>
      <td width="280">1.1765703125</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU8/p99</td>
      <td width="280">13.395</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput</td>
      <td width="280">18.729566909519676</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput_cv</td>
      <td width="280">0.001737185312257492</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput_max</td>
      <td width="280">18.766985791424425</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput_min</td>
      <td width="280">18.707940421799602</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### 4C16G/x2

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
      <td width="500">4C16G/x2/IC1/mean</td>
      <td width="280">708.4799034013605</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC1/p99</td>
      <td width="280">1992.747</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC10/mean</td>
      <td width="280">1167.4551648351649</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC10/p99</td>
      <td width="280">2998.973</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC11/mean</td>
      <td width="280">71.51437412935324</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC11/p99</td>
      <td width="280">194.852</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC12/mean</td>
      <td width="280">567.26751954023</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC12/p99</td>
      <td width="280">1477.866</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC13/mean</td>
      <td width="280">6.644265671641792</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC13/p99</td>
      <td width="280">32.215</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC14/mean</td>
      <td width="280">8228.950307692308</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC14/p99</td>
      <td width="280">66692.855</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC2/mean</td>
      <td width="280">110.50175581395348</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC2/p99</td>
      <td width="280">280.739</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC3/mean</td>
      <td width="280">2092.656371428571</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC3/p99</td>
      <td width="280">4313.643</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC4/mean</td>
      <td width="280">99.6729604519774</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC4/p99</td>
      <td width="280">258.669</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC5/mean</td>
      <td width="280">1593.6806770833332</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC5/p99</td>
      <td width="280">4620.698</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC6/mean</td>
      <td width="280">6725.411950617284</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC6/p99</td>
      <td width="280">14786.755</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC7/mean</td>
      <td width="280">5.263245762711865</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC7/p99</td>
      <td width="280">22.673</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC8/mean</td>
      <td width="280">4.069380392156863</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC8/p99</td>
      <td width="280">21.903</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC9/mean</td>
      <td width="280">10051.270984848485</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC9/p99</td>
      <td width="280">19575.673</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS1/mean</td>
      <td width="280">4.004400975081256</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS1/p99</td>
      <td width="280">23.966</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS2/mean</td>
      <td width="280">6.719173997833153</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS2/p99</td>
      <td width="280">36.024</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS3/mean</td>
      <td width="280">5.356438678223185</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS3/p99</td>
      <td width="280">30.241</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS4/mean</td>
      <td width="280">3.9647870230653157</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS4/p99</td>
      <td width="280">23.964</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS5/mean</td>
      <td width="280">3.8494380254365166</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS5/p99</td>
      <td width="280">23.986</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS6/mean</td>
      <td width="280">3.917075123949127</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS6/p99</td>
      <td width="280">23.989</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS7/mean</td>
      <td width="280">4.032063052381979</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS7/p99</td>
      <td width="280">23.997</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU1/mean</td>
      <td width="280">97.4315</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU1/p99</td>
      <td width="280">217.455</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU2/mean</td>
      <td width="280">4.393965939153439</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU2/p99</td>
      <td width="280">23.994</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU3/mean</td>
      <td width="280">4.307878323932313</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU3/p99</td>
      <td width="280">23.992</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU4/mean</td>
      <td width="280">4.87713725490196</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU4/p99</td>
      <td width="280">25.466</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU5/mean</td>
      <td width="280">4.442709167991521</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU5/p99</td>
      <td width="280">24.901</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU6/mean</td>
      <td width="280">5.145748646558392</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU6/p99</td>
      <td width="280">25.003</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU7/mean</td>
      <td width="280">5.391848097112861</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU7/p99</td>
      <td width="280">27.275</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU8/mean</td>
      <td width="280">4.525057291666667</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU8/p99</td>
      <td width="280">24.29</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput</td>
      <td width="280">37.38236022352774</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput_cv</td>
      <td width="280">0.002386452442751947</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput_max</td>
      <td width="280">37.44306668601879</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput_min</td>
      <td width="280">37.27993281728243</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### 4C16G/x4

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
      <td width="500">4C16G/x4/IC1/mean</td>
      <td width="280">2769.9141034013605</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC1/p99</td>
      <td width="280">4811.992</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC10/mean</td>
      <td width="280">4597.087478021978</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC10/p99</td>
      <td width="280">7152.025</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC11/mean</td>
      <td width="280">231.21969154228856</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC11/p99</td>
      <td width="280">447.683</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC12/mean</td>
      <td width="280">2123.9990091954023</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC12/p99</td>
      <td width="280">2987.946</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC13/mean</td>
      <td width="280">19.412230845771145</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC13/p99</td>
      <td width="280">77.193</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC14/mean</td>
      <td width="280">33098.30145384615</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC14/p99</td>
      <td width="280">197331.981</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC2/mean</td>
      <td width="280">379.1675717054264</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC2/p99</td>
      <td width="280">600.11</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC3/mean</td>
      <td width="280">8146.682014285714</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC3/p99</td>
      <td width="280">11336.026</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC4/mean</td>
      <td width="280">318.54737664783426</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC4/p99</td>
      <td width="280">480.016</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC5/mean</td>
      <td width="280">6239.627871527778</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC5/p99</td>
      <td width="280">11003.973</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC6/mean</td>
      <td width="280">27298.417604938273</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC6/p99</td>
      <td width="280">33471.819</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC7/mean</td>
      <td width="280">17.70556779661017</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC7/p99</td>
      <td width="280">80.01</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC8/mean</td>
      <td width="280">15.831330980392156</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC8/p99</td>
      <td width="280">64.022</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC9/mean</td>
      <td width="280">42638.14257575758</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC9/p99</td>
      <td width="280">49151.99</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS1/mean</td>
      <td width="280">15.39687093287212</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS1/p99</td>
      <td width="280">72.032</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS2/mean</td>
      <td width="280">23.67644935682629</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS2/p99</td>
      <td width="280">100.025</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS3/mean</td>
      <td width="280">20.102234353042913</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS3/p99</td>
      <td width="280">83.994</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS4/mean</td>
      <td width="280">15.568144527443975</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS4/p99</td>
      <td width="280">72.195</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS5/mean</td>
      <td width="280">15.310265129371007</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS5/p99</td>
      <td width="280">68.097</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS6/mean</td>
      <td width="280">15.579412471581682</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS6/p99</td>
      <td width="280">72.081</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS7/mean</td>
      <td width="280">15.690514669264912</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS7/p99</td>
      <td width="280">71.989</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU1/mean</td>
      <td width="280">273.2373333333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU1/p99</td>
      <td width="280">638.094</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU2/mean</td>
      <td width="280">18.296570767195767</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU2/p99</td>
      <td width="280">80.309</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU3/mean</td>
      <td width="280">18.458493956486706</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU3/p99</td>
      <td width="280">87.518</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU4/mean</td>
      <td width="280">19.856529411764708</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU4/p99</td>
      <td width="280">50.453</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU5/mean</td>
      <td width="280">18.450921780604133</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU5/p99</td>
      <td width="280">84.994</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU6/mean</td>
      <td width="280">20.747683681361178</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU6/p99</td>
      <td width="280">85.194</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU7/mean</td>
      <td width="280">20.42322440944882</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU7/p99</td>
      <td width="280">84.449</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU8/mean</td>
      <td width="280">18.626557291666668</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU8/p99</td>
      <td width="280">85.502</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput</td>
      <td width="280">48.9286879232273</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput_cv</td>
      <td width="280">0.012681339939430075</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput_max</td>
      <td width="280">49.5000079007696</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput_min</td>
      <td width="280">48.26860546410162</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>

##### 4C16G/x8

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
      <td width="500">4C16G/x8/IC1/mean</td>
      <td width="280">2841.614579591837</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC1/p99</td>
      <td width="280">4671.914</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC10/mean</td>
      <td width="280">4765.01091025641</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC10/p99</td>
      <td width="280">7363.937</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC11/mean</td>
      <td width="280">245.55975323383086</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC11/p99</td>
      <td width="280">467.992</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC12/mean</td>
      <td width="280">2221.1097126436784</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC12/p99</td>
      <td width="280">3143.992</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC13/mean</td>
      <td width="280">20.239394029850747</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC13/p99</td>
      <td width="280">84.01</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC14/mean</td>
      <td width="280">34633.002174358975</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC14/p99</td>
      <td width="280">202271.907</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC2/mean</td>
      <td width="280">380.7513333333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC2/p99</td>
      <td width="280">548.011</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC3/mean</td>
      <td width="280">8539.264857142856</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC3/p99</td>
      <td width="280">11623.88</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC4/mean</td>
      <td width="280">324.5493370998117</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC4/p99</td>
      <td width="280">496.061</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC5/mean</td>
      <td width="280">6455.059989583333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC5/p99</td>
      <td width="280">10956.018</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC6/mean</td>
      <td width="280">28521.70351851852</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC6/p99</td>
      <td width="280">34564.327</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC7/mean</td>
      <td width="280">17.81677118644068</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC7/p99</td>
      <td width="280">79.946</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC8/mean</td>
      <td width="280">16.40432705882353</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC8/p99</td>
      <td width="280">75.928</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC9/mean</td>
      <td width="280">43563.41931818182</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC9/p99</td>
      <td width="280">48436.044</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS1/mean</td>
      <td width="280">15.749977801840823</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS1/p99</td>
      <td width="280">71.9</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS2/mean</td>
      <td width="280">24.690744233892797</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS2/p99</td>
      <td width="280">108.03</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS3/mean</td>
      <td width="280">20.629051759610178</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS3/p99</td>
      <td width="280">84.017</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS4/mean</td>
      <td width="280">15.903656778274621</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS4/p99</td>
      <td width="280">75.997</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS5/mean</td>
      <td width="280">15.655956920056713</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS5/p99</td>
      <td width="280">69.165</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS6/mean</td>
      <td width="280">15.829967281055731</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS6/p99</td>
      <td width="280">72.031</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS7/mean</td>
      <td width="280">16.117610208310612</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS7/p99</td>
      <td width="280">75.972</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU1/mean</td>
      <td width="280">421.2015</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU1/p99</td>
      <td width="280">1023.916</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU2/mean</td>
      <td width="280">19.49051388888889</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU2/p99</td>
      <td width="280">87.992</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU3/mean</td>
      <td width="280">19.07682460381413</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU3/p99</td>
      <td width="280">83.652</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU4/mean</td>
      <td width="280">22.963078431372548</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU4/p99</td>
      <td width="280">99.932</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU5/mean</td>
      <td width="280">19.13097721250662</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU5/p99</td>
      <td width="280">83.042</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU6/mean</td>
      <td width="280">21.68939211136891</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU6/p99</td>
      <td width="280">88.022</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU7/mean</td>
      <td width="280">21.724120078740157</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU7/p99</td>
      <td width="280">90.992</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU8/mean</td>
      <td width="280">21.1569609375</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU8/p99</td>
      <td width="280">100.011</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput</td>
      <td width="280">47.79716093492392</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput_cv</td>
      <td width="280">0.025356705403101216</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput_max</td>
      <td width="280">49.001091825340836</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput_min</td>
      <td width="280">46.57729196737895</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>
