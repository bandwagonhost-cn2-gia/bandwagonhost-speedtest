# 搬瓦工测速脚本和测试 IP：一条命令测各机房延迟

买搬瓦工（BandwagonHost）之前，最该先弄清楚的是：从你自己的网络到各个机房，延迟和丢包是多少。这个仓库放了一个测速脚本和一份测试 IP 清单，一条命令把各机房挨个 ping 一遍，按延迟排好序。

- 只用系统自带的 `ping`，不安装任何东西，不改系统设置
- Linux、macOS 直接跑；Windows 用 WSL，或者按下面的“不用脚本也能测”
- 也能用来测你已经买到的那台服务器

## 怎么用

```bash
git clone https://github.com/bandwagonhost-cn2-gia/bandwagonhost-speedtest.git
cd bandwagonhost-speedtest
bash bwg-speedtest.sh
```

常用参数：

<table>
<thead>
<tr><th width="425" align="left">命令</th><th width="553" align="left">作用</th></tr>
</thead>
<tbody>
<tr><td align="left"><code>bash bwg-speedtest.sh</code></td><td align="left">测 <code>targets.txt</code> 里的全部机房，每个 ping 5 次</td></tr>
<tr><td align="left"><code>bash bwg-speedtest.sh -c 20</code></td><td align="left">每个地址 ping 20 次，结果更稳</td></tr>
<tr><td align="left"><code>bash bwg-speedtest.sh -m</code></td><td align="left">结果输出成 Markdown 表格，方便贴给别人看</td></tr>
<tr><td align="left"><code>bash bwg-speedtest.sh 你的服务器IP</code></td><td align="left">只测你自己的服务器，可以写多个 IP</td></tr>
</tbody>
</table>

跑完会按延迟从低到高排好。下面是云服务器上的测试结果：

```text
按延迟从低到高：
   35.525 ms  丢包    0%  很好  HK3 香港
   37.040 ms  丢包    0%  很好  JPTY1 东京
   39.921 ms  丢包    0%  很好  DC39 东京
  137.583 ms  丢包    0%  不错  DC1 洛杉矶 普通线路
  137.620 ms  丢包    0%  不错  DC6 洛杉矶 CN2 GIA-E
  140.254 ms  丢包    0%  不错  DC5 洛杉矶 普通线路
  140.567 ms  丢包    0%  不错  FMT 弗里蒙特 普通线路
  145.913 ms  丢包    0%  不错  EUNL1 阿姆斯特丹 普通线路
  157.995 ms  丢包    0%  不错  CABC6 温哥华 CN2 GIA
  186.389 ms  丢包    0%  一般  CABC1 温哥华 普通线路
```

## 搬瓦工测试 IP 清单

脚本用的地址在 [`targets.txt`](targets.txt)，一行一个，可以自己增删：

<table>
<thead>
<tr><th width="240" align="center">机房代号</th><th width="300" align="center">位置</th><th width="418" align="center">测试 IP</th></tr>
</thead>
<tbody>
<tr><td align="center">DC6</td><td align="center">洛杉矶</td><td align="center">162.244.241.102</td></tr>
<tr><td align="center">DC1</td><td align="center">洛杉矶</td><td align="center">144.34.236.21</td></tr>
<tr><td align="center">DC5</td><td align="center">洛杉矶</td><td align="center">45.78.65.196</td></tr>
<tr><td align="center">FMT</td><td align="center">弗里蒙特</td><td align="center">65.19.150.102</td></tr>
<tr><td align="center">HK3</td><td align="center">香港</td><td align="center">45.78.18.149</td></tr>
<tr><td align="center">JPTY1</td><td align="center">东京</td><td align="center">74.82.195.144</td></tr>
<tr><td align="center">DC39</td><td align="center">东京</td><td align="center">74.82.192.227</td></tr>
<tr><td align="center">CABC6</td><td align="center">温哥华</td><td align="center">172.93.32.70</td></tr>
<tr><td align="center">CABC1</td><td align="center">温哥华</td><td align="center">104.129.180.50</td></tr>
<tr><td align="center">EUNL1</td><td align="center">阿姆斯特丹</td><td align="center">162.211.231.231</td></tr>
</tbody>
</table>

DC6 是 CN2 GIA-E 套餐所在的机房，CABC6 是 CN2 GIA 机房；DC1、DC5、FMT、CABC1、EUNL1 是普通线路。

两点说明：

- 清单里只放我们自己跑通过的地址。网上流传的测试 IP 有不少已经 ping 不通了；DC9、香港 CN2 GIA、大阪、迪拜这几个机房目前没找到能稳定 ping 通的公开地址，所以没有列。你有能用的，欢迎提 issue 或 PR。
- 测试地址和在售套餐不是一一对应的。比如清单里的香港 HK3 和在售的“香港 CN2 GIA”不是同一个机房。想知道自己那台的延迟，买了以后运行 `bash bwg-speedtest.sh 你的服务器IP` 直接测。

## 结果怎么看

<table>
<thead>
<tr><th width="172" align="center">平均延迟</th><th width="164" align="center">脚本的评价</th><th width="654" align="left">实际感受</th></tr>
</thead>
<tbody>
<tr><td align="center">80 ms 以内</td><td align="center">很好</td><td align="left">远程操作基本没有迟滞感，香港、日本机房常见</td></tr>
<tr><td align="center">80–160 ms</td><td align="center">不错</td><td align="left">建站、远程运维都够用，洛杉矶的好线路常见</td></tr>
<tr><td align="center">160–260 ms</td><td align="center">一般</td><td align="left">打字能感觉到慢半拍，普通线路晚高峰常见</td></tr>
<tr><td align="center">260 ms 以上</td><td align="center">偏慢</td><td align="left">换个机房或线路再比比</td></tr>
</tbody>
</table>

- **丢包比延迟更要紧。** 延迟高一点只是慢，丢包会让连接一卡一卡。丢包长期在 2% 以上就要留意。
- **晚上再测一次。** 白天和晚上 8 点到 11 点各跑一遍，晚高峰的结果更接近实际体验。
- **ping 只代表你这一条网络。** 换个运营商、换个城市，结果可能完全不同。想看全国各地的情况，用下面的在线工具。
- **“不通”不等于机房坏了。** 有的地址不回应 ping。

## 不用脚本也能测

Windows 打开“终端”或 PowerShell，macOS 打开“终端”：

```bash
ping -n 20 162.244.241.102   # Windows
ping -c 20 162.244.241.102   # macOS、Linux
```

想看各省电信、联通、移动分别是多少，把测试 IP 填到多地 ping 的在线工具里（例如 itdog.cn 的 ping 测试），一次能看到几十个测试点的结果。

## 买了以后在服务器上再测一遍

`ping` 测的是去程加回程的总时间，看不出回来走的是哪条线。下载、看视频主要看回程，要在服务器上用 `mtr` 往回测：

```bash
apt install -y mtr-tiny          # Debian、Ubuntu
dnf install -y mtr               # AlmaLinux、Rocky
mtr -rwnz -c 20 你家宽带的IP
```

路由里出现 `59.43` 开头的地址是 CN2，`202.97` 开头是电信普通线路。更完整的步骤（去程、回程、下载速度怎么测）见 [搬瓦工测速教程](https://www.bwhguide.com/tutorials/speed-test/)。

测下来不满意也不用重买：KiwiVM 面板里可以免费换机房，换完 IP 会变，步骤见 [换机房教程](https://www.bwhguide.com/tutorials/migrate/)。

## 测完怎么选：在售套餐

按测出来的结果对号入座：洛杉矶 DC6 延迟和丢包都能接受，选线路优先的 CN2 GIA-E；要更低的延迟，选延迟优先的大阪，或者香港、东京；预算最要紧、对晚高峰不敏感，选价格优先的 KVM PROMO。

> [!TIP]
> **拿不准就选线路优先的 40G CN2 GIA-E：CN2 GIA 线路，晚高峰也稳。** 价格优先选 40G KVM PROMO（年付 $99.99）；延迟优先选 40G 大阪 CN2 GIA（亚洲机房）。

<!-- 推荐套餐三张卡：由 businesses/bwg/github/cards.py 生成，改内容改 cards.json -->
<table>
<thead>
<tr><th width="400" align="center">价格优先</th><th width="400" align="center">⭐ 线路优先 · 推荐</th><th width="400" align="center">延迟优先</th></tr>
</thead>
<tbody>
<tr><td align="center">40G KVM PROMO</td><td align="center"><b>40G CN2 GIA-E</b></td><td align="center">40G 大阪 CN2 GIA</td></tr>
<tr><td align="center">$52.99&nbsp;/&nbsp;半年</td><td align="center"><b>$89.99&nbsp;/&nbsp;季</b></td><td align="center">$49.99&nbsp;/&nbsp;月</td></tr>
<tr><td align="center">2 GB 内存 · 40 GB 硬盘</td><td align="center"><b>2 GB 内存 · 40 GB 硬盘</b></td><td align="center">2 GB 内存 · 40 GB 硬盘</td></tr>
<tr><td align="center">普通线路 · 2 TB/月</td><td align="center"><b>CN2 GIA 线路 · 2000 GB/月</b></td><td align="center">CN2 GIA 线路 · 500 GB/月</td></tr>
<tr><td align="center">年付 $99.99，月均 8.3 美元</td><td align="center"><b>晚高峰也稳，可免费换机房</b></td><td align="center">大阪机房，亚洲低延迟</td></tr>
<tr><td align="center"><a href="https://www.bwg-cn88.com/24.html?f=gh-speedtest-45">查看购买页</a></td><td align="center"><b><a href="https://www.bwg-cn88.com/9.html?f=gh-speedtest-88">👉 查看购买页</a></b></td><td align="center"><a href="https://www.bwg-cn88.com/44.html?f=gh-speedtest-134">查看购买页</a></td></tr>
</tbody>
</table>

价格和库存会变，以购买页显示为准。其他档位见[全部在售方案](https://www.bwg-cn88.com/all.html?f=gh-speedtest-all)。

## 常见问题

**脚本会不会改我电脑上的东西？**
不会。它只调用系统的 `ping`，结果写在一个临时文件里，跑完就删。全部代码就是 `bwg-speedtest.sh` 这一个文件，可以先看再跑。

**为什么有的机房显示“不通”？**
三种可能：这个测试地址换了；对方不回应 ping；你的网络到那边确实不通。先用在线多地 ping 工具对照一下，其他地方都通、只有你不通，才是你这条网络的问题。

**延迟最低的机房一定最好吗？**
不一定。延迟低但晚高峰丢包多，体验反而差；而且延迟最低的香港、东京套餐价格也高。先定预算和用途，再在能接受的范围里挑延迟和丢包都稳的。

**IPv6 能测吗？**
Linux 上把 IPv6 地址写在命令后面就行，前提是你的网络本身有 IPv6。macOS 自带的 `ping` 不支持 IPv6（系统里另有 `ping6`），脚本没有做这个切换，所以在 macOS 上只能测 IPv4 地址。清单里的测试地址都是 IPv4。

## 更新和反馈

- 测试地址变了、脚本在你的系统上跑不了，欢迎提 issue。
- 想加机房：在 `targets.txt` 里加一行 `机房代号|线路|位置|地址`，提 PR。

## 许可

MIT
