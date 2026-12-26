import QtQuick
import "../theme"

// Official Material 3 Expressive Switch (48x28 compact desktop track + morphing thumb with check icon).
Item {
    id: root

    property bool checked: false
    signal toggled(bool value)

    implicitWidth: 48
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight

    readonly property bool hovered: swHover.hovered
    readonly property bool pressed: swMouse.pressed

    HoverHandler {
        id: swHover
        cursorShape: Qt.PointingHandCursor
    }

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.m3PrimaryTone : Theme.m3SurfaceContainerHighest
        border.width: root.checked ? 0 : 2
        border.color: Theme.m3Outline

        Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        Behavior on border.color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

        // Thumb state-layer halo
        Rectangle {
            width: 36
            height: 36
            radius: 18
            anchors.centerIn: thumb
            color: root.checked ? Theme.m3PrimaryTone : Theme.m3OnSurface
            opacity: root.pressed ? Theme.m3StatePressed : (root.hovered ? Theme.m3StateHover : 0.0)
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }

        // Expressive morphing thumb (14px unchecked -> 20px checked -> 24px pressed)
        Rectangle {
            id: thumb
            readonly property real targetSize: root.pressed ? 24 : (root.checked ? 20 : 14)
            width: targetSize
            height: targetSize
            radius: height / 2
            anchors.verticalCenter: parent.verticalCenter
            x: root.checked ? (parent.width - width - (root.pressed ? 2 : 4)) : (root.pressed ? 2 : 7)
            color: root.checked ? Theme.m3OnPrimaryTone : (root.hovered ? Theme.m3OnSurfaceVariant : Theme.m3Outline)

            Behavior on width {
                NumberAnimation {
                    duration: Theme.dur(Theme.m3FastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Theme.m3FastSpatialBezier
                }
            }
            Behavior on height {
                NumberAnimation {
                    duration: Theme.dur(Theme.m3FastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Theme.m3FastSpatialBezier
                }
            }
            Behavior on x {
                NumberAnimation {
                    duration: Theme.dur(Theme.m3FastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Theme.m3FastSpatialBezier
                }
            }
            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

            Text {
                anchors.centerIn: parent
                visible: root.checked
                text: "check"
                color: Theme.m3PrimaryTone
                font.family: Theme.m3FontIcon
                font.pixelSize: 13
                font.variableAxes: ({
                    "FILL": 1,
                    "wght": 700,
                    "GRAD": 0,
                    "opsz": 20
                })
            }
        }
    }

    MouseArea {
        id: swMouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
