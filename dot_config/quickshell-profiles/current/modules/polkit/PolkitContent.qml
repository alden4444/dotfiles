import QtQuick
import Quickshell
import "../../theme"
import "../../services"
import "../../components"

// Material 3 Expressive Polkit Authentication Prompt (hosted inside Bar.qml's morphHost).
// Preserves all security invariants: real message + Google Sans Code actionId, exclusive focus,
// fail-closed cancel on Esc/Cancel/backdrop, and polkitd-only flow.submit().
Item {
    id: root

    property bool active: false
    implicitHeight: content.implicitHeight
    clip: true

    readonly property var flow: Polkit.flow

    readonly property string statusText: {
        const f = Polkit.flow;
        if (!f) return "";
        if (!f.isResponseRequired && !f.isCompleted) return "Authenticating…";
        if ((f.supplementaryMessage || "") !== "") return f.supplementaryMessage;
        if (f.failed) return "Authentication failed, try again";
        return "";
    }
    readonly property bool statusIsError: {
        const f = Polkit.flow;
        return f ? (f.failed || f.supplementaryIsError) : false;
    }

    function cancel() { if (Polkit.flow) Polkit.flow.cancelAuthenticationRequest(); }
    function submit() {
        if (Polkit.flow && Polkit.flow.isResponseRequired) {
            Polkit.flow.submit(pwField.text);
            pwField.text = "";
        }
    }

    onActiveChanged: {
        if (active) {
            pwField.text = "";
            Qt.callLater(() => pwField.forceActiveFocus());
        }
    }

    Connections {
        target: Polkit.flow
        ignoreUnknownSignals: true
        function onAuthenticationFailed() {
            pwField.text = "";
            pwField.forceActiveFocus();
        }
    }

    Column {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 12

        // 1. Header: Tonal Shield Badge + Title
        Row {
            spacing: 12

            Rectangle {
                width: 36
                height: 36
                radius: 12
                anchors.verticalCenter: parent.verticalCenter
                color: root.statusIsError ? Theme.m3ErrorContainer : Theme.m3PrimaryContainer

                Text {
                    anchors.centerIn: parent
                    text: root.statusIsError ? "gpp_bad" : "admin_panel_settings"
                    color: root.statusIsError ? Theme.m3OnErrorContainer : Theme.m3OnPrimaryContainer
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 20
                    font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Text {
                    text: "Authentication Required"
                    color: Theme.m3OnSurface
                    font.family: Theme.m3FontSans
                    font.pixelSize: 15
                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                }

                Text {
                    visible: Boolean(root.flow && (root.flow.actionId || "") !== "")
                    text: root.flow ? (root.flow.actionId || "") : ""
                    color: Theme.m3OnSurfaceVariant
                    font.family: "Google Sans Code"
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }
        }

        // 2. Real Action Description
        Text {
            width: parent.width
            wrapMode: Text.Wrap
            text: root.flow ? (root.flow.message || "An application is requesting elevated privileges.") : ""
            color: Theme.m3OnSurface
            font.family: Theme.m3FontSans
            font.pixelSize: 13
            font.variableAxes: ({ "wght": 400, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
        }

        // 3. Morphing Password Container (23px stadium pill -> 14px error container)
        Rectangle {
            width: parent.width
            height: 46
            radius: root.statusIsError ? 14 : 23
            color: root.statusIsError ? Theme.m3ErrorContainer : Theme.m3SurfaceContainerHigh
            border.width: (root.statusIsError || pwField.activeFocus) ? 2 : 1
            border.color: root.statusIsError
                ? Theme.m3Error
                : (pwField.activeFocus ? Theme.m3PrimaryTone : Theme.alpha(Theme.m3OutlineVariant, 0.45))

            Behavior on radius {
                NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
            }
            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
            Behavior on border.color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

            TextInput {
                id: pwField
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                verticalAlignment: TextInput.AlignVCenter
                echoMode: (root.flow && root.flow.responseVisible) ? TextInput.Normal : TextInput.Password
                passwordCharacter: "•"
                color: root.statusIsError ? Theme.m3OnErrorContainer : Theme.m3OnSurface
                selectionColor: Theme.alpha(Theme.m3PrimaryTone, 0.35)
                font.family: Theme.m3FontSans
                font.pixelSize: 14
                clip: true
                enabled: root.flow ? root.flow.isResponseRequired : false
                onAccepted: root.submit()
                Keys.onEscapePressed: root.cancel()

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: pwField.text === ""
                    text: (root.flow && root.flow.inputPrompt) ? root.flow.inputPrompt : "Password"
                    color: root.statusIsError ? Theme.m3OnErrorContainer : Theme.m3OnSurfaceVariant
                    font.family: Theme.m3FontSans
                    font.pixelSize: 13
                }
            }
        }

        // 4. Status / Error Line
        Text {
            width: parent.width
            wrapMode: Text.Wrap
            visible: root.statusText !== ""
            text: root.statusText
            color: root.statusIsError ? Theme.m3Error : Theme.m3OnSurfaceVariant
            font.family: Theme.m3FontSans
            font.pixelSize: 12
            font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
        }

        // 5. Morphing Action Buttons
        Row {
            anchors.right: parent.right
            spacing: 8

            StyledButton {
                text: "Cancel"
                variant: "ghost"
                onClicked: root.cancel()
            }
            StyledButton {
                text: "Authenticate"
                variant: "accent"
                onClicked: root.submit()
            }
        }
    }
}
