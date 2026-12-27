#!/bin/bash
# 测试屏休眠/唤醒：先起监控，60 秒后关屏
cd "$(dirname "$0")"
if [ -z "${SUDO_ASKPASS:-}" ] || [ ! -x "$SUDO_ASKPASS" ]; then
  echo "请通过外部临时 SUDO_ASKPASS 脚本运行（不要把密码写进仓库），例如："
  echo "  SUDO_ASKPASS=/tmp/askpass.sh ./test-display-sleep.sh"
  exit 1
fi
export SUDO_ASKPASS

pkill -f wake-monitor2.sh 2>/dev/null
nohup ./wake-monitor2.sh > /dev/null 2>&1 &
echo "监控已启动 (PID $!)"

BOOTARGS=$(nvram -p boot-args 2>/dev/null | sed 's/^boot-args\t//')
echo "当前 boot-args: $BOOTARGS"

echo "60 秒后关屏，请准备好：黑屏后按一下键盘，等 20 秒"
sleep 60
sudo -A pmset displaysleepnow
date "+已关屏 %T"
