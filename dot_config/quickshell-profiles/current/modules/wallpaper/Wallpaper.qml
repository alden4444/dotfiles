import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../config"

// Native wallpaper renderer: one background-layer surface per monitor showing
// Config.wallpaper with a smooth crossfade when it changes.
PanelWindow {
    id: w

    required property var modelData
    screen: modelData

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "quickshell:wallpaper"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.background

    property bool showA: true
    readonly property string source: Config.wallpaper

    function toUrl(p) {
        return (p && p.length > 0) ? (p.startsWith("/") ? "file://" + p : p) : "";
    }
    function apply(p) {
        const url = toUrl(p);
        if (url === "")
            return;
        if (showA)
            imgB.source = url;
        else
            imgA.source = url;
    }

    onSourceChanged: apply(source)
    Component.onCompleted: apply(source)

    Image {
        id: imgA
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        sourceSize.width: w.screen ? w.screen.width : 0
        sourceSize.height: w.screen ? w.screen.height : 0
        opacity: w.showA ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: Config.wallpaperFade
                easing.type: Easing.InOutQuad
            }
        }
        onStatusChanged: if (status === Image.Ready && !w.showA) w.showA = true
    }

    Image {
        id: imgB
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        sourceSize.width: w.screen ? w.screen.width : 0
        sourceSize.height: w.screen ? w.screen.height : 0
        opacity: w.showA ? 0 : 1
        Behavior on opacity {
            NumberAnimation {
                duration: Config.wallpaperFade
                easing.type: Easing.InOutQuad
            }
        }
        onStatusChanged: if (status === Image.Ready && w.showA) w.showA = false
    }
}
