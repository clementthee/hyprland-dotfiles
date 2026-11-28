#!/usr/bin/env bash
# =============================================================================
# steam_toggle.sh — Steam client ↔ workspace 5 (hyprland window rule steam-client)
# EN: Show/hide or focus Steam on dedicated workspace.
# ES (GT): Steam en workspace 5 — toggle pa' no perder la partida en el AOC, de ley patojo.
# =============================================================================
set -euo pipefail

STEAM_WS=5

find_steam_client() {
    hyprctl clients -j | jq -r \
        '.[] | select(.class == "steam") | .address' | head -1
}

window_workspace() {
    local addr="$1"
    hyprctl clients -j | jq -r --arg addr "$addr" \
        '.[] | select(.address == $addr) | .workspace.name'
}

focus_steam() {
    local addr="$1"
    hyprctl dispatch "hl.dsp.window.move({ workspace = ${STEAM_WS}, window = \"address:${addr}\" })"
    hyprctl dispatch "hl.dsp.focus({ workspace = ${STEAM_WS} })"
    hyprctl dispatch "hl.dsp.focus({ window = \"address:${addr}\" })"
}

launch_steam() {
    steam -silent &
    local addr=""
    for _ in $(seq 1 40); do
        sleep 0.25
        addr=$(find_steam_client)
        if [ -n "$addr" ] && [ "$addr" != "null" ]; then
            break
        fi
    done

    if [ -n "$addr" ] && [ "$addr" != "null" ]; then
        focus_steam "$addr"
    fi
}

ADDR=$(find_steam_client)

if [ -n "$ADDR" ] && [ "$ADDR" != "null" ]; then
    WS=$(window_workspace "$ADDR")
    ACTIVE_WS=$(hyprctl activeworkspace -j | jq -r '.name')

    if [ "$WS" = "$STEAM_WS" ] && [ "$ACTIVE_WS" = "$STEAM_WS" ]; then
        hyprctl dispatch "hl.dsp.window.move({ workspace = 1, window = \"address:${ADDR}\" })"
        hyprctl dispatch "hl.dsp.focus({ workspace = 1 })"
    else
        focus_steam "$ADDR"
    fi
else
    launch_steam
fi
