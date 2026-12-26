import QtQuick
import "../theme"

// Official Material 3 Expressive Selectable / Connected List Row.
// Supports both standalone rows and connected M3X groups (20px outer / 4px inner -> full stadium pill when selected).
Rectangle {
    id: root

    property bool selected: false
    property bool connectedGroup: false
    property bool isFirst: false
    property bool isLast: false
    readonly property bool hovered: ma.containsMouse
    readonly property bool pressed: ma.pressed
    signal clicked()
    signal entered()

    default property alias content: holder.data

    property color baseColor: "transparent"

    readonly property real outerRad: 20
    readonly property real innerRad: 4
    readonly property real pillRad: height / 2
    readonly property real topRad: pressed ? 12
        : (selected ? pillRad : (connectedGroup ? (isFirst ? outerRad : innerRad) : 14))
    readonly property real botRad: pressed ? 12
        : (selected ? pillRad : (connectedGroup ? (isLast ? outerRad : innerRad) : 14))

    implicitHeight: 48
    color: baseColor
    topLeftRadius: topRad
    topRightRadius: topRad
    bottomLeftRadius: botRad
    bottomRightRadius: botRad

    Behavior on topLeftRadius {
        NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
    }
    Behavior on topRightRadius {
        NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
    }
    Behavior on bottomLeftRadius {
        NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
    }
    Behavior on bottomRightRadius {
        NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: parent.topLeftRadius
        topRightRadius: parent.topRightRadius
        bottomLeftRadius: parent.bottomLeftRadius
        bottomRightRadius: parent.bottomRightRadius
        color: root.selected
            ? Theme.m3SecondaryContainer
            : (root.hovered
                ? Theme.m3SurfaceContainerHigh
                : (root.connectedGroup ? Theme.m3SurfaceContainerLow : "transparent"))
        Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
    }

    Item {
        id: holder
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
        onEntered: root.entered()
    }
}
