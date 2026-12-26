pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property bool barVisible: true
    property bool launcherOpen: false
    property string launcherSeed: ""
    property bool quickSettingsOpen: false
    property string qsExpandedSection: ""   // "" | "wifi" | "bluetooth" | "audio" | "power"
    property bool calendarOpen: false
    property bool dockPeekHovered: false
    property string activeScreenName: ""

    // Transient OSD Pill state ("level" | "workspace" | "mode")
    property bool osdVisible: false
    property string osdKind: "level"
    property string osdIcon: "volume_up"
    property string osdLabel: "Volume"
    property real osdValue: 0.5
    property bool osdMuted: false
    property int osdWorkspaceId: 1
    property int osdWorkspaceTotal: 5
    property string osdScreenName: ""

    readonly property bool anyPanelOpen: launcherOpen || quickSettingsOpen || calendarOpen

    function closeAllPanels() {
        launcherOpen = false;
        launcherSeed = "";
        quickSettingsOpen = false;
        qsExpandedSection = "";
        calendarOpen = false;
    }

    function toggleBar() {
        barVisible = !barVisible;
    }

    function openLauncherWith(seed, screenName) {
        if (screenName) activeScreenName = screenName;
        quickSettingsOpen = false;
        qsExpandedSection = "";
        calendarOpen = false;
        launcherSeed = seed || "";
        launcherOpen = true;
    }

    function toggleLauncher(screenName) {
        if (screenName) activeScreenName = screenName;
        const next = !launcherOpen;
        closeAllPanels();
        launcherOpen = next;
    }

    function toggleWallpaperStudio(screenName) {
        if (launcherOpen && launcherSeed === "/w ") {
            closeAllPanels();
        } else {
            openLauncherWith("/w ", screenName);
        }
    }

    function toggleQuickSettings(screenName) {
        if (screenName) activeScreenName = screenName;
        const next = !quickSettingsOpen;
        closeAllPanels();
        quickSettingsOpen = next;
    }

    function toggleQsSection(sec) {
        qsExpandedSection = (qsExpandedSection === sec) ? "" : sec;
    }

    function toggleCalendar(screenName) {
        if (screenName) activeScreenName = screenName;
        const next = !calendarOpen;
        closeAllPanels();
        calendarOpen = next;
    }

    function showLevelOsd(icon, label, ratio, muted, screenName) {
        osdKind = "level";
        osdIcon = icon;
        osdLabel = label;
        osdValue = Math.max(0, Math.min(1, ratio));
        osdMuted = Boolean(muted);
        osdScreenName = screenName || "";
        osdVisible = true;
        osdTimer.interval = 1650;
        osdTimer.restart();
    }

    function showModeOsd(icon, label, active, screenName) {
        osdKind = "mode";
        osdIcon = icon;
        osdLabel = label;
        osdValue = active ? 1 : 0;
        osdMuted = !active;
        osdScreenName = screenName || "";
        osdVisible = true;
        osdTimer.interval = 1500;
        osdTimer.restart();
    }

    function showWorkspaceOsd(wsId, totalCount, screenName) {
        osdKind = "workspace";
        osdIcon = "grid_view";
        osdWorkspaceId = wsId;
        osdWorkspaceTotal = Math.max(wsId, totalCount || 5);
        osdLabel = `Workspace ${wsId}`;
        osdScreenName = screenName || "";
        osdVisible = true;
        osdTimer.interval = 1150;
        osdTimer.restart();
    }

    Timer {
        id: osdTimer
        interval: 1600
        repeat: false
        onTriggered: root.osdVisible = false
    }
}
