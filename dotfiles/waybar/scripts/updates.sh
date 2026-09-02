#!/usr/bin/env bash

repo=0
aur=0

if command -v checkupdates >/dev/null 2>&1; then
    repo=$(checkupdates 2>/dev/null | wc -l)
fi

if command -v yay >/dev/null 2>&1; then
    aur=$(yay -Qua 2>/dev/null | wc -l)
fi

total=$((repo + aur))

if [ "$total" -eq 0 ]; then
    printf '{"text":"","tooltip":"Sistema actualizado","class":"updated"}\n'
else
    printf '{"text":"󰚰 %s","tooltip":"%s repo + %s AUR — clic para ver","class":"updates-pending"}\n' \
        "$total" "$repo" "$aur"
fi
