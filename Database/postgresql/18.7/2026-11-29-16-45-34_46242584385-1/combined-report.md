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
      <td width="220">postgresql</td>
      <td width="160">18.7</td>
      <td width="220">aarch64</td>
      <td width="240">passed</td>
      <td width="360">passed</td>
    </tr>
  </tbody>
</table>

## 测试环境

### postgresql 18.7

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
      <td width="600">18.7</td>
    </tr>
    <tr>
      <td width="180">实际软件版本</td>
      <td width="600">N/A</td>
      <td width="600">18.7</td>
    </tr>
    <tr>
      <td width="180">构建信息记录时间</td>
      <td width="600">N/A</td>
      <td width="600">2026-11-29T08:28:19Z</td>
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
      <td width="600">2026-11-29T08:26:44Z</td>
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
      <td width="600">available: 4 nodes (0-3)<br>node 0 cpus: 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95<br>node 0 size: 381404 MB<br>node 0 free: 236231 MB<br>node 1 cpus: 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191<br>node 1 size: 387001 MB<br>node 1 free: 191006 MB<br>node 2 cpus: 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287<br>node 2 size: 387058 MB<br>node 2 free: 6902 MB<br>node 3 cpus: 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359 360 361 362 363 364 365 366 367 368 369 370 371 372 373 374 375 376 377 378 379 380 381 382 383<br>node 3 size: 386014 MB<br>node 3 free: 204200 MB<br>node distances:<br>node   0   1   2   3 <br>  0:  10  15  20  20 <br>  1:  15  10  20  20 <br>  2:  20  20  10  15 <br>  3:  20  20  15  10</td>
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
      <td width="500">pgbench</td>
      <td width="880">18.7 (441dfae4)</td>
    </tr>
  </tbody>
</table>

## 单架构指标

### aarch64

#### postgresql 18.7

##### read_only

<table width="1380">
  <thead>
    <tr>
      <th width="180">客户端并发数</th>
      <th width="400">TPS（transactions/s）</th>
      <th width="400">latency average（ms）</th>
      <th width="400">initial connection time（ms）</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">1</td>
      <td width="400">32517.29364</td>
      <td width="400">0.031</td>
      <td width="400">2.581</td>
    </tr>
    <tr>
      <td width="180">32</td>
      <td width="400">300146.129157</td>
      <td width="400">0.107</td>
      <td width="400">6.343</td>
    </tr>
    <tr>
      <td width="180">128</td>
      <td width="400">165471.186446</td>
      <td width="400">0.774</td>
      <td width="400">105.964</td>
    </tr>
    <tr>
      <td width="180">256</td>
      <td width="400">152033.515033</td>
      <td width="400">1.684</td>
      <td width="400">136.724</td>
    </tr>
  </tbody>
</table>

> TPS 越大越好；latency average 与 initial connection time 越小越好。

##### read_write

<table width="1380">
  <thead>
    <tr>
      <th width="180">客户端并发数</th>
      <th width="400">TPS（transactions/s）</th>
      <th width="400">latency average（ms）</th>
      <th width="400">initial connection time（ms）</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">1</td>
      <td width="400">3815.229393</td>
      <td width="400">0.262</td>
      <td width="400">2.548</td>
    </tr>
    <tr>
      <td width="180">32</td>
      <td width="400">36103.444133</td>
      <td width="400">0.886</td>
      <td width="400">6.059</td>
    </tr>
    <tr>
      <td width="180">128</td>
      <td width="400">16832.519612</td>
      <td width="400">7.604</td>
      <td width="400">101.908</td>
    </tr>
    <tr>
      <td width="180">256</td>
      <td width="400">15044.491308</td>
      <td width="400">17.016</td>
      <td width="400">174.423</td>
    </tr>
  </tbody>
</table>

> TPS 越大越好；latency average 与 initial connection time 越小越好。

##### write_only

<table width="1380">
  <thead>
    <tr>
      <th width="180">客户端并发数</th>
      <th width="400">TPS（transactions/s）</th>
      <th width="400">latency average（ms）</th>
      <th width="400">initial connection time（ms）</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="180">1</td>
      <td width="400">5527.081032</td>
      <td width="400">0.181</td>
      <td width="400">2.62</td>
    </tr>
    <tr>
      <td width="180">32</td>
      <td width="400">56426.736765</td>
      <td width="400">0.567</td>
      <td width="400">6.013</td>
    </tr>
    <tr>
      <td width="180">128</td>
      <td width="400">28197.813234</td>
      <td width="400">4.539</td>
      <td width="400">95.432</td>
    </tr>
    <tr>
      <td width="180">256</td>
      <td width="400">27450.478626</td>
      <td width="400">9.326</td>
      <td width="400">164.329</td>
    </tr>
  </tbody>
</table>

> TPS 越大越好；latency average 与 initial connection time 越小越好。
