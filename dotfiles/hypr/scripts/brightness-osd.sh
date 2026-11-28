#!/usr/bin/env bash
# =============================================================================
# brightness-osd.sh — On-screen brightness hint (notify-send, no EWW)
# EN: Bound to XF86MonBrightnessUp/Down in hyprland.lua.
# ES (GT): Brillo con notificacion — teclas Fn; AOC HDMI-A-1 + ddc-brightness aparte, cuate.
# =============================================================================
set -euo pipefail

ACTION="${1:?usage: brightness-osd.sh up|down}"
DDC="$HOME/.config/hypr/scripts/ddc-brightness.sh"

case "$ACTION" in
    up) value=$("$DDC" up) ;;
    down) value=$("$DDC" down) ;;
    *)
        echo "usage: brightness-osd.sh up|down" >&2
        exit 1
        ;;
esac

notify-send \
    -h "int:value:${value}" \
    -h "string:x-canonical-private-synchronous:brightness" \
    -i "display-brightness" \
    "Brillo" "${value}%"
