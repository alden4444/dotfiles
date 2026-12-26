#!/usr/bin/env bash
# Toggle desktop peek on the current workspace by stashing/restoring its windows
# in a per-workspace special workspace (special:peek_<id>).
set -euo pipefail

ws_id="$(hyprctl activeworkspace -j | jq -r '.id')"
[[ -n "$ws_id" && "$ws_id" != "null" ]] || exit 0

state_dir="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
state_file="$state_dir/hypr-peek-${ws_id}.state"
special_ws="special:peek_${ws_id}"

clients_json="$(hyprctl clients -j)"

if [[ -s "$state_file" ]]; then
    # Restore any stashed windows that still exist
    batch=""
    while IFS= read -r addr; do
        [[ -z "$addr" ]] && continue
        if jq -e --arg a "$addr" 'any(.[]; .address == $a)' <<<"$clients_json" >/dev/null; then
            batch+="dispatch movetoworkspacesilent ${ws_id},address:${addr};"
        fi
    done < "$state_file"
    rm -f "$state_file"
    if [[ -n "$batch" ]]; then
        hyprctl --batch "$batch" >/dev/null
        exit 0
    fi
fi

# Stash all mapped windows currently on this workspace
mapfile -t addrs < <(
    jq -r --argjson ws "$ws_id" \
        '.[] | select(.workspace.id == $ws and .mapped == true) | .address' \
        <<<"$clients_json"
)

(( ${#addrs[@]} == 0 )) && exit 0

printf '%s\n' "${addrs[@]}" > "$state_file"
batch=""
for addr in "${addrs[@]}"; do
    batch+="dispatch movetoworkspacesilent ${special_ws},address:${addr};"
done
hyprctl --batch "$batch" >/dev/null
