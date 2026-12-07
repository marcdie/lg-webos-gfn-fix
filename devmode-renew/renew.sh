#!/bin/bash
# Extends the LG webOS Developer Mode session. The request goes to LG's server,
# so the TV can be off. Put your session token in ~/.config/webos-devmode/token.
D="$HOME/.config/webos-devmode"
[ -s "$D/token" ] || { echo "Missing token: $D/token" >&2; exit 1; }
R=$(curl -s -m30 "https://developer.lge.com/secure/ResetDevModeSession.dev?sessionToken=$(cat "$D/token")")
echo "$(date '+%F %T') $R" >> "$D/renew.log"
if ! echo "$R" | grep -q '"result":"success"'; then
  notify-send "LG TV Developer Mode" "Renewal FAILED: $R" 2>/dev/null
  exit 1
fi
