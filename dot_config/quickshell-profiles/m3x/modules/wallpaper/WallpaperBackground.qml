import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../config"
import "../../theme"

// Native dual-buffer crossfade wallpaper surface on WlrLayer.Background.
PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "quickshell:wallpaper"
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: M3Theme.m3Surface

    property bool showA: true
    readonly property string wpPath: ShellConfig.wallpaper

    function toUrl(p) {
        if (!p || p.length === 0) return "";
        return p.startsWith("/") ? ("file://" + p) : p;
    }

    function loadNext(p) {
        const u = toUrl(p);
        if (u === "") return;
        if (showA) imgB.source = u;
        else imgA.source = u;
    }

    onWpPathChanged: loadNext(wpPath)
    Component.onCompleted: {
        const u = toUrl(wpPath);
        if (u !== "") imgA.source = u;
    }

    Image {
        id: imgA
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        sourceSize.width: root.screen ? root.screen.width : 1920
        sourceSize.height: root.screen ? root.screen.height : 1080
        opacity: root.showA ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.slowEffectsMs * 2)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.slowEffectsBezier
            }
        }
        onStatusChanged: if (status === Image.Ready && !root.showA) root.showA = true
    }

    Image {
        id: imgB
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        sourceSize.width: root.screen ? root.screen.width : 1920
        sourceSize.height: root.screen ? root.screen.height : 1080
        opacity: root.showA ? 0.0 : 1.0
        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.slowEffectsMs * 2)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.slowEffectsBezier
            }
        }
        onStatusChanged: if (status === Image.Ready && root.showA) root.showA = false
    }
}
