import QtQuick
import Quickshell
import "../../theme"
import "../../config"
import "../../services"

// Material 3 Expressive Colour Scheme Switcher (hosted inside Bar.qml's morphHost).
Item {
    id: root

    property bool active: false
    implicitHeight: col.implicitHeight
    clip: true

    function close() { GlobalState.themeSwitcherOpen = false; }
    function apply(name) {
        Quickshell.execDetached(["bash", `${Quickshell.env("HOME")}/.config/wallust/theme-apply.sh`, name]);
    }

    onActiveChanged: {
        if (active) {
            Themes.refresh();
            Qt.callLater(() => keyCatcher.forceActiveFocus());
        }
    }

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

        Item {
            width: parent.width
            height: 36

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: "Theme"
                color: Theme.m3OnSurface
                font.family: Theme.m3FontSans
                font.pixelSize: 16
                font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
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
            height: Math.min(contentHeight, 324)
            clip: true
            cellWidth: Math.floor(width / 3)
            cellHeight: 96
            model: Themes.list
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item {
                id: cell
                required property var modelData
                width: gridv.cellWidth
                height: gridv.cellHeight
                readonly property bool current: modelData.name === Config.theme

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 5
                    radius: cellMa.pressed ? 10 : (cell.current ? 24 : 16)
                    scale: cellMa.pressed ? 0.97 : 1.0
                    color: cell.modelData.bg
                    border.color: cell.current
                        ? Theme.m3PrimaryTone
                        : (cellMa.containsMouse ? Theme.m3Outline : "transparent")
                    border.width: cell.current ? 2 : (cellMa.containsMouse ? 2 : 0)

                    Behavior on radius {
                        NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
                    }
                    Behavior on scale {
                        NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
                    }
                    Behavior on border.color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                    Column {
                        anchors.centerIn: parent
                        spacing: 8

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 44
                            height: 10
                            radius: 5
                            color: cell.modelData.accent
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: cell.modelData.name
                            color: cell.modelData.accent
                            font.family: Theme.m3FontSans
                            font.pixelSize: 12
                            font.variableAxes: ({
                                "wght": cell.current ? 600 : 500,
                                "GRAD": Theme.m3OpticalGrad,
                                "ROND": 100
                            })
                        }
                    }

                    Rectangle {
                        visible: cell.current
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 8
                        width: 22
                        height: 22
                        radius: 11
                        color: Theme.m3PrimaryTone

                        Text {
                            anchors.centerIn: parent
                            text: "check"
                            color: Theme.m3OnPrimaryTone
                            font.family: Theme.m3FontIcon
                            font.pixelSize: 14
                            font.variableAxes: ({ "FILL": 1, "wght": 700, "GRAD": 0, "opsz": 20 })
                        }
                    }

                    MouseArea {
                        id: cellMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.apply(cell.modelData.name)
                    }
                }
            }
        }
    }
}
