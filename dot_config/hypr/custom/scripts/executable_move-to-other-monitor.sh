#!/usr/bin/env bash
# Move the active window to the next monitor's active workspace and follow it.
set -euo pipefail

monitors_json="$(hyprctl monitors -j)"
count="$(jq 'length' <<<"$monitors_json")"
(( count < 2 )) && exit 0

target_ws="$(jq -r '
  (map(.focused) | index(true) // 0) as $idx |
  .[($idx + 1) % length].activeWorkspace.id
' <<<"$monitors_json")"

[[ -n "$target_ws" && "$target_ws" != "null" ]] || exit 0
hyprctl dispatch movetoworkspace "$target_ws" >/dev/null
