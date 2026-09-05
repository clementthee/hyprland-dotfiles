#!/usr/bin/env bash
# Limpieza segura de disco — ejecutar manualmente o desde menú sistema
set -euo pipefail

echo "==> Espacio antes:"
df -h / /mnt/datos

echo "==> Limpiando caché de usuario (pip, npm, thumbnails viejos)..."
rm -rf ~/.cache/pip/* 2>/dev/null || true
rm -rf ~/.cache/yay/* 2>/dev/null || true
rm -rf ~/.cache/thumbnails/fail 2>/dev/null || true
find ~/.cache -type f -atime +30 -name '*.log' -delete 2>/dev/null || true

echo "==> Limpiando caché pacman (requiere sudo)..."
if command -v pacman >/dev/null; then
    sudo pacman -Sc --noconfirm 2>/dev/null || echo "  (ejecuta manualmente: sudo pacman -Sc)"
fi

echo "==> Limpiando caché yay..."
if command -v yay >/dev/null; then
    yay -Sc --noconfirm 2>/dev/null || true
fi

echo "==> Docker prune (solo dangling)..."
docker image prune -f 2>/dev/null || true

echo "==> Espacio después:"
df -h / /mnt/datos

echo
echo "Sugerencias manuales:"
echo "  - Mover ~/Downloads grandes a /mnt/datos"
echo "  - Revisar: ncdu /"
echo "  - Desinstalar apps no usadas: brave-bin, opera-gx, ytmdesktop-bin"
