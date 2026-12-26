import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../config"
import "../../theme"
import "../../services"
import "../../components"

// Pixel 9 Android 16 Material 3 Expressive Session Lock Screen.
// Security: exclusively authenticated via LockService (PamContext config: "su", fail-closed).
WlSessionLock {
    id: lockRoot
    locked: LockService.locked

    surface: WlSessionLockSurface {
        id: lockSurf
        color: M3Theme.m3Surface

        SystemClock {
            id: lockClock
            precision: SystemClock.Minutes
        }

        readonly property bool shown: !LockService.unlocking

        // Wallpaper Background + M3 Scrim
        Image {
            anchors.fill: parent
            source: ShellConfig.wallpaper !== "" ? ("file://" + ShellConfig.wallpaper) : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        Rectangle {
            anchors.fill: parent
            color: M3Theme.withAlpha(M3Theme.m3Scrim, 0.52)
        }

        // Hero Pixel 9 Expressive Clock + Date
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.14
            spacing: 4
            opacity: lockSurf.shown ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.defaultEffectsMs) } }

            M3Text {
                anchors.horizontalCenter: parent.horizontalCenter
                role: "titleLarge"
                emphasized: true
                text: Qt.formatDateTime(lockClock.date, "dddd, d MMMM")
                color: M3Theme.m3OnSurface
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(lockClock.date, ShellConfig.clock24h ? "HH:mm" : "h:mm")
                color: M3Theme.m3PrimaryFixed
                font.family: M3Theme.fontSans
                font.pixelSize: 112
                font.letterSpacing: -3
                font.features: ({ "tnum": 1 })
                font.variableAxes: ({
                    "wght": 700,
                    "ROND": 100,
                    "GRAD": 0,
                    "opsz": 144
                })
            }
        }

        // Bottom Password Stadium Pill
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: parent.height * 0.11
            spacing: 12
            opacity: lockSurf.shown ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.defaultEffectsMs) } }

            Rectangle {
                id: pwPill
                width: 320
                height: 56
                radius: 28
                color: M3Theme.m3SurfaceContainerHigh
                border.width: 2
                border.color: LockService.errorMsg !== "" ? M3Theme.m3Error : M3Theme.m3Primary
                transform: Translate { id: shakeTx; x: 0 }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 10
                    spacing: 10

                    M3Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: LockService.errorMsg !== "" ? "error" : "lock"
                        size: 20
                        filled: true
                        color: LockService.errorMsg !== "" ? M3Theme.m3Error : M3Theme.m3Primary
                    }

                    TextInput {
                        id: pwInput
                        width: 214
                        height: 40
                        anchors.verticalCenter: parent.verticalCenter
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        color: M3Theme.m3OnSurface
                        font.family: M3Theme.fontSans
                        font.pixelSize: 18
                        clip: true
                        enabled: LockService.prompting && !LockService.authenticating
                        onAccepted: {
                            LockService.submit(text);
                            text = "";
                        }

                        M3Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: pwInput.text === ""
                            role: "bodyMedium"
                            text: LockService.authenticating ? "Unlocking…" : "Enter password"
                            color: M3Theme.m3OnSurfaceVariant
                        }
                    }

                    M3IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 38
                        iconSize: 19
                        icon: "arrow_forward"
                        variant: "filled"
                        onClicked: {
                            LockService.submit(pwInput.text);
                            pwInput.text = "";
                        }
                    }
                }
            }

            M3Text {
                visible: LockService.errorMsg !== ""
                anchors.horizontalCenter: parent.horizontalCenter
                role: "labelMedium"
                emphasized: true
                text: LockService.errorMsg
                color: M3Theme.m3Error
            }
        }

        Connections {
            target: LockService
            function onErrorMsgChanged() {
                if (LockService.errorMsg !== "") {
                    pwInput.text = "";
                    shakeAnim.restart();
                    pwInput.forceActiveFocus();
                }
            }
        }

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: shakeTx; property: "x"; to: -10; duration: 45 }
            NumberAnimation { target: shakeTx; property: "x"; to: 10; duration: 55 }
            NumberAnimation { target: shakeTx; property: "x"; to: -6; duration: 50 }
            NumberAnimation { target: shakeTx; property: "x"; to: 4; duration: 45 }
            NumberAnimation { target: shakeTx; property: "x"; to: 0; duration: 40 }
        }

        Component.onCompleted: Qt.callLater(() => pwInput.forceActiveFocus())
    }
}
