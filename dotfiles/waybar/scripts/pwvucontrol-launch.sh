#!/usr/bin/env bash
# =============================================================================
# pwvucontrol-launch.sh — Flatpak or native pwvucontrol (Waybar middle-click)
# EN: PipeWire volume UI; needs xdg-run/pipewire-0 on Flatpak.
# ES (GT): Abre pwvucontrol — entrada Jabra alsa_input, no Monitor; de ley, cuate.
# =============================================================================
set -euo pipefail

APP_ID="com.saivert.pwvucontrol"

export GTK_THEME="Adwaita:dark"

if flatpak info "$APP_ID" >/dev/null 2>&1; then
    exec flatpak run "$APP_ID" "$@"
fi

if command -v pwvucontrol >/dev/null 2>&1; then
    exec pwvucontrol "$@"
fi

notify-send "Audio" "pwvucontrol no está instalado" 2>/dev/null || true
exit 1
