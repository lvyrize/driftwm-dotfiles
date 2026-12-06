#!/usr/bin/env bash
# walls-apply.sh <file> <original|cream|teal|ascii>   set a wallpaper on driftwm
# walls-apply.sh restore                        re-start a live wallpaper after login
conf="$HOME/.config/driftwm/config.toml"
state="$HOME/.cache/driftwm-walls/live"
out_dir="$HOME/Pictures/Wallpapers/dithered"

live_start() {
  command -v mpvpaper >/dev/null || { echo "ERR Live wallpapers need mpvpaper (yay -S mpvpaper)"; exit 1; }
  pkill -x mpvpaper
  setsid -f mpvpaper -o "no-audio loop hwdec=auto panscan=1.0" '*' "$1" >/dev/null 2>&1
}

if [ "$1" = restore ]; then
  [ -f "$state" ] && live_start "$(cat "$state")"
  exit 0
fi

src=$1; style=${2:-original}
# the screen's size, so converted wallpapers match it exactly (1920x1080 if driftwm can't say)
size=$(driftwm msg --json state 2>/dev/null | python3 -c 'import json,sys
s=json.load(sys.stdin)["Ok"]["State"]; o=[o for o in s["outputs"] if o.get("active")] or s["outputs"]
print("%dx%d" % tuple(o[0]["size"]))' 2>/dev/null) || size=1920x1080
[ -n "$size" ] || size=1920x1080
case "${src,,}" in
  *.mp4|*.webm|*.mkv|*.mov|*.gif)
    live_start "$src"; echo "$src" > "$state"; echo "OK $src"; exit 0 ;;
esac

# remember the original picture: wallpaper-coloured themes are taken from it, not from the
# dithered/ASCII copy (which is drawn in the theme's colours and would feed back into it)
mkdir -p "$HOME/.cache/driftwm-walls"; printf '%s' "$src" > "$HOME/.cache/driftwm-walls/source"
"$(dirname "$0")/theme.py" --refresh >/dev/null 2>&1   # re-theme first, so ASCII is drawn in the new colours

case $style in
  cream) dark='#000000'; light='#fdf5c9' ;;
  teal)  dark='#0a1a1a'; light='#5fd4c4' ;;
  *)     dark= ;;
esac
if [ "$style" = ascii ]; then
  # characters in the current theme's colours (re-rendered each time, the theme may have changed)
  mkdir -p "$out_dir"
  n=$(basename "$src"); final="$out_dir/${n%.*}-ascii.png"
  read -r fg bg < <(python3 -c 'import json,os;t=json.load(open(os.path.expanduser("~/.config/driftwm/shell/theme.json")));print(t.get("accent") or t["fg"],t["bg"])' 2>/dev/null || echo "#fdf5c9 #0c0c0a")
  # letter size from Settings (ASCII_SIZE overrides it, so the panel can re-render before the file is saved)
  size=${ASCII_SIZE:-$(python3 -c 'import json,os;print(json.load(open(os.path.expanduser("~/.config/driftwm/shell/settings.json"))).get("asciiSize","fine"))' 2>/dev/null)}
  case $size in   # letter px, drawn at 2x then shrunk so small letters stay smooth
    small) px=7 ;; medium) px=9 ;; large) px=12 ;; *) px=5 ;;
  esac
  WALL_SIZE=$size python3 -I "$(dirname "$0")/walls-ascii.py" "$src" "$final" "$fg" "$bg" "$px" 2 || { echo "ERR Could not convert this image"; exit 1; }
elif [ -n "$dark" ]; then
  mkdir -p "$out_dir"
  n=$(basename "$src"); final="$out_dir/${n%.*}-$style.png"
  [ -f "$final" ] || magick "${src}[0]" -resize "$size^" -gravity center -extent "$size" \
      -colorspace Gray -normalize -sigmoidal-contrast 6,50% -ordered-dither o8x8 \
      +level-colors "$dark","$light" "$final" || { echo "ERR Could not dither this image"; exit 1; }
else
  final=$src
fi

pkill -x mpvpaper; rm -f "$state"
esc=$(printf '%s' "$final" | sed 's/[&|\\]/\\&/g')
sed -i "s|^path = .*# wallpaper$|path = \"$esc\"  # wallpaper|" "$conf"
driftwm msg action reload-config >/dev/null
echo "OK $final"
