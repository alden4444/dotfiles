import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Native wallpaper renderer fallback when neither awww-daemon nor swww-daemon is
// running. Watches ~/.cache/current_wallpaper and crossfades smoothly per screen.
Scope {
    id: root

    readonly property string home: Quickshell.env("HOME")
    property string currentPath: ""
    property bool externalDaemonRunning: false

    function checkExternalDaemon() {
        daemonCheck.running = false;
        daemonCheck.running = true;
    }

    Process {
        id: daemonCheck

        running: true
        command: ["sh", "-c", "pgrep -x awww-daemon >/dev/null 2>&1 || pgrep -x swww-daemon >/dev/null 2>&1"]
        onExited: (code) => {
            root.externalDaemonRunning = (code === 0);
        }
    }

    FileView {
        id: currentWallFile

        path: root.home + "/.cache/current_wallpaper"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: {
            reload();
            root.checkExternalDaemon();
        }
        onLoaded: {
            var p = text().trim();
            if (p !== "")
                root.currentPath = p;
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: w

            required property var modelData

            screen: modelData
            visible: !root.externalDaemonRunning && root.currentPath !== ""
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "quickshell:wallpaper"
            exclusionMode: ExclusionMode.Ignore
            color: Theme.mSurface

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            property bool showA: true
            readonly property string source: root.currentPath
            readonly property int fadeMs: Prefs.motionScale > 0 ? Math.max(150, Math.round((Prefs.wallTransDuration || 0.6) * 600)) : 0

            function toUrl(p) {
                return (p && p.length > 0) ? (p.startsWith("/") ? "file://" + encodeURI(p) : p) : "";
            }

            function apply(p) {
                var url = toUrl(p);
                if (url === "")
                    return;
                if (showA) {
                    if (imgA.source.toString() === url)
                        return;
                    imgB.source = url;
                } else {
                    if (imgB.source.toString() === url)
                        return;
                    imgA.source = url;
                }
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
                onStatusChanged: if (status === Image.Ready && !w.showA) w.showA = true

                Behavior on opacity {
                    NumberAnimation {
                        duration: w.fadeMs
                        easing.type: Easing.InOutQuad
                    }
                }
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
                onStatusChanged: if (status === Image.Ready && w.showA) w.showA = false

                Behavior on opacity {
                    NumberAnimation {
                        duration: w.fadeMs
                        easing.type: Easing.InOutQuad
                    }
                }
            }
        }
    }
}
