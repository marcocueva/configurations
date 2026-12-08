#!/usr/bin/env bash
set -uo pipefail

declare -A FEEDS=(
  ["calls"]="https://raw.githubusercontent.com/marcocueva/ArtistsCalls/main/konstutlysningar_no_alarms.ics"
  ["google"]="https://calendar.google.com/calendar/u/0?cid=Y3VldmEubWFyY29AZ21haWwuY29t"
  ["outlook"]="https://outlook.live.com/owa/calendar/655860e4-1383-4d29-b676-8e1f00004ca4/74d20a8f-7e40-41ea-8488-6bceda9ea853/cid-B9DC825DBD319EBF/calendar.ics"
  ["icloud"]="https://p127-caldav.icloud.com/published/2/MjA3MTUxMDQzMjUyMDcxNVHCOquq-9jIvdc0TO4mpZF7zjCiLP6wIeDyIQZVCSxwyiE_iCWjkB_qT8oGVwkmKh-esyfFh6SQaa1Qi8-mQD4"
)

FEED_DIR="$HOME/.config/calcurse/feeds"
PARTS_DIR="$FEED_DIR/parts"
COMBINED_ICS="$FEED_DIR/remote.ics"
COMBINED_HASH="$FEED_DIR/remote.sha256"
TODAY="$(date +%Y%m%d)"

mkdir -p "$PARTS_DIR"

any_feed_updated=0

for name in "${!FEEDS[@]}"; do
  url="${FEEDS[$name]}"
  part_ics="$PARTS_DIR/${name}.ics"
  part_tmp="$PARTS_DIR/${name}.ics.tmp"
  part_hash="$PARTS_DIR/${name}.sha256"

  if ! curl -fsSL --connect-timeout 10 --max-time 30 "$url" -o "$part_tmp"; then
    rm -f "$part_tmp"
    printf 'Warning: failed to fetch %s (%s); keeping cached copy if available.\n' "$name" "$url" >&2
    continue
  fi

  mv "$part_tmp" "$part_ics"

  new_hash=$(sha256sum "$part_ics" | awk '{print $1}')
  old_hash=$(cat "$part_hash" 2>/dev/null || true)

  if [ "$new_hash" != "$old_hash" ]; then
    printf '%s\n' "$new_hash" >"$part_hash"
    any_feed_updated=1
  fi
done

{
  printf 'BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//calcurse-feed-combiner//EN\r\n'
  for part_ics in "$PARTS_DIR"/*.ics; do
    [ -e "$part_ics" ] || continue
    awk -v cutoff="$TODAY" '
      BEGIN { in_ev = 0; buf = ""; start_ymd = "" }
      /^BEGIN:VEVENT/ {
        in_ev = 1
        buf = ""
        start_ymd = ""
      }
      in_ev {
        line = $0
        sub(/\r$/, "", line)
        buf = buf line "\r\n"

        if (line ~ /^DTSTART([;:]|$)/) {
          val = line
          sub(/^[^:]*:/, "", val)
          gsub(/[^0-9]/, "", val)
          if (length(val) >= 8) {
            start_ymd = substr(val, 1, 8)
          }
        }
      }
      /^END:VEVENT/ && in_ev {
        in_ev = 0
        if (start_ymd != "" && start_ymd >= cutoff) {
          printf "%s", buf
        }
        buf = ""
        start_ymd = ""
      }
    ' "$part_ics"
  done
  printf 'END:VCALENDAR\r\n'
} >"${COMBINED_ICS}.tmp"

mv "${COMBINED_ICS}.tmp" "$COMBINED_ICS"

new_combined_hash=$(sha256sum "$COMBINED_ICS" | awk '{print $1}')
old_combined_hash=$(cat "$COMBINED_HASH" 2>/dev/null || true)

if [ "$any_feed_updated" -eq 1 ] && [ "$new_combined_hash" != "$old_combined_hash" ]; then
  calcurse -i "$COMBINED_ICS"
  printf '%s\n' "$new_combined_hash" >"$COMBINED_HASH"
fi
