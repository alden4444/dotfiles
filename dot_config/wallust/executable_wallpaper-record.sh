#!/usr/bin/env bash
# Record the last-used wallpaper for a theme in ~/.config/quickshell/wallpaper-state
# and trigger the unified M3 Expressive pipeline so in-shell wallpaper picks recolour the whole desktop.
set -uo pipefail
t="${1:?theme}"; p="${2:?path}"
if [ -z "${qsDir:-}" ]; then
    if [ -f "$HOME/.config/hypr/hyprland/variables.lua" ] && command -v lua >/dev/null 2>&1; then
        qsDir=$(lua -e 'HOME=os.getenv("HOME"); hl={env=function()end}; dofile(HOME.."/.config/hypr/hyprland/variables.lua"); print(qsDir)' 2>/dev/null)
    fi
fi
if [ -z "${qsDir:-}" ] && [ -L "$HOME/.config/quickshell" ]; then
    qsDir="$(readlink -f "$HOME/.config/quickshell")"
fi
if [ -z "${qsDir:-}" ]; then
    if [ -f "$HOME/.config/quickshell/shell.qml" ]; then
        qsDir="$HOME/.config/quickshell"
    else
        qsDir="$HOME/.config/quickshell-profiles/current"
    fi
fi
state="${qsDir}/wallpaper-state"
mkdir -p "$(dirname "$state")"
tmp="$(mktemp)"
[ -f "$state" ] && grep -vP "^${t}\t" "$state" >"$tmp" 2>/dev/null || true
printf '%s\t%s\n' "$t" "$p" >>"$tmp"
mv "$tmp" "$state"

if [ -z "${M3X_IN_PROGRESS:-}" ] && [ -x "$HOME/.local/bin/m3x-apply" ] && [ -f "$p" ]; then
    M3X_IN_PROGRESS=1 "$HOME/.local/bin/m3x-apply" "$p" >/dev/null 2>&1 &
fi
