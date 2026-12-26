-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter
-- See the corresponding files in ~/.config/hypr/hyprland for examples

hl.on("hyprland.start", function ()
    hl.exec_cmd("systemctl --user is-active --quiet keyd-mc-watcher || systemctl --user start keyd-mc-watcher")
    hl.exec_cmd("pgrep -f '^gpu-screen-recorder' >/dev/null || gpu-screen-recorder -w DP-3 -f 60 -r 50 -replay-storage ram -c mp4 -k h264 -q high -a default_output -o \"$HOME/Recordings\" -v no >/tmp/gsr.log 2>&1")
    hl.exec_cmd("pgrep -x nautilus >/dev/null || nautilus --gapplication-service >/dev/null 2>&1")
end)

