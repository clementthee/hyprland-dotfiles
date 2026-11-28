#!/usr/bin/env bash
# =============================================================================
# system-menu.sh — fuzzel system menu (Arch logo middle-click on Waybar)
# EN: Lock, logout, cleanup-disk, hyprctl reload, etc.
# ES (GT): Menu sistema — logout.sh, limpieza, reload Hyprland; pilas patojo, chilero.
# =============================================================================
set -euo pipefail

MENU="$HOME/.config/hypr/scripts/menu.sh"

menu=$'btop — monitor del sistema\nhtop — procesos\nSteam — biblioteca\nActualizaciones (yay)\nDocker — lazydocker\nLimpiar disco\nDolphin — archivos\nGamemode — estado\nCerrar'

choice=$(printf '%s\n' "$menu" | "$MENU" "Sistema" 36 9) || exit 0

case "$choice" in
    "btop — monitor del sistema") kitty -e btop ;;
    "htop — procesos") kitty -e htop ;;
    "Steam — biblioteca") bash ~/.config/hypr/scripts/steam_toggle.sh ;;
    "Actualizaciones (yay)") kitty -e bash -c 'yay -Qu; echo; read -p "Enter para cerrar..."' ;;
    "Docker — lazydocker") kitty -e lazydocker ;;
    "Limpiar disco") kitty -e bash -c 'bash ~/.config/hypr/scripts/cleanup-disk.sh; read -p "Enter para cerrar..."' ;;
    "Dolphin — archivos") dolphin ;;
    "Gamemode — estado")
        if command -v gamemoded >/dev/null 2>&1; then
            notify-send "Gamemode" "$(gamemoded -s 2>&1)" 2>/dev/null || gamemoded -s
        fi
        ;;
esac
