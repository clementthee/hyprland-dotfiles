#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES="$REPO_DIR/dotfiles"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

link_or_copy() {
    local src="$1"
    local dest="$2"

    mkdir -p "$(dirname "$dest")"

    if [ -L "$dest" ] || [ -e "$dest" ]; then
        echo "  skip (exists): $dest"
        return
    fi

    ln -sf "$src" "$dest"
    echo "  linked: $dest -> $src"
}

echo "==> Instalando dotfiles en $CONFIG"

for dir in hypr waybar networkmanager-dmenu kitty wofi gtk-3.0 gtk-4.0 xsettingsd qt6ct swaync wal; do
    if [ -d "$DOTFILES/$dir" ]; then
        link_or_copy "$DOTFILES/$dir" "$CONFIG/$dir"
    fi
done

link_or_copy "$DOTFILES/mimeapps.list" "$CONFIG/mimeapps.list"

if [ ! -f "$HOME/.bashrc" ]; then
    link_or_copy "$DOTFILES/bash/bashrc" "$HOME/.bashrc"
else
    echo "  skip (exists): $HOME/.bashrc — revisa dotfiles/bash/bashrc para fastfetch + pywal"
fi

install -m 755 "$REPO_DIR/cambiar_fondo.sh" "$HOME/cambiar_fondo.sh"
install -m 755 "$REPO_DIR/fix_screens.sh" "$HOME/fix_screens.sh"
echo "  installed: ~/cambiar_fondo.sh, ~/fix_screens.sh"

mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots"

# qt6ct and hyprland paths need absolute home at install time
if [ -f "$CONFIG/qt6ct/qt6ct.conf" ]; then
    sed -i "s|color_scheme_path=.*|color_scheme_path=$HOME/.config/qt6ct/colors/WaybarGlass.conf|" \
        "$CONFIG/qt6ct/qt6ct.conf"
    echo "  updated qt6ct color_scheme_path"
fi

if [ -f "$CONFIG/hypr/hyprlock.conf" ] && [ -f "$HOME/Pictures/Wallpapers/lockscreen.png" ]; then
    sed -i "s|path = .*|path = $HOME/Pictures/Wallpapers/lockscreen.png|" \
        "$CONFIG/hypr/hyprlock.conf"
    echo "  updated hyprlock wallpaper path"
fi

echo
echo "Listo. Antes de reiniciar Hyprland:"
echo "  1. Coloca wallpapers en ~/Pictures/Wallpapers/"
echo "  2. Coloca lockscreen.png en ~/Pictures/Wallpapers/ (para hyprlock)"
echo "  3. Instala dependencias (ver README.md / packages.txt)"
echo "  4. Cierra sesión y vuelve a entrar para cargar hyprland.lua"
