#!/bin/sh
# At login: open every app driftwm restored as a placeholder (a "suspended" window from last
# session), instead of waiting for a click on each one. Each opens in its saved spot.
# Run from driftwm's autostart. With an argument, only placeholders whose app_id contains it.
ids() {
  driftwm msg --json state 2>/dev/null | python3 -c '
import json, sys
f = sys.argv[1].lower()
s = json.load(sys.stdin)["Ok"]["State"]
for w in s["windows"]:
    if w.get("suspended") and f in (w.get("app_id") or "").lower():
        print(w["id"])' "${1:-}"
}
# the restored session can land a moment after autostart runs: wait up to ~10 s for it
i=0; list=$(ids "$1")
while [ -z "$list" ] && [ $i -lt 20 ]; do sleep 0.5; i=$((i+1)); list=$(ids "$1"); done
for id in $list; do
  driftwm msg relaunch --id "$id"
  sleep 0.3
done
