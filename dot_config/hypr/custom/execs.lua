-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter
-- See the corresponding files in ~/.config/hypr/hyprland for examples

hl.on("hyprland.start", function ()
    hl.exec_cmd("systemctl --user is-active --quiet keyd-mc-watcher || systemctl --user start keyd-mc-watcher")
    hl.exec_cmd("pgrep -x obs >/dev/null || obs --startreplaybuffer --minimize-to-tray --disable-shutdown-check >/dev/null 2>&1")
end)

