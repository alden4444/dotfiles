import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Services.Notifications
import "../../theme"
import "../../services"
import "../../components"

// Top-right Material 3 Expressive transient notification toast stack.
PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    readonly property string screenName: modelData ? modelData.name : ""
    readonly property string focusedMonName: Hyprland.focusedMonitor?.name ?? ""
    readonly property bool isFocusedMonitor: focusedMonName !== ""
        ? (focusedMonName === screenName)
        : (Quickshell.screens.length === 0 || Quickshell.screens[0] === modelData)
    readonly property var popups: isFocusedMonitor ? NotificationService.popups : []

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:notificationPopup"
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        right: true
    }
    margins.top: 44
    margins.right: 0

    implicitWidth: 424
    implicitHeight: Math.max(1, stackCol.implicitHeight + 44)
    color: "transparent"
    visible: popups.length > 0

    mask: Region {
        item: stackCol
    }

    HoverHandler {
        id: stackHover
        onHoveredChanged: NotificationService.popupHovered = hovered
    }

    Column {
        id: stackCol
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 8
        anchors.rightMargin: 12
        width: 380
        spacing: 10

        Repeater {
            model: root.popups

            delegate: M3ElevationCard {
                id: toast
                required property var modelData

                readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
                readonly property color fgMain: critical ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurface
                readonly property color fgSub: critical
                    ? M3Theme.withAlpha(M3Theme.m3OnErrorContainer, 0.82)
                    : M3Theme.m3OnSurfaceVariant

                width: stackCol.width
                height: innerCol.implicitHeight + 28
                radius: 24
                fill: critical ? M3Theme.m3ErrorContainer : M3Theme.m3SurfaceContainerHigh
                shadowOffsetY: 6
                shadowSpread: 26

                property bool entered: false
                Component.onCompleted: entered = true

                opacity: entered ? 1.0 : 0.0
                scale: entered ? 1.0 : 0.92
                transformOrigin: Item.TopRight
                transform: Translate {
                    x: toast.entered ? 0 : 28
                    Behavior on x {
                        NumberAnimation {
                            duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: M3Theme.defaultSpatialBezier
                        }
                    }
                }

                Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
                Behavior on scale {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.defaultSpatialBezier
                    }
                }

                Column {
                    id: innerCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 14
                    spacing: 8

                    Row {
                        width: parent.width
                        spacing: 12

                        // Leading App Icon Badge
                        Rectangle {
                            width: 38
                            height: 38
                            radius: 12
                            color: toast.critical ? M3Theme.m3Error : M3Theme.m3PrimaryContainer

                            readonly property string resolvedIcon: (toast.modelData.appIcon || "") !== ""
                                ? Quickshell.iconPath(toast.modelData.appIcon, true)
                                : ""

                            IconImage {
                                id: appImg
                                anchors.centerIn: parent
                                width: 22
                                height: 22
                                mipmap: true
                                visible: parent.resolvedIcon !== "" && status === Image.Ready
                                source: parent.resolvedIcon
                            }

                            M3Icon {
                                anchors.centerIn: parent
                                visible: !appImg.visible
                                name: toast.critical ? "priority_high" : "notifications"
                                size: 19
                                filled: true
                                color: toast.critical ? M3Theme.m3OnError : M3Theme.m3OnPrimaryContainer
                            }
                        }

                        // Text Column
                        Column {
                            width: Math.max(0, parent.width - 88)
                            spacing: 2

                            M3Text {
                                width: parent.width
                                role: "labelSmall"
                                text: toast.modelData.appName || "System"
                                color: toast.fgSub
                                elide: Text.ElideRight
                            }

                            M3Text {
                                width: parent.width
                                role: "titleSmall"
                                emphasized: true
                                text: toast.modelData.summary || "Notification"
                                color: toast.fgMain
                                elide: Text.ElideRight
                            }

                            M3Text {
                                visible: (toast.modelData.body || "") !== ""
                                width: parent.width
                                role: "bodySmall"
                                text: String(toast.modelData.body || "").replace(/<[^>]*>/g, "")
                                color: toast.fgSub
                                wrapMode: Text.Wrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }
                        }

                        // Close Button
                        M3IconButton {
                            size: 28
                            iconSize: 16
                            icon: "close"
                            variant: "standard"
                            onClicked: NotificationService.hidePopup(toast.modelData)
                        }
                    }

                    // Notification Actions Row
                    Row {
                        readonly property var acts: toast.modelData.actions
                            ? Array.from(toast.modelData.actions.values || toast.modelData.actions)
                            : []
                        visible: acts.length > 0
                        spacing: 8

                        Repeater {
                            model: parent.acts.slice(0, 3)

                            delegate: Rectangle {
                                id: actPill
                                required property var modelData
                                height: 30
                                width: actText.implicitWidth + 22
                                radius: actMouse.pressed ? 9 : 15
                                color: M3Theme.m3SecondaryContainer

                                Behavior on radius {
                                    NumberAnimation {
                                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                                        easing.type: Easing.Bezier
                                        easing.bezierCurve: M3Theme.fastSpatialBezier
                                    }
                                }

                                M3Text {
                                    id: actText
                                    anchors.centerIn: parent
                                    role: "labelMedium"
                                    emphasized: true
                                    text: actPill.modelData.text || "Open"
                                    color: M3Theme.m3OnSecondaryContainer
                                }

                                MouseArea {
                                    id: actMouse
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        actPill.modelData.invoke();
                                        NotificationService.hidePopup(toast.modelData);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
