#!/usr/bin/env bash
# Super+Shift+W: open the wallpaper picker, or close it if it is open
p="$HOME/.config/driftwm/shell/picker.qml"
if qs -p "$p" ipc call picker close 2>/dev/null; then exit 0; fi
exec qs -n -p "$p"
