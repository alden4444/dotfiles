-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter
-- See the corresponding files in ~/.config/hypr/hyprland for examples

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
})

-- Match sensitivity override for hid-1bcf:08a0-mouse when not routed through keyd-virtual-pointer
hl.device({
    name = "hid-1bcf:08a0-mouse",
    accel_profile = "flat",
    sensitivity = 1.0
})

