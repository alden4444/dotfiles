import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../config"
import "../../theme"
import "../../services"
import "../../components"

// Pixel 9 / Android 16 Material 3 Expressive Dark-Theme Session Lock Screen.
// Security: exclusively authenticated via LockService (PamContext config: "su", fail-closed).
// Dual-monitor synchronised input across AOC (DP-3) and HP (DP-2).
WlSessionLock {
    id: lockRoot
    locked: LockService.locked

    surface: WlSessionLockSurface {
        id: lockSurf
        color: M3Theme.m3Surface

        property bool entered: false
        property bool hasError: false

        Component.onCompleted: {
            enterDelay.start();
            Qt.callLater(() => {
                pwInput.text = LockService.buffer;
                pwInput.forceActiveFocus();
            });
        }

        Timer {
            id: enterDelay
            interval: ShellConfig.reducedMotion ? 0 : 70
            repeat: false
            onTriggered: lockSurf.entered = true
        }

        SystemClock {
            id: lockClock
            precision: SystemClock.Minutes
        }

        readonly property bool shown: entered && !LockService.unlocking
        readonly property bool hasInput: LockService.buffer.length > 0 || LockService.authenticating
        readonly property string userName: Quickshell.env("USER") || "user"

        // 1. Wallpaper Background + Calm Flat M3 Dark Scrim (No Blur Shaders)
        Image {
            anchors.fill: parent
            source: ShellConfig.wallpaper !== "" ? ("file://" + ShellConfig.wallpaper) : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        Rectangle {
            anchors.fill: parent
            color: M3Theme.withAlpha(M3Theme.m3Scrim, 0.56)
        }

        MouseArea {
            anchors.fill: parent
            onPressed: pwInput.forceActiveFocus()
        }

        // 2. Top-Right Discreet Tonal Status Capsule
        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: 16
            anchors.topMargin: 12
            height: 36
            width: stRow.implicitWidth + 24
            radius: 18
            color: M3Theme.m3SurfaceContainer
            border.width: 1
            border.color: M3Theme.withAlpha(M3Theme.m3OutlineVariant, 0.35)

            opacity: lockSurf.shown ? 1.0 : (LockService.unlocking ? 0.0 : 0.01)
            Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.defaultEffectsMs) } }

            Row {
                id: stRow
                anchors.centerIn: parent
                spacing: 10

                M3Icon {
                    visible: ShellConfig.dnd
                    anchors.verticalCenter: parent.verticalCenter
                    name: "do_not_disturb_on"
                    size: 16
                    filled: true
                    color: M3Theme.m3Tertiary
                }

                M3Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: NetworkService.iconName
                    size: 16
                    filled: NetworkService.connected
                    color: NetworkService.connected
                        ? M3Theme.m3OnSurface
                        : M3Theme.withAlpha(M3Theme.m3OnSurfaceVariant, 0.5)
                }

                M3Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: AudioService.iconName
                    size: 17
                    filled: !AudioService.muted
                    color: AudioService.muted ? M3Theme.m3Error : M3Theme.m3OnSurface
                }

                Row {
                    visible: BatteryService.available
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    M3Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: BatteryService.charging ? "battery_charging_full" : "battery_full"
                        size: 16
                        filled: true
                        color: BatteryService.low ? M3Theme.m3Error : M3Theme.m3OnSurface
                    }

                    M3Text {
                        anchors.verticalCenter: parent.verticalCenter
                        role: "labelSmall"
                        emphasized: true
                        tabular: true
                        text: `${BatteryService.percentage}%`
                        color: M3Theme.m3OnSurface
                    }
                }
            }
        }

        // 3. Hero Pixel 9 Expressive Date + Tabular Clock
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Math.round(parent.height * 0.13)
            spacing: 6

            opacity: lockSurf.shown ? 1.0 : (LockService.unlocking ? 0.0 : 0.01)
            scale: lockSurf.shown ? 1.0 : 0.94
            Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.defaultEffectsMs) } }
            Behavior on scale {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.defaultSpatialBezier
                }
            }
            transform: Translate {
                y: lockSurf.shown ? 0 : -22
                Behavior on y {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.defaultSpatialBezier
                    }
                }
            }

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
                color: M3Theme.m3Primary
                font.family: M3Theme.fontSans
                font.pixelSize: Math.round(Math.min(132, Math.max(96, lockSurf.height * 0.106)))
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

        // 4. Bottom User Identity Chip + Expressive Morphing Password Capsule
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(parent.height * 0.10)
            spacing: 14

            opacity: lockSurf.shown ? 1.0 : (LockService.unlocking ? 0.0 : 0.01)
            scale: lockSurf.shown ? 1.0 : 0.94
            Behavior on opacity { NumberAnimation { duration: M3Theme.dur(M3Theme.defaultEffectsMs) } }
            Behavior on scale {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.defaultSpatialBezier
                }
            }
            transform: Translate {
                y: lockSurf.shown ? 0 : 22
                Behavior on y {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.defaultSpatialBezier
                    }
                }
            }

            // Tonal User Identity Chip
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                height: 34
                width: uRow.implicitWidth + 18
                radius: 17
                color: M3Theme.m3SurfaceContainer
                border.width: 1
                border.color: M3Theme.withAlpha(M3Theme.m3OutlineVariant, 0.35)

                Row {
                    id: uRow
                    anchors.centerIn: parent
                    spacing: 8

                    Rectangle {
                        width: 22
                        height: 22
                        radius: 11
                        anchors.verticalCenter: parent.verticalCenter
                        color: M3Theme.m3SecondaryContainer

                        M3Icon {
                            anchors.centerIn: parent
                            name: "person"
                            size: 14
                            filled: true
                            color: M3Theme.m3OnSecondaryContainer
                        }
                    }

                    M3Text {
                        anchors.verticalCenter: parent.verticalCenter
                        role: "labelLarge"
                        emphasized: true
                        text: lockSurf.userName
                        color: M3Theme.m3OnSurface
                    }
                }
            }

            // Morphing Password Container (20px idle -> 28px stadium pill while typing -> 16px error shake)
            Rectangle {
                id: pwPill
                anchors.horizontalCenter: parent.horizontalCenter
                width: 348
                height: 56
                radius: lockSurf.hasError
                    ? M3Theme.cornerLarge
                    : (lockSurf.hasInput ? 28 : M3Theme.cornerLargeIncreased)
                color: lockSurf.hasError ? M3Theme.m3ErrorContainer : M3Theme.m3SurfaceContainerHigh
                border.width: (lockSurf.hasError || lockSurf.hasInput || pwInput.activeFocus) ? 2 : 1
                border.color: lockSurf.hasError
                    ? M3Theme.m3Error
                    : ((lockSurf.hasInput || pwInput.activeFocus) ? M3Theme.m3Primary : M3Theme.withAlpha(M3Theme.m3OutlineVariant, 0.55))

                transform: Translate { id: shakeTx; x: 0 }

                Behavior on radius {
                    NumberAnimation {
                        duration: M3Theme.dur(M3Theme.fastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: M3Theme.fastSpatialBezier
                    }
                }
                Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }
                Behavior on border.color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 8
                    spacing: 10

                    Rectangle {
                        width: 36
                        height: 36
                        anchors.verticalCenter: parent.verticalCenter
                        radius: lockSurf.hasError ? 11 : (lockSurf.hasInput ? 18 : 13)
                        color: lockSurf.hasError
                            ? M3Theme.m3Error
                            : (lockSurf.hasInput ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHighest)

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
                            name: lockSurf.hasError ? "error" : (LockService.authenticating ? "hourglass_top" : "lock")
                            size: 18
                            filled: true
                            color: lockSurf.hasError
                                ? M3Theme.m3OnError
                                : (lockSurf.hasInput ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant)
                        }
                    }

                    TextInput {
                        id: pwInput
                        width: 232
                        height: 40
                        anchors.verticalCenter: parent.verticalCenter
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        color: lockSurf.hasError ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurface
                        font.family: M3Theme.fontSans
                        font.pixelSize: 18
                        clip: true
                        enabled: LockService.prompting && !LockService.authenticating

                        onTextEdited: {
                            if (lockSurf.hasError) lockSurf.hasError = false;
                            LockService.buffer = text;
                        }
                        onAccepted: LockService.submit(LockService.buffer)
                        Keys.onEscapePressed: {
                            LockService.buffer = "";
                            text = "";
                        }

                        M3Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: LockService.buffer.length === 0
                            role: "bodyMedium"
                            text: LockService.authenticating ? "Unlocking…" : "Enter password"
                            color: lockSurf.hasError ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurfaceVariant
                        }
                    }

                    Rectangle {
                        width: 40
                        height: 40
                        anchors.verticalCenter: parent.verticalCenter
                        radius: goMa.pressed ? 10 : (LockService.buffer.length > 0 ? 14 : 20)
                        color: LockService.buffer.length > 0 ? M3Theme.m3Primary : M3Theme.m3SurfaceContainerHighest
                        scale: goMa.pressed ? 0.92 : 1.0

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

                        M3Icon {
                            anchors.centerIn: parent
                            name: "arrow_forward"
                            size: 20
                            filled: true
                            color: LockService.buffer.length > 0 ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                        }

                        MouseArea {
                            id: goMa
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            enabled: LockService.buffer.length > 0 && LockService.prompting && !LockService.authenticating
                            onClicked: LockService.submit(LockService.buffer)
                        }
                    }
                }
            }

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 348
                height: 20

                M3Text {
                    anchors.centerIn: parent
                    visible: LockService.errorMsg !== ""
                    role: "labelMedium"
                    emphasized: true
                    text: LockService.errorMsg
                    color: M3Theme.m3Error
                }
            }
        }

        Connections {
            target: LockService
            function onBufferChanged() {
                if (pwInput.text !== LockService.buffer) {
                    pwInput.text = LockService.buffer;
                    pwInput.cursorPosition = pwInput.text.length;
                }
            }
            function onErrorMsgChanged() {
                if (LockService.errorMsg !== "") {
                    pwInput.text = "";
                    lockSurf.hasError = true;
                    shakeAnim.restart();
                    errReset.restart();
                    pwInput.forceActiveFocus();
                }
            }
        }

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: shakeTx; property: "x"; to: -10; duration: 45 }
            NumberAnimation { target: shakeTx; property: "x"; to: 10;  duration: 55 }
            NumberAnimation { target: shakeTx; property: "x"; to: -6;  duration: 50 }
            NumberAnimation { target: shakeTx; property: "x"; to: 4;   duration: 45 }
            NumberAnimation { target: shakeTx; property: "x"; to: 0;   duration: 40 }
        }

        Timer {
            id: errReset
            interval: 1400
            repeat: false
            onTriggered: lockSurf.hasError = false
        }
    }
}
