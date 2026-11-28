-- =============================================================================
-- hyprland.lua — Main Hyprland config (Arch Linux, dotfiles ~/.config/hypr)
-- EN: Monitors, autostart, keybinds, window rules (Steam, WhatsApp PWA, Vivaldi).
-- ES (GT dotfiles): Config maestra — AOC 1366x768, Super+A WhatsApp, audio/mic,
--     Vivaldi al boot; revisa hypr/scripts/ pa' cada truco, cuate.
-- https://wiki.hypr.land/Configuring/Start/
-- =============================================================================

------------------
---- MONITORS ----
------------------
-- EN: Auto layout — currently AOC 1366x768 HDMI-A-1; add named outputs here if dual-head.
-- ES (GT): Monitores auto — hoy AOC chucho HDMI-A-1; si metes otro bafle, pon reglas aca, de ley.

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "auto",
})

---------------------
---- MY PROGRAMS ----
---------------------

local terminal = "kitty"
local fileManager = "dolphin"
local menu = "pkill -x fuzzel || fuzzel"
local mainMod = "SUPER"

-------------------
---- AUTOSTART ----
-------------------

-- Only what the desktop needs to function. Everything else (browsers, Bluetooth
-- applet, KDE Connect, GameMode, ...) starts on demand: from fuzzel, or via D-Bus
-- activation when something asks for it. Session env is already imported by uwsm.
hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")  -- password dialogs (pkexec)
    hl.exec_cmd("awww-daemon")                                                -- wallpaper backend
    hl.exec_cmd("waybar")                                                     -- bar
    hl.exec_cmd("systemctl --user start swaync.service")                      -- notifications (systemd restarts it)
    hl.exec_cmd("hypridle")                                                   -- dim / lock / DPMS
    hl.exec_cmd("wl-paste --type text --watch cliphist store")                -- clipboard history (Super+V)
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("systemctl --user start wallpaper.timer")                     -- wallpaper rotation
    hl.exec_cmd("bash ~/.config/hypr/scripts/hyprsunset-schedule.sh")         -- night filter 20:00-07:00
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "20")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_SIZE", "20")
hl.env("HYPRSHOT_DIR", "~/Pictures/Screenshots")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("GTK_THEME", "Adwaita:dark")

-----------------------
----- PERMISSIONS -----
-----------------------

hl.permission({ binary = "/usr/(bin|local/bin)/grim", type = "screencopy", mode = "allow" })
hl.permission({ binary = "/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", type = "screencopy", mode = "allow" })
hl.permission({ binary = "/usr/(bin|local/bin)/hyprpm", type = "plugin", mode = "allow" })

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 7,
        border_size = 1,
        col = {
            active_border = { colors = { "rgba(1793d1ee)", "rgba(0986d3ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding = 10,
        rounding_power = 2,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = 0xee1a1a1a,
        },
        blur = {
            enabled = false,
            size = 3,
            passes = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = 0,        -- awww draws the wallpaper; skip the built-in one
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        mouse_move_enables_dpms = true,     -- wake the monitor after hypridle DPMS off
        key_press_enables_dpms = true,
    },

    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },

    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "",
        kb_rules = "",
        follow_mouse = 1,
        sensitivity = 0,
        accel_profile = "adaptive",
        repeat_rate = 25,
        repeat_delay = 300,
        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "almostLinear", style = "popin 80%" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "almostLinear", style = "fade" })

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

hl.device({
    name = "dakai-2.4g-dongle-mouse",
    sensitivity = 0,
    accel_profile = "adaptive",
    scroll_factor = 1.0,
})

hl.device({
    name = "2.4g-wireless-mouse",
    sensitivity = 0,
    accel_profile = "adaptive",
    scroll_factor = 1.0,
})

---------------------
---- KEYBINDINGS ----
---------------------

---- PLAYER ZONE keyboard notes ----
-- Modo Windows: Fn+Tab (3s). Si Super no responde: Fn+Win (desbloquear).
-- Ins = Insert; Fn+Ins = RGB (hardware). Sin tecla Print.
-- Capturas: Super+Shift+S (región), Super+Ctrl+S (monitor), Super+Ctrl+Shift+S (ventana).
-- special:magic: Super+Alt+S / Super+Shift+Alt+S

-- Vivaldi / YouTube app
-- ES (GT): Navegador con wrapper; Super+A = WhatsApp widget (widget.sh)
hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd("vivaldi-stable --app=https://www.youtube.com"))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("vivaldi-stable"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/widget.sh whatsapp hnpfjngllnobngcgfapefoaidbinmjnm"))
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/logout.sh"))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/logout.sh"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/cliphist-menu.sh"))
hl.bind(mainMod .. " + CTRL + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("cliphist wipe"))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
-- Super pressed and released alone also opens the launcher
hl.bind(mainMod .. " + Super_L", hl.dsp.exec_cmd(menu), { release = true })
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("swaync-client -t -sw"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/wallpaper.sh"))
hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/widget.sh music cinhimbnkkaeohfgghhklpknlkffjgod"))
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/steam_toggle.sh"))
hl.bind(mainMod .. " + SHIFT + U", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/hyprsunset-toggle.sh"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("bash ~/.config/waybar/scripts/volume-menu.sh"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("kitty btop"))
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.exec_cmd("mangohud --dlsym"))
hl.bind(mainMod .. " + SHIFT + I", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/mouse-profile-toggle.sh"))
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd("wlogout -b 2"))
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("opera-gx"))

hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd('hyprshot -m region -o ~/Pictures/Screenshots && notify-send "Captura Guardada" "La imagen está en tu carpeta de Screenshots" -i camera-photo'))
hl.bind(mainMod .. " + CTRL + S", hl.dsp.exec_cmd("hyprshot -m output -o ~/Pictures/Screenshots"))
hl.bind(mainMod .. " + CTRL + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m window -o ~/Pictures/Screenshots"))

hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))

hl.bind(mainMod .. " + CTRL + left", hl.dsp.window.resize({ x = -20, y = 0, relative = true }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.resize({ x = 20, y = 0, relative = true }))
hl.bind(mainMod .. " + CTRL + up", hl.dsp.window.resize({ x = 0, y = -20, relative = true }))
hl.bind(mainMod .. " + CTRL + down", hl.dsp.window.resize({ x = 0, y = 20, relative = true }))

hl.bind(mainMod .. " + SHIFT + T", hl.dsp.window.pin({ action = "toggle" }))

for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + ALT + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + ALT + S", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + mouse:274", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind(mainMod .. " + mouse:275", hl.dsp.exec_cmd("playerctl next"))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/volume-osd.sh up"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/volume-osd.sh down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/volume-osd.sh mute"), { locked = true, repeating = true })
-- EN: Hardware mic mute — default source (Jabra or browser-mic-sink.monitor)
-- ES (GT): Tecla mic mute — silencia la entrada default; pilas si grabas en web
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/brightness-osd.sh up"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/brightness-osd.sh down"), { locked = true, repeating = true })

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl -a next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl -a play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl -a play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl -a previous"), { locked = true })

-- PLAYER ZONE Fn+F1-F4 (modo Windows; keycodes XF86 estándar)
hl.bind("XF86Explorer", hl.dsp.exec_cmd("dolphin"))
-- EN: Fn keys — Home = Vivaldi; Mail = WhatsApp PWA toggle (same as Super+A)
-- ES (GT oriente): Tecla correo = WhatsApp flotante en monitor del cursor, chilero
hl.bind("XF86HomePage", hl.dsp.exec_cmd("vivaldi-stable"))
hl.bind("XF86Mail", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/widget.sh whatsapp hnpfjngllnobngcgfapefoaidbinmjnm"))
hl.bind("XF86Calculator", hl.dsp.exec_cmd("sh -c 'command -v kcalc >/dev/null && exec kcalc || exec galculator || exec gnome-calculator || notify-send Calculator \"Instala kcalc o galculator\"'"))

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

hl.window_rule({
    name = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move = { 20, "monitor_h-120" },
    float = true,
})

-- Widgets (Super+A WhatsApp, Super+G Music): floating, fixed size/position, each in
-- its own special workspace so toggling is a single dispatch (scripts/widget.sh).
hl.window_rule({
    name = "youtube-music-widget",
    match = { class = "vivaldi-cinhimbnkkaeohfgghhklpknlkffjgod-Default" },
    float = true,
    workspace = "special:music silent",
    size = { 480, 620 },
    move = { 40, 40 },
})

hl.window_rule({
    name = "whatsapp-widget",
    match = { class = "vivaldi-hnpfjngllnobngcgfapefoaidbinmjnm-Default" },
    float = true,
    workspace = "special:whatsapp silent",
    size = { 880, 680 },
    move = { 40, 40 },
})

hl.window_rule({
    name = "steam-client",
    match = { class = "^steam$" },
    workspace = "5",
})

hl.window_rule({
    name = "taskbar-hero-decor",
    match = { class = "steam_app_3678970" },
    border_size = 0,
    rounding = 0,
    border_color = { colors = { "rgba(00000000)", "rgba(00000000)" } },
    no_shadow = true,
    decorate = false,
    float = true,
    no_initial_focus = true,
    focus_on_activate = false,
})

hl.window_rule({
    name = "steam-no-decor",
    match = { class = "^steam_app_(?!3678970)" },
    fullscreen = true,
    border_size = 0,
})

hl.window_rule({
    name = "pwvucontrol-panel",
    match = { class = "pwvucontrol" },
    float = true,
    size = { 520, 680 },
    center = true,
})

