#!/usr/bin/env bash
# 搬瓦工（BandwagonHost）各机房延迟测试
# 用法：
#   bash bwg-speedtest.sh              测 targets.txt 里的全部机房
#   bash bwg-speedtest.sh -c 10        每个地址 ping 10 次（默认 5）
#   bash bwg-speedtest.sh -m           结果按 Markdown 表格输出，方便贴给别人看
#   bash bwg-speedtest.sh 1.2.3.4      只测你自己的服务器 IP（可以写多个）
# 只用系统自带的 ping，不安装任何东西，不改系统设置。支持 Linux 和 macOS。
set -u

COUNT=5
TIMEOUT=3
MARKDOWN=0
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGETS_FILE="$DIR/targets.txt"

usage() { sed -n '2,8p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

while getopts "c:t:f:mh" opt; do
  case "$opt" in
    c) COUNT="$OPTARG" ;;
    t) TIMEOUT="$OPTARG" ;;
    f) TARGETS_FILE="$OPTARG" ;;
    m) MARKDOWN=1 ;;
    h) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done
shift $((OPTIND - 1))

for n in "$COUNT" "$TIMEOUT"; do
  if ! [[ "$n" =~ ^[0-9]+$ ]] || [ "$n" -lt 1 ]; then
    echo "参数错误：-c 和 -t 后面要跟正整数" >&2; exit 1
  fi
done
command -v ping >/dev/null 2>&1 || { echo "找不到 ping 命令" >&2; exit 1; }

# 每行：机房代号|线路|位置|地址
NODES=()
if [ "$#" -gt 0 ]; then
  for ip in "$@"; do NODES+=("自定义|-|-|$ip"); done
elif [ -r "$TARGETS_FILE" ]; then
  while IFS= read -r line; do
    case "$line" in ''|'#'*) continue ;; esac
    NODES+=("$line")
  done <"$TARGETS_FILE"
else
  echo "找不到测试地址文件：$TARGETS_FILE（也可以直接在命令后面写 IP）" >&2; exit 1
fi

run_ping() {
  if [ "$(uname -s)" = "Darwin" ]; then
    ping -c "$COUNT" -W "$((TIMEOUT * 1000))" "$1" 2>&1
  else
    ping -c "$COUNT" -W "$TIMEOUT" "$1" 2>&1
  fi
}

level() {
  awk -v v="$1" 'BEGIN { if (v < 80) print "很好"; else if (v < 160) print "不错"; else if (v < 260) print "一般"; else print "偏慢" }'
}

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

echo "搬瓦工机房延迟测试：共 ${#NODES[@]} 个地址，每个 ping $COUNT 次"
echo
i=1
for node in "${NODES[@]}"; do
  IFS='|' read -r code line place ip <<<"$node"
  out="$(run_ping "$ip")"
  avg="$(printf '%s\n' "$out" | awk -F'/' '/min\/avg\/max/ || /round-trip/ { if (NF >= 5) { print $5; exit } }')"
  loss="$(printf '%s\n' "$out" | grep -o '[0-9.]*% packet loss' | grep -o '^[0-9.]*')"
  if [ -n "$avg" ]; then
    printf '[%2d/%2d] %9s ms  丢包 %4s%%  %s %s\n' "$i" "${#NODES[@]}" "$avg" "${loss:-0}" "$code" "$line"
    printf '%s\t%s\t%s\t%s\t%s ms\t%s%%\t%s\n' "$avg" "$code" "$line" "$place" "$avg" "${loss:-0}" "$(level "$avg")" >>"$tmp"
  else
    printf '[%2d/%2d]      不通                 %s %s\n' "$i" "${#NODES[@]}" "$code" "$line"
    printf '999999\t%s\t%s\t%s\t-\t100%%\t不通\n' "$code" "$line" "$place" >>"$tmp"
  fi
  i=$((i + 1))
done

echo
echo "按延迟从低到高："
if [ "$MARKDOWN" -eq 1 ]; then
  echo "| 机房 | 线路 | 位置 | 平均延迟 | 丢包 | 评价 |"
  echo "|---|---|---|---:|---:|---|"
  sort -n "$tmp" | while IFS=$'\t' read -r _ code line place avg loss lv; do
    echo "| $code | $line | $place | $avg | $loss | $lv |"
  done
else
  sort -n "$tmp" | while IFS=$'\t' read -r _ code line place avg loss lv; do
    [ "$line" = "$place" ] && line=""
    printf '%12s  丢包 %5s  %s  %s %s %s\n' "$avg" "$loss" "$lv" "$code" "$place" "$line"
  done
fi
echo
echo "说明：延迟只代表你现在这条网络；晚上 8 点到 11 点再测一次更接近实际体验。显示“不通”可能是对方不回应 ping，不等于机房有问题。"
