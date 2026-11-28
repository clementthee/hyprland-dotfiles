#!/usr/bin/env bash
# =============================================================================
# ddc-brightness.sh — External monitor brightness via ddcutil (I2C)
# EN: Maps HDMI-A-1 / DP-1 to ddcutil display id; uses get-click-monitor.sh.
# ES (GT): Brillo del monitor externo — AOC en HDMI-A-1; ThinkCentre M75q; si no responde,
#     corre ddcutil detect, hermano de oriente/altiplano; pilas con permisos i2c.
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

get_display() {
    local mon
    mon=$("$SCRIPT_DIR/get-click-monitor.sh")
    case "$mon" in
        HDMI-A-1) echo 1 ;;
        DP-1) echo 2 ;;
        *)
            case "$(hyprctl monitors -j 2>/dev/null | jq -r '.[0].name // empty')" in
                HDMI-A-1) echo 1 ;;
                DP-1) echo 2 ;;
                *) echo 1 ;;
            esac
            ;;
    esac
}

read_brightness() {
    local display="$1"
    ddcutil getvcp 10 -d "$display" 2>/dev/null \
        | sed -n 's/.*current value = *\([0-9]*\).*/\1/p' \
        | head -1
}

cmd_get() {
    local display value
    display=$(get_display)
    value=$(read_brightness "$display")
    [ -n "${value:-}" ] || { echo "50"; exit 0; }
    printf '%s' "$value"
}

cmd_set() {
    local value="$1"
    local display
    display=$(get_display)
    ddcutil setvcp 10 "$value" -d "$display" 2>/dev/null || true
}

cmd_adjust() {
    local delta="$1"
    local display current next
    display=$(get_display)
    current=$(read_brightness "$display")
    [ -n "${current:-}" ] || current=50
    next=$((current + delta))
    [ "$next" -lt 0 ] && next=0
    [ "$next" -gt 100 ] && next=100
    ddcutil setvcp 10 "$next" -d "$display" 2>/dev/null || true
    printf '%s' "$next"
}

case "${1:-get}" in
    get) cmd_get ;;
    set) cmd_set "${2:-50}" ;;
    up) cmd_adjust 5 ;;
    down) cmd_adjust -5 ;;
    display) get_display ;;
    *) echo "usage: ddc-brightness.sh get|set VALUE|up|down|display" >&2; exit 1 ;;
esac
