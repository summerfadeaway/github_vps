#!/bin/bash
# 每次 Codespace 启动后自动拉起 Xray
export HOME=/home/codespace
XRAY=$HOME/xray/xray
CONF=$HOME/xray/config.json
LOG=$HOME/xray.log

# 已在运行就不重复启动
if pgrep -x xray >/dev/null 2>&1; then
  exit 0
fi

chmod +x "$XRAY"
nohup "$XRAY" run -c "$CONF" > "$LOG" 2>&1 &
