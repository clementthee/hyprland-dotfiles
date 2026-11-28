#!/usr/bin/env bash
# =============================================================================
# logout.sh — Exit Hyprland → SDDM (Super+M)
# EN: Uses uwsm stop when on hyprland-uwsm; never bare hyprctl exit (black screen).
# ES (GT): Cerrar sesion sin pantalla negra — uwsm stop si aplica; pilas con SDDM, cuate.
# =============================================================================

if [ "${DESKTOP_SESSION:-}" = "hyprland-uwsm" ] \
    || systemctl --user is-active --quiet 'wayland-wm@hyprland.desktop.service' 2>/dev/null; then
    exec uwsm stop
fi

if [ -n "${XDG_SESSION_ID:-}" ]; then
    exec loginctl terminate-session "$XDG_SESSION_ID"
fi

exec hyprctl dispatch exit
