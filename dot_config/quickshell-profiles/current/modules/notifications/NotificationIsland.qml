import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import "../../theme"
import "../../theme/M3Shapes.js" as M3Shapes
import "../../services"
import "../../config"

// Material 3 Expressive Oversized-Radius Notification Content (hosted inside Bar.qml's 32px-radius notifCard).
// Uses real M3X tonal container roles + expressive Scallop / Squircle icon badges:
//   - Critical urgency -> m3ErrorContainer + 12-lobe M3X Sunny Scallop badge in m3Error
//   - Low urgency      -> m3TertiaryContainer + soft 15px superellipse squircle badge in m3SurfaceContainer
//   - Normal urgency   -> m3PrimaryContainer + 8-lobe M3X Cookie Scallop badge in m3SurfaceContainer
Item {
    id: root

    property var notif: null
    implicitHeight: Math.max(48, outerCol.implicitHeight)

    readonly property bool isCritical: Boolean(notif && notif.urgency === NotificationUrgency.Critical)
    readonly property bool isLow: Boolean(notif && notif.urgency === NotificationUrgency.Low)

    readonly property color containerColor: isCritical
        ? Theme.m3ErrorContainer
        : (isLow ? Theme.m3TertiaryContainer : Theme.m3PrimaryContainer)

    readonly property color inkMain: isCritical
        ? Theme.m3OnErrorContainer
        : (isLow ? Theme.m3OnTertiaryContainer : Theme.m3OnPrimaryContainer)

    readonly property color inkSub: Theme.alpha(inkMain, 0.78)

    readonly property color badgeFill: isCritical
        ? Theme.m3Error
        : Theme.m3SurfaceContainer

    readonly property color badgeInk: isCritical
        ? Theme.m3OnError
        : Theme.m3PrimaryTone

    readonly property string nIcon: {
        if (notif && (notif.appIcon || "") !== "") {
            const p = Quickshell.iconPath(notif.appIcon, true);
            if (p !== "") return p;
        }
        return (notif && (notif.image || "") !== "") ? notif.image : "";
    }

    readonly property var notifActions: (notif && notif.actions)
        ? Array.from(notif.actions.values !== undefined ? notif.actions.values : notif.actions)
        : []

    Column {
        id: outerCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Item {
            width: parent.width
            height: Math.max(46, ncol.implicitHeight)

            // Expressive Scallop / Soft Squircle Icon Badge (46x46)
            Item {
                id: badge
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 46
                height: 46

                // Soft squircle for Low urgency
                Rectangle {
                    visible: root.isLow
                    anchors.fill: parent
                    radius: 15
                    color: root.badgeFill
                }

                // 8-lobe M3X Cookie Scallop (Normal) or 12-lobe Sunny Scallop (Critical)
                Shape {
                    visible: !root.isLow
                    anchors.fill: parent
                    antialiasing: true
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeWidth: 0
                        strokeColor: "transparent"
                        fillColor: root.badgeFill
                        PathSvg {
                            path: root.isCritical
                                ? M3Shapes.scallopPath(46, 12, 0.085)
                                : M3Shapes.scallopPath(46, 8, 0.105)
                        }
                    }
                }

                IconImage {
                    id: appImg
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    mipmap: true
                    source: root.nIcon
                    visible: root.nIcon !== "" && status === Image.Ready
                }

                Text {
                    anchors.centerIn: parent
                    visible: !appImg.visible
                    text: root.isCritical ? "priority_high" : (root.isLow ? "info" : "notifications_active")
                    color: root.badgeInk
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 21
                    font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                }
            }

            Column {
                id: ncol
                anchors.left: badge.right
                anchors.leftMargin: 14
                anchors.right: dismissChip.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    visible: text !== ""
                    text: root.notif ? (root.notif.appName || "") : ""
                    color: root.inkSub
                    font.family: Theme.m3FontSans
                    font.pixelSize: 11
                    font.letterSpacing: 0.2
                    font.variableAxes: ({ "wght": 700, "GRAD": 0, "ROND": 100 })
                }

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: root.notif ? (root.notif.summary || "Notification") : ""
                    color: root.inkMain
                    font.family: Theme.m3FontSans
                    font.pixelSize: 14
                    font.variableAxes: ({ "wght": 700, "GRAD": 0, "ROND": 100 })
                }

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    visible: Config.notifShowBody && Boolean(root.notif && root.notif.body)
                    textFormat: Text.PlainText
                    text: root.notif ? String(root.notif.body || "").replace(/<[^>]*>/g, "") : ""
                    color: root.inkSub
                    font.family: Theme.m3FontSans
                    font.pixelSize: 12
                    font.variableAxes: ({ "wght": 500, "GRAD": 0, "ROND": 0 })
                }
            }

            Rectangle {
                id: dismissChip
                anchors.right: parent.right
                anchors.top: parent.top
                width: 30
                height: 30
                radius: 15
                color: popMa.containsMouse ? Theme.alpha(root.inkMain, 0.12) : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "close"
                    color: root.inkMain
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 16
                    font.variableAxes: ({ "FILL": 0, "wght": 600, "GRAD": 0, "opsz": 20 })
                }
            }

            MouseArea {
                id: popMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: Notifications.popupHovered = true
                onExited: Notifications.popupHovered = false
                onClicked: if (root.notif) Notifications.hidePopup(root.notif)
            }
        }

        // Optional Action Pills Row
        Row {
            visible: root.notifActions.length > 0
            leftPadding: 60
            spacing: 8

            Repeater {
                model: root.notifActions.slice(0, 3)
                delegate: Rectangle {
                    id: actBtn
                    required property var modelData
                    height: 30
                    width: actTxt.implicitWidth + 22
                    radius: actMa.pressed ? 9 : 15
                    color: Theme.m3SurfaceContainer

                    Behavior on radius {
                        NumberAnimation {
                            duration: Theme.dur(Theme.m3FastSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: Theme.m3FastSpatialBezier
                        }
                    }

                    Text {
                        id: actTxt
                        anchors.centerIn: parent
                        text: actBtn.modelData.text || "Open"
                        color: Theme.m3OnSurface
                        font.family: Theme.m3FontSans
                        font.pixelSize: 12
                        font.variableAxes: ({ "wght": 600, "ROND": 100 })
                    }

                    MouseArea {
                        id: actMa
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            actBtn.modelData.invoke();
                            if (root.notif) Notifications.hidePopup(root.notif);
                        }
                    }
                }
            }
        }
    }
}
