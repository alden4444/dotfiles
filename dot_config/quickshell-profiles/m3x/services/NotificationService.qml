pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "../config"

Singleton {
    id: root

    function asArray(m) {
        if (!m) return [];
        if (Array.isArray(m)) return m;
        if (m.values !== undefined) return Array.from(m.values);
        return [];
    }

    readonly property var list: asArray(server.trackedNotifications).slice().reverse()
    readonly property int count: list.length

    property var poppedIds: []
    property bool popupHovered: false

    readonly property var popups: (ShellConfig.dnd || ShellState.quickSettingsOpen || ShellState.calendarOpen)
        ? []
        : list.filter(n => n && poppedIds.indexOf(n.id) >= 0).slice(0, 3)

    onPopupsChanged: {
        if (popups.length > 0 && !popupHovered) dismissTimer.restart();
        else if (popups.length === 0) dismissTimer.stop();
    }

    onPopupHoveredChanged: {
        if (popupHovered) dismissTimer.stop();
        else if (popups.length > 0) dismissTimer.restart();
    }

    Timer {
        id: dismissTimer
        interval: {
            const top = root.popups.length > 0 ? root.popups[0] : null;
            return (top && top.urgency === NotificationUrgency.Critical)
                ? ShellConfig.notifTimeoutCritical
                : ShellConfig.notifTimeout;
        }
        onTriggered: {
            if (root.popups.length > 0) {
                const oldest = root.popups[root.popups.length - 1];
                root.hidePopup(oldest);
            }
        }
    }

    function hidePopup(notif) {
        if (!notif) return;
        poppedIds = poppedIds.filter(id => id !== notif.id);
    }

    function dismiss(notif) {
        if (!notif) return;
        hidePopup(notif);
        notif.dismiss();
    }

    function clearAll() {
        poppedIds = [];
        for (const n of asArray(server.trackedNotifications).slice()) {
            if (n) n.dismiss();
        }
    }

    NotificationServer {
        id: server
        keepOnReload: false
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: notif => {
            notif.tracked = true;
            if (!ShellConfig.dnd) {
                root.poppedIds = [notif.id].concat(root.poppedIds.filter(id => id !== notif.id));
            }
        }
    }
}
