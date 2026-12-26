import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../config"
import "../../theme"
import "../../services"
import "../../components"

// Pixel 9 / Android 16 Material 3 Expressive Quick Settings Panel.
PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    readonly property string screenName: modelData ? modelData.name : ""
    readonly property string focusedMonName: Hyprland.focusedMonitor?.name ?? ""
    readonly property bool isTargetScreen: {
        if (ShellState.activeScreenName !== "")
            return ShellState.activeScreenName === screenName;
        if (focusedMonName !== "")
            return focusedMonName === screenName;
        return Quickshell.screens.length === 0 || Quickshell.screens[0] === modelData;
    }
    readonly property bool open: ShellState.quickSettingsOpen && isTargetScreen

    property string pendingPowerAction: "" // "" | "reboot" | "poweroff" | "logout"

    onOpenChanged: {
        pendingPowerAction = "";
        NetworkService.setScanning(open && ShellState.qsExpandedSection === "wifi");
        if (open) Qt.callLater(() => keyFocus.forceActiveFocus());
    }

    Connections {
        target: ShellState
        function onQsExpandedSectionChanged() {
            NetworkService.setScanning(root.open && ShellState.qsExpandedSection === "wifi");
        }
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:actionCenter"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    visible: open || card.opacity > 0.01

    SystemClock {
        id: qsClock
        precision: SystemClock.Minutes
    }

    // Keyboard Escape handler
    Item {
        id: keyFocus
        anchors.fill: parent
        focus: root.open
        Keys.onEscapePressed: {
            if (root.pendingPowerAction !== "") root.pendingPowerAction = "";
            else if (ShellState.qsExpandedSection !== "") ShellState.qsExpandedSection = "";
            else ShellState.closeAllPanels();
        }
    }

    // Click-outside dismiss catcher
    MouseArea {
        anchors.fill: parent
        enabled: root.open
        onClicked: ShellState.closeAllPanels()
    }

    // Connected Power Button Subcomponent (20px outer caps, 6px inner faces, 12px press morph)
    component ConnectedPowerButton: Rectangle {
        id: pBtn
        property string icon: ""
        property string label: ""
        property bool isFirst: false
        property bool isLast: false
        property bool danger: false
        signal triggered()

        height: 44
        color: danger ? M3Theme.m3ErrorContainer : M3Theme.m3SurfaceContainerHigh
        topLeftRadius: pArea.pressed ? 10 : (isFirst ? M3Theme.cornerLargeIncreased : 6)
        bottomLeftRadius: pArea.pressed ? 10 : (isFirst ? M3Theme.cornerLargeIncreased : 6)
        topRightRadius: pArea.pressed ? 10 : (isLast ? M3Theme.cornerLargeIncreased : 6)
        bottomRightRadius: pArea.pressed ? 10 : (isLast ? M3Theme.cornerLargeIncreased : 6)
        scale: pArea.pressed ? 0.96 : 1.0

        Behavior on scale {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastSpatialBezier
            }
        }
        Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

        HoverHandler { id: pHover; cursorShape: Qt.PointingHandCursor }

        Rectangle {
            anchors.fill: parent
            topLeftRadius: parent.topLeftRadius
            bottomLeftRadius: parent.bottomLeftRadius
            topRightRadius: parent.topRightRadius
            bottomRightRadius: parent.bottomRightRadius
            color: pBtn.danger ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurface
            opacity: pArea.pressed ? M3Theme.statePressed : (pHover.hovered ? M3Theme.stateHover : 0.0)
        }

        Row {
            anchors.centerIn: parent
            spacing: 6

            M3Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: pBtn.icon
                size: 18
                filled: pBtn.danger
                color: pBtn.danger ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurface
            }

            M3Text {
                visible: pBtn.label !== ""
                anchors.verticalCenter: parent.verticalCenter
                role: "labelMedium"
                emphasized: pBtn.danger
                text: pBtn.label
                color: pBtn.danger ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurface
            }
        }

        MouseArea {
            id: pArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: pBtn.triggered()
        }
    }

    // Main Top-Right M3 Expressive Sheet (32px cornerExtraLargeIncreased)
    M3ElevationCard {
        id: card
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 52
        anchors.rightMargin: 12
        width: 404
        height: mainCol.implicitHeight + 32
        radius: M3Theme.cornerExtraLargeIncreased
        fill: M3Theme.m3SurfaceContainer
        shadowOffsetY: 10
        shadowSpread: 36

        opacity: root.open ? 1.0 : 0.0
        scale: root.open ? 1.0 : 0.92
        transformOrigin: Item.TopRight
        transform: Translate {
            y: root.open ? 0 : -12
            Behavior on y {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.defaultSpatialBezier
                }
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastEffectsMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastEffectsBezier
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.defaultSpatialBezier
            }
        }
        Behavior on height {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastSpatialBezier
            }
        }

        // Prevent clicks inside the card from hitting the dismiss backdrop
        MouseArea {
            anchors.fill: parent
        }

        Column {
            id: mainCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 16
            spacing: 14

            // ── 1. Header Row: Date + Theme / Wallpaper / Snip / Lock Actions ──
            Item {
                width: parent.width
                height: 38

                Column {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    M3Text {
                        role: "titleMedium"
                        emphasized: true
                        text: Qt.formatDateTime(qsClock.date, "dddd, d MMMM")
                        color: M3Theme.m3OnSurface
                    }

                    M3Text {
                        role: "labelSmall"
                        text: M3Theme.isDark ? "Material 3 Expressive · Dark" : "Material 3 Expressive · Light"
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    M3IconButton {
                        size: 36
                        iconSize: 18
                        icon: M3Theme.isDark ? "dark_mode" : "light_mode"
                        active: !M3Theme.isDark
                        onClicked: SystemModesService.toggleDarkMode()
                    }

                    M3IconButton {
                        size: 36
                        iconSize: 18
                        icon: "wallpaper"
                        onClicked: ShellState.openLauncherWith("/w ", root.screenName)
                    }

                    M3IconButton {
                        size: 36
                        iconSize: 18
                        icon: "screenshot_region"
                        onClicked: SystemModesService.takeRegionScreenshot()
                    }

                    M3IconButton {
                        size: 36
                        iconSize: 18
                        icon: "lock"
                        onClicked: {
                            ShellState.closeAllPanels();
                            LockService.lock();
                        }
                    }
                }
            }

            // ── 2. 2×3 Expressive Morphing Pill Toggles Grid ──
            Grid {
                id: tileGrid
                width: parent.width
                columns: 2
                columnSpacing: 10
                rowSpacing: 10

                readonly property real tileW: Math.floor((width - columnSpacing) / 2)

                M3QuickTile {
                    width: tileGrid.tileW
                    icon: NetworkService.iconName
                    label: NetworkService.isWired ? "Ethernet" : "Internet"
                    sublabel: NetworkService.sublabel
                    active: NetworkService.connected || NetworkService.wifiEnabled
                    expandable: NetworkService.wifiDevice !== null
                    expanded: ShellState.qsExpandedSection === "wifi"
                    onToggled: NetworkService.toggleWifi()
                    onExpandClicked: ShellState.toggleQsSection("wifi")
                }

                M3QuickTile {
                    width: tileGrid.tileW
                    icon: BluetoothService.hasConnection ? "bluetooth_connected" : "bluetooth"
                    label: "Bluetooth"
                    sublabel: BluetoothService.sublabel
                    active: BluetoothService.enabled
                    expandable: BluetoothService.available
                    expanded: ShellState.qsExpandedSection === "bluetooth"
                    onToggled: BluetoothService.toggle()
                    onExpandClicked: ShellState.toggleQsSection("bluetooth")
                }

                M3QuickTile {
                    width: tileGrid.tileW
                    icon: "do_not_disturb_on"
                    label: "Do Not Disturb"
                    sublabel: ShellConfig.dnd ? "Silent" : "Off"
                    active: ShellConfig.dnd
                    onToggled: ShellConfig.dnd = !ShellConfig.dnd
                }

                M3QuickTile {
                    width: tileGrid.tileW
                    icon: "nightlight"
                    label: "Night Light"
                    sublabel: SystemModesService.nightLightEnabled ? `${ShellConfig.nightLightTemp}K warm` : "Off"
                    active: SystemModesService.nightLightEnabled
                    onToggled: SystemModesService.toggleNightLight()
                }

                M3QuickTile {
                    width: tileGrid.tileW
                    icon: "coffee"
                    label: "Keep Awake"
                    sublabel: SystemModesService.caffeineEnabled ? "Active" : "Off"
                    active: SystemModesService.caffeineEnabled
                    onToggled: SystemModesService.toggleCaffeine()
                }

                M3QuickTile {
                    width: tileGrid.tileW
                    icon: "dock_to_bottom"
                    label: "Dock Mode"
                    sublabel: ShellConfig.dockMode === "smart"
                        ? "Auto-dodge"
                        : (ShellConfig.dockMode === "always" ? "Always shown" : "Hidden")
                    active: ShellConfig.dockMode !== "hidden"
                    onToggled: {
                        if (ShellConfig.dockMode === "smart") ShellConfig.dockMode = "always";
                        else if (ShellConfig.dockMode === "always") ShellConfig.dockMode = "hidden";
                        else ShellConfig.dockMode = "smart";
                    }
                }
            }

            // ── 3. Inline Expandable Sub-Drawer (Wi-Fi / Bluetooth / Audio Output) ──
            Rectangle {
                visible: ShellState.qsExpandedSection !== ""
                width: parent.width
                height: visible ? Math.min(216, subCol.implicitHeight + 24) : 0
                radius: M3Theme.cornerLargeIncreased
                color: M3Theme.m3SurfaceContainerLowest
                border.width: 1
                border.color: M3Theme.withAlpha(M3Theme.m3OutlineVariant, 0.35)
                clip: true

                Column {
                    id: subCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 12
                    spacing: 4

                    M3Text {
                        role: "labelMedium"
                        emphasized: true
                        text: ShellState.qsExpandedSection === "wifi" ? "Wi-Fi Networks"
                            : ShellState.qsExpandedSection === "bluetooth" ? "Paired Bluetooth Devices"
                            : "Audio Output Devices"
                        color: M3Theme.m3Primary
                        bottomPadding: 4
                    }

                    // Wi-Fi list
                    Repeater {
                        model: ShellState.qsExpandedSection === "wifi" ? NetworkService.wifiNetworks.slice(0, 5) : []
                        delegate: Rectangle {
                            id: wfRow
                            required property var modelData
                            width: subCol.width
                            height: 36
                            radius: modelData.connected ? 18 : 10
                            color: modelData.connected
                                ? M3Theme.m3SecondaryContainer
                                : (wfHover.hovered ? M3Theme.m3SurfaceContainerHigh : "transparent")

                            HoverHandler { id: wfHover; cursorShape: Qt.PointingHandCursor }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                M3Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: "wifi"
                                    size: 17
                                    filled: wfRow.modelData.connected
                                    color: wfRow.modelData.connected ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
                                }

                                M3Text {
                                    width: parent.width - 60
                                    anchors.verticalCenter: parent.verticalCenter
                                    role: "bodyMedium"
                                    emphasized: wfRow.modelData.connected
                                    text: wfRow.modelData.name || "Network"
                                    color: wfRow.modelData.connected ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: NetworkService.connectNetwork(wfRow.modelData)
                            }
                        }
                    }

                    // Bluetooth list
                    Repeater {
                        model: ShellState.qsExpandedSection === "bluetooth" ? BluetoothService.pairedDevices.slice(0, 5) : []
                        delegate: Rectangle {
                            id: btRow
                            required property var modelData
                            width: subCol.width
                            height: 36
                            radius: modelData.connected ? 18 : 10
                            color: modelData.connected
                                ? M3Theme.m3SecondaryContainer
                                : (btHover.hovered ? M3Theme.m3SurfaceContainerHigh : "transparent")

                            HoverHandler { id: btHover; cursorShape: Qt.PointingHandCursor }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                M3Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: btRow.modelData.connected ? "bluetooth_connected" : "bluetooth"
                                    size: 17
                                    filled: btRow.modelData.connected
                                    color: btRow.modelData.connected ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
                                }

                                M3Text {
                                    width: parent.width - 60
                                    anchors.verticalCenter: parent.verticalCenter
                                    role: "bodyMedium"
                                    emphasized: btRow.modelData.connected
                                    text: btRow.modelData.deviceName || btRow.modelData.name || "Device"
                                    color: btRow.modelData.connected ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: BluetoothService.toggleDevice(btRow.modelData)
                            }
                        }
                    }

                    // Audio sinks list
                    Repeater {
                        model: ShellState.qsExpandedSection === "audio" ? AudioService.sinks : []
                        delegate: Rectangle {
                            id: skRow
                            required property var modelData
                            readonly property bool current: AudioService.sink === modelData
                            width: subCol.width
                            height: 36
                            radius: current ? 18 : 10
                            color: current
                                ? M3Theme.m3SecondaryContainer
                                : (skHover.hovered ? M3Theme.m3SurfaceContainerHigh : "transparent")

                            HoverHandler { id: skHover; cursorShape: Qt.PointingHandCursor }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                M3Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: skRow.current ? "volume_up" : "speaker"
                                    size: 17
                                    filled: skRow.current
                                    color: skRow.current ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
                                }

                                M3Text {
                                    width: parent.width - 40
                                    anchors.verticalCenter: parent.verticalCenter
                                    role: "bodyMedium"
                                    emphasized: skRow.current
                                    text: AudioService.nodeLabel(skRow.modelData)
                                    color: skRow.current ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: AudioService.setSink(skRow.modelData)
                            }
                        }
                    }
                }
            }

            // ── 4. M3 Expressive Split-Track Sliders Container ──
            Rectangle {
                width: parent.width
                height: slidersCol.implicitHeight + 28
                radius: 24
                color: M3Theme.m3SurfaceContainerHigh

                Column {
                    id: slidersCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 14

                    M3Slider {
                        width: parent.width
                        icon: AudioService.iconName
                        iconActive: !AudioService.muted
                        trailingIcon: "tune"
                        trailingActive: ShellState.qsExpandedSection === "audio"
                        value: AudioService.muted ? 0 : AudioService.volume
                        readout: AudioService.muted ? "Muted" : `${AudioService.volumePct}%`
                        onMoved: ratio => AudioService.setVolume(ratio)
                        onIconClicked: AudioService.toggleMute()
                        onTrailingClicked: ShellState.toggleQsSection("audio")
                    }

                    M3Slider {
                        width: parent.width
                        icon: BrightnessService.focusedPct > 50 ? "light_mode" : "brightness_medium"
                        iconActive: true
                        reserveTrailingSlot: true
                        value: BrightnessService.focusedPct / 100.0
                        readout: `${BrightnessService.focusedPct}%`
                        onMoved: ratio => BrightnessService.setFocusedBrightness(Math.round(ratio * 100), false)
                        onIconClicked: BrightnessService.setFocusedBrightness(BrightnessService.focusedPct > 50 ? 25 : 80, false)
                    }
                }
            }

            // ── 5. Dynamic Wallpaper-Tinted Media Card ──
            M3MediaCard {
                visible: MediaService.hasMedia
                width: parent.width
            }

            // ── 6. Connected Power Actions Bar (with Safe Two-Step Confirm) ──
            Item {
                width: parent.width
                height: 44

                // Default 4-action connected M3X bar
                Row {
                    visible: root.pendingPowerAction === ""
                    anchors.fill: parent
                    spacing: 3

                    readonly property real cellW: (width - spacing * 3) / 4

                    ConnectedPowerButton {
                        width: parent.cellW
                        isFirst: true
                        icon: "bedtime"
                        label: "Sleep"
                        onTriggered: SystemModesService.suspendSystem()
                    }
                    ConnectedPowerButton {
                        width: parent.cellW
                        icon: "logout"
                        label: "Exit"
                        onTriggered: root.pendingPowerAction = "logout"
                    }
                    ConnectedPowerButton {
                        width: parent.cellW
                        icon: "restart_alt"
                        label: "Reboot"
                        onTriggered: root.pendingPowerAction = "reboot"
                    }
                    ConnectedPowerButton {
                        width: parent.cellW
                        isLast: true
                        icon: "power_settings_new"
                        label: "Shut down"
                        onTriggered: root.pendingPowerAction = "poweroff"
                    }
                }

                // Inline Two-Tap Destructive Confirmation Bar
                Row {
                    visible: root.pendingPowerAction !== ""
                    anchors.fill: parent
                    spacing: 6

                    ConnectedPowerButton {
                        width: (parent.width - 6) * 0.38
                        isFirst: true
                        icon: "close"
                        label: "Cancel"
                        onTriggered: root.pendingPowerAction = ""
                    }

                    ConnectedPowerButton {
                        width: (parent.width - 6) * 0.62
                        isLast: true
                        danger: true
                        icon: root.pendingPowerAction === "reboot" ? "restart_alt"
                            : (root.pendingPowerAction === "logout" ? "logout" : "power_settings_new")
                        label: root.pendingPowerAction === "reboot" ? "Confirm Reboot"
                            : (root.pendingPowerAction === "logout" ? "Confirm Exit Hyprland" : "Confirm Shut down")
                        onTriggered: {
                            const act = root.pendingPowerAction;
                            root.pendingPowerAction = "";
                            if (act === "reboot") SystemModesService.rebootSystem();
                            else if (act === "logout") SystemModesService.logoutSession();
                            else SystemModesService.powerOffSystem();
                        }
                    }
                }
            }
        }
    }
}
