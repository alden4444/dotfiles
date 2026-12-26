import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../config"
import "../../theme"
import "../../components"

// Bottom-centre Material 3 Expressive OSD Pill:
// Morphs width & internal layout seamlessly across Volume, Brightness, Mode toggles, and Workspace switches.
PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    readonly property string screenName: modelData ? modelData.name : ""
    readonly property string focusedMonName: Hyprland.focusedMonitor?.name ?? ""
    readonly property bool isTargetScreen: {
        if (ShellState.osdScreenName !== "")
            return ShellState.osdScreenName === screenName;
        if (focusedMonName !== "")
            return focusedMonName === screenName;
        return Quickshell.screens.length === 0 || Quickshell.screens[0] === modelData;
    }
    readonly property bool shown: ShellState.osdVisible && isTargetScreen

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:osd"
    exclusionMode: ExclusionMode.Ignore

    anchors.bottom: true
    margins.bottom: 64
    implicitWidth: Math.max(360, Math.ceil(root.targetWidth + 64))
    implicitHeight: 96
    color: "transparent"
    visible: shown || pill.opacity > 0.01
    mask: Region {}

    readonly property real targetWidth: {
        if (ShellState.osdKind === "level") return 284;
        if (ShellState.osdKind === "workspace") return Math.max(196, wsOsdRow.implicitWidth + 76);
        return Math.max(190, modeLabel.implicitWidth + 84);
    }

    M3ElevationCard {
        id: pill
        anchors.centerIn: parent
        width: root.targetWidth
        height: 52
        radius: 26
        fill: M3Theme.m3SurfaceContainerHigh
        shadowOffsetY: 6
        shadowSpread: 26

        opacity: root.shown ? 1.0 : 0.0
        scale: root.shown ? 1.0 : 0.88
        transform: Translate {
            y: root.shown ? 0 : 20
            Behavior on y {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.fastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.fastSpatialBezier
                }
            }
        }

        Behavior on width {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastSpatialBezier
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastEffectsMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastEffectsBezier
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastSpatialBezier
            }
        }

        // Leading Tonal Icon Badge
        Rectangle {
            id: iconBadge
            width: 36
            height: 36
            radius: ShellState.osdMuted ? 11 : 18
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            color: ShellState.osdMuted ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3PrimaryContainer

            Behavior on radius {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.fastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.fastSpatialBezier
                }
            }
            Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

            M3Icon {
                anchors.centerIn: parent
                name: ShellState.osdIcon
                size: 19
                filled: !ShellState.osdMuted
                color: ShellState.osdMuted ? M3Theme.m3OnSurfaceVariant : M3Theme.m3OnPrimaryContainer
            }
        }

        // ── Branch 1: Split-Track Level Bar (Volume / Brightness) ──
        Item {
            visible: ShellState.osdKind === "level"
            anchors.left: iconBadge.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            height: 24

            Item {
                id: miniTrack
                anchors.left: parent.left
                anchors.right: pctReadout.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                height: 12

                readonly property real splitX: width * ShellState.osdValue

                Rectangle {
                    visible: width > 2
                    anchors.left: parent.left
                    height: 12
                    width: Math.max(0, miniTrack.splitX - 3)
                    topLeftRadius: 6
                    bottomLeftRadius: 6
                    topRightRadius: 2
                    bottomRightRadius: 2
                    color: ShellState.osdMuted ? M3Theme.m3Outline : M3Theme.m3Primary
                    Behavior on width {
                        NumberAnimation {
                            duration: M3Theme.dur(M3Theme.fastSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: M3Theme.fastSpatialBezier
                        }
                    }
                }

                Rectangle {
                    width: 3
                    height: 18
                    radius: 1.5
                    x: Math.max(0, Math.min(miniTrack.width - 3, miniTrack.splitX - 1.5))
                    anchors.verticalCenter: parent.verticalCenter
                    color: ShellState.osdMuted ? M3Theme.m3Outline : M3Theme.m3Primary
                    Behavior on x {
                        NumberAnimation {
                            duration: M3Theme.dur(M3Theme.fastSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: M3Theme.fastSpatialBezier
                        }
                    }
                }

                Rectangle {
                    visible: width > 2
                    anchors.right: parent.right
                    height: 12
                    width: Math.max(0, miniTrack.width - miniTrack.splitX - 3)
                    topLeftRadius: 2
                    bottomLeftRadius: 2
                    topRightRadius: 6
                    bottomRightRadius: 6
                    color: M3Theme.m3SecondaryContainer
                    Behavior on width {
                        NumberAnimation {
                            duration: M3Theme.dur(M3Theme.fastSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: M3Theme.fastSpatialBezier
                        }
                    }
                }
            }

            M3Text {
                id: pctReadout
                width: 40
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignRight
                role: "labelMedium"
                emphasized: true
                tabular: true
                text: ShellState.osdMuted ? "Mute" : `${Math.round(ShellState.osdValue * 100)}%`
                color: M3Theme.m3OnSurface
            }
        }

        // ── Branch 2: Expressive Workspace Pill Strip ──
        Row {
            id: wsOsdRow
            visible: ShellState.osdKind === "workspace"
            anchors.left: iconBadge.right
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Repeater {
                model: Math.max(5, ShellState.osdWorkspaceTotal)

                delegate: Rectangle {
                    required property int index
                    readonly property int wsNum: index + 1
                    readonly property bool active: wsNum === ShellState.osdWorkspaceId

                    width: active ? 28 : 8
                    height: active ? 20 : 8
                    radius: height / 2
                    anchors.verticalCenter: parent.verticalCenter
                    color: active ? M3Theme.m3Primary : M3Theme.withAlpha(M3Theme.m3OnSurfaceVariant, 0.36)

                    Behavior on width {
                        NumberAnimation {
                            duration: M3Theme.dur(M3Theme.fastSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: M3Theme.fastSpatialBezier
                        }
                    }

                    M3Text {
                        visible: parent.active
                        anchors.centerIn: parent
                        role: "labelSmall"
                        emphasized: true
                        tabular: true
                        text: String(parent.wsNum)
                        color: M3Theme.m3OnPrimary
                    }
                }
            }
        }

        // ── Branch 3: Mode Status Pill ──
        M3Text {
            id: modeLabel
            visible: ShellState.osdKind === "mode"
            anchors.left: iconBadge.right
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            role: "labelLarge"
            emphasized: true
            text: ShellState.osdLabel
            color: M3Theme.m3OnSurface
        }
    }
}
