#!/usr/bin/env bash
# updates.sh — run by updates-check.timer (not by waybar). Writes a JSON cache and
# pokes waybar with SIGRTMIN+8; waybar just `cat`s the cache (see custom/updates).
set -u
OUT="${XDG_CACHE_HOME:-$HOME/.cache}/waybar-updates.json"
repo=$(checkupdates 2>/dev/null | wc -l)
aur=0
command -v yay >/dev/null 2>&1 && aur=$(yay -Qua 2>/dev/null | wc -l)
total=$((repo + aur))
if [ "$total" -eq 0 ]; then
    printf '{"text":"","tooltip":"Sistema actualizado","class":"updated"}\n' >"$OUT.tmp"
else
    printf '{"text":"󰚰 %s","tooltip":"%s repo + %s AUR — clic: ver | clic der: actualizar","class":"updates-pending"}\n' "$total" "$repo" "$aur" >"$OUT.tmp"
fi
mv "$OUT.tmp" "$OUT"
pkill -RTMIN+8 -x waybar || true
