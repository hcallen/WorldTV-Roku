#!/usr/bin/env bash
# Packs the app and its license into the ZIP named: deploy.sh and the release workflow both use this.
set -euo pipefail

OUT="${1:?Usage: ./package.sh <file.zip>}"
case "$OUT" in /*) ;; *) OUT="$PWD/$OUT" ;; esac
cd "$(dirname "${BASH_SOURCE[0]}")"
rm -f "$OUT"
zip -q -r "$OUT" manifest source components images LICENSE.md
