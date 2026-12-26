import QtQuick
import "../../theme"

// Official Android 16 / Material 3 Expressive Split-Track Slider:
// - Leading morphing tonal icon button (circle -> squircle when muted/pressed)
// - Active left track (m3Primary) with 16px outer stadium cap & 4px inner gap corner
// - Vertical 4x36 stop-bar thumb (expands to 6x40 while dragging on m3FastSpatialBezier)
// - Inactive right track (m3SecondaryContainer) with 4px inner corner, 16px outer cap, and 4px end-stop dot
// - Tabular percentage readout + optional trailing sub-menu icon button
Item {
    id: root

    property real from: 0
    property real to: 1
    property real value: 0
    property string icon: ""
    property string glyph: ""
    property bool muted: false
    property string trailingIcon: ""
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

    readonly property string _m3Glyph: {
        if (muted || icon === "volumeMuted") return "volume_off";
        if (icon === "volume") return ratio > 0.5 ? "volume_up" : (ratio > 0 ? "volume_down" : "volume_mute");
        if (icon === "brightness") return ratio > 0.5 ? "light_mode" : "brightness_medium";
        if (icon === "mic") return "mic";
        return icon !== "" ? icon : "tune";
    }

    // 1. Leading Morphing Tonal Icon Button
    Rectangle {
        id: leadBtn
        width: 36
        height: 36
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        radius: leadMouse.pressed ? 10 : (root.muted ? 12 : 18)
        color: root.muted ? Theme.m3SurfaceContainerHighest : Theme.m3PrimaryContainer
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

    // 2. Trailing Sub-View Trigger Button (optional, e.g. Audio devices)
    Rectangle {
        id: trailBtn
        visible: root.trailingIcon !== ""
        width: visible ? 34 : 0
        height: 34
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        radius: trailMouse.pressed ? 10 : 17
        color: Theme.m3SurfaceContainerHighest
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

    // 3. Tabular Percentage Readout
    Text {
        id: readoutLbl
        width: 40
        anchors.right: trailBtn.visible ? trailBtn.left : parent.right
        anchors.rightMargin: trailBtn.visible ? 8 : 0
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

    // 4. Split Track + Vertical Stop-Bar Thumb
    Item {
        id: trackZone
        anchors.left: leadBtn.right
        anchors.leftMargin: 12
        anchors.right: readoutLbl.left
        anchors.rightMargin: 10
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        readonly property int gapHalf: root.dragging ? 7 : 6
        readonly property real splitX: Math.max(4, Math.min(width - 4, width * root.effectiveRatio))

        // Active Left Segment
        Rectangle {
            readonly property real segW: Math.max(0, trackZone.splitX - trackZone.gapHalf)
            visible: segW > 2
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: segW
            height: 30
            topLeftRadius: 15
            bottomLeftRadius: 15
            topRightRadius: 4
            bottomRightRadius: 4
            color: root.muted ? Theme.m3Outline : Theme.m3Primary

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

        // Inactive Right Segment
        Rectangle {
            readonly property real segW: Math.max(0, trackZone.width - trackZone.splitX - trackZone.gapHalf)
            visible: segW > 2
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: segW
            height: 30
            topLeftRadius: 4
            bottomLeftRadius: 4
            topRightRadius: 15
            bottomRightRadius: 15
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

            // Official M3 4dp End-Stop Indicator Dot
            Rectangle {
                visible: parent.width > 16
                width: 4
                height: 4
                radius: 2
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.m3OnSecondaryContainer
                opacity: 0.7
            }
        }

        // Vertical Stop-Bar Handle
        Rectangle {
            id: handle
            width: root.dragging ? 6 : 4
            height: root.dragging ? 40 : 36
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            x: trackZone.splitX - width / 2
            color: root.muted ? Theme.m3Outline : Theme.m3Primary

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
