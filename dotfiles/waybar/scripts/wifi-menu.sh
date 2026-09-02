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
    --prompt "Red"
    --hide-scroll
    --insensitive
)

wofi_pass() {
    wofi --dmenu --password \
        --conf "$CONFIG/wofi/config" \
        --style "$CONFIG/wofi/style.css" \
        --width 400 \
        --height 120 \
        --location top_center \
        --prompt "Contraseña WiFi" \
        --hide-scroll
}

wifi_device() {
    nmcli -t -f DEVICE,TYPE device status | awk -F: '$2 == "wifi" { print $1; exit }'
}

DEV="$(wifi_device)"
if [ -z "$DEV" ]; then
    notify-send "Red" "No se encontró adaptador WiFi" 2>/dev/null || true
    exit 1
fi

if ! nmcli radio wifi | grep -q enabled; then
    choice=$(printf '%s\n' "Activar WiFi" | wofi "${WOFI_OPTS[@]}") || exit 0
    if [ "$choice" = "Activar WiFi" ]; then
        nmcli radio wifi on
        notify-send "Red" "WiFi activado" 2>/dev/null || true
    fi
    exit 0
fi

nmcli device wifi rescan ifname "$DEV" 2>/dev/null || true
sleep 0.8

menu="Desactivar WiFi"

while IFS=: read -r inuse ssid signal security; do
    [ -z "$ssid" ] && continue
    prefix=""
    [ "$inuse" = "*" ] && prefix="* "
    lock=""
    [ -n "$security" ] && [ "$security" != "--" ] && lock=" 🔒"
    menu+=$'\n'"${prefix}${ssid}  (${signal}%)${lock}"
done < <(nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY device wifi list ifname "$DEV" 2>/dev/null)

selected=$(printf '%s\n' "$menu" | wofi "${WOFI_OPTS[@]}") || exit 0

if [ "$selected" = "Desactivar WiFi" ]; then
    nmcli radio wifi off
    notify-send "Red" "WiFi desactivado" 2>/dev/null || true
    exit 0
fi

ssid=$(printf '%s\n' "$selected" | sed -E 's/^\* //; s/  \([0-9]+%\).*//')
[ -z "$ssid" ] && exit 0

if nmcli -t -f NAME connection show 2>/dev/null | grep -Fxq "$ssid"; then
    nmcli connection up "$ssid" && notify-send "Red" "Conectado a $ssid" 2>/dev/null || true
    exit 0
fi

if nmcli device wifi connect "$ssid" ifname "$DEV" 2>/dev/null; then
    notify-send "Red" "Conectado a $ssid" 2>/dev/null || true
    exit 0
fi

password=$(wofi_pass) || exit 0
[ -z "$password" ] && exit 0

if nmcli device wifi connect "$ssid" password "$password" ifname "$DEV"; then
    notify-send "Red" "Conectado a $ssid" 2>/dev/null || true
else
    notify-send "Red" "No se pudo conectar a $ssid" 2>/dev/null || true
fi
