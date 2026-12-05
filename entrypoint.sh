#!/bin/sh
# Generates $CONFIG_DIR/config.json from $UUID at container start, then runs xray.
# Config lives in /tmp (writable for any user) so the container also starts
# when the platform runs it as non-root or with a read-only root filesystem.
set -eu

UUID="${UUID:-}"
if [ -z "$UUID" ]; then
  UUID=$(cat /proc/sys/kernel/random/uuid)
  echo "UUID env not set, generated: $UUID" >&2
fi

CONFIG_DIR="${XRAY_CONFIG_DIR:-/tmp/xray}"
mkdir -p "$CONFIG_DIR"
cat > "$CONFIG_DIR/config.json" <<EOF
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

echo "starting xray on :8080, ws /tk-rail" >&2
exec /usr/local/bin/xray -config "$CONFIG_DIR/config.json"
