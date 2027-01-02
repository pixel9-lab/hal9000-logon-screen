#!/usr/bin/env bash
# Install IBM Plex Mono system-wide so the SDDM greeter (sddm user) can resolve
# the theme's Font="IBM Plex Mono". Run with sudo; idempotent.
set -euo pipefail

SRC="$(cd "$(dirname "$0")/.." && pwd)/fonts"
DST="/usr/share/fonts/truetype/ibm-plex-mono"

if [ ! -d "$SRC" ]; then
  echo "error: $SRC not found (run from the repo, or pass a font dir)" >&2
  exit 1
fi

install -d "$DST"
install -m 644 "$SRC"/*.ttf "$DST"/
fc-cache -f "$DST" >/dev/null

# sanity: resolve as a non-root user would
if command -v runuser >/dev/null && id sddm >/dev/null 2>&1; then
  runuser -u sddm -- fc-match 'IBM Plex Mono' || true
fi
fc-match 'IBM Plex Mono'
echo "done — IBM Plex Mono installed system-wide"