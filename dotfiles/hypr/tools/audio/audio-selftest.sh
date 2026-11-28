#!/usr/bin/env bash
# =============================================================================
# audio-selftest.sh — ThinkCentre ALC222 + USB: output tone + mic + codec check
# EN: Full I/O self-test after HDA model trials; runs audio-diagnose + speaker beep.
# ES (GT): Prueba entrada/salida de un jalón — tono al sink, mic con cuenta atrás,
#     y chequeo del fixup ALC222 en dmesg; si el mic sigue mudo, toca model HDA, cuate.
# Waybar: "Prueba audio E/S"
# =============================================================================
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

ok=0
warn=0
fail=0

section() { printf '\n======== %s ========\n' "$1"; }
pass() { printf 'OK   %s\n' "$1"; ok=$((ok + 1)); }
note() { printf 'WARN %s\n' "$1"; warn=$((warn + 1)); }
bad() { printf 'FAIL %s\n' "$1"; fail=$((fail + 1)); }

section "Diagnóstico PipeWire"
bash "$SCRIPT_DIR/audio-diagnose.sh" || true

section "Codec ALC222 (kernel + pins)"
if journalctl -k -b 0 2>/dev/null | rg -q 'ALC222'; then
    journalctl -k -b 0 2>/dev/null | rg 'ALC222|hdaudioC1' | tail -8
    fixup=$(journalctl -k -b 0 2>/dev/null | awk -F'fixup ' '/ALC222: picked fixup/ { print $2; exit }')
    if [ -n "${fixup:-}" ]; then
        pass "Fixup HDA activo: $fixup"
    else
        note "Fixup HDA vacío (autoconfig combo TRRS probablemente malo)"
        note "Siguiente: bash $SCRIPT_DIR/setup-alc222-hda.sh next && reboot"
    fi
else
    note "Sin líneas ALC222 en journal de este boot"
fi

codec_file=$(printf '%s\n' /proc/asound/card*/codec#* 2>/dev/null | while read -r f; do
    rg -q '0x10ec0222' "$f" 2>/dev/null && printf '%s\n' "$f" && break
done)
if [ -n "${codec_file:-}" ]; then
    printf 'Archivo: %s\n' "$codec_file"
    rg 'Node 0x(18|21|1a|1b) |Pin Default|Pin-ctls' "$codec_file" 2>/dev/null | head -16 || true
fi

if [ -r /etc/modprobe.d/90-thinkcentre-alc222.conf ]; then
    printf '\nModprobe activo:\n'
    rg -v '^\s*#' /etc/modprobe.d/90-thinkcentre-alc222.conf || true
fi

section "Prueba salida (440 Hz, ~0.8 s)"
if ! pactl info >/dev/null 2>&1; then
    bad "PipeWire no disponible"
else
    sink=$(pactl get-default-sink 2>/dev/null || true)
    if [ -z "${sink:-}" ]; then
        bad "Sin default sink"
    elif command -v ffmpeg >/dev/null 2>&1 \
        && ffmpeg -hide_banner -loglevel error -f lavfi -i "sine=frequency=440:duration=0.8" \
            -f pulse "$sink" 2>/dev/null; then
        pass "Tono enviado a $sink (¿lo oíste en el TRRS?)"
    else
        bad "No se pudo reproducir tono (¿ffmpeg instalado?)"
    fi
fi

section "Prueba entrada (mic, 2 s con cuenta atrás)"
# Re-run only mic block: full diagnose with --test-mic updates tallies via subshell — parse simply
mic_out=$(bash "$SCRIPT_DIR/audio-diagnose.sh" --test-mic 2>&1 | tail -20) || true
printf '%s\n' "$mic_out"
if printf '%s\n' "$mic_out" | rg -q 'Señal de mic detectada'; then
    pass "Captura con señal útil"
elif printf '%s\n' "$mic_out" | rg -q 'Captura muy baja'; then
    note "Mic sin señal — revisar HDA model o jack TRRS"
else
    note "Revisar bloque de captura arriba"
fi

section "Post-test (USB + frontal)"
bash "$SCRIPT_DIR/usb-headset-fix.sh" 2>/dev/null || true

section "Resultado selftest"
printf 'OK=%d WARN=%d FAIL=%d\n' "$ok" "$warn" "$fail"
if [ "$fail" -gt 0 ]; then
    exit 1
fi
exit 0
