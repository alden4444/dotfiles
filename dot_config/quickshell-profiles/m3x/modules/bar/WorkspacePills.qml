import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../config"
import "../../theme"
import "../../components"

// Expressive morphing workspace indicator:
// - Empty inactive workspace: 8x8 dot (onSurfaceVariant @ 36%)
// - Occupied inactive workspace: 20x20 tonal capsule (surfaceContainerHighest)
// - Active workspace: spring-expands to 36x24 primary stadium pill (fastSpatial spring)
Row {
    id: root

    required property var screen
    spacing: 6

    readonly property var monitor: screen ? Hyprland.monitorFor(screen) : null
    readonly property int activeId: (monitor && monitor.activeWorkspace) ? monitor.activeWorkspace.id : 1

    property bool _primed: false
    property int _prevActiveId: -1

    Timer {
        interval: 800
        running: true
        repeat: false
        onTriggered: {
            root._prevActiveId = root.activeId;
            root._primed = true;
        }
    }

    onActiveIdChanged: {
        if (!_primed || activeId <= 0) return;
        if (activeId !== _prevActiveId) {
            _prevActiveId = activeId;
            if (ShellConfig.workspaceOsd) {
                ShellState.showWorkspaceOsd(activeId, workspaceSlots.length, root.screen ? root.screen.name : "");
            }
        }
    }

    readonly property var occupiedMap: {
        const map = {};
        const mon = root.monitor;
        const vals = Hyprland.workspaces ? (Hyprland.workspaces.values || []) : [];
        for (const w of vals) {
            if (!w || w.id <= 0) continue;
            if (!mon || !w.monitor || w.monitor.id === mon.id) {
                map[w.id] = true;
            }
        }
        return map;
    }

    readonly property var workspaceSlots: {
        const ids = [1, 2, 3, 4, 5];
        for (const k of Object.keys(occupiedMap)) {
            const n = parseInt(k);
            if (n > 0 && ids.indexOf(n) < 0) ids.push(n);
        }
        if (activeId > 0 && ids.indexOf(activeId) < 0) ids.push(activeId);
        ids.sort((a, b) => a - b);
        return ids;
    }

    Repeater {
        model: root.workspaceSlots

        delegate: Item {
            id: slot
            required property int modelData

            readonly property bool isActive: modelData === root.activeId
            readonly property bool isOccupied: Boolean(root.occupiedMap[modelData])
            readonly property bool hovered: wsHover.hovered
            readonly property bool pressed: wsMouse.pressed

            width: isActive ? 36 : (isOccupied ? 20 : 14)
            height: 24
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined

            Behavior on width {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.fastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.fastSpatialBezier
                }
            }

            HoverHandler {
                id: wsHover
                cursorShape: Qt.PointingHandCursor
            }

            Rectangle {
                id: pill
                anchors.centerIn: parent
                width: slot.isActive ? 36 : (slot.isOccupied ? 20 : (slot.hovered ? 12 : 8))
                height: slot.isActive ? 22 : (slot.isOccupied ? 20 : (slot.hovered ? 12 : 8))
                radius: slot.pressed ? 6 : height / 2
                color: slot.isActive
                    ? M3Theme.m3Primary
                    : (slot.isOccupied
                        ? (slot.hovered ? M3Theme.m3SecondaryContainer : M3Theme.m3SurfaceContainerHighest)
                        : M3Theme.withAlpha(M3Theme.m3OnSurfaceVariant, slot.hovered ? 0.65 : 0.35))

                Behavior on width {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
                Behavior on height {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
                Behavior on radius {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
                Behavior on color {
                    ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) }
                }

                M3Text {
                    anchors.centerIn: parent
                    visible: slot.isActive || slot.isOccupied
                    opacity: (slot.isActive || slot.isOccupied) ? 1.0 : 0.0
                    role: "labelSmall"
                    emphasized: slot.isActive
                    tabular: true
                    text: String(slot.modelData)
                    color: slot.isActive ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                    Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
                }
            }

            MouseArea {
                id: wsMouse
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = "${slot.modelData}" })`)
            }
        }
    }
}
