#!/usr/bin/env bash
# =============================================================================
# volume-menu.sh — fuzzel audio menu (Waybar wireplumber click)
# EN: Short daily menu + "Más opciones…" sub-menu (USB/BT/HDA advanced).
# ES (GT): Menú corto pa' lo de todos los días — estado real de vol/mic, salidas,
#     entradas alsa_input, arreglar auriculares; lo raro va en Más opciones, cuate.
# Middle-click waybar → pwvucontrol (ver CONFIG-NOTAS.txt).
# =============================================================================
set -euo pipefail

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
SCRIPT_DIR="$CONFIG/hypr/tools/audio"

MENU="$CONFIG/hypr/scripts/menu.sh"

sink_description() {
    pactl list sinks 2>/dev/null | awk -v target="$1" '
        $1 == "Name:" && $2 == target { found=1; next }
        found && $1 == "Description:" {
            $1 = ""
            sub(/^ /, "")
            print
            exit
        }
    '
}

source_description() {
    pactl list sources 2>/dev/null | awk -v target="$1" '
        $1 == "Name:" && $2 == target { found=1; next }
        found && $1 == "Description:" {
            $1 = ""
            sub(/^ /, "")
            print
            exit
        }
    '
}

default_sink_name() {
    pactl get-default-sink 2>/dev/null || true
}

default_source_name() {
    pactl get-default-source 2>/dev/null || true
}

# EN: pactl % is reliable; wpctl @DEFAULT_* aliases often lie.
volume_pct_sink() {
    local name pct
    name=$(default_sink_name)
    [ -n "${name:-}" ] || { printf '?'; return; }
    pct=$(pactl get-sink-volume "$name" 2>/dev/null | awk -F/ '/Volume:/ { gsub(/%/,"",$2); gsub(/^ +| +$/,"",$2); print $2; exit }')
    [ -n "${pct:-}" ] || pct="?"
    printf '%s' "$pct"
}

volume_pct_source() {
    local name pct
    name=$(default_source_name)
    [ -n "${name:-}" ] || { printf '?'; return; }
    pct=$(pactl get-source-volume "$name" 2>/dev/null | awk -F/ '/Volume:/ { gsub(/%/,"",$2); gsub(/^ +| +$/,"",$2); print $2; exit }')
    [ -n "${pct:-}" ] || pct="?"
    printf '%s' "$pct"
}

is_sink_muted() {
    local name
    name=$(default_sink_name)
    [ -n "${name:-}" ] && pactl get-sink-mute "$name" 2>/dev/null | awk '/Mute:/ { print $2; exit }' | grep -q yes
}

is_source_muted() {
    local name
    name=$(default_source_name)
    [ -n "${name:-}" ] && pactl get-source-mute "$name" 2>/dev/null | awk '/Mute:/ { print $2; exit }' | grep -q yes
}

list_capture_sources() {
    pactl list sources short 2>/dev/null | awk '
        $2 ~ /^alsa_input\./ && $2 !~ /\.monitor$/ { print $2 }
        $2 == "browser-mic-sink.monitor" { print $2 }
    '
}

has_usb_audio_card() {
    pactl list cards short 2>/dev/null | awk '$2 ~ /^alsa_card\.usb-/ { found=1; exit } END { exit !found }'
}

has_bluetooth_card() {
    pactl list cards short 2>/dev/null | awk '$2 ~ /^bluez_card\./ { found=1; exit } END { exit !found }'
}

truncate_label() {
    local s="$1" max="${2:-36}"
    if [ "${#s}" -gt "$max" ]; then
        printf '%s…' "${s:0:$((max - 1))}"
    else
        printf '%s' "$s"
    fi
}

build_status_line() {
    local vol_pct mic_pct sink_desc
    vol_pct=$(volume_pct_sink)
    mic_pct=$(volume_pct_source)
    sink_desc=$(sink_description "$(default_sink_name)" 2>/dev/null || true)
    [ -n "${sink_desc:-}" ] || sink_desc="?"
    sink_desc=$(truncate_label "$sink_desc" 28)
    printf 'Salida %s%% · Mic %s%% · %s' "$vol_pct" "$mic_pct" "$sink_desc"
}

append_sinks() {
    local menu="$1" default_sink desc name prefix
    default_sink=$(default_sink_name)
    menu+=$'\n'"Salidas:"
    while IFS=$'\t' read -r _ name _rest; do
        [ -n "${name:-}" ] || continue
        desc=$(sink_description "$name")
        [ -n "$desc" ] || desc="$name"
        prefix=""
        [ "$name" = "$default_sink" ] && prefix="* "
        menu+=$'\n'"${prefix}${desc}"
    done < <(pactl list sinks short 2>/dev/null || true)
    printf '%s' "$menu"
}

append_sources() {
    local menu="$1" default_source desc name prefix count=0
    default_source=$(default_source_name)
    menu+=$'\n'"Entradas:"
    while IFS= read -r name; do
        [ -n "${name:-}" ] || continue
        count=$((count + 1))
        desc=$(source_description "$name")
        [ -n "$desc" ] || desc="$name"
        prefix=""
        [ "$name" = "$default_source" ] && prefix="* "
        menu+=$'\n'"${prefix}${desc}"
    done < <(list_capture_sources)
    if [ "$count" -eq 0 ]; then
        menu+=$'\n'"(sin mic — Arreglar auriculares)"
    fi
    printf '%s' "$menu"
}

build_menu_main() {
    local vol_pct mic_pct mute_label mic_mute_label menu

    vol_pct=$(volume_pct_sink)
    mic_pct=$(volume_pct_source)
    if is_sink_muted; then
        mute_label="Activar sonido (salida)"
    else
        mute_label="Silenciar salida"
    fi
    if is_source_muted; then
        mic_mute_label="Activar micrófono"
    else
        mic_mute_label="Silenciar micrófono"
    fi

    menu=$(build_status_line)
    menu+=$'\n'"${mute_label}"
    menu+=$'\n'"Subir volumen (+5%)"
    menu+=$'\n'"Bajar volumen (-5%)"
    menu+=$'\n'"Volumen 50%"
    menu+=$'\n'"Volumen 100%  (actual: ${vol_pct}%)"
    menu=$(append_sinks "$menu")
    menu+=$'\n'"${mic_mute_label}"
    menu+=$'\n'"Subir mic (+5%)"
    menu+=$'\n'"Bajar mic (-5%)"
    menu+=$'\n'"Mic 100%  (actual: ${mic_pct}%)"
    menu=$(append_sources "$menu")
    menu+=$'\n'"Arreglar auriculares (USB + jack TRRS)"
    menu+=$'\n'"Prueba y diagnóstico E/S"
    menu+=$'\n'"Panel de audio"
    menu+=$'\n'"Probar mic (vocaroo)"
    menu+=$'\n'"Permisos mic Vivaldi"
    menu+=$'\n'"Más opciones…"
    menu+=$'\n'"Reiniciar PipeWire"
    printf '%s\n' "$menu"
}

build_menu_advanced() {
    local menu="« Volver al menú principal"
    if has_usb_audio_card; then
        menu+=$'\n'"USB pro-audio (web)"
        menu+=$'\n'"Mic virtual estéreo (web)"
    fi
    if has_bluetooth_card; then
        menu+=$'\n'"Modo llamada BT (HFP)"
    fi
    menu+=$'\n'"Diagnóstico mic Vivaldi (watch)"
    menu+=$'\n'"Diagnóstico audio (detalle)"
    menu+=$'\n'"Jack TRRS — estado HDA"
    printf '%s\n' "$menu"
}

run_menu() {
    local builder="$1"
    local menu lines
    menu=$($builder)
    lines=$(printf '%s\n' "$menu" | wc -l)
    [ "$lines" -gt 14 ] && lines=14
    printf '%s\n' "$menu" | "$MENU" "Audio" 56 "$lines"
}

find_sink_by_label() {
    local label="$1"
    local desc name

    label="${label#\* }"
    while IFS=$'\t' read -r _ name _rest; do
        [ -n "${name:-}" ] || continue
        desc=$(sink_description "$name")
        [ -n "$desc" ] || desc="$name"
        if [ "$label" = "$desc" ]; then
            printf '%s\n' "$name"
            return 0
        fi
    done < <(pactl list sinks short 2>/dev/null || true)
    return 1
}

find_source_by_label() {
    local label="$1"
    local desc name

    label="${label#\* }"
    while IFS= read -r name; do
        [ -n "${name:-}" ] || continue
        desc=$(source_description "$name")
        [ -n "$desc" ] || desc="$name"
        if [ "$label" = "$desc" ]; then
            printf '%s\n' "$name"
            return 0
        fi
    done < <(list_capture_sources)
    return 1
}

enable_bluetooth_hfp() {
    local card profile
    while IFS=$'\t' read -r _ card _; do
        [[ "$card" == bluez_card.* ]] || continue
        profile=$(pactl list cards 2>/dev/null | awk -v c="$card" '
            $1 == "Name:" && $2 == c { in_card=1; next }
            in_card && /^[[:space:]]+headset-head-unit:/ { print "headset-head-unit"; exit }
            in_card && /^[[:space:]]+headset_head_unit:/ { print "headset_head_unit"; exit }
        ')
        [ -n "${profile:-}" ] || continue
        pactl set-card-profile "$card" "$profile" 2>/dev/null || true
        notify-send "Audio" "Bluetooth: perfil $profile" 2>/dev/null || true
        return 0
    done < <(pactl list cards short 2>/dev/null || true)
    notify-send "Audio" "No hay auricular BT con HFP conectado" 2>/dev/null || true
}

open_selftest() {
    kitty -e bash "$SCRIPT_DIR/audio-selftest.sh" 2>/dev/null \
        || alacritty -e bash "$SCRIPT_DIR/audio-selftest.sh" 2>/dev/null \
        || bash "$SCRIPT_DIR/audio-selftest.sh"
}

open_audio_diagnose() {
    kitty -e bash "$SCRIPT_DIR/audio-diagnose.sh" 2>/dev/null \
        || alacritty -e bash "$SCRIPT_DIR/audio-diagnose.sh" 2>/dev/null \
        || bash "$SCRIPT_DIR/audio-diagnose.sh"
}

open_vivaldi_mic_watch() {
    kitty -e bash "$SCRIPT_DIR/browser-mic-test.sh" --watch 2>/dev/null \
        || alacritty -e bash "$SCRIPT_DIR/browser-mic-test.sh" --watch 2>/dev/null \
        || bash "$SCRIPT_DIR/browser-mic-test.sh" --watch
}

open_hda_status() {
    kitty -e bash "$SCRIPT_DIR/setup-alc222-hda.sh" status 2>/dev/null \
        || alacritty -e bash "$SCRIPT_DIR/setup-alc222-hda.sh" status 2>/dev/null \
        || bash "$SCRIPT_DIR/setup-alc222-hda.sh" status
}

run_headset_fix() {
    bash "$SCRIPT_DIR/usb-headset-fix.sh"
    notify-send "Audio" "Auriculares revisados (USB + jack TRRS)" 2>/dev/null || true
}

handle_selection() {
    local selected="$1"
    local sink_name source_name

    case "$selected" in
        ""|Salidas:|Entradas:)
            return 0
            ;;
        \(sin\ mic\ —\ Arreglar\ auriculares\))
            return 0
            ;;
        Salida\ *' · Mic '*)
            return 0
            ;;
        Silenciar\ salida|Activar\ sonido\ \(salida\))
            pactl set-sink-mute @DEFAULT_SINK@ toggle 2>/dev/null \
                || wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
            ;;
        "Subir volumen (+5%)")
            pactl set-sink-volume @DEFAULT_SINK@ +5% 2>/dev/null \
                || wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+
            ;;
        "Bajar volumen (-5%)")
            pactl set-sink-volume @DEFAULT_SINK@ -5% 2>/dev/null \
                || wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
            ;;
        "Volumen 50%")
            pactl set-sink-volume @DEFAULT_SINK@ 50% 2>/dev/null \
                || wpctl set-volume @DEFAULT_AUDIO_SINK@ 50%
            ;;
        Volumen\ 100%*)
            pactl set-sink-volume @DEFAULT_SINK@ 100% 2>/dev/null \
                || wpctl set-volume @DEFAULT_AUDIO_SINK@ 100%
            ;;
        Silenciar\ micrófono|Activar\ micrófono)
            pactl set-source-mute @DEFAULT_SOURCE@ toggle 2>/dev/null \
                || wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
            ;;
        "Subir mic (+5%)")
            pactl set-source-volume @DEFAULT_SOURCE@ +5% 2>/dev/null \
                || wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 5%+
            ;;
        "Bajar mic (-5%)")
            pactl set-source-volume @DEFAULT_SOURCE@ -5% 2>/dev/null \
                || wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 5%-
            ;;
        Mic\ 100%*)
            pactl set-source-volume @DEFAULT_SOURCE@ 100% 2>/dev/null \
                || wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 100%
            ;;
        "Arreglar auriculares (USB + jack TRRS)")
            run_headset_fix
            ;;
        "Prueba y diagnóstico E/S")
            open_selftest
            ;;
        "Panel de audio")
            bash "$CONFIG/waybar/scripts/pwvucontrol-launch.sh" &
            ;;
        "Probar mic (vocaroo)")
            bash "$SCRIPT_DIR/browser-mic-test.sh" --vocaroo &
            ;;
        "Permisos mic Vivaldi")
            bash "$SCRIPT_DIR/browser-mic-test.sh" --settings &
            ;;
        "Reiniciar PipeWire")
            systemctl --user restart wireplumber pipewire pipewire-pulse
            sleep 0.5
            bash "$SCRIPT_DIR/usb-headset-fix.sh" 2>/dev/null || true
            notify-send "Audio" "PipeWire reiniciado" 2>/dev/null || true
            ;;
        "Más opciones…")
            return 2
            ;;
        "« Volver al menú principal")
            return 3
            ;;
        "USB pro-audio (web)")
            if bash "$SCRIPT_DIR/usb-headset-pro-audio.sh"; then
                notify-send "Audio" "Perfil pro-audio USB" 2>/dev/null || true
            else
                notify-send "Audio" "pro-audio no disponible" 2>/dev/null || true
            fi
            ;;
        "Mic virtual estéreo (web)")
            if bash "$SCRIPT_DIR/browser-mic-stereo.sh"; then
                notify-send "Audio" "Mic estéreo virtual activo" 2>/dev/null || true
            else
                notify-send "Audio" "No se pudo crear mic estéreo virtual" 2>/dev/null || true
            fi
            ;;
        "Modo llamada BT (HFP)")
            enable_bluetooth_hfp
            ;;
        "Diagnóstico mic Vivaldi (watch)")
            open_vivaldi_mic_watch
            ;;
        "Diagnóstico audio (detalle)")
            open_audio_diagnose
            ;;
        "Jack TRRS — estado HDA")
            open_hda_status
            ;;
        *)
            if sink_name=$(find_sink_by_label "$selected" 2>/dev/null); then
                wpctl set-default "$sink_name" 2>/dev/null || pactl set-default-sink "$sink_name"
                notify-send "Audio" "Salida: $selected" 2>/dev/null || true
            elif source_name=$(find_source_by_label "$selected" 2>/dev/null); then
                wpctl set-default "$source_name" 2>/dev/null || pactl set-default-source "$source_name"
                notify-send "Audio" "Micrófono: $selected" 2>/dev/null || true
            fi
            ;;
    esac
    return 0
}

main() {
    local mode="${1:-main}"
    local selected rc

    while true; do
        if [ "$mode" = advanced ]; then
            selected=$(run_menu build_menu_advanced) || exit 0
        else
            selected=$(run_menu build_menu_main) || exit 0
        fi
        handle_selection "$selected"
        rc=$?
        case "$rc" in
            2) mode=advanced; continue ;;
            3) mode=main; continue ;;
            *) exit 0 ;;
        esac
    done
}

main "$@"
