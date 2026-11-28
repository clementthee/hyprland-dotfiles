#!/usr/bin/env bash
# =============================================================================
# browser-mic-stereo.sh — Virtual stereo mic for picky web recorders (mono Jabra)
# EN: null-sink + loopback → browser-mic-sink.monitor as default source; --off undo.
# ES (GT): Algunos formularios web se ahuevan con mono — esto inventa estereo
#     virtual pa' Vivaldi; max chilero cuando el timer se queda en 00:00 pero
#     pwvucontrol si ve entrada. --off regresa al Jabra normal, de ley.
# =============================================================================
set -euo pipefail

STATE="${XDG_STATE_HOME:-$HOME/.local/state}/browser-mic-stereo"
SINK_NAME="browser-mic-sink"
MONITOR="${SINK_NAME}.monitor"

cleanup_stereo() {
    pactl list modules short 2>/dev/null | while read -r mid rest; do
        case "$rest" in
            module-loopback*source="${MASTER:-}"*|module-loopback*source=alsa_input*)
                if echo "$rest" | grep -q "sink=${SINK_NAME}"; then
                    pactl unload-module "$mid" 2>/dev/null || true
                fi
                ;;
            module-null-sink*sink_name=${SINK_NAME}*)
                pactl unload-module "$mid" 2>/dev/null || true
                ;;
        esac
    done
    pactl list modules short 2>/dev/null | awk -v s="$SINK_NAME" '
        $0 ~ s { print $1 }
    ' | while read -r mid; do
        [ -n "$mid" ] && pactl unload-module "$mid" 2>/dev/null || true
    done
    rm -f "$STATE"
}

if [ "${1:-}" = "--off" ]; then
    cleanup_stereo
    bash "${XDG_CONFIG_HOME:-$HOME/.config}/hypr/tools/audio/usb-headset-fix.sh" >/dev/null 2>&1 || true
    echo "Mic estéreo virtual desactivado; default USB restaurado."
    exit 0
fi

MASTER="${2:-}"
if [ -z "$MASTER" ]; then
    MASTER=$(pactl get-default-source 2>/dev/null || true)
fi
if [[ "$MASTER" == "${MONITOR}" ]]; then
    MASTER=$(pactl list sources short 2>/dev/null | awk '$2 ~ /^alsa_input\.usb-/ { print $2; exit }')
fi
if [[ "$MASTER" != alsa_input.* ]]; then
    MASTER=$(pactl list sources short 2>/dev/null | awk '$2 ~ /^alsa_input\.usb-/ { print $2; exit }')
fi
if [ -z "${MASTER:-}" ]; then
    echo "No hay alsa_input USB para el loopback." >&2
    exit 1
fi

cleanup_stereo

if ! pactl load-module module-null-sink \
    sink_name="$SINK_NAME" \
    sink_properties="device.description=BrowserMicStereo" \
    channels=2 >/dev/null 2>&1; then
    echo "No se pudo crear null-sink (pipewire-pulse)." >&2
    exit 1
fi

if ! pactl load-module module-loopback \
    source="$MASTER" \
    sink="$SINK_NAME" \
    latency_msec=50 >/dev/null 2>&1; then
    cleanup_stereo
    echo "No se pudo crear loopback desde $MASTER" >&2
    exit 1
fi

pactl set-default-source "$MONITOR"
mkdir -p "$(dirname "$STATE")"
printf 'master=%s\nmonitor=%s\n' "$MASTER" "$MONITOR" >"$STATE"

echo "Default source: $MONITOR (loopback desde $MASTER)"
echo "Reinicia Vivaldi o cierra pestañas que usen el mic para aplicar PULSE_SOURCE."
