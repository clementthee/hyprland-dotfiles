#!/usr/bin/env bash
set -euo pipefail

APP_ID="${1:?app-id requerido}"
SPECIAL_WS="${2:?special workspace requerido}"

APP_CMD="/opt/vivaldi/vivaldi --profile-directory=Default --app-id=${APP_ID}"

find_window() {
    hyprctl clients -j | jq -r --arg id "$APP_ID" \
        '.[] | select(.class | contains($id)) | .address' | head -1
}

window_workspace() {
    local addr="$1"
    hyprctl clients -j | jq -r --arg addr "$addr" \
        '.[] | select(.address == $addr) | .workspace.name'
}

move_to_special() {
    local addr="$1"
    hyprctl dispatch "hl.dsp.window.move({ workspace = \"special:${SPECIAL_WS}\", window = \"address:${addr}\" })"
}

toggle_special() {
    hyprctl dispatch "hl.dsp.workspace.toggle_special(\"${SPECIAL_WS}\")"
}

ADDR=$(find_window)

if [ -n "$ADDR" ] && [ "$ADDR" != "null" ]; then
    WS=$(window_workspace "$ADDR")
    if [ "$WS" != "special:${SPECIAL_WS}" ]; then
        move_to_special "$ADDR"
    fi
    toggle_special
else
    $APP_CMD &

    for _ in $(seq 1 20); do
        sleep 0.2
        ADDR=$(find_window)
        if [ -n "$ADDR" ] && [ "$ADDR" != "null" ]; then
            break
        fi
    done

    if [ -n "$ADDR" ] && [ "$ADDR" != "null" ]; then
        move_to_special "$ADDR"
        toggle_special
    fi
fi
