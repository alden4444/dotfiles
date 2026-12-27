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
import "../../components"
import "../launcher"
import "../controlcenter"
import "../notifications"
import "../osd"
import "../wallpaper"
import "../theme"
import "../logout"
import "../polkit"
import "../calendar"

// Material 3 Expressive Floating Top Bar + Surface Host (one per connected monitor).
// Idle M3X architecture (zero flat full-width strip, zero 1px hairline borders, zero telemetry clutter):
//   1. Left Floating Pill Cluster: Soft squircle Launcher badge + Expressive shape-only morphing Workspace strip
//   2. Centre Floating Pill Cluster: Bold stacked Google Sans Flex variable-font Clock & Date + active Media capsule
//   3. Right Floating Pill Cluster: Expressive active-status squircle/pill badges (Modes/DND, Network, Bluetooth, Audio)
//   4. Borderless Tonal Sheet Host (Quick Settings, Launcher, Calendar, Power, Wallpaper, Theme, Polkit)
//   5. Floating Bottom-Centre Spring-Overshoot OSD Pill + Top-Right Oversized-Radius M3X Notification Card
PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    WlrLayershell.namespace: "quickshell:bar"
    WlrLayershell.layer: WlrLayer.Top
    anchors { top: true; left: true; right: true }
    exclusionMode: ExclusionMode.Normal

    readonly property bool barShown: GlobalState.barVisible || morphWanted || osdWanted || notifWanted
    visible: barShown

    // 12px top margin + 46px centre pill = 58px; Hyprland adds 12px gaps_out below -> symmetric 12px gap above & below!
    readonly property int topGap: 12
    readonly property int sideGap: 16
    readonly property int pillH: 46
    readonly property int centerPillH: 48
    readonly property bool barForm: GameMode.enabled
    readonly property var overshootCurve: Theme.springCurve(0.52, 8)
    readonly property int overshootMs: 390

    exclusiveZone: (!barShown || !GlobalState.barVisible) ? 0
                 : (barForm ? Config.gameBarHeight : (topGap + centerPillH + 4))

    implicitHeight: modelData?.height ?? 1600
    color: "transparent"
    WlrLayershell.keyboardFocus: morphWanted ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    mask: Region {
        item: bar.morphWanted ? backdrop : leftCluster
        Region { item: !bar.morphWanted ? centerCluster : null }
        Region { item: !bar.morphWanted ? rightCluster : null }
        Region { item: (!bar.morphWanted && bar.notifWanted) ? notifCard : null }
    }

    readonly property bool playing: Media.player?.isPlaying ?? false
    readonly property bool onFocusedMon: {
        const foc = Hyprland.focusedMonitor?.name ?? "";
        if (foc !== "") return foc === (modelData?.name ?? "");
        return Quickshell.screens.length === 0 || Quickshell.screens[0] === modelData;
    }

    readonly property bool polkitWanted: Polkit.active && onFocusedMon
    readonly property bool launcherWanted: GlobalState.launcherOpen && onFocusedMon && !polkitWanted
    readonly property bool ccWanted: GlobalState.controlCenterOpen && onFocusedMon && !polkitWanted
    readonly property bool wallpaperWanted: GlobalState.wallpaperPickerOpen && onFocusedMon && !polkitWanted
    readonly property bool themeWanted: GlobalState.themeSwitcherOpen && onFocusedMon && !polkitWanted
    readonly property bool logoutWanted: GlobalState.logoutOpen && onFocusedMon && !polkitWanted
    readonly property bool calendarWanted: GlobalState.calendarOpen && onFocusedMon && !polkitWanted
    readonly property bool morphWanted: polkitWanted || launcherWanted || ccWanted || wallpaperWanted || themeWanted || logoutWanted || calendarWanted

    readonly property bool osdWanted: OsdState.active && (OsdState.screen === "" || OsdState.screen === (modelData?.name ?? "") || (OsdState.screen === "" && onFocusedMon))
    readonly property bool notifWanted: !morphWanted && onFocusedMon && Notifications.showing !== null

    readonly property int launcherW: Config.launcherWidth
    readonly property int calendarW: Config.calendarWidth
    readonly property int wallpaperW: Config.wallpaperPickerWidth
    readonly property int morphW: calendarWanted ? calendarW : (wallpaperWanted ? wallpaperW : launcherW)

    SystemClock {
        id: sysclock
        precision: Config.clockSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

    // Click-outside dismiss backdrop when a panel sheet is open
    MouseArea {
        id: backdrop
        anchors.fill: parent
        enabled: bar.morphWanted
        onClicked: {
            if (bar.polkitWanted) {
                if (Polkit.flow) Polkit.flow.cancelAuthenticationRequest();
                return;
            }
            GlobalState.launcherOpen = false;
            GlobalState.controlCenterOpen = false;
            GlobalState.wallpaperPickerOpen = false;
            GlobalState.themeSwitcherOpen = false;
            GlobalState.logoutOpen = false;
            GlobalState.calendarOpen = false;
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // 1. LEFT FLOATING TONAL CLUSTER: Launcher Squircle + Expressive Workspaces
    // ══════════════════════════════════════════════════════════════════════════
    Item {
        id: leftCluster
        visible: GlobalState.barVisible
        anchors.left: parent.left
        anchors.leftMargin: bar.sideGap
        anchors.top: parent.top
        anchors.topMargin: bar.topGap + 1
        height: bar.pillH
        width: leftRow.implicitWidth + 18

        Behavior on width {
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Theme.m3SurfaceContainer
            antialiasing: true
            layer.enabled: Theme.shadows
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.40)
                shadowBlur: 1.0
                shadowVerticalOffset: 4
                blurMax: 26
                autoPaddingEnabled: true
            }
        }

        Row {
            id: leftRow
            anchors.centerIn: parent
            spacing: 12

            // Expressive 8-Lobe M3X Cookie Scallop Launcher Badge (rotates 22.5° on hover/open)
            Item {
                id: launchBadge
                width: 34
                height: 34
                anchors.verticalCenter: parent.verticalCenter
                scale: launchMa.pressed ? 0.88 : 1.0

                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.dur(Theme.m3FastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3FastSpatialBezier
                    }
                }

                HoverHandler { id: launchHover; cursorShape: Qt.PointingHandCursor }

                Shape {
                    anchors.fill: parent
                    antialiasing: true
                    preferredRendererType: Shape.CurveRenderer
                    rotation: (bar.launcherWanted || launchHover.hovered) ? 22.5 : 0

                    Behavior on rotation {
                        NumberAnimation {
                            duration: Theme.dur(bar.overshootMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: bar.overshootCurve
                        }
                    }

                    ShapePath {
                        strokeWidth: 0
                        strokeColor: "transparent"
                        fillColor: bar.launcherWanted
                            ? Theme.m3PrimaryTone
                            : (launchHover.hovered ? Theme.m3PrimaryTone : Theme.m3PrimaryContainer)
                        Behavior on fillColor { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                        PathSvg { path: M3Shapes.scallopPath(34, 8, 0.105) }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "apps"
                    color: bar.launcherWanted ? Theme.m3OnPrimaryTone : Theme.m3OnPrimaryContainer
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 18
                    font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                }

                MouseArea {
                    id: launchMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: GlobalState.toggleLauncher()
                }
            }

            // Expressive Shape-Only Morphing Workspace Indicator (scroll cycles workspaces)
            Item {
                width: wsStrip.implicitWidth + 4
                height: 28
                anchors.verticalCenter: parent.verticalCenter

                Workspaces {
                    id: wsStrip
                    anchors.verticalCenter: parent.verticalCenter
                    screen: bar.modelData
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.NoButton
                    onWheel: wheel => {
                        const dy = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
                        if (dy > 0) Hyprland.dispatch('hl.dsp.focus({ workspace = "r-1" })');
                        else if (dy < 0) Hyprland.dispatch('hl.dsp.focus({ workspace = "r+1" })');
                    }
                }
            }
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // 2. CENTRE FLOATING TONAL CLUSTER: Stacked Variable-Font Clock & Date + Media
    // ══════════════════════════════════════════════════════════════════════════
    Item {
        id: centerCluster
        visible: GlobalState.barVisible
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: bar.topGap
        height: bar.centerPillH
        width: centerRow.implicitWidth + 14

        Behavior on width {
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Theme.m3SurfaceContainer
            antialiasing: true
            layer.enabled: Theme.shadows
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.40)
                shadowBlur: 1.0
                shadowVerticalOffset: 4
                blurMax: 26
                autoPaddingEnabled: true
            }
        }

        Row {
            id: centerRow
            anchors.centerIn: parent
            spacing: 8

            // Bold Expressive Stacked Variable-Font Clock & Date Pill
            Rectangle {
                id: clockPill
                height: 36
                width: Math.max(clockStack.implicitWidth + 28, 98)
                anchors.verticalCenter: parent.verticalCenter
                radius: clockMa.pressed ? 10 : (bar.calendarWanted ? 12 : 18)
                scale: clockMa.pressed ? 0.95 : 1.0
                color: bar.calendarWanted
                    ? Theme.m3PrimaryTone
                    : (clockHover.hovered ? Theme.m3SurfaceContainerHigh : "transparent")

                Behavior on radius {
                    NumberAnimation {
                        duration: Theme.dur(bar.overshootMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: bar.overshootCurve
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.dur(Theme.m3FastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3FastSpatialBezier
                    }
                }
                Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                HoverHandler { id: clockHover; cursorShape: Qt.PointingHandCursor }

                Column {
                    id: clockStack
                    anchors.centerIn: parent
                    spacing: -2

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(
                            sysclock.date,
                            (Config.clock24h ? "HH:mm" : "h:mm") + (Config.clockSeconds ? ":ss" : "")
                        )
                        color: bar.calendarWanted ? Theme.m3OnPrimaryTone : Theme.m3PrimaryTone
                        font.family: Theme.m3FontSans
                        font.pixelSize: 17
                        font.letterSpacing: -0.5
                        font.features: ({ "tnum": 1 })
                        font.variableAxes: ({
                            "wght": 780,
                            "ROND": 100,
                            "wdth": 105,
                            "GRAD": 0,
                            "opsz": 24
                        })
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(sysclock.date, "ddd, d MMM")
                        color: bar.calendarWanted
                            ? Theme.alpha(Theme.m3OnPrimaryTone, 0.80)
                            : Theme.m3OnSurfaceVariant
                        font.family: Theme.m3FontSans
                        font.pixelSize: 10
                        font.letterSpacing: 0.2
                        font.variableAxes: ({
                            "wght": 600,
                            "ROND": 100,
                            "GRAD": Theme.m3OpticalGrad
                        })
                    }
                }

                MouseArea {
                    id: clockMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: GlobalState.toggleCalendar()
                }
            }

            // Dynamic Active Media Capsule (shown ONLY while music is actively playing — zero idle clutter)
            Rectangle {
                id: mediaCapsule
                visible: bar.playing
                height: 34
                width: bar.playing ? Math.min(184, mediaInner.implicitWidth + 20) : 0
                anchors.verticalCenter: parent.verticalCenter
                radius: mediaMa.pressed ? 9 : 12
                scale: mediaMa.pressed ? 0.95 : 1.0
                color: Theme.m3SecondaryContainer
                clip: true

                Behavior on radius {
                    NumberAnimation {
                        duration: Theme.dur(Theme.m3FastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3FastSpatialBezier
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.dur(Theme.m3FastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3FastSpatialBezier
                    }
                }

                Row {
                    id: mediaInner
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "graphic_eq"
                        color: Theme.m3OnSecondaryContainer
                        font.family: Theme.m3FontIcon
                        font.pixelSize: 16
                        font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                    }

                    Text {
                        width: Math.min(136, implicitWidth)
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: Media.player?.trackTitle ?? ""
                        color: Theme.m3OnSecondaryContainer
                        font.family: Theme.m3FontSans
                        font.pixelSize: 12
                        font.variableAxes: ({ "wght": 600, "ROND": 100, "GRAD": Theme.m3OpticalGrad })
                    }
                }

                MouseArea {
                    id: mediaMa
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        if (mouse.button === Qt.MiddleButton) Media.player?.togglePlaying();
                        else GlobalState.toggleControlCenter();
                    }
                    onWheel: wheel => {
                        const dy = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
                        if (dy > 0) Media.player?.previous();
                        else if (dy < 0) Media.player?.next();
                    }
                }
            }
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // 3. RIGHT FLOATING TONAL CLUSTER: Active-Only Expressive Status Containers
    // ══════════════════════════════════════════════════════════════════════════
    Item {
        id: rightCluster
        visible: GlobalState.barVisible
        anchors.right: parent.right
        anchors.rightMargin: bar.sideGap
        anchors.top: parent.top
        anchors.topMargin: bar.topGap + 1
        height: bar.pillH
        width: rightRow.implicitWidth + 16
        scale: rightMa.pressed ? 0.96 : 1.0

        Behavior on width {
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.dur(Theme.m3FastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3FastSpatialBezier
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: rightHover.hovered ? Theme.m3SurfaceContainerHigh : Theme.m3SurfaceContainer
            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
            antialiasing: true
            layer.enabled: Theme.shadows
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.40)
                shadowBlur: 1.0
                shadowVerticalOffset: 4
                blurMax: 26
                autoPaddingEnabled: true
            }
        }

        HoverHandler { id: rightHover; cursorShape: Qt.PointingHandCursor }

        Row {
            id: rightRow
            anchors.centerIn: parent
            spacing: 6

            // A. Active Mode / Unread Notification Soft Squircle (hidden when idle & zero notifications)
            Rectangle {
                readonly property bool hasNotifs: Notifications.list.length > 0
                visible: GlobalState.dnd || NightLight.enabled || hasNotifs
                height: 30
                width: notifCountTxt.visible ? (notifBadgeRow.implicitWidth + 16) : 30
                anchors.verticalCenter: parent.verticalCenter
                radius: 10
                color: Theme.m3TertiaryContainer

                Row {
                    id: notifBadgeRow
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: GlobalState.dnd ? "do_not_disturb_on"
                            : (Notifications.list.length > 0 ? "notifications_active" : "nightlight")
                        color: Theme.m3OnTertiaryContainer
                        font.family: Theme.m3FontIcon
                        font.pixelSize: 16
                        font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                    }

                    Text {
                        id: notifCountTxt
                        visible: !GlobalState.dnd && Notifications.list.length > 0
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(Notifications.list.length)
                        color: Theme.m3OnTertiaryContainer
                        font.family: Theme.m3FontSans
                        font.pixelSize: 11
                        font.features: ({ "tnum": 1 })
                        font.variableAxes: ({ "wght": 700, "ROND": 100 })
                    }
                }
            }

            // B. Active Network Soft Squircle (shown only when connected or Wi-Fi active)
            Rectangle {
                visible: Network.connected || Network.wifiEnabled
                width: 30
                height: 30
                anchors.verticalCenter: parent.verticalCenter
                radius: 11
                color: Theme.m3SecondaryContainer

                Text {
                    anchors.centerIn: parent
                    text: Network.isWired ? "lan" : (Network.connected ? "wifi" : "wifi_off")
                    color: Theme.m3OnSecondaryContainer
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 16
                    font.variableAxes: ({ "FILL": Network.connected ? 1 : 0, "wght": 600, "GRAD": 0, "opsz": 20 })
                }
            }

            // C. Active Connected Bluetooth Circle (shown ONLY when a Bluetooth device is actively connected)
            Rectangle {
                visible: Bluetooth.enabled && Bluetooth.hasConnection
                width: 30
                height: 30
                anchors.verticalCenter: parent.verticalCenter
                radius: 15
                color: Theme.m3SecondaryContainer

                Text {
                    anchors.centerIn: parent
                    text: "bluetooth_connected"
                    color: Theme.m3OnSecondaryContainer
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 16
                    font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                }
            }

            // D. Primary Audio Output Pill (morphs from stadium pill -> soft squircle when Quick Settings opens)
            Rectangle {
                height: 30
                width: audioPillRow.implicitWidth + 18
                anchors.verticalCenter: parent.verticalCenter
                radius: bar.ccWanted ? 10 : (Audio.muted ? 9 : 15)
                color: bar.ccWanted
                    ? Theme.m3PrimaryTone
                    : (Audio.muted ? Theme.m3ErrorContainer : Theme.m3PrimaryContainer)

                Behavior on radius {
                    NumberAnimation {
                        duration: Theme.dur(bar.overshootMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: bar.overshootCurve
                    }
                }
                Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                Row {
                    id: audioPillRow
                    anchors.centerIn: parent
                    spacing: 5

                    readonly property color ink: bar.ccWanted
                        ? Theme.m3OnPrimaryTone
                        : (Audio.muted ? Theme.m3OnErrorContainer : Theme.m3OnPrimaryContainer)

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Audio.muted ? "volume_off" : (Audio.volume > 0.5 ? "volume_up" : (Audio.volume > 0 ? "volume_down" : "volume_mute"))
                        color: audioPillRow.ink
                        font.family: Theme.m3FontIcon
                        font.pixelSize: 16
                        font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Audio.muted ? "Mute" : `${Math.round(Audio.volume * 100)}%`
                        color: audioPillRow.ink
                        font.family: Theme.m3FontSans
                        font.pixelSize: 11
                        font.features: ({ "tnum": 1 })
                        font.variableAxes: ({ "wght": 700, "ROND": 100, "GRAD": 0 })
                    }
                }
            }

            // E. Battery Pill (only when laptop / UPS battery hardware is present)
            Rectangle {
                visible: Battery.available
                height: 30
                width: batPillRow.implicitWidth + 16
                anchors.verticalCenter: parent.verticalCenter
                radius: 15
                color: Battery.low ? Theme.m3ErrorContainer : Theme.m3SecondaryContainer

                Row {
                    id: batPillRow
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Battery.charging ? "battery_charging_full" : (Battery.low ? "battery_alert" : "battery_full")
                        color: Battery.low ? Theme.m3OnErrorContainer : Theme.m3OnSecondaryContainer
                        font.family: Theme.m3FontIcon
                        font.pixelSize: 15
                        font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: `${Battery.percentage}%`
                        color: Battery.low ? Theme.m3OnErrorContainer : Theme.m3OnSecondaryContainer
                        font.family: Theme.m3FontSans
                        font.pixelSize: 11
                        font.features: ({ "tnum": 1 })
                        font.variableAxes: ({ "wght": 700, "ROND": 100 })
                    }
                }
            }
        }

        MouseArea {
            id: rightMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: GlobalState.toggleControlCenter()
            onWheel: wheel => {
                const dy = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
                if (dy === 0) return;
                const step = (dy > 0 ? Config.volumeStep : -Config.volumeStep) / 100;
                Audio.setVolume(Math.max(0, Math.min(1, Audio.volume + step)));
            }
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // 4. FLOATING BOTTOM-CENTRE SPRING-OVERSHOOT OSD PILL
    // ══════════════════════════════════════════════════════════════════════════
    Item {
        id: osdCard
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 64
        anchors.horizontalCenter: parent.horizontalCenter
        width: OsdState.kind === "mode" ? Math.max(210, osdIsland.modeWidth + 44) : 356
        height: 62
        visible: opacity > 0.01
        opacity: bar.osdWanted ? 1.0 : 0.0
        scale: bar.osdWanted ? 1.0 : 0.84
        transformOrigin: Item.Bottom

        transform: Translate {
            y: bar.osdWanted ? 0 : 26
            Behavior on y {
                NumberAnimation {
                    duration: Theme.dur(bar.overshootMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: bar.overshootCurve
                }
            }
        }

        Behavior on width {
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.dur(Theme.m3FastEffectsMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3FastEffectsBezier
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Theme.m3SurfaceContainerHigh
            antialiasing: true
            layer.enabled: Theme.shadows
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.48)
                shadowBlur: 1.0
                shadowVerticalOffset: 10
                blurMax: 44
                autoPaddingEnabled: true
            }
        }

        OsdIsland {
            id: osdIsland
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 18
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // 5. TOP-RIGHT OVERSIZED-RADIUS TONAL NOTIFICATION CARD
    // ══════════════════════════════════════════════════════════════════════════
    Item {
        id: notifCard
        anchors.top: parent.top
        anchors.topMargin: bar.topGap + bar.centerPillH + 10
        anchors.right: parent.right
        anchors.rightMargin: bar.sideGap
        width: 404
        height: notifIsland.implicitHeight + 32
        visible: opacity > 0.01
        opacity: bar.notifWanted ? 1.0 : 0.0
        scale: bar.notifWanted ? 1.0 : 0.90
        transformOrigin: Item.TopRight

        transform: Translate {
            x: bar.notifWanted ? 0 : 32
            Behavior on x {
                NumberAnimation {
                    duration: Theme.dur(bar.overshootMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: bar.overshootCurve
                }
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.dur(Theme.m3FastEffectsMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3FastEffectsBezier
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: 32
            color: notifIsland.containerColor
            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
            antialiasing: true
            layer.enabled: Theme.shadows
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.48)
                shadowBlur: 1.0
                shadowVerticalOffset: 10
                blurMax: 44
                autoPaddingEnabled: true
            }
        }

        NotificationIsland {
            id: notifIsland
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            notif: Notifications.showing
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // 6. BORDERLESS TONAL PANEL SHEET HOST (Quick Settings, Launcher, Calendar…)
    // ══════════════════════════════════════════════════════════════════════════
    Item {
        id: morphHost
        anchors.top: parent.top
        anchors.topMargin: bar.topGap + bar.centerPillH + 10
        x: bar.ccWanted
            ? Math.max(bar.sideGap, bar.width - width - bar.sideGap)
            : Math.round((bar.width - width) / 2)

        readonly property int contentHeight: bar.polkitWanted ? (polkitContent.implicitHeight + 32)
              : bar.launcherWanted ? (launcher.implicitHeight + 32)
              : bar.ccWanted ? (controlCenter.implicitHeight + 32)
              : bar.wallpaperWanted ? (wallpaperContent.implicitHeight + 32)
              : bar.themeWanted ? (themeContent.implicitHeight + 32)
              : bar.logoutWanted ? (logoutContent.implicitHeight + 32)
              : bar.calendarWanted ? (calendarContent.implicitHeight + 32)
              : 0

        width: bar.morphW
        height: contentHeight
        visible: opacity > 0.01
        opacity: bar.morphWanted ? 1.0 : 0.0
        scale: bar.morphWanted ? 1.0 : 0.94
        transformOrigin: bar.ccWanted ? Item.TopRight : Item.Top

        transform: Translate {
            y: bar.morphWanted ? 0 : -12
            Behavior on y {
                NumberAnimation {
                    duration: Theme.dur(bar.overshootMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: bar.overshootCurve
                }
            }
        }

        Behavior on width {
            NumberAnimation {
                duration: Theme.dur(Theme.m3DefaultSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3DefaultSpatialBezier
            }
        }
        Behavior on height {
            NumberAnimation {
                duration: Theme.dur(Theme.m3FastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3FastSpatialBezier
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.dur(Theme.m3FastEffectsMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3FastEffectsBezier
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }

        Rectangle {
            id: morphFill
            anchors.fill: parent
            radius: 32
            color: Theme.m3SurfaceContainer
            antialiasing: true
            layer.enabled: Theme.shadows
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.48)
                shadowBlur: 1.0
                shadowVerticalOffset: 10
                blurMax: 44
                autoPaddingEnabled: true
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: bar.morphWanted
        }

        LauncherContent {
            id: launcher
            anchors.fill: parent
            anchors.margins: 16
            active: bar.launcherWanted
            opacity: bar.launcherWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }
        ControlCenterContent {
            id: controlCenter
            anchors.fill: parent
            anchors.margins: 16
            active: bar.ccWanted
            opacity: bar.ccWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }
        WallpaperContent {
            id: wallpaperContent
            anchors.fill: parent
            anchors.margins: 16
            active: bar.wallpaperWanted
            opacity: bar.wallpaperWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }
        ThemeContent {
            id: themeContent
            anchors.fill: parent
            anchors.margins: 16
            active: bar.themeWanted
            opacity: bar.themeWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }
        LogoutContent {
            id: logoutContent
            anchors.fill: parent
            anchors.margins: 16
            active: bar.logoutWanted
            opacity: bar.logoutWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }
        PolkitContent {
            id: polkitContent
            anchors.fill: parent
            anchors.margins: 16
            active: bar.polkitWanted
            opacity: bar.polkitWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }
        CalendarContent {
            id: calendarContent
            anchors.fill: parent
            anchors.margins: 16
            active: bar.calendarWanted
            opacity: bar.calendarWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }
    }
}
