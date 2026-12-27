import QtQuick
import QtQuick.Effects
import Quickshell
import "../../theme"
import "../../config"
import "../../services"

// Material 3 Expressive Wallpaper Picker (hosted inside Bar.qml's morphHost).
// Morphing corner radii on active/pressed thumbnails + m3PrimaryTone check badge.
Item {
    id: root

    property bool active: false
    implicitHeight: col.implicitHeight
    clip: true

    function close() { GlobalState.wallpaperPickerOpen = false; }
    function pick(path) {
        Config.wallpaper = path;
        Quickshell.execDetached(["bash", `${Quickshell.env("HOME")}/.config/wallust/wallpaper-record.sh`, Config.theme, path]);
    }

    onActiveChanged: if (active) Qt.callLater(() => keyCatcher.forceActiveFocus());

    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: root.active
        Keys.onEscapePressed: root.close()
    }

    Column {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 12

        // Header Row
        Item {
            width: parent.width
            height: 36

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Wallpaper"
                    color: Theme.m3OnSurface
                    font.family: Theme.m3FontSans
                    font.pixelSize: 16
                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    height: 24
                    width: thmLbl.implicitWidth + 16
                    radius: 12
                    color: Theme.m3SecondaryContainer

                    Text {
                        id: thmLbl
                        anchors.centerIn: parent
                        text: Config.theme
                        color: Theme.m3OnSecondaryContainer
                        font.family: Theme.m3FontSans
                        font.pixelSize: 11
                        font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                    }
                }
            }

            Rectangle {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 34
                height: 34
                radius: closeMa.pressed ? 10 : 17
                color: Theme.m3SurfaceContainerHigh

                Behavior on radius {
                    NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
                }

                Text {
                    anchors.centerIn: parent
                    text: "close"
                    color: Theme.m3OnSurfaceVariant
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 18
                    font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                }

                MouseArea {
                    id: closeMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.close()
                }
            }
        }

        GridView {
            id: gridv
            width: parent.width
            height: Math.min(contentHeight, 356)
            clip: true
            readonly property int targetCell: 186
            readonly property int cols: Math.max(1, Math.round(width / targetCell))
            cellWidth: Math.floor(width / cols)
            cellHeight: Math.round(cellWidth * 0.62)
            model: Wallpapers.model
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item {
                id: cell
                required property string filePath
                required property url fileUrl
                width: gridv.cellWidth
                height: gridv.cellHeight
                readonly property bool current: filePath === Config.wallpaper
                readonly property real cardRadius: cellMa.pressed ? 10 : (current ? 22 : 14)

                Item {
                    anchors.fill: parent
                    anchors.margins: 5
                    scale: cellMa.pressed ? 0.97 : 1.0

                    Behavior on scale {
                        NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
                    }

                    Image {
                        id: thumb
                        anchors.fill: parent
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: true
                        sourceSize.width: 320
                        sourceSize.height: 200
                        source: cell.fileUrl
                        visible: false
                        layer.enabled: true
                    }
                    Rectangle {
                        id: thumbMask
                        anchors.fill: parent
                        radius: cell.cardRadius
                        visible: false
                        layer.enabled: true
                        Behavior on radius {
                            NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
                        }
                    }
                    MultiEffect {
                        anchors.fill: parent
                        source: thumb
                        maskSource: thumbMask
                        maskEnabled: true
                        maskThresholdMin: 0.5
                        maskSpreadAtMin: 1.0
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: thumbMask.radius
                        color: "transparent"
                        border.color: cell.current
                            ? Theme.m3PrimaryTone
                            : (cellMa.containsMouse ? Theme.m3Outline : "transparent")
                        border.width: cell.current ? 2 : (cellMa.containsMouse ? 2 : 0)
                        Behavior on border.color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                    }

                    Rectangle {
                        visible: cell.current
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 8
                        width: 24
                        height: 24
                        radius: 12
                        color: Theme.m3PrimaryTone

                        Text {
                            anchors.centerIn: parent
                            text: "check"
                            color: Theme.m3OnPrimaryTone
                            font.family: Theme.m3FontIcon
                            font.pixelSize: 15
                            font.variableAxes: ({ "FILL": 1, "wght": 700, "GRAD": 0, "opsz": 20 })
                        }
                    }

                    MouseArea {
                        id: cellMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.pick(cell.filePath)
                    }
                }
            }
        }
    }
}
