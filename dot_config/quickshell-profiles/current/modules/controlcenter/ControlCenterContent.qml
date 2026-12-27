import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets
import "../../theme"
import "../../theme/M3Shapes.js" as M3Shapes
import "../../config"
import "../../services"
import "../../components"

// Material 3 Expressive (M3X) Dark-Theme Quick Settings Panel (hosted inside Bar.qml's morphHost).
// Grounded strictly in official M3X tokens (~/.local/state/quickshell/user/generated/m3x-tokens.json):
//   - Tonal surface hierarchy: m3SurfaceContainer sheet -> m3SurfaceContainerLow groups -> m3SurfaceContainerHigh cards
//   - Expressive active-state shape morphing: 20px rounded tiles -> 12px press squircle -> 32px active stadium pill
//   - Official M3X split-track sliders for Volume & Brightness
//   - Dynamic m3SecondaryContainer Media Card with circle -> rounded-square morphing Play/Pause action
//   - Expressive grouped sub-views & notification feed (20px outer / 4px connected inner -> 20px active pill)
Item {
    id: root

    property bool active: false
    implicitHeight: column.implicitHeight
    clip: true

    property string view: "main" // main | wifi | bluetooth | audio | display
    property var pskTarget: null
    readonly property var brightnessMon: Brightness.focused()
    readonly property int slideOffset: 28

    SystemClock {
        id: ccClock
        precision: SystemClock.Minutes
    }

    function close() {
        GlobalState.controlCenterOpen = false;
    }

    function back() {
        if (view !== "main") {
            view = "main";
            Network.setScanning(false);
            pskTarget = null;
        } else {
            close();
        }
    }

    function wifiClicked(net) {
        if (net.connected) {
            net.disconnect();
            return;
        }
        if (net.known) {
            net.connect();
            return;
        }
        pskTarget = net;
        Qt.callLater(() => pskField.forceActiveFocus());
    }

    onActiveChanged: {
        if (active) {
            view = "main";
            Display.refresh();
            Qt.callLater(() => keyCatcher.forceActiveFocus());
        } else {
            view = "main";
            pskTarget = null;
            Network.setScanning(false);
        }
    }

    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: root.active
        Keys.onEscapePressed: root.back()
    }

    Column {
        id: column
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 14

        // ── 1. Header Bar: Back/Close + Title/Date + Contextual Actions ──
        Item {
            width: parent.width
            height: 40

            Rectangle {
                id: backBtn
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 36
                height: 36
                radius: backMa.pressed ? 10 : 18
                color: Theme.m3SurfaceContainerHigh
                scale: backMa.pressed ? 0.92 : 1.0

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

                HoverHandler { id: backHover; cursorShape: Qt.PointingHandCursor }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: Theme.m3OnSurface
                    opacity: backMa.pressed ? Theme.m3StatePressed : (backHover.hovered ? Theme.m3StateHover : 0.0)
                }

                Text {
                    anchors.centerIn: parent
                    text: root.view === "main" ? "close" : "arrow_back"
                    color: Theme.m3OnSurfaceVariant
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 18
                    font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                }

                MouseArea {
                    id: backMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.back()
                }
            }

            Column {
                anchors.left: backBtn.right
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0

                Text {
                    text: root.view === "wifi" ? "Wi-Fi"
                        : root.view === "bluetooth" ? "Bluetooth"
                        : root.view === "audio" ? "Audio Devices"
                        : root.view === "display" ? "Displays"
                        : Qt.formatDateTime(ccClock.date, "dddd, d MMMM")
                    color: Theme.m3OnSurface
                    font.family: Theme.m3FontSans
                    font.pixelSize: 15
                    font.variableAxes: ({
                        "wght": 600,
                        "GRAD": Theme.m3OpticalGrad,
                        "ROND": 100
                    })
                }

                Text {
                    visible: root.view === "main"
                    text: "Quick Settings"
                    color: Theme.m3OnSurfaceVariant
                    font.family: Theme.m3FontSans
                    font.pixelSize: 11
                    font.variableAxes: ({
                        "wght": 500,
                        "GRAD": Theme.m3OpticalGrad,
                        "ROND": 0
                    })
                }
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                // Discreet battery stadium capsule (only on laptops / UPS)
                Rectangle {
                    visible: Battery.available
                    anchors.verticalCenter: parent.verticalCenter
                    height: 28
                    width: batRow.implicitWidth + 16
                    radius: 14
                    color: Battery.low ? Theme.m3ErrorContainer : Theme.m3SecondaryContainer

                    Row {
                        id: batRow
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
                            font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                        }
                    }
                }

                // Quick actions on main view: Wallpaper, Settings, Lock, Power
                Row {
                    visible: root.view === "main"
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Repeater {
                        model: [
                            { id: "wall",  glyph: "wallpaper" },
                            { id: "tune",  glyph: "tune" },
                            { id: "lock",  glyph: "lock" },
                            { id: "power", glyph: "power_settings_new" }
                        ]

                        delegate: Rectangle {
                            id: actBtn
                            required property var modelData
                            readonly property bool activeState: modelData.id === "tune" && GlobalState.settingsOpen

                            width: 36
                            height: 36
                            radius: actMa.pressed ? 10 : (activeState ? 12 : 18)
                            color: activeState ? Theme.m3PrimaryTone : Theme.m3SurfaceContainerHigh
                            scale: actMa.pressed ? 0.92 : 1.0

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
                            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                            HoverHandler { id: actHover; cursorShape: Qt.PointingHandCursor }

                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                color: actBtn.activeState ? Theme.m3OnPrimaryTone : Theme.m3OnSurface
                                opacity: actMa.pressed ? Theme.m3StatePressed : (actHover.hovered ? Theme.m3StateHover : 0.0)
                            }

                            Text {
                                anchors.centerIn: parent
                                text: actBtn.modelData.glyph
                                color: actBtn.activeState ? Theme.m3OnPrimaryTone : Theme.m3OnSurfaceVariant
                                font.family: Theme.m3FontIcon
                                font.pixelSize: 18
                                font.variableAxes: ({
                                    "FILL": actBtn.activeState ? 1 : 0,
                                    "wght": 500,
                                    "GRAD": 0,
                                    "opsz": 20
                                })
                            }

                            MouseArea {
                                id: actMa
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    const k = actBtn.modelData.id;
                                    if (k === "wall") GlobalState.toggleWallpaperPicker();
                                    else if (k === "tune") GlobalState.toggleSettings();
                                    else if (k === "lock") { root.close(); GlobalState.requestLock(); }
                                    else if (k === "power") GlobalState.toggleLogout();
                                }
                            }
                        }
                    }
                }

                // Master M3 Switch in Wi-Fi / Bluetooth sub-views
                Toggle {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.view === "wifi" || root.view === "bluetooth"
                    checked: root.view === "wifi" ? Network.wifiEnabled : Bluetooth.enabled
                    onToggled: root.view === "wifi" ? Network.toggleWifi() : Bluetooth.toggle()
                }
            }
        }

        // ── 2. View Stack (Main + Sub-Views with M3X DefaultSpatial Spring Push/Pop) ──
        Item {
            id: views
            width: parent.width
            clip: true
            implicitHeight: root.view === "main" ? mainCol.implicitHeight
                          : root.view === "wifi" ? wifiCol.implicitHeight
                          : root.view === "bluetooth" ? btCol.implicitHeight
                          : root.view === "audio" ? audioCol.implicitHeight
                          : displayCol.implicitHeight

            Behavior on implicitHeight {
                NumberAnimation {
                    duration: Theme.dur(Theme.m3FastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Theme.m3FastSpatialBezier
                }
            }

            // ════════════════════════════════════════════════════════════════
            // MAIN VIEW
            // ════════════════════════════════════════════════════════════════
            Column {
                id: mainCol
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 12
                enabled: root.view === "main"
                opacity: root.view === "main" ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.dur(Theme.m3FastEffectsMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3FastEffectsBezier
                    }
                }
                transform: Translate {
                    x: root.view === "main" ? 0 : -root.slideOffset
                    Behavior on x {
                        NumberAnimation {
                            duration: Theme.dur(Theme.m3DefaultSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: Theme.m3DefaultSpatialBezier
                        }
                    }
                }

                // 2A. Expressive Morphing Pill Toggle Grid (2 Wide Columns)
                GridLayout {
                    id: grid
                    width: parent.width
                    columns: Config.ccColumns
                    columnSpacing: 10
                    rowSpacing: 10

                    Repeater {
                        model: Config.ccVisibleTiles
                        delegate: CcTile {
                            required property var modelData
                            readonly property string key: modelData.key
                            Layout.columnSpan: Math.min(modelData.span, grid.columns)
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            label: key === "peace" ? "Do Not Disturb"
                                 : (key === "wifi" && Network.isWired ? "Ethernet" : modelData.label)
                            icon: key === "wifi" ? (Network.isWired ? "ethernet" : "wifi")
                                : key === "audio" ? (Audio.muted ? "volumeMuted" : "volume")
                                : key === "bluetooth" ? "bluetooth"
                                : key === "display" ? "display"
                                : key === "peace" ? "dnd"
                                : key === "nightlight" ? "night" : ""
                            hasMenu: key === "wifi" || key === "audio" || key === "bluetooth" || key === "display"
                            on: key === "wifi" ? (Network.connected || Network.wifiEnabled)
                              : key === "audio" ? !Audio.muted
                              : key === "bluetooth" ? Bluetooth.enabled
                              : key === "peace" ? GlobalState.dnd
                              : key === "nightlight" ? NightLight.enabled : false
                            sublabel: key === "wifi" ? (Network.isWired ? "Connected" : (Network.connected ? Network.label : (Network.wifiEnabled ? "On" : "Off")))
                                : key === "audio" ? (Audio.muted ? "Muted" : (Audio.nodeLabel(Audio.sink) || "Output"))
                                : key === "bluetooth" ? (Bluetooth.enabled ? (Bluetooth.hasConnection ? Bluetooth.label : "On") : "Off")
                                : key === "display" ? (Display.current ? `${Display.fmtScale(Display.current.scale)}× scale` : "Monitors")
                                : key === "peace" ? (GlobalState.dnd ? "Silent" : "Off")
                                : key === "nightlight" ? (NightLight.enabled ? `${Config.nightLightTemp}K` : "Off") : ""
                            onToggled: {
                                if (key === "wifi") Network.toggleWifi();
                                else if (key === "audio") Audio.toggleMute();
                                else if (key === "bluetooth") Bluetooth.toggle();
                                else if (key === "peace") GlobalState.toggleDnd();
                                else if (key === "nightlight") NightLight.toggle();
                                else if (key === "display") { root.view = "display"; Display.refresh(); }
                            }
                            onMenu: {
                                if (key === "wifi") { root.view = "wifi"; Network.setScanning(true); }
                                else if (key === "audio") root.view = "audio";
                                else if (key === "bluetooth") root.view = "bluetooth";
                                else if (key === "display") { root.view = "display"; Display.refresh(); }
                            }
                        }
                    }
                }

                // 2B. Grouped M3X Split-Track Sliders Card (m3SurfaceContainerLow, 24px radius)
                Rectangle {
                    visible: Config.ccSliders
                    width: parent.width
                    height: slidersInner.implicitHeight + 24
                    radius: 24
                    color: Theme.m3SurfaceContainerLow

                    Column {
                        id: slidersInner
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        CcSlider {
                            width: parent.width
                            icon: "volume"
                            muted: Audio.muted
                            trailingIcon: "tune"
                            from: 0
                            to: 1
                            value: Audio.volume
                            onMoved: val => Audio.setVolume(val)
                            onIconClicked: Audio.toggleMute()
                            onTrailingClicked: root.view = "audio"
                        }

                        CcSlider {
                            width: parent.width
                            icon: "brightness"
                            trailingIcon: "desktop_windows"
                            from: 0
                            to: 100
                            value: root.brightnessMon ? root.brightnessMon.percentage : 0
                            onMoved: val => { if (root.brightnessMon) root.brightnessMon.setBrightness(val); }
                            onIconClicked: {
                                if (root.brightnessMon)
                                    root.brightnessMon.setBrightness(root.brightnessMon.percentage > 50 ? 25 : 80);
                            }
                            onTrailingClicked: {
                                root.view = "display";
                                Display.refresh();
                            }
                        }
                    }
                }

                // 2C. Dynamic Wallpaper-Tinted M3X Media Card (progress bar cleanly padded inside rounded corners)
                Rectangle {
                    id: mcard
                    visible: Config.ccMedia && Media.hasPlayer
                    width: parent.width
                    height: mcardInner.implicitHeight + 30
                    radius: Theme.m3CornerExtraLarge
                    color: Theme.m3SecondaryContainer

                    readonly property var p: Media.player
                    readonly property bool isPlaying: Boolean(p && p.isPlaying)
                    readonly property bool hasDuration: Boolean(p && p.length > 0)
                    property real ratio: 0

                    function refresh() {
                        ratio = (p && p.length > 0) ? Math.max(0, Math.min(1, p.position / p.length)) : 0;
                    }
                    onVisibleChanged: refresh()
                    Timer {
                        interval: 1000
                        repeat: true
                        running: mcard.visible && mcard.isPlaying
                        onTriggered: mcard.refresh()
                    }

                    Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3DefaultEffectsMs) } }

                    Column {
                        id: mcardInner
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.topMargin: 15
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 12

                        Row {
                            width: parent.width
                            spacing: 14

                            // Album Art (16px m3CornerLarge rounded square)
                            ClippingRectangle {
                                width: 68
                                height: 68
                                anchors.verticalCenter: parent.verticalCenter
                                radius: Theme.m3CornerLarge
                                color: Theme.m3SurfaceContainerHighest

                                Image {
                                    id: mart
                                    anchors.fill: parent
                                    source: mcard.p ? (mcard.p.trackArtUrl || "") : ""
                                    visible: source.toString() !== "" && status === Image.Ready
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: !mart.visible
                                    text: "music_note"
                                    color: Theme.m3OnSurfaceVariant
                                    font.family: Theme.m3FontIcon
                                    font.pixelSize: 26
                                    font.variableAxes: ({ "FILL": 1, "wght": 500, "GRAD": 0, "opsz": 24 })
                                }
                            }

                            // Metadata + Audio Output Capsule
                            Column {
                                width: Math.max(0, parent.width - 68 - mControls.width - 28)
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4

                                Rectangle {
                                    height: 20
                                    width: Math.min(parent.width, outChipTxt.implicitWidth + 14)
                                    radius: 10
                                    color: Theme.m3TertiaryContainer

                                    Text {
                                        id: outChipTxt
                                        anchors.centerIn: parent
                                        width: Math.min(parent.width - 10, implicitWidth)
                                        elide: Text.ElideRight
                                        text: Audio.nodeLabel(Audio.sink) || "Now playing"
                                        color: Theme.m3OnTertiaryContainer
                                        font.family: Theme.m3FontSans
                                        font.pixelSize: 10
                                        font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                                    }
                                }

                                Text {
                                    width: parent.width
                                    elide: Text.ElideRight
                                    text: mcard.p ? (mcard.p.trackTitle || "Unknown title") : ""
                                    color: Theme.m3OnSecondaryContainer
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 14
                                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                                }

                                Text {
                                    visible: mcard.p !== null && (mcard.p.trackArtist || "") !== ""
                                    width: parent.width
                                    elide: Text.ElideRight
                                    text: mcard.p ? (mcard.p.trackArtist || "") : ""
                                    color: Theme.alpha(Theme.m3OnSecondaryContainer, 0.80)
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 12
                                    font.variableAxes: ({ "wght": 400, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                                }
                            }

                            // Transport Controls + Morphing Circle -> Rounded-Square Play/Pause Button
                            Row {
                                id: mControls
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 6

                                Rectangle {
                                    width: 34
                                    height: 34
                                    radius: prevMa.pressed ? 9 : 17
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: prevHover.hovered
                                        ? Theme.alpha(Theme.m3OnSecondaryContainer, Theme.m3StateHover)
                                        : "transparent"
                                    HoverHandler { id: prevHover; cursorShape: Qt.PointingHandCursor }
                                    Text {
                                        anchors.centerIn: parent
                                        text: "skip_previous"
                                        color: Theme.m3OnSecondaryContainer
                                        font.family: Theme.m3FontIcon
                                        font.pixelSize: 20
                                        font.variableAxes: ({ "FILL": 1, "wght": 500, "GRAD": 0, "opsz": 20 })
                                    }
                                    MouseArea {
                                        id: prevMa
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        enabled: Boolean(mcard.p && mcard.p.canGoPrevious)
                                        onClicked: if (mcard.p) mcard.p.previous()
                                    }
                                }

                                Rectangle {
                                    width: 44
                                    height: 44
                                    anchors.verticalCenter: parent.verticalCenter
                                    radius: playMa.pressed ? 10 : (mcard.isPlaying ? 13 : 22)
                                    color: Theme.m3PrimaryTone
                                    scale: playMa.pressed ? 0.92 : 1.0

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

                                    HoverHandler { id: playHover; cursorShape: Qt.PointingHandCursor }

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: parent.radius
                                        color: Theme.m3OnPrimaryTone
                                        opacity: playMa.pressed ? Theme.m3StatePressed : (playHover.hovered ? Theme.m3StateHover : 0.0)
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        text: mcard.isPlaying ? "pause" : "play_arrow"
                                        color: Theme.m3OnPrimaryTone
                                        font.family: Theme.m3FontIcon
                                        font.pixelSize: 24
                                        font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 24 })
                                    }

                                    MouseArea {
                                        id: playMa
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        enabled: Boolean(mcard.p && mcard.p.canTogglePlaying)
                                        onClicked: if (mcard.p) mcard.p.togglePlaying()
                                    }
                                }

                                Rectangle {
                                    width: 34
                                    height: 34
                                    radius: nextMa.pressed ? 9 : 17
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: nextHover.hovered
                                        ? Theme.alpha(Theme.m3OnSecondaryContainer, Theme.m3StateHover)
                                        : "transparent"
                                    HoverHandler { id: nextHover; cursorShape: Qt.PointingHandCursor }
                                    Text {
                                        anchors.centerIn: parent
                                        text: "skip_next"
                                        color: Theme.m3OnSecondaryContainer
                                        font.family: Theme.m3FontIcon
                                        font.pixelSize: 20
                                        font.variableAxes: ({ "FILL": 1, "wght": 500, "GRAD": 0, "opsz": 20 })
                                    }
                                    MouseArea {
                                        id: nextMa
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        enabled: Boolean(mcard.p && mcard.p.canGoNext)
                                        onClicked: if (mcard.p) mcard.p.next()
                                    }
                                }
                            }
                        }

                        // Padded M3 Progress Bar INSIDE the card (aligned left=album art, right=skip_next, 15px bottom margin)
                        Rectangle {
                            width: parent.width
                            height: 6
                            radius: 3
                            color: Theme.alpha(Theme.m3OnSecondaryContainer, 0.18)

                            Rectangle {
                                visible: mcard.ratio > 0.005
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: Math.max(6, parent.width * mcard.ratio)
                                radius: 3
                                color: Theme.m3PrimaryTone

                                Behavior on width {
                                    NumberAnimation {
                                        duration: Theme.dur(Theme.m3FastSpatialMs)
                                        easing.type: Easing.Bezier
                                        easing.bezierCurve: Theme.m3FastSpatialBezier
                                    }
                                }
                            }
                        }
                    }
                }

                // 2D. Expressive Grouped Notification Feed
                Column {
                    visible: Config.ccNotifications
                    width: parent.width
                    spacing: 8

                    Item {
                        width: parent.width
                        height: 26

                        Text {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: Notifications.list.length > 0
                                ? `Notifications (${Notifications.list.length})`
                                : "Notifications"
                            color: Theme.m3OnSurfaceVariant
                            font.family: Theme.m3FontSans
                            font.pixelSize: 12
                            font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                        }

                        Rectangle {
                            visible: Notifications.list.length > 0
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            height: 26
                            width: clrTxt.implicitWidth + 18
                            radius: clrMa.pressed ? 8 : 13
                            color: Theme.m3SecondaryContainer

                            Behavior on radius {
                                NumberAnimation {
                                    duration: Theme.dur(Theme.m3FastSpatialMs)
                                    easing.type: Easing.Bezier
                                    easing.bezierCurve: Theme.m3FastSpatialBezier
                                }
                            }

                            Text {
                                id: clrTxt
                                anchors.centerIn: parent
                                text: "Clear all"
                                color: Theme.m3OnSecondaryContainer
                                font.family: Theme.m3FontSans
                                font.pixelSize: 11
                                font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                            }

                            MouseArea {
                                id: clrMa
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Notifications.clearAll()
                            }
                        }
                    }

                    Rectangle {
                        visible: Notifications.list.length === 0
                        width: parent.width
                        height: 48
                        radius: 20
                        color: Theme.m3SurfaceContainerLow

                        Text {
                            anchors.centerIn: parent
                            text: GlobalState.dnd ? "Do Not Disturb active" : "All caught up"
                            color: Theme.m3OnSurfaceVariant
                            font.family: Theme.m3FontSans
                            font.pixelSize: 12
                            font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                        }
                    }

                    ListView {
                        visible: Notifications.list.length > 0
                        width: parent.width
                        height: Math.min(contentHeight, Config.notifHistoryHeight)
                        clip: true
                        spacing: 3
                        model: Notifications.list
                        boundsBehavior: Flickable.StopAtBounds

                        delegate: Rectangle {
                            id: hrow
                            required property var modelData
                            required property int index

                            readonly property bool isFirst: index === 0
                            readonly property bool isLast: index === Notifications.list.length - 1
                            readonly property string resolvedAppIcon: (modelData.appIcon || "") !== ""
                                ? Quickshell.iconPath(modelData.appIcon, true)
                                : ""

                            width: ListView.view.width
                            height: hcol.implicitHeight + 22
                            color: Theme.m3SurfaceContainerHigh
                            topLeftRadius: isFirst ? 20 : 4
                            topRightRadius: isFirst ? 20 : 4
                            bottomLeftRadius: isLast ? 20 : 4
                            bottomRightRadius: isLast ? 20 : 4

                            Item {
                                id: nbadge
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.leftMargin: 11
                                anchors.topMargin: 10
                                width: 34
                                height: 34

                                Shape {
                                    anchors.fill: parent
                                    antialiasing: true
                                    preferredRendererType: Shape.CurveRenderer
                                    ShapePath {
                                        strokeWidth: 0
                                        strokeColor: "transparent"
                                        fillColor: Theme.m3PrimaryContainer
                                        PathSvg { path: M3Shapes.scallopPath(34, 8, 0.10) }
                                    }
                                }

                                IconImage {
                                    id: nImg
                                    anchors.centerIn: parent
                                    width: 18
                                    height: 18
                                    mipmap: true
                                    visible: hrow.resolvedAppIcon !== "" && status === Image.Ready
                                    source: hrow.resolvedAppIcon
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: !nImg.visible
                                    text: "notifications"
                                    color: Theme.m3OnPrimaryContainer
                                    font.family: Theme.m3FontIcon
                                    font.pixelSize: 16
                                    font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                                }
                            }

                            Column {
                                id: hcol
                                anchors.left: nbadge.right
                                anchors.leftMargin: 10
                                anchors.right: hclose.left
                                anchors.rightMargin: 8
                                anchors.top: parent.top
                                anchors.topMargin: 10
                                spacing: 2

                                Text {
                                    width: parent.width
                                    elide: Text.ElideRight
                                    visible: text !== ""
                                    text: hrow.modelData.appName || ""
                                    color: Theme.m3Primary
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 11
                                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                                }

                                Text {
                                    width: parent.width
                                    elide: Text.ElideRight
                                    text: hrow.modelData.summary || "Notification"
                                    color: Theme.m3OnSurface
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 13
                                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                                }

                                Text {
                                    width: parent.width
                                    visible: (hrow.modelData.body || "") !== ""
                                    elide: Text.ElideRight
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 2
                                    textFormat: Text.PlainText
                                    text: String(hrow.modelData.body || "").replace(/<[^>]*>/g, "")
                                    color: Theme.m3OnSurfaceVariant
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 12
                                    font.variableAxes: ({ "wght": 400, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                                }
                            }

                            Rectangle {
                                id: hclose
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.rightMargin: 10
                                anchors.topMargin: 10
                                width: 26
                                height: 26
                                radius: 13
                                color: hcloseHover.hovered ? Theme.alpha(Theme.m3OnSurface, Theme.m3StateHover) : "transparent"
                                HoverHandler { id: hcloseHover; cursorShape: Qt.PointingHandCursor }
                                Text {
                                    anchors.centerIn: parent
                                    text: "close"
                                    color: Theme.m3OnSurfaceVariant
                                    font.family: Theme.m3FontIcon
                                    font.pixelSize: 15
                                    font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Notifications.dismiss(hrow.modelData)
                                }
                            }
                        }
                    }
                }
            }

            // ════════════════════════════════════════════════════════════════
            // WI-FI SUB-VIEW
            // ════════════════════════════════════════════════════════════════
            Column {
                id: wifiCol
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 8
                enabled: root.view === "wifi"
                opacity: root.view === "wifi" ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                transform: Translate {
                    x: root.view === "wifi" ? 0 : root.slideOffset
                    Behavior on x {
                        NumberAnimation {
                            duration: Theme.dur(Theme.m3DefaultSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: Theme.m3DefaultSpatialBezier
                        }
                    }
                }

                ListView {
                    width: parent.width
                    height: Math.min(contentHeight, 312)
                    clip: true
                    spacing: 3
                    model: Network.wifiNetworks
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Rectangle {
                        id: wrow
                        required property var modelData
                        required property int index

                        readonly property bool connected: Boolean(modelData.connected)
                        readonly property bool isFirst: index === 0
                        readonly property bool isLast: index === Network.wifiNetworks.length - 1

                        width: ListView.view.width
                        height: 44
                        color: connected
                            ? Theme.m3SecondaryContainer
                            : (wHover.hovered ? Theme.m3SurfaceContainerHighest : Theme.m3SurfaceContainerHigh)
                        topLeftRadius: connected ? 22 : (isFirst ? 20 : 4)
                        topRightRadius: connected ? 22 : (isFirst ? 20 : 4)
                        bottomLeftRadius: connected ? 22 : (isLast ? 20 : 4)
                        bottomRightRadius: connected ? 22 : (isLast ? 20 : 4)

                        Behavior on topLeftRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                        Behavior on topRightRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                        Behavior on bottomLeftRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                        Behavior on bottomRightRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                        Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                        HoverHandler { id: wHover; cursorShape: Qt.PointingHandCursor }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 12

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "wifi"
                                color: wrow.connected ? Theme.m3OnSecondaryContainer : Theme.m3OnSurfaceVariant
                                font.family: Theme.m3FontIcon
                                font.pixelSize: 18
                                font.variableAxes: ({ "FILL": wrow.connected ? 1 : 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                            }

                            Text {
                                width: Math.max(0, parent.width - sigLbl.implicitWidth - 46)
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: (wrow.modelData.name && wrow.modelData.name !== "") ? wrow.modelData.name : "Hidden network"
                                color: wrow.connected ? Theme.m3OnSecondaryContainer : Theme.m3OnSurface
                                font.family: Theme.m3FontSans
                                font.pixelSize: 13
                                font.variableAxes: ({ "wght": wrow.connected ? 600 : 500, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                            }

                            Text {
                                id: sigLbl
                                anchors.verticalCenter: parent.verticalCenter
                                text: wrow.connected
                                    ? `Connected · ${Math.round((wrow.modelData.signalStrength ?? 0) * 100)}%`
                                    : `${wrow.modelData.known ? "Saved · " : ""}${Math.round((wrow.modelData.signalStrength ?? 0) * 100)}%`
                                color: wrow.connected ? Theme.m3OnSecondaryContainer : Theme.m3OnSurfaceVariant
                                font.family: Theme.m3FontSans
                                font.pixelSize: 11
                                font.features: ({ "tnum": 1 })
                                font.variableAxes: ({ "wght": wrow.connected ? 600 : 400, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.wifiClicked(wrow.modelData)
                        }
                    }
                }

                // WPA/PSK Password Stadium Pill
                Rectangle {
                    visible: root.pskTarget !== null
                    width: parent.width
                    height: 46
                    radius: 23
                    color: Theme.m3SurfaceContainerHighest
                    border.width: 2
                    border.color: Theme.m3PrimaryTone

                    TextInput {
                        id: pskField
                        anchors.left: parent.left
                        anchors.right: pskGo.left
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: 16
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        color: Theme.m3OnSurface
                        font.family: Theme.m3FontSans
                        font.pixelSize: 13
                        clip: true
                        Keys.onEscapePressed: root.pskTarget = null
                        Keys.onReturnPressed: pskGoArea.doConnect()
                        Keys.onEnterPressed: pskGoArea.doConnect()

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: pskField.text === ""
                            text: root.pskTarget ? `Password for ${root.pskTarget.name}` : ""
                            color: Theme.m3OnSurfaceVariant
                            font.family: Theme.m3FontSans
                            font.pixelSize: 13
                        }
                    }

                    Rectangle {
                        id: pskGo
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.rightMargin: 6
                        width: 78
                        height: 34
                        radius: 17
                        color: Theme.m3PrimaryTone

                        Text {
                            anchors.centerIn: parent
                            text: "Connect"
                            color: Theme.m3OnPrimaryTone
                            font.family: Theme.m3FontSans
                            font.pixelSize: 12
                            font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                        }

                        MouseArea {
                            id: pskGoArea
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            function doConnect() {
                                if (root.pskTarget) root.pskTarget.connectWithPsk(pskField.text);
                                root.pskTarget = null;
                                pskField.text = "";
                            }
                            onClicked: doConnect()
                        }
                    }
                }

                Rectangle {
                    visible: Network.wifiNetworks.length === 0
                    width: parent.width
                    height: 48
                    radius: 20
                    color: Theme.m3SurfaceContainerLow

                    Text {
                        anchors.centerIn: parent
                        text: Network.wifiEnabled ? "Scanning for networks…" : "Wi-Fi is turned off"
                        color: Theme.m3OnSurfaceVariant
                        font.family: Theme.m3FontSans
                        font.pixelSize: 12
                    }
                }
            }

            // ════════════════════════════════════════════════════════════════
            // BLUETOOTH SUB-VIEW
            // ════════════════════════════════════════════════════════════════
            Column {
                id: btCol
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 3
                enabled: root.view === "bluetooth"
                opacity: root.view === "bluetooth" ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                transform: Translate {
                    x: root.view === "bluetooth" ? 0 : root.slideOffset
                    Behavior on x {
                        NumberAnimation {
                            duration: Theme.dur(Theme.m3DefaultSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: Theme.m3DefaultSpatialBezier
                        }
                    }
                }

                Repeater {
                    model: Bluetooth.pairedDevices
                    delegate: Rectangle {
                        id: brow
                        required property var modelData
                        required property int index

                        readonly property bool connected: Boolean(modelData.connected)
                        readonly property bool isFirst: index === 0
                        readonly property bool isLast: index === Bluetooth.pairedDevices.length - 1

                        width: btCol.width
                        height: 44
                        color: connected
                            ? Theme.m3SecondaryContainer
                            : (bHover.hovered ? Theme.m3SurfaceContainerHighest : Theme.m3SurfaceContainerHigh)
                        topLeftRadius: connected ? 22 : (isFirst ? 20 : 4)
                        topRightRadius: connected ? 22 : (isFirst ? 20 : 4)
                        bottomLeftRadius: connected ? 22 : (isLast ? 20 : 4)
                        bottomRightRadius: connected ? 22 : (isLast ? 20 : 4)

                        Behavior on topLeftRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                        Behavior on topRightRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                        Behavior on bottomLeftRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                        Behavior on bottomRightRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }

                        HoverHandler { id: bHover; cursorShape: Qt.PointingHandCursor }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 12

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: brow.connected ? "bluetooth_connected" : "bluetooth"
                                color: brow.connected ? Theme.m3OnSecondaryContainer : Theme.m3OnSurfaceVariant
                                font.family: Theme.m3FontIcon
                                font.pixelSize: 18
                                font.variableAxes: ({ "FILL": brow.connected ? 1 : 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                            }

                            Text {
                                width: Math.max(0, parent.width - bstate.implicitWidth - 46)
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: brow.modelData.deviceName || brow.modelData.name || brow.modelData.address
                                color: brow.connected ? Theme.m3OnSecondaryContainer : Theme.m3OnSurface
                                font.family: Theme.m3FontSans
                                font.pixelSize: 13
                                font.variableAxes: ({ "wght": brow.connected ? 600 : 500, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                            }

                            Text {
                                id: bstate
                                anchors.verticalCenter: parent.verticalCenter
                                text: brow.connected ? "Connected" : "Connect"
                                color: brow.connected ? Theme.m3OnSecondaryContainer : Theme.m3Primary
                                font.family: Theme.m3FontSans
                                font.pixelSize: 11
                                font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: brow.connected ? brow.modelData.disconnect() : brow.modelData.connect()
                        }
                    }
                }

                Rectangle {
                    visible: Bluetooth.pairedDevices.length === 0
                    width: parent.width
                    height: 48
                    radius: 20
                    color: Theme.m3SurfaceContainerLow

                    Text {
                        anchors.centerIn: parent
                        text: Bluetooth.enabled ? "No paired Bluetooth devices" : "Bluetooth is turned off"
                        color: Theme.m3OnSurfaceVariant
                        font.family: Theme.m3FontSans
                        font.pixelSize: 12
                    }
                }
            }

            // ════════════════════════════════════════════════════════════════
            // AUDIO SUB-VIEW
            // ════════════════════════════════════════════════════════════════
            Column {
                id: audioCol
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 10
                enabled: root.view === "audio"
                opacity: root.view === "audio" ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                transform: Translate {
                    x: root.view === "audio" ? 0 : root.slideOffset
                    Behavior on x {
                        NumberAnimation {
                            duration: Theme.dur(Theme.m3DefaultSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: Theme.m3DefaultSpatialBezier
                        }
                    }
                }

                Text {
                    text: "Output Devices"
                    color: Theme.m3Primary
                    font.family: Theme.m3FontSans
                    font.pixelSize: 12
                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                }

                Column {
                    width: parent.width
                    spacing: 3

                    Repeater {
                        model: Audio.sinks
                        delegate: Rectangle {
                            id: orow
                            required property var modelData
                            required property int index

                            readonly property bool current: modelData === Audio.sink
                            readonly property bool isFirst: index === 0
                            readonly property bool isLast: index === Audio.sinks.length - 1

                            width: parent.width
                            height: 42
                            color: current
                                ? Theme.m3SecondaryContainer
                                : (oHover.hovered ? Theme.m3SurfaceContainerHighest : Theme.m3SurfaceContainerHigh)
                            topLeftRadius: current ? 21 : (isFirst ? 20 : 4)
                            topRightRadius: current ? 21 : (isFirst ? 20 : 4)
                            bottomLeftRadius: current ? 21 : (isLast ? 20 : 4)
                            bottomRightRadius: current ? 21 : (isLast ? 20 : 4)

                            Behavior on topLeftRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                            Behavior on topRightRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                            Behavior on bottomLeftRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                            Behavior on bottomRightRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }

                            HoverHandler { id: oHover; cursorShape: Qt.PointingHandCursor }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14
                                spacing: 10

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: orow.current ? "volume_up" : "speaker"
                                    color: orow.current ? Theme.m3OnSecondaryContainer : Theme.m3OnSurfaceVariant
                                    font.family: Theme.m3FontIcon
                                    font.pixelSize: 18
                                    font.variableAxes: ({ "FILL": orow.current ? 1 : 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                                }

                                Text {
                                    width: Math.max(0, parent.width - 54)
                                    anchors.verticalCenter: parent.verticalCenter
                                    elide: Text.ElideRight
                                    text: Audio.nodeLabel(orow.modelData)
                                    color: orow.current ? Theme.m3OnSecondaryContainer : Theme.m3OnSurface
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 13
                                    font.variableAxes: ({ "wght": orow.current ? 600 : 500, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                                }

                                Text {
                                    visible: orow.current
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "check"
                                    color: Theme.m3OnSecondaryContainer
                                    font.family: Theme.m3FontIcon
                                    font.pixelSize: 17
                                    font.variableAxes: ({ "FILL": 1, "wght": 700, "GRAD": 0, "opsz": 20 })
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Audio.setSink(orow.modelData)
                            }
                        }
                    }
                }

                CcSlider {
                    width: parent.width
                    icon: "volume"
                    muted: Audio.muted
                    from: 0
                    to: 1
                    value: Audio.volume
                    onMoved: val => Audio.setVolume(val)
                    onIconClicked: Audio.toggleMute()
                }

                Text {
                    text: "Input Devices"
                    color: Theme.m3Primary
                    font.family: Theme.m3FontSans
                    font.pixelSize: 12
                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                }

                Column {
                    width: parent.width
                    spacing: 3

                    Repeater {
                        model: Audio.sources
                        delegate: Rectangle {
                            id: irow
                            required property var modelData
                            required property int index

                            readonly property bool current: modelData === Audio.source
                            readonly property bool isFirst: index === 0
                            readonly property bool isLast: index === Audio.sources.length - 1

                            width: parent.width
                            height: 42
                            color: current
                                ? Theme.m3SecondaryContainer
                                : (iHover.hovered ? Theme.m3SurfaceContainerHighest : Theme.m3SurfaceContainerHigh)
                            topLeftRadius: current ? 21 : (isFirst ? 20 : 4)
                            topRightRadius: current ? 21 : (isFirst ? 20 : 4)
                            bottomLeftRadius: current ? 21 : (isLast ? 20 : 4)
                            bottomRightRadius: current ? 21 : (isLast ? 20 : 4)

                            HoverHandler { id: iHover; cursorShape: Qt.PointingHandCursor }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14
                                spacing: 10

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "mic"
                                    color: irow.current ? Theme.m3OnSecondaryContainer : Theme.m3OnSurfaceVariant
                                    font.family: Theme.m3FontIcon
                                    font.pixelSize: 18
                                    font.variableAxes: ({ "FILL": irow.current ? 1 : 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                                }

                                Text {
                                    width: Math.max(0, parent.width - 54)
                                    anchors.verticalCenter: parent.verticalCenter
                                    elide: Text.ElideRight
                                    text: Audio.nodeLabel(irow.modelData)
                                    color: irow.current ? Theme.m3OnSecondaryContainer : Theme.m3OnSurface
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 13
                                    font.variableAxes: ({ "wght": irow.current ? 600 : 500, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                                }

                                Text {
                                    visible: irow.current
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "check"
                                    color: Theme.m3OnSecondaryContainer
                                    font.family: Theme.m3FontIcon
                                    font.pixelSize: 17
                                    font.variableAxes: ({ "FILL": 1, "wght": 700, "GRAD": 0, "opsz": 20 })
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Audio.setSource(irow.modelData)
                            }
                        }
                    }
                }

                CcSlider {
                    width: parent.width
                    icon: "mic"
                    from: 0
                    to: 1
                    value: Audio.sourceVolume
                    onMoved: val => Audio.setSourceVolume(val)
                }
            }

            // ════════════════════════════════════════════════════════════════
            // DISPLAY SUB-VIEW (AOC & HP Scale Chips)
            // ════════════════════════════════════════════════════════════════
            Column {
                id: displayCol
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 10
                enabled: root.view === "display"
                opacity: root.view === "display" ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                transform: Translate {
                    x: root.view === "display" ? 0 : root.slideOffset
                    Behavior on x {
                        NumberAnimation {
                            duration: Theme.dur(Theme.m3DefaultSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: Theme.m3DefaultSpatialBezier
                        }
                    }
                }

                Repeater {
                    model: Display.monitors
                    delegate: Rectangle {
                        id: monCard
                        required property var modelData
                        readonly property var mon: modelData

                        width: displayCol.width
                        height: monInner.implicitHeight + 28
                        radius: 22
                        color: Theme.m3SurfaceContainerLow

                        Column {
                            id: monInner
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 14
                            spacing: 10

                            Row {
                                spacing: 8

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "desktop_windows"
                                    color: Theme.m3Primary
                                    font.family: Theme.m3FontIcon
                                    font.pixelSize: 18
                                    font.variableAxes: ({ "FILL": monCard.mon.focused ? 1 : 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: `${monCard.mon.name}  ·  ${monCard.mon.width}×${monCard.mon.height}`
                                    color: Theme.m3OnSurface
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 13
                                    font.features: ({ "tnum": 1 })
                                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                                }

                                Rectangle {
                                    visible: Boolean(monCard.mon.focused)
                                    anchors.verticalCenter: parent.verticalCenter
                                    height: 20
                                    width: focTxt.implicitWidth + 14
                                    radius: 10
                                    color: Theme.m3SecondaryContainer

                                    Text {
                                        id: focTxt
                                        anchors.centerIn: parent
                                        text: "Focused"
                                        color: Theme.m3OnSecondaryContainer
                                        font.family: Theme.m3FontSans
                                        font.pixelSize: 10
                                        font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                                    }
                                }
                            }

                            Flow {
                                width: parent.width
                                spacing: 8

                                Repeater {
                                    model: Display.scaleOptions
                                    delegate: Rectangle {
                                        id: chip
                                        required property var modelData
                                        readonly property bool current: Math.abs(modelData - monCard.mon.scale) < 0.01

                                        width: chipText.implicitWidth + 28
                                        height: 38
                                        radius: chipMa.pressed ? 10 : (current ? 19 : 12)
                                        color: current
                                            ? Theme.m3PrimaryTone
                                            : (chipHover.hovered ? Theme.m3SurfaceContainerHighest : Theme.m3SurfaceContainerHigh)
                                        opacity: Display.busy ? 0.5 : 1.0

                                        Behavior on radius {
                                            NumberAnimation {
                                                duration: Theme.dur(Theme.m3FastSpatialMs)
                                                easing.type: Easing.Bezier
                                                easing.bezierCurve: Theme.m3FastSpatialBezier
                                            }
                                        }
                                        Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                                        HoverHandler { id: chipHover; cursorShape: Qt.PointingHandCursor }

                                        Text {
                                            id: chipText
                                            anchors.centerIn: parent
                                            text: `${Display.fmtScale(chip.modelData)}×`
                                            color: chip.current ? Theme.m3OnPrimaryTone : Theme.m3OnSurface
                                            font.family: Theme.m3FontSans
                                            font.pixelSize: 13
                                            font.features: ({ "tnum": 1 })
                                            font.variableAxes: ({ "wght": chip.current ? 600 : 500, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                                        }

                                        MouseArea {
                                            id: chipMa
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            enabled: !Display.busy && !chip.current
                                            onClicked: Display.setScale(monCard.mon.name, chip.modelData)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
