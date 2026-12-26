import QtQuick
import "../theme"

// Official Material 3 Expressive Split-Track Slider (controlled value, emits moved(value)).
// Preserves exact from/to/value/moved API for SettingsWindow and app surfaces.
Item {
    id: root

    property real from: 0
    property real to: 1
    property real value: 0
    signal moved(real value)

    implicitWidth: 200
    implicitHeight: 24

    readonly property real ratio: to === from ? 0 : Math.max(0, Math.min(1, (value - from) / (to - from)))
    readonly property bool dragging: ma.pressed
    readonly property real barW: dragging ? 5 : 4
    readonly property real gapHalf: barW / 2 + 5
    readonly property real splitX: Math.max(barW / 2, Math.min(width - barW / 2, width * ratio))

    function applyAt(px) {
        if (width <= 0) return;
        const r = Math.max(0, Math.min(1, px / width));
        root.moved(from + r * (to - from));
    }

    // Active Left Track Segment (8px outer stadium cap, 4px inner corner facing handle)
    Rectangle {
        readonly property real segW: Math.max(0, root.splitX - root.gapHalf)
        visible: segW > 3
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: segW
        height: 16
        topLeftRadius: Math.min(8, segW / 2)
        bottomLeftRadius: Math.min(8, segW / 2)
        topRightRadius: Math.min(4, segW / 2)
        bottomRightRadius: Math.min(4, segW / 2)
        color: Theme.m3PrimaryTone

        Behavior on width {
            enabled: !root.dragging
            NumberAnimation {
                duration: Theme.dur(Theme.m3FastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3FastSpatialBezier
            }
        }
        Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
    }

    // Inactive Right Track Segment (4px inner corner facing handle, 8px outer stadium cap + 4px stop dot)
    Rectangle {
        readonly property real segW: Math.max(0, root.width - root.splitX - root.gapHalf)
        visible: segW > 3
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: segW
        height: 16
        topLeftRadius: Math.min(4, segW / 2)
        bottomLeftRadius: Math.min(4, segW / 2)
        topRightRadius: Math.min(8, segW / 2)
        bottomRightRadius: Math.min(8, segW / 2)
        color: Theme.m3SecondaryContainer

        Behavior on width {
            enabled: !root.dragging
            NumberAnimation {
                duration: Theme.dur(Theme.m3FastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3FastSpatialBezier
            }
        }
        Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

        Rectangle {
            visible: parent.width > 16
            width: 4
            height: 4
            radius: 2
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.m3OnSecondaryContainer
            opacity: 0.72
        }
    }

    // Vertical Stop-Bar Handle
    Rectangle {
        width: root.barW
        height: root.dragging ? 28 : 24
        radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        x: root.splitX - width / 2
        color: Theme.m3PrimaryTone

        Behavior on x {
            enabled: !root.dragging
            NumberAnimation {
                duration: Theme.dur(Theme.m3FastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3FastSpatialBezier
            }
        }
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
        Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
    }

    readonly property int grab: 10
    readonly property real wheelStep: (to - from) / 25

    MouseArea {
        id: ma
        anchors.fill: parent
        anchors.topMargin: -root.grab
        anchors.bottomMargin: -root.grab
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => root.applyAt(mouse.x)
        onPositionChanged: mouse => { if (pressed) root.applyAt(mouse.x); }
        onWheel: wheel => {
            const dy = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
            if (dy === 0) return;
            const next = root.value + (dy > 0 ? root.wheelStep : -root.wheelStep);
            root.moved(Math.max(root.from, Math.min(root.to, next)));
        }
    }
}
