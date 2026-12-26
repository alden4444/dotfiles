pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias wallpaper: adapter.wallpaper
    property alias clock24h: adapter.clock24h
    property alias dockMode: adapter.dockMode             // "smart" | "always" | "hidden"
    property alias workspaceOsd: adapter.workspaceOsd
    property alias dnd: adapter.dnd
    property alias reducedMotion: adapter.reducedMotion
    property alias nightLightTemp: adapter.nightLightTemp
    property alias volumeStep: adapter.volumeStep
    property alias brightnessStep: adapter.brightnessStep
    property alias brightnessPoll: adapter.brightnessPoll
    property alias batteryLowThreshold: adapter.batteryLowThreshold
    property alias notifTimeout: adapter.notifTimeout
    property alias notifTimeoutCritical: adapter.notifTimeoutCritical
    property alias pinnedApps: adapter.pinnedApps

    FileView {
        id: cfgFile
        path: `${Quickshell.env("HOME")}/.config/quickshell-profiles/m3x/config.json`
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter
            property string wallpaper: "/home/alden/.config/colorschemes/industrial/wallpapers/DSCF0126.jpeg"
            property bool clock24h: true
            property string dockMode: "smart"
            property bool workspaceOsd: true
            property bool dnd: false
            property bool reducedMotion: false
            property int nightLightTemp: 3400
            property int volumeStep: 5
            property int brightnessStep: 5
            property int brightnessPoll: 2000
            property int batteryLowThreshold: 20
            property int notifTimeout: 4200
            property int notifTimeoutCritical: 9000
            property var pinnedApps: [
                "google-chrome.desktop",
                "org.gnome.Nautilus.desktop",
                "kitty.desktop",
                "antigravity.desktop"
            ]
        }
    }
}
