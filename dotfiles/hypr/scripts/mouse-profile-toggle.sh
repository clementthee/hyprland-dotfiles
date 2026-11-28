#!/usr/bin/env bash
# =============================================================================
# mouse-profile-toggle.sh — Switch Hyprland mouse accel profile (Super+Shift+I)
# EN: Toggles flat vs adaptive accel via hl.config eval (not hyprctl keyword).
# ES (GT): Perfil del mouse inalambrico — flat/adaptive al tiro; pa' gaming o office, chilero.
# =============================================================================
set -euo pipefail

STATE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/hypr-mouse-profile"

apply_profile() {
    hyprctl eval "return hl.config({ input = { accel_profile = '$1', sensitivity = $2 } })" >/dev/null
}

if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "gaming" ]; then
    apply_profile "adaptive" 0
    echo "general" > "$STATE_FILE"
    notify-send "Mouse profile" "General (adaptive, sensitivity 0)" 2>/dev/null || true
else
    apply_profile "flat" -0.5
    echo "gaming" > "$STATE_FILE"
    notify-send "Mouse profile" "Gaming (flat, sensitivity -0.5)" 2>/dev/null || true
fi
