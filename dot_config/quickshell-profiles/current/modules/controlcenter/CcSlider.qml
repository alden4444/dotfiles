import QtQuick
import "../../theme"

// Official Android 16 / Material 3 Expressive Split-Track Slider:
// - Exact pixel-aligned left and right track bounds across rows (`reserveTrailingSlot`)
// - Clean 6px breathing gap on each side of the 4x36 vertical stop-bar handle (`gapHalf = 8`)
// - Crisp 4px inner track corners facing the vertical bar, 14px outer stadium caps
Item {
    id: root

    property real from: 0
    property real to: 1
    property real value: 0
    property string icon: ""
    property string glyph: ""
    property bool muted: false
    property string trailingIcon: ""
    property bool reserveTrailingSlot: false
    signal moved(real value)
    signal iconClicked()
    signal trailingClicked()

    implicitWidth: 260
    implicitHeight: 44
    height: 44

    readonly property real ratio: to === from ? 0 : Math.max(0, Math.min(1, (value - from) / (to - from)))
    readonly property real effectiveRatio: muted ? 0 : ratio
    readonly property bool dragging: trackMouse.pressed
    readonly property string readoutText: muted ? "Mute" : `${Math.round(ratio * 100)}%`
    readonly property bool hasTrailingSlot: trailingIcon !== "" || reserveTrailingSlot

    readonly property string _m3Glyph: {
        if (muted || icon === "volumeMuted") return "volume_off";
        if (icon === "volume") return ratio > 0.5 ? "volume_up" : (ratio > 0 ? "volume_down" : "volume_mute");
        if (icon === "brightness") return ratio > 0.5 ? "light_mode" : "brightness_medium";
        if (icon === "mic") return "mic";
        return icon !== "" ? icon : "tune";
    }

    // 1. Leading Morphing Tonal Icon Button (36x36)
    Rectangle {
        id: leadBtn
        width: 36
        height: 36
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        radius: leadMouse.pressed ? 10 : (root.muted ? 12 : 18)
        color: root.muted ? Theme.m3SurfaceContainerHigh : Theme.m3PrimaryContainer
        scale: leadMouse.pressed ? 0.92 : 1.0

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

        HoverHandler { id: leadHover; cursorShape: Qt.PointingHandCursor }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: root.muted ? Theme.m3OnSurfaceVariant : Theme.m3OnPrimaryContainer
            opacity: leadMouse.pressed ? Theme.m3StatePressed : (leadHover.hovered ? Theme.m3StateHover : 0.0)
        }

        Text {
            anchors.centerIn: parent
            text: root._m3Glyph
            color: root.muted ? Theme.m3OnSurfaceVariant : Theme.m3OnPrimaryContainer
            font.family: Theme.m3FontIcon
            font.pixelSize: 19
            font.variableAxes: ({
                "FILL": root.muted ? 0.0 : 1.0,
                "wght": 500,
                "GRAD": 0,
                "opsz": 20
            })
        }

        MouseArea {
            id: leadMouse
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.iconClicked()
        }
    }

    // 2. Trailing Slot (34x34 button or reserved blank spacer so stacked sliders align 1:1)
    Item {
        id: trailSlot
        visible: root.hasTrailingSlot
        width: visible ? 34 : 0
        height: 34
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter

        Rectangle {
            visible: root.trailingIcon !== ""
            anchors.fill: parent
            radius: trailMouse.pressed ? 10 : 17
            color: Theme.m3SurfaceContainerHigh
            scale: trailMouse.pressed ? 0.92 : 1.0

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

            HoverHandler { id: trailHover; cursorShape: Qt.PointingHandCursor }

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: Theme.m3OnSurfaceVariant
                opacity: trailMouse.pressed ? Theme.m3StatePressed : (trailHover.hovered ? Theme.m3StateHover : 0.0)
            }

            Text {
                anchors.centerIn: parent
                text: root.trailingIcon
                color: Theme.m3OnSurfaceVariant
                font.family: Theme.m3FontIcon
                font.pixelSize: 17
                font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
            }

            MouseArea {
                id: trailMouse
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.trailingClicked()
            }
        }
    }

    // 3. Fixed-Width Tabular Percentage Column (42px)
    Text {
        id: readoutLbl
        width: 42
        anchors.right: trailSlot.visible ? trailSlot.left : parent.right
        anchors.rightMargin: trailSlot.visible ? 8 : 0
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: root.readoutText
        color: Theme.m3OnSurfaceVariant
        font.family: Theme.m3FontSans
        font.pixelSize: 12
        font.features: ({ "tnum": 1 })
        font.variableAxes: ({
            "wght": 600,
            "GRAD": Theme.m3OpticalGrad,
            "ROND": 100
        })
    }

    // 4. Split Track + Vertical Stop-Bar Handle
    Item {
        id: trackZone
        anchors.left: leadBtn.right
        anchors.leftMargin: 12
        anchors.right: readoutLbl.left
        anchors.rightMargin: 10
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        readonly property real barW: root.dragging ? 5 : 4
        // 6px clear gap on each side of the handle bar
        readonly property real gapHalf: barW / 2 + 6
        readonly property real splitX: Math.max(barW / 2, Math.min(width - barW / 2, width * root.effectiveRatio))

        // Active Left Segment (14px outer stadium cap, 4px inner corner facing the bar)
        Rectangle {
            readonly property real segW: Math.max(0, trackZone.splitX - trackZone.gapHalf)
            visible: segW > 3
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: segW
            height: 28
            topLeftRadius: Math.min(14, segW / 2)
            bottomLeftRadius: Math.min(14, segW / 2)
            topRightRadius: Math.min(4, segW / 2)
            bottomRightRadius: Math.min(4, segW / 2)
            color: root.muted ? Theme.m3Outline : Theme.m3PrimaryTone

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

        // Inactive Right Segment (4px inner corner facing the bar, 14px outer stadium cap)
        Rectangle {
            readonly property real segW: Math.max(0, trackZone.width - trackZone.splitX - trackZone.gapHalf)
            visible: segW > 3
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: segW
            height: 28
            topLeftRadius: Math.min(4, segW / 2)
            bottomLeftRadius: Math.min(4, segW / 2)
            topRightRadius: Math.min(14, segW / 2)
            bottomRightRadius: Math.min(14, segW / 2)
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

            // Official M3 4dp End-Stop Dot
            Rectangle {
                visible: parent.width > 18
                width: 4
                height: 4
                radius: 2
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.m3OnSecondaryContainer
                opacity: 0.72
            }
        }

        // Vertical Stop-Bar Handle (sits cleanly centred in the 12px gap between segments)
        Rectangle {
            id: handle
            width: trackZone.barW
            height: root.dragging ? 40 : 36
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            x: trackZone.splitX - width / 2
            color: root.muted ? Theme.m3Outline : Theme.m3PrimaryTone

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

        MouseArea {
            id: trackMouse
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateFromMouse(mx) {
                if (width <= 0) return;
                const r = Math.max(0, Math.min(1, mx / width));
                root.moved(root.from + r * (root.to - root.from));
            }
            onPressed: mouse => updateFromMouse(mouse.x)
            onPositionChanged: mouse => { if (pressed) updateFromMouse(mouse.x); }
            onWheel: wheel => {
                const dir = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                const r = Math.max(0, Math.min(1, root.ratio + dir));
                root.moved(root.from + r * (root.to - root.from));
            }
        }
    }
}
