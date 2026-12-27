import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../theme"
import "../../config"
import "../../services"
import "../../components"
import "../launcher"
import "../controlcenter"
import "../notifications"
import "../osd"
import "../wallpaper"
import "../theme"
import "../logout"
import "../polkit"
import "../calendar"

// Minimal Material 3 Expressive Top-Centre Morphing Clock Pill (one per monitor).
// At rest: ONLY a single sculpted M3X tonal capsule centred at the top with the
// expressive Google Sans Flex clock (plus a subtle 4-pill M3 waveform only while
// music plays). Zero extra side bars, zero 1px hairline borders, zero clutter.
// Hover / click-to-pin expands into Media + Date; OSD, Notifications, Quick Settings,
// Launcher, Calendar, and system sheets morph seamlessly in place from this one pill.
PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    WlrLayershell.namespace: "quickshell:bar"
    WlrLayershell.layer: WlrLayer.Top
    anchors { top: true; left: true; right: true }
    exclusionMode: ExclusionMode.Normal

    readonly property bool barShown: GlobalState.barVisible || morphWanted || osdWanted || notifWanted
    visible: barShown

    readonly property var overshootCurve: Theme.springCurve(0.52, 8)
    readonly property int overshootMs: 390

    exclusiveZone: (!barShown || !GlobalState.barVisible) ? 0
                 : barForm ? gameBarH
                 : notchMode ? (collapsedH + 6)
                 : (topGap + collapsedH + 6)

    implicitHeight: modelData?.height ?? 1600
    color: "transparent"
    WlrLayershell.keyboardFocus: morphWanted ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    mask: Region {
        item: bar.morphWanted ? backdrop : notch
        Region { item: (!bar.morphWanted && transientHost.shown) ? transientHost : null }
    }

    property bool pinned: false
    readonly property bool expanded: hover.hovered || pinned
    readonly property bool playing: Media.player?.isPlaying ?? false
    readonly property bool vizActive: Config.clockViz && playing && !barForm

    property bool closeGuard: false
    Timer {
        id: closeGuardTimer
        interval: Theme.dur(Theme.dSpring) + 80
        onTriggered: bar.closeGuard = false
    }
    onMorphWantedChanged: if (!morphWanted) { closeGuard = true; closeGuardTimer.restart(); }

    readonly property bool onFocusedMon: {
        const foc = Hyprland.focusedMonitor?.name ?? "";
        if (foc !== "") return foc === (modelData?.name ?? "");
        return Quickshell.screens.length === 0 || Quickshell.screens[0] === modelData;
    }

    readonly property bool polkitWanted: Polkit.active && onFocusedMon
    readonly property bool launcherWanted: GlobalState.launcherOpen && onFocusedMon && !polkitWanted
    readonly property bool ccWanted: GlobalState.controlCenterOpen && onFocusedMon && !polkitWanted
    readonly property bool wallpaperWanted: GlobalState.wallpaperPickerOpen && onFocusedMon && !polkitWanted
    readonly property bool themeWanted: GlobalState.themeSwitcherOpen && onFocusedMon && !polkitWanted
    readonly property bool logoutWanted: GlobalState.logoutOpen && onFocusedMon && !polkitWanted
    readonly property bool calendarWanted: GlobalState.calendarOpen && onFocusedMon && !polkitWanted
    readonly property bool morphWanted: polkitWanted || launcherWanted || ccWanted || wallpaperWanted || themeWanted || logoutWanted || calendarWanted

    readonly property bool osdWanted: !morphWanted && OsdState.active
        && (OsdState.screen === (modelData?.name ?? "") || (OsdState.screen === "" && onFocusedMon))
    readonly property bool notifWanted: !morphWanted && !osdWanted && onFocusedMon && Notifications.showing !== null

    readonly property bool barForm: GameMode.enabled
    readonly property bool notchMode: Config.notchMode && !barForm

    // Phase 2 M3X Glass toggle (persisted in ~/.config/quickshell/glass.json; idle notch stays calm & matte)
    FileView {
        id: glassFile
        path: `${Quickshell.env("HOME")}/.config/quickshell/glass.json`
        watchChanges: true
        onFileChanged: reload()
        JsonAdapter {
            id: glassCfg
            property bool enabled: true
        }
    }
    readonly property bool glassEnabled: glassCfg.enabled && !barForm
    readonly property bool glassSurfaceActive: glassEnabled && (bar.expanded || bar.morphWanted || bar.osdWanted)

    // Smooth single-outline shape morph clocks (exact original notch <-> floating island <-> game bar)
    property real notchT: (notchMode && !morphWanted) ? 1 : 0
    Behavior on notchT {
        enabled: bar.morphAnim
        NumberAnimation {
            duration: Theme.dur(bar.overshootMs)
            easing.type: Easing.Bezier
            easing.bezierCurve: bar.overshootCurve
        }
    }

    property bool morphAnim: true
    onBarFormChanged: if (barForm) { morphAnim = false; morphAnimTimer.restart(); }
    Timer { id: morphAnimTimer; interval: 90; onTriggered: bar.morphAnim = true }

    property real barT: barForm ? 1 : 0
    Behavior on barT {
        enabled: bar.morphAnim
        NumberAnimation {
            duration: Theme.dur(bar.overshootMs)
            easing.type: Easing.Bezier
            easing.bezierCurve: bar.overshootCurve
        }
    }

    readonly property real flushT: Math.max(barT, notchT)
    readonly property real notchBR: Math.min(notch.rad, notch.height / 2)
    readonly property real notchFlareRaw: Math.max(0, Math.min(Config.notchFlare, notch.height - notchBR, notch.width / 2))
    readonly property real notchFlareEff: notchFlareRaw * Math.max(0, 2 * notchT - 1)
    readonly property real notchTopR: notch.rad * Math.max(0, 1 - 2 * notchT)

    function notchPath(bw, h, tr, br, fr) {
        var W = bw + 2 * fr;
        var L = fr, R = W - fr;
        var eps = 0.01;
        var p;
        if (fr > eps)      p = "M 0,0 A " + fr + "," + fr + " 0 0 1 " + L + "," + fr;
        else if (tr > eps) p = "M " + L + "," + tr;
        else               p = "M " + L + ",0";

        if (br > eps) {
            p += " L " + L + "," + (h - br);
            p += " A " + br + "," + br + " 0 0 0 " + (L + br) + "," + h;
            p += " L " + (R - br) + "," + h;
            p += " A " + br + "," + br + " 0 0 0 " + R + "," + (h - br);
        } else {
            p += " L " + L + "," + h + " L " + R + "," + h;
        }

        if (fr > eps) {
            p += " L " + R + "," + fr;
            p += " A " + fr + "," + fr + " 0 0 1 " + W + ",0";
        } else if (tr > eps) {
            p += " L " + R + "," + tr;
            p += " A " + tr + "," + tr + " 0 0 0 " + (R - tr) + ",0";
            p += " L " + (L + tr) + ",0";
            p += " A " + tr + "," + tr + " 0 0 0 " + L + "," + tr;
        } else {
            p += " L " + R + ",0";
        }
        return p + " Z";
    }

    readonly property int gameBarH: Config.gameBarHeight
    readonly property int gameClusterGap: Config.gameClusterGap
    readonly property int topGap: Config.islandGap
    readonly property int gapsOut: Config.hyprGapsOut
    readonly property int collapsedH: Math.max(34, Config.barHeight + 4)
    readonly property int collapsedW: Config.islandCollapsedWidth

    readonly property int mediaColW: Math.max(152, Config.mediaTitleWidth + 48)
    readonly property int expandedH: Math.max(112, Config.islandExpandedHeight + 7)
    readonly property int expandedArtSize: Math.min(Config.mediaArtSize, expandedH - 32)
    readonly property int expandedW: Math.max(
        Config.islandMinWidth,
        40 + (expandedArtSize + 14 + mediaColW) + 18 + (dateStrip.width + 24)
    )

    readonly property int launcherW: Config.launcherWidth
    readonly property int calendarW: Config.calendarWidth
    readonly property int wallpaperW: Config.wallpaperPickerWidth
    readonly property int morphW: calendarWanted ? calendarW : (wallpaperWanted ? wallpaperW : launcherW)
    readonly property int notifW: 424
    readonly property int osdW: 356

    // Click-outside dismiss backdrop while a panel sheet is morphed open
    MouseArea {
        id: backdrop
        anchors.fill: parent
        enabled: bar.morphWanted
        onClicked: {
            if (bar.polkitWanted) {
                if (Polkit.flow) Polkit.flow.cancelAuthenticationRequest();
                return;
            }
            GlobalState.launcherOpen = false;
            GlobalState.controlCenterOpen = false;
            GlobalState.wallpaperPickerOpen = false;
            GlobalState.themeSwitcherOpen = false;
            GlobalState.logoutOpen = false;
            GlobalState.calendarOpen = false;
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // THE SINGLE TOP-CENTRE M3X MORPHING CLOCK PILL
    // ══════════════════════════════════════════════════════════════════════════
    Item {
        id: notch
        anchors.top: parent.top
        anchors.topMargin: bar.topGap * (1 - bar.flushT)
        anchors.horizontalCenter: parent.horizontalCenter

        width: bar.barForm ? (modelData?.width ?? bar.expandedW)
             : bar.morphWanted ? bar.morphW
             : (bar.notifWanted || bar.osdWanted) ? transientHost.contentW
             : bar.expanded ? bar.expandedW : bar.collapsedW

        height: bar.barForm ? bar.gameBarH
              : bar.morphWanted ? morphHost.contentHeight
              : (bar.notifWanted || bar.osdWanted) ? transientHost.contentH
              : bar.expanded ? bar.expandedH : bar.collapsedH

        readonly property real openRad: Theme.rIslandOpen
        readonly property real closedRad: Theme.rIsland
        readonly property real rad: bar.barForm ? 0
              : Math.min(
                    width / 2,
                    height / 2,
                    closedRad + (openRad - closedRad)
                        * Math.max(0, Math.min(1, (height - bar.collapsedH) / Math.max(1, bar.expandedH - bar.collapsedH)))
                )

        Behavior on width {
            enabled: bar.morphAnim
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }
        Behavior on height {
            enabled: bar.morphAnim
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }

        opacity: 0
        transform: Translate { id: dropT; y: -20 }
        Component.onCompleted: dropAnim.start()
        ParallelAnimation {
            id: dropAnim
            NumberAnimation {
                target: notch
                property: "opacity"
                from: 0
                to: 1
                duration: Theme.dur(Theme.m3DefaultEffectsMs)
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: dropT
                property: "y"
                from: -20
                to: 0
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }

        // Borderless M3X Tonal Surface + Soft Ambient Drop Shadow (zero 1px hairlines)
        Shape {
            id: notchFill
            readonly property real over: 4 * bar.notchT
            anchors.top: parent.top
            anchors.topMargin: -over
            anchors.horizontalCenter: parent.horizontalCenter
            width: notch.width + 2 * bar.notchFlareEff
            height: notch.height + over
            antialiasing: true
            preferredRendererType: Shape.CurveRenderer
            layer.enabled: Theme.shadows
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.44)
                shadowBlur: 1.0
                shadowVerticalOffset: 5
                blurMax: 32
                autoPaddingEnabled: true
            }

            ShapePath {
                strokeWidth: 0
                strokeColor: "transparent"
                fillColor: bar.notifWanted ? notifIsland.containerColor
                         : bar.osdWanted ? (bar.glassEnabled ? Theme.alpha(Theme.m3SurfaceContainerHigh, 0.84) : Theme.m3SurfaceContainerHigh)
                         : bar.glassSurfaceActive ? Theme.alpha(Theme.m3SurfaceContainer, 0.80)
                         : Theme.m3SurfaceContainer
                Behavior on fillColor {
                    ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
                }
                PathSvg {
                    path: bar.notchPath(
                        notch.width,
                        notch.height + notchFill.over,
                        bar.notchTopR,
                        bar.notchBR,
                        bar.notchFlareEff
                    )
                }
            }
        }

        // Subtle M3X Liquid Glass Fresnel Refraction Rim (active only on expanded notch, sheets, and OSD)
        ShaderEffect {
            id: glassRim
            anchors.fill: parent
            z: 20
            visible: uStrength > 0.005
            property vector2d uSize: Qt.vector2d(width, height)
            property real uRadius: bar.notchBR
            property real uTopRadius: bar.notchTopR
            property real uStrength: bar.glassSurfaceActive ? 1.0 : 0.0
            property color uTint: Theme.m3PrimaryTone
            Behavior on uStrength {
                NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
            }
            fragmentShader: "../../shaders/glass_rim.frag.qsb"
        }

        // Base click handler: left-click pins/unpins expanded view; right-click toggles Quick Settings;
        // middle-click toggles play/pause.
        MouseArea {
            id: pinArea
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            enabled: !bar.morphWanted && !bar.notifWanted && !bar.osdWanted && !bar.barForm
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) GlobalState.toggleControlCenter();
                else if (mouse.button === Qt.MiddleButton) Media.player?.togglePlaying();
                else bar.pinned = !bar.pinned;
            }
        }

        // Main island content: minimal centred clock when collapsed; M3X Media + Clock/Date when expanded
        RowLayout {
            id: barRow
            anchors.fill: parent
            property real pad: (bar.expanded && !bar.barForm) ? 6 : 0
            Behavior on pad {
                NumberAnimation {
                    duration: Theme.dur(bar.overshootMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: bar.overshootCurve
                }
            }
            anchors.leftMargin: 14 + pad
            anchors.rightMargin: 14 + pad
            anchors.topMargin: pad
            anchors.bottomMargin: pad
            spacing: 0

            readonly property bool yielded: bar.osdWanted || bar.notifWanted || (bar.morphWanted && !bar.barForm)
            opacity: yielded ? 0 : 1
            enabled: !yielded
            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.dur(Theme.m3FastEffectsMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Theme.m3FastEffectsBezier
                }
            }

            Item { Layout.fillWidth: bar.barForm }

            // LEFT ZONE: M3X Media Card (revealed only on hover/pin expand, or in Game Mode bar)
            Item {
                id: leftZone
                readonly property real artSize: bar.barForm
                    ? Math.max(20, Math.min(bar.expandedArtSize, bar.gameBarH - 14))
                    : bar.expandedArtSize

                property real zw: !(bar.expanded || bar.barForm) ? 0
                    : bar.barForm
                      ? (artSize + 12 + bar.mediaColW + 12)
                      : (artSize + 14 + bar.mediaColW + 10)

                Layout.preferredWidth: Math.max(0, zw)
                Layout.fillHeight: true
                clip: true
                opacity: (bar.expanded || bar.barForm) ? 1 : 0

                Behavior on zw {
                    NumberAnimation {
                        duration: Theme.dur(bar.overshootMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: bar.overshootCurve
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.dur(Theme.m3FastEffectsMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3FastEffectsBezier
                    }
                }

                RowLayout {
                    id: mediaRow
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: leftZone.width
                    spacing: 14
                    transform: Translate { id: mediaT; y: 0 }

                    // Album Art (rounded M3X container)
                    Item {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: leftZone.artSize
                        Layout.preferredHeight: leftZone.artSize
                        implicitWidth: leftZone.artSize
                        implicitHeight: leftZone.artSize

                        Rectangle {
                            anchors.fill: parent
                            radius: Math.min(20, leftZone.artSize * 0.26)
                            color: Theme.m3SecondaryContainer
                            opacity: artImg.ready ? 0 : 1
                            Behavior on opacity {
                                NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
                            }

                            Text {
                                anchors.centerIn: parent
                                text: "music_note"
                                color: Theme.m3OnSecondaryContainer
                                font.family: Theme.m3FontIcon
                                font.pixelSize: 24
                                font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 24 })
                            }
                        }

                        Image {
                            id: artImg
                            readonly property bool ready: status === Image.Ready && source.toString() !== ""
                            anchors.fill: parent
                            source: Media.player?.trackArtUrl ?? ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            visible: false
                            layer.enabled: true
                        }

                        Rectangle {
                            id: artMask
                            anchors.fill: parent
                            radius: Math.min(20, leftZone.artSize * 0.26)
                            visible: false
                            layer.enabled: true
                        }

                        MultiEffect {
                            anchors.fill: parent
                            source: artImg
                            maskEnabled: true
                            maskSource: artMask
                            maskThresholdMin: 0.5
                            maskSpreadAtMin: 1.0
                            opacity: artImg.ready ? 1 : 0
                            visible: opacity > 0
                            Behavior on opacity {
                                NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
                            }
                        }
                    }

                    // Track Metadata + M3X Morphing Play/Pause Transport
                    Column {
                        id: metaCol
                        Layout.alignment: Qt.AlignVCenter
                        readonly property real lineW: width
                        Layout.fillWidth: true
                        Layout.maximumWidth: bar.mediaColW
                        spacing: 2

                        Text {
                            width: metaCol.lineW
                            text: Media.player?.trackTitle ?? "Nothing playing"
                            color: Theme.m3OnSurface
                            elide: Text.ElideRight
                            font.family: Theme.m3FontSans
                            font.pixelSize: 14
                            font.variableAxes: ({ "wght": 720, "ROND": 100, "GRAD": 0 })
                        }

                        Text {
                            width: metaCol.lineW
                            visible: text !== ""
                            text: (Config.mediaShowArtist && (Media.player?.trackArtist ?? "") !== "")
                                ? Media.player.trackArtist
                                : ((Config.mediaShowAlbum && (Media.player?.trackAlbum ?? "") !== "")
                                    ? Media.player.trackAlbum : "")
                            color: Theme.m3OnSurfaceVariant
                            elide: Text.ElideRight
                            font.family: Theme.m3FontSans
                            font.pixelSize: 12
                            font.variableAxes: ({ "wght": 540, "ROND": 100, "GRAD": Theme.m3OpticalGrad })
                        }

                        Item {
                            visible: Config.mediaShowTransport && !bar.barForm
                            width: metaCol.lineW
                            height: visible ? 32 : 0

                            Row {
                                anchors.bottom: parent.bottom
                                spacing: 6

                                Rectangle {
                                    readonly property bool canPrev: Media.player?.canGoPrevious ?? false
                                    width: 30
                                    height: 26
                                    anchors.verticalCenter: parent.verticalCenter
                                    radius: prevMa.pressed ? 8 : 13
                                    scale: prevMa.pressed ? 0.90 : 1.0
                                    color: (canPrev && prevMa.containsMouse) ? Theme.m3SurfaceContainerHighest : "transparent"
                                    Behavior on radius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                                    Behavior on scale { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                                    Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "skip_previous"
                                        color: parent.canPrev ? Theme.m3OnSurface : Theme.alpha(Theme.m3OnSurfaceVariant, 0.38)
                                        font.family: Theme.m3FontIcon
                                        font.pixelSize: 19
                                        font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                                    }

                                    MouseArea {
                                        id: prevMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: parent.canPrev
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Media.player?.previous()
                                    }
                                }

                                // Expressive M3X Morphing Primary Play/Pause Pill
                                Rectangle {
                                    readonly property bool canPlay: Media.player?.canTogglePlaying ?? Media.hasPlayer
                                    width: 40
                                    height: 26
                                    anchors.verticalCenter: parent.verticalCenter
                                    radius: playMa.pressed ? 7 : (bar.playing ? 9 : 13)
                                    scale: playMa.pressed ? 0.90 : 1.0
                                    color: canPlay ? Theme.m3PrimaryTone : Theme.m3SurfaceContainerHighest

                                    Behavior on radius {
                                        NumberAnimation {
                                            duration: Theme.dur(bar.overshootMs)
                                            easing.type: Easing.Bezier
                                            easing.bezierCurve: bar.overshootCurve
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
                                        text: bar.playing ? "pause" : "play_arrow"
                                        color: parent.canPlay ? Theme.m3OnPrimaryTone : Theme.m3OnSurfaceVariant
                                        font.family: Theme.m3FontIcon
                                        font.pixelSize: 18
                                        font.variableAxes: ({ "FILL": 1, "wght": 700, "GRAD": 0, "opsz": 20 })
                                    }

                                    MouseArea {
                                        id: playMa
                                        anchors.fill: parent
                                        enabled: parent.canPlay
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Media.player?.togglePlaying()
                                    }
                                }

                                Rectangle {
                                    readonly property bool canNext: Media.player?.canGoNext ?? false
                                    width: 30
                                    height: 26
                                    anchors.verticalCenter: parent.verticalCenter
                                    radius: nextMa.pressed ? 8 : 13
                                    scale: nextMa.pressed ? 0.90 : 1.0
                                    color: (canNext && nextMa.containsMouse) ? Theme.m3SurfaceContainerHighest : "transparent"
                                    Behavior on radius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                                    Behavior on scale { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                                    Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "skip_next"
                                        color: parent.canNext ? Theme.m3OnSurface : Theme.alpha(Theme.m3OnSurfaceVariant, 0.38)
                                        font.family: Theme.m3FontIcon
                                        font.pixelSize: 19
                                        font.variableAxes: ({ "FILL": 1, "wght": 600, "GRAD": 0, "opsz": 20 })
                                    }

                                    MouseArea {
                                        id: nextMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: parent.canNext
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Media.player?.next()
                                    }
                                }
                            }
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.NoButton
                    onWheel: wheel => {
                        const dy = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
                        if (Config.mediaScrollSwitch && bar.expanded && dy !== 0)
                            leftZone.switchTrack(dy < 0 ? -1 : 1);
                    }
                }

                property int slideDir: -1
                property bool scrollSwitch: false
                function switchTrack(dir) {
                    const p = Media.player;
                    if (!p || mediaCooldown.running) return;
                    if (dir < 0 ? !p.canGoNext : !p.canGoPrevious) return;
                    leftZone.slideDir = dir;
                    leftZone.scrollSwitch = true;
                    if (dir < 0) p.next(); else p.previous();
                    mediaCooldown.restart();
                }
                Timer { id: mediaCooldown; interval: 300 }

                property string curTitle: Media.player?.trackTitle ?? ""
                onCurTitleChanged: {
                    if (leftZone.scrollSwitch) mediaSlideIn.restart();
                    else mediaCrossfade.restart();
                    leftZone.scrollSwitch = false;
                }

                SequentialAnimation {
                    id: mediaSlideIn
                    readonly property int dist: 18
                    PropertyAction { target: mediaT; property: "y"; value: -leftZone.slideDir * mediaSlideIn.dist }
                    PropertyAction { target: mediaRow; property: "opacity"; value: 0.4 }
                    ParallelAnimation {
                        NumberAnimation {
                            target: mediaT
                            property: "y"
                            to: 0
                            duration: Theme.dur(bar.overshootMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: bar.overshootCurve
                        }
                        NumberAnimation {
                            target: mediaRow
                            property: "opacity"
                            to: 1
                            duration: Theme.dur(Theme.m3FastEffectsMs)
                        }
                    }
                }

                SequentialAnimation {
                    id: mediaCrossfade
                    PropertyAction { target: mediaT; property: "y"; value: 0 }
                    PropertyAction { target: mediaRow; property: "opacity"; value: 0 }
                    NumberAnimation {
                        target: mediaRow
                        property: "opacity"
                        to: 1
                        duration: Theme.dur(Theme.m3DefaultEffectsMs)
                    }
                }
            }

            Item { Layout.preferredWidth: bar.barForm ? bar.gameClusterGap : 0 }

            // CENTRE (collapsed) -> RIGHT (expanded): Expressive Google Sans Flex Clock + M3X Date Strip
            Item {
                id: clock
                Layout.fillWidth: !bar.barForm
                Layout.preferredWidth: bar.barForm ? timeRow.width : 0
                Layout.fillHeight: true

                property real expandT: (bar.expanded && !bar.barForm) ? 1 : 0
                Behavior on expandT {
                    NumberAnimation {
                        duration: Theme.dur(bar.overshootMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: bar.overshootCurve
                    }
                }

                Rectangle {
                    id: clockBtn
                    readonly property real sf: (bar.expanded && !bar.barForm) ? (26.0 / 16.0) : 1.0
                    x: bar.barForm
                        ? (clock.width - width) / 2
                        : barRow.width / 2 - clock.x - width / 2 + clock.expandT * (barRow.width - width) / 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(timeRow.width * sf, (bar.expanded && !bar.barForm) ? dateStrip.width : 0) + 24
                    height: (bar.expanded && !bar.barForm) ? 90 : 34
                    radius: 22
                    visible: bar.expanded || bar.barForm
                    color: clockMa.containsMouse ? Theme.m3SurfaceContainerHigh : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                    Behavior on width {
                        NumberAnimation {
                            duration: Theme.dur(bar.overshootMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: bar.overshootCurve
                        }
                    }
                }

                Row {
                    id: timeRow
                    property real shift: (bar.expanded && !bar.barForm) ? -22 : 0
                    Behavior on shift {
                        NumberAnimation {
                            duration: Theme.dur(bar.overshootMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: bar.overshootCurve
                        }
                    }
                    x: clockBtn.x + (clockBtn.width - width) / 2
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: shift
                    spacing: dotWrap.act ? 9 : 0
                    Behavior on spacing {
                        NumberAnimation {
                            duration: Theme.dur(bar.overshootMs)
                            easing.type: Easing.Bezier
                            easing.bezierCurve: bar.overshootCurve
                        }
                    }

                    // Centered M3 Rounded Pill Waveform (appears beside time ONLY while music plays & collapsed)
                    Item {
                        id: dotWrap
                        readonly property bool act: bar.vizActive && !bar.expanded
                        anchors.verticalCenter: parent.verticalCenter
                        width: act ? viz.implicitWidth : 0
                        height: 14
                        opacity: act ? 1 : 0
                        scale: act ? 1 : 0.3
                        transformOrigin: Item.Center
                        clip: true

                        Behavior on width {
                            NumberAnimation {
                                duration: Theme.dur(bar.overshootMs)
                                easing.type: Easing.Bezier
                                easing.bezierCurve: bar.overshootCurve
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
                        }
                        Behavior on scale {
                            NumberAnimation {
                                duration: Theme.dur(bar.overshootMs)
                                easing.type: Easing.Bezier
                                easing.bezierCurve: bar.overshootCurve
                            }
                        }

                        Row {
                            id: viz
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            height: 14
                            spacing: 2.4

                            Repeater {
                                model: 4
                                Rectangle {
                                    required property int index
                                    width: 2.8
                                    radius: 1.4
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: Theme.m3PrimaryTone
                                    height: 4

                                    SequentialAnimation on height {
                                        running: dotWrap.act
                                        loops: Animation.Infinite
                                        NumberAnimation {
                                            from: 4
                                            to: 13
                                            duration: 380 + index * 115
                                            easing.type: Easing.InOutSine
                                        }
                                        NumberAnimation {
                                            from: 13
                                            to: 4
                                            duration: 380 + index * 115
                                            easing.type: Easing.InOutSine
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Expressive Google Sans Flex Clock
                    Text {
                        id: timeText
                        anchors.verticalCenter: parent.verticalCenter
                        text: Qt.formatDateTime(
                            sysclock.date,
                            (Config.clock24h ? "HH:mm" : "h:mm")
                                + (Config.clockSeconds ? ":ss" : "")
                                + (Config.clock24h ? "" : " AP")
                        )
                        color: Theme.m3PrimaryTone
                        font.family: Theme.m3FontSans
                        font.pixelSize: 16
                        font.letterSpacing: -0.35
                        font.features: ({ "tnum": 1 })
                        font.variableAxes: ({
                            "wght": 760,
                            "ROND": 100,
                            "wdth": 104,
                            "GRAD": 0,
                            "opsz": 24
                        })
                        renderType: Text.QtRendering
                        transformOrigin: Item.Center
                        scale: (bar.expanded && !bar.barForm) ? (26.0 / 16.0) : 1.0
                        Behavior on scale {
                            NumberAnimation {
                                duration: Theme.dur(bar.overshootMs)
                                easing.type: Easing.Bezier
                                easing.bezierCurve: bar.overshootCurve
                            }
                        }

                        SystemClock {
                            id: sysclock
                            precision: Config.clockSeconds ? SystemClock.Seconds : SystemClock.Minutes
                        }
                    }
                }

                // M3X Tonal Date Strip (revealed below clock on hover/pin expand)
                Row {
                    id: dateStrip
                    readonly property int cellH: 38
                    x: clockBtn.x + (clockBtn.width - width) / 2
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 22
                    visible: Config.dateKnobShow
                    opacity: (bar.expanded && !bar.barForm) ? 1 : 0
                    Behavior on opacity {
                        NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
                    }

                    Item {
                        id: knob
                        readonly property int cells: Config.dateKnobDays
                        readonly property real dTheta: Config.dateKnobAngle * Math.PI / 180
                        readonly property int cellW: 32
                        width: cells * cellW
                        height: dateStrip.cellH

                        Repeater {
                            model: knob.cells
                            Item {
                                id: dayCell
                                required property int index
                                readonly property int off: index - Math.floor(knob.cells / 2)
                                readonly property real ct: Math.cos(dayCell.off * knob.dTheta)
                                readonly property var d: {
                                    var b = new Date(sysclock.date);
                                    b.setDate(b.getDate() + dayCell.off);
                                    return b;
                                }
                                readonly property bool today: dayCell.off === 0

                                width: knob.cellW
                                height: knob.height
                                x: knob.width / 2 - width / 2 + dayCell.off * knob.cellW
                                visible: ct > 0.03
                                opacity: Math.pow(Math.max(0, ct), 1.6)

                                Rectangle {
                                    visible: dayCell.today
                                    anchors.centerIn: parent
                                    width: parent.width + 4
                                    height: dateStrip.cellH
                                    radius: 12
                                    color: Theme.m3PrimaryContainer
                                }

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 0

                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: dayCell.today
                                            ? Qt.formatDateTime(dayCell.d, "ddd").toUpperCase()
                                            : Qt.formatDateTime(dayCell.d, "ddd").charAt(0)
                                        color: dayCell.today
                                            ? Theme.alpha(Theme.m3OnPrimaryContainer, 0.78)
                                            : Theme.m3OnSurfaceVariant
                                        font.family: Theme.m3FontSans
                                        font.pixelSize: 9
                                        font.variableAxes: ({
                                            "wght": dayCell.today ? 760 : 540,
                                            "ROND": 100
                                        })
                                    }

                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: Qt.formatDateTime(dayCell.d, "d")
                                        color: dayCell.today
                                            ? Theme.m3OnPrimaryContainer
                                            : Theme.m3OnSurface
                                        font.family: Theme.m3FontSans
                                        font.pixelSize: dayCell.today ? 14 : 12
                                        font.features: ({ "tnum": 1 })
                                        font.variableAxes: ({
                                            "wght": dayCell.today ? 780 : 560,
                                            "ROND": 100
                                        })
                                    }
                                }
                            }
                        }
                    }
                }

                MouseArea {
                    id: clockMa
                    anchors.fill: clockBtn
                    enabled: bar.expanded || bar.barForm
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: GlobalState.toggleCalendar()
                }
            }

            Item { Layout.fillWidth: bar.barForm }
        }

        HoverHandler {
            id: hover
            enabled: !bar.morphWanted && !bar.notifWanted && !bar.osdWanted && !bar.barForm && !bar.closeGuard
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // IN-PLACE TRANSIENT HOST: M3X OSD & M3X Oversized-Radius Notifications
    // ══════════════════════════════════════════════════════════════════════════
    Item {
        id: transientHost
        readonly property bool shown: bar.notifWanted || bar.osdWanted
        readonly property int contentH: bar.notifWanted ? (notifIsland.implicitHeight + 32)
              : bar.osdWanted ? 64
              : bar.collapsedH
        readonly property int contentW: bar.notifWanted ? bar.notifW
              : bar.osdWanted ? (OsdState.kind === "mode" ? Math.max(220, osdIsland.modeWidth + 44) : bar.osdW)
              : bar.collapsedW
        readonly property bool overflow: bar.barForm && contentH > bar.gameBarH

        anchors.top: parent.top
        anchors.topMargin: bar.topGap * (1 - bar.flushT)
        anchors.horizontalCenter: parent.horizontalCenter
        clip: !bar.barForm
        width: bar.barForm ? contentW : notch.width
        height: bar.barForm ? Math.max(bar.gameBarH, contentH) : notch.height

        Behavior on width {
            enabled: bar.barForm
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }
        Behavior on height {
            enabled: bar.barForm
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }

        Rectangle {
            anchors.fill: parent
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: 32
            bottomRightRadius: 32
            color: bar.notifWanted ? notifIsland.containerColor : Theme.m3SurfaceContainerHigh
            antialiasing: true
            visible: transientHost.overflow
            opacity: transientHost.shown ? 1 : 0
            Behavior on opacity {
                NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
            }
            layer.enabled: Theme.shadows
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.46)
                shadowBlur: 1.0
                shadowVerticalOffset: 8
                blurMax: 36
                autoPaddingEnabled: true
            }
        }

        NotificationIsland {
            id: notifIsland
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            width: bar.notifW - 32
            notif: Notifications.showing
            opacity: bar.notifWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity {
                NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
            }
        }

        OsdIsland {
            id: osdIsland
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            width: OsdState.kind === "mode" ? osdIsland.modeWidth : (bar.osdW - 28)
            opacity: bar.osdWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity {
                NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
            }
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // IN-PLACE PANEL MORPH HOST (Quick Settings, Launcher, Calendar, Pickers…)
    // ══════════════════════════════════════════════════════════════════════════
    Item {
        id: morphHost
        anchors.top: parent.top
        anchors.topMargin: (notch.height + 8) * bar.barT + bar.topGap * (1 - bar.flushT)
        anchors.horizontalCenter: parent.horizontalCenter

        readonly property int contentHeight: bar.polkitWanted ? (polkitContent.implicitHeight + 32)
              : bar.launcherWanted ? (launcher.implicitHeight + 32)
              : bar.ccWanted ? (controlCenter.implicitHeight + 32)
              : bar.wallpaperWanted ? (wallpaperContent.implicitHeight + 32)
              : bar.themeWanted ? (themeContent.implicitHeight + 32)
              : bar.logoutWanted ? (logoutContent.implicitHeight + 32)
              : bar.calendarWanted ? (calendarContent.implicitHeight + 32)
              : 0

        width: bar.barForm ? bar.morphW : notch.width
        height: bar.barForm ? contentHeight : notch.height

        Behavior on width {
            enabled: bar.barForm
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }
        Behavior on height {
            enabled: bar.barForm
            NumberAnimation {
                duration: Theme.dur(bar.overshootMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: bar.overshootCurve
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: 32
            color: Theme.m3SurfaceContainer
            antialiasing: true
            visible: bar.barForm
            opacity: bar.morphWanted ? 1 : 0
            Behavior on opacity {
                NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) }
            }
            layer.enabled: Theme.shadows
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.48)
                shadowBlur: 1.0
                shadowVerticalOffset: 10
                blurMax: 40
                autoPaddingEnabled: true
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: bar.morphWanted
        }

        LauncherContent {
            id: launcher
            anchors.fill: parent
            anchors.margins: 16
            clip: true
            active: bar.launcherWanted
            opacity: bar.launcherWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }

        ControlCenterContent {
            id: controlCenter
            anchors.fill: parent
            anchors.margins: 16
            clip: true
            active: bar.ccWanted
            opacity: bar.ccWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }

        WallpaperContent {
            id: wallpaperContent
            anchors.fill: parent
            anchors.margins: 16
            clip: true
            active: bar.wallpaperWanted
            opacity: bar.wallpaperWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }

        ThemeContent {
            id: themeContent
            anchors.fill: parent
            anchors.margins: 16
            clip: true
            active: bar.themeWanted
            opacity: bar.themeWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }

        LogoutContent {
            id: logoutContent
            anchors.fill: parent
            anchors.margins: 16
            clip: true
            active: bar.logoutWanted
            opacity: bar.logoutWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }

        PolkitContent {
            id: polkitContent
            anchors.fill: parent
            anchors.margins: 16
            clip: true
            active: bar.polkitWanted
            opacity: bar.polkitWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }

        CalendarContent {
            id: calendarContent
            anchors.fill: parent
            anchors.margins: 16
            clip: true
            active: bar.calendarWanted
            opacity: bar.calendarWanted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
        }
    }
}
