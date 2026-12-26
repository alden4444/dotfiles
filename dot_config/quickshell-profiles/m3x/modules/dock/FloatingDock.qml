import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import "../../config"
import "../../theme"
import "../../services"
import "../../components"

// Pixel Tablet / Googlebook OS Companion Floating Dock.
// Smart auto-dodge: rests cleanly on empty workspaces or when Launcher/QuickSettings is up,
// dodges tiled windows automatically, and springs back up when touching the bottom 4px edge.
Scope {
    id: dockScope

    required property var modelData
    readonly property string screenName: modelData ? modelData.name : ""
    readonly property var monitor: modelData ? Hyprland.monitorFor(modelData) : null
    readonly property int activeWsId: (monitor && monitor.activeWorkspace) ? monitor.activeWorkspace.id : 1

    readonly property bool workspaceOccupied: {
        if (AppsService.toplevels.length === 0) return false;
        const mon = dockScope.monitor;
        const vals = Hyprland.workspaces ? (Hyprland.workspaces.values || []) : [];
        const ws = vals.find(w => w && w.id === dockScope.activeWsId);
        if (!ws) return false;
        if (ws.lastIpcObject && ws.lastIpcObject.windows !== undefined)
            return ws.lastIpcObject.windows > 0;
        return AppsService.toplevels.length > 0;
    }

    readonly property bool shouldShow: {
        if (!ShellState.barVisible || ShellConfig.dockMode === "hidden") return false;
        if (ShellConfig.dockMode === "always") return true;
        return !workspaceOccupied
            || ShellState.launcherOpen
            || ShellState.quickSettingsOpen
            || peekHover.hovered
            || dockHover.hovered;
    }

    // 1. Thin 4px Bottom Hot-Edge Sensor (only active while auto-dodged in "smart" mode)
    PanelWindow {
        screen: dockScope.modelData
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell:dockPeek"
        exclusionMode: ExclusionMode.Ignore

        anchors {
            bottom: true
            left: true
            right: true
        }
        implicitHeight: 4
        color: "transparent"
        visible: ShellConfig.dockMode === "smart" && dockScope.workspaceOccupied && !dockScope.shouldShow

        HoverHandler {
            id: peekHover
        }
    }

    // 2. Centered Floating M3 Expressive Dock Pill
    PanelWindow {
        id: dockWin
        screen: dockScope.modelData
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell:dock"
        exclusionMode: ExclusionMode.Ignore

        anchors.bottom: true
        implicitWidth: Math.min(dockScope.modelData ? dockScope.modelData.width - 24 : 1800, dockCard.width + 120)
        implicitHeight: 112
        color: "transparent"
        visible: dockScope.shouldShow || dockCard.opacity > 0.01

        mask: Region {
            item: dockScope.shouldShow ? dockCard : null
        }

        M3ElevationCard {
            id: dockCard
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            width: dockRow.implicitWidth + 20
            height: 58
            radius: M3Theme.cornerExtraLarge
            fill: M3Theme.m3SurfaceContainer
            shadowOffsetY: 5
            shadowSpread: 24

            opacity: dockScope.shouldShow ? 1.0 : 0.0
            transform: Translate {
                y: dockScope.shouldShow ? 0 : 72
                Behavior on y {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.defaultSpatialBezier
                    }
                }
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.fastEffectsMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.fastEffectsBezier
                }
            }
            Behavior on width {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.fastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.fastSpatialBezier
                }
            }

            HoverHandler {
                id: dockHover
            }

            Row {
                id: dockRow
                anchors.centerIn: parent
                spacing: 6

                // App Drawer Trigger Button
                Item {
                    width: 44
                    height: 44
                    anchors.verticalCenter: parent.verticalCenter

                    HoverHandler { id: appBtnHover; cursorShape: Qt.PointingHandCursor }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 40
                        height: 40
                        radius: appBtnMouse.pressed ? 11 : (ShellState.launcherOpen ? 14 : 20)
                        color: ShellState.launcherOpen ? M3Theme.m3Primary : M3Theme.m3PrimaryContainer
                        scale: appBtnMouse.pressed ? 0.92 : 1.0

                        Behavior on radius {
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
                        Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

                        Rectangle {
                            anchors.fill: parent
                            radius: parent.radius
                            color: ShellState.launcherOpen ? M3Theme.m3OnPrimary : M3Theme.m3OnPrimaryContainer
                            opacity: appBtnHover.hovered ? M3Theme.stateHover : 0.0
                        }

                        M3Icon {
                            anchors.centerIn: parent
                            name: "apps"
                            size: 21
                            filled: ShellState.launcherOpen
                            color: ShellState.launcherOpen ? M3Theme.m3OnPrimary : M3Theme.m3OnPrimaryContainer
                        }
                    }

                    MouseArea {
                        id: appBtnMouse
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ShellState.toggleLauncher(dockScope.screenName)
                    }
                }

                // Subtle structural divider
                Rectangle {
                    width: 1
                    height: 26
                    anchors.verticalCenter: parent.verticalCenter
                    color: M3Theme.withAlpha(M3Theme.m3OutlineVariant, 0.45)
                }

                // Pinned & Running Applications
                Repeater {
                    model: AppsService.dockItems

                    delegate: Item {
                        id: appSlot
                        required property var modelData
                        width: 44
                        height: 46
                        anchors.verticalCenter: parent.verticalCenter

                        readonly property bool hovered: slotHover.hovered
                        readonly property bool pressed: slotMouse.pressed
                        readonly property bool focused: Boolean(modelData.focused)
                        readonly property bool running: (modelData.runningCount || 0) > 0

                        HoverHandler {
                            id: slotHover
                            cursorShape: Qt.PointingHandCursor
                        }

                        // Expressive morphing icon container
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            anchors.topMargin: 2
                            width: 40
                            height: 40
                            radius: appSlot.pressed ? 10 : (appSlot.focused ? 14 : 20)
                            color: appSlot.focused
                                ? M3Theme.m3SecondaryContainer
                                : (appSlot.hovered ? M3Theme.m3SurfaceContainerHigh : "transparent")
                            scale: appSlot.pressed ? 0.90 : (appSlot.hovered ? 1.05 : 1.0)

                            Behavior on radius {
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
                            Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

                            readonly property string resolvedIcon: Quickshell.iconPath(appSlot.modelData.iconName || "", true)

                            IconImage {
                                visible: parent.resolvedIcon !== ""
                                anchors.centerIn: parent
                                width: 26
                                height: 26
                                mipmap: true
                                source: parent.resolvedIcon
                            }

                            M3Icon {
                                visible: parent.resolvedIcon === ""
                                anchors.centerIn: parent
                                name: "apps"
                                size: 22
                                filled: appSlot.focused
                                color: appSlot.focused ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                            }
                        }

                        // Morphing Running / Focused Pill Indicator underneath
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            width: appSlot.focused ? 16 : (appSlot.running ? 6 : 0)
                            height: 4
                            radius: 2
                            opacity: appSlot.running ? 1.0 : 0.0
                            color: appSlot.focused ? M3Theme.m3Primary : M3Theme.m3Outline

                            Behavior on width {
                                NumberAnimation {
                                    duration: M3Theme.dur(M3Theme.fastSpatialMs)
                                    easing.type: Easing.Bezier
                                    easing.bezierCurve: M3Theme.fastSpatialBezier
                                }
                            }
                            Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
                            Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
                        }

                        // Floating M3 Tooltip Pill on Hover
                        Rectangle {
                            visible: appSlot.hovered
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: -36
                            width: tipLabel.implicitWidth + 18
                            height: 26
                            radius: 13
                            color: M3Theme.m3InverseSurface
                            z: 20

                            M3Text {
                                id: tipLabel
                                anchors.centerIn: parent
                                role: "labelSmall"
                                emphasized: true
                                text: appSlot.modelData.name
                                color: M3Theme.m3InverseOnSurface
                            }
                        }

                        MouseArea {
                            id: slotMouse
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mouse => {
                                if (mouse.button === Qt.MiddleButton && appSlot.modelData.entry) {
                                    ShellState.closeAllPanels();
                                    appSlot.modelData.entry.execute();
                                } else if (mouse.button === Qt.RightButton) {
                                    AppsService.togglePin(appSlot.modelData.key);
                                } else {
                                    AppsService.activateDockItem(appSlot.modelData);
                                }
                            }
                        }
                    }
                }

                // Trailing divider + Wallpaper Studio button
                Rectangle {
                    width: 1
                    height: 26
                    anchors.verticalCenter: parent.verticalCenter
                    color: M3Theme.withAlpha(M3Theme.m3OutlineVariant, 0.45)
                }

                M3IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 40
                    iconSize: 19
                    icon: "wallpaper"
                    variant: "tonal"
                    active: ShellState.launcherOpen && ShellState.launcherSeed === "/w "
                    onClicked: ShellState.toggleWallpaperStudio(dockScope.screenName)
                }
            }
        }
    }
}
