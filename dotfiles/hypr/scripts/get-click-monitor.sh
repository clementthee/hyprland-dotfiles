#!/usr/bin/env bash
# =============================================================================
# get-click-monitor.sh — Hyprland output name under cursor (or focused)
# EN: Used by PWA toggle, ddc-brightness, eww — critical for AOC vs future dual setup.
# ES (GT): Que monitor esta bajo el mouse — WhatsApp y brillo DDC dependen de esto;
#     si falla hyprctl, inventa DP-1; pilas en setup multi-monitor Zacapa-style.
# =============================================================================
set -euo pipefail

cursor_json=$(hyprctl cursorpos -j 2>/dev/null || echo "")
monitors_json=$(hyprctl monitors -j 2>/dev/null || echo "")

if [ -z "$monitors_json" ]; then
    echo "DP-1"
    exit 0
fi

if [ -n "$cursor_json" ]; then
    cx=$(printf '%s' "$cursor_json" | jq -r '.x // empty')
    cy=$(printf '%s' "$cursor_json" | jq -r '.y // empty')
    if [ -n "$cx" ] && [ -n "$cy" ]; then
        mon=$(printf '%s' "$monitors_json" | jq -r --argjson x "$cx" --argjson y "$cy" '
            .[] | select(
                .x <= $x and $x < (.x + .width) and
                .y <= $y and $y < (.y + .height)
            ) | .name' | head -1)
        if [ -n "$mon" ]; then
            printf '%s\n' "$mon"
            exit 0
        fi
    fi
fi

focused=$(printf '%s' "$monitors_json" | jq -r '.[] | select(.focused == true) | .name' | head -1)
if [ -n "$focused" ]; then
    printf '%s\n' "$focused"
    exit 0
fi

printf '%s' "$monitors_json" | jq -r '.[0].name // "DP-1"'
