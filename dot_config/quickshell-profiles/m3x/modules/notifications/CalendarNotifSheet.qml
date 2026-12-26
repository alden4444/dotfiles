import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../config"
import "../../theme"
import "../../services"
import "../../components"

// Top-centre Material 3 Expressive Calendar + Notification Center sheet (opened from TopBar Clock).
PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    readonly property string screenName: modelData ? modelData.name : ""
    readonly property string focusedMonName: Hyprland.focusedMonitor?.name ?? ""
    readonly property bool isTargetScreen: {
        if (ShellState.activeScreenName !== "")
            return ShellState.activeScreenName === screenName;
        if (focusedMonName !== "")
            return focusedMonName === screenName;
        return Quickshell.screens.length === 0 || Quickshell.screens[0] === modelData;
    }
    readonly property bool open: ShellState.calendarOpen && isTargetScreen

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:calendar"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    visible: open || card.opacity > 0.01

    property int monthOffset: 0

    onOpenChanged: {
        if (open) {
            monthOffset = 0;
            Qt.callLater(() => escFocus.forceActiveFocus());
        }
    }

    readonly property date viewedDate: {
        const now = new Date();
        return new Date(now.getFullYear(), now.getMonth() + monthOffset, 1);
    }

    readonly property var calendarCells: {
        const now = new Date();
        const year = viewedDate.getFullYear();
        const month = viewedDate.getMonth();
        const firstDow = new Date(year, month, 1).getDay();
        const daysInMonth = new Date(year, month + 1, 0).getDate();
        const prevMonthDays = new Date(year, month, 0).getDate();

        const cells = [];
        for (let i = firstDow - 1; i >= 0; i--) {
            cells.push({ day: prevMonthDays - i, inMonth: false, today: false });
        }
        for (let d = 1; d <= daysInMonth; d++) {
            const isToday = (d === now.getDate() && month === now.getMonth() && year === now.getFullYear());
            cells.push({ day: d, inMonth: true, today: isToday });
        }
        while (cells.length < 42) {
            cells.push({ day: cells.length - (firstDow + daysInMonth) + 1, inMonth: false, today: false });
        }
        return cells;
    }

    Item {
        id: escFocus
        anchors.fill: parent
        focus: root.open
        Keys.onEscapePressed: ShellState.closeAllPanels()
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.open
        onClicked: ShellState.closeAllPanels()
    }

    M3ElevationCard {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 52
        width: 644
        height: 384
        radius: M3Theme.cornerExtraLargeIncreased
        fill: M3Theme.m3SurfaceContainer
        shadowOffsetY: 10
        shadowSpread: 36

        opacity: root.open ? 1.0 : 0.0
        scale: root.open ? 1.0 : 0.93
        transformOrigin: Item.Top
        transform: Translate {
            y: root.open ? 0 : -12
            Behavior on y {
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

        MouseArea { anchors.fill: parent }

        Row {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 16

            // ── LEFT: M3X Month Calendar Card ──
            Rectangle {
                width: 284
                height: parent.height
                radius: 24
                color: M3Theme.m3SurfaceContainerLow

                Column {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    // Month Header + Prev/Next
                    Item {
                        width: parent.width
                        height: 32

                        M3Text {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            role: "titleSmall"
                            emphasized: true
                            text: Qt.formatDateTime(root.viewedDate, "MMMM yyyy")
                            color: M3Theme.m3OnSurface
                        }

                        Row {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4

                            M3IconButton {
                                size: 30
                                iconSize: 17
                                icon: "chevron_left"
                                onClicked: root.monthOffset -= 1
                            }
                            M3IconButton {
                                visible: root.monthOffset !== 0
                                size: 30
                                iconSize: 15
                                icon: "today"
                                onClicked: root.monthOffset = 0
                            }
                            M3IconButton {
                                size: 30
                                iconSize: 17
                                icon: "chevron_right"
                                onClicked: root.monthOffset += 1
                            }
                        }
                    }

                    // Weekday Labels
                    Grid {
                        width: parent.width
                        columns: 7

                        Repeater {
                            model: ["S", "M", "T", "W", "T", "F", "S"]
                            delegate: Item {
                                required property string modelData
                                width: Math.floor(256 / 7)
                                height: 24

                                M3Text {
                                    anchors.centerIn: parent
                                    role: "labelSmall"
                                    emphasized: true
                                    text: modelData
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }
                        }
                    }

                    // 6x7 Day Cells
                    Grid {
                        width: parent.width
                        columns: 7
                        rowSpacing: 2

                        Repeater {
                            model: root.calendarCells
                            delegate: Item {
                                required property var modelData
                                width: Math.floor(256 / 7)
                                height: 36

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 32
                                    height: 32
                                    radius: modelData.today ? 16 : 10
                                    color: modelData.today ? M3Theme.m3Primary : "transparent"

                                    M3Text {
                                        anchors.centerIn: parent
                                        role: "labelMedium"
                                        emphasized: modelData.today
                                        tabular: true
                                        text: String(modelData.day)
                                        color: modelData.today
                                            ? M3Theme.m3OnPrimary
                                            : (modelData.inMonth
                                                ? M3Theme.m3OnSurface
                                                : M3Theme.withAlpha(M3Theme.m3OnSurfaceVariant, 0.36))
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ── RIGHT: M3X Notification History Feed ──
            Column {
                width: parent.width - 300
                height: parent.height
                spacing: 10

                Item {
                    width: parent.width
                    height: 32

                    M3Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        role: "titleSmall"
                        emphasized: true
                        text: NotificationService.count > 0
                            ? `Notifications (${NotificationService.count})`
                            : "Notifications"
                        color: M3Theme.m3OnSurface
                    }

                    Rectangle {
                        visible: NotificationService.count > 0
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        height: 28
                        width: clearLabel.implicitWidth + 20
                        radius: clrMouse.pressed ? 8 : 14
                        color: M3Theme.m3SecondaryContainer

                        M3Text {
                            id: clearLabel
                            anchors.centerIn: parent
                            role: "labelSmall"
                            emphasized: true
                            text: "Clear all"
                            color: M3Theme.m3OnSecondaryContainer
                        }

                        MouseArea {
                            id: clrMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: NotificationService.clearAll()
                        }
                    }
                }

                // Empty State
                Rectangle {
                    visible: NotificationService.count === 0
                    width: parent.width
                    height: parent.height - 42
                    radius: 24
                    color: M3Theme.m3SurfaceContainerLow

                    Column {
                        anchors.centerIn: parent
                        spacing: 8

                        M3Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            name: ShellConfig.dnd ? "do_not_disturb_on" : "notifications_none"
                            size: 32
                            color: M3Theme.m3Outline
                        }

                        M3Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            role: "bodyMedium"
                            text: ShellConfig.dnd ? "Do Not Disturb is active" : "All caught up"
                            color: M3Theme.m3OnSurfaceVariant
                        }
                    }
                }

                // Grouped Notification List (20px outer / 4px connected inner)
                ListView {
                    id: notifList
                    visible: NotificationService.count > 0
                    width: parent.width
                    height: parent.height - 42
                    clip: true
                    spacing: 3
                    model: NotificationService.list
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Rectangle {
                        id: nRow
                        required property var modelData
                        required property int index

                        readonly property bool isFirst: index === 0
                        readonly property bool isLast: index === NotificationService.count - 1

                        width: notifList.width
                        height: nCol.implicitHeight + 22
                        color: M3Theme.m3SurfaceContainerHigh
                        topLeftRadius: isFirst ? 20 : 4
                        topRightRadius: isFirst ? 20 : 4
                        bottomLeftRadius: isLast ? 20 : 4
                        bottomRightRadius: isLast ? 20 : 4

                        Column {
                            id: nCol
                            anchors.left: parent.left
                            anchors.right: dismissBtn.left
                            anchors.top: parent.top
                            anchors.margins: 12
                            spacing: 2

                            M3Text {
                                width: parent.width
                                role: "labelSmall"
                                text: nRow.modelData.appName || "Application"
                                color: M3Theme.m3Primary
                                elide: Text.ElideRight
                            }

                            M3Text {
                                width: parent.width
                                role: "labelLarge"
                                emphasized: true
                                text: nRow.modelData.summary || "Notification"
                                color: M3Theme.m3OnSurface
                                elide: Text.ElideRight
                            }

                            M3Text {
                                visible: (nRow.modelData.body || "") !== ""
                                width: parent.width
                                role: "bodySmall"
                                text: String(nRow.modelData.body || "").replace(/<[^>]*>/g, "")
                                color: M3Theme.m3OnSurfaceVariant
                                wrapMode: Text.Wrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }
                        }

                        M3IconButton {
                            id: dismissBtn
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.top: parent.top
                            anchors.topMargin: 8
                            size: 28
                            iconSize: 15
                            icon: "close"
                            variant: "standard"
                            onClicked: NotificationService.dismiss(nRow.modelData)
                        }
                    }
                }
            }
        }
    }
}
