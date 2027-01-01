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
      <td width="220">x86_64</td>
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
      <td width="600">3.8.0</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">实际软件版本</td>
      <td width="600">3.8.0</td>
      <td width="600">N/A</td>
    </tr>
    <tr>
      <td width="180">构建信息记录时间</td>
      <td width="600">2027-01-01T09:11:57Z</td>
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
      <td width="600">2027-01-01T08:53:19Z</td>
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
      <td width="600">available: 8 nodes (0-7)<br>node 0 cpus: 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215<br>node 0 size: 192562 MB<br>node 0 free: 133050 MB<br>node 1 cpus: 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239<br>node 1 size: 193523 MB<br>node 1 free: 156279 MB<br>node 2 cpus: 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256 257 258 259 260 261 262 263<br>node 2 size: 193523 MB<br>node 2 free: 150777 MB<br>node 3 cpus: 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 264 265 266 267 268 269 270 271 272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287<br>node 3 size: 193523 MB<br>node 3 free: 154888 MB<br>node 4 cpus: 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 288 289 290 291 292 293 294 295 296 297 298 299 300 301 302 303 304 305 306 307 308 309 310 311<br>node 4 size: 193523 MB<br>node 4 free: 152703 MB<br>node 5 cpus: 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 312 313 314 315 316 317 318 319 320 321 322 323 324 325 326 327 328 329 330 331 332 333 334 335<br>node 5 size: 193523 MB<br>node 5 free: 135925 MB<br>node 6 cpus: 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 336 337 338 339 340 341 342 343 344 345 346 347 348 349 350 351 352 353 354 355 356 357 358 359<br>node 6 size: 193523 MB<br>node 6 free: 64729 MB<br>node 7 cpus: 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191 360 361 362 363 364 365 366 367 368 369 370 371 372 373 374 375 376 377 378 379 380 381 382 383<br>node 7 size: 193455 MB<br>node 7 free: 63087 MB<br>node distances:<br>node   0   1   2   3   4   5   6   7 <br>  0:  10  12  12  12  32  32  32  32 <br>  1:  12  10  12  12  32  32  32  32 <br>  2:  12  12  10  12  32  32  32  32 <br>  3:  12  12  12  10  32  32  32  32 <br>  4:  32  32  32  32  10  12  12  12 <br>  5:  32  32  32  32  12  10  12  12 <br>  6:  32  32  32  32  12  12  10  12 <br>  7:  32  32  32  32  12  12  12  10</td>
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

### x86_64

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
      <td width="280">2058.4359537414966</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC1/p99</td>
      <td width="280">2577.966</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC10/mean</td>
      <td width="280">1636.181913919414</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC10/p99</td>
      <td width="280">2288.302</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC11/mean</td>
      <td width="280">86.52677611940298</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC11/p99</td>
      <td width="280">298.526</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC12/mean</td>
      <td width="280">304.8891126436782</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC12/p99</td>
      <td width="280">574.839</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC13/mean</td>
      <td width="280">10.484942288557214</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC13/p99</td>
      <td width="280">52.002</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC14/mean</td>
      <td width="280">1360.1181076923078</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC14/p99</td>
      <td width="280">5286.163</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC2/mean</td>
      <td width="280">104.63146317829458</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC2/p99</td>
      <td width="280">267.722</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC3/mean</td>
      <td width="280">541.1230142857142</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC3/p99</td>
      <td width="280">1033.616</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC4/mean</td>
      <td width="280">143.44991902071564</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC4/p99</td>
      <td width="280">305.489</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC5/mean</td>
      <td width="280">1355.7310277777779</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC5/p99</td>
      <td width="280">2947.515</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC6/mean</td>
      <td width="280">235.40302469135804</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC6/p99</td>
      <td width="280">484.731</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC7/mean</td>
      <td width="280">10.34326836158192</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC7/p99</td>
      <td width="280">119.799</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC8/mean</td>
      <td width="280">6.383918431372549</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC8/p99</td>
      <td width="280">43.643</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC9/mean</td>
      <td width="280">10665.062015151516</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IC9/p99</td>
      <td width="280">12755.353</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS1/mean</td>
      <td width="280">1.1315710723192018</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS1/p99</td>
      <td width="280">14.259</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS2/mean</td>
      <td width="280">61.57265206548845</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS2/p99</td>
      <td width="280">510.479</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS3/mean</td>
      <td width="280">4.000224872601105</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS3/p99</td>
      <td width="280">28.547</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS4/mean</td>
      <td width="280">1.2596863400949503</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS4/p99</td>
      <td width="280">15.807</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS5/mean</td>
      <td width="280">1.5076464177816142</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS5/p99</td>
      <td width="280">18.662</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS6/mean</td>
      <td width="280">3.1057054380664653</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS6/p99</td>
      <td width="280">29.47</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS7/mean</td>
      <td width="280">3.4364787440656017</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IS7/p99</td>
      <td width="280">23.256</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU1/mean</td>
      <td width="280">6.160833333333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU1/p99</td>
      <td width="280">6.719</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU2/mean</td>
      <td width="280">2.108881283068783</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU2/p99</td>
      <td width="280">19.228</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU3/mean</td>
      <td width="280">2.1942073596561915</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU3/p99</td>
      <td width="280">19.416</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU4/mean</td>
      <td width="280">4.1772745098039215</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU4/p99</td>
      <td width="280">42.419</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU5/mean</td>
      <td width="280">2.225619501854796</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU5/p99</td>
      <td width="280">20.734</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU6/mean</td>
      <td width="280">6.199952822892498</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU6/p99</td>
      <td width="280">57.839</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU7/mean</td>
      <td width="280">6.859412073490814</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU7/p99</td>
      <td width="280">71.81</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU8/mean</td>
      <td width="280">2.424265625</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/IU8/p99</td>
      <td width="280">23.0</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput</td>
      <td width="280">18.702188953238345</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput_cv</td>
      <td width="280">0.0030731253956263705</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput_max</td>
      <td width="280">18.737317904438132</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x1/throughput_min</td>
      <td width="280">18.635862319997646</td>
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
      <td width="280">2287.7232734693875</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC1/p99</td>
      <td width="280">3052.848</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC10/mean</td>
      <td width="280">1843.0963076923078</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC10/p99</td>
      <td width="280">2691.106</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC11/mean</td>
      <td width="280">109.17364776119403</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC11/p99</td>
      <td width="280">330.07</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC12/mean</td>
      <td width="280">360.64513103448274</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC12/p99</td>
      <td width="280">782.557</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC13/mean</td>
      <td width="280">16.027194029850747</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC13/p99</td>
      <td width="280">155.32</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC14/mean</td>
      <td width="280">1614.8401589743592</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC14/p99</td>
      <td width="280">6115.197</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC2/mean</td>
      <td width="280">121.27238372093024</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC2/p99</td>
      <td width="280">372.194</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC3/mean</td>
      <td width="280">672.4460476190476</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC3/p99</td>
      <td width="280">1481.025</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC4/mean</td>
      <td width="280">168.51301318267417</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC4/p99</td>
      <td width="280">441.937</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC5/mean</td>
      <td width="280">1564.8062569444444</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC5/p99</td>
      <td width="280">3422.001</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC6/mean</td>
      <td width="280">304.4873209876543</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC6/p99</td>
      <td width="280">1164.739</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC7/mean</td>
      <td width="280">18.057610169491525</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC7/p99</td>
      <td width="280">149.561</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC8/mean</td>
      <td width="280">16.542971764705882</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC8/p99</td>
      <td width="280">170.835</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC9/mean</td>
      <td width="280">11784.417848484847</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IC9/p99</td>
      <td width="280">14243.052</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS1/mean</td>
      <td width="280">2.4671655650666375</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS1/p99</td>
      <td width="280">30.269</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS2/mean</td>
      <td width="280">82.5172339365045</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS2/p99</td>
      <td width="280">720.335</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS3/mean</td>
      <td width="280">5.350703326470907</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS3/p99</td>
      <td width="280">41.349</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS4/mean</td>
      <td width="280">2.2584055777753758</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS4/p99</td>
      <td width="280">28.155</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS5/mean</td>
      <td width="280">2.5404301156631712</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS5/p99</td>
      <td width="280">30.613</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS6/mean</td>
      <td width="280">4.766710409685439</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS6/p99</td>
      <td width="280">51.958</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS7/mean</td>
      <td width="280">4.422572154361691</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IS7/p99</td>
      <td width="280">39.51</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU1/mean</td>
      <td width="280">6.423166666666667</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU1/p99</td>
      <td width="280">8.763</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU2/mean</td>
      <td width="280">3.2075383597883595</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU2/p99</td>
      <td width="280">22.601</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU3/mean</td>
      <td width="280">3.455760139672307</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU3/p99</td>
      <td width="280">23.536</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU4/mean</td>
      <td width="280">10.836156862745097</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU4/p99</td>
      <td width="280">63.637</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU5/mean</td>
      <td width="280">3.532830312665607</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU5/p99</td>
      <td width="280">23.112</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU6/mean</td>
      <td width="280">12.197569218870843</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU6/p99</td>
      <td width="280">75.232</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU7/mean</td>
      <td width="280">11.337256561679789</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU7/p99</td>
      <td width="280">81.531</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU8/mean</td>
      <td width="280">3.4440338541666664</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/IU8/p99</td>
      <td width="280">26.854</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput</td>
      <td width="280">37.35716710689574</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput_cv</td>
      <td width="280">0.006280719784383213</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput_max</td>
      <td width="280">37.52965757241729</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x2/throughput_min</td>
      <td width="280">37.089989652666524</td>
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
      <td width="280">4730.224180952381</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC1/p99</td>
      <td width="280">6252.15</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC10/mean</td>
      <td width="280">4204.646684981685</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC10/p99</td>
      <td width="280">5670.463</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC11/mean</td>
      <td width="280">422.1911432835821</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC11/p99</td>
      <td width="280">1246.061</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC12/mean</td>
      <td width="280">1212.8293149425288</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC12/p99</td>
      <td width="280">2068.562</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC13/mean</td>
      <td width="280">70.26538109452736</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC13/p99</td>
      <td width="280">554.839</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC14/mean</td>
      <td width="280">4553.909541025641</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC14/p99</td>
      <td width="280">13452.837</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC2/mean</td>
      <td width="280">278.3908798449612</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC2/p99</td>
      <td width="280">859.07</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC3/mean</td>
      <td width="280">1892.786019047619</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC3/p99</td>
      <td width="280">3587.068</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC4/mean</td>
      <td width="280">503.7041826741996</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC4/p99</td>
      <td width="280">1169.076</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC5/mean</td>
      <td width="280">3235.5590069444447</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC5/p99</td>
      <td width="280">6669.345</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC6/mean</td>
      <td width="280">1005.1535061728396</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC6/p99</td>
      <td width="280">1751.373</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC7/mean</td>
      <td width="280">94.56281073446327</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC7/p99</td>
      <td width="280">741.678</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC8/mean</td>
      <td width="280">97.31710509803922</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC8/p99</td>
      <td width="280">703.676</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC9/mean</td>
      <td width="280">20481.185772727273</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IC9/p99</td>
      <td width="280">24602.884</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS1/mean</td>
      <td width="280">38.42184643868438</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS1/p99</td>
      <td width="280">436.146</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS2/mean</td>
      <td width="280">517.7493499237639</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS2/p99</td>
      <td width="280">2393.98</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS3/mean</td>
      <td width="280">64.40055630581573</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS3/p99</td>
      <td width="280">567.124</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS4/mean</td>
      <td width="280">40.44270006520321</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS4/p99</td>
      <td width="280">440.201</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS5/mean</td>
      <td width="280">49.98286296457292</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS5/p99</td>
      <td width="280">563.08</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS6/mean</td>
      <td width="280">91.51001966963705</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS6/p99</td>
      <td width="280">757.929</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS7/mean</td>
      <td width="280">60.931529124103456</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IS7/p99</td>
      <td width="280">628.794</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU1/mean</td>
      <td width="280">106.17183333333332</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU1/p99</td>
      <td width="280">160.157</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU2/mean</td>
      <td width="280">9.972968253968254</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU2/p99</td>
      <td width="280">31.937</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU3/mean</td>
      <td width="280">9.900607574536663</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU3/p99</td>
      <td width="280">31.641</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU4/mean</td>
      <td width="280">26.240127450980392</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU4/p99</td>
      <td width="280">68.077</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU5/mean</td>
      <td width="280">9.638360572337044</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU5/p99</td>
      <td width="280">29.848</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU6/mean</td>
      <td width="280">41.801539829853056</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU6/p99</td>
      <td width="280">105.551</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU7/mean</td>
      <td width="280">45.96626181102362</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU7/p99</td>
      <td width="280">131.915</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU8/mean</td>
      <td width="280">9.5388828125</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/IU8/p99</td>
      <td width="280">35.545</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput</td>
      <td width="280">73.36246664586224</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput_cv</td>
      <td width="280">0.0030350252142218323</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput_max</td>
      <td width="280">73.54663620927475</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x4/throughput_min</td>
      <td width="280">73.11502006027716</td>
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
      <td width="280">4738.433629931972</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC1/p99</td>
      <td width="280">6127.554</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC10/mean</td>
      <td width="280">4243.540073260074</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC10/p99</td>
      <td width="280">5570.161</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC11/mean</td>
      <td width="280">434.2157253731343</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC11/p99</td>
      <td width="280">1284.899</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC12/mean</td>
      <td width="280">1228.390464367816</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC12/p99</td>
      <td width="280">2199.134</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC13/mean</td>
      <td width="280">71.80213333333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC13/p99</td>
      <td width="280">663.402</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC14/mean</td>
      <td width="280">4599.4842538461535</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC14/p99</td>
      <td width="280">12981.661</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC2/mean</td>
      <td width="280">275.2373992248062</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC2/p99</td>
      <td width="280">745.539</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC3/mean</td>
      <td width="280">1914.2995380952382</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC3/p99</td>
      <td width="280">3716.335</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC4/mean</td>
      <td width="280">527.0301563088512</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC4/p99</td>
      <td width="280">1218.081</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC5/mean</td>
      <td width="280">3252.1825555555556</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC5/p99</td>
      <td width="280">6678.473</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC6/mean</td>
      <td width="280">1004.8803827160494</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC6/p99</td>
      <td width="280">1702.228</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC7/mean</td>
      <td width="280">98.62821468926555</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC7/p99</td>
      <td width="280">618.382</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC8/mean</td>
      <td width="280">98.09663607843137</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC8/p99</td>
      <td width="280">815.085</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC9/mean</td>
      <td width="280">20402.34709090909</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IC9/p99</td>
      <td width="280">24932.269</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS1/mean</td>
      <td width="280">38.58301477136961</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS1/p99</td>
      <td width="280">454.92</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS2/mean</td>
      <td width="280">539.1811701965895</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS2/p99</td>
      <td width="280">2536.725</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS3/mean</td>
      <td width="280">68.69544086021504</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS3/p99</td>
      <td width="280">605.367</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS4/mean</td>
      <td width="280">42.932986723256064</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS4/p99</td>
      <td width="280">458.397</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS5/mean</td>
      <td width="280">51.10300021765154</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS5/p99</td>
      <td width="280">559.914</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS6/mean</td>
      <td width="280">93.62064283382304</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS6/p99</td>
      <td width="280">779.64</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS7/mean</td>
      <td width="280">63.11245793883992</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IS7/p99</td>
      <td width="280">641.086</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU1/mean</td>
      <td width="280">119.40566666666668</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU1/p99</td>
      <td width="280">205.045</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU2/mean</td>
      <td width="280">9.236833002645502</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU2/p99</td>
      <td width="280">28.738</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU3/mean</td>
      <td width="280">9.40439108246038</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU3/p99</td>
      <td width="280">28.779</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU4/mean</td>
      <td width="280">30.111892156862744</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU4/p99</td>
      <td width="280">82.374</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU5/mean</td>
      <td width="280">9.611915845257021</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU5/p99</td>
      <td width="280">29.593</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU6/mean</td>
      <td width="280">42.56995127610209</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU6/p99</td>
      <td width="280">96.9</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU7/mean</td>
      <td width="280">46.03864599737533</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU7/p99</td>
      <td width="280">137.242</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU8/mean</td>
      <td width="280">9.6302109375</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/IU8/p99</td>
      <td width="280">26.977</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput</td>
      <td width="280">72.80846592284753</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput_cv</td>
      <td width="280">0.0032513806953257097</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput_max</td>
      <td width="280">73.00546571854215</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">16C64G/x8/throughput_min</td>
      <td width="280">72.54585181002005</td>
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
      <td width="280">11076.951095238095</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC1/p99</td>
      <td width="280">23486.69</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC10/mean</td>
      <td width="280">10102.75003113553</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC10/p99</td>
      <td width="280">21618.828</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC11/mean</td>
      <td width="280">976.9441164179104</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC11/p99</td>
      <td width="280">3898.726</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC12/mean</td>
      <td width="280">2902.680496551724</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC12/p99</td>
      <td width="280">8038.364</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC13/mean</td>
      <td width="280">214.6911313432836</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC13/p99</td>
      <td width="280">2035.701</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC14/mean</td>
      <td width="280">11439.140233333332</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC14/p99</td>
      <td width="280">48450.181</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC2/mean</td>
      <td width="280">777.5602558139535</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC2/p99</td>
      <td width="280">2898.769</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC3/mean</td>
      <td width="280">4704.345833333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC3/p99</td>
      <td width="280">11054.016</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC4/mean</td>
      <td width="280">1269.547450094162</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC4/p99</td>
      <td width="280">4372.473</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC5/mean</td>
      <td width="280">8167.906569444444</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC5/p99</td>
      <td width="280">25001.007</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC6/mean</td>
      <td width="280">2196.844308641975</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC6/p99</td>
      <td width="280">6961.316</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC7/mean</td>
      <td width="280">266.01037005649715</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC7/p99</td>
      <td width="280">2634.737</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC8/mean</td>
      <td width="280">268.67899450980394</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC8/p99</td>
      <td width="280">2448.901</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC9/mean</td>
      <td width="280">51031.780075757575</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IC9/p99</td>
      <td width="280">90793.583</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS1/mean</td>
      <td width="280">53.44399609629148</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS1/p99</td>
      <td width="280">1008.474</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS2/mean</td>
      <td width="280">1042.2043770331816</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS2/p99</td>
      <td width="280">8155.597</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS3/mean</td>
      <td width="280">90.310763717198</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS3/p99</td>
      <td width="280">1425.26</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS4/mean</td>
      <td width="280">63.32065853395228</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS4/p99</td>
      <td width="280">1266.993</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS5/mean</td>
      <td width="280">60.24748126956709</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS5/p99</td>
      <td width="280">1169.199</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS6/mean</td>
      <td width="280">105.4906952391234</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS6/p99</td>
      <td width="280">1572.947</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS7/mean</td>
      <td width="280">65.46366177264385</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IS7/p99</td>
      <td width="280">1087.475</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU1/mean</td>
      <td width="280">122.528</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU1/p99</td>
      <td width="280">190.969</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU2/mean</td>
      <td width="280">10.72796164021164</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU2/p99</td>
      <td width="280">56.308</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU3/mean</td>
      <td width="280">11.102377652430835</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU3/p99</td>
      <td width="280">57.042</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU4/mean</td>
      <td width="280">31.368450980392158</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU4/p99</td>
      <td width="280">154.096</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU5/mean</td>
      <td width="280">10.919881293057765</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU5/p99</td>
      <td width="280">54.228</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU6/mean</td>
      <td width="280">38.789781129157</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU6/p99</td>
      <td width="280">148.897</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU7/mean</td>
      <td width="280">40.278390419947506</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU7/p99</td>
      <td width="280">147.292</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU8/mean</td>
      <td width="280">9.339192708333334</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/IU8/p99</td>
      <td width="280">63.614</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput</td>
      <td width="280">18.68435956038477</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput_cv</td>
      <td width="280">0.004941331109025573</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput_max</td>
      <td width="280">18.741041936605207</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x1/throughput_min</td>
      <td width="280">18.577824070022142</td>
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
      <td width="280">19185.67652517007</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC1/p99</td>
      <td width="280">26259.46</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC10/mean</td>
      <td width="280">17745.09897985348</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC10/p99</td>
      <td width="280">24462.015</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC11/mean</td>
      <td width="280">1608.888062686567</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC11/p99</td>
      <td width="280">5216.28</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC12/mean</td>
      <td width="280">5165.110381609195</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC12/p99</td>
      <td width="280">9256.225</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC13/mean</td>
      <td width="280">151.60199900497514</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC13/p99</td>
      <td width="280">2017.018</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC14/mean</td>
      <td width="280">19428.19713333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC14/p99</td>
      <td width="280">51513.036</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC2/mean</td>
      <td width="280">1109.2111259689923</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC2/p99</td>
      <td width="280">3500.159</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC3/mean</td>
      <td width="280">7574.867923809524</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC3/p99</td>
      <td width="280">14746.956</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC4/mean</td>
      <td width="280">2018.4657118644068</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC4/p99</td>
      <td width="280">5109.08</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC5/mean</td>
      <td width="280">13169.1440625</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC5/p99</td>
      <td width="280">26091.594</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC6/mean</td>
      <td width="280">4099.47362962963</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC6/p99</td>
      <td width="280">7103.195</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC7/mean</td>
      <td width="280">306.7673474576271</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC7/p99</td>
      <td width="280">3032.096</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC8/mean</td>
      <td width="280">274.0701725490196</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC8/p99</td>
      <td width="280">2874.295</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC9/mean</td>
      <td width="280">81579.47796969696</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IC9/p99</td>
      <td width="280">108417.813</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS1/mean</td>
      <td width="280">131.80899695254678</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS1/p99</td>
      <td width="280">1973.978</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS2/mean</td>
      <td width="280">2225.7048680888115</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS2/p99</td>
      <td width="280">10712.252</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS3/mean</td>
      <td width="280">219.71106116673923</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS3/p99</td>
      <td width="280">2555.937</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS4/mean</td>
      <td width="280">150.22419270041277</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS4/p99</td>
      <td width="280">2127.282</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS5/mean</td>
      <td width="280">138.64615381273083</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS5/p99</td>
      <td width="280">2075.134</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS6/mean</td>
      <td width="280">213.45081088420594</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS6/p99</td>
      <td width="280">2897.109</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS7/mean</td>
      <td width="280">133.00440506191612</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IS7/p99</td>
      <td width="280">2044.584</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU1/mean</td>
      <td width="280">134.046</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU1/p99</td>
      <td width="280">199.424</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU2/mean</td>
      <td width="280">11.476196428571429</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU2/p99</td>
      <td width="280">54.069</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU3/mean</td>
      <td width="280">11.379194466827826</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU3/p99</td>
      <td width="280">51.081</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU4/mean</td>
      <td width="280">30.36743137254902</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU4/p99</td>
      <td width="280">69.275</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU5/mean</td>
      <td width="280">11.270834552199258</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU5/p99</td>
      <td width="280">52.558</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU6/mean</td>
      <td width="280">61.35611214230472</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU6/p99</td>
      <td width="280">198.955</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU7/mean</td>
      <td width="280">57.27945833333334</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU7/p99</td>
      <td width="280">170.521</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU8/mean</td>
      <td width="280">10.669869791666667</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/IU8/p99</td>
      <td width="280">41.061</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput</td>
      <td width="280">18.934009240537364</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput_cv</td>
      <td width="280">0.0049972016614212465</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput_max</td>
      <td width="280">19.028607771459892</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x2/throughput_min</td>
      <td width="280">18.83937365747378</td>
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
      <td width="280">19290.00015510204</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC1/p99</td>
      <td width="280">26376.518</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC10/mean</td>
      <td width="280">17800.445357142857</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC10/p99</td>
      <td width="280">23420.937</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC11/mean</td>
      <td width="280">1710.5892139303483</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC11/p99</td>
      <td width="280">5694.186</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC12/mean</td>
      <td width="280">5286.925124137931</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC12/p99</td>
      <td width="280">10647.058</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC13/mean</td>
      <td width="280">167.9268199004975</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC13/p99</td>
      <td width="280">2186.453</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC14/mean</td>
      <td width="280">19607.347217948714</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC14/p99</td>
      <td width="280">55337.059</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC2/mean</td>
      <td width="280">1063.7495329457365</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC2/p99</td>
      <td width="280">3021.878</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC3/mean</td>
      <td width="280">7715.452714285714</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC3/p99</td>
      <td width="280">15759.631</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC4/mean</td>
      <td width="280">2001.9431129943503</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC4/p99</td>
      <td width="280">5011.908</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC5/mean</td>
      <td width="280">13221.8923125</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC5/p99</td>
      <td width="280">26850.03</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC6/mean</td>
      <td width="280">4217.207493827161</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC6/p99</td>
      <td width="280">8244.751</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC7/mean</td>
      <td width="280">250.614988700565</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC7/p99</td>
      <td width="280">2655.555</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC8/mean</td>
      <td width="280">269.86771764705884</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC8/p99</td>
      <td width="280">3052.448</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC9/mean</td>
      <td width="280">81457.04628787878</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IC9/p99</td>
      <td width="280">103981.179</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS1/mean</td>
      <td width="280">133.60683850797759</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS1/p99</td>
      <td width="280">2040.291</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS2/mean</td>
      <td width="280">2186.3041403773586</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS2/p99</td>
      <td width="280">10763.108</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS3/mean</td>
      <td width="280">221.76004140161726</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS3/p99</td>
      <td width="280">2521.228</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS4/mean</td>
      <td width="280">156.8162130049687</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS4/p99</td>
      <td width="280">2169.231</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS5/mean</td>
      <td width="280">134.248442860229</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS5/p99</td>
      <td width="280">2093.497</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS6/mean</td>
      <td width="280">206.1838651976669</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS6/p99</td>
      <td width="280">2907.95</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS7/mean</td>
      <td width="280">133.23921534305782</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IS7/p99</td>
      <td width="280">2142.474</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU1/mean</td>
      <td width="280">118.86816666666667</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU1/p99</td>
      <td width="280">200.876</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU2/mean</td>
      <td width="280">12.732369708994709</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU2/p99</td>
      <td width="280">56.961</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU3/mean</td>
      <td width="280">11.228806607574537</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU3/p99</td>
      <td width="280">56.068</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU4/mean</td>
      <td width="280">31.510196078431374</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU4/p99</td>
      <td width="280">82.389</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU5/mean</td>
      <td width="280">12.962100370959195</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU5/p99</td>
      <td width="280">52.06</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU6/mean</td>
      <td width="280">41.62560556844548</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU6/p99</td>
      <td width="280">143.958</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU7/mean</td>
      <td width="280">61.890910761154856</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU7/p99</td>
      <td width="280">203.618</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU8/mean</td>
      <td width="280">10.830765625</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/IU8/p99</td>
      <td width="280">45.998</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput</td>
      <td width="280">18.997309818738046</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput_cv</td>
      <td width="280">0.004417569199849003</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput_max</td>
      <td width="280">19.091686360293625</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x4/throughput_min</td>
      <td width="280">18.93107707996198</td>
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
      <td width="280">19240.243351020406</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC1/p99</td>
      <td width="280">26760.721</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC10/mean</td>
      <td width="280">17738.578586080585</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC10/p99</td>
      <td width="280">24529.26</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC11/mean</td>
      <td width="280">1643.2813721393036</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC11/p99</td>
      <td width="280">5607.113</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC12/mean</td>
      <td width="280">5317.882301149425</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC12/p99</td>
      <td width="280">9848.045</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC13/mean</td>
      <td width="280">177.3365134328358</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC13/p99</td>
      <td width="280">2376.882</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC14/mean</td>
      <td width="280">19518.7933</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC14/p99</td>
      <td width="280">54223.88</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC2/mean</td>
      <td width="280">1027.1111104651163</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC2/p99</td>
      <td width="280">2492.226</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC3/mean</td>
      <td width="280">7826.155271428571</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC3/p99</td>
      <td width="280">15891.999</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC4/mean</td>
      <td width="280">2056.205845574388</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC4/p99</td>
      <td width="280">5286.697</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC5/mean</td>
      <td width="280">13108.03553125</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC5/p99</td>
      <td width="280">26215.732</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC6/mean</td>
      <td width="280">4225.944382716049</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC6/p99</td>
      <td width="280">7627.329</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC7/mean</td>
      <td width="280">300.91498870056495</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC7/p99</td>
      <td width="280">2567.482</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC8/mean</td>
      <td width="280">248.39087215686274</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC8/p99</td>
      <td width="280">3195.206</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC9/mean</td>
      <td width="280">81271.13059090909</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IC9/p99</td>
      <td width="280">106168.353</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS1/mean</td>
      <td width="280">134.70911112305214</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS1/p99</td>
      <td width="280">2055.207</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS2/mean</td>
      <td width="280">2223.324683078908</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS2/p99</td>
      <td width="280">11227.463</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS3/mean</td>
      <td width="280">226.30973500322511</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS3/p99</td>
      <td width="280">2501.29</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS4/mean</td>
      <td width="280">151.94291741239894</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS4/p99</td>
      <td width="280">2050.234</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS5/mean</td>
      <td width="280">137.32155418958266</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS5/p99</td>
      <td width="280">2095.929</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS6/mean</td>
      <td width="280">210.2696654443486</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS6/p99</td>
      <td width="280">2784.105</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS7/mean</td>
      <td width="280">141.33315066867988</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IS7/p99</td>
      <td width="280">2106.967</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU1/mean</td>
      <td width="280">97.3285</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU1/p99</td>
      <td width="280">135.094</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU2/mean</td>
      <td width="280">11.880965608465608</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU2/p99</td>
      <td width="280">63.603</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU3/mean</td>
      <td width="280">13.399541230190707</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU3/p99</td>
      <td width="280">59.02</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU4/mean</td>
      <td width="280">28.409333333333333</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU4/p99</td>
      <td width="280">81.074</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU5/mean</td>
      <td width="280">11.767320402755697</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU5/p99</td>
      <td width="280">54.991</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU6/mean</td>
      <td width="280">43.839</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU6/p99</td>
      <td width="280">155.949</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU7/mean</td>
      <td width="280">54.824339895013125</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU7/p99</td>
      <td width="280">195.747</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU8/mean</td>
      <td width="280">10.165145833333334</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/IU8/p99</td>
      <td width="280">64.095</td>
      <td width="200">ms</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput</td>
      <td width="280">18.938224162184607</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput_cv</td>
      <td width="280">0.012589396572943529</td>
      <td width="200">ratio</td>
      <td width="400">越小越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput_max</td>
      <td width="280">19.212863546347265</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
    <tr>
      <td width="500">4C16G/x8/throughput_min</td>
      <td width="280">18.78433971165175</td>
      <td width="200">ops/s</td>
      <td width="400">越大越好</td>
    </tr>
  </tbody>
</table>
