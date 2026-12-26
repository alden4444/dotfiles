import QtQuick
import "../theme"

// Official Material 3 Expressive Split-Track Slider (Compose M3 1.4/1.5)
// - 20px split active/inactive tracks with 10px outer caps & 4px inner faces around a 6px handle gap
// - Vertical pill handle narrows & elongates (4x28 -> 2.5x34) when dragged
// - Trailing 4px stop dot on inactive track + spring-animated value bubble while dragging
Row {
    id: root

    property string icon: ""
    property bool iconActive: true
    property string trailingIcon: ""
    property bool trailingActive: false
    property real value: 0.5
    property string readout: `${Math.round(Math.max(0, Math.min(1, value)) * 100)}%`
    signal moved(real ratio)
    signal iconClicked()
    signal trailingClicked()

    width: parent ? parent.width : 336
    height: 36
    spacing: M3Theme.s3

    readonly property real clamped: Math.max(0, Math.min(1, value))
    readonly property bool dragging: dragArea.pressed
    readonly property bool hovered: trackHover.hovered

    // Leading tonal icon button (e.g. Mute toggle or Brightness icon)
    M3IconButton {
        id: leadBtn
        visible: root.icon !== ""
        anchors.verticalCenter: parent.verticalCenter
        size: 36
        iconSize: 19
        icon: root.icon
        variant: "tonal"
        active: root.iconActive
        onClicked: root.iconClicked()
    }

    // Split Track + Vertical Pill Handle
    Item {
        id: trackBox
        width: root.width
            - (leadBtn.visible ? leadBtn.width + root.spacing : 0)
            - (trailBtn.visible ? trailBtn.width + root.spacing : 0)
        height: 36
        anchors.verticalCenter: parent.verticalCenter

        HoverHandler {
            id: trackHover
            cursorShape: Qt.PointingHandCursor
        }

        property real animRatio: root.clamped
        Connections {
            target: root
            function onClampedChanged() {
                if (!root.dragging) trackBox.animRatio = root.clamped;
            }
        }

        Behavior on animRatio {
            enabled: !root.dragging
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastSpatialBezier
            }
        }

        readonly property real handleX: 6 + Math.max(0, width - 12) * animRatio
        readonly property real gapHalf: root.dragging ? 5 : 6

        // 1. Active Left Track
        Rectangle {
            visible: width > 3
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, trackBox.handleX - trackBox.gapHalf)
            height: 20
            color: root.iconActive ? M3Theme.m3Primary : M3Theme.m3Outline
            topLeftRadius: 10
            bottomLeftRadius: 10
            topRightRadius: M3Theme.cornerExtraSmall
            bottomRightRadius: M3Theme.cornerExtraSmall
            Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
        }

        // 2. Inactive Right Track + Official 4px End-Stop Dot
        Rectangle {
            visible: width > 3
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, trackBox.width - trackBox.handleX - trackBox.gapHalf)
            height: 20
            color: M3Theme.m3SecondaryContainer
            topLeftRadius: M3Theme.cornerExtraSmall
            bottomLeftRadius: M3Theme.cornerExtraSmall
            topRightRadius: 10
            bottomRightRadius: 10
            Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

            Rectangle {
                visible: parent.width > 16
                width: 4
                height: 4
                radius: 2
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                color: M3Theme.m3OnSecondaryContainer
                opacity: 0.72
            }
        }

        // 3. Vertical Pill Handle (narrows & elongates on press)
        Rectangle {
            width: root.dragging ? 2.5 : (root.hovered ? 5 : 4)
            height: root.dragging ? 34 : (root.hovered ? 30 : 28)
            radius: width / 2
            x: trackBox.handleX - width / 2
            anchors.verticalCenter: parent.verticalCenter
            color: root.iconActive ? M3Theme.m3Primary : M3Theme.m3Outline

            Behavior on width { NumberAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
            Behavior on height {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.fastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.fastSpatialBezier
                }
            }
        }

        // 4. Floating Value Pill Badge on Drag
        Rectangle {
            width: badgeLabel.implicitWidth + 16
            height: 26
            radius: 13
            x: Math.max(0, Math.min(trackBox.width - width, trackBox.handleX - width / 2))
            y: root.dragging ? -26 : -16
            color: M3Theme.m3InverseSurface
            opacity: root.dragging ? 1.0 : 0.0
            scale: root.dragging ? 1.0 : 0.65
            transformOrigin: Item.Bottom
            z: 10

            Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
            Behavior on y {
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

            M3Text {
                id: badgeLabel
                anchors.centerIn: parent
                role: "labelSmall"
                emphasized: true
                tabular: true
                text: root.readout
                color: M3Theme.m3InverseOnSurface
            }
        }

        MouseArea {
            id: dragArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateAt(mx) {
                const r = Math.max(0, Math.min(1, (mx - 6) / Math.max(1, trackBox.width - 12)));
                trackBox.animRatio = r;
                root.moved(r);
            }
            onPressed: mouse => updateAt(mouse.x)
            onPositionChanged: mouse => { if (pressed) updateAt(mouse.x); }
            onWheel: wheel => {
                const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                root.moved(Math.max(0, Math.min(1, root.clamped + step)));
            }
        }
    }

    // Optional trailing action button (e.g. Audio output device picker chevron)
    M3IconButton {
        id: trailBtn
        visible: root.trailingIcon !== ""
        anchors.verticalCenter: parent.verticalCenter
        size: 36
        iconSize: 18
        icon: root.trailingIcon
        variant: "tonal"
        active: root.trailingActive
        onClicked: root.trailingClicked()
    }
}
