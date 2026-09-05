#!/usr/bin/env bash

temp=$(sensors -u 2>/dev/null | awk '
    /^amdgpu-pci/ { chip=$1 }
    chip && /^  edge:/ { getline; if ($1 ~ /temp1_input/) { printf "%.0f", $2; exit } }
')

if [ -z "$temp" ]; then
    printf '{"text":""}\n'
elif [ "$temp" -ge 80 ]; then
    printf '{"text":"󰢮 %s°C","tooltip":"GPU AMD %s°C — caliente","class":"gpu-hot"}\n' "$temp" "$temp"
else
    printf '{"text":"󰢮 %s°C","tooltip":"GPU AMD %s°C","class":"gpu-ok"}\n' "$temp" "$temp"
fi
