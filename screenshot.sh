#!/usr/bin/env bash
# Takes a screenshot of the dev app on the Roku and prints where it went:
#   ./screenshot.sh name          a working shot, in ${TMPDIR:-/tmp}/worldtv-shots/ (not for the owner)
#   ./screenshot.sh --keep name   a shot of a test that passed, kept for the owner in
#                                 ~/Pictures/WorldTV-Roku/YYYY-MM-DD/HHMMSS-name.jpg
#   ./screenshot.sh --video URL@X,Y,W,H name
#                                 for README pictures: the Roku captures video only at low resolution (and as noise
#                                 when it's large), so a full-resolution frame of the same stream, grabbed now with
#                                 ffmpeg, goes in the video's place, fitted with black bars as the Roku draws it.
#                                 Places on the 1920x1080 screen (MainScene placePreview): preview with the menu open
#                                 1430,50,440,247; menu folded 970,50,892,501; full screen 0,0,1920,1080.
#                                 Public demo streams only.
# Only the dev app can be captured.
set -euo pipefail
cd "$(dirname "$0")"
source ./.env
dir="${TMPDIR:-/tmp}/worldtv-shots"
video=""
while [ $# -gt 1 ]; do
    case "$1" in
        --keep) dir="$HOME/Pictures/WorldTV-Roku/$(date +%F)"; shift ;;
        --video) video="$2"; shift 2 ;;
        *) break ;;
    esac
done
mkdir -p "$dir"
out="$dir/$(date +%H%M%S)-${1:-screen}.jpg"
printf 'user = "rokudev:%s"\n' "$ROKU_PASS" | curl -s --digest -K - -F mysubmit=Screenshot -F passwd= -F archive= "http://$ROKU_IP/plugin_inspect" >/dev/null
printf 'user = "rokudev:%s"\n' "$ROKU_PASS" | curl -s --digest -K - -o "$out" "http://$ROKU_IP/pkgs/dev.jpg?time=$(date +%s)"
# Only the dev app on screen can be captured: anything else answers with an error page, not a picture.
if [ "$(head -c 3 "$out" | od -An -tx1 | tr -d ' ')" != "ffd8ff" ]; then
    rm -f "$out"
    echo "No screenshot: WorldTV (dev) isn't on screen." >&2
    exit 1
fi
if [ -n "$video" ]; then
    url="${video%@*}"
    frame="$(mktemp --suffix=.png)"
    trap 'rm -f "$frame"' EXIT
    ffmpeg -loglevel error -y -i "$url" -frames:v 1 "$frame"
    python3 - "$out" "$frame" "${video##*@}" <<'EOF'
import sys
from PIL import Image
shot, frame = Image.open(sys.argv[1]).convert("RGB"), Image.open(sys.argv[2]).convert("RGB")
x, y, w, h = map(int, sys.argv[3].split(","))
scale = min(w / frame.width, h / frame.height)
fw, fh = round(frame.width * scale), round(frame.height * scale)
box = Image.new("RGB", (w, h), "black")
box.paste(frame.resize((fw, fh), Image.LANCZOS), ((w - fw) // 2, (h - fh) // 2))
shot.paste(box, (x, y))
shot.save(sys.argv[1], quality=92)
EOF
fi
echo "$out"
