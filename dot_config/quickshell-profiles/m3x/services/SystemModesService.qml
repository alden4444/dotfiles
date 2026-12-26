pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "../config"
import "../theme"

// System-level toggles & Phase 1 M3X wallpaper/mode pipeline integration.
Singleton {
    id: root

    property bool nightLightEnabled: false
    property bool caffeineEnabled: false
    property bool gameModeEnabled: false
    property bool recording: false
    property int recordingSeconds: 0

    // Hyprland configured defaults restored when leaving Game Mode (matched to M3X 12px grid)
    readonly property int defaultGapsIn: 6
    readonly property int defaultGapsOut: 12
    readonly property int defaultRounding: 20

    // ── 1. M3X Wallpaper & Dark/Light Theme Pipeline (`~/.local/bin/m3x-apply`) ──
    function applyWallpaper(path, modeOverride) {
        if (!path) return;
        ShellConfig.wallpaper = path;
        const modeArg = modeOverride || (M3Theme.isDark ? "dark" : "light");
        Quickshell.execDetached([
            `${Quickshell.env("HOME")}/.local/bin/m3x-apply`,
            path,
            "--mode",
            modeArg
        ]);
    }

    function toggleDarkMode() {
        const target = M3Theme.isDark ? "light" : "dark";
        Quickshell.execDetached([
            `${Quickshell.env("HOME")}/.local/bin/m3x-apply`,
            ShellConfig.wallpaper,
            "--mode",
            target
        ]);
        ShellState.showModeOsd(
            target === "dark" ? "dark_mode" : "light_mode",
            target === "dark" ? "Dark theme" : "Light theme",
            target === "dark",
            Hyprland.focusedMonitor?.name ?? ""
        );
    }

    // ── 2. Night Light (hyprsunset / wlsunset) ──
    function toggleNightLight() {
        nightLightEnabled = !nightLightEnabled;
        if (nightLightEnabled) {
            const temp = ShellConfig.nightLightTemp;
            Quickshell.execDetached([
                "sh", "-c",
                `if command -v hyprsunset >/dev/null 2>&1; then pkill hyprsunset 2>/dev/null; hyprsunset -t ${temp}; elif command -v wlsunset >/dev/null 2>&1; then pkill wlsunset 2>/dev/null; wlsunset -T ${temp + 400} -t ${temp}; fi`
            ]);
        } else {
            Quickshell.execDetached(["sh", "-c", "pkill hyprsunset 2>/dev/null; pkill wlsunset 2>/dev/null || true"]);
        }
        ShellState.showModeOsd("nightlight", nightLightEnabled ? "Night Light on" : "Night Light off", nightLightEnabled, Hyprland.focusedMonitor?.name ?? "");
    }

    // ── 3. Caffeine / Keep Awake + Automatic BeamMP Idle Inhibitor ──
    property bool beamRunning: false

    Process {
        id: beamProbe
        command: ["sh", "-c", "ps -eo stat=,args= | grep -v '^[ZT]' | grep -qE '[B]eamMP-Launcher|[B]eamNG\\.drive\\.x64'"]
        onExited: code => { root.beamRunning = (code === 0); }
    }

    Timer {
        interval: 6000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!beamProbe.running) beamProbe.running = true
    }

    Process {
        id: inhibitorProc
        command: [
            "systemd-inhibit",
            "--what=idle:sleep",
            "--mode=block",
            "--who=Quickshell M3X",
            "--why=Keep Awake active",
            "cat"
        ]
        stdinEnabled: true
        running: root.caffeineEnabled || root.beamRunning
    }

    function toggleCaffeine() {
        caffeineEnabled = !caffeineEnabled;
        ShellState.showModeOsd("coffee", caffeineEnabled ? "Keep awake on" : "Keep awake off", caffeineEnabled, Hyprland.focusedMonitor?.name ?? "");
    }

    // ── 4. Game Mode (Lua `hyprctl eval` — never `hyprctl keyword`) ──
    function toggleGameMode() {
        gameModeEnabled = !gameModeEnabled;
        M3Theme.gameMode = gameModeEnabled;
        const e = gameModeEnabled ? "false" : "true";
        const gi = gameModeEnabled ? 0 : defaultGapsIn;
        const go = gameModeEnabled ? 0 : defaultGapsOut;
        const r = gameModeEnabled ? 0 : defaultRounding;
        Quickshell.execDetached([
            "hyprctl", "eval",
            `hl.config({ animations = { enabled = ${e} }, decoration = { rounding = ${r}, blur = { enabled = ${e} }, shadow = { enabled = ${e} } }, general = { gaps_in = ${gi}, gaps_out = ${go} } })`
        ]);
        ShellState.showModeOsd("sports_esports", gameModeEnabled ? "Game Mode on" : "Game Mode off", gameModeEnabled, Hyprland.focusedMonitor?.name ?? "");
    }

    // ── 5. Screenshots & Power Actions ──
    function takeRegionScreenshot() {
        ShellState.closeAllPanels();
        Quickshell.execDetached([
            "sh", "-c",
            "sleep 0.18; hyprshot --freeze --clipboard-only --mode region --silent || (grim -g \"$(slurp)\" - | wl-copy)"
        ]);
    }

    function suspendSystem() {
        ShellState.closeAllPanels();
        Quickshell.execDetached(["systemctl", "suspend"]);
    }

    function logoutSession() {
        ShellState.closeAllPanels();
        Quickshell.execDetached(["hyprctl", "dispatch", "exit"]);
    }

    function rebootSystem() {
        ShellState.closeAllPanels();
        Quickshell.execDetached(["systemctl", "reboot"]);
    }

    function powerOffSystem() {
        ShellState.closeAllPanels();
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }
}
