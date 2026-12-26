import QtQuick
import "../../theme"
import "../../services"
import "../../components"
import "../../config"

// Material 3 Expressive OSD Pill Content (hosted inside Bar.qml's transientHost).
// Features a tonal leading icon badge, M3X split-track level indicator with vertical stop-bar,
// and tabular Google Sans Flex percentage readout.
Item {
    id: root

    implicitHeight: 34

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
    Timer { id: settleTimer; interval: Theme.dSpring; onTriggered: root.settled = true }

    readonly property bool isMode: OsdState.kind === "mode"
    readonly property real modeWidth: modeRow.implicitWidth

    readonly property string levelGlyph: {
        if (OsdState.kind === "brightness")
            return frac > 0.5 ? "light_mode" : "brightness_medium";
        if (muted)
            return "volume_off";
        return frac > 0.5 ? "volume_up" : (frac > 0 ? "volume_down" : "volume_mute");
    }

    // 1. Generic Toggle-Mode Indicator (e.g. Do Not Disturb / Night Light / Game Mode)
    Row {
        id: modeRow
        anchors.centerIn: parent
        spacing: 10
        visible: root.isMode

        Rectangle {
            width: 28
            height: 28
            radius: OsdState.modeOn ? 14 : 9
            anchors.verticalCenter: parent.verticalCenter
            color: OsdState.modeOn ? Theme.m3PrimaryTone : Theme.m3SurfaceContainerHigh

            ModeIcon {
                anchors.centerIn: parent
                icon: OsdState.modeIcon
                on: OsdState.modeOn
                size: 16
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: OsdState.modeLabel
            color: Theme.m3OnSurface
            font.family: Theme.m3FontSans
            font.pixelSize: 13
            font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
        }
    }

    // 2. Leading Tonal Icon Badge (Volume / Brightness)
    Rectangle {
        id: glyphBadge
        visible: !root.isMode
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        radius: root.muted ? 10 : 16
        color: root.muted ? Theme.m3SurfaceContainerHigh : Theme.m3PrimaryContainer

        Behavior on radius {
            NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
        }
        Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

        Text {
            anchors.centerIn: parent
            text: root.levelGlyph
            color: root.muted ? Theme.m3OnSurfaceVariant : Theme.m3OnPrimaryContainer
            font.family: Theme.m3FontIcon
            font.pixelSize: 18
            font.variableAxes: ({
                "FILL": root.muted ? 0 : 1,
                "wght": 500,
                "GRAD": 0,
                "opsz": 20
            })
        }
    }

    // 3. Tabular Percentage Readout
    Text {
        id: pct
        visible: !root.isMode
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 42
        horizontalAlignment: Text.AlignRight
        text: root.muted ? "Mute" : `${OsdState.value}%`
        color: Theme.m3OnSurfaceVariant
        font.family: Theme.m3FontSans
        font.pixelSize: 12
        font.features: ({ "tnum": 1 })
        font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
    }

    // 4. Official M3X Split-Track Level Bar
    Item {
        id: trackZone
        visible: !root.isMode
        anchors.left: glyphBadge.right
        anchors.right: pct.left
        anchors.leftMargin: 12
        anchors.rightMargin: 10
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        readonly property real barW: 4
        readonly property real gapHalf: barW / 2 + 5
        readonly property real trackH: Math.max(12, Math.min(20, Config.osdBarHeight * 2))
        readonly property real splitX: Math.max(barW / 2, Math.min(width - barW / 2, width * root.effectiveFrac))

        // Active Left Segment
        Rectangle {
            readonly property real segW: Math.max(0, trackZone.splitX - trackZone.gapHalf)
            visible: segW > 3
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: segW
            height: trackZone.trackH
            topLeftRadius: Math.min(trackZone.trackH / 2, segW / 2)
            bottomLeftRadius: Math.min(trackZone.trackH / 2, segW / 2)
            topRightRadius: Math.min(4, segW / 2)
            bottomRightRadius: Math.min(4, segW / 2)
            color: root.muted ? Theme.m3Outline : Theme.m3PrimaryTone

            Behavior on width {
                enabled: root.settled
                NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
            }
            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }

        // Inactive Right Segment + 4px End-Stop Dot
        Rectangle {
            readonly property real segW: Math.max(0, trackZone.width - trackZone.splitX - trackZone.gapHalf)
            visible: segW > 3
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: segW
            height: trackZone.trackH
            topLeftRadius: Math.min(4, segW / 2)
            bottomLeftRadius: Math.min(4, segW / 2)
            topRightRadius: Math.min(trackZone.trackH / 2, segW / 2)
            bottomRightRadius: Math.min(trackZone.trackH / 2, segW / 2)
            color: Theme.m3SecondaryContainer

            Behavior on width {
                enabled: root.settled
                NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
            }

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
            width: trackZone.barW
            height: trackZone.trackH + 8
            radius: 2
            anchors.verticalCenter: parent.verticalCenter
            x: trackZone.splitX - width / 2
            color: root.muted ? Theme.m3Outline : Theme.m3PrimaryTone

            Behavior on x {
                enabled: root.settled
                NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
            }
            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }
    }
}
