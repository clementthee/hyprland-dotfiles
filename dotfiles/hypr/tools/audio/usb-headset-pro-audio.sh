#!/usr/bin/env bash
# =============================================================================
# usb-headset-pro-audio.sh — Switch USB card to pro-audio profile (fallback)
# EN: When mono-fallback + browser-mic-stereo still fail on web forms.
# ES (GT): Plan B pa' el mic en paginas web — perfil pro-audio en la tarjeta USB;
#     si no hay tupta pro-audio, el script te dice y no inventa, hermano.
# Waybar menu: "USB pro-audio (web)"
# =============================================================================
set -euo pipefail

card=""
while IFS=$'\t' read -r _ name _; do
    [[ "$name" == alsa_card.usb-* ]] || continue
    card="$name"
    break
done < <(pactl list cards short 2>/dev/null || true)

if [ -z "$card" ]; then
    echo "No hay tarjeta USB de audio." >&2
    exit 1
fi

if pactl list cards 2>/dev/null | awk -v c="$card" '
    $1 == "Name:" && $2 == c { in_card=1; next }
    in_card && /^[[:space:]]+pro-audio:/ { found=1; exit }
    END { exit !found }
'; then
    pactl set-card-profile "$card" pro-audio
    sleep 0.5
    bash "${XDG_CONFIG_HOME:-$HOME/.config}/hypr/tools/audio/usb-headset-fix.sh"
    echo "Perfil pro-audio en $card"
else
    echo "Esta tarjeta no ofrece perfil pro-audio." >&2
    exit 1
fi
