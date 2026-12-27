-- This file will not be overwritten across dots-hyprland updates.
-- Material 3 Expressive input, render, DPMS, and compositor motion physics.

hl.config({
    input = {
        -- Pointer sensitivity: range from -1.0 to 1.0 (default is 0.0)
        -- Lowered to -0.35 for a controlled, normal desktop feel and precise gaming control
        sensitivity = -0.35,

        -- Flat acceleration disables mouse acceleration curves (adaptive acceleration),
        -- ensuring 1:1 consistent mouse distance-to-aim for Minecraft and FPS games
        accel_profile = "flat",

        -- Disable Caps Lock so pressing it does nothing
        kb_options = "caps:none",
    },
    render = {
        -- Prevent DisplayPort modeset / brief black screen when entering and exiting fullscreen
        send_content_type = false,
        cm_auto_hdr = 0,
    },
    misc = {
        -- Prevent 1px wireless mouse jitter / phantom pointer events from waking monitors.
        -- Intentional mouse movement (>=20px) and key presses are handled by sleep-guard.
        mouse_move_enables_dpms = false,
        key_press_enables_dpms = true,
    },
    general = {
        gaps_workspaces = 0,
    },
})

-- Match sensitivity override for hid-1bcf:08a0-mouse when not routed through keyd-virtual-pointer
hl.device({
    name = "hid-1bcf:08a0-mouse",
    accel_profile = "flat",
    sensitivity = 1.0,
})

-- ── Material 3 Expressive Spatial & Effects Motion Physics ───────────────────
-- Critically-damped M3X spatial deceleration (strict Y <= 1.00 ceiling so windows
-- never overshoot across the x = 2752 seam onto the adjacent monitor) and vertical
-- shared-axis workspace transitions (zero horizontal cross-display slide bleed).
hl.curve("m3xSpatialFast",    { type = "bezier", points = { { 0.12, 0.92 }, { 0.18, 1.00 } } })
hl.curve("m3xSpatialDefault", { type = "bezier", points = { { 0.15, 0.90 }, { 0.20, 1.00 } } })
hl.curve("m3xSpatialExit",    { type = "bezier", points = { { 0.32, 0.00 }, { 0.15, 1.00 } } })
hl.curve("m3xEffects",        { type = "bezier", points = { { 0.20, 0.90 }, { 0.30, 1.00 } } })

hl.animation({ leaf = "windowsIn",          enabled = true, speed = 2.6, bezier = "m3xSpatialFast",    style = "popin 90%" })
hl.animation({ leaf = "windowsOut",         enabled = true, speed = 1.8, bezier = "m3xSpatialExit",    style = "popin 92%" })
hl.animation({ leaf = "windowsMove",        enabled = true, speed = 2.6, bezier = "m3xSpatialDefault", style = "slide" })
hl.animation({ leaf = "fadeIn",             enabled = true, speed = 1.8, bezier = "m3xEffects" })
hl.animation({ leaf = "fadeOut",            enabled = true, speed = 1.5, bezier = "m3xEffects" })
hl.animation({ leaf = "border",             enabled = true, speed = 2.2, bezier = "m3xEffects" })

hl.animation({ leaf = "layersIn",           enabled = true, speed = 2.4, bezier = "m3xSpatialFast",    style = "popin 94%" })
hl.animation({ leaf = "layersOut",          enabled = true, speed = 1.6, bezier = "m3xSpatialExit",    style = "popin 95%" })
hl.animation({ leaf = "fadeLayersIn",       enabled = true, speed = 1.6, bezier = "m3xEffects" })
hl.animation({ leaf = "fadeLayersOut",      enabled = true, speed = 1.4, bezier = "m3xEffects" })

hl.animation({ leaf = "workspaces",         enabled = true, speed = 2.6, bezier = "m3xSpatialDefault", style = "slidefadevert 14%" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = true, speed = 2.6, bezier = "m3xSpatialDefault", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceOut",enabled = true, speed = 1.8, bezier = "m3xSpatialExit",    style = "slidevert" })
hl.animation({ leaf = "zoomFactor",         enabled = true, speed = 2.4, bezier = "m3xSpatialDefault" })
