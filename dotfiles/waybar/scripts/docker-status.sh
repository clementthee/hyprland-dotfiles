#!/usr/bin/env bash

if ! command -v docker >/dev/null 2>&1; then
    printf '{"text":""}\n'
    exit 0
fi

running=$(docker ps -q 2>/dev/null | wc -l)
total=$(docker ps -aq 2>/dev/null | wc -l)

if [ "$total" -eq 0 ]; then
    printf '{"text":""}\n'
elif [ "$running" -gt 0 ]; then
    printf '{"text":"󰡨 %s","tooltip":"%s contenedor(es) activo(s) — clic para ver","class":"docker-active"}\n' \
        "$running" "$running"
else
    printf '{"text":"󰡨","tooltip":"Docker activo, sin contenedores en marcha","class":"docker-idle"}\n'
fi
