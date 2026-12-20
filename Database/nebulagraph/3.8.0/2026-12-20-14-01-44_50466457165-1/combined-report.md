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
      <td width="220">nebulagraph</td>
      <td width="160">3.8.0</td>
      <td width="220">aarch64</td>
      <td width="240">passed</td>
      <td width="360">passed</td>
    </tr>
  </tbody>
</table>

## 测试环境

### nebulagraph 3.8.0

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
      <td width="600">3.8.0</td>
    </tr>
    <tr>
      <td width="180">实际软件版本</td>
      <td width="600">N/A</td>
      <td width="600">3.8.0</td>
    </tr>
    <tr>
      <td width="180">构建信息记录时间</td>
      <td width="600">N/A</td>
      <td width="600">2026-12-19T08:58:17Z</td>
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
      <td width="600">2026-12-19T08:40:53Z</td>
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
      <td width="600">available: 4 nodes (0-3)<br>node 0 cpus: 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95<br>node 0 size: 381404 MB<br>node 0 free: 285020 MB<br>node 1 cpus: 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191<br>node 1 size: 387058 MB<br>node 1 free: 237772 MB<br>node 2 cpus: 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287<br>node 2 size: 387001 MB<br>node 2 free: 215266 MB<br>node 3 cpus: 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359 360 361 362 363 364 365 366 367 368 369 370 371 372 373 374 375 376 377 378 379 380 381 382 383<br>node 3 size: 386014 MB<br>node 3 free: 289517 MB<br>node distances:<br>node   0   1   2   3 <br>  0:  10  15  20  20 <br>  1:  15  10  20  20 <br>  2:  20  20  10  15 <br>  3:  20  20  15  10</td>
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
      <td width="500">nebula_connector</td>
      <td width="880">1.0.0</td>
    </tr>
  </tbody>
</table>

## 单架构指标

### aarch64

#### nebulagraph 3.8.0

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
      <td width="280">2490.709360544218</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC1/p99</td>
      <td width="280">3215.275</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC10/mean</td>
      <td width="280">1949.6957967032968</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC10/p99</td>
      <td width="280">2863.9</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC11/mean</td>
      <td width="280">98.08695124378109</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC11/p99</td>
      <td width="280">298.017</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC12/mean</td>
      <td width="280">372.95528735632183</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC12/p99</td>
      <td width="280">692.242</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC13/mean</td>
      <td width="280">10.14510646766169</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC13/p99</td>
      <td width="280">61.849</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC14/mean</td>
      <td width="280">1756.7538974358974</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC14/p99</td>
      <td width="280">6354.917</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC2/mean</td>
      <td width="280">123.59635852713178</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC2/p99</td>
      <td width="280">257.236</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC3/mean</td>
      <td width="280">690.1201</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC3/p99</td>
      <td width="280">1334.706</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC4/mean</td>
      <td width="280">167.56948964218455</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC4/p99</td>
      <td width="280">371.949</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC5/mean</td>
      <td width="280">1624.3822083333332</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC5/p99</td>
      <td width="280">3369.678</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC6/mean</td>
      <td width="280">306.3172592592593</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC6/p99</td>
      <td width="280">651.499</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC7/mean</td>
      <td width="280">9.36816384180791</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC7/p99</td>
      <td width="280">87.743</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC8/mean</td>
      <td width="280">8.059286274509804</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC8/p99</td>
      <td width="280">72.148</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC9/mean</td>
      <td width="280">11635.325651515152</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC9/p99</td>
      <td width="280">13802.584</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS1/mean</td>
      <td width="280">1.3286241273996509</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS1/p99</td>
      <td width="280">18.915</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS2/mean</td>
      <td width="280">73.81555082897033</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS2/p99</td>
      <td width="280">660.507</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS3/mean</td>
      <td width="280">4.802405977312391</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS3/p99</td>
      <td width="280">32.845</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS4/mean</td>
      <td width="280">1.4649310982910635</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS4/p99</td>
      <td width="280">19.198</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS5/mean</td>
      <td width="280">1.836320779362142</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS5/p99</td>
      <td width="280">25.21</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS6/mean</td>
      <td width="280">3.772951561989768</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS6/p99</td>
      <td width="280">42.397</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS7/mean</td>
      <td width="280">3.9277491019919455</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS7/p99</td>
      <td width="280">26.126</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU1/mean</td>
      <td width="280">6.262666666666667</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU1/p99</td>
      <td width="280">7.15</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU2/mean</td>
      <td width="280">2.269597222222222</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU2/p99</td>
      <td width="280">22.933</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU3/mean</td>
      <td width="280">2.70922455009401</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU3/p99</td>
      <td width="280">25.623</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU4/mean</td>
      <td width="280">8.385078431372548</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU4/p99</td>
      <td width="280">49.711</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU5/mean</td>
      <td width="280">2.4417721250662425</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU5/p99</td>
      <td width="280">24.922</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU6/mean</td>
      <td width="280">7.221211910286156</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU6/p99</td>
      <td width="280">69.254</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU7/mean</td>
      <td width="280">7.855415026246719</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU7/p99</td>
      <td width="280">87.529</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU8/mean</td>
      <td width="280">3.1665989583333336</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU8/p99</td>
      <td width="280">23.955</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput</td>
      <td width="280">18.60407180516984</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput_cv</td>
      <td width="280">0.0050931697004526835</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput_max</td>
      <td width="280">18.69159346649493</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput_min</td>
      <td width="280">18.503449460441907</td>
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
      <td width="280">2874.0043496598637</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC1/p99</td>
      <td width="280">3984.548</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC10/mean</td>
      <td width="280">2266.224998168498</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC10/p99</td>
      <td width="280">3296.792</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC11/mean</td>
      <td width="280">136.9389631840796</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC11/p99</td>
      <td width="280">476.42</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC12/mean</td>
      <td width="280">461.96075862068966</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC12/p99</td>
      <td width="280">943.106</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC13/mean</td>
      <td width="280">22.938854726368156</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC13/p99</td>
      <td width="280">247.929</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC14/mean</td>
      <td width="280">2136.979787179487</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC14/p99</td>
      <td width="280">7455.589</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC2/mean</td>
      <td width="280">153.0864612403101</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC2/p99</td>
      <td width="280">436.478</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC3/mean</td>
      <td width="280">893.9707285714286</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC3/p99</td>
      <td width="280">1942.386</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC4/mean</td>
      <td width="280">208.68426553672316</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC4/p99</td>
      <td width="280">592.68</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC5/mean</td>
      <td width="280">1953.3123506944446</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC5/p99</td>
      <td width="280">4348.431</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC6/mean</td>
      <td width="280">417.2</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC6/p99</td>
      <td width="280">1049.375</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC7/mean</td>
      <td width="280">23.94948305084746</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC7/p99</td>
      <td width="280">231.572</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC8/mean</td>
      <td width="280">20.891294901960784</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC8/p99</td>
      <td width="280">259.356</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC9/mean</td>
      <td width="280">13408.397469696969</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC9/p99</td>
      <td width="280">16848.34</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS1/mean</td>
      <td width="280">3.17670243796256</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS1/p99</td>
      <td width="280">32.549</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS2/mean</td>
      <td width="280">103.48810165433174</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS2/p99</td>
      <td width="280">858.065</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS3/mean</td>
      <td width="280">7.181774814976055</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS3/p99</td>
      <td width="280">60.574</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS4/mean</td>
      <td width="280">3.0882448559670785</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS4/p99</td>
      <td width="280">36.935</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS5/mean</td>
      <td width="280">3.698736950400693</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS5/p99</td>
      <td width="280">43.973</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS6/mean</td>
      <td width="280">6.549133311674247</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS6/p99</td>
      <td width="280">74.177</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS7/mean</td>
      <td width="280">5.672324344812648</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS7/p99</td>
      <td width="280">54.349</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU1/mean</td>
      <td width="280">12.509166666666665</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU1/p99</td>
      <td width="280">45.721</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU2/mean</td>
      <td width="280">4.414726521164021</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU2/p99</td>
      <td width="280">26.824</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU3/mean</td>
      <td width="280">4.8314141821112</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU3/p99</td>
      <td width="280">29.048</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU4/mean</td>
      <td width="280">13.177578431372549</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU4/p99</td>
      <td width="280">61.603</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU5/mean</td>
      <td width="280">4.835475463698993</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU5/p99</td>
      <td width="280">28.943</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU6/mean</td>
      <td width="280">15.72575947409126</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU6/p99</td>
      <td width="280">89.051</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU7/mean</td>
      <td width="280">16.033458989501312</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU7/p99</td>
      <td width="280">95.993</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU8/mean</td>
      <td width="280">5.371942708333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU8/p99</td>
      <td width="280">29.955</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput</td>
      <td width="280">37.26889018696776</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput_cv</td>
      <td width="280">0.0021941825537660285</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput_max</td>
      <td width="280">37.32167936880419</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput_min</td>
      <td width="280">37.17469378024072</td>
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
      <td width="280">5938.048718367347</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC1/p99</td>
      <td width="280">7550.76</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC10/mean</td>
      <td width="280">4917.748183150184</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC10/p99</td>
      <td width="280">6828.785</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC11/mean</td>
      <td width="280">447.91287263681596</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC11/p99</td>
      <td width="280">1349.377</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC12/mean</td>
      <td width="280">1344.2783310344828</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC12/p99</td>
      <td width="280">2439.988</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC13/mean</td>
      <td width="280">74.24494925373135</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC13/p99</td>
      <td width="280">614.722</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC14/mean</td>
      <td width="280">5316.706474358974</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC14/p99</td>
      <td width="280">15024.803</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC2/mean</td>
      <td width="280">333.06181782945737</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC2/p99</td>
      <td width="280">945.259</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC3/mean</td>
      <td width="280">2236.88430952381</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC3/p99</td>
      <td width="280">3870.463</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC4/mean</td>
      <td width="280">570.6343050847457</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC4/p99</td>
      <td width="280">1271.646</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC5/mean</td>
      <td width="280">3824.1645243055555</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC5/p99</td>
      <td width="280">7711.832</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC6/mean</td>
      <td width="280">1215.6516666666666</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC6/p99</td>
      <td width="280">2203.095</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC7/mean</td>
      <td width="280">101.57643220338983</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC7/p99</td>
      <td width="280">874.904</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC8/mean</td>
      <td width="280">110.85204470588235</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC8/p99</td>
      <td width="280">886.397</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC9/mean</td>
      <td width="280">24682.16465151515</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC9/p99</td>
      <td width="280">29832.799</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS1/mean</td>
      <td width="280">40.36973036988968</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS1/p99</td>
      <td width="280">486.357</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS2/mean</td>
      <td width="280">563.83169024443</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS2/p99</td>
      <td width="280">2719.349</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS3/mean</td>
      <td width="280">70.76618981181052</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS3/p99</td>
      <td width="280">649.564</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS4/mean</td>
      <td width="280">44.539990660295395</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS4/p99</td>
      <td width="280">519.559</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS5/mean</td>
      <td width="280">55.22583927019982</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS5/p99</td>
      <td width="280">607.146</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS6/mean</td>
      <td width="280">104.92225695047784</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS6/p99</td>
      <td width="280">847.177</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS7/mean</td>
      <td width="280">69.12307678105995</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS7/p99</td>
      <td width="280">698.783</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU1/mean</td>
      <td width="280">148.59733333333335</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU1/p99</td>
      <td width="280">200.373</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU2/mean</td>
      <td width="280">12.124496362433861</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU2/p99</td>
      <td width="280">36.497</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU3/mean</td>
      <td width="280">11.614153908138599</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU3/p99</td>
      <td width="280">35.436</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU4/mean</td>
      <td width="280">34.69237254901961</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU4/p99</td>
      <td width="280">76.978</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU5/mean</td>
      <td width="280">11.755782511923687</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU5/p99</td>
      <td width="280">34.227</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU6/mean</td>
      <td width="280">49.132375096674394</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU6/p99</td>
      <td width="280">115.987</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU7/mean</td>
      <td width="280">54.235962598425196</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU7/p99</td>
      <td width="280">143.589</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU8/mean</td>
      <td width="280">11.6991953125</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU8/p99</td>
      <td width="280">32.306</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput</td>
      <td width="280">63.677782388599994</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput_cv</td>
      <td width="280">0.004040285729558212</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput_max</td>
      <td width="280">63.85549085380831</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput_min</td>
      <td width="280">63.38275846788558</td>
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
      <td width="280">5986.350662585034</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC1/p99</td>
      <td width="280">7752.231</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC10/mean</td>
      <td width="280">4957.6307710622705</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC10/p99</td>
      <td width="280">6614.044</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC11/mean</td>
      <td width="280">450.43305273631836</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC11/p99</td>
      <td width="280">1341.037</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC12/mean</td>
      <td width="280">1383.8372</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC12/p99</td>
      <td width="280">2500.919</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC13/mean</td>
      <td width="280">80.19342388059701</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC13/p99</td>
      <td width="280">715.254</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC14/mean</td>
      <td width="280">5360.981946153846</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC14/p99</td>
      <td width="280">15686.564</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC2/mean</td>
      <td width="280">342.6543643410852</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC2/p99</td>
      <td width="280">1176.257</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC3/mean</td>
      <td width="280">2233.519661904762</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC3/p99</td>
      <td width="280">3982.154</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC4/mean</td>
      <td width="280">569.0430225988702</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC4/p99</td>
      <td width="280">1369.352</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC5/mean</td>
      <td width="280">3799.1405416666666</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC5/p99</td>
      <td width="280">7940.062</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC6/mean</td>
      <td width="280">1171.6122098765431</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC6/p99</td>
      <td width="280">2183.957</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC7/mean</td>
      <td width="280">99.49785875706215</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC7/p99</td>
      <td width="280">838.085</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC8/mean</td>
      <td width="280">103.38512549019607</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC8/p99</td>
      <td width="280">806.603</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC9/mean</td>
      <td width="280">24841.781818181815</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC9/p99</td>
      <td width="280">29876.184</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS1/mean</td>
      <td width="280">41.93220398492191</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS1/p99</td>
      <td width="280">489.935</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS2/mean</td>
      <td width="280">572.0131557350564</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS2/p99</td>
      <td width="280">2808.04</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS3/mean</td>
      <td width="280">72.1137872913301</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS3/p99</td>
      <td width="280">638.756</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS4/mean</td>
      <td width="280">44.701237982067624</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS4/p99</td>
      <td width="280">503.559</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS5/mean</td>
      <td width="280">55.7246681430269</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS5/p99</td>
      <td width="280">591.513</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS6/mean</td>
      <td width="280">107.14692600194448</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS6/p99</td>
      <td width="280">819.467</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS7/mean</td>
      <td width="280">72.94198876525871</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS7/p99</td>
      <td width="280">735.997</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU1/mean</td>
      <td width="280">132.89466666666667</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU1/p99</td>
      <td width="280">151.592</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU2/mean</td>
      <td width="280">12.240498015873015</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU2/p99</td>
      <td width="280">37.867</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU3/mean</td>
      <td width="280">11.859999194198227</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU3/p99</td>
      <td width="280">34.318</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU4/mean</td>
      <td width="280">33.34128431372549</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU4/p99</td>
      <td width="280">78.109</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU5/mean</td>
      <td width="280">11.673478855325914</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU5/p99</td>
      <td width="280">35.007</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU6/mean</td>
      <td width="280">46.058458623356536</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU6/p99</td>
      <td width="280">115.641</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU7/mean</td>
      <td width="280">54.11237631233596</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU7/p99</td>
      <td width="280">158.819</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU8/mean</td>
      <td width="280">11.583791666666666</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU8/p99</td>
      <td width="280">37.714</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput</td>
      <td width="280">63.81574826884708</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput_cv</td>
      <td width="280">0.007046429724426858</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput_max</td>
      <td width="280">64.29319847162299</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput_min</td>
      <td width="280">63.40028338232575</td>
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
      <td width="280">29489.520541496597</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC1/p99</td>
      <td width="280">38461.338</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC10/mean</td>
      <td width="280">22958.08163003663</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC10/p99</td>
      <td width="280">31395.488</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC11/mean</td>
      <td width="280">1479.4663601990048</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC11/p99</td>
      <td width="280">5386.21</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC12/mean</td>
      <td width="280">5512.997009195402</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC12/p99</td>
      <td width="280">10328.852</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC13/mean</td>
      <td width="280">162.45955223880597</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC13/p99</td>
      <td width="280">2207.12</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC14/mean</td>
      <td width="280">23702.72344871795</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC14/p99</td>
      <td width="280">73350.805</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC2/mean</td>
      <td width="280">1351.4787674418603</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC2/p99</td>
      <td width="280">2957.677</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC3/mean</td>
      <td width="280">9075.743733333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC3/p99</td>
      <td width="280">17443.961</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC4/mean</td>
      <td width="280">2142.042890772128</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC4/p99</td>
      <td width="280">5593.606</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC5/mean</td>
      <td width="280">18268.509788194446</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC5/p99</td>
      <td width="280">40823.775</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC6/mean</td>
      <td width="280">4502.439641975308</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC6/p99</td>
      <td width="280">8630.826</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC7/mean</td>
      <td width="280">239.8841723163842</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC7/p99</td>
      <td width="280">3305.333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC8/mean</td>
      <td width="280">254.2369231372549</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC8/p99</td>
      <td width="280">2834.137</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC9/mean</td>
      <td width="280">131074.3218181818</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC9/p99</td>
      <td width="280">159877.488</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS1/mean</td>
      <td width="280">115.11903121261555</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS1/p99</td>
      <td width="280">2096.529</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS2/mean</td>
      <td width="280">1883.646574333877</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS2/p99</td>
      <td width="280">11379.459</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS3/mean</td>
      <td width="280">179.52839891245242</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS3/p99</td>
      <td width="280">2351.011</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS4/mean</td>
      <td width="280">127.46510774081322</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS4/p99</td>
      <td width="280">2111.991</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS5/mean</td>
      <td width="280">93.12559839095456</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS5/p99</td>
      <td width="280">1722.672</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS6/mean</td>
      <td width="280">157.77685192433137</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS6/p99</td>
      <td width="280">2414.572</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS7/mean</td>
      <td width="280">110.30388562731028</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS7/p99</td>
      <td width="280">1919.571</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU1/mean</td>
      <td width="280">136.21383333333335</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU1/p99</td>
      <td width="280">214.567</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU2/mean</td>
      <td width="280">15.810931547619047</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU2/p99</td>
      <td width="280">83.781</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU3/mean</td>
      <td width="280">17.486649207628254</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU3/p99</td>
      <td width="280">65.498</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU4/mean</td>
      <td width="280">31.588137254901962</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU4/p99</td>
      <td width="280">135.349</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU5/mean</td>
      <td width="280">20.470818335983044</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU5/p99</td>
      <td width="280">68.692</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU6/mean</td>
      <td width="280">54.51538592420727</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU6/p99</td>
      <td width="280">156.794</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU7/mean</td>
      <td width="280">56.34692290026247</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU7/p99</td>
      <td width="280">176.783</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU8/mean</td>
      <td width="280">13.530669270833334</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU8/p99</td>
      <td width="280">77.039</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput</td>
      <td width="280">15.976889363519263</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput_cv</td>
      <td width="280">0.004465868176605488</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput_max</td>
      <td width="280">16.040211219562984</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput_min</td>
      <td width="280">15.899581127806993</td>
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
      <td width="280">29803.19747755102</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC1/p99</td>
      <td width="280">37993.545</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC10/mean</td>
      <td width="280">23259.42814102564</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC10/p99</td>
      <td width="280">30279.553</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC11/mean</td>
      <td width="280">1501.6315343283582</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC11/p99</td>
      <td width="280">5692.562</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC12/mean</td>
      <td width="280">5680.050041379311</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC12/p99</td>
      <td width="280">10912.694</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC13/mean</td>
      <td width="280">166.9319383084577</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC13/p99</td>
      <td width="280">2004.523</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC14/mean</td>
      <td width="280">24087.858448717947</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC14/p99</td>
      <td width="280">72048.422</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC2/mean</td>
      <td width="280">1370.9467519379846</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC2/p99</td>
      <td width="280">2967.296</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC3/mean</td>
      <td width="280">9496.034528571428</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC3/p99</td>
      <td width="280">21298.006</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC4/mean</td>
      <td width="280">2184.697527306968</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC4/p99</td>
      <td width="280">5646.261</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC5/mean</td>
      <td width="280">18093.97621875</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC5/p99</td>
      <td width="280">38342.539</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC6/mean</td>
      <td width="280">4615.832950617283</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC6/p99</td>
      <td width="280">8629.457</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC7/mean</td>
      <td width="280">230.53523163841808</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC7/p99</td>
      <td width="280">2818.819</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC8/mean</td>
      <td width="280">274.6300909803922</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC8/p99</td>
      <td width="280">3291.039</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC9/mean</td>
      <td width="280">129831.69342424242</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC9/p99</td>
      <td width="280">158599.518</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS1/mean</td>
      <td width="280">115.9101405048207</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS1/p99</td>
      <td width="280">2044.334</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS2/mean</td>
      <td width="280">1904.2682086447837</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS2/p99</td>
      <td width="280">11158.623</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS3/mean</td>
      <td width="280">182.50978203878236</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS3/p99</td>
      <td width="280">2532.027</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS4/mean</td>
      <td width="280">136.7712796564097</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS4/p99</td>
      <td width="280">2212.933</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS5/mean</td>
      <td width="280">113.66209666195499</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS5/p99</td>
      <td width="280">2010.488</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS6/mean</td>
      <td width="280">170.6712184407959</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS6/p99</td>
      <td width="280">2611.533</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS7/mean</td>
      <td width="280">115.15706719582472</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS7/p99</td>
      <td width="280">1931.245</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU1/mean</td>
      <td width="280">119.446</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU1/p99</td>
      <td width="280">159.207</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU2/mean</td>
      <td width="280">12.839099867724869</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU2/p99</td>
      <td width="280">61.647</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU3/mean</td>
      <td width="280">15.686223744292239</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU3/p99</td>
      <td width="280">64.514</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU4/mean</td>
      <td width="280">30.874470588235294</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU4/p99</td>
      <td width="280">94.549</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU5/mean</td>
      <td width="280">15.897209114997349</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU5/p99</td>
      <td width="280">69.831</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU6/mean</td>
      <td width="280">50.69480665119876</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU6/p99</td>
      <td width="280">187.006</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU7/mean</td>
      <td width="280">55.14275</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU7/p99</td>
      <td width="280">173.802</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU8/mean</td>
      <td width="280">13.764859375</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU8/p99</td>
      <td width="280">107.137</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput</td>
      <td width="280">16.105672455233467</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput_cv</td>
      <td width="280">0.00645467170880587</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput_max</td>
      <td width="280">16.188981427331157</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput_min</td>
      <td width="280">15.989173239669354</td>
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
      <td width="280">29732.830704761906</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC1/p99</td>
      <td width="280">36619.663</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC10/mean</td>
      <td width="280">23180.94862087912</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC10/p99</td>
      <td width="280">31262.766</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC11/mean</td>
      <td width="280">1503.4237124378108</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC11/p99</td>
      <td width="280">5792.867</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC12/mean</td>
      <td width="280">5766.523128735633</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC12/p99</td>
      <td width="280">10428.703</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC13/mean</td>
      <td width="280">175.86885472636814</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC13/p99</td>
      <td width="280">2016.881</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC14/mean</td>
      <td width="280">24059.18612820513</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC14/p99</td>
      <td width="280">75773.701</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC2/mean</td>
      <td width="280">1446.7147248062017</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC2/p99</td>
      <td width="280">3881.664</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC3/mean</td>
      <td width="280">9467.872947619047</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC3/p99</td>
      <td width="280">20872.423</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC4/mean</td>
      <td width="280">2200.449288135593</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC4/p99</td>
      <td width="280">5199.679</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC5/mean</td>
      <td width="280">18004.289892361114</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC5/p99</td>
      <td width="280">39774.317</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC6/mean</td>
      <td width="280">4789.736074074073</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC6/p99</td>
      <td width="280">9228.916</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC7/mean</td>
      <td width="280">250.12904237288134</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC7/p99</td>
      <td width="280">2658.094</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC8/mean</td>
      <td width="280">244.99516</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC8/p99</td>
      <td width="280">2782.383</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC9/mean</td>
      <td width="280">129516.2418030303</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC9/p99</td>
      <td width="280">158537.177</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS1/mean</td>
      <td width="280">116.23669100096764</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS1/p99</td>
      <td width="280">2004.253</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS2/mean</td>
      <td width="280">1926.7773967315343</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS2/p99</td>
      <td width="280">11018.395</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS3/mean</td>
      <td width="280">192.06728308784002</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS3/p99</td>
      <td width="280">2458.584</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS4/mean</td>
      <td width="280">134.3292336408496</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS4/p99</td>
      <td width="280">2208.133</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS5/mean</td>
      <td width="280">104.24972420081528</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS5/p99</td>
      <td width="280">1811.914</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS6/mean</td>
      <td width="280">171.03456018021882</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS6/p99</td>
      <td width="280">2659.833</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS7/mean</td>
      <td width="280">123.53319289775774</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS7/p99</td>
      <td width="280">2190.4</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU1/mean</td>
      <td width="280">135.976</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU1/p99</td>
      <td width="280">251.416</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU2/mean</td>
      <td width="280">13.417752645502645</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU2/p99</td>
      <td width="280">69.814</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU3/mean</td>
      <td width="280">15.963528874563524</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU3/p99</td>
      <td width="280">69.947</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU4/mean</td>
      <td width="280">28.20763725490196</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU4/p99</td>
      <td width="280">73.055</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU5/mean</td>
      <td width="280">16.11877859035506</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU5/p99</td>
      <td width="280">60.256</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU6/mean</td>
      <td width="280">50.01401856148492</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU6/p99</td>
      <td width="280">181.87</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU7/mean</td>
      <td width="280">57.34395702099737</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU7/p99</td>
      <td width="280">212.839</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU8/mean</td>
      <td width="280">10.390989583333335</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU8/p99</td>
      <td width="280">40.862</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput</td>
      <td width="280">16.17536707903201</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput_cv</td>
      <td width="280">0.008794753106092557</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput_max</td>
      <td width="280">16.339629643978824</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput_min</td>
      <td width="280">16.092342338097716</td>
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
      <td width="280">29476.966794557826</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC1/p99</td>
      <td width="280">37748.954</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC10/mean</td>
      <td width="280">23361.74174908425</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC10/p99</td>
      <td width="280">30978.569</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC11/mean</td>
      <td width="280">1538.3314119402985</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC11/p99</td>
      <td width="280">5299.763</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC12/mean</td>
      <td width="280">5878.249889655172</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC12/p99</td>
      <td width="280">10852.631</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC13/mean</td>
      <td width="280">171.9094119402985</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC13/p99</td>
      <td width="280">2632.04</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC14/mean</td>
      <td width="280">24306.966397435895</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC14/p99</td>
      <td width="280">71938.837</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC2/mean</td>
      <td width="280">1419.9942286821706</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC2/p99</td>
      <td width="280">3755.05</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC3/mean</td>
      <td width="280">9487.878533333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC3/p99</td>
      <td width="280">18923.149</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC4/mean</td>
      <td width="280">2280.793096045198</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC4/p99</td>
      <td width="280">5501.632</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC5/mean</td>
      <td width="280">18168.57976041667</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC5/p99</td>
      <td width="280">38524.55</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC6/mean</td>
      <td width="280">4876.759086419753</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC6/p99</td>
      <td width="280">8314.706</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC7/mean</td>
      <td width="280">261.67941525423726</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC7/p99</td>
      <td width="280">2739.675</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC8/mean</td>
      <td width="280">267.3784250980392</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC8/p99</td>
      <td width="280">2807.251</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC9/mean</td>
      <td width="280">128961.67762121212</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC9/p99</td>
      <td width="280">162609.367</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS1/mean</td>
      <td width="280">118.58011322990735</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS1/p99</td>
      <td width="280">2159.95</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS2/mean</td>
      <td width="280">1958.0319995689656</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS2/p99</td>
      <td width="280">11556.213</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS3/mean</td>
      <td width="280">189.1538494612069</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS3/p99</td>
      <td width="280">2436.108</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS4/mean</td>
      <td width="280">132.06659538195942</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS4/p99</td>
      <td width="280">2129.818</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS5/mean</td>
      <td width="280">106.28986554440488</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS5/p99</td>
      <td width="280">1981.438</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS6/mean</td>
      <td width="280">179.62692305201813</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS6/p99</td>
      <td width="280">2623.686</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS7/mean</td>
      <td width="280">114.60318609671847</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS7/p99</td>
      <td width="280">2052.244</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU1/mean</td>
      <td width="280">162.71383333333335</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU1/p99</td>
      <td width="280">343.224</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU2/mean</td>
      <td width="280">11.96449933862434</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU2/p99</td>
      <td width="280">64.62</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU3/mean</td>
      <td width="280">11.373844211657266</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU3/p99</td>
      <td width="280">54.505</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU4/mean</td>
      <td width="280">32.30845098039216</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU4/p99</td>
      <td width="280">108.541</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU5/mean</td>
      <td width="280">14.223698463169052</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU5/p99</td>
      <td width="280">54.38</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU6/mean</td>
      <td width="280">46.197313225058004</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU6/p99</td>
      <td width="280">163.802</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU7/mean</td>
      <td width="280">61.29153674540682</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU7/p99</td>
      <td width="280">211.755</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU8/mean</td>
      <td width="280">10.3210703125</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU8/p99</td>
      <td width="280">39.857</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput</td>
      <td width="280">16.06937781365535</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput_cv</td>
      <td width="280">0.007020967312441173</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput_max</td>
      <td width="280">16.189807916888746</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput_min</td>
      <td width="280">15.966135138200986</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>
