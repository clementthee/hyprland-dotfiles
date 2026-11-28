#!/usr/bin/env bash
# =============================================================================
# browser-mic-test.sh — Vivaldi WebRTC mic vs PipeWire (OBS works, web doesn't?)
# EN: --watch 15s while you click Record; --vocaroo / --settings open test URLs.
# ES (GT): Si OBS si agarra el Jabra pero el formulario web no graba, aca ves si
#     Vivaldi abre stream Pulse — sin stream = permiso bloqueado o AdBlock, puchica.
#     Oriente y altiplano: probá vocaroo primero; si ahi si, el ATS es el cuete.
# =============================================================================
set -euo pipefail

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

section() { printf '\n=== %s ===\n' "$1"; }

print_permissions_hint() {
    section "Permisos Vivaldi (formulario web)"
    cat <<'EOF'
1. Abre vivaldi://settings/content/microphone
   - Global: "Preguntar" o "Permitir sitios que visito"
   - Añade el dominio EXACTO del formulario (candado en la barra de URL → Micrófono → Permitir)

2. Si el formulario está en un iframe, el permiso puede ser del subdominio (F12 → Consola al pulsar Record):
   - NotAllowedError → permiso denegado o bloqueador
   - NotFoundError → no hay dispositivo / default source incorrecto
   - NotReadableError → dispositivo ocupado o driver

3. Prueba sin bloqueadores en ese sitio (Vivaldi AdBlock / extensiones).

4. Control: https://vocaroo.com (ya permitido en tu perfil) — si graba ahí, el fallo es del dominio del empleo o su widget.

5. Plan B: grabar en OBS/vocaroo y subir archivo si el ATS lo permite.
EOF
}

browser_streams() {
    pactl list source-outputs 2>/dev/null | awk '
        /^Source Output #/ { block=$0; buf=block "\n"; next }
        block {
            buf = buf $0 "\n"
            if ($0 ~ /^$/) {
                if (buf ~ /application\.process\.binary = "vivaldi"/ ||
                    buf ~ /application\.name = "Vivaldi/ ||
                    buf ~ /application\.process\.binary = "chrome"/) {
                    print buf
                }
                block=""; buf=""
            }
        }
    '
}

case "${1:-}" in
    --vocaroo)
        exec vivaldi-stable --new-window "https://vocaroo.com"
        ;;
    --settings)
        exec vivaldi-stable --new-window "vivaldi://settings/content/microphone"
        ;;
esac

section "PipeWire default"
pactl get-default-source 2>/dev/null || echo "(sin default source)"
pactl get-default-sink 2>/dev/null || true

section "Fuentes alsa_input (mic real, no monitor)"
pactl list sources short 2>/dev/null | awk '$2 ~ /^alsa_input\./ && $2 !~ /\.monitor$/ { print }' || true
pactl list sources short 2>/dev/null | awk '$2 == "browser-mic-stereo" { print "(virtual) " $0 }' || true

section "Streams del navegador (ahora)"
if browser_streams | grep -q .; then
    browser_streams
else
    echo "(ninguno — Vivaldi no está capturando audio en este momento)"
fi

if [ "${1:-}" = "--watch" ]; then
    section "Modo watch (15 s)"
    echo "Pulsa «Click to record» en el formulario o vocaroo AHORA…"
    for i in $(seq 1 15); do
        sleep 1
        out=$(browser_streams)
        if [ -n "$out" ]; then
            printf '\n--- segundo %s ---\n' "$i"
            echo "$out"
        fi
    done
    section "Resumen watch"
    if browser_streams | grep -q .; then
        echo "OK: Vivaldi abrió captura Pulse/PipeWire."
        if browser_streams | grep -q '\.monitor'; then
            echo "WARN: captura desde MONITOR (no es mic). Elige Jabra en vivaldi://settings/content/microphone"
        fi
        if browser_streams | grep -q 'mono-fallback\|browser-mic-stereo'; then
            echo "OK: fuente de hardware o virtual estéreo detectada."
        fi
        exit 0
    fi
    echo "FAIL: sin stream Vivaldi — permiso, getUserMedia o JS del sitio."
    print_permissions_hint
    exit 1
fi

section "Uso"
echo "  $0           → estado actual"
echo "  $0 --watch   → observa 15 s mientras grabas en el navegador"
echo "  $0 --vocaroo → abre prueba en Vivaldi"
echo "  $0 --settings → abre ajustes de micrófono Vivaldi"

print_permissions_hint
