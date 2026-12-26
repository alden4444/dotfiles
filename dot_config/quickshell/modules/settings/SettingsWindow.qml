import QtQuick
import Quickshell
import "../../theme"
import "../../config"
import "../../components"

// Material 3 Expressive Floating Settings Window.
// Two-pane layout matching Nautilus / Quick Settings M3X dark-theme tokens:
//   - Left tonal navigation rail (m3SurfaceContainerLowest) with stadium search pill & morphing category pills
//   - Right detail pane (m3Surface) with hero category header, 22px m3SurfaceContainerLow grouped cards,
//     M3X split-track Sliders, and M3X morphing Toggles.
// Keeps the exact 5 existing inline component names (SliderRow, ToggleRow, LinkRow, TextRow, SectionLabel)
// so Quickshell hot-reloads in place without restarting the live daemon.
FloatingWindow {
    id: win

    implicitWidth: 880
    implicitHeight: 600
    minimumSize: Qt.size(720, 480)
    color: Theme.m3Surface
    title: "Settings"

    visible: GlobalState.settingsOpen

    property int currentIndex: 0
    property string filter: ""

    readonly property var cats: [
        { key: "bar",        label: "Bar & Island",   glyph: "web_asset",      desc: "Shape and size of the island, the notch, and the Game Mode bar." },
        { key: "media",      label: "Media",          glyph: "music_note",     desc: "The now-playing card inside the expanded island." },
        { key: "clock",      label: "Clock & Date",   glyph: "schedule",       desc: "Time format and the date dial under the clock." },
        { key: "appearance", label: "Appearance",     glyph: "palette",        desc: "Theme, wallpaper, fonts, corners, and surface depth." },
        { key: "motion",     label: "Motion",         glyph: "animation",      desc: "How fast the shell animates, or whether it animates at all." },
        { key: "launcher",   label: "Launcher",       glyph: "search",         desc: "Size of the app launcher and its result rows." },
        { key: "notif",      label: "Notifications",  glyph: "notifications",  desc: "How long popups stay up and how much they show." },
        { key: "cc",         label: "Quick Settings", glyph: "tune",           desc: "Grid columns, sections, sizing, and the tiles inside." },
        { key: "lock",       label: "Lock Screen",    glyph: "lock",           desc: "Lock screen presentation and password input behaviour." },
        { key: "system",     label: "System",         glyph: "settings",       desc: "Key steps, thresholds, and hardware polling." }
    ]
    readonly property var cat: cats[currentIndex]

    // ── Reusable M3X Grouped Row Primitives (existing names preserved for hot-reload) ──

    component SliderRow: Item {
        id: sr
        property string label: ""
        property string unit: ""
        property real from: 0
        property real to: 1
        property real value: 0
        property bool first: false
        signal moved(real v)
        width: parent ? parent.width : 0
        implicitHeight: 74

        Rectangle {
            visible: !sr.first
            anchors { top: parent.top; left: parent.left; right: parent.right; leftMargin: 16; rightMargin: 16 }
            height: 1
            color: Theme.alpha(Theme.m3OutlineVariant, 0.30)
        }

        Text {
            id: srLabel
            anchors { left: parent.left; leftMargin: 16; top: parent.top; topMargin: 13 }
            text: sr.label
            color: Theme.m3OnSurface
            font.family: Theme.m3FontSans
            font.pixelSize: 13
            font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
        }

        Rectangle {
            anchors { right: parent.right; rightMargin: 16; verticalCenter: srLabel.verticalCenter }
            height: 22
            width: srValTxt.implicitWidth + 14
            radius: 11
            color: Theme.m3SurfaceContainerHigh

            Text {
                id: srValTxt
                anchors.centerIn: parent
                text: Math.round(sr.value) + (sr.unit ? " " + sr.unit : "")
                color: Theme.m3OnSurfaceVariant
                font.family: Theme.m3FontSans
                font.pixelSize: 11
                font.features: ({ "tnum": 1 })
                font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
            }
        }

        Slider {
            anchors { left: parent.left; right: parent.right; leftMargin: 16; rightMargin: 16; top: srLabel.bottom; topMargin: 8 }
            from: sr.from
            to: sr.to
            value: sr.value
            onMoved: val => sr.moved(val)
        }
    }

    component ToggleRow: Item {
        id: tr
        property string label: ""
        property bool first: false
        property bool checked: false
        signal toggled(bool v)
        width: parent ? parent.width : 0
        implicitHeight: 52

        Rectangle {
            visible: !tr.first
            anchors { top: parent.top; left: parent.left; right: parent.right; leftMargin: 16; rightMargin: 16 }
            height: 1
            color: Theme.alpha(Theme.m3OutlineVariant, 0.30)
        }

        Text {
            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
            text: tr.label
            color: Theme.m3OnSurface
            font.family: Theme.m3FontSans
            font.pixelSize: 13
            font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
        }

        Toggle {
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            checked: tr.checked
            onToggled: v => tr.toggled(v)
        }
    }

    component LinkRow: Item {
        id: lr
        property string label: ""
        property string value: ""
        property bool first: false
        signal activated()
        width: parent ? parent.width : 0
        implicitHeight: 52

        Rectangle {
            anchors.fill: parent
            anchors.margins: 4
            radius: 16
            color: lrMa.containsMouse ? Theme.m3SurfaceContainerHigh : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }

        Rectangle {
            visible: !lr.first
            anchors { top: parent.top; left: parent.left; right: parent.right; leftMargin: 16; rightMargin: 16 }
            height: 1
            color: Theme.alpha(Theme.m3OutlineVariant, 0.30)
        }

        Text {
            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
            text: lr.label
            color: Theme.m3OnSurface
            font.family: Theme.m3FontSans
            font.pixelSize: 13
            font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
        }

        Row {
            anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            spacing: 6

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: lr.value
                color: Theme.m3OnSurfaceVariant
                font.family: Theme.m3FontSans
                font.pixelSize: 12
                font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "chevron_right"
                color: Theme.m3OnSurfaceVariant
                font.family: Theme.m3FontIcon
                font.pixelSize: 18
                font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
            }
        }

        MouseArea {
            id: lrMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: lr.activated()
        }
    }

    component TextRow: Item {
        id: txr
        property string label: ""
        property string value: ""
        property bool first: false
        signal committed(string t)
        width: parent ? parent.width : 0
        implicitHeight: 54

        Rectangle {
            visible: !txr.first
            anchors { top: parent.top; left: parent.left; right: parent.right; leftMargin: 16; rightMargin: 16 }
            height: 1
            color: Theme.alpha(Theme.m3OutlineVariant, 0.30)
        }

        Text {
            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
            text: txr.label
            color: Theme.m3OnSurface
            font.family: Theme.m3FontSans
            font.pixelSize: 13
            font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
        }

        Rectangle {
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            width: Math.min(250, parent.width * 0.5)
            height: 34
            radius: 17
            color: Theme.m3SurfaceContainerHigh
            border.width: tf.activeFocus ? 2 : 1
            border.color: tf.activeFocus ? Theme.m3PrimaryTone : Theme.alpha(Theme.m3OutlineVariant, 0.35)
            Behavior on border.color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

            TextInput {
                id: tf
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                color: Theme.m3OnSurface
                selectionColor: Theme.alpha(Theme.m3PrimaryTone, 0.35)
                font.family: Theme.m3FontSans
                font.pixelSize: 13
                text: txr.value
                onAccepted: { txr.committed(text); win.dropFocus(); }
                onActiveFocusChanged: if (!activeFocus && text !== txr.value) txr.committed(text)
                Keys.onEscapePressed: { text = Qt.binding(() => txr.value); win.dropFocus(); }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                hoverEnabled: true
                cursorShape: Qt.IBeamCursor
            }
        }
    }

    component SectionLabel: Text {
        color: Theme.m3PrimaryTone
        font.family: Theme.m3FontSans
        font.pixelSize: 12
        font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
        leftPadding: 6
        topPadding: 4
    }

    Item { id: focusSink }
    function dropFocus() { focusSink.forceActiveFocus(); }

    Row {
        anchors.fill: parent

        TapHandler {
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: win.dropFocus()
        }

        // ───────────────────────── M3X Tonal Navigation Sidebar ─────────────────────────
        Rectangle {
            id: sidebar
            width: 248
            height: parent.height
            color: Theme.m3SurfaceContainerLowest

            // Crisp 1px tonal hairline separating sidebar from content pane
            Rectangle {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 1
                color: Theme.alpha(Theme.m3OutlineVariant, 0.32)
            }

            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                // M3X Stadium Search Pill
                Rectangle {
                    id: searchRow
                    width: parent.width
                    height: 38
                    radius: 19
                    color: Theme.m3SurfaceContainerHigh
                    border.width: searchField.activeFocus ? 2 : 1
                    border.color: searchField.activeFocus
                        ? Theme.m3PrimaryTone
                        : Theme.alpha(Theme.m3OutlineVariant, 0.35)
                    Behavior on border.color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.NoButton
                        hoverEnabled: true
                        cursorShape: Qt.IBeamCursor
                    }

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "search"
                            color: searchField.activeFocus ? Theme.m3PrimaryTone : Theme.m3OnSurfaceVariant
                            font.family: Theme.m3FontIcon
                            font.pixelSize: 17
                            font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                        }

                        TextInput {
                            id: searchField
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 28
                            color: Theme.m3OnSurface
                            selectionColor: Theme.alpha(Theme.m3PrimaryTone, 0.35)
                            font.family: Theme.m3FontSans
                            font.pixelSize: 13
                            clip: true
                            onTextChanged: win.filter = text

                            Text {
                                anchors.fill: parent
                                verticalAlignment: Text.AlignVCenter
                                visible: searchField.text === ""
                                text: "Search settings"
                                color: Theme.m3OnSurfaceVariant
                                font: searchField.font
                            }
                        }
                    }
                }

                // Morphing M3X Navigation Pills
                Column {
                    width: parent.width
                    spacing: 4

                    Repeater {
                        model: win.cats
                        delegate: Rectangle {
                            id: catDel
                            required property var modelData
                            required property int index
                            readonly property bool selected: win.currentIndex === index
                            visible: win.filter === "" || modelData.label.toLowerCase().includes(win.filter.toLowerCase())
                            width: parent.width
                            height: 44
                            radius: catMa.pressed ? 12 : (catDel.selected ? 22 : 14)
                            color: catDel.selected
                                ? Theme.m3SecondaryContainer
                                : (catMa.containsMouse ? Theme.m3SurfaceContainer : "transparent")

                            Behavior on radius {
                                NumberAnimation {
                                    duration: Theme.dur(Theme.m3FastSpatialMs)
                                    easing.type: Easing.Bezier
                                    easing.bezierCurve: Theme.m3FastSpatialBezier
                                }
                            }
                            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                            Row {
                                anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                                spacing: 10

                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 30
                                    height: 30
                                    radius: catDel.selected ? 15 : 10
                                    color: catDel.selected ? Theme.m3PrimaryTone : Theme.m3SurfaceContainerHigh

                                    Behavior on radius {
                                        NumberAnimation {
                                            duration: Theme.dur(Theme.m3FastSpatialMs)
                                            easing.type: Easing.Bezier
                                            easing.bezierCurve: Theme.m3FastSpatialBezier
                                        }
                                    }
                                    Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                                    Text {
                                        anchors.centerIn: parent
                                        text: catDel.modelData.glyph
                                        font.family: Theme.m3FontIcon
                                        font.pixelSize: 17
                                        font.variableAxes: ({
                                            "FILL": catDel.selected ? 1 : 0,
                                            "wght": catDel.selected ? 600 : 400,
                                            "GRAD": 0,
                                            "opsz": 20
                                        })
                                        color: catDel.selected ? Theme.m3OnPrimaryTone : Theme.m3OnSurfaceVariant
                                    }
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: catDel.modelData.label
                                    color: catDel.selected ? Theme.m3OnSecondaryContainer : Theme.m3OnSurface
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 13
                                    font.variableAxes: ({
                                        "wght": catDel.selected ? 600 : 500,
                                        "GRAD": Theme.m3OpticalGrad,
                                        "ROND": 100
                                    })
                                }
                            }

                            MouseArea {
                                id: catMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: win.currentIndex = index
                            }
                        }
                    }
                }
            }
        }

        // ───────────────────────── Detail Pane ─────────────────────────
        Item {
            id: detail
            width: parent.width - sidebar.width
            height: parent.height

            readonly property int pad: 22

            // Morphing Back / Forward Circle Buttons
            Row {
                id: navRow
                anchors { top: parent.top; left: parent.left; topMargin: 12; leftMargin: 22 }
                height: 34
                spacing: 6

                Rectangle {
                    width: 34
                    height: 34
                    radius: backMa.pressed ? 10 : 17
                    opacity: win.currentIndex > 0 ? 1.0 : 0.38
                    color: Theme.m3SurfaceContainerHigh
                    scale: backMa.pressed ? 0.92 : 1.0

                    Behavior on radius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                    Behavior on scale { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }

                    Text {
                        anchors.centerIn: parent
                        text: "chevron_left"
                        color: Theme.m3OnSurfaceVariant
                        font.family: Theme.m3FontIcon
                        font.pixelSize: 19
                        font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                    }
                    MouseArea {
                        id: backMa
                        anchors.fill: parent
                        enabled: win.currentIndex > 0
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.currentIndex--
                    }
                }

                Rectangle {
                    width: 34
                    height: 34
                    radius: fwdMa.pressed ? 10 : 17
                    opacity: win.currentIndex < win.cats.length - 1 ? 1.0 : 0.38
                    color: Theme.m3SurfaceContainerHigh
                    scale: fwdMa.pressed ? 0.92 : 1.0

                    Behavior on radius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                    Behavior on scale { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }

                    Text {
                        anchors.centerIn: parent
                        text: "chevron_right"
                        color: Theme.m3OnSurfaceVariant
                        font.family: Theme.m3FontIcon
                        font.pixelSize: 19
                        font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                    }
                    MouseArea {
                        id: fwdMa
                        anchors.fill: parent
                        enabled: win.currentIndex < win.cats.length - 1
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.currentIndex++
                    }
                }
            }

            Flickable {
                id: flick
                anchors { top: navRow.bottom; topMargin: 10; left: parent.left; right: parent.right; bottom: parent.bottom }
                contentWidth: width
                contentHeight: contentCol.implicitHeight + detail.pad * 2
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                interactive: false

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: ev => {
                        const dy = ev.angleDelta.y !== 0 ? ev.angleDelta.y : ev.pixelDelta.y;
                        if (dy === 0) return;
                        const maxY = Math.max(0, flick.contentHeight - flick.height);
                        flick.contentY = Math.max(0, Math.min(maxY, flick.contentY - dy));
                    }
                }

                onContentHeightChanged: contentY = Math.max(0, Math.min(contentY, Math.max(0, contentHeight - height)))
                onHeightChanged: contentY = Math.max(0, Math.min(contentY, Math.max(0, contentHeight - height)))

                Column {
                    id: contentCol
                    x: detail.pad
                    y: 4
                    width: flick.width - detail.pad * 2
                    spacing: 12

                    // ── Category Hero Header Card ──
                    Rectangle {
                        width: parent.width
                        radius: 24
                        color: Theme.m3SurfaceContainerLow
                        implicitHeight: headerRow.implicitHeight + 36

                        Row {
                            id: headerRow
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 20
                            anchors.rightMargin: 20
                            spacing: 16

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 54
                                height: 54
                                radius: 18
                                color: Theme.m3PrimaryContainer

                                Text {
                                    anchors.centerIn: parent
                                    text: win.cat.glyph
                                    color: Theme.m3OnPrimaryContainer
                                    font.family: Theme.m3FontIcon
                                    font.pixelSize: 28
                                    font.variableAxes: ({ "FILL": 1, "wght": 500, "GRAD": 0, "opsz": 24 })
                                }
                            }

                            Column {
                                width: Math.max(0, parent.width - 70)
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 3

                                Text {
                                    width: parent.width
                                    text: win.cat.label
                                    color: Theme.m3OnSurface
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 19
                                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                                }

                                Text {
                                    width: parent.width
                                    wrapMode: Text.WordWrap
                                    text: win.cat.desc
                                    color: Theme.m3OnSurfaceVariant
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 12
                                    font.variableAxes: ({ "wght": 400, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                                }
                            }
                        }
                    }

                    // ── BAR & ISLAND ──
                    Column {
                        visible: win.cat.key === "bar"
                        width: parent.width
                        spacing: 12

                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: barShapeCol.implicitHeight
                            Column {
                                id: barShapeCol
                                width: parent.width
                                ToggleRow { first: true; label: "Notch mode"; checked: Config.notchMode; onToggled: v => Config.notchMode = v }
                                SliderRow { visible: Config.notchMode; label: "Notch flare"; unit: "px"; from: 0; to: 24; value: Config.notchFlare; onMoved: v => Config.notchFlare = Math.round(v) }
                                SliderRow { label: "Bar height"; unit: "px"; from: 24; to: 64; value: Config.barHeight; onMoved: v => Config.barHeight = Math.round(v) }
                                SliderRow { label: "Collapsed width"; unit: "px"; from: 90; to: 400; value: Config.islandCollapsedWidth; onMoved: v => Config.islandCollapsedWidth = Math.round(v) }
                                SliderRow { label: "Expanded height"; unit: "px"; from: 80; to: 200; value: Config.islandExpandedHeight; onMoved: v => Config.islandExpandedHeight = Math.round(v) }
                                SliderRow { label: "Minimum expanded width"; unit: "px"; from: 360; to: 1200; value: Config.islandMinWidth; onMoved: v => Config.islandMinWidth = Math.round(v) }
                                SliderRow { label: "Gap from screen edge"; unit: "px"; from: 0; to: 32; value: Config.islandGap; onMoved: v => Config.islandGap = Math.round(v) }
                                SliderRow { label: "Inner padding"; unit: "px"; from: 0; to: 16; value: Config.islandPadding; onMoved: v => Config.islandPadding = Math.round(v) }
                                SliderRow { label: "Corner radius"; unit: "px"; from: 0; to: 40; value: Config.islandRadius; onMoved: v => Config.islandRadius = Math.round(v) }
                                SliderRow { label: "Corner radius (expanded)"; unit: "px"; from: 0; to: 48; value: Config.islandRadiusOpen; onMoved: v => Config.islandRadiusOpen = Math.round(v) }
                            }
                        }

                        SectionLabel { text: "Game Mode" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: gameCol.implicitHeight
                            Column {
                                id: gameCol
                                width: parent.width
                                SliderRow { first: true; label: "Bar height"; unit: "px"; from: 28; to: 72; value: Config.gameBarHeight; onMoved: v => Config.gameBarHeight = Math.round(v) }
                                SliderRow { label: "Cluster gap"; unit: "px"; from: 40; to: 400; value: Config.gameClusterGap; onMoved: v => Config.gameClusterGap = Math.round(v) }
                            }
                        }

                        SectionLabel { text: "Panel Widths" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: panelCol.implicitHeight
                            Column {
                                id: panelCol
                                width: parent.width
                                SliderRow { first: true; label: "Launcher"; unit: "px"; from: 380; to: 1000; value: Config.launcherWidth; onMoved: v => Config.launcherWidth = Math.round(v) }
                                SliderRow { label: "Calendar"; unit: "px"; from: 260; to: 560; value: Config.calendarWidth; onMoved: v => Config.calendarWidth = Math.round(v) }
                                SliderRow { label: "Wallpaper picker"; unit: "px"; from: 600; to: 1600; value: Config.wallpaperPickerWidth; onMoved: v => Config.wallpaperPickerWidth = Math.round(v) }
                                SliderRow { label: "Notification"; unit: "px"; from: 320; to: 800; value: Config.notificationWidth; onMoved: v => Config.notificationWidth = Math.round(v) }
                                SliderRow { label: "Volume / brightness OSD"; unit: "px"; from: 200; to: 520; value: Config.osdWidth; onMoved: v => Config.osdWidth = Math.round(v) }
                            }
                        }

                        SectionLabel { text: "Window Manager" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: wmCol.implicitHeight
                            Column {
                                id: wmCol
                                width: parent.width
                                SliderRow { first: true; label: "Hyprland gaps_out"; unit: "px"; from: 0; to: 40; value: Config.hyprGapsOut; onMoved: v => Config.hyprGapsOut = Math.round(v) }
                            }
                        }
                    }

                    // ── MEDIA ──
                    Column {
                        visible: win.cat.key === "media"
                        width: parent.width
                        spacing: 12

                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: mediaCol.implicitHeight
                            Column {
                                id: mediaCol
                                width: parent.width
                                SliderRow { first: true; label: "Song name width"; unit: "px"; from: 60; to: 300; value: Config.mediaTitleWidth; onMoved: v => Config.mediaTitleWidth = Math.round(v) }
                                SliderRow { label: "Album art size"; unit: "px"; from: 40; to: 140; value: Config.mediaArtSize; onMoved: v => Config.mediaArtSize = Math.round(v) }
                            }
                        }

                        SectionLabel { text: "What to Show" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: mediaShowCol.implicitHeight
                            Column {
                                id: mediaShowCol
                                width: parent.width
                                ToggleRow { first: true; label: "Album line"; checked: Config.mediaShowAlbum; onToggled: v => Config.mediaShowAlbum = v }
                                ToggleRow { label: "Artist line"; checked: Config.mediaShowArtist; onToggled: v => Config.mediaShowArtist = v }
                                ToggleRow { label: "Transport buttons"; checked: Config.mediaShowTransport; onToggled: v => Config.mediaShowTransport = v }
                                ToggleRow { label: "Scroll to change track"; checked: Config.mediaScrollSwitch; onToggled: v => Config.mediaScrollSwitch = v }
                            }
                        }
                    }

                    // ── CLOCK & DATE ──
                    Column {
                        visible: win.cat.key === "clock"
                        width: parent.width
                        spacing: 12

                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: clockCol.implicitHeight
                            Column {
                                id: clockCol
                                width: parent.width
                                ToggleRow { first: true; label: "24-hour time"; checked: Config.clock24h; onToggled: v => Config.clock24h = v }
                                ToggleRow { label: "Show seconds"; checked: Config.clockSeconds; onToggled: v => Config.clockSeconds = v }
                                ToggleRow { label: "Music bars beside the clock"; checked: Config.clockViz; onToggled: v => Config.clockViz = v }
                            }
                        }

                        SectionLabel { text: "Date Dial" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: knobCol.implicitHeight
                            Column {
                                id: knobCol
                                width: parent.width
                                ToggleRow { first: true; label: "Show the date dial"; checked: Config.dateKnobShow; onToggled: v => Config.dateKnobShow = v }
                                SliderRow { visible: Config.dateKnobShow; label: "Days on the dial"; from: 3; to: 15; value: Config.dateKnobDays; onMoved: v => Config.dateKnobDays = Math.max(3, Math.round(v) | 1) }
                                SliderRow { visible: Config.dateKnobShow; label: "Angle between days"; unit: "°"; from: 8; to: 40; value: Config.dateKnobAngle; onMoved: v => Config.dateKnobAngle = Math.round(v) }
                                SliderRow { visible: Config.dateKnobShow; label: "Dial radius"; unit: "px"; from: 40; to: 200; value: Config.dateKnobRadius; onMoved: v => Config.dateKnobRadius = Math.round(v) }
                            }
                        }

                        SectionLabel { text: "Calendar" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: calCol.implicitHeight
                            Column {
                                id: calCol
                                width: parent.width
                                SliderRow { first: true; label: "Week starts on"; from: 0; to: 6; value: Config.weekStartsOn; onMoved: v => Config.weekStartsOn = Math.round(v) }
                                SliderRow { label: "Day cell height"; unit: "px"; from: 22; to: 48; value: Config.calendarCellHeight; onMoved: v => Config.calendarCellHeight = Math.round(v) }
                                ToggleRow { label: "Show neighbouring months"; checked: Config.calendarShowAdjacent; onToggled: v => Config.calendarShowAdjacent = v }
                            }
                        }
                    }

                    // ── APPEARANCE ──
                    Column {
                        visible: win.cat.key === "appearance"
                        width: parent.width
                        spacing: 12

                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: appCol.implicitHeight
                            Column {
                                id: appCol
                                width: parent.width
                                LinkRow { first: true; label: "Theme"; value: Config.theme; onActivated: { GlobalState.settingsOpen = false; GlobalState.themeSwitcherOpen = true; } }
                                LinkRow { label: "Wallpaper"; value: "Choose…"; onActivated: { GlobalState.settingsOpen = false; GlobalState.wallpaperPickerOpen = true; } }
                            }
                        }

                        SectionLabel { text: "Typography" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: typeCol.implicitHeight
                            Column {
                                id: typeCol
                                width: parent.width
                                SliderRow { first: true; label: "Font size"; unit: "px"; from: 10; to: 22; value: Config.fontSize; onMoved: v => Config.fontSize = Math.round(v) }
                                TextRow { label: "Body font"; value: Config.fontBody; onCommitted: t => Config.fontBody = t }
                                TextRow { label: "Display font"; value: Config.fontDisplay; onCommitted: t => Config.fontDisplay = t }
                            }
                        }

                        SectionLabel { text: "Shape & Depth" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: shapeCol.implicitHeight
                            Column {
                                id: shapeCol
                                width: parent.width
                                SliderRow { first: true; label: "Spacing unit"; unit: "px"; from: 2; to: 6; value: Config.spacingUnit; onMoved: v => Config.spacingUnit = Math.round(v) }
                                SliderRow { label: "Small radius"; unit: "px"; from: 0; to: 24; value: Config.radiusSmall; onMoved: v => Config.radiusSmall = Math.round(v) }
                                SliderRow { label: "Medium radius"; unit: "px"; from: 0; to: 28; value: Config.radiusMedium; onMoved: v => Config.radiusMedium = Math.round(v) }
                                SliderRow { label: "Large radius"; unit: "px"; from: 0; to: 32; value: Config.radiusLarge; onMoved: v => Config.radiusLarge = Math.round(v) }
                                ToggleRow { label: "Screen corners"; checked: Config.screenCorners; onToggled: v => Config.screenCorners = v }
                                SliderRow { label: "Screen corner radius"; unit: "px"; from: 0; to: 40; value: Config.screenCornerRadius; onMoved: v => Config.screenCornerRadius = Math.round(v) }
                                SliderRow { label: "Icon size"; unit: "px"; from: 12; to: 28; value: Config.iconSize; onMoved: v => Config.iconSize = Math.round(v) }
                                SliderRow { label: "Icon stroke"; unit: "×10"; from: 10; to: 34; value: Config.iconStroke; onMoved: v => Config.iconStroke = Math.round(v) }
                            }
                        }

                        SectionLabel { text: "Surfaces & Ink" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: surfCol.implicitHeight
                            Column {
                                id: surfCol
                                width: parent.width
                                SliderRow { first: true; label: "Surface lift"; unit: "%"; from: 0; to: 20; value: Config.surfaceTint; onMoved: v => Config.surfaceTint = Math.round(v) }
                                SliderRow { label: "Divider strength"; unit: "%"; from: 0; to: 40; value: Config.hairlineAlpha; onMoved: v => Config.hairlineAlpha = Math.round(v) }
                                SliderRow { label: "Secondary text"; unit: "%"; from: 30; to: 90; value: Config.inkDimAlpha; onMoved: v => Config.inkDimAlpha = Math.round(v) }
                                SliderRow { label: "Tertiary text"; unit: "%"; from: 10; to: 70; value: Config.inkFaintAlpha; onMoved: v => Config.inkFaintAlpha = Math.round(v) }
                                SliderRow { label: "Hover fill"; unit: "%"; from: 0; to: 20; value: Config.fillLowAlpha; onMoved: v => Config.fillLowAlpha = Math.round(v) }
                                SliderRow { label: "Selected fill"; unit: "%"; from: 0; to: 35; value: Config.fillHighAlpha; onMoved: v => Config.fillHighAlpha = Math.round(v) }
                                SliderRow { label: "Modal dim"; unit: "%"; from: 0; to: 90; value: Config.scrimOpacity; onMoved: v => Config.scrimOpacity = Math.round(v) }
                            }
                        }

                        SectionLabel { text: "Shadow" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: shadCol.implicitHeight
                            Column {
                                id: shadCol
                                width: parent.width
                                SliderRow { first: true; label: "Opacity"; unit: "%"; from: 0; to: 100; value: Config.shadowOpacity; onMoved: v => Config.shadowOpacity = Math.round(v) }
                                SliderRow { label: "Blur"; unit: "%"; from: 0; to: 100; value: Config.shadowBlur; onMoved: v => Config.shadowBlur = Math.round(v) }
                                SliderRow { label: "Vertical offset"; unit: "px"; from: 0; to: 32; value: Config.shadowOffsetY; onMoved: v => Config.shadowOffsetY = Math.round(v) }
                                SliderRow { label: "Spread"; unit: "px"; from: 0; to: 160; value: Config.shadowSpread; onMoved: v => Config.shadowSpread = Math.round(v) }
                            }
                        }

                        SectionLabel { text: "Wallpaper" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: wpCol.implicitHeight
                            Column {
                                id: wpCol
                                width: parent.width
                                SliderRow { first: true; label: "Crossfade"; unit: "ms"; from: 0; to: 2000; value: Config.wallpaperFade; onMoved: v => Config.wallpaperFade = Math.round(v) }
                            }
                        }
                    }

                    // ── MOTION ──
                    Column {
                        visible: win.cat.key === "motion"
                        width: parent.width
                        spacing: 12

                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: motionCol.implicitHeight
                            Column {
                                id: motionCol
                                width: parent.width
                                ToggleRow { first: true; label: "Reduce motion"; checked: Config.reducedMotion; onToggled: v => Config.reducedMotion = v }
                                SliderRow { visible: !Config.reducedMotion; label: "Movement (size / position)"; unit: "ms"; from: 80; to: 800; value: Config.motionSpring; onMoved: v => Config.motionSpring = Math.round(v) }
                                SliderRow { visible: !Config.reducedMotion; label: "Fades & colour"; unit: "ms"; from: 40; to: 600; value: Config.motionEffects; onMoved: v => Config.motionEffects = Math.round(v) }
                                SliderRow { visible: !Config.reducedMotion; label: "Hover response"; unit: "ms"; from: 0; to: 400; value: Config.motionFast; onMoved: v => Config.motionFast = Math.round(v) }
                                SliderRow { visible: !Config.reducedMotion; label: "Bounce"; unit: "%"; from: 0; to: 100; value: Config.motionBounce; onMoved: v => Config.motionBounce = Math.round(v) }
                            }
                        }
                    }

                    // ── LAUNCHER ──
                    Column {
                        visible: win.cat.key === "launcher"
                        width: parent.width
                        spacing: 12

                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: lchCol.implicitHeight
                            Column {
                                id: lchCol
                                width: parent.width
                                SliderRow { first: true; label: "Width"; unit: "px"; from: 380; to: 1000; value: Config.launcherWidth; onMoved: v => Config.launcherWidth = Math.round(v) }
                                SliderRow { label: "Row height"; unit: "px"; from: 32; to: 72; value: Config.launcherRowHeight; onMoved: v => Config.launcherRowHeight = Math.round(v) }
                                SliderRow { label: "Rows before scrolling"; from: 3; to: 15; value: Config.launcherMaxRows; onMoved: v => Config.launcherMaxRows = Math.round(v) }
                            }
                        }
                    }

                    // ── NOTIFICATIONS ──
                    Column {
                        visible: win.cat.key === "notif"
                        width: parent.width
                        spacing: 12

                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: notifCol.implicitHeight
                            Column {
                                id: notifCol
                                width: parent.width
                                SliderRow { first: true; label: "Popup timeout"; unit: "ms"; from: 500; to: 15000; value: Config.notifTimeout; onMoved: v => Config.notifTimeout = Math.round(v) }
                                SliderRow { label: "Urgent timeout"; unit: "ms"; from: 1000; to: 60000; value: Config.notifTimeoutCritical; onMoved: v => Config.notifTimeoutCritical = Math.round(v) }
                                SliderRow { label: "Width"; unit: "px"; from: 320; to: 800; value: Config.notificationWidth; onMoved: v => Config.notificationWidth = Math.round(v) }
                                ToggleRow { label: "Show body text"; checked: Config.notifShowBody; onToggled: v => Config.notifShowBody = v }
                                SliderRow { label: "History height"; unit: "px"; from: 100; to: 600; value: Config.notifHistoryHeight; onMoved: v => Config.notifHistoryHeight = Math.round(v) }
                            }
                        }

                        SectionLabel { text: "Volume & Brightness OSD" }
                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: osdCol.implicitHeight
                            Column {
                                id: osdCol
                                width: parent.width
                                SliderRow { first: true; label: "On-screen time"; unit: "ms"; from: 400; to: 6000; value: Config.osdTimeout; onMoved: v => Config.osdTimeout = Math.round(v) }
                                SliderRow { label: "Level bar thickness"; unit: "px"; from: 4; to: 16; value: Config.osdBarHeight; onMoved: v => Config.osdBarHeight = Math.round(v) }
                            }
                        }
                    }

                    // ── LOCK SCREEN ──
                    Column {
                        visible: win.cat.key === "lock"
                        width: parent.width
                        spacing: 12

                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: lockCol.implicitHeight
                            Column {
                                id: lockCol
                                width: parent.width
                                SliderRow { first: true; label: "Dim"; unit: "%"; from: 0; to: 60; value: Config.lockDim; onMoved: v => Config.lockDim = Math.round(v) }
                                SliderRow { label: "Snapshot quality"; unit: "%"; from: 40; to: 100; value: Config.lockShotQuality; onMoved: v => Config.lockShotQuality = Math.round(v) }
                                ToggleRow { label: "Show password dots"; checked: Config.lockShowDots; onToggled: v => Config.lockShowDots = v }
                                SliderRow { label: "Caret blink"; unit: "ms"; from: 200; to: 1200; value: Config.caretBlink; onMoved: v => Config.caretBlink = Math.round(v) }
                            }
                        }
                    }

                    // ── SYSTEM ──
                    Column {
                        visible: win.cat.key === "system"
                        width: parent.width
                        spacing: 12

                        Rectangle {
                            width: parent.width; radius: 22; color: Theme.m3SurfaceContainerLow
                            implicitHeight: sysCol.implicitHeight
                            Column {
                                id: sysCol
                                width: parent.width
                                SliderRow { first: true; label: "Brightness step"; unit: "%"; from: 1; to: 25; value: Config.brightnessStep; onMoved: v => Config.brightnessStep = Math.round(v) }
                                SliderRow { label: "Volume step"; unit: "%"; from: 1; to: 25; value: Config.volumeStep; onMoved: v => Config.volumeStep = Math.round(v) }
                                SliderRow { label: "Backlight poll"; unit: "ms"; from: 500; to: 10000; value: Config.brightnessPoll; onMoved: v => Config.brightnessPoll = Math.round(v) }
                                SliderRow { label: "Low battery at"; unit: "%"; from: 5; to: 50; value: Config.batteryLowThreshold; onMoved: v => Config.batteryLowThreshold = Math.round(v) }
                                SliderRow { label: "Night Light warmth"; unit: "K"; from: 1500; to: 6500; value: Config.nightLightTemp; onMoved: v => Config.nightLightTemp = Math.round(v) }
                            }
                        }
                    }

                    // ── QUICK SETTINGS ──
                    Column {
                        visible: win.cat.key === "cc"
                        width: parent.width
                        spacing: 12

                        Rectangle {
                            width: parent.width
                            radius: 22
                            color: Theme.m3SurfaceContainerLow
                            implicitHeight: ccColsCol.implicitHeight
                            Column {
                                id: ccColsCol
                                width: parent.width
                                SliderRow { first: true; label: "Grid columns"; from: 2; to: 4; value: Config.ccColumns; onMoved: v => Config.ccColumns = Math.round(v) }
                            }
                        }

                        SectionLabel { text: "Sizing" }
                        Rectangle {
                            width: parent.width
                            radius: 22
                            color: Theme.m3SurfaceContainerLow
                            implicitHeight: ccSizeCol.implicitHeight
                            Column {
                                id: ccSizeCol
                                width: parent.width
                                SliderRow { first: true; label: "Tile height"; unit: "px"; from: 48; to: 96; value: Config.ccTileHeight; onMoved: v => Config.ccTileHeight = Math.round(v) }
                                SliderRow { label: "List row height"; unit: "px"; from: 28; to: 64; value: Config.ccRowHeight; onMoved: v => Config.ccRowHeight = Math.round(v) }
                                SliderRow { label: "Media card height"; unit: "px"; from: 100; to: 220; value: Config.ccMediaHeight; onMoved: v => Config.ccMediaHeight = Math.round(v) }
                            }
                        }

                        SectionLabel { text: "Sections" }
                        Rectangle {
                            width: parent.width
                            radius: 22
                            color: Theme.m3SurfaceContainerLow
                            implicitHeight: ccSecCol.implicitHeight
                            Column {
                                id: ccSecCol
                                width: parent.width
                                ToggleRow { first: true; label: "Sliders"; checked: Config.ccSliders; onToggled: v => Config.ccSliders = v }
                                ToggleRow { label: "Media player"; checked: Config.ccMedia; onToggled: v => Config.ccMedia = v }
                                ToggleRow { label: "Notifications"; checked: Config.ccNotifications; onToggled: v => Config.ccNotifications = v }
                            }
                        }

                        SectionLabel { text: "Tiles" }
                        Rectangle {
                            width: parent.width
                            radius: 22
                            color: Theme.m3SurfaceContainerLow
                            implicitHeight: tilesCol.implicitHeight
                            Column {
                                id: tilesCol
                                width: parent.width
                                Repeater {
                                    model: Config.ccLayout
                                    delegate: Item {
                                        required property var modelData
                                        required property int index
                                        width: tilesCol.width
                                        implicitHeight: 52

                                        Rectangle {
                                            visible: index > 0
                                            anchors { top: parent.top; left: parent.left; right: parent.right; leftMargin: 16; rightMargin: 16 }
                                            height: 1
                                            color: Theme.alpha(Theme.m3OutlineVariant, 0.30)
                                        }

                                        Row {
                                            id: mvRow
                                            anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                                            spacing: 6

                                            Rectangle {
                                                width: 28
                                                height: 28
                                                radius: upMa.pressed ? 8 : 14
                                                enabled: index > 0
                                                opacity: enabled ? 1.0 : 0.35
                                                color: upMa.containsMouse ? Theme.m3SurfaceContainerHighest : Theme.m3SurfaceContainerHigh
                                                Behavior on radius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "keyboard_arrow_up"
                                                    color: Theme.m3OnSurfaceVariant
                                                    font.family: Theme.m3FontIcon
                                                    font.pixelSize: 18
                                                    font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                                                }
                                                MouseArea {
                                                    id: upMa
                                                    anchors.fill: parent
                                                    enabled: parent.enabled
                                                    hoverEnabled: true
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: Config.ccMove(modelData.key, -1)
                                                }
                                            }

                                            Rectangle {
                                                width: 28
                                                height: 28
                                                radius: dnMa.pressed ? 8 : 14
                                                enabled: index < Config.ccLayout.length - 1
                                                opacity: enabled ? 1.0 : 0.35
                                                color: dnMa.containsMouse ? Theme.m3SurfaceContainerHighest : Theme.m3SurfaceContainerHigh
                                                Behavior on radius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "keyboard_arrow_down"
                                                    color: Theme.m3OnSurfaceVariant
                                                    font.family: Theme.m3FontIcon
                                                    font.pixelSize: 18
                                                    font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                                                }
                                                MouseArea {
                                                    id: dnMa
                                                    anchors.fill: parent
                                                    enabled: parent.enabled
                                                    hoverEnabled: true
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: Config.ccMove(modelData.key, 1)
                                                }
                                            }
                                        }

                                        Text {
                                            anchors { left: mvRow.right; leftMargin: 12; verticalCenter: parent.verticalCenter }
                                            text: modelData.label
                                            color: modelData.enabled ? Theme.m3OnSurface : Theme.alpha(Theme.m3OnSurfaceVariant, 0.5)
                                            font.family: Theme.m3FontSans
                                            font.pixelSize: 13
                                            font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                                        }

                                        Row {
                                            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                                            spacing: 14

                                            Row {
                                                anchors.verticalCenter: parent.verticalCenter
                                                spacing: 8
                                                Text {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    text: "Wide"
                                                    color: Theme.m3OnSurfaceVariant
                                                    font.family: Theme.m3FontSans
                                                    font.pixelSize: 11
                                                    font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                                                }
                                                Toggle {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    checked: modelData.span === 2
                                                    onToggled: v => Config.ccSetSpan(modelData.key, v ? 2 : 1)
                                                }
                                            }

                                            Toggle {
                                                anchors.verticalCenter: parent.verticalCenter
                                                checked: modelData.enabled
                                                onToggled: v => Config.ccSetEnabled(modelData.key, v)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ── M3X Scrollbar ──
            Item {
                id: sbar
                anchors { right: flick.right; rightMargin: 4; top: flick.top; topMargin: 4; bottom: flick.bottom; bottomMargin: 4 }
                width: 12
                visible: flick.contentHeight > flick.height + 1
                opacity: visible ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                readonly property real maxY: Math.max(0, flick.contentHeight - flick.height)
                readonly property real thumbH: Math.max(36, height * Math.min(1, flick.height / Math.max(1, flick.contentHeight)))
                readonly property real travel: Math.max(0, height - thumbH)

                function scrollTo(topY) {
                    if (travel <= 0) return;
                    const r = Math.max(0, Math.min(1, topY / travel));
                    flick.contentY = r * maxY;
                }

                Rectangle {
                    id: sbThumb
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: (sbMa.containsMouse || sbMa.pressed) ? 8 : 5
                    height: sbar.thumbH
                    radius: width / 2
                    y: sbar.maxY <= 0 ? 0 : (flick.contentY / sbar.maxY) * sbar.travel
                    color: sbMa.pressed
                        ? Theme.m3PrimaryTone
                        : (sbMa.containsMouse ? Theme.m3Outline : Theme.alpha(Theme.m3OutlineVariant, 0.75))
                    Behavior on width { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                    Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                }

                MouseArea {
                    id: sbMa
                    anchors.fill: parent
                    hoverEnabled: true
                    property real grabDy: 0
                    onPressed: m => {
                        if (m.y >= sbThumb.y && m.y <= sbThumb.y + sbThumb.height) {
                            grabDy = m.y - sbThumb.y;
                        } else {
                            grabDy = sbThumb.height / 2;
                            sbar.scrollTo(m.y - grabDy);
                        }
                    }
                    onPositionChanged: m => { if (pressed) sbar.scrollTo(m.y - grabDy); }
                }
            }
        }
    }
}
