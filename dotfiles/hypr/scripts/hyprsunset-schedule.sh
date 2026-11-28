#!/usr/bin/env bash
# =============================================================================
# hyprsunset-schedule.sh — Auto blue-light filter 20:00–07:00 (hyprland autostart)
# EN: Toggles hyprsunset based on hour; state in XDG_RUNTIME_DIR.
# ES (GT): Filtro nocturno automatico — menos aguante a la vista en el AOC, de ley patojo.
# =============================================================================
set -euo pipefail

STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/hyprsunset.state"
HOUR=$(date +%H)

should_be_on=false
if [ "$HOUR" -ge 20 ] || [ "$HOUR" -lt 7 ]; then
    should_be_on=true
fi

is_on=false
pgrep -x hyprsunset >/dev/null 2>&1 && is_on=true

if $should_be_on && ! $is_on; then
    hyprsunset --temperature 4500 &
    echo "auto" > "$STATE_FILE"
elif ! $should_be_on && $is_on && [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "auto" ]; then
    pkill -x hyprsunset 2>/dev/null || true
    rm -f "$STATE_FILE"
fi
