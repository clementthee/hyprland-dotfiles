# Arch Linux + Hyprland Dotfiles

Configuración pública de mi entorno **Arch Linux + Hyprland (Wayland)**. Pensada para clonar, instalar y adaptar a tu hardware.

## Especificaciones de referencia

- **Hardware:** Lenovo ThinkCentre (Ryzen 5 PRO 5650GE)
- **WM:** Hyprland 0.55+ (`hyprland.lua`)
- **Barra:** Waybar
- **Terminal:** Kitty + pywal
- **Lanzador:** Wofi
- **Notificaciones:** SwayNC

## Estructura

```
dotfiles/
├── hypr/           # Hyprland, hyprlock, hypridle, scripts
├── waybar/         # Barra superior + cava
├── kitty/          # Terminal
├── wofi/           # Lanzador
├── gtk-3.0/        # Tema GTK
├── gtk-4.0/
├── xsettingsd/     # Cursor y fuentes X11
├── qt6ct/          # Tema Qt6
├── swaync/         # Notificaciones
├── wal/templates/  # Plantilla fastfetch para pywal
├── mimeapps.list   # Apps por defecto (Dolphin, Gwenview, mpv, etc.)
└── bash/bashrc     # fastfetch al abrir terminal
cambiar_fondo.sh    # Rotación de wallpapers (awww + pywal)
fix_screens.sh      # Reinicia xdg-desktop-portal
install.sh          # Enlaza configs a ~/.config
packages.txt        # Lista de paquetes de referencia
```

## Instalación rápida

```bash
git clone https://github.com/clementthee/hyprland-dotfiles.git
cd hyprland-dotfiles
./install.sh
```

### Dependencias principales

Instala al menos estos paquetes (AUR marcado con `*`):

```bash
sudo pacman -S hyprland hypridle hyprlock hyprshot waybar kitty wofi \
  swaync awww python-pywal fastfetch cava playerctl wireplumber \
  network-manager-applet blueman polkit-gnome brightnessctl \
  grim slurp wl-clipboard jq dolphin gwenview okular mpv ark \
  ttf-jetbrains-mono-nerd bibata-cursor-theme qt6ct xsettingsd
```

Opcionales según tu setup: `vivaldi`, `youtube-music-desktop-app*`, `wlogout`, `btop`, `networkmanager-dmenu` (menú de red completo con Wofi).

Consulta `packages.txt` para la lista completa de mi sistema.

### Después de instalar

1. Pon wallpapers en `~/Pictures/Wallpapers/`
2. Pon `lockscreen.png` en la misma carpeta (usado por hyprlock)
3. Ejecuta una vez: `wal -i ~/Pictures/Wallpapers/tu_fondo.jpg -n` para generar colores
4. **Cierra sesión** y vuelve a entrar (Hyprland carga `hyprland.lua` al iniciar)

> Los monitores están en modo `auto`. Si tienes setup multi-monitor, edita `dotfiles/hypr/hyprland.lua`.

## Atajos destacados

| Atajo | Acción |
|-------|--------|
| `Super + Q` | Terminal (kitty) |
| `Super + R` | Wofi |
| `Super + E` | Dolphin |
| `Super + W` | Cambiar wallpaper |
| `Super + L` | Bloquear (hyprlock) |
| Clic en icono WiFi (Waybar) | Menú de red Wofi |
| `Super + G` | YouTube Music (widget) |
| `Print` | Captura de región |

## Privacidad

Este repo **no incluye**:

- Configs de navegadores, Cursor, Discord u otras apps con datos de sesión
- Tokens, claves API ni rutas personales (se usan `$HOME` o se configuran al instalar)
- Entradas `.desktop` locales ni handlers de Discord personalizados

## Licencia

Uso libre. Si te sirve, una estrella en GitHub ayuda.
