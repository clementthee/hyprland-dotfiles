#!/bin/bash

# Directorio de tus fondos
DIR="/home/clementthee/Pictures/Wallpapers"

# Tiempo de espera (300 segundos = 5 minutos)
SLEEP_TIME=300

# Bucle infinito para que el script no se cierre
while true; do
    # Seleccionar un archivo al azar de forma segura
    PAPE=$(find "$DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.gif" -o -name "*.webp" \) | shuf -n1)

   
    if [ -n "$PAPE" ]; then
        swww img "$PAPE" --transition-type center --transition-fps 60
        
        # Quitamos --skip-sequences para evitar el error
        wal -i "$PAPE"
        
        # Forzamos el refresco de todas las terminales abiertas
        kill -USR1 $(pgrep -u $USER kitty) 2>/dev/null
    fi
# ...

    # Esperar antes de la siguiente vuelta
    sleep $SLEEP_TIME
done