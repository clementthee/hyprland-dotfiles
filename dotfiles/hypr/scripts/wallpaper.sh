#!/usr/bin/env bash
# wallpaper.sh — change wallpaper ONCE and exit (no loop).
# Triggered by wallpaper.timer (every 5 min) and by Super+W.
# flock prevents overlapping runs if both fire together.
set -eu

DIR="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
LOG="${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper.log"
LOCK="${XDG_RUNTIME_DIR:-/tmp}/wallpaper.lock"

exec 9>"$LOCK"
flock -n 9 || exit 0

log() { printf '[%(%F %T)T] %s\n' -1 "$*" >>"$LOG"; }

# keep the log small
if [ -f "$LOG" ] && [ "$(stat -c %s "$LOG")" -gt 262144 ]; then
    tail -n 100 "$LOG" >"$LOG.tmp" && mv "$LOG.tmp" "$LOG"
fi

# daemon is started by hyprland.lua; only wait briefly (login race)
for _ in 1 2 3 4 5 6 7 8 9 10; do
    awww query >/dev/null 2>&1 && break
    sleep 0.5
done
awww query >/dev/null 2>&1 || { log "ERROR: awww-daemon not running"; exit 1; }

pic=$(find "$DIR" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' -o -iname '*.webp' \) | shuf -n1)
[ -n "$pic" ] || { log "WARN: no wallpapers in $DIR"; exit 0; }

awww img "$pic" --transition-type center || { log "ERROR: awww img failed: $pic"; exit 1; }
wal -i "$pic" -n -q -o "$HOME/.config/hypr/scripts/wal-post.sh" || log "WARN: wal failed: $pic"
log "OK $pic"
