#!/usr/bin/env bash
set -euo pipefail

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
WOFI_OPTS=(
    --dmenu
    --conf "$CONFIG/wofi/config"
    --style "$CONFIG/wofi/style.css"
    --width 420
    --height 320
    --location top_center
    --prompt "Sistema"
    --hide-scroll
)

menu=$'btop — monitor del sistema\nhtop — procesos\nActualizaciones (yay)\nDocker — contenedores\nLimpiar disco\nDolphin — archivos\nGamemode — estado\nCerrar'

choice=$(printf '%s\n' "$menu" | wofi "${WOFI_OPTS[@]}") || exit 0

case "$choice" in
    "btop — monitor del sistema") kitty -e btop ;;
    "htop — procesos") kitty -e htop ;;
    "Actualizaciones (yay)") kitty -e bash -c 'yay -Qu; echo; read -p "Enter para cerrar..."' ;;
    "Docker — contenedores") kitty -e bash -c 'docker ps -a; echo; read -p "Enter para cerrar..."' ;;
    "Limpiar disco") kitty -e bash -c 'bash ~/.config/hypr/scripts/cleanup-disk.sh; read -p "Enter para cerrar..."' ;;
    "Dolphin — archivos") dolphin ;;
    "Gamemode — estado")
        if command -v gamemoded >/dev/null 2>&1; then
            notify-send "Gamemode" "$(gamemoded -s 2>&1)" 2>/dev/null || gamemoded -s
        fi
        ;;
esac
