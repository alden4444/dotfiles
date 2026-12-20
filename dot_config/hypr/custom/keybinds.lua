-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter
-- See the corresponding files in ~/.config/hypr/hyprland for examples

-- hl.bind("SUPER + M", hl.dsp.workspace.toggle_special("music"), { description = "Workspace: Toggle music scratchpad" })
-- hl.bind("CTRL + SUPER + M", hl.dsp.window.move({ workspace = "special:music", follow = false }), { description = "Window: Send to music scratchpad" })

-- Googlebook OS Keyboard Shortcuts Helper (Meta + /)
hl.bind("SUPER + Slash", function()
    hl.dispatch(hl.dsp.global("quickshell:shortcuts"))
end, { description = "Shell: Keyboard Shortcuts Helper" })

-- Flicker-free display standby/wake via DDC/CI (VCP D6: 02 Standby / 01 On).
-- Sleeps only the monitor under the mouse cursor without blinking the other display.
-- Pressing again wakes the sleeping monitor from either screen.
local toggleDpmsScript = HOME .. "/.config/hypr/custom/scripts/toggle-dpms.sh"
hl.bind("SUPER + SHIFT + D", function()
    local mon = hl.get_monitor_at_cursor()
    if not mon then return end
    hl.exec_cmd(toggleDpmsScript .. " --cursor " .. mon.name)
end, { locked = true, description = "Screen: Toggle display standby (cursor monitor)" })

-- Launch Minecraft (1.21.11 PVP) via Prism Launcher
hl.bind("SUPER + G", hl.dsp.exec_cmd('prismlauncher --launch "1.21.11 PVP"'), { description = "App: Minecraft (1.21.11 PVP)" })

local macroActiveFile = "/run/user/" .. tostring(tonumber(io.popen("id -u"):read("*l")) or 1000) .. "/mc-macro-active"

-- Exit special workspace before opening file manager so fullscreen apps (e.g. Minecraft) in special mode aren't disturbed/killed
pcall(hl.unbind, "SUPER + E")
hl.bind("SUPER + E", function()
    if is_file_exists(macroActiveFile) then return end
    local win = hl.get_active_window()
    if win and win.workspace and win.workspace.name then
        local special_name = win.workspace.name:match("^special:(.+)")
        if special_name then
            hl.dispatch(hl.dsp.workspace.toggle_special(special_name))
        end
    end
    hl.exec_cmd(fileManager)
end, { description = "App: File manager" })

-- Prevent Minecraft macros (which tap Q/E) from closing the active window if Super is held
pcall(hl.unbind, "SUPER + Q")
hl.bind("SUPER + Q", function()
    if is_file_exists(macroActiveFile) then return end
    hl.dispatch(hl.dsp.window.close())
end, { description = "Window: Close" })

-- Launch Zen Browser with Super+Shift+W
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("zen-browser"), { description = "App: Zen Browser" })

-- Save last 50s gameplay clip via GPU Screen Recorder (no portal popup, zero OBS overhead)
hl.bind("F10", hl.dsp.exec_cmd("pkill -SIGUSR1 -f '^gpu-screen-recorder' && notify-send -t 2000 'Clip saved' 'Last 50s saved to ~/Recordings'"), { description = "Clips: Save 50s replay (gpu-screen-recorder)" })

-- Load custom keybind overrides created in Googlebook OS Keyboard Shortcuts App
local gbShortcuts = (os.getenv("HOME") or "") .. "/.config/quickshell-profiles/googlebook/custom-shortcuts.lua"
if is_file_exists(gbShortcuts) then
    pcall(dofile, gbShortcuts)
end
