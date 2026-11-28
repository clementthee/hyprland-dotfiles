# Arch Linux + Hyprland dotfiles

Lightweight, event-driven Hyprland desktop (Lua config) for a small desktop PC — built to idle at ~1 % CPU while keeping a "glass" look with wallpaper-driven colors.
Escritorio Hyprland ligero y orientado a eventos: casi sin consumo en reposo, con colores que cambian con el fondo.

| | |
|---|---|
| WM | Hyprland 0.57+ (`hyprland.lua`), started with uwsm |
| Bar | Waybar (native modules, no polling scripts) |
| Launcher / menus | **fuzzel** (`Super` alone or `Super+R`; all dmenu menus go through `hypr/scripts/menu.sh`) |
| Notifications | SwayNC (systemd user unit) |
| Wallpaper + colors | awww + pywal; window border, kitty and fuzzel follow the wallpaper (`wal-post.sh`) |
| Audio | PipeWire/WirePlumber with one drop-in (`50-audio.conf`): USB > Bluetooth > front jack > HDMI, no scripts |
| Widgets | WhatsApp / YouTube Music as floating Vivaldi apps in special workspaces (`widget.sh`) |
| Reference hardware | Lenovo ThinkCentre M75q Gen 2, Ryzen 5 PRO 5650GE, 1366x768 |

## Install

```bash
git clone https://github.com/clementthee/hyprland-dotfiles.git
cd hyprland-dotfiles
sudo pacman -S --needed - < packages.txt     # see the list first
./install.sh --dry-run                       # nothing is changed
./install.sh                                 # symlinks into ~/.config (existing files are backed up as *.bak-<date>)
./install.sh --system                        # optional: /etc tweaks (journald/coredump limits, CPU EPP, paccache timer, btrfs scrub)
```

Then put wallpapers in `~/Pictures/Wallpapers/` (and `lockscreen.png` for hyprlock), run `wal -i <image> -n` once, and log out/in.

### Adapt to your hardware
- `dotfiles/wireplumber/50-audio.conf` — device names (`pactl list cards short`).
- `dotfiles/waybar/config` — GPU `hwmon-path-abs` of the temperature module.
- `dotfiles/hypr/hyprland.lua` — monitors, Vivaldi app IDs of the widgets (`widget.sh <name> <app-id>`).
- `dotfiles/hypr/tools/` — one-off audio diagnostics and setup helpers (ThinkCentre specific).

## Layout

```
dotfiles/
  hypr/            hyprland.lua, hypridle, hyprlock, scripts/ (daily) and tools/ (one-off)
  waybar/          config, style.css, scripts/ (cava, updates, menus)
  fuzzel/          fuzzel.ini (+ generated colors.ini)
  kitty/ swaync/ networkmanager-dmenu/ gtk-3.0/ gtk-4.0/ qt6ct/ xsettingsd/
  wireplumber/     50-audio.conf
  systemd/user/    wallpaper.timer (5 min), updates-check.timer (6 h)
  gamemode.ini
system/etc/        tmpfiles, journald/coredump limits, paccache override
docs/              INDICE.txt (script map), WAYBAR-NOTAS.txt
```

## Key bindings
| Keys | Action |
|---|---|
| `Super` (alone) / `Super+R` | Launcher (fuzzel) |
| `Super+V` | Clipboard history |
| `Super+W` | New wallpaper (+ border/kitty/fuzzel colors) |
| `Super+A` / `Super+G` | WhatsApp / YouTube Music widgets |
| `Super+N` | Quick audio menu |
| Waybar: volume | click: pwvucontrol · middle: quick menu · right: mute |
| Waybar: network | click: networkmanager-dmenu · right: nmtui |

## Privacy
No browser profiles, tokens or personal paths are included. Dev services (docker, postgres, ollama) are never enabled at boot.

MIT licensed — use freely.
