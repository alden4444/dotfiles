import QtQuick
import "../theme"

// Pixel 9 / Android 16 Material 3 Expressive Quick Settings Pill Toggle.
// Expressive state morphing:
//   - Inactive: 20px (cornerLargeIncreased) rounded card in surfaceContainerHigh, outlined icon
//   - Pressed:  12px (cornerMedium) squircle with 0.97 scale on fastSpatial spring
//   - Active:   32px (full stadium pill) in primary with onPrimary ink and filled icon
Item {
    id: root

    property string icon: ""
    property string label: ""
    property string sublabel: ""
    property bool active: false
    property bool expandable: false
    property bool expanded: false
    signal toggled()
    signal expandClicked()

    implicitWidth: 178
    implicitHeight: 64
    height: 64

    readonly property bool mainHovered: mainHover.hovered
    readonly property bool mainPressed: mainMouse.pressed
    readonly property bool expHovered: expHover.hovered
    readonly property bool expPressed: expMouse.pressed
    readonly property bool anyPressed: mainPressed || expPressed

    readonly property real _targetRadius: anyPressed
        ? M3Theme.cornerMedium
        : (active ? height / 2 : M3Theme.cornerLargeIncreased)

    readonly property color _bgColor: active ? M3Theme.m3PrimaryTone : M3Theme.m3SurfaceContainerHigh
    readonly property color _inkColor: active ? M3Theme.m3OnPrimaryTone : M3Theme.m3OnSurface
    readonly property color _subColor: active
        ? M3Theme.withAlpha(M3Theme.m3OnPrimaryTone, 0.82)
        : M3Theme.m3OnSurfaceVariant

    Rectangle {
        id: body
        anchors.fill: parent
        radius: root._targetRadius
        color: root._bgColor
        scale: root.anyPressed ? 0.97 : 1.0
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
        Behavior on color {
            ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) }
        }

        // Main left/full hit target state layer
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: root.expandable ? parent.width - 40 : parent.width
            color: root._inkColor
            opacity: root.mainPressed ? M3Theme.statePressed : (root.mainHovered ? M3Theme.stateHover : 0.0)
            Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
        }

        // Content Row: Leading Icon + Title/Subtitle
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.right: root.expandable ? splitDiv.left : parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12

            M3Icon {
                id: tileIcon
                anchors.verticalCenter: parent.verticalCenter
                name: root.icon
                size: 22
                filled: root.active
                color: root._inkColor
            }

            Column {
                width: Math.max(0, parent.width - tileIcon.width - parent.spacing)
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                M3Text {
                    width: parent.width
                    role: "labelLarge"
                    emphasized: root.active
                    text: root.label
                    color: root._inkColor
                    elide: Text.ElideRight
                }

                M3Text {
                    visible: root.sublabel !== ""
                    width: parent.width
                    role: "bodySmall"
                    text: root.sublabel
                    color: root._subColor
                    elide: Text.ElideRight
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
            width: root.expandable ? parent.width - 40 : parent.width
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggled()
        }

        // Optional split drawer trigger on trailing 40px edge (Wi-Fi / Bluetooth)
        Rectangle {
            id: splitDiv
            visible: root.expandable
            width: 1
            height: 28
            anchors.right: parent.right
            anchors.rightMargin: 40
            anchors.verticalCenter: parent.verticalCenter
            color: root.active
                ? M3Theme.withAlpha(M3Theme.m3OnPrimaryTone, 0.24)
                : M3Theme.withAlpha(M3Theme.m3OutlineVariant, 0.55)
        }

        Item {
            visible: root.expandable
            width: 40
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom

            HoverHandler {
                id: expHover
                cursorShape: Qt.PointingHandCursor
            }

            Rectangle {
                anchors.fill: parent
                color: root._inkColor
                opacity: root.expPressed ? M3Theme.statePressed : (root.expHovered ? M3Theme.stateHover : 0.0)
                Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
            }

            M3Icon {
                anchors.centerIn: parent
                name: "expand_more"
                size: 20
                color: root._inkColor
                rotation: root.expanded ? 180 : 0
                Behavior on rotation {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
            }

            MouseArea {
                id: expMouse
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.expandClicked()
            }
        }
    }
}
