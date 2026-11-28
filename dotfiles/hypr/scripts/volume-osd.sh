#!/usr/bin/env bash
# =============================================================================
# volume-osd.sh — Volume OSD (notify-send) + calls audio-volume.sh
# EN: XF86AudioRaiseVolume/LowerVolume/Mute in hyprland.lua.
# ES (GT): OSD del volumen al subir/bajar — usa audio-volume.sh; de ley pa' Jabra/USB, simon.
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ACTION="${1:?usage: volume-osd.sh up|down|mute}"

icon_for_volume() {
    local vol="$1"
    local muted="$2"
    if [ "$muted" = "true" ]; then
        printf '%s\n' "audio-volume-muted"
        return
    fi
    if [ "$vol" -lt 1 ]; then
        printf '%s\n' "audio-volume-muted"
    elif [ "$vol" -lt 33 ]; then
        printf '%s\n' "audio-volume-low"
    elif [ "$vol" -lt 66 ]; then
        printf '%s\n' "audio-volume-medium"
    else
        printf '%s\n' "audio-volume-high"
    fi
}

case "$ACTION" in
    up)
        vol=$("$SCRIPT_DIR/audio-volume.sh" up)
        muted=false
        ;;
    down)
        vol=$("$SCRIPT_DIR/audio-volume.sh" down)
        muted=false
        ;;
    mute)
        "$SCRIPT_DIR/audio-volume.sh" mute >/dev/null
        status=$("$SCRIPT_DIR/audio-volume.sh" status)
        vol=$(printf '%s' "$status" | sed -n 's/.*volume=\([0-9]*\).*/\1/p')
        muted=$(printf '%s' "$status" | sed -n 's/.*muted=\([^ ]*\).*/\1/p')
        ;;
    *)
        echo "usage: volume-osd.sh up|down|mute" >&2
        exit 1
        ;;
esac

if [ "$muted" = "true" ]; then
    vol=0
fi

icon=$(icon_for_volume "$vol" "$muted")

notify-send \
    -h "int:value:${vol}" \
    -h "string:x-canonical-private-synchronous:volume" \
    -i "$icon" \
    "Volumen" "${vol}%"
