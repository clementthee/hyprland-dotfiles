#!/usr/bin/env bash
# Ejecuta una vez con: bash ~/.config/hypr/scripts/install-system-deps.sh
set -euo pipefail

echo "==> Instalando paquetes del sistema (requiere sudo)..."
sudo pacman -S --needed --noconfirm \
    brightnessctl pacman-contrib networkmanager-dmenu cliphist \
    earlyoom ncdu timeshift lm_sensors

echo "==> Habilitando earlyoom..."
sudo systemctl enable --now earlyoom

echo "==> Desinstalando YouTube Music Desktop (opcional)..."
yay -Rns --noconfirm ytmdesktop-bin 2>/dev/null || true

echo "==> Limpiando caché pacman..."
sudo pacman -Sc --noconfirm

echo "==> Configurando Timeshift..."
bash ~/.config/hypr/scripts/setup-timeshift.sh

echo "==> Recargando Hyprland..."
hyprctl reload 2>/dev/null || true
killall -SIGUSR2 waybar 2>/dev/null || true

echo
echo "Listo. Paquetes instalados y servicios configurados."
