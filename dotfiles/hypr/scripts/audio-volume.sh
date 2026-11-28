#!/usr/bin/env bash
# =============================================================================
# audio-volume.sh — PipeWire sink volume (active app or default)
# EN: Used by Waybar volume-mute.sh; get|set|up|down|mute|status|sink.
# ES (GT): Volumen de salida — agarra el sink donde suena musica o el default;
#     pa' auricular USB/Jabra sin ahuevar; Waybar lo llama al mute, simon.
# =============================================================================
set -euo pipefail

normalize_volume() {
    local value="${1:-0}"
    value="${value//,/}"
    value="${value//%/}"
    awk -v v="$value" 'BEGIN {
        v = int(v + 0.5);
        if (v < 0) v = 0;
        if (v > 100) v = 100;
        print v;
    }'
}

active_sink() {
    local input_line sink_index sink_name default

    input_line=$(pactl list sink-inputs short 2>/dev/null | awk '$0 !~ /SUSPENDED/ { print; exit }')
    if [ -n "${input_line:-}" ]; then
        sink_index=$(printf '%s' "$input_line" | awk '{print $2}')
        sink_name=$(pactl list sinks short 2>/dev/null | awk -v idx="$sink_index" '$1 == idx { print $2; exit }')
        if [ -n "${sink_name:-}" ]; then
            printf '%s\n' "$sink_name"
            return 0
        fi
    fi

    default=$(pactl get-default-sink 2>/dev/null || true)
    if [ -n "${default:-}" ]; then
        printf '%s\n' "$default"
        return 0
    fi

    printf '@DEFAULT_AUDIO_SINK@\n'
}

volume_to_pct() {
    local raw="$1"
    awk -v v="$raw" 'BEGIN {
        if (v <= 1) printf "%.0f", v * 100;
        else printf "%.0f", v;
    }'
}

get_volume_pct() {
    local sink raw
    sink=$(active_sink)

    if [[ "$sink" == @*@ ]]; then
        raw=$(wpctl get-volume "$sink" 2>/dev/null | awk '{print $NF}' | tr -d '%') || raw=""
        if [ -z "${raw:-}" ]; then
            raw=$(wpctl get-volume "$sink" 2>/dev/null | awk '{print $1}' | tr -d '%') || raw=""
        fi
    else
        raw=$(pactl get-sink-volume "$sink" 2>/dev/null | grep -oE '[0-9]+%' | head -1 | tr -d '%')
        if [ -n "${raw:-}" ]; then
            printf '%s\n' "$raw"
            return 0
        fi
        echo "50"
        return 0
    fi

    [ -n "${raw:-}" ] || { echo "50"; return 0; }
    volume_to_pct "$raw"
}

is_muted() {
    local sink
    sink=$(active_sink)

    if [[ "$sink" == @*@ ]]; then
        wpctl get-volume "$sink" 2>/dev/null | grep -q '\[MUTED\]'
        return
    fi

    pactl get-sink-mute "$sink" 2>/dev/null | awk '{print $2}' | grep -qi yes
}

set_volume_on_sink() {
    local sink="$1"
    local value="$2"

    if [[ "$sink" == @*@ ]]; then
        wpctl set-volume -l 1.0 "$sink" "${value}%"
    else
        pactl set-sink-volume "$sink" "${value}%"
    fi
}

adjust_volume_on_sink() {
    local sink="$1"
    local delta="$2"

    if [[ "$sink" == @*@ ]]; then
        if [ "$delta" -gt 0 ]; then
            wpctl set-volume -l 1.0 "$sink" "${delta}%+"
        else
            wpctl set-volume "$sink" "$((delta * -1))%-"
        fi
    else
        if [ "$delta" -gt 0 ]; then
            pactl set-sink-volume "$sink" "+${delta}%"
        else
            pactl set-sink-volume "$sink" "-$((delta * -1))%"
        fi
    fi
}

toggle_mute_on_sink() {
    local sink="$1"

    if [[ "$sink" == @*@ ]]; then
        wpctl set-mute "$sink" toggle
    else
        pactl set-sink-mute "$sink" toggle
    fi
}

set_volume() {
    local value sink
    value=$(normalize_volume "$1")
    sink=$(active_sink)
    set_volume_on_sink "$sink" "$value"
    printf '%s\n' "$value"
}

adjust_volume_up() {
    local sink
    sink=$(active_sink)
    adjust_volume_on_sink "$sink" 5
    get_volume_pct
}

adjust_volume_down() {
    local sink
    sink=$(active_sink)
    adjust_volume_on_sink "$sink" -5
    get_volume_pct
}

toggle_mute() {
    local sink
    sink=$(active_sink)
    toggle_mute_on_sink "$sink"
}

print_status() {
    local vol muted sink
    sink=$(active_sink)
    vol=$(get_volume_pct)
    if is_muted; then
        muted=true
    else
        muted=false
    fi
    printf 'sink=%s volume=%s muted=%s\n' "$sink" "$vol" "$muted"
}

ACTION="${1:-get}"

case "$ACTION" in
    get)
        get_volume_pct
        ;;
    set)
        set_volume "${2:-0}"
        ;;
    up)
        adjust_volume_up
        ;;
    down)
        adjust_volume_down
        ;;
    mute)
        toggle_mute
        get_volume_pct
        ;;
    status)
        print_status
        ;;
    sink)
        active_sink
        ;;
    *)
        echo "usage: audio-volume.sh get|set N|up|down|mute|status|sink" >&2
        exit 1
        ;;
esac
