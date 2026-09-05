#!/usr/bin/env bash
set -euo pipefail

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
WOFI_OPTS=(
    --dmenu
    --conf "$CONFIG/wofi/config"
    --style "$CONFIG/wofi/style.css"
    --width 500
    --height 400
    --location top_center
    --prompt "Portapapeles"
    --hide-scroll
)

selected=$(cliphist list | wofi "${WOFI_OPTS[@]}") || exit 0
[ -z "$selected" ] && exit 0

cliphist decode <<< "$selected" | wl-copy
notify-send "Portapapeles" "Entrada copiada" 2>/dev/null || true
