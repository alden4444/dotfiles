import QtQuick
import "../theme"

// Official Material 3 Expressive Button ("ghost" | "tonal" | "accent").
// Morphs from full stadium pill at rest into a 10px squircle on press.
Rectangle {
    id: root

    property string text: ""
    property string variant: "ghost"
    signal clicked()

    readonly property bool isAccent: variant === "accent"
    readonly property bool isTonal: variant === "tonal"

    implicitWidth: label.implicitWidth + 32
    implicitHeight: Math.max(36, label.implicitHeight + 16)
    radius: ma.pressed ? 10 : height / 2
    scale: ma.pressed ? 0.96 : 1.0

    color: isAccent ? Theme.m3PrimaryTone
         : isTonal ? Theme.m3SecondaryContainer
         : Theme.m3SurfaceContainerHigh
    border.width: (isAccent || isTonal) ? 0 : 1
    border.color: Theme.alpha(Theme.m3OutlineVariant, 0.45)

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
        color: root.isAccent ? Theme.m3OnPrimaryTone
             : root.isTonal ? Theme.m3OnSecondaryContainer
             : Theme.m3OnSurface
        opacity: ma.pressed ? Theme.m3StatePressed : (ma.containsMouse ? Theme.m3StateHover : 0.0)
        Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.isAccent ? Theme.m3OnPrimaryTone
             : root.isTonal ? Theme.m3OnSecondaryContainer
             : Theme.m3OnSurface
        font.family: Theme.m3FontSans
        font.pixelSize: 13
        font.variableAxes: ({
            "wght": 600,
            "GRAD": Theme.m3OpticalGrad,
            "ROND": 100
        })
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
