import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../theme"
import "../../config"

// Material 3 Expressive Power Menu (hosted inside Bar.qml's morphHost).
// Connected group geometry (22px outer caps / 6px inner faces -> 28px active pill -> 16px two-step danger confirm).
Item {
    id: root

    property bool active: false
    implicitHeight: rowItem.height
    clip: true

    readonly property var actions: [
        { id: "lock",     label: "Lock",      glyph: "lock",                confirm: false },
        { id: "suspend",  label: "Suspend",   glyph: "bedtime",             confirm: false },
        { id: "logout",   label: "Log Out",   glyph: "logout",              confirm: true  },
        { id: "reboot",   label: "Reboot",    glyph: "restart_alt",         confirm: true  },
        { id: "poweroff", label: "Power Off", glyph: "power_settings_new",  confirm: true  }
    ]
    property int index: 0
    property string armed: ""
    onIndexChanged: armed = ""

    function close() { GlobalState.logoutOpen = false; }

    function execute(id) {
        if (id === "logout")        Hyprland.dispatch("hl.dsp.exit()");
        else if (id === "lock")     GlobalState.requestLock();
        else if (id === "suspend")  Quickshell.execDetached(["systemctl", "suspend"]);
        else if (id === "reboot")   Quickshell.execDetached(["systemctl", "reboot"]);
        else if (id === "poweroff") Quickshell.execDetached(["systemctl", "poweroff"]);
    }

    function activate(i) {
        const a = actions[i];
        if (!a) return;
        if (a.confirm && armed !== a.id) { armed = a.id; return; }
        execute(a.id);
        close();
    }

    onActiveChanged: {
        if (active) {
            index = 0;
            armed = "";
            Qt.callLater(() => keyCatcher.forceActiveFocus());
        }
    }

    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: root.active
        Keys.onEscapePressed: {
            if (root.armed !== "") root.armed = "";
            else root.close();
        }
        Keys.onLeftPressed: root.index = Math.max(0, root.index - 1)
        Keys.onRightPressed: root.index = Math.min(root.actions.length - 1, root.index + 1)
        Keys.onReturnPressed: root.activate(root.index)
        Keys.onEnterPressed: root.activate(root.index)
    }

    Row {
        id: rowItem
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 4
        height: 92

        Repeater {
            model: root.actions
            delegate: Rectangle {
                id: tile
                required property var modelData
                required property int index

                readonly property bool sel: index === root.index
                readonly property bool isArmed: root.armed === modelData.id
                readonly property bool isFirst: index === 0
                readonly property bool isLast: index === root.actions.length - 1

                readonly property real leftRad: tileMa.pressed ? 12
                    : (isArmed ? 16 : (sel ? 28 : (isFirst ? 22 : 6)))
                readonly property real rightRad: tileMa.pressed ? 12
                    : (isArmed ? 16 : (sel ? 28 : (isLast ? 22 : 6)))

                width: Math.floor((root.width - rowItem.spacing * (root.actions.length - 1)) / root.actions.length)
                height: 92
                scale: tileMa.pressed ? 0.96 : 1.0
                topLeftRadius: leftRad
                bottomLeftRadius: leftRad
                topRightRadius: rightRad
                bottomRightRadius: rightRad

                color: isArmed
                    ? Theme.m3ErrorContainer
                    : (sel ? Theme.m3PrimaryTone : Theme.m3SurfaceContainer)
                border.color: isArmed ? Theme.m3Error : "transparent"
                border.width: isArmed ? 2 : 0

                Behavior on topLeftRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                Behavior on bottomLeftRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                Behavior on topRightRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                Behavior on bottomRightRadius { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                Behavior on scale { NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier } }
                Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }
                Behavior on border.color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                Column {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tile.modelData.glyph
                        color: tile.isArmed
                            ? Theme.m3OnErrorContainer
                            : (tile.sel ? Theme.m3OnPrimaryTone : Theme.m3OnSurfaceVariant)
                        font.family: Theme.m3FontIcon
                        font.pixelSize: 24
                        font.variableAxes: ({
                            "FILL": (tile.sel || tile.isArmed) ? 1 : 0,
                            "wght": (tile.sel || tile.isArmed) ? 600 : 400,
                            "GRAD": 0,
                            "opsz": 24
                        })
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tile.isArmed ? "Confirm?" : tile.modelData.label
                        color: tile.isArmed
                            ? Theme.m3OnErrorContainer
                            : (tile.sel ? Theme.m3OnPrimaryTone : Theme.m3OnSurface)
                        font.family: Theme.m3FontSans
                        font.pixelSize: 12
                        font.variableAxes: ({
                            "wght": (tile.sel || tile.isArmed) ? 600 : 500,
                            "GRAD": Theme.m3OpticalGrad,
                            "ROND": 100
                        })
                    }
                }

                MouseArea {
                    id: tileMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: root.index = tile.index
                    onClicked: root.activate(tile.index)
                }
            }
        }
    }
}
