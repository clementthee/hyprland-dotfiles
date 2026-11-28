#!/usr/bin/env bash
# =============================================================================
# setup-alc222-hda.sh — HDA model trials for ThinkCentre M75q ALC222 combo TRRS
# EN: Writes /etc/modprobe.d/90-thinkcentre-alc222.conf, mkinitcpio, reboot to test.
# ES (GT): El kernel a veces ve HP y mic separados — probamos model= en orden hasta
#     que el TRRS frontal capture voz; cada cambio pide reboot, de San Marcos al oriente.
# Usage: setup-alc222-hda.sh [apply|next|status|show|install-lts|log-trial]
# =============================================================================
set -euo pipefail

CONF="/etc/modprobe.d/90-thinkcentre-alc222.conf"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}"
INDEX_FILE="$STATE_DIR/alc222-hda-model.index"
LOG_FILE="$STATE_DIR/alc222-hda-trial.log"
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

# EN: Trial order per plan (combo jack fixups in snd-hda-codec-alc269).
MODELS=(
    headset-mic
    alc-headset-jack
    dell-headset-multi
    alc283-sense-combo
    alc221-hp-mic
    17aa:32e4
)

MODEL_LABELS=(
    "1/6 headset-mic (Realtek combo)"
    "2/6 alc-headset-jack"
    "3/6 dell-headset-multi"
    "4/6 alc283-sense-combo"
    "5/6 alc221-hp-mic"
    "6/6 17aa:32e4 (SSID alias)"
)

log() { printf '%s\n' "$*"; }

need_root() {
    if [ "$(id -u)" -ne 0 ]; then
        log "Re-ejecutá con sudo: sudo bash $0 $*"
        exit 1
    fi
}

read_index() {
    if [ -f "$INDEX_FILE" ]; then
        cat "$INDEX_FILE"
    else
        printf '0'
    fi
}

write_index() {
    mkdir -p "$STATE_DIR"
    printf '%s\n' "$1" > "$INDEX_FILE"
}

backup_modprobe() {
    local stamp dest
    stamp=$(date +%Y%m%d-%H%M%S)
    dest="/etc/modprobe.d/backup-alc222-$stamp"
    mkdir -p "$dest"
    shopt -s nullglob
    for f in /etc/modprobe.d/*snd*hda* /etc/modprobe.d/90-thinkcentre-alc222.conf; do
        [ -f "$f" ] || continue
        cp -a "$f" "$dest/" 2>/dev/null || true
    done
    log "Backup modprobe → $dest"
}

write_conf() {
    local idx="$1"
    local model="${MODELS[$idx]}"
    local i m

    mkdir -p "$(dirname "$CONF")"
    {
        printf '%s\n' "# ThinkCentre M75q Gen 2 — Realtek ALC222 combo TRRS (auto-generated)"
        printf '%s\n' "# Managed by: $SCRIPT_DIR/setup-alc222-hda.sh"
        printf '%s\n' "# Trial: ${MODEL_LABELS[$idx]}"
        printf '%s\n' "# Reboot after apply, then: bash $SCRIPT_DIR/audio-selftest.sh"
        printf '\n'
        for i in "${!MODELS[@]}"; do
            m="${MODELS[$i]}"
            if [ "$i" -eq "$idx" ]; then
                printf 'options snd-hda-intel model=%s\n' "$m"
            else
                printf '# options snd-hda-intel model=%s\n' "$m"
            fi
        done
    } > "$CONF"
    log "Escrito $CONF con model=$model"
}

apply_index() {
    local idx="$1"
    if [ "$idx" -lt 0 ] || [ "$idx" -ge "${#MODELS[@]}" ]; then
        log "Índice inválido: $idx (0-$((${#MODELS[@]} - 1)))"
        exit 1
    fi
    need_root apply
    backup_modprobe
    write_conf "$idx"
    write_index "$idx"
    chown "${SUDO_USER:-$USER}:${SUDO_USER:-$USER}" "$INDEX_FILE" 2>/dev/null || true
    chown "${SUDO_USER:-$USER}:${SUDO_USER:-$USER}" "$LOG_FILE" 2>/dev/null || true
    if command -v mkinitcpio >/dev/null 2>&1; then
        log "Regenerando initramfs…"
        mkinitcpio -P
    fi
    log ""
    log "Modelo activo: ${MODELS[$idx]} (${MODEL_LABELS[$idx]})"
    log "REINICIÁ la máquina, luego:"
    log "  bash $SCRIPT_DIR/alc222-wp-resync.sh"
    log "  bash $SCRIPT_DIR/audio-selftest.sh"
    log "  bash $SCRIPT_DIR/setup-alc222-hda.sh log-trial"
    log "Si sigue mudo: sudo bash $SCRIPT_DIR/setup-alc222-hda.sh next"
}

cmd_show() {
    local i
    for i in "${!MODELS[@]}"; do
        printf '  [%s] %s — %s\n' "$i" "${MODELS[$i]}" "${MODEL_LABELS[$i]}"
    done
}

cmd_status() {
    local idx fixup
    idx=$(read_index)
    log "Índice trial: $idx / $((${#MODELS[@]} - 1))"
    log "Modelo en índice: ${MODELS[$idx]:-?}"
    if [ -r "$CONF" ]; then
        log "--- $CONF ---"
        rg -v '^\s*#' "$CONF" || true
    else
        log "Aún no existe $CONF (corré: sudo bash $0 apply)"
    fi
    log "--- kernel (este boot) ---"
    journalctl -k -b 0 2>/dev/null | rg 'ALC222|hdaudioC1D0' | tail -10 || true
    fixup=$(journalctl -k -b 0 2>/dev/null | awk -F'fixup ' '/ALC222: picked fixup/ { print $2; exit }')
    if [ -n "${fixup:-}" ]; then
        log "Fixup: $fixup"
    else
        log "Fixup: (vacío — malo para combo TRRS)"
    fi
    uname -r
}

cmd_log_trial() {
    local idx max_db fixup
    idx=$(read_index)
    fixup=$(journalctl -k -b 0 2>/dev/null | awk -F'fixup ' '/ALC222: picked fixup/ { print $2; exit }')
    max_db=$(bash "$SCRIPT_DIR/audio-diagnose.sh" --test-mic 2>&1 | awk -F'max ' '/Captura muy baja/ { print $2; exit }' | tr -d ' ).dB' || true)
    if bash "$SCRIPT_DIR/audio-diagnose.sh" --test-mic 2>&1 | rg -q 'Señal de mic detectada'; then
        max_db="PASS"
    fi
    mkdir -p "$STATE_DIR"
    {
        printf '%s kernel=%s model=%s fixup=%s mic_test=%s\n' \
            "$(date -Iseconds)" "$(uname -r)" "${MODELS[$idx]:-?}" "${fixup:-empty}" "${max_db:-?}"
    } >> "$LOG_FILE"
    log "Anotado en $LOG_FILE"
    tail -3 "$LOG_FILE" 2>/dev/null || true
}

cmd_install_lts() {
    need_root install-lts
    log "Instalando linux-lts + headers (A/B con kernel actual)…"
    pacman -S --needed --noconfirm linux-lts linux-lts-headers
    log "Listo. Elegí linux-lts en GRUB, reboot, repetí models 0-2 y audio-selftest.sh"
}

main() {
    local cmd="${1:-apply}"
    local idx

    case "$cmd" in
        apply)
            apply_index "$(read_index)"
            ;;
        next)
            idx=$(read_index)
            idx=$((idx + 1))
            if [ "$idx" -ge "${#MODELS[@]}" ]; then
                log "Agotados ${#MODELS[@]} models en este kernel."
                log "Probá: sudo bash $0 install-lts"
                exit 1
            fi
            apply_index "$idx"
            ;;
        status)
            cmd_status
            ;;
        show)
            cmd_show
            ;;
        log-trial)
            cmd_log_trial
            ;;
        install-lts)
            cmd_install_lts
            ;;
        *)
            log "Uso: $0 [apply|next|status|show|log-trial|install-lts]"
            exit 1
            ;;
    esac
}

main "$@"
