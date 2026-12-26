import QtQuick
import "../theme"

// Official Material 3 Expressive 52x32 Switch with 16 -> 28 -> 24 press-blob thumb stretch.
Item {
    id: root

    property bool checked: false
    signal toggled(bool value)

    implicitWidth: 52
    implicitHeight: 32
    width: 52
    height: 32

    readonly property bool hovered: hoverHandler.hovered
    readonly property bool pressed: mouseArea.pressed
    readonly property real thumbSize: pressed ? 28 : (checked ? 24 : 16)
    readonly property real thumbCenterX: checked ? 36 : 16

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: root.checked ? M3Theme.m3Primary : M3Theme.m3SurfaceContainerHighest
        border.width: root.checked ? 0 : 2
        border.color: root.hovered ? M3Theme.m3OnSurfaceVariant : M3Theme.m3Outline

        Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
        Behavior on border.color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
    }

    // 40x40 M3 Thumb State-Layer Halo
    Rectangle {
        width: 40
        height: 40
        radius: 20
        anchors.verticalCenter: parent.verticalCenter
        x: thumb.x + thumb.width / 2 - 20
        color: root.checked ? M3Theme.m3Primary : M3Theme.m3OnSurface
        opacity: root.pressed ? M3Theme.statePressed : (root.hovered ? M3Theme.stateHover : 0.0)
        Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
    }

    Rectangle {
        id: thumb
        width: root.thumbSize
        height: root.thumbSize
        radius: height / 2
        anchors.verticalCenter: parent.verticalCenter
        x: root.thumbCenterX - width / 2
        color: root.checked
            ? M3Theme.m3OnPrimary
            : (root.pressed || root.hovered ? M3Theme.m3OnSurfaceVariant : M3Theme.m3Outline)

        Behavior on width {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastSpatialBezier
            }
        }
        Behavior on x {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastSpatialBezier
            }
        }
        Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

        M3Icon {
            anchors.centerIn: parent
            name: "check"
            size: 15
            filled: true
            weight: 700
            color: M3Theme.m3Primary
            opacity: root.checked ? 1.0 : 0.0
            scale: root.checked ? 1.0 : 0.25

            Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
            Behavior on scale {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.fastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.fastSpatialBezier
                }
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
