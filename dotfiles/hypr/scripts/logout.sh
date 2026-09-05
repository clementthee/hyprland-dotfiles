#!/usr/bin/env bash
# Cierra Hyprland y vuelve al gestor de login (SDDM).
# Con uwsm NO usar hyprctl dispatch exit — deja pantalla negra.

if [ "${DESKTOP_SESSION:-}" = "hyprland-uwsm" ] \
    || systemctl --user is-active --quiet 'wayland-wm@hyprland.desktop.service' 2>/dev/null; then
    exec uwsm stop
fi

if [ -n "${XDG_SESSION_ID:-}" ]; then
    exec loginctl terminate-session "$XDG_SESSION_ID"
fi

exec hyprctl dispatch exit
