-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter
-- See the corresponding files in ~/.config/hypr/hyprland for examples

local customScripts = HOME .. "/.config/hypr/custom/scripts"
local qsIpcCall = "qs -p " .. qsDir .. " ipc call"
local qsIsAlive = qsIpcCall .. " TEST_ALIVE"
local macroActiveFile = "/run/user/" .. tostring(tonumber(io.popen("id -u"):read("*l")) or 1000) .. "/mc-macro-active"

-- Googlebook OS Keyboard Shortcuts Helper (Meta + /)
hl.bind("SUPER + Slash", function()
    hl.dispatch(hl.dsp.global("quickshell:shortcuts"))
end, { description = "Shell: Keyboard Shortcuts Helper" })

-- Flicker-free display standby/wake via DDC/CI (VCP D6: 02 Standby / 01 On).
-- Sleeps only the monitor under the mouse cursor without blinking the other display.
-- Pressing again wakes the sleeping monitor from either screen.
local toggleDpmsScript = customScripts .. "/toggle-dpms.sh"
hl.bind("SUPER + SHIFT + D", function()
    local mon = hl.get_monitor_at_cursor()
    if not mon then return end
    hl.exec_cmd(toggleDpmsScript .. " --cursor " .. mon.name)
end, { locked = true, description = "Screen: Toggle display standby (cursor monitor)" })

-- Launch Minecraft (1.21.11) via Prism Launcher
hl.bind("SUPER + G", hl.dsp.exec_cmd('prismlauncher --launch "1.21.11"'), { description = "App: Minecraft (1.21.11)" })

-- Launch Zen Browser with Super+Shift+W
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("zen-browser"), { description = "App: Zen Browser" })

-- Save last 50s gameplay clip via GPU Screen Recorder (no portal popup, zero OBS overhead)
hl.bind("F10", hl.dsp.exec_cmd("pkill -SIGUSR1 -f '^gpu-screen-recorder' && notify-send -t 2000 'Clip saved' 'Last 50s saved to ~/Recordings'"), { description = "Clips: Save 50s replay (gpu-screen-recorder)" })

-- ============================================================================
-- Googlebook OS 1:1 Keybind Overrides
-- (SUPER + S intentionally kept as special:special scratchpad)
-- ============================================================================

-- Browser on SUPER + B; move Quickshell profile toggle to CTRL + SUPER + B
pcall(hl.unbind, "SUPER + B")
hl.bind("SUPER + B", hl.dsp.exec_cmd(browser), { description = "App: Browser" })
hl.bind("CTRL + SUPER + B", hl.dsp.exec_cmd("~/.local/bin/qs-switch toggle"), { description = "Shell: Toggle Current / Lucid" })

-- Quick settings / control centre on SUPER + Q (keep MC macro guard: macros tap Q)
pcall(hl.unbind, "SUPER + Q")
pcall(hl.unbind, "SUPER + U")
hl.bind("SUPER + Q", function()
    if is_file_exists(macroActiveFile) then return end
    hl.dispatch(hl.dsp.global("quickshell:controlcenter"))
    hl.dispatch(hl.dsp.global("caelestia:utilities"))
end, { description = "Shell: Control centre (Quick Settings)" })

-- System settings on SUPER + I
hl.bind("SUPER + I", function()
    hl.dispatch(hl.dsp.global("quickshell:settings"))
    hl.dispatch(hl.dsp.global("caelestia:nexus"))
end, { description = "Shell: Settings" })

-- Recent apps / workspace overview on SUPER + Tab (active in Lucid profile)
hl.bind("SUPER + Tab", hl.dsp.global("quickshell:overviewWorkspacesToggle"), { description = "Shell: Workspace overview" })

-- Cycle windows forwards / backwards on ALT + Tab / ALT + SHIFT + Tab
hl.bind("ALT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.bring_to_top())
end, { description = "Window: Cycle next" })
hl.bind("ALT + SHIFT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next({ prev = true }))
    hl.dispatch(hl.dsp.window.bring_to_top())
end, { description = "Window: Cycle previous" })

-- Close active window on SUPER + W
pcall(hl.unbind, "SUPER + W")
hl.bind("SUPER + W", hl.dsp.window.close(), { description = "Window: Close" })

-- Swap window left / right on SUPER + [ / ]
pcall(hl.unbind, "SUPER + BracketLeft")
pcall(hl.unbind, "SUPER + BracketRight")
hl.bind("SUPER + BracketLeft", hl.dsp.window.swap({ direction = "l" }), { description = "Window: Swap left" })
hl.bind("SUPER + BracketRight", hl.dsp.window.swap({ direction = "r" }), { description = "Window: Swap right" })

-- Move active window to previous / next workspace on SUPER + SHIFT + [ / ]
hl.bind("SUPER + SHIFT + BracketLeft", hl.dsp.window.move({ workspace = "r-1" }), { description = "Window: Move to previous workspace" })
hl.bind("SUPER + SHIFT + BracketRight", hl.dsp.window.move({ workspace = "r+1" }), { description = "Window: Move to next workspace" })

-- Fullscreen / toggle floating on SUPER + CTRL + Up / Down (plus one-handed SUPER + T)
-- Move Theme switcher from SUPER + T to CTRL + SUPER + T
pcall(hl.unbind, "CTRL + SUPER + Up")
pcall(hl.unbind, "CTRL + SUPER + Down")
pcall(hl.unbind, "SUPER + T")
hl.bind("CTRL + SUPER + Up", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), { description = "Window: Fullscreen" })
hl.bind("SUPER + T", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), { description = "Window: Fullscreen" })
hl.bind("CTRL + SUPER + Down", hl.dsp.window.float({ action = "toggle" }), { description = "Window: Toggle floating" })
hl.bind("CTRL + SUPER + T", function()
    hl.dispatch(hl.dsp.global("quickshell:theme"))
    hl.dispatch(hl.dsp.global("caelestia:nexus"))
end, { description = "Shell: Theme switcher" })

-- Snap / move window left / right on SUPER + CTRL + Left / Right
pcall(hl.unbind, "CTRL + SUPER + Left")
pcall(hl.unbind, "CTRL + SUPER + Right")
hl.bind("CTRL + SUPER + Left", hl.dsp.window.move({ direction = "l" }), { description = "Window: Snap left" })
hl.bind("CTRL + SUPER + Right", hl.dsp.window.move({ direction = "r" }), { description = "Window: Snap right" })

-- Move active window to other monitor on SUPER + CTRL + M
pcall(hl.unbind, "CTRL + SUPER + M")
hl.bind("CTRL + SUPER + M", hl.dsp.exec_cmd(customScripts .. "/move-to-other-monitor.sh"), { description = "Window: Move to other monitor" })

-- Maximise (keeping bars) on SUPER + Equal; minimise on SUPER + Minus (+ restore on SUPER + SHIFT + Minus)
pcall(hl.unbind, "SUPER + Equal")
pcall(hl.unbind, "SUPER + Minus")
hl.bind("SUPER + Equal", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }), { description = "Window: Maximise (keep bars)" })
hl.bind("SUPER + Minus", hl.dsp.window.move({ workspace = "special:minimized", follow = false }), { description = "Window: Minimise" })
hl.bind("SUPER + SHIFT + Minus", hl.dsp.workspace.toggle_special("minimized"), { description = "Window: Restore minimised" })

-- Peek / Unpeek desktop on SUPER + V (keep MC macro guard: instacart taps V when unlocked)
-- Move clipboard history to SUPER + SHIFT + V
pcall(hl.unbind, "SUPER + V")
hl.bind("SUPER + V", function()
    if is_file_exists(macroActiveFile) then return end
    hl.exec_cmd(customScripts .. "/peek-desktop.sh")
end, { description = "Desktop: Peek / Unpeek" })
hl.bind("SUPER + SHIFT + V", hl.dsp.exec_cmd(
    qsIsAlive .. " || pkill fuzzel || cliphist list | fuzzel --match-mode fzf --dmenu | cliphist decode | wl-copy"
), { description = "Utilities: Clipboard history >> clipboard" })

-- App binds (installed apps only: Nautilus on SUPER + F, YT Music on SUPER + Y)
-- Exit special workspace before opening file manager so fullscreen apps in special mode aren't disturbed
pcall(hl.unbind, "SUPER + E")
pcall(hl.unbind, "SUPER + F")
hl.bind("SUPER + F", function()
    local win = hl.get_active_window()
    if win and win.workspace and win.workspace.name then
        local special_name = win.workspace.name:match("^special:(.+)")
        if special_name then
            hl.dispatch(hl.dsp.workspace.toggle_special(special_name))
        end
    end
    hl.exec_cmd("gdbus call --session --dest org.gnome.Nautilus --object-path /org/gnome/Nautilus --method org.freedesktop.Application.Activate '{}' >/dev/null 2>&1 || nautilus")
end, { description = "App: File manager" })

hl.bind("SUPER + Y", hl.dsp.exec_cmd("google-chrome-stable --app=https://music.youtube.com"), { description = "App: YouTube Music" })

-- Load custom keybind overrides created in Googlebook OS Keyboard Shortcuts App
local gbShortcuts = (os.getenv("HOME") or "") .. "/.config/quickshell-profiles/googlebook/custom-shortcuts.lua"
if is_file_exists(gbShortcuts) then
    pcall(dofile, gbShortcuts)
end

-- Load isolated Plane two-way switcher & keybinds
if is_file_exists(HOME .. "/.config/hypr/custom/plane.lua") then
    require("custom.plane")
end
