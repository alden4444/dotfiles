import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../theme"

// Official Material 3 Expressive Shape-Only Workspace Indicator (zero plain "1 2 3 4" text list):
// - Active workspace on this monitor: spring-expands with overshoot into a thick 38x18 primary pill
// - Occupied inactive workspace: 16x11 soft tonal capsule (m3SecondaryContainer)
// - Empty inactive workspace: 8x8 compact tonal dot (m3SurfaceContainerHighest)
Row {
    id: root

    required property var screen
    property int pillHeight: 20
    spacing: 7

    readonly property var monitor: screen ? Hyprland.monitorFor(screen) : null
    readonly property int activeId: (monitor && monitor.activeWorkspace) ? monitor.activeWorkspace.id : 1
    readonly property var overshootCurve: Theme.springCurve(0.52, 8)
    readonly property int overshootMs: 390
    property int _rev: 0

    Connections {
        target: Hyprland
        function onRawEvent(ev) {
            const n = ev ? (ev.name || "") : "";
            if (n === "openwindow" || n === "closewindow" || n === "movewindow" || n === "movewindowv2"
                || n === "workspace" || n === "workspacev2" || n === "focusedmon" || n === "focusedmonv2") {
                Hyprland.refreshWorkspaces();
                root._rev++;
            }
        }
    }

    readonly property var occupiedMap: {
        const _ = root._rev;
        const map = ({});
        const vals = Hyprland.workspaces ? (Hyprland.workspaces.values || []) : [];
        for (let i = 0; i < vals.length; i++) {
            const w = vals[i];
            if (!w || w.id <= 0) continue;
            const winCount = (w.lastIpcObject && w.lastIpcObject.windows !== undefined)
                ? w.lastIpcObject.windows
                : 1;
            if (winCount > 0)
                map[w.id] = true;
        }
        return map;
    }

    readonly property var slots: {
        const ids = [1, 2, 3, 4, 5];
        const occ = Object.keys(root.occupiedMap);
        for (let i = 0; i < occ.length; i++) {
            const n = parseInt(occ[i]);
            if (n > 0 && ids.indexOf(n) < 0) ids.push(n);
        }
        if (root.activeId > 0 && ids.indexOf(root.activeId) < 0)
            ids.push(root.activeId);
        ids.sort((a, b) => a - b);
        return ids;
    }

    Repeater {
        model: root.slots

        delegate: Item {
            id: slot
            required property int modelData

            readonly property bool isActive: modelData === root.activeId
            readonly property bool isOccupied: Boolean(root.occupiedMap[modelData])
            readonly property bool hovered: slotHover.hovered
            readonly property bool pressed: slotMouse.pressed

            width: isActive ? 42 : (isOccupied ? 18 : 11)
            height: 24
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined

            Behavior on width {
                NumberAnimation {
                    duration: Theme.dur(root.overshootMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: root.overshootCurve
                }
            }

            HoverHandler {
                id: slotHover
                cursorShape: Qt.PointingHandCursor
            }

            Rectangle {
                anchors.centerIn: parent
                width: slot.pressed ? (slot.isActive ? 34 : 13)
                     : (slot.isActive ? 42 : (slot.isOccupied ? (slot.hovered ? 20 : 18) : (slot.hovered ? 12 : 9)))
                height: slot.pressed ? 15
                      : (slot.isActive ? 20 : (slot.isOccupied ? 12 : (slot.hovered ? 12 : 9)))
                radius: slot.pressed ? 5 : height / 2
                color: slot.isActive
                    ? Theme.m3PrimaryTone
                    : (slot.isOccupied
                        ? (slot.hovered ? Theme.m3TertiaryContainer : Theme.m3SecondaryContainer)
                        : (slot.hovered ? Theme.m3Outline : Theme.m3SurfaceContainerHighest))

                Behavior on width {
                    NumberAnimation {
                        duration: Theme.dur(Theme.m3OvershootMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3OvershootBezier
                    }
                }
                Behavior on height {
                    NumberAnimation {
                        duration: Theme.dur(Theme.m3OvershootMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3OvershootBezier
                    }
                }
                Behavior on radius {
                    NumberAnimation {
                        duration: Theme.dur(Theme.m3FastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3FastSpatialBezier
                    }
                }
                Behavior on color {
                    ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
                }
            }

            MouseArea {
                id: slotMouse
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = "${slot.modelData}" })`)
            }
        }
    }
}
