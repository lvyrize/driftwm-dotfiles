#!/bin/sh
# Super+/: open the Welcome guide, or close it if it's already open.
# --first-run (from autostart): open it only the very first time you log in.
d="$HOME/.config/driftwm/shell"
mark="$HOME/.local/state/driftwm-shell/welcomed"
if [ "$1" = --first-run ]; then
  [ -e "$mark" ] && exit 0
  sleep 3   # let the dock and wallpaper come up first
fi
mkdir -p "$(dirname "$mark")" && touch "$mark"
qs -p "$d/welcome.qml" ipc call welcome close 2>/dev/null && exit 0
exec qs -n -p "$d/welcome.qml"
