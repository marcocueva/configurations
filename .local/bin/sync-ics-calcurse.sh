#!/usr/bin/env bash
set -euo pipefail

FEED_URL="https://raw.githubusercontent.com/marcocueva/ArtistsCalls/main/konstutlysningar.ics"
FEED_DIR="$HOME/.config/calcurse/feeds"
ICS_FILE="$FEED_DIR/remote.ics"
HASH_FILE="$FEED_DIR/remote.sha256"

mkdir -p "$FEED_DIR"
curl -fsSL "$FEED_URL" -o "$ICS_FILE.tmp"
mv "$ICS_FILE.tmp" "$ICS_FILE"

NEW_HASH=$(sha256sum "$ICS_FILE" | awk '{print $1}')
OLD_HASH=$(cat "$HASH_FILE" 2>/dev/null || true)

if [ "$NEW_HASH" != "$OLD_HASH" ]; then
  calcurse -i "$ICS_FILE"
  printf '%s\n' "$NEW_HASH" >"$HASH_FILE"
fi
