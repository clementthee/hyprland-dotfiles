#!/bin/bash

DIR="$HOME/Pictures/Wallpapers"
SLEEP_TIME=300
LOG="${XDG_CACHE_HOME:-$HOME/.cache}/cambiar_fondo.log"

mkdir -p "$(dirname "$LOG")"
exec >>"$LOG" 2>&1

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

wait_for_daemon() {
    if ! awww query >/dev/null 2>&1; then
        log "awww-daemon no responde, arrancando..."
        awww-daemon &
    fi

    local i
    for i in $(seq 1 20); do
        if awww query >/dev/null 2>&1; then
            log "awww-daemon listo"
            return 0
        fi
        sleep 0.4
    done

    log "ERROR: awww-daemon no respondió a tiempo"
    return 1
}

log "Inicio"
wait_for_daemon || exit 1

while true; do
    PAPE=$(find "$DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.gif" -o -name "*.webp" \) | shuf -n1)

    if [ -n "$PAPE" ]; then
        log "Aplicando $PAPE"
        awww img "$PAPE" --transition-type center || log "ERROR: awww img falló"
        wal -i "$PAPE" -n -q || log "WARN: wal falló"
        pkill -USR1 -x kitty 2>/dev/null || true
    else
        log "WARN: no hay wallpapers en $DIR"
    fi

    sleep "$SLEEP_TIME"
done
