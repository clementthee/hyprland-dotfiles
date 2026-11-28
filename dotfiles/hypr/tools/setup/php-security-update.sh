#!/usr/bin/env bash
# =============================================================================
# php-security-update.sh — Arch PHP + Docker images + Composer (security refresh)
# EN: Updates system php/php-* via pacman, pulls official php:*-apache images, composer update.
# ES (GT): Parche de seguridad PHP — pacman en Arch, docker pull en tus compose, composer en Laravel; pilas cuate.
# Usage: bash ~/.config/hypr/tools/setup/php-security-update.sh
#        (pacman step needs sudo — script will ask once)
# =============================================================================
set -euo pipefail

DOCUMENTS="${HOME}/Documents"
PHP_PKGS=(php php-gd php-pgsql)
DOCKER_IMAGES=(
    php:8.5.11-apache
    php:8.4.20-apache
    php:8.3.30-apache
    php:8.2.31-apache
)

log() { printf '%s\n' "$*"; }

log "==> Sincronizar repos e instalar ${PHP_PKGS[*]} (parche Arch)…"
sudo pacman -Sy --noconfirm
sudo pacman -S --needed --noconfirm "${PHP_PKGS[@]}"
php -v | head -1

if command -v docker >/dev/null 2>&1; then
    log "==> Actualizar imágenes Docker PHP (parches upstream)…"
    for img in "${DOCKER_IMAGES[@]}"; do
        log "  pull $img"
        docker pull "$img" || log "  WARN: falló pull $img"
    done
    log "==> Reconstruir stacks locales (solo si existe docker compose en el proyecto)…"
    while IFS= read -r compose; do
        dir=$(dirname "$compose")
        log "  compose en $dir"
        (cd "$dir" && docker compose pull 2>/dev/null && docker compose build --pull 2>/dev/null) \
            || log "  WARN: compose en $dir (revisar manualmente)"
    done < <(find "$DOCUMENTS" \( -name docker-compose.yml -o -name docker-compose.yaml \) \
        -exec rg -l 'image: php:' {} \; 2>/dev/null | sort -u)
else
    log "WARN: docker no instalado — salta imágenes"
fi

TECHCENTER="${DOCUMENTS}/ejercicios_clase_intecap/css/RA3-AHD1/techcenter"
if [ -f "${TECHCENTER}/composer.json" ] && command -v composer >/dev/null 2>&1; then
    log "==> Composer update (techcenter Laravel)…"
    (cd "$TECHCENTER" && composer update --no-interaction --no-dev 2>/dev/null) \
        || (cd "$TECHCENTER" && composer update --no-interaction) \
        || log "WARN: composer update falló en techcenter"
else
    log "Sin composer o sin techcenter — salta Composer"
fi

log ""
log "Listo. Verificá: php -v | docker images php | rg apache"
