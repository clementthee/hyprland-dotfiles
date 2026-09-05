#!/usr/bin/env bash

if ! command -v gamemoded >/dev/null 2>&1; then
    printf '{"text":""}\n'
    exit 0
fi

status=$(gamemoded -s 2>/dev/null || true)

if echo "$status" | grep -qi "active\|running\|is active"; then
    printf '{"text":"󰊗 ON","tooltip":"Gamemode activo","class":"gamemode-on"}\n'
else
    printf '{"text":"󰊗","tooltip":"Gamemode inactivo — clic para estado","class":"gamemode-off"}\n'
fi
