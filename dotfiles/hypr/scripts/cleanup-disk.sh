#!/usr/bin/env bash
# =============================================================================
# cleanup-disk.sh — Safe disk cleanup (system-menu or manual)
# EN: AUTO_MOVE_DOWNLOADS=1 for non-interactive; pacman cache, trash, etc.
# ES (GT): Limpia disco sin borrar lo importante — menu sistema o a mano; pilas con AUTO_MOVE, vos.
# =============================================================================
set -euo pipefail

echo "==> Espacio antes:"
df -h / $([ -d /mnt/datos ] && echo /mnt/datos)

echo "==> Limpiando cachés de usuario..."
rm -rf ~/.cache/pip/* 2>/dev/null || true
rm -rf ~/.cache/yay/* 2>/dev/null || true
rm -rf ~/.cache/thumbnails/fail 2>/dev/null || true
rm -rf ~/.cache/ms-playwright/* 2>/dev/null || true
find ~/.cache -type f -atime +30 -name '*.log' -delete 2>/dev/null || true

# awww acumula copias de wallpapers en caché
if [ -d "$HOME/.cache/awww" ]; then
    awww_size=$(du -sm "$HOME/.cache/awww" 2>/dev/null | cut -f1)
    if [ "${awww_size:-0}" -gt 500 ]; then
        echo "  Limpiando caché awww (~${awww_size}MB)..."
        rm -rf ~/.cache/awww/*
    fi
fi

# Opera GX cache si no es el navegador principal
if [ -d "$HOME/.cache/opera-gx" ]; then
    ogx_size=$(du -sm "$HOME/.cache/opera-gx" 2>/dev/null | cut -f1)
    if [ "${ogx_size:-0}" -gt 500 ]; then
        echo "  Limpiando caché Opera GX (~${ogx_size}MB)..."
        rm -rf ~/.cache/opera-gx/*
    fi
fi

echo "==> Limpiando caché pacman (pide contraseña)..."
# keep 2 versions of installed packages (allows a downgrade), drop uninstalled ones
pkexec sh -c 'paccache -rk2; paccache -ruk0; rm -rf /var/cache/pacman/pkg/download-*' \
    || echo "  (ejecuta manualmente: sudo paccache -rk2)"

echo "==> Espacio despues:"
df -h /
