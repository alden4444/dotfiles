import QtQuick
import "../../theme"
import "../../config"

// Pixel 9 / Android 16 Material 3 Expressive Quick Settings Pill Toggle.
// Expressive state morphing:
//   - Inactive (!on): 20px (m3CornerLargeIncreased) tonal card in m3SurfaceContainerHigh, outlined icon
//   - Pressed:        12px (m3CornerMedium) squircle + 0.97 scale on m3FastSpatialBezier
//   - Active (on):    32px (full stadium pill) in m3Primary with m3OnPrimary ink and filled icon
Item {
    id: tile

    property string label: ""
    property string sublabel: ""
    property string icon: ""
    property string glyph: ""
    property Component iconSource: null
    property bool on: false
    property bool hasMenu: false
    signal toggled()
    signal menu()

    implicitHeight: Config.ccTileHeight
    height: Config.ccTileHeight

    readonly property bool mainHovered: mainHover.hovered
    readonly property bool mainPressed: mainMouse.pressed
    readonly property bool menuHovered: menuHover.hovered
    readonly property bool menuPressed: menuMouse.pressed
    readonly property bool anyPressed: mainPressed || menuPressed

    readonly property real _targetRadius: anyPressed
        ? Theme.m3CornerMedium
        : (on ? height / 2 : Theme.m3CornerLargeIncreased)

    readonly property color _bgColor: on ? Theme.m3Primary : Theme.m3SurfaceContainerHigh
    readonly property color _inkColor: on ? Theme.m3OnPrimary : Theme.m3OnSurface
    readonly property color _subColor: on
        ? Theme.alpha(Theme.m3OnPrimary, 0.80)
        : Theme.m3OnSurfaceVariant

    readonly property string _m3Glyph: {
        if (icon === "wifi") return on ? "wifi" : "wifi_off";
        if (icon === "volume") return on ? "volume_up" : "volume_off";
        if (icon === "volumeMuted") return "volume_off";
        if (icon === "bluetooth") return on ? "bluetooth_connected" : "bluetooth";
        if (icon === "display") return "desktop_windows";
        if (icon === "dnd") return "do_not_disturb_on";
        if (icon === "night") return "nightlight";
        if (icon === "mic") return "mic";
        return icon !== "" ? icon : "tune";
    }

    Rectangle {
        id: body
        anchors.fill: parent
        radius: tile._targetRadius
        color: tile._bgColor
        scale: tile.anyPressed ? 0.97 : 1.0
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
        Behavior on color {
            ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
        }

        // Main toggle hit target state layer
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: tile.hasMenu ? Math.max(0, parent.width - 34) : parent.width
            color: tile._inkColor
            opacity: tile.mainPressed ? Theme.m3StatePressed : (tile.mainHovered ? Theme.m3StateHover : 0.0)
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.right: tile.hasMenu ? splitDiv.left : parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10

            // Expressive variable Material Symbol (morphs FILL 0 -> 1 & wght 400 -> 600)
            Item {
                id: iconWrap
                width: 22
                height: 22
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    visible: tile.iconSource === null
                    anchors.centerIn: parent
                    text: tile._m3Glyph
                    color: tile._inkColor
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 21
                    font.variableAxes: ({
                        "FILL": tile.on ? 1.0 : 0.0,
                        "wght": tile.on ? 600 : 400,
                        "GRAD": 0,
                        "opsz": 24
                    })
                    Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                }

                Loader {
                    anchors.centerIn: parent
                    active: tile.iconSource !== null
                    sourceComponent: tile.iconSource
                }
            }

            Column {
                width: Math.max(0, parent.width - iconWrap.width - parent.spacing)
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: tile.label
                    color: tile._inkColor
                    font.family: Theme.m3FontSans
                    font.pixelSize: 13
                    font.variableAxes: ({
                        "wght": tile.on ? 600 : 500,
                        "GRAD": Theme.m3OpticalGrad,
                        "ROND": 100
                    })
                    Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                }

                Text {
                    visible: tile.sublabel !== ""
                    width: parent.width
                    elide: Text.ElideRight
                    text: tile.sublabel
                    color: tile._subColor
                    font.family: Theme.m3FontSans
                    font.pixelSize: 11
                    font.variableAxes: ({
                        "wght": 400,
                        "GRAD": Theme.m3OpticalGrad,
                        "ROND": 0
                    })
                    Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                }
            }
        }

        HoverHandler {
            id: mainHover
            cursorShape: Qt.PointingHandCursor
        }

        MouseArea {
            id: mainMouse
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: tile.hasMenu ? Math.max(0, parent.width - 34) : parent.width
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.toggled()
        }

        // Split sub-view chevron button on trailing 34px edge
        Rectangle {
            id: splitDiv
            visible: tile.hasMenu
            width: 1
            height: 24
            anchors.right: parent.right
            anchors.rightMargin: 34
            anchors.verticalCenter: parent.verticalCenter
            color: tile.on
                ? Theme.alpha(Theme.m3OnPrimary, 0.24)
                : Theme.alpha(Theme.m3OutlineVariant, 0.55)
        }

        Item {
            visible: tile.hasMenu
            width: 34
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom

            HoverHandler {
                id: menuHover
                cursorShape: Qt.PointingHandCursor
            }

            Rectangle {
                anchors.fill: parent
                color: tile._inkColor
                opacity: tile.menuPressed ? Theme.m3StatePressed : (tile.menuHovered ? Theme.m3StateHover : 0.0)
                Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
            }

            Text {
                anchors.centerIn: parent
                text: "chevron_right"
                color: tile._inkColor
                font.family: Theme.m3FontIcon
                font.pixelSize: 19
                font.variableAxes: ({
                    "FILL": 0,
                    "wght": 500,
                    "GRAD": 0,
                    "opsz": 20
                })
            }

            MouseArea {
                id: menuMouse
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: tile.menu()
            }
        }
    }
}
