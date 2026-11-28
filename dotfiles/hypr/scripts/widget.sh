#!/usr/bin/env bash
# widget.sh <name> <app-id> — show/hide a floating app "widget".
#
# Each widget lives in its own special workspace (special:<name>); size and
# position come from window rules in hyprland.lua, not from this script.
# Toggling = one dispatch. If the app is not running it is launched first
# (the rule sends it to the special workspace) and then revealed.
set -eu

NAME="${1:?usage: widget.sh <name> <vivaldi-app-id>}"
APP_ID="${2:?usage: widget.sh <name> <vivaldi-app-id>}"
CLASS="vivaldi-${APP_ID}-Default"

running() { hyprctl clients | grep -q "class: ${CLASS}\$"; }
toggle()  { hyprctl dispatch "hl.dsp.workspace.toggle_special(\"${NAME}\")" >/dev/null; }

if ! running; then
    setsid -f /opt/vivaldi/vivaldi --profile-directory=Default --app-id="$APP_ID" >/dev/null 2>&1
    for _ in $(seq 1 50); do
        running && break
        sleep 0.2
    done
    running || exit 1
    sleep 0.3
fi

toggle
