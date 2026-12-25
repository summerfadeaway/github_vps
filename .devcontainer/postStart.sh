#!/bin/bash
# Codespace 启动后自动部署并拉起 Xray（缺失则重装）
export HOME=/home/codespace
XRAY=$HOME/xray/xray
CONF=$HOME/xray/config.json
LOG=$HOME/xray.log
XRAY_VER=1.8.24
UUID=e5341897-9049-4a0a-ae10-624505615f44
PORT=24834

# 已在运行就不重复启动
if pgrep -x xray >/dev/null 2>&1; then
  exit 0
fi

mkdir -p "$HOME/xray"

# 二进制缺失则下载安装
if [ ! -x "$XRAY" ]; then
  cd "$HOME/xray"
  curl -L -o xray.zip "https://github.com/XTLS/Xray-core/releases/download/v${XRAY_VER}/Xray-linux-64.zip"
  unzip -o xray.zip xray
  chmod +x "$XRAY"
fi

# 写入配置
cat > "$CONF" <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [{
    "port": 24834,
    "protocol": "vless",
    "settings": {
      "clients": [{ "id": "e5341897-9049-4a0a-ae10-624505615f44", "flow": "" }],
      "decryption": "none"
    },
    "streamSettings": { "network": "ws", "wsSettings": { "path": "/" } },
    "sniffing": { "enabled": true, "destOverride": ["http", "tls"] }
  }],
  "outbounds": [ { "protocol": "freedom" }, { "protocol": "blackhole" } ]
}
EOF

nohup "$XRAY" run -c "$CONF" > "$LOG" 2>&1 &
