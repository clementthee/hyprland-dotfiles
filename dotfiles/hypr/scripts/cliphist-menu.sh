#!/usr/bin/env bash
# =============================================================================
# cliphist-menu.sh — fuzzel picker for cliphist (Super+V)
# EN: wl-paste + cliphist store runs at Hyprland autostart.
# ES (GT): Historial del portapapeles en fuzzel — texto/imagen; chilero pa' copiar de ley, simon.
# =============================================================================
set -euo pipefail

MENU="$HOME/.config/hypr/scripts/menu.sh"

selected=$(cliphist list | "$MENU" "Portapapeles" 60 10) || exit 0
[ -z "$selected" ] && exit 0

cliphist decode <<< "$selected" | wl-copy
notify-send "Portapapeles" "Entrada copiada" 2>/dev/null || true
