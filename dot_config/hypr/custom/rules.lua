-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter
-- See the corresponding files in ~/.config/hypr/hyprland for examples

local aoc_monitor = "desc:AOC CU34G2XP 1Q1Q7HA003288"
local hp_monitor = "desc:HP Inc. HP Z32 CN48430JWG"

hl.workspace_rule({ workspace = "1", monitor = aoc_monitor, default = true })
hl.workspace_rule({ workspace = "2", monitor = hp_monitor, default = true })
for i = 3, 10 do
    hl.workspace_rule({ workspace = tostring(i), monitor = hp_monitor })
end

-- Prevent idle/lockscreen/sleep while BeamNG.drive (BeamMP) is open
hl.window_rule({ match = { class = "^(BeamNG\\.drive)$" }, idle_inhibit = "always" })

-- Googlebook OS (Aluminium) Frosted Glass Kawase Blur Rules
hl.layer_rule({ match = { namespace = "quickshell:gb_.*" }, blur = true })
hl.layer_rule({ match = { namespace = "quickshell:gb_.*" }, blur_popups = true })
hl.layer_rule({ match = { namespace = "quickshell:gb_.*" }, ignore_alpha = 0.12 })
hl.layer_rule({ match = { namespace = "quickshell:gb_.*" }, xray = false })
hl.layer_rule({ match = { namespace = "quickshell:gb_shade" }, no_anim = true })
hl.layer_rule({ match = { namespace = "quickshell:gb_notif" }, no_anim = true })
hl.layer_rule({ match = { namespace = "quickshell:gb_drawer" }, no_anim = true })
hl.layer_rule({ match = { namespace = "quickshell:gb_menu" }, no_anim = true })
hl.window_rule({ match = { title = "^(Keyboard Shortcuts — Settings|Googlebook Settings)$" }, float = true })

-- Minecraft: launch silently into special:special workspace and always fullscreen
-- Match by title too because native Wayland GLFW leaves app_id (class) empty
hl.window_rule({ match = { title = "^[Mm]inecraft.*" }, workspace = "special:special silent" })
hl.window_rule({ match = { title = "^[Mm]inecraft.*" }, fullscreen = true })
hl.window_rule({ match = { class = "^(org\\.prismlauncher\\.PrismLauncher|PrismLauncher)$" }, workspace = "special:special silent" })

-- OBS: keep out of sight on a silent special workspace (toggle with `hyprctl dispatch togglespecialworkspace obs`)
hl.window_rule({ match = { class = "^(com\\.obsproject\\.Studio|obs)$" }, workspace = "special:obs silent" })

-- Lucid shell windows & layer rules
hl.window_rule({ name = "float-lucid-settings", match = { class = "org.quickshell", title = "Lucid Settings" }, float = true, size = "1180 800", center = true })
hl.window_rule({ name = "float-lucid-choosers", match = { class = "^(org\\.gnome\\.Nautilus|xdg-desktop-portal-gtk|xdg-desktop-portal-gnome|zenity|org\\.kde\\.kdialog|kdialog)$", title = "^(Choose an account picture|Choose a template|Choose a colour scheme|Export the palette|Add wallpaper|Save received files to|Send files|Send to .+)$" }, float = true, center = true })
hl.layer_rule({ match = { namespace = "lucid-pointer" }, no_anim = true })

-- M3X Glass support on quickshell:bar: blur only frosted panels (alpha >= 0.60)
-- so soft MultiEffect drop shadows (alpha <= 0.44) never pick up rectangular blur halos.
hl.layer_rule({ match = { namespace = "quickshell:bar" }, blur = true })
hl.layer_rule({ match = { namespace = "quickshell:bar" }, ignore_alpha = 0.60 })
hl.layer_rule({ match = { namespace = "quickshell:bar" }, xray = false })
hl.layer_rule({ match = { namespace = "quickshell:wallpaper" }, blur = false })

-- Edge-flush floating XWayland apps (e.g. Roblox Studio / Wine at x = 2753, 1px from DP-3):
-- suppress outer border/shadow overhang so their bounding box never crosses onto the adjacent monitor.
hl.window_rule({ match = { class = "^(robloxstudiobeta\\.exe)$" }, border_size = 0, no_shadow = true })


