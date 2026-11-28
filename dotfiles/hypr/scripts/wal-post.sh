#!/usr/bin/env bash
# wal-post.sh — pywal hook: recolor kitty + Hyprland border, refresh night filter.
# Fix: the old version sourced colors.sh under `set -u` and died on FZF_DEFAULT_OPTS,
# so wal reported failure on every wallpaper change.
set -eu

COLORS_JSON="${HOME}/.cache/wal/colors.json"

pkill -USR1 -x kitty 2>/dev/null || true

if [ -f "$COLORS_JSON" ] && command -v jq >/dev/null 2>&1; then
    read -r c1 c4 < <(jq -r '[.colors.color1, .colors.color4] | @tsv' "$COLORS_JSON")
    if [ -n "${c1:-}" ] && [ "$c1" != "null" ]; then
        hyprctl eval "hl.config({ general = { col = { active_border = { colors = { 'rgba(${c1#"#"}ee)', 'rgba(${c4#"#"}ee)' }, angle = 45 } } } })" >/dev/null 2>&1 || true
    fi
fi

# fuzzel colors follow the wallpaper too (included from fuzzel.ini)
if [ -f "$COLORS_JSON" ] && command -v jq >/dev/null 2>&1; then
    jq -r '
      def h: ltrimstr("#");
      "[colors]",
      "background=\(.special.background|h)e6",
      "text=\(.special.foreground|h)ff",
      "prompt=\(.colors.color4|h)ff",
      "placeholder=\(.special.foreground|h)88",
      "input=\(.special.foreground|h)ff",
      "match=\(.colors.color4|h)ff",
      "selection=\(.colors.color1|h)88",
      "selection-text=\(.special.foreground|h)ff",
      "selection-match=\(.colors.color4|h)ff",
      "border=\(.colors.color1|h)cc"
    ' "$COLORS_JSON" >"${HOME}/.config/fuzzel/colors.ini.tmp" \
      && mv "${HOME}/.config/fuzzel/colors.ini.tmp" "${HOME}/.config/fuzzel/colors.ini" || true
fi

bash "${HOME}/.config/hypr/scripts/hyprsunset-schedule.sh" >/dev/null 2>&1 || true
