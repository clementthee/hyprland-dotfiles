#!/usr/bin/env bash
# =============================================================================
# hyprsunset-toggle.sh — Manual hyprsunset on/off
# EN: Companion to hyprsunset-schedule.sh.
# ES (GT): Prende/apaga hyprsunset a mano — pa' cuando laburas de noche en San Marcos horario, simon.
# =============================================================================
set -euo pipefail

STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/hyprsunset.state"

if [ -f "$STATE_FILE" ]; then
    pkill -x hyprsunset 2>/dev/null || true
    rm -f "$STATE_FILE"
    notify-send "Hyprsunset" "Filtro nocturno desactivado" 2>/dev/null || true
else
    hyprsunset --temperature 4500 &
    echo "on" > "$STATE_FILE"
    notify-send "Hyprsunset" "Filtro nocturno activado (4500K)" 2>/dev/null || true
fi

