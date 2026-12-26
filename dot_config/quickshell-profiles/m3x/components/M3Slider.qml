import QtQuick
import "../theme"

// Official Material 3 Expressive Split-Track Slider (Compose M3 1.4/1.5)
// - Pixel-aligned left and right track bounds across stacked rows (`reserveTrailingSlot`)
// - Clean 6px gap on each side of the 4x32 vertical stop-bar handle (`gapHalf = barW / 2 + 6`)
// - 12px outer stadium caps & 4px inner faces + trailing 4px end-stop dot
Item {
    id: root

    property string icon: ""
    property bool iconActive: true
    property string trailingIcon: ""
    property bool trailingActive: false
    property bool reserveTrailingSlot: false
    property real value: 0.5
    property string readout: `${Math.round(Math.max(0, Math.min(1, value)) * 100)}%`
    signal moved(real ratio)
    signal iconClicked()
    signal trailingClicked()

    width: parent ? parent.width : 336
    height: 40
    implicitHeight: 40

    readonly property real clamped: Math.max(0, Math.min(1, value))
    readonly property bool dragging: dragArea.pressed
    readonly property bool hovered: trackHover.hovered
    readonly property bool hasTrailingSlot: trailingIcon !== "" || reserveTrailingSlot

    // 1. Leading tonal icon button (36x36)
    M3IconButton {
        id: leadBtn
        visible: root.icon !== ""
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        size: 36
        iconSize: 19
        icon: root.icon
        variant: "tonal"
        active: root.iconActive
        onClicked: root.iconClicked()
    }

    // 2. Trailing slot (36x36 button or blank spacer so stacked sliders align 1:1)
    Item {
        id: trailSlot
        visible: root.hasTrailingSlot
        width: visible ? 36 : 0
        height: 36
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter

        M3IconButton {
            visible: root.trailingIcon !== ""
            anchors.centerIn: parent
            size: 36
            iconSize: 18
            icon: root.trailingIcon
            variant: "tonal"
            active: root.trailingActive
            onClicked: root.trailingClicked()
        }
    }

    // 3. Fixed-width tabular percentage column (40px)
    M3Text {
        id: readoutLbl
        width: 40
        anchors.right: trailSlot.visible ? trailSlot.left : parent.right
        anchors.rightMargin: trailSlot.visible ? 8 : 0
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        role: "labelSmall"
        emphasized: true
        tabular: true
        text: root.readout
        color: M3Theme.m3OnSurfaceVariant
    }

    // 4. Split Track + Vertical Stop-Bar Handle
    Item {
        id: trackBox
        anchors.left: leadBtn.visible ? leadBtn.right : parent.left
        anchors.leftMargin: leadBtn.visible ? 12 : 0
        anchors.right: readoutLbl.left
        anchors.rightMargin: 10
        anchors.top: parent.top
        anchors.bottom: parent.bottom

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

        readonly property real barW: root.dragging ? 5 : 4
        readonly property real gapHalf: barW / 2 + 6
        readonly property real handleX: Math.max(barW / 2, Math.min(width - barW / 2, width * animRatio))

        // Active Left Track (12px outer stadium cap, 4px inner corner facing the bar)
        Rectangle {
            readonly property real segW: Math.max(0, trackBox.handleX - trackBox.gapHalf)
            visible: segW > 3
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: segW
            height: 24
            color: root.iconActive ? M3Theme.m3PrimaryTone : M3Theme.m3Outline
            topLeftRadius: Math.min(12, segW / 2)
            bottomLeftRadius: Math.min(12, segW / 2)
            topRightRadius: Math.min(4, segW / 2)
            bottomRightRadius: Math.min(4, segW / 2)
            Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
        }

        // Inactive Right Track + Official 4px End-Stop Dot
        Rectangle {
            readonly property real segW: Math.max(0, trackBox.width - trackBox.handleX - trackBox.gapHalf)
            visible: segW > 3
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: segW
            height: 24
            color: M3Theme.m3SecondaryContainer
            topLeftRadius: Math.min(4, segW / 2)
            bottomLeftRadius: Math.min(4, segW / 2)
            topRightRadius: Math.min(12, segW / 2)
            bottomRightRadius: Math.min(12, segW / 2)
            Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

            Rectangle {
                visible: parent.width > 18
                width: 4
                height: 4
                radius: 2
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                color: M3Theme.m3OnSecondaryContainer
                opacity: 0.72
            }
        }

        // Vertical Pill Handle
        Rectangle {
            width: trackBox.barW
            height: root.dragging ? 36 : 32
            radius: width / 2
            x: trackBox.handleX - width / 2
            anchors.verticalCenter: parent.verticalCenter
            color: root.iconActive ? M3Theme.m3PrimaryTone : M3Theme.m3Outline

            Behavior on width { NumberAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
            Behavior on height {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.fastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.fastSpatialBezier
                }
            }
        }

        MouseArea {
            id: dragArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateAt(mx) {
                if (trackBox.width <= 0) return;
                const r = Math.max(0, Math.min(1, mx / trackBox.width));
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
}
