import QtQuick
import "../theme"

// Official Material 3 Expressive Morphing Icon Button (circle idle -> squircle active/pressed).
Rectangle {
    id: root

    property string icon: ""
    property real iconSize: Theme.iconSize
    property color iconColor: active ? Theme.m3OnPrimaryTone : Theme.m3OnSurfaceVariant
    property bool active: false
    signal clicked()

    readonly property bool isMaterialLigature: /^[a-z0-9_]+$/.test(icon)

    implicitWidth: Math.max(36, iconSize + 16)
    implicitHeight: implicitWidth
    radius: ma.pressed ? 10 : (active ? 12 : height / 2)
    scale: ma.pressed ? 0.92 : 1.0
    color: active ? Theme.m3PrimaryTone : Theme.m3SurfaceContainerHigh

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

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: root.active ? Theme.m3OnPrimaryTone : Theme.m3OnSurface
        opacity: ma.pressed ? Theme.m3StatePressed : (ma.containsMouse ? Theme.m3StateHover : 0.0)
        Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
    }

    Text {
        anchors.centerIn: parent
        text: root.icon
        font.family: root.isMaterialLigature ? Theme.m3FontIcon : Theme.fontDisplay
        font.pixelSize: root.iconSize
        font.variableAxes: root.isMaterialLigature
            ? ({ "FILL": root.active ? 1 : 0, "wght": 500, "GRAD": 0, "opsz": 20 })
            : ({})
        color: root.iconColor
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
