#!/bin/sh
# Generates /etc/xray/config.json from $UUID at container start, then runs xray.
set -eu

UUID="${UUID:-}"
if [ -z "$UUID" ]; then
  UUID=$(cat /proc/sys/kernel/random/uuid)
  echo "UUID env not set, generated: $UUID" >&2
fi

mkdir -p /etc/xray
cat > /etc/xray/config.json <<EOF
{
  "log": {"loglevel": "warning"},
  "inbounds": [
    {
      "port": 8080,
      "protocol": "vless",
      "settings": {
        "clients": [{"id": "$UUID"}],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": {"path": "/tk-rail"}
      }
    }
  ],
  "outbounds": [{"protocol": "freedom", "tag": "direct"}]
}
EOF

exec /usr/local/bin/xray -config /etc/xray/config.json
