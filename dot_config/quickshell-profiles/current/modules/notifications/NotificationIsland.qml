import QtQuick
import Quickshell
import Quickshell.Widgets
import "../../theme"
import "../../services"
import "../../config"

// Material 3 Expressive Notification Popup Content (hosted inside Bar.qml's transientHost).
// Uses quiet icon resolution (`Quickshell.iconPath(..., true)`) with a Material Symbols Rounded fallback.
Item {
    id: root

    property var notif: null
    implicitHeight: Math.max(42, ncol.implicitHeight)

    readonly property string nIcon: {
        if (notif && (notif.appIcon || "") !== "") {
            const p = Quickshell.iconPath(notif.appIcon, true);
            if (p !== "") return p;
        }
        return (notif && (notif.image || "") !== "") ? notif.image : "";
    }

    Rectangle {
        id: badge
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 40
        height: 40
        radius: 14
        color: Theme.m3PrimaryContainer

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
            text: "notifications"
            color: Theme.m3OnPrimaryContainer
            font.family: Theme.m3FontIcon
            font.pixelSize: 20
            font.variableAxes: ({ "FILL": 1, "wght": 500, "GRAD": 0, "opsz": 20 })
        }
    }

    Column {
        id: ncol
        anchors.left: badge.right
        anchors.leftMargin: 12
        anchors.right: dismissChip.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            width: parent.width
            elide: Text.ElideRight
            visible: text !== ""
            text: root.notif ? (root.notif.appName || "") : ""
            color: Theme.m3PrimaryTone
            font.family: Theme.m3FontSans
            font.pixelSize: 11
            font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.notif ? (root.notif.summary || "Notification") : ""
            color: Theme.m3OnSurface
            font.family: Theme.m3FontSans
            font.pixelSize: 13
            font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            visible: Config.notifShowBody && Boolean(root.notif && root.notif.body)
            textFormat: Text.PlainText
            text: root.notif ? String(root.notif.body || "").replace(/<[^>]*>/g, "") : ""
            color: Theme.m3OnSurfaceVariant
            font.family: Theme.m3FontSans
            font.pixelSize: 12
            font.variableAxes: ({ "wght": 400, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
        }
    }

    Rectangle {
        id: dismissChip
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 28
        height: 28
        radius: 14
        color: popMa.containsMouse ? Theme.m3SurfaceContainerHigh : "transparent"

        Text {
            anchors.centerIn: parent
            text: "close"
            color: Theme.m3OnSurfaceVariant
            font.family: Theme.m3FontIcon
            font.pixelSize: 15
            font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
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
