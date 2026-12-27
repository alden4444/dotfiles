import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import "../../theme"
import "../../services"
import "../../config"

// Pixel 9 / Android 16 Material 3 Expressive Dark-Theme Lock Screen Surface.
// Grounded strictly in official M3X tokens (~/.local/state/quickshell/user/generated/m3x-tokens.json):
//   - Wallpaper + flat M3 dark scrim (zero blur/Liquid Glass shaders, zero sci-fi borders or fake telemetry)
//   - Expressive Google Sans Flex tabular hero clock (m3Primary) + date header (m3OnSurface)
//   - Tonal status & identity capsules (m3SurfaceContainer / m3SecondaryContainer)
//   - Morphing password container (20px rounded tonal card -> 28px stadium pill while typing -> 16px error shake)
//   - Dual-monitor synchronised input (AOC + HP) with fail-closed LockState PAM ("su")
Item {
    id: root

    property string outputName: ""
    property bool entered: false
    property bool hasError: false

    Component.onCompleted: enterDelay.start()
    Timer {
        id: enterDelay
        interval: Theme.reducedMotion ? 0 : 70
        repeat: false
        onTriggered: root.entered = true
    }

    readonly property bool shown: entered && !LockState.unlocking
    readonly property bool hasInput: LockState.buffer.length > 0 || LockState.authenticating
    readonly property string userName: Quickshell.env("USER") || "user"

    SystemClock {
        id: clk
        precision: SystemClock.Minutes
    }

    FileView {
        id: lockGlassFile
        path: `${Quickshell.env("HOME")}/.config/quickshell/glass.json`
        watchChanges: true
        onFileChanged: reload()
        JsonAdapter {
            id: lockGlassCfg
            property bool enabled: true
        }
    }
    readonly property bool glassOn: lockGlassCfg.enabled
    readonly property bool hasMedia: Media.hasPlayer && ((Media.player?.trackTitle ?? "") !== "")

    // ── 1. Wallpaper + Calm Flat M3 Dark Scrim (Pure Opaque M3X, No Blur Shaders) ──
    Rectangle {
        anchors.fill: parent
        color: Theme.m3Surface
    }

    Image {
        anchors.fill: parent
        source: Config.wallpaper !== "" ? ("file://" + Config.wallpaper) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(Theme.m3Scrim.r, Theme.m3Scrim.g, Theme.m3Scrim.b, 0.56)
    }

    // Clicking anywhere focuses this monitor's password field immediately
    MouseArea {
        anchors.fill: parent
        onPressed: pwField.forceActiveFocus()
    }

    // ── 2. Top-Right Discreet Tonal Status Capsule ──
    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: 16
        anchors.topMargin: 12
        height: 36
        width: statusRow.implicitWidth + 24
        radius: 18
        color: Theme.m3SurfaceContainerHigh

        opacity: root.shown ? 1.0 : (LockState.unlocking ? 0.0 : 0.01)
        Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3DefaultEffectsMs) } }

        Row {
            id: statusRow
            anchors.centerIn: parent
            spacing: 10

            Text {
                visible: GlobalState.dnd
                anchors.verticalCenter: parent.verticalCenter
                text: "do_not_disturb_on"
                color: Theme.m3Tertiary
                font.family: Theme.m3FontIcon
                font.pixelSize: 16
                font.variableAxes: ({ "FILL": 1, "wght": 500, "GRAD": 0, "opsz": 20 })
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Network.isWired ? "lan" : (Network.connected ? "wifi" : "wifi_off")
                color: Network.connected ? Theme.m3OnSurface : Theme.alpha(Theme.m3OnSurfaceVariant, 0.5)
                font.family: Theme.m3FontIcon
                font.pixelSize: 16
                font.variableAxes: ({ "FILL": Network.connected ? 1 : 0, "wght": 500, "GRAD": 0, "opsz": 20 })
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Audio.muted ? "volume_off" : "volume_up"
                color: Audio.muted ? Theme.m3Error : Theme.m3OnSurface
                font.family: Theme.m3FontIcon
                font.pixelSize: 17
                font.variableAxes: ({ "FILL": Audio.muted ? 0 : 1, "wght": 500, "GRAD": 0, "opsz": 20 })
            }

            Row {
                visible: Battery.available
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Battery.charging ? "battery_charging_full" : (Battery.low ? "battery_alert" : "battery_full")
                    color: Battery.low ? Theme.m3Error : Theme.m3OnSurface
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 16
                    font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: `${Battery.percentage}%`
                    color: Theme.m3OnSurface
                    font.family: Theme.m3FontSans
                    font.pixelSize: 12
                    font.features: ({ "tnum": 1 })
                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                }
            }
        }
    }

    // ── 3. Top-Centre Pixel 9 Expressive Date + Hero Clock ──
    Column {
        id: topCluster
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Math.round(root.height * 0.13)
        spacing: 6

        opacity: root.shown ? 1.0 : (LockState.unlocking ? 0.0 : 0.01)
        scale: root.shown ? 1.0 : 0.94
        Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3DefaultEffectsMs) } }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.dur(Theme.m3DefaultSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3DefaultSpatialBezier
            }
        }
        transform: Translate {
            y: root.shown ? 0 : -22
            Behavior on y {
                NumberAnimation {
                    duration: Theme.dur(Theme.m3DefaultSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Theme.m3DefaultSpatialBezier
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clk.date, "dddd, d MMMM")
            color: Theme.m3OnSurface
            font.family: Theme.m3FontSans
            font.pixelSize: Math.round(Math.min(24, Math.max(18, root.height * 0.019)))
            font.variableAxes: ({
                "wght": 600,
                "GRAD": Theme.m3OpticalGrad,
                "ROND": 100
            })
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clk.date, Config.clock24h ? "HH:mm" : "h:mm")
            color: Theme.m3PrimaryTone
            font.family: Theme.m3FontSans
            font.pixelSize: Math.round(Math.min(132, Math.max(96, root.height * 0.106)))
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

    // ── 4. Bottom User Chip + Expressive Morphing Password Capsule ──
    Column {
        id: bottomCluster
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.10)
        spacing: 14

        opacity: root.shown ? 1.0 : (LockState.unlocking ? 0.0 : 0.01)
        scale: root.shown ? 1.0 : 0.94
        Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3DefaultEffectsMs) } }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.dur(Theme.m3DefaultSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: Theme.m3DefaultSpatialBezier
            }
        }
        transform: Translate {
            y: root.shown ? 0 : 22
            Behavior on y {
                NumberAnimation {
                    duration: Theme.dur(Theme.m3DefaultSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Theme.m3DefaultSpatialBezier
                }
            }
        }

        // Lock-Screen M3X Now-Playing Media Card (shown only when a track is loaded)
        Rectangle {
            id: lockMediaCard
            visible: root.hasMedia
            anchors.horizontalCenter: parent.horizontalCenter
            width: 348
            height: 70
            radius: 24
            color: root.glassOn ? Theme.alpha(Theme.m3SurfaceContainerHigh, 0.80) : Theme.m3SurfaceContainerHigh

            ShaderEffect {
                anchors.fill: parent
                visible: root.glassOn
                property vector2d uSize: Qt.vector2d(width, height)
                property real uRadius: parent.radius
                property real uTopRadius: parent.radius
                property real uStrength: root.glassOn ? 0.9 : 0.0
                property color uTint: Theme.m3PrimaryTone
                fragmentShader: "../../shaders/glass_rim.frag.qsb"
            }

            Row {
                anchors.fill: parent
                anchors.leftMargin: 11
                anchors.rightMargin: 11
                spacing: 11

                Item {
                    width: 48
                    height: 48
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: 14
                        color: Theme.m3SecondaryContainer
                        visible: lockArt.status !== Image.Ready

                        Text {
                            anchors.centerIn: parent
                            text: "music_note"
                            color: Theme.m3OnSecondaryContainer
                            font.family: Theme.m3FontIcon
                            font.pixelSize: 20
                            font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                        }
                    }

                    Image {
                        id: lockArt
                        anchors.fill: parent
                        source: Media.player?.trackArtUrl ?? ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: true
                        visible: false
                        layer.enabled: true
                    }
                    Rectangle {
                        id: lockArtMask
                        anchors.fill: parent
                        radius: 14
                        visible: false
                        layer.enabled: true
                    }
                    MultiEffect {
                        anchors.fill: parent
                        source: lockArt
                        maskEnabled: true
                        maskSource: lockArtMask
                        maskThresholdMin: 0.5
                        maskSpreadAtMin: 1.0
                        visible: lockArt.status === Image.Ready && lockArt.source.toString() !== ""
                    }
                }

                Column {
                    width: 162
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: Media.player?.trackTitle ?? ""
                        color: Theme.m3OnSurface
                        font.family: Theme.m3FontSans
                        font.pixelSize: 13
                        font.variableAxes: ({ "wght": 700, "ROND": 100, "GRAD": 0 })
                    }

                    Text {
                        width: parent.width
                        visible: text !== ""
                        elide: Text.ElideRight
                        text: Media.player?.trackArtist ?? ""
                        color: Theme.m3OnSurfaceVariant
                        font.family: Theme.m3FontSans
                        font.pixelSize: 11
                        font.variableAxes: ({ "wght": 500, "ROND": 100, "GRAD": Theme.m3OpticalGrad })
                    }
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Rectangle {
                        width: 28
                        height: 28
                        radius: 14
                        anchors.verticalCenter: parent.verticalCenter
                        color: lPrevMa.containsMouse ? Theme.m3SurfaceContainerHighest : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "skip_previous"
                            color: Theme.m3OnSurface
                            font.family: Theme.m3FontIcon
                            font.pixelSize: 18
                            font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                        }
                        MouseArea {
                            id: lPrevMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { Media.player?.previous(); pwField.forceActiveFocus(); }
                        }
                    }

                    Rectangle {
                        readonly property bool isPlaying: Media.player?.isPlaying ?? false
                        width: 36
                        height: 28
                        anchors.verticalCenter: parent.verticalCenter
                        radius: isPlaying ? 9 : 14
                        color: Theme.m3PrimaryTone
                        Behavior on radius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }

                        Text {
                            anchors.centerIn: parent
                            text: parent.isPlaying ? "pause" : "play_arrow"
                            color: Theme.m3OnPrimaryTone
                            font.family: Theme.m3FontIcon
                            font.pixelSize: 18
                            font.variableAxes: ({ "FILL": 1, "wght": 700, "GRAD": 0, "opsz": 20 })
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { Media.player?.togglePlaying(); pwField.forceActiveFocus(); }
                        }
                    }

                    Rectangle {
                        width: 28
                        height: 28
                        radius: 14
                        anchors.verticalCenter: parent.verticalCenter
                        color: lNextMa.containsMouse ? Theme.m3SurfaceContainerHighest : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "skip_next"
                            color: Theme.m3OnSurface
                            font.family: Theme.m3FontIcon
                            font.pixelSize: 18
                            font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                        }
                        MouseArea {
                            id: lNextMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { Media.player?.next(); pwField.forceActiveFocus(); }
                        }
                    }
                }
            }
        }

        // Tonal User Identity Chip
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            height: 34
            width: userRow.implicitWidth + 18
            radius: 17
            color: Theme.m3SurfaceContainerHigh

            Row {
                id: userRow
                anchors.centerIn: parent
                spacing: 8

                Rectangle {
                    width: 22
                    height: 22
                    radius: 11
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.m3SecondaryContainer

                    Text {
                        anchors.centerIn: parent
                        text: "person"
                        color: Theme.m3OnSecondaryContainer
                        font.family: Theme.m3FontIcon
                        font.pixelSize: 14
                        font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.userName
                    color: Theme.m3OnSurface
                    font.family: Theme.m3FontSans
                    font.pixelSize: 13
                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                }
            }
        }

        // Expressive Morphing Password Container:
        // 20px tonal card at rest -> 28px stadium pill while typing -> 16px error container on failed auth
        Rectangle {
            id: pwPill
            anchors.horizontalCenter: parent.horizontalCenter
            width: 348
            height: 56
            radius: root.hasError
                ? Theme.m3CornerLarge
                : (root.hasInput ? 28 : Theme.m3CornerLargeIncreased)
            color: root.hasError
                ? Theme.m3ErrorContainer
                : (root.glassOn ? Theme.alpha(Theme.m3SurfaceContainerHigh, 0.82) : Theme.m3SurfaceContainerHigh)
            border.width: (root.hasError || root.hasInput || pwField.activeFocus) ? 2 : 0
            border.color: root.hasError ? Theme.m3Error : Theme.m3PrimaryTone

            ShaderEffect {
                anchors.fill: parent
                visible: root.glassOn && !root.hasError
                property vector2d uSize: Qt.vector2d(width, height)
                property real uRadius: parent.radius
                property real uTopRadius: parent.radius
                property real uStrength: (root.glassOn && !root.hasError) ? 0.85 : 0.0
                property color uTint: Theme.m3PrimaryTone
                fragmentShader: "../../shaders/glass_rim.frag.qsb"
            }

            transform: Translate { id: shakeTx; x: 0 }

            Behavior on radius {
                NumberAnimation {
                    duration: Theme.dur(Theme.m3FastSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Theme.m3FastSpatialBezier
                }
            }
            Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
            Behavior on border.color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

            Row {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 8
                spacing: 10

                // Leading Morphing Lock / Error Badge
                Rectangle {
                    width: 36
                    height: 36
                    anchors.verticalCenter: parent.verticalCenter
                    radius: root.hasError ? 11 : (root.hasInput ? 18 : 13)
                    color: root.hasError
                        ? Theme.m3Error
                        : (root.hasInput ? Theme.m3PrimaryContainer : Theme.m3SurfaceContainerHighest)

                    Behavior on radius {
                        NumberAnimation {
                            duration: Theme.dur(Theme.m3FastSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: Theme.m3FastSpatialBezier
                        }
                    }
                    Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                    Text {
                        anchors.centerIn: parent
                        text: root.hasError ? "error" : (LockState.authenticating ? "hourglass_top" : "lock")
                        color: root.hasError
                            ? Theme.m3OnError
                            : (root.hasInput ? Theme.m3OnPrimaryContainer : Theme.m3OnSurfaceVariant)
                        font.family: Theme.m3FontIcon
                        font.pixelSize: 18
                        font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                    }
                }

                // Synchronised Password Input
                TextInput {
                    id: pwField
                    width: 232
                    height: 40
                    anchors.verticalCenter: parent.verticalCenter
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    color: root.hasError ? Theme.m3OnErrorContainer : Theme.m3OnSurface
                    font.family: Theme.m3FontSans
                    font.pixelSize: 18
                    clip: true
                    enabled: LockState.prompting && !LockState.authenticating

                    onTextEdited: {
                        if (root.hasError) root.hasError = false;
                        LockState.buffer = text;
                    }
                    onAccepted: LockState.submit(LockState.buffer)
                    Keys.onEscapePressed: {
                        LockState.buffer = "";
                        text = "";
                    }

                    cursorDelegate: Rectangle {
                        width: 2
                        height: 20
                        radius: 1
                        anchors.verticalCenter: parent.verticalCenter
                        color: root.hasError ? Theme.m3Error : Theme.m3PrimaryTone
                        visible: pwField.activeFocus
                        SequentialAnimation on opacity {
                            running: pwField.cursorVisible && pwField.activeFocus
                            loops: Animation.Infinite
                            NumberAnimation { to: 0.15; duration: Config.caretBlink; easing.type: Easing.InOutQuad }
                            NumberAnimation { to: 1.0;  duration: Config.caretBlink; easing.type: Easing.InOutQuad }
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: LockState.buffer.length === 0
                        text: LockState.authenticating ? "Unlocking…" : "Enter password"
                        color: root.hasError ? Theme.m3OnErrorContainer : Theme.m3OnSurfaceVariant
                        font.family: Theme.m3FontSans
                        font.pixelSize: 14
                        font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                    }
                }

                // Trailing Morphing Submit Button (20px circle idle -> 14px filled squircle while typing -> 10px pressed)
                Rectangle {
                    width: 40
                    height: 40
                    anchors.verticalCenter: parent.verticalCenter
                    radius: submitMa.pressed ? 10 : (LockState.buffer.length > 0 ? 14 : 20)
                    color: LockState.buffer.length > 0 ? Theme.m3PrimaryTone : Theme.m3SurfaceContainerHighest
                    scale: submitMa.pressed ? 0.92 : 1.0

                    Behavior on radius {
                        NumberAnimation {
                            duration: Theme.dur(Theme.m3FastSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: Theme.m3FastSpatialBezier
                        }
                    }
                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.dur(Theme.m3FastSpatialMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: Theme.m3FastSpatialBezier
                        }
                    }
                    Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                    Text {
                        anchors.centerIn: parent
                        text: "arrow_forward"
                        color: LockState.buffer.length > 0 ? Theme.m3OnPrimaryTone : Theme.m3OnSurfaceVariant
                        font.family: Theme.m3FontIcon
                        font.pixelSize: 20
                        font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                    }

                    MouseArea {
                        id: submitMa
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        enabled: LockState.buffer.length > 0 && LockState.prompting && !LockState.authenticating
                        onClicked: LockState.submit(LockState.buffer)
                    }
                }
            }
        }

        // Fixed-height error feedback slot (no vertical layout jump on error)
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 348
            height: 20

            Text {
                anchors.centerIn: parent
                visible: LockState.errorMsg !== ""
                text: LockState.errorMsg
                color: Theme.m3Error
                font.family: Theme.m3FontSans
                font.pixelSize: 12
                font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
            }
        }
    }

    Connections {
        target: LockState
        function onBufferChanged() {
            if (pwField.text !== LockState.buffer) {
                pwField.text = LockState.buffer;
                pwField.cursorPosition = pwField.text.length;
            }
        }
        function onErrorMsgChanged() {
            if (LockState.errorMsg !== "") {
                pwField.text = "";
                root.hasError = true;
                shakeAnim.restart();
                errReset.restart();
                pwField.forceActiveFocus();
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
        onTriggered: root.hasError = false
    }

    function grabFocus() {
        pwField.text = LockState.buffer;
        pwField.forceActiveFocus();
    }
}
