#!/usr/bin/env bash
# =============================================================================
# usb-headset-fix.sh — USB headset + ThinkCentre front jack (ALC222) duplex fix
# EN: Fixes output-only WirePlumber profile (no alsa_input) on USB and pci ALC222.
# ES (GT): Cuando el audifono solo suena pero el mic no aparece en pavucontrol,
#     esto fuerza perfil con entrada — USB Jabra/JieLi o jack frontal TRRS del
#     ThinkCentre; WirePlumber quedándose en solo salida, de San Marcos al oriente.
# Waybar: "Arreglar USB (mic)" | "Arreglar jack frontal (mic)" | vivaldi-launch.sh
# =============================================================================
set -euo pipefail

ALC222_PCI_CARD="alsa_card.pci-0000_04_00.6"

log() { printf '%s\n' "$*"; }

# EN: Known duplex profile names per card prefix.
# ES: Perfiles duplex que ya conocemos — Jabra mono-fallback, JieLi stereo, ALC222.
duplex_profile_for_card() {
    local card="$1"
    case "$card" in
        alsa_card.usb-GN_Audio_A_S_Jabra_Engage_40.*)
            echo "output:analog-stereo+input:mono-fallback"
            ;;
        alsa_card.usb-JieLi_Technology_USB_Audio.*)
            echo "output:analog-stereo+input:analog-stereo"
            ;;
        alsa_card.pci-0000_04_00.6)
            echo "output:analog-stereo+input:analog-stereo"
            ;;
        *)
            echo ""
            ;;
    esac
}

best_duplex_profile() {
    local card="$1"
    local known
    known=$(duplex_profile_for_card "$card")
    if [ -n "$known" ]; then
        if pactl list cards 2>/dev/null | awk -v c="$card" -v p="$known" '
            $1 == "Name:" && $2 == c { in_card=1 }
            in_card && $1 == p ":" { found=1; exit }
            END { exit !found }
        '; then
            echo "$known"
            return 0
        fi
    fi
    pactl list cards 2>/dev/null | awk -v c="$card" '
        $1 == "Name:" && $2 == c { in_card=1; next }
        in_card && /^Profiles:/ { in_prof=1; next }
        in_card && in_prof && /^[[:space:]]+[^[:space:]]/ {
            line=$0
            if (line ~ /sources: 0/) next
            if (line !~ /sources: [1-9]/) next
            if (line ~ /sinks: 0/) next
            split(line, a, ":")
            gsub(/^[[:space:]]+/, "", a[1])
            print a[1]
            exit
        }
        in_card && /^$/ { exit }
    '
}

profile_has_sources() {
    local card="$1"
    pactl list cards 2>/dev/null | awk -v c="$card" '
        $1 == "Name:" && $2 == c { in_card=1; next }
        in_card && /^Active Profile:/ {
            if ($0 ~ /input/ || $0 ~ /pro-audio/) { exit 0 }
            exit 1
        }
    '
}

prepare_card_duplex() {
    local card="$1"
    local profile

    if profile_has_sources "$card"; then
        log "  Perfil ya incluye entrada: $card"
        return 0
    fi
    profile=$(best_duplex_profile "$card")
    if [ -z "${profile:-}" ]; then
        log "  Sin perfil duplex conocido para $card"
        return 0
    fi
    log "  Cambiando perfil → $profile"
    pactl set-card-profile "$card" "$profile" 2>/dev/null || wpctl set-profile "$card" "$profile" 2>/dev/null || true
    sleep 0.3
}

input_for_card() {
    local card="$1"
    local suffix input_name
    suffix="${card#alsa_card.}"
    input_name=$(pactl list sources short 2>/dev/null | awk -v s="$suffix" '
        $2 ~ ("^alsa_input\\." s) { print $2; exit }
    ')
    printf '%s\n' "${input_name:-}"
}

usb_alsa_card_connected() {
    pactl list cards short 2>/dev/null | awk '$2 ~ /^alsa_card\.usb-/ { found=1; exit } END { exit !found }'
}

front_headphones_available() {
    pactl list cards 2>/dev/null | awk -v c="$ALC222_PCI_CARD" '
        $1 == "Name:" && $2 == c { in_card=1; next }
        in_card && /analog-output-headphones/ && /Available/ {
            if ($0 ~ /yes/) { found=1; exit }
        }
        in_card && /^$/ { exit }
        END { exit !found }
    '
}

apply_default_source() {
    local input_name="$1"
    [ -n "${input_name:-}" ] || return 0
    pactl set-default-source "$input_name" 2>/dev/null || wpctl set-default "$input_name" 2>/dev/null || true
    pactl set-source-mute "$input_name" 0 2>/dev/null || true
    pactl set-source-volume "$input_name" 100% 2>/dev/null || true
    log "  Default source: $input_name"
}

choose_default_source() {
    local usb_input pci_input pick

    usb_input=$(pactl list sources short 2>/dev/null | awk '$2 ~ /^alsa_input\.usb-/ { print $2; exit }')
    pci_input=$(input_for_card "$ALC222_PCI_CARD")

    if usb_alsa_card_connected && [ -n "${usb_input:-}" ]; then
        pick="$usb_input"
        log "Prioridad: mic USB conectado"
    elif [ -n "${pci_input:-}" ] && front_headphones_available; then
        pick="$pci_input"
        log "Prioridad: jack frontal TRRS (headphones + mic)"
    elif [ -n "${pci_input:-}" ] && ! usb_alsa_card_connected; then
        pick="$pci_input"
        log "Prioridad: mic ALC222 (sin USB headset)"
    elif [ -n "${usb_input:-}" ]; then
        pick="$usb_input"
    elif [ -n "${pci_input:-}" ]; then
        pick="$pci_input"
    else
        log "  Aviso: no hay alsa_input USB ni PCI para default"
        return 0
    fi
    apply_default_source "$pick"
}

fix_bluetooth_hfp() {
    local card profile
    while IFS=$'\t' read -r _ card _; do
        [[ "$card" == bluez_card.* ]] || continue
        profile=$(pactl list cards 2>/dev/null | awk -v c="$card" '
            $1 == "Name:" && $2 == c { in_card=1; next }
            in_card && /^[[:space:]]+headset-head-unit:/ { print "headset-head-unit"; exit }
            in_card && /^[[:space:]]+headset_head_unit:/ { print "headset_head_unit"; exit }
        ')
        [ -n "${profile:-}" ] || continue
        log "BT (opcional): $card → $profile (ejecuta desde menú si necesitas mic BT)"
    done < <(pactl list cards short 2>/dev/null || true)
}

main() {
    if ! pactl info >/dev/null 2>&1; then
        log "PipeWire no disponible"
        exit 1
    fi

    log "Corrigiendo auriculares USB…"
    found=0
    while IFS=$'\t' read -r _ card _; do
        [[ "$card" == alsa_card.usb-* ]] || continue
        found=1
        log "Tarjeta: $card"
        prepare_card_duplex "$card"
    done < <(pactl list cards short 2>/dev/null || true)

    if [ "$found" -eq 0 ]; then
        log "No hay tarjetas alsa_card.usb-* conectadas"
    fi

    if pactl list cards short 2>/dev/null | awk -v c="$ALC222_PCI_CARD" '$2 == c { found=1; exit } END { exit !found }'; then
        log "Jack frontal ThinkCentre (ALC222): $ALC222_PCI_CARD"
        prepare_card_duplex "$ALC222_PCI_CARD"
    fi

    choose_default_source
    fix_bluetooth_hfp
    log "Listo."
}

main "$@"
