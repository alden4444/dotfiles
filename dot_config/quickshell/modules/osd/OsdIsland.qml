import QtQuick
import QtQuick.Shapes
import "../../theme"
import "../../theme/M3Shapes.js" as M3Shapes
import "../../services"
import "../../components"

// Material 3 Expressive Floating OSD Pill Content (hosted inside Bar.qml's bottom-centre osdCard).
// Features:
//   - Expressive 8-lobe M3X Cookie Scallop icon badge (rotates gently with level on overshoot spring)
//   - Thick 22px M3X rounded split-track with clear 14px detached thumb gap (7px each side)
//   - Detached 5x34 vertical pill thumb + official 5px M3 end-stop dot + bold tabular percentage
Item {
    id: root

    implicitHeight: 44
    readonly property var overshootCurve: Theme.springCurve(0.52, 8)
    readonly property int overshootMs: 390

    readonly property bool muted: OsdState.kind === "volume" && OsdState.muted
    readonly property real frac: Math.max(0, Math.min(1, OsdState.value / 100))
    readonly property real effectiveFrac: muted ? 0 : frac

    property bool settled: false
    Connections {
        target: OsdState
        function onActiveChanged() {
            if (OsdState.active) settleTimer.restart();
            else { root.settled = false; settleTimer.stop(); }
        }
    }
    Timer { id: settleTimer; interval: 120; onTriggered: root.settled = true }

    readonly property bool isMode: OsdState.kind === "mode"
    readonly property real modeWidth: modeRow.implicitWidth

    readonly property string levelGlyph: {
        if (OsdState.kind === "brightness")
            return frac > 0.5 ? "light_mode" : "brightness_medium";
        if (muted)
            return "volume_off";
        return frac > 0.5 ? "volume_up" : (frac > 0 ? "volume_down" : "volume_mute");
    }

    // 1. Generic Toggle-Mode Indicator (e.g. Night Light / Game Mode / DND)
    Row {
        id: modeRow
        anchors.centerIn: parent
        spacing: 12
        visible: root.isMode

        Item {
            width: 38
            height: 38
            anchors.verticalCenter: parent.verticalCenter

            Shape {
                anchors.fill: parent
                antialiasing: true
                preferredRendererType: Shape.CurveRenderer
                rotation: OsdState.modeOn ? 22.5 : 0
                Behavior on rotation {
                    NumberAnimation {
                        duration: Theme.dur(Theme.m3OvershootMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3OvershootBezier
                    }
                }
                ShapePath {
                    strokeWidth: 0
                    strokeColor: "transparent"
                    fillColor: OsdState.modeOn ? Theme.m3PrimaryTone : Theme.m3SurfaceContainerHighest
                    PathSvg { path: M3Shapes.scallopPath(38, 8, 0.10) }
                }
            }

            ModeIcon {
                anchors.centerIn: parent
                icon: OsdState.modeIcon
                on: OsdState.modeOn
                size: 18
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: OsdState.modeLabel
            color: Theme.m3OnSurface
            font.family: Theme.m3FontSans
            font.pixelSize: 14
            font.variableAxes: ({ "wght": 700, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
        }
    }

    // 2. Leading M3X 8-Scallop Cookie Icon Badge (Volume / Brightness)
    Item {
        id: glyphBadge
        visible: !root.isMode
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 44
        height: 44

        Shape {
            anchors.fill: parent
            antialiasing: true
            preferredRendererType: Shape.CurveRenderer
            rotation: root.muted ? 0 : (root.frac * 45)

            Behavior on rotation {
                enabled: root.settled
                NumberAnimation {
                    duration: Theme.dur(root.overshootMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: root.overshootCurve
                }
            }

            ShapePath {
                strokeWidth: 0
                strokeColor: "transparent"
                fillColor: root.muted ? Theme.m3SurfaceContainerHighest : Theme.m3PrimaryContainer
                Behavior on fillColor { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                PathSvg { path: M3Shapes.scallopPath(44, 8, 0.10) }
            }
        }

        Text {
            anchors.centerIn: parent
            text: root.levelGlyph
            color: root.muted ? Theme.m3OnSurfaceVariant : Theme.m3OnPrimaryContainer
            font.family: Theme.m3FontIcon
            font.pixelSize: 20
            font.variableAxes: ({
                "FILL": root.muted ? 0 : 1,
                "wght": 600,
                "GRAD": 0,
                "opsz": 20
            })
        }
    }

    // 3. Bold Tabular Percentage Readout
    Text {
        id: pct
        visible: !root.isMode
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 46
        horizontalAlignment: Text.AlignRight
        text: root.muted ? "Mute" : `${OsdState.value}%`
        color: Theme.m3OnSurface
        font.family: Theme.m3FontSans
        font.pixelSize: 14
        font.features: ({ "tnum": 1 })
        font.variableAxes: ({ "wght": 700, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
    }

    // 4. Thick M3X Rounded Split-Track + Clear Detached Vertical Pill Thumb
    Item {
        id: trackZone
        visible: !root.isMode
        anchors.left: glyphBadge.right
        anchors.right: pct.left
        anchors.leftMargin: 14
        anchors.rightMargin: 12
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        readonly property real barW: 5
        readonly property real gapHalf: barW / 2 + 7 // Clear 7px detached gap on EACH side of the thumb!
        readonly property real trackH: 22
        readonly property real splitX: Math.max(barW / 2, Math.min(width - barW / 2, width * root.effectiveFrac))

        // Active Left Segment (11px outer stadium cap, 5px inner face)
        Rectangle {
            readonly property real segW: Math.max(0, trackZone.splitX - trackZone.gapHalf)
            visible: segW > 4
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: segW
            height: trackZone.trackH
            topLeftRadius: Math.min(11, segW / 2)
            bottomLeftRadius: Math.min(11, segW / 2)
            topRightRadius: Math.min(5, segW / 2)
            bottomRightRadius: Math.min(5, segW / 2)
            color: root.muted ? Theme.m3Outline : Theme.m3PrimaryTone

            Behavior on width {
                enabled: root.settled
                NumberAnimation {
                    duration: Theme.dur(root.overshootMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: root.overshootCurve
                }
            }
            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }

        // Inactive Right Segment + Official 5px End-Stop Dot
        Rectangle {
            readonly property real segW: Math.max(0, trackZone.width - trackZone.splitX - trackZone.gapHalf)
            visible: segW > 4
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: segW
            height: trackZone.trackH
            topLeftRadius: Math.min(5, segW / 2)
            bottomLeftRadius: Math.min(5, segW / 2)
            topRightRadius: Math.min(11, segW / 2)
            bottomRightRadius: Math.min(11, segW / 2)
            color: Theme.m3SecondaryContainer

            Behavior on width {
                enabled: root.settled
                NumberAnimation {
                    duration: Theme.dur(root.overshootMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: root.overshootCurve
                }
            }

            Rectangle {
                visible: parent.width > 18
                width: 5
                height: 5
                radius: 2.5
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.m3OnSecondaryContainer
                opacity: 0.78
            }
        }

        // Detached Vertical Pill Thumb (5x34)
        Rectangle {
            width: trackZone.barW
            height: 34
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            x: trackZone.splitX - width / 2
            color: root.muted ? Theme.m3Outline : Theme.m3PrimaryTone

            Behavior on x {
                enabled: root.settled
                NumberAnimation {
                    duration: Theme.dur(root.overshootMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: root.overshootCurve
                }
            }
            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }
    }
}
