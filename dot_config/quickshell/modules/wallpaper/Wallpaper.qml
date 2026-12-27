import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../theme"
import "../../theme/M3Shapes.js" as M3Shapes
import "../../config"
import "../../services"

// Native wallpaper renderer + calm empty-desktop Material 3 Expressive focal clock.
// One background-layer surface per monitor with smooth image crossfade and an oversized
// Google Sans Flex variable-font hero clock that hides automatically whenever windows
// are open on that monitor's active workspace (zero widgets, zero telemetry stats).
PanelWindow {
    id: w

    required property var modelData
    screen: modelData

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "quickshell:wallpaper"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.m3Surface

    property bool showA: true
    readonly property string source: Config.wallpaper

    function toUrl(p) { return (p && p.length > 0) ? (p.startsWith("/") ? "file://" + p : p) : ""; }
    function apply(p) {
        const url = toUrl(p);
        if (url === "")
            return;
        if (showA) imgB.source = url; else imgA.source = url;
    }

    onSourceChanged: apply(source)
    Component.onCompleted: {
        apply(source);
        Hyprland.refreshWorkspaces();
        Hyprland.refreshMonitors();
    }

    // Track open windows on this monitor's active workspace (and special overlay workspace)
    readonly property var monitor: w.screen ? Hyprland.monitorFor(w.screen) : null
    readonly property int activeWsId: (monitor && monitor.activeWorkspace) ? monitor.activeWorkspace.id : -1
    property int _wsRev: 0

    Connections {
        target: Hyprland
        function onRawEvent(ev) {
            const n = ev ? (ev.name || "") : "";
            if (n === "openwindow" || n === "closewindow" || n === "movewindow" || n === "movewindowv2"
                || n === "workspace" || n === "workspacev2" || n === "activespecial" || n === "activespecialv2"
                || n === "focusedmon" || n === "focusedmonv2") {
                Hyprland.refreshWorkspaces();
                Hyprland.refreshMonitors();
                w._wsRev++;
            }
        }
    }

    readonly property bool hasOpenWindows: {
        const _ = w._wsRev;
        const mon = w.monitor;
        if (mon && mon.lastIpcObject && mon.lastIpcObject.specialWorkspace) {
            const spName = mon.lastIpcObject.specialWorkspace.name || "";
            if (spName !== "")
                return true;
        }
        const vals = Hyprland.workspaces ? (Hyprland.workspaces.values || []) : [];
        for (let i = 0; i < vals.length; i++) {
            const ws = vals[i];
            if (ws && ws.id === w.activeWsId) {
                if (ws.lastIpcObject && ws.lastIpcObject.windows !== undefined)
                    return ws.lastIpcObject.windows > 0;
                return false;
            }
        }
        return false;
    }

    readonly property bool showHeroClock: !hasOpenWindows && !GameMode.enabled

    SystemClock {
        id: wallClock
        precision: SystemClock.Minutes
    }

    Image {
        id: imgA
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        sourceSize.width: w.screen ? w.screen.width : 0
        sourceSize.height: w.screen ? w.screen.height : 0
        opacity: w.showA ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Config.wallpaperFade; easing.type: Easing.InOutQuad } }
        onStatusChanged: if (status === Image.Ready && !w.showA) w.showA = true
    }

    Image {
        id: imgB
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        sourceSize.width: w.screen ? w.screen.width : 0
        sourceSize.height: w.screen ? w.screen.height : 0
        opacity: w.showA ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: Config.wallpaperFade; easing.type: Easing.InOutQuad } }
        onStatusChanged: if (status === Image.Ready && w.showA) w.showA = false
    }

    // Calm Empty-Desktop M3 Expressive Variable-Font Focal Clock (bottom-left architectural lockup)
    Column {
        id: heroClock
        anchors.left: parent.left
        anchors.leftMargin: 60
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 52
        spacing: -6

        visible: opacity > 0.01
        opacity: w.showHeroClock ? 1.0 : 0.0
        scale: w.showHeroClock ? 1.0 : 0.94
        transformOrigin: Item.BottomLeft

        layer.enabled: Theme.shadows
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.62)
            shadowBlur: 1.0
            shadowVerticalOffset: 4
            blurMax: 36
            autoPaddingEnabled: true
        }

        transform: Translate {
            y: w.showHeroClock ? 0 : 18
            Behavior on y {
                NumberAnimation {
                    duration: Theme.dur(Theme.m3DefaultSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Theme.m3DefaultSpatialBezier
                }
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.dur(Theme.m3DefaultEffectsMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3DefaultEffectsBezier
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.dur(Theme.m3DefaultSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3DefaultSpatialBezier
            }
        }

        Row {
            spacing: 10
            leftPadding: 4

            Shape {
                width: 16
                height: 16
                anchors.verticalCenter: parent.verticalCenter
                antialiasing: true
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: 0
                    strokeColor: "transparent"
                    fillColor: Theme.m3PrimaryTone
                    PathSvg { path: M3Shapes.scallopPath(16, 8, 0.13) }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatDateTime(wallClock.date, "dddd, d MMMM")
                color: Theme.alpha(Theme.m3OnSurface, 0.86)
                font.family: Theme.m3FontSans
                font.pixelSize: Math.round(Math.min(22, Math.max(17, w.height * 0.017)))
                font.letterSpacing: 0.2
                font.variableAxes: ({
                    "wght": 600,
                    "ROND": 100,
                    "GRAD": Theme.m3OpticalGrad
                })
            }
        }

        Text {
            text: Qt.formatDateTime(wallClock.date, Config.clock24h ? "HH:mm" : "h:mm")
            color: Theme.alpha(Theme.m3PrimaryTone, 0.95)
            font.family: Theme.m3FontSans
            font.pixelSize: Math.round(Math.min(138, Math.max(102, w.height * 0.114)))
            font.letterSpacing: -4.5
            font.features: ({ "tnum": 1 })
            font.variableAxes: ({
                "wght": 780,
                "ROND": 100,
                "wdth": 105,
                "GRAD": 0,
                "opsz": 144
            })
        }
    }
}
