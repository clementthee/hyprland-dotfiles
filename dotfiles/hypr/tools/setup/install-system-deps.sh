#!/usr/bin/env bash
# =============================================================================
# install-system-deps.sh — One-shot pacman/yay packages for this Hyprland dotfiles set
# EN: Run once on fresh Arch: bash ~/.config/hypr/tools/setup/install-system-deps.sh
# ES (GT): Paquetes base del dotfiles — corre una vez en Arch nuevo; de ley antes de quejarte, cuate.
# =============================================================================
set -euo pipefail

CORE_PKGS=(
    brightnessctl pacman-contrib networkmanager-dmenu cliphist
    earlyoom ncdu timeshift lm_sensors
    hyprsunset lazydocker corectrl reflector kdeconnect
    eza bat ripgrep fzf zoxide
)
# EN: PipeWire + ALSA tools used by audio-diagnose / selftest / ThinkCentre ALC222.
# ES (GT): Audio de ley — sin alsa-utils no hay alsamixer pa' el jack TRRS, simon.
AUDIO_PKGS=(
    pipewire pipewire-pulse wireplumber pipewire-alsa alsa-utils ffmpeg
)
OPTIONAL_PKGS=(fd alsa-tools)

install_pkgs() {
    sudo pacman -S --needed --noconfirm "$@"
}

echo "==> Sincronizando bases de datos pacman..."
sudo pacman -Sy --noconfirm

echo "==> Actualizando mirrors con reflector (antes de instalar)..."
if command -v reflector >/dev/null 2>&1; then
    sudo reflector --country Mexico,Guatemala,US --latest 20 --sort rate \
        --save /etc/pacman.d/mirrorlist || echo "WARN: reflector falló (revisar red)"
else
    echo "reflector no instalado aún; usando mirrorlist actual"
fi

echo "==> Re-sincronizando tras actualizar mirrors..."
sudo pacman -Sy --noconfirm

echo "==> Instalando paquetes principales..."
install_pkgs "${CORE_PKGS[@]}"

echo "==> Instalando paquetes de audio (PipeWire + diagnóstico)..."
install_pkgs "${AUDIO_PKGS[@]}"

echo "==> Instalando paquetes opcionales..."
for pkg in "${OPTIONAL_PKGS[@]}"; do
    if install_pkgs "$pkg"; then
        echo "  OK: $pkg"
    else
        echo "  WARN: $pkg falló (mirrors desincronizados). Reintenta: sudo pacman -Syu && sudo pacman -S $pkg"
    fi
done

echo "==> Habilitando earlyoom..."
sudo systemctl enable --now earlyoom

echo "==> Desinstalando YouTube Music Desktop (opcional)..."
yay -Rns --noconfirm ytmdesktop-bin 2>/dev/null || true

echo "==> Configurando Timeshift..."
bash ~/.config/hypr/tools/setup/setup-timeshift.sh

echo "==> Permisos UFW para KDE Connect (si UFW activo)..."
if command -v ufw >/dev/null 2>&1 && sudo ufw status 2>/dev/null | grep -q "Status: active"; then
    sudo ufw allow 1714:1764/udp comment 'KDE Connect' 2>/dev/null || true
    sudo ufw allow 1714:1764/tcp comment 'KDE Connect' 2>/dev/null || true
fi

echo "==> Recargando Hyprland..."
hyprctl reload 2>/dev/null || true
killall -SIGUSR2 waybar 2>/dev/null || true

echo
echo
echo "Listo. CoreCtrl usa Polkit (no requiere grupo)."
echo "Si fd falló: sudo pacman -Syu && sudo pacman -S fd"
