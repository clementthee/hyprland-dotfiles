#!/usr/bin/env bash
# =============================================================================
# audio-diagnose.sh — PipeWire inventory (sinks, real mics, USB profiles)
# EN: Run plain or with --test-mic (2s ffmpeg capture + level check).
# ES (GT): Chequeo completo del audio — pilas: alsa_input es mic real, *.monitor
#     no es tu voz, es eco del sink. --test-mic graba 2 segundos pa' ver si hay
#     senal; si falla, corre usb-headset-fix.sh antes de ahuevar, cuate.
# =============================================================================
set -euo pipefail

ok=0
warn=0
fail=0

section() {
    printf '\n======== %s ========\n' "$1"
}

pass() {
    printf 'OK   %s\n' "$1"
    ok=$((ok + 1))
}

note() {
    printf 'WARN %s\n' "$1"
    warn=$((warn + 1))
}

bad() {
    printf 'FAIL %s\n' "$1"
    fail=$((fail + 1))
}

if ! pactl info >/dev/null 2>&1; then
    bad "PipeWire-Pulse no responde (¿pipewire-pulse activo?)"
    exit 1
fi

section "Servicios"
for u in pipewire wireplumber pipewire-pulse; do
    if systemctl --user is-active --quiet "$u"; then
        pass "systemd --user: $u active"
    else
        bad "systemd --user: $u inactive"
    fi
done

section "Defaults"
def_sink=$(pactl get-default-sink 2>/dev/null || true)
def_source=$(pactl get-default-source 2>/dev/null || true)
printf 'Default sink:   %s\n' "${def_sink:-?}"
printf 'Default source: %s\n' "${def_source:-?}"

if [[ "${def_source:-}" == alsa_input.* ]]; then
    pass "Default source es captura hardware (alsa_input)"
elif [[ "${def_source:-}" == *monitor* ]]; then
    bad "Default source es un monitor de salida, no un micrófono"
else
    note "Default source vacío o no es alsa_input"
fi

section "Fuentes de captura (alsa_input, no monitor)"
mic_count=0
while IFS=$'\t' read -r _ name _rest; do
    [[ "$name" == alsa_input.* ]] || continue
    mic_count=$((mic_count + 1))
    desc=$(pactl list sources 2>/dev/null | awk -v target="$name" '
        $1 == "Name:" && $2 == target { found=1; next }
        found && $1 == "Description:" { $1=""; sub(/^ /,""); print; exit }
    ')
    mute=$(pactl list sources 2>/dev/null | awk -v target="$name" '
        $1 == "Name:" && $2 == target { found=1; next }
        found && $1 == "Mute:" { print $2; exit }
    ')
    printf '  - %s (%s) mute=%s\n' "${desc:-$name}" "$name" "${mute:-?}"
done < <(pactl list sources short 2>/dev/null || true)

if [ "$mic_count" -gt 0 ]; then
    pass "$mic_count fuente(s) alsa_input"
else
    bad "No hay fuentes alsa_input — perfil USB probablemente solo salida"
fi

section "Tarjetas USB (perfil activo)"
while IFS=$'\t' read -r _ card_name _driver; do
    [[ "$card_name" == alsa_card.usb-* ]] || continue
    block=$(pactl list cards 2>/dev/null | awk -v target="$card_name" '
        $1 == "Name:" && $2 == target { show=1 }
        show { print }
        show && /^$/ { exit }
    ')
    active=$(printf '%s\n' "$block" | awk -F': ' '/Active Profile:/ { print $2; exit }')
    desc=$(printf '%s\n' "$block" | awk -F': ' '/device.description =/ { gsub(/"/,"",$2); print $2; exit }')
    has_input=0
    if printf '%s\n' "$block" | grep -q "Active Profile:.*input"; then
        has_input=1
    fi
    printf '  %s\n    card: %s\n    perfil: %s\n' "${desc:-$card_name}" "$card_name" "${active:-?}"
    if [ "$has_input" -eq 1 ]; then
        pass "USB $card_name perfil con input"
    else
        bad "USB $card_name perfil sin input ($active)"
    fi
done < <(pactl list cards short 2>/dev/null || true)

section "USB (lsusb) + ALSA"
lsusb 2>/dev/null | rg -i 'audio|headset|jabra|jie.?li|sound' || true
if [ -r /proc/asound/cards ]; then
    cat /proc/asound/cards
else
    note "/proc/asound/cards no legible"
fi

section "Capturas activas (source-outputs)"
pactl list source-outputs short 2>/dev/null || true

section "wpctl status (resumen)"
wpctl status 2>/dev/null | awk '
    /^Audio$/ { a=1 }
    a && /^Video$/ { exit }
    a { print }
'

if [ "${1:-}" = "--test-mic" ]; then
    section "Prueba de captura (2 s)"
    src=$(pactl get-default-source 2>/dev/null || true)
    tmp=$(mktemp /tmp/mic-test.XXXXXX.wav)
    if [ -z "${src:-}" ] || [[ "$src" != alsa_input.* ]]; then
        bad "Sin default source alsa_input para probar"
    else
        printf 'Hablá al mic ahora…\n'
        for n in 3 2 1; do
            printf '  %s…\n' "$n"
            sleep 1
        done
        printf '  ¡Graba!\n'
    fi
    if [ -n "${src:-}" ] && [[ "$src" == alsa_input.* ]] \
        && ffmpeg -hide_banner -loglevel error -f pulse -i "$src" -t 2 -y "$tmp" 2>/dev/null && [ -s "$tmp" ]; then
        max_db=$(ffmpeg -hide_banner -i "$tmp" -af volumedetect -f null - 2>&1 | awk -F': ' '/max_volume/ { print $2; exit }' | tr -d ' dB')
        rm -f "$tmp"
        if [ -n "${max_db:-}" ] && awk -v m="$max_db" 'BEGIN { exit !(m > -45) }'; then
            pass "Señal de mic detectada (max ${max_db} dB)"
        else
            note "Captura muy baja (max ${max_db:-?} dB). TRRS combo: setup-alc222-hda.sh | alsamixer -c Generic_1 | USB fix"
        fi
    elif [ -n "${src:-}" ] && [[ "$src" == alsa_input.* ]]; then
        note "ffmpeg/pulse capture falló (¿source suspendido? Abre pwvucontrol o repite)"
        rm -f "$tmp"
    fi
fi

section "Resumen"
printf 'OK=%d WARN=%d FAIL=%d\n' "$ok" "$warn" "$fail"
printf '\nChecklist USB:\n'
printf '  1. wpctl status → Sources no vacío\n'
printf '  2. Entrada por defecto = alsa_input.* (no *.monitor)\n'
printf '  3. Tras desenchufar USB: menú Waybar → Arreglar USB (mic)\n'
printf '  4. pwvucontrol: pestaña entrada correcta, niveles al hablar\n'
if [ "$fail" -gt 0 ]; then
    printf 'Sugerencia: ~/.config/hypr/tools/audio/usb-headset-fix.sh\n'
    exit 1
fi
exit 0
