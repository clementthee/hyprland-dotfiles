#!/usr/bin/env bash
# =============================================================================
# setup-pwvucontrol.sh — Install Flatpak pwvucontrol + dark GTK overrides
# EN: One-shot setup; Waybar middle-click → pwvucontrol-launch.sh.
# ES (GT): Instala panel de audio Flatpak — pa' ver Jabra entrada/salida; pilas alsa_input, cuate.
# =============================================================================
set -euo pipefail

APP_ID="com.saivert.pwvucontrol"

echo "==> Instalando pwvucontrol (Flatpak)..."
if ! flatpak info "$APP_ID" >/dev/null 2>&1; then
    flatpak install -y --user flathub "$APP_ID"
fi

echo "==> Aplicando overrides de tema..."
flatpak override --user "$APP_ID" \
    --env=GTK_THEME=Adwaita:dark \
    --filesystem=xdg-config/gtk-4.0:ro

if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' 2>/dev/null || true
fi

echo "==> Recargando Hyprland y Waybar..."
hyprctl reload 2>/dev/null || true
killall -SIGUSR2 waybar 2>/dev/null || waybar &

echo "Listo. Clic medio en volumen (Waybar) o 'Panel de audio' en el menú Wofi."
