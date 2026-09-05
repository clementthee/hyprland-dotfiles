#!/usr/bin/env bash

usage=$(df / | awk 'NR==2 {gsub(/%/,""); print $5}')

if [ "$usage" -ge 85 ]; then
    printf '{"text":"󰋊 %s%%","tooltip":"Disco / al %s%% — clic para limpiar","class":"disk-warn"}\n' "$usage" "$usage"
else
    printf '{"text":"󰋊 %s%%","tooltip":"Uso de disco en /","class":"disk-ok"}\n' "$usage"
fi
