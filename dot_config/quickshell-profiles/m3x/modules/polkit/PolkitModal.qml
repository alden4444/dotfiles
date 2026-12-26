import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../theme"
import "../../services"
import "../../components"

// Material 3 Expressive Polkit Privilege Escalation Dialog (surfaceContainerHigh + 28px cornerExtraLarge).
// Security: shows authentic action message + actionId, holds Exclusive keyboard focus, fail-closed cancel.
PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    readonly property string screenName: modelData ? modelData.name : ""
    readonly property string focusedMonName: Hyprland.focusedMonitor?.name ?? ""
    readonly property bool isFocusedMonitor: focusedMonName !== ""
        ? (focusedMonName === screenName)
        : (Quickshell.screens.length === 0 || Quickshell.screens[0] === modelData)
    readonly property bool active: PolkitService.active && isFocusedMonitor
    readonly property var flow: PolkitService.flow

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:polkit"
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    visible: active

    function submit() {
        if (flow && flow.isResponseRequired) {
            flow.submit(pwField.text);
            pwField.text = "";
        }
    }

    function cancel() {
        if (flow) flow.cancelAuthenticationRequest();
    }

    onActiveChanged: {
        if (active) {
            pwField.text = "";
            Qt.callLater(() => pwField.forceActiveFocus());
        }
    }

    Connections {
        target: PolkitService.flow
        ignoreUnknownSignals: true
        function onAuthenticationFailed() {
            pwField.text = "";
            pwField.forceActiveFocus();
        }
    }

    Rectangle {
        anchors.fill: parent
        color: M3Theme.withAlpha(M3Theme.m3Scrim, 0.48)

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancel()
        }
    }

    M3ElevationCard {
        anchors.centerIn: parent
        width: 432
        height: dialogCol.implicitHeight + 48
        radius: M3Theme.cornerExtraLarge
        fill: M3Theme.m3SurfaceContainerHigh
        shadowOffsetY: 12
        shadowSpread: 40

        MouseArea { anchors.fill: parent }

        Column {
            id: dialogCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 24
            spacing: 14

            Row {
                spacing: 12

                Rectangle {
                    width: 40
                    height: 40
                    radius: 14
                    color: M3Theme.m3PrimaryContainer

                    M3Icon {
                        anchors.centerIn: parent
                        name: "admin_panel_settings"
                        size: 22
                        filled: true
                        color: M3Theme.m3OnPrimaryContainer
                    }
                }

                M3Text {
                    anchors.verticalCenter: parent.verticalCenter
                    role: "titleLarge"
                    emphasized: true
                    text: "Authentication required"
                    color: M3Theme.m3OnSurface
                }
            }

            M3Text {
                width: parent.width
                role: "bodyMedium"
                text: root.flow ? (root.flow.message || "An application is requesting elevated privileges.") : ""
                color: M3Theme.m3OnSurface
                wrapMode: Text.Wrap
            }

            M3Text {
                visible: root.flow !== null && (root.flow.actionId || "") !== ""
                width: parent.width
                role: "labelSmall"
                mono: true
                text: root.flow ? (root.flow.actionId || "") : ""
                color: M3Theme.m3OnSurfaceVariant
                elide: Text.ElideRight
            }

            Rectangle {
                width: parent.width
                height: 52
                radius: 26
                color: M3Theme.m3SurfaceContainerHighest
                border.width: 2
                border.color: (root.flow && root.flow.failed) ? M3Theme.m3Error : M3Theme.m3Primary

                TextInput {
                    id: pwField
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 18
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: (root.flow && root.flow.responseVisible) ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "•"
                    color: M3Theme.m3OnSurface
                    font.family: M3Theme.fontSans
                    font.pixelSize: 16
                    clip: true
                    enabled: root.flow ? root.flow.isResponseRequired : false
                    onAccepted: root.submit()
                    Keys.onEscapePressed: root.cancel()

                    M3Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: pwField.text === ""
                        role: "bodyMedium"
                        text: (root.flow && root.flow.inputPrompt) ? root.flow.inputPrompt : "Password"
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }
            }

            M3Text {
                visible: root.flow !== null && (root.flow.failed || (root.flow.supplementaryMessage || "") !== "")
                width: parent.width
                role: "bodySmall"
                text: (root.flow && root.flow.supplementaryMessage)
                    ? root.flow.supplementaryMessage
                    : "Authentication failed — try again"
                color: M3Theme.m3Error
                wrapMode: Text.Wrap
            }

            Row {
                anchors.right: parent.right
                spacing: 8

                Rectangle {
                    height: 40
                    width: cancelTxt.implicitWidth + 32
                    radius: 20
                    color: M3Theme.m3SurfaceContainerHighest

                    M3Text {
                        id: cancelTxt
                        anchors.centerIn: parent
                        role: "labelLarge"
                        text: "Cancel"
                        color: M3Theme.m3OnSurface
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.cancel()
                    }
                }

                Rectangle {
                    height: 40
                    width: authTxt.implicitWidth + 36
                    radius: 20
                    color: M3Theme.m3Primary

                    M3Text {
                        id: authTxt
                        anchors.centerIn: parent
                        role: "labelLarge"
                        emphasized: true
                        text: "Authenticate"
                        color: M3Theme.m3OnPrimary
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.submit()
                    }
                }
            }
        }
    }
}
