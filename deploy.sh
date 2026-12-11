#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$DIR/.env" ]; then
    # shellcheck disable=SC1091
    source "$DIR/.env"
fi

ROKU_IP="${ROKU_IP:?Set ROKU_IP in .env or environment}"
ROKU_PASS="${ROKU_PASS:?Set ROKU_PASS in .env or environment}"
PKG="$DIR/worldtv-roku.zip"

echo "Packaging $PKG..."
rm -f "$PKG"
(cd "$DIR" && zip -q -r "$PKG" manifest source components images)

echo "Returning Roku to Home screen..."
curl -s -d "" "http://$ROKU_IP:8060/keypress/Home" >/dev/null 2>&1 || true
sleep 0.5

echo "Deploying to http://$ROKU_IP..."
PASS_ESC="${ROKU_PASS//\\/\\\\}"
PASS_ESC="${PASS_ESC//\"/\\\"}"
RESP=$(printf 'user = "rokudev:%s"\n' "$PASS_ESC" | curl -fsS --digest -K - \
    -F "mysubmit=Install" \
    -F "archive=@$PKG" \
    "http://$ROKU_IP/plugin_install")

if echo "$RESP" | grep -qi "Install Success\|Identical to previous version"; then
    echo "Deploy succeeded!"
else
    echo "$RESP" | grep -iE "font color|message|error" | head -n 5 || echo "$RESP" | head -n 20
    exit 1
fi
