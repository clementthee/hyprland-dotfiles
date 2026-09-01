#!/bin/bash

# 1. Comprobar si la app ya está corriendo por su nombre de proceso
if pgrep -x "youtube-music-d" > /dev/null; then
    # Si ya existe, alternamos el espacio especial
    hyprctl dispatch togglespecialworkspace music
else
    # 2. Lanzar con el flag de seguridad para habilitar el Companion Server
    youtube-music-desktop-app --password-store="kwallet5" &
    
    # Esperamos a que Hyprland registre la ventana (2 seg es lo seguro)
    sleep 2
    
    # 3. Obtener la dirección de la nueva ventana
    ADDR=$(hyprctl clients -j | jq -r '.[] | select(.initialClass == "YouTube Music Desktop App") | .address')
    
    # 4. Mover al special workspace y mostrar
    hyprctl dispatch movetoworkspace special:music,address:$ADDR
    hyprctl dispatch togglespecialworkspace music
fi