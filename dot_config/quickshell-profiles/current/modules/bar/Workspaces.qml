import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../theme"

// Material 3 Expressive Morphing Workspace Pills:
// Inactive = compact 8px rounded squircle in m3SurfaceContainerHigh;
// Active   = expanded stadium pill in m3PrimaryTone with m3OnPrimaryTone ink.
Row {
    id: root

    required property var screen
    property int pillHeight: 24
    spacing: 6

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)

    Repeater {
        model: {
            const mon = root.monitor;
            return Hyprland.workspaces.values
                .filter(w => w.id > 0 && mon && w.monitor && w.monitor.id === mon.id)
                .sort((a, b) => a.id - b.id);
        }

        delegate: Rectangle {
            id: pill
            required property var modelData

            readonly property bool isActive: root.monitor
                && root.monitor.activeWorkspace
                && root.monitor.activeWorkspace.id === modelData.id

            height: root.pillHeight
            width: isActive
                ? Math.max(height + 14, label.implicitWidth + 20)
                : Math.max(height, label.implicitWidth + 12)
            radius: pillMa.pressed ? 6 : (isActive ? height / 2 : 8)
            color: isActive
                ? Theme.m3PrimaryTone
                : (pillHover.hovered ? Theme.m3SurfaceContainerHighest : Theme.m3SurfaceContainerHigh)

            Behavior on width {
                NumberAnimation {
                    duration: Theme.dur(Theme.m3FastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Theme.m3FastSpatialBezier
                }
            }
            Behavior on radius {
                NumberAnimation {
                    duration: Theme.dur(Theme.m3FastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Theme.m3FastSpatialBezier
                }
            }
            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

            HoverHandler { id: pillHover; cursorShape: Qt.PointingHandCursor }

            Text {
                id: label
                anchors.centerIn: parent
                text: pill.modelData.name
                color: pill.isActive ? Theme.m3OnPrimaryTone : Theme.m3OnSurfaceVariant
                font.family: Theme.m3FontSans
                font.pixelSize: 12
                font.features: ({ "tnum": 1 })
                font.variableAxes: ({
                    "wght": pill.isActive ? 700 : 500,
                    "GRAD": Theme.m3OpticalGrad,
                    "ROND": 100
                })
            }

            MouseArea {
                id: pillMa
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`workspace ${pill.modelData.id}`)
            }
        }
    }
}
