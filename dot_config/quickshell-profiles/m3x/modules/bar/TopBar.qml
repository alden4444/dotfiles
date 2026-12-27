import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import "../../config"
import "../../theme"
import "../../services"
import "../../components"

// Pixel Desktop / Googlebook OS Companion Top Bar:
// Three clean M3 Expressive floating tonal pills (Left: Search + Morphing Workspaces + Active App,
// Centre: Clock/Date + Dynamic Media Capsule, Right: Tray + System Status Cluster).
PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "quickshell:bar"

    anchors {
        top: true
        left: true
        right: true
    }

    visible: ShellState.barVisible
    implicitHeight: 68
    exclusiveZone: ShellState.barVisible ? 44 : 0
    color: "transparent"

    mask: Region {
        Region { item: leftCard }
        Region { item: centreCard }
        Region { item: rightCard }
    }

    readonly property string screenName: modelData ? modelData.name : ""
    readonly property string focusedMonName: Hyprland.focusedMonitor?.name ?? ""
    readonly property bool isFocusedMonitor: focusedMonName !== ""
        ? (focusedMonName === screenName)
        : (Quickshell.screens.length === 0 || Quickshell.screens[0] === modelData)

    SystemClock {
        id: sysClock
        precision: SystemClock.Minutes
    }

    readonly property var trayItems: {
        const raw = SystemTray.items ? (SystemTray.items.values || []) : [];
        return Array.from(raw).filter(it => it && (it.id || "") !== "blueman");
    }

    // ── 1. LEFT PILL: Pixel Search Trigger + Morphing Workspaces + Active App ──
    M3ElevationCard {
        id: leftCard
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.top: parent.top
        anchors.topMargin: 8
        height: 36
        width: leftRow.implicitWidth + 12
        radius: 18
        fill: M3Theme.m3SurfaceContainer
        shadowOffsetY: 3
        shadowSpread: 18

        Behavior on width {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastSpatialBezier
            }
        }

        Row {
            id: leftRow
            anchors.centerIn: parent
            spacing: 10
            rightPadding: 4

            // Launcher Search Pill Button (circle -> squircle morph)
            Rectangle {
                id: searchBtn
                width: 28
                height: 28
                anchors.verticalCenter: parent.verticalCenter
                readonly property bool active: ShellState.launcherOpen && root.isFocusedMonitor
                radius: searchMouse.pressed ? 8 : (active ? 10 : 14)
                color: active ? M3Theme.m3Primary : M3Theme.m3PrimaryContainer
                scale: searchMouse.pressed ? 0.92 : 1.0

                Behavior on radius {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
                Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

                HoverHandler { id: searchHover; cursorShape: Qt.PointingHandCursor }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: searchBtn.active ? M3Theme.m3OnPrimary : M3Theme.m3OnPrimaryContainer
                    opacity: searchMouse.pressed ? M3Theme.statePressed : (searchHover.hovered ? M3Theme.stateHover : 0.0)
                }

                M3Icon {
                    anchors.centerIn: parent
                    name: "search"
                    size: 16
                    filled: searchBtn.active
                    weight: 600
                    color: searchBtn.active ? M3Theme.m3OnPrimary : M3Theme.m3OnPrimaryContainer
                }

                MouseArea {
                    id: searchMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ShellState.toggleLauncher(root.screenName)
                }
            }

            // Expressive Morphing Workspace Indicator (scroll wheel cycles workspaces)
            Item {
                width: wsRow.implicitWidth
                height: 28
                anchors.verticalCenter: parent.verticalCenter

                WorkspacePills {
                    id: wsRow
                    anchors.centerIn: parent
                    screen: root.modelData
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.NoButton
                    onWheel: wheel => {
                        if (wheel.angleDelta.y > 0) Hyprland.dispatch('hl.dsp.focus({ workspace = "r-1" })');
                        else if (wheel.angleDelta.y < 0) Hyprland.dispatch('hl.dsp.focus({ workspace = "r+1" })');
                    }
                }
            }

            // Subtle Focused Application Title (clean plain-spoken name, zero telemetry noise)
            Row {
                visible: root.isFocusedMonitor && AppsService.activeAppName !== ""
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                rightPadding: 6

                Rectangle {
                    width: 4
                    height: 4
                    radius: 2
                    anchors.verticalCenter: parent.verticalCenter
                    color: M3Theme.m3OutlineVariant
                }

                M3Text {
                    width: Math.min(168, implicitWidth)
                    anchors.verticalCenter: parent.verticalCenter
                    role: "labelMedium"
                    text: AppsService.activeAppName
                    color: M3Theme.m3OnSurfaceVariant
                    elide: Text.ElideRight
                }
            }
        }
    }

    // ── 2. CENTRE PILL: Clock & Date + Dynamic Now-Playing Capsule ──
    M3ElevationCard {
        id: centreCard
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 8
        height: 36
        width: centreRow.implicitWidth + 12
        radius: 18
        fill: M3Theme.m3SurfaceContainer
        shadowOffsetY: 3
        shadowSpread: 18

        Behavior on width {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.defaultSpatialBezier
            }
        }

        Row {
            id: centreRow
            anchors.centerIn: parent
            spacing: 6

            // Clock & Date Trigger Pill -> Toggles Calendar & Notification Center
            Rectangle {
                id: clockPill
                height: 28
                width: clockInner.implicitWidth + 20
                anchors.verticalCenter: parent.verticalCenter
                readonly property bool open: ShellState.calendarOpen && root.isFocusedMonitor
                radius: clockMouse.pressed ? 9 : (open ? 10 : 14)
                color: open ? M3Theme.m3Primary : "transparent"
                scale: clockMouse.pressed ? 0.96 : 1.0

                Behavior on radius {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
                Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

                HoverHandler { id: clockHover; cursorShape: Qt.PointingHandCursor }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: clockPill.open ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                    opacity: clockMouse.pressed ? M3Theme.statePressed : (clockHover.hovered ? M3Theme.stateHover : 0.0)
                }

                Row {
                    id: clockInner
                    anchors.centerIn: parent
                    spacing: 8

                    M3Text {
                        anchors.verticalCenter: parent.verticalCenter
                        role: "labelLarge"
                        emphasized: true
                        tabular: true
                        text: Qt.formatDateTime(sysClock.date, ShellConfig.clock24h ? "HH:mm" : "h:mm AP")
                        color: clockPill.open ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                    }

                    Rectangle {
                        width: 3
                        height: 3
                        radius: 1.5
                        anchors.verticalCenter: parent.verticalCenter
                        color: clockPill.open
                            ? M3Theme.withAlpha(M3Theme.m3OnPrimary, 0.7)
                            : M3Theme.m3Outline
                    }

                    M3Text {
                        anchors.verticalCenter: parent.verticalCenter
                        role: "labelMedium"
                        text: Qt.formatDateTime(sysClock.date, "ddd, d MMM")
                        color: clockPill.open
                            ? M3Theme.withAlpha(M3Theme.m3OnPrimary, 0.9)
                            : M3Theme.m3OnSurfaceVariant
                    }
                }

                MouseArea {
                    id: clockMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ShellState.toggleCalendar(root.screenName)
                }
            }

            // Dynamic Media Capsule (springs in only when MPRIS media exists)
            Rectangle {
                id: mediaPill
                visible: MediaService.hasMedia
                height: 28
                width: MediaService.hasMedia ? Math.min(188, mediaInner.implicitWidth + 18) : 0
                anchors.verticalCenter: parent.verticalCenter
                radius: mediaMouse.pressed ? 8 : 14
                color: M3Theme.m3SecondaryContainer
                scale: mediaMouse.pressed ? 0.95 : 1.0
                clip: true

                Behavior on radius {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }

                HoverHandler { id: mediaHover; cursorShape: Qt.PointingHandCursor }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: M3Theme.m3OnSecondaryContainer
                    opacity: mediaMouse.pressed ? M3Theme.statePressed : (mediaHover.hovered ? M3Theme.stateHover : 0.0)
                }

                Row {
                    id: mediaInner
                    anchors.centerIn: parent
                    spacing: 6

                    M3Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: MediaService.isPlaying ? "graphic_eq" : "pause"
                        size: 16
                        filled: true
                        color: M3Theme.m3OnSecondaryContainer
                    }

                    M3Text {
                        width: Math.min(140, implicitWidth)
                        anchors.verticalCenter: parent.verticalCenter
                        role: "labelMedium"
                        emphasized: MediaService.isPlaying
                        text: MediaService.title
                        color: M3Theme.m3OnSecondaryContainer
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    id: mediaMouse
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        if (mouse.button === Qt.MiddleButton) MediaService.togglePlay();
                        else ShellState.toggleQuickSettings(root.screenName);
                    }
                    onWheel: wheel => {
                        if (wheel.angleDelta.y > 0) MediaService.previous();
                        else if (wheel.angleDelta.y < 0) MediaService.next();
                    }
                }
            }
        }
    }

    // ── 3. RIGHT PILL: System Tray + Unified Pixel Quick Settings Cluster ──
    M3ElevationCard {
        id: rightCard
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.top: parent.top
        anchors.topMargin: 8
        height: 36
        width: rightRow.implicitWidth + 12
        radius: 18
        fill: M3Theme.m3SurfaceContainer
        shadowOffsetY: 3
        shadowSpread: 18

        Behavior on width {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastSpatialBezier
            }
        }

        Row {
            id: rightRow
            anchors.centerIn: parent
            spacing: 6

            // Optional System Tray Sub-Capsule
            Rectangle {
                visible: root.trayItems.length > 0
                height: 28
                width: trayRow.implicitWidth + 12
                radius: 14
                anchors.verticalCenter: parent.verticalCenter
                color: M3Theme.m3SurfaceContainerHigh

                Row {
                    id: trayRow
                    anchors.centerIn: parent
                    spacing: 6

                    Repeater {
                        model: root.trayItems

                        delegate: Item {
                            id: traySlot
                            required property var modelData
                            width: 22
                            height: 22

                            HoverHandler { id: trHover; cursorShape: Qt.PointingHandCursor }

                            Rectangle {
                                anchors.fill: parent
                                radius: 11
                                color: M3Theme.m3OnSurface
                                opacity: trHover.hovered ? M3Theme.stateHover : 0.0
                            }

                            IconImage {
                                anchors.centerIn: parent
                                width: 16
                                height: 16
                                mipmap: true
                                source: traySlot.modelData.icon || ""
                            }

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mouse => {
                                    const it = traySlot.modelData;
                                    if (!it) return;
                                    if (mouse.button === Qt.LeftButton) {
                                        if (it.onlyMenu) it.display(root, mouse.x, mouse.y);
                                        else it.activate();
                                    } else if (mouse.button === Qt.MiddleButton) {
                                        it.secondaryActivate();
                                    } else {
                                        if (it.hasMenu) it.display(root, rightCard.x + mouse.x, rightCard.height + 6);
                                        else it.secondaryActivate();
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Unified Status Cluster -> Opens Pixel 9 Quick Settings Panel
            Rectangle {
                id: sysPill
                height: 28
                width: sysInner.implicitWidth + 20
                anchors.verticalCenter: parent.verticalCenter
                readonly property bool open: ShellState.quickSettingsOpen && root.isFocusedMonitor
                radius: sysMouse.pressed ? 9 : (open ? 10 : 14)
                color: open ? M3Theme.m3Primary : "transparent"
                scale: sysMouse.pressed ? 0.96 : 1.0

                Behavior on radius {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
                Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

                HoverHandler { id: sysHover; cursorShape: Qt.PointingHandCursor }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: sysPill.open ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                    opacity: sysMouse.pressed ? M3Theme.statePressed : (sysHover.hovered ? M3Theme.stateHover : 0.0)
                }

                Row {
                    id: sysInner
                    anchors.centerIn: parent
                    spacing: 9

                    readonly property color iconCol: sysPill.open ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface

                    // Notification / DND Bell + Unread Dot
                    Item {
                        width: 17
                        height: 18
                        anchors.verticalCenter: parent.verticalCenter

                        M3Icon {
                            anchors.centerIn: parent
                            name: ShellConfig.dnd ? "do_not_disturb_on" : "notifications"
                            size: 16
                            filled: ShellConfig.dnd || NotificationService.count > 0
                            color: ShellConfig.dnd && !sysPill.open ? M3Theme.m3Tertiary : sysInner.iconCol
                        }

                        Rectangle {
                            visible: !ShellConfig.dnd && NotificationService.count > 0
                            width: 6
                            height: 6
                            radius: 3
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.topMargin: 1
                            color: sysPill.open ? M3Theme.m3OnPrimary : M3Theme.m3Primary
                        }
                    }

                    // Network
                    M3Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: NetworkService.iconName
                        size: 16
                        filled: NetworkService.connected
                        color: NetworkService.connected
                            ? sysInner.iconCol
                            : M3Theme.withAlpha(sysInner.iconCol, 0.45)
                    }

                    // Bluetooth (only when adapter is enabled)
                    M3Icon {
                        visible: BluetoothService.enabled
                        anchors.verticalCenter: parent.verticalCenter
                        name: BluetoothService.hasConnection ? "bluetooth_connected" : "bluetooth"
                        size: 16
                        filled: BluetoothService.hasConnection
                        color: BluetoothService.hasConnection
                            ? sysInner.iconCol
                            : M3Theme.withAlpha(sysInner.iconCol, 0.65)
                    }

                    // Audio Volume
                    M3Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: AudioService.iconName
                        size: 17
                        filled: !AudioService.muted
                        color: AudioService.muted && !sysPill.open ? M3Theme.m3Error : sysInner.iconCol
                    }

                    // Night Light / Keep Awake subtle active glyph
                    M3Icon {
                        visible: SystemModesService.nightLightEnabled || SystemModesService.caffeineEnabled
                        anchors.verticalCenter: parent.verticalCenter
                        name: SystemModesService.nightLightEnabled ? "nightlight" : "coffee"
                        size: 15
                        filled: true
                        color: sysPill.open ? M3Theme.m3OnPrimary : M3Theme.m3Tertiary
                    }

                    // Pixel 9 Stadium Battery Capsule (shown ONLY when hardware laptop battery exists)
                    Item {
                        visible: BatteryService.available
                        width: 34
                        height: 16
                        anchors.verticalCenter: parent.verticalCenter

                        Rectangle {
                            id: batBody
                            width: 31
                            height: 16
                            radius: 6
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            color: BatteryService.low
                                ? M3Theme.m3Error
                                : (BatteryService.charging
                                    ? M3Theme.m3Primary
                                    : (sysPill.open ? M3Theme.m3OnPrimary : M3Theme.m3SecondaryContainer))

                            M3Text {
                                anchors.centerIn: parent
                                role: "labelSmall"
                                emphasized: true
                                tabular: true
                                font.pixelSize: 10
                                text: String(BatteryService.percentage)
                                color: BatteryService.low
                                    ? M3Theme.m3OnError
                                    : (BatteryService.charging
                                        ? M3Theme.m3OnPrimary
                                        : (sysPill.open ? M3Theme.m3Primary : M3Theme.m3OnSecondaryContainer))
                            }
                        }

                        Rectangle {
                            width: 2
                            height: 6
                            radius: 1
                            anchors.left: batBody.right
                            anchors.leftMargin: 1
                            anchors.verticalCenter: parent.verticalCenter
                            color: batBody.color
                        }
                    }
                }

                MouseArea {
                    id: sysMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ShellState.toggleQuickSettings(root.screenName)
                    onWheel: wheel => {
                        const step = wheel.angleDelta.y > 0 ? ShellConfig.volumeStep : -ShellConfig.volumeStep;
                        AudioService.stepVolume(step);
                    }
                }
            }
        }
    }
}
