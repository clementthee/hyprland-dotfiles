#!/usr/bin/env bash
# menu.sh <prompt> [width-chars] [lines] [extra fuzzel args…]
# One dmenu entry point for every desktop menu (reads choices on stdin).
set -eu
prompt="${1:-Menu}"; width="${2:-40}"; lines="${3:-8}"
shift $(( $# > 3 ? 3 : $# ))
exec fuzzel --dmenu --prompt "${prompt}  " --width "$width" --lines "$lines" "$@"
