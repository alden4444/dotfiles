//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "config"
import "theme"
import "services"
import "modules/wallpaper"
import "modules/bar"
import "modules/dock"
import "modules/quicksettings"
import "modules/launcher"
import "modules/notifications"
import "modules/osd"
import "modules/lock"
import "modules/polkit"

// Material 3 Expressive (M3X) Desktop Companion Shell for Pixel 9 / Googlebook OS.
ShellRoot {
    id: root

    // Instantiate session-global security & inhibitor singletons immediately
    Connections { target: PolkitService }
    Connections { target: SystemModesService }
    Connections { target: AudioService }

    // Pre-warm DesktopEntries & icon theme cache shortly after startup
    Timer {
        interval: 500
        running: true
        repeat: false
        onTriggered: {
            const _count = AppsService.all.length;
            Quickshell.iconPath("system-file-manager", true);
        }
    }

    // ── Per-Screen Surfaces (Multi-Monitor Reactive via Variants) ──
    Variants {
        model: Quickshell.screens
        WallpaperBackground {}
    }

    Variants {
        model: Quickshell.screens
        TopBar {}
    }

    Variants {
        model: Quickshell.screens
        FloatingDock {}
    }

    Variants {
        model: Quickshell.screens
        QuickSettingsPanel {}
    }

    Variants {
        model: Quickshell.screens
        LauncherModal {}
    }

    Variants {
        model: Quickshell.screens
        CalendarNotifSheet {}
    }

    Variants {
        model: Quickshell.screens
        NotificationPopups {}
    }

    Variants {
        model: Quickshell.screens
        OsdOverlay {}
    }

    Variants {
        model: Quickshell.screens
        PolkitModal {}
    }

    // Session Lock Screen (PAM "su")
    LockScreen {}

    // ── Hyprland Global Shortcuts (100% Compatible with ~/.config/hypr/*) ──
    GlobalShortcut {
        name: "launcher"
        description: "Toggle M3X App Launcher"
        onPressed: ShellState.toggleLauncher(Hyprland.focusedMonitor?.name ?? "")
    }

    GlobalShortcut {
        name: "controlcenter"
        description: "Toggle M3X Quick Settings"
        onPressed: ShellState.toggleQuickSettings(Hyprland.focusedMonitor?.name ?? "")
    }

    GlobalShortcut {
        name: "wallpaper"
        description: "Toggle M3X Wallpaper Studio"
        onPressed: ShellState.toggleWallpaperStudio(Hyprland.focusedMonitor?.name ?? "")
    }

    GlobalShortcut {
        name: "theme"
        description: "Toggle M3X Dark / Light Mode"
        onPressed: SystemModesService.toggleDarkMode()
    }

    GlobalShortcut {
        name: "bar"
        description: "Toggle Top Bar & Dock visibility"
        onPressed: ShellState.toggleBar()
    }

    GlobalShortcut {
        name: "calendar"
        description: "Toggle Calendar & Notification Center"
        onPressed: ShellState.toggleCalendar(Hyprland.focusedMonitor?.name ?? "")
    }

    GlobalShortcut {
        name: "settings"
        description: "Toggle M3X Quick Settings"
        onPressed: ShellState.toggleQuickSettings(Hyprland.focusedMonitor?.name ?? "")
    }

    GlobalShortcut {
        name: "shortcuts"
        description: "Open Launcher Search"
        onPressed: ShellState.toggleLauncher(Hyprland.focusedMonitor?.name ?? "")
    }

    GlobalShortcut {
        name: "overviewWorkspacesToggle"
        description: "Toggle Launcher"
        onPressed: ShellState.toggleLauncher(Hyprland.focusedMonitor?.name ?? "")
    }

    GlobalShortcut {
        name: "logout"
        description: "Open Quick Settings Power Actions"
        onPressed: {
            ShellState.toggleQuickSettings(Hyprland.focusedMonitor?.name ?? "");
        }
    }

    GlobalShortcut {
        name: "lock"
        description: "Lock the session"
        onPressed: {
            ShellState.closeAllPanels();
            LockService.lock();
        }
    }

    GlobalShortcut {
        name: "brightnessUp"
        description: "Increase focused monitor brightness"
        onPressed: BrightnessService.stepFocused(ShellConfig.brightnessStep)
    }

    GlobalShortcut {
        name: "brightnessDown"
        description: "Decrease focused monitor brightness"
        onPressed: BrightnessService.stepFocused(-ShellConfig.brightnessStep)
    }

    GlobalShortcut {
        name: "volumeUp"
        description: "Increase audio volume"
        onPressed: AudioService.stepVolume(ShellConfig.volumeStep)
    }

    GlobalShortcut {
        name: "volumeDown"
        description: "Decrease audio volume"
        onPressed: AudioService.stepVolume(-ShellConfig.volumeStep)
    }

    GlobalShortcut {
        name: "volumeMute"
        description: "Toggle audio mute"
        onPressed: AudioService.toggleMute()
    }

    GlobalShortcut {
        name: "nightlight"
        description: "Toggle Night Light"
        onPressed: SystemModesService.toggleNightLight()
    }

    GlobalShortcut {
        name: "gamemode"
        description: "Toggle Game Mode"
        onPressed: SystemModesService.toggleGameMode()
    }

    // ── IPC Handlers (100% Compatible with wl-paste cliphistService & keybinds) ──
    IpcHandler {
        target: "launcher"
        function toggle() { ShellState.toggleLauncher(Hyprland.focusedMonitor?.name ?? ""); }
        function open() { ShellState.openLauncherWith("", Hyprland.focusedMonitor?.name ?? ""); }
        function close() { ShellState.launcherOpen = false; }
    }

    IpcHandler {
        target: "controlcenter"
        function toggle() { ShellState.toggleQuickSettings(Hyprland.focusedMonitor?.name ?? ""); }
        function open() {
            ShellState.closeAllPanels();
            ShellState.activeScreenName = Hyprland.focusedMonitor?.name ?? "";
            ShellState.quickSettingsOpen = true;
        }
        function close() { ShellState.quickSettingsOpen = false; }
    }

    IpcHandler {
        target: "wallpaper"
        function toggle() { ShellState.toggleWallpaperStudio(Hyprland.focusedMonitor?.name ?? ""); }
        function open() { ShellState.openLauncherWith("/w ", Hyprland.focusedMonitor?.name ?? ""); }
        function close() { ShellState.launcherOpen = false; }
    }

    IpcHandler {
        target: "theme"
        function toggle() { SystemModesService.toggleDarkMode(); }
    }

    IpcHandler {
        target: "bar"
        function toggle() { ShellState.toggleBar(); }
        function open() { ShellState.barVisible = true; }
        function close() { ShellState.barVisible = false; }
    }

    IpcHandler {
        target: "calendar"
        function toggle() { ShellState.toggleCalendar(Hyprland.focusedMonitor?.name ?? ""); }
        function open() {
            ShellState.closeAllPanels();
            ShellState.activeScreenName = Hyprland.focusedMonitor?.name ?? "";
            ShellState.calendarOpen = true;
        }
        function close() { ShellState.calendarOpen = false; }
    }

    IpcHandler {
        target: "settings"
        function toggle() { ShellState.toggleQuickSettings(Hyprland.focusedMonitor?.name ?? ""); }
        function open() { ShellState.quickSettingsOpen = true; }
        function close() { ShellState.quickSettingsOpen = false; }
    }

    IpcHandler {
        target: "logout"
        function toggle() { ShellState.toggleQuickSettings(Hyprland.focusedMonitor?.name ?? ""); }
        function open() { ShellState.quickSettingsOpen = true; }
        function close() { ShellState.quickSettingsOpen = false; }
    }

    IpcHandler {
        target: "lock"
        function lock() {
            ShellState.closeAllPanels();
            LockService.lock();
        }
        function isLocked(): bool { return LockService.locked; }
    }

    IpcHandler {
        target: "cliphistService"
        function update() { ClipboardService.refresh(); }
    }

    IpcHandler {
        target: "nightlight"
        function toggle() { SystemModesService.toggleNightLight(); }
    }

    IpcHandler {
        target: "gamemode"
        function toggle() { SystemModesService.toggleGameMode(); }
    }

    IpcHandler {
        target: "brightness"
        function adjustFocused(delta: int): void { BrightnessService.stepFocused(delta); }
        function setFocused(value: int): void { BrightnessService.setFocusedBrightness(value, true); }
        function increment(): void { BrightnessService.stepFocused(ShellConfig.brightnessStep); }
        function decrement(): void { BrightnessService.stepFocused(-ShellConfig.brightnessStep); }
    }
}
