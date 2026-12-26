import QtQuick
import "../theme"

// Official Material 3 Expressive IconButton / IconToggleButton with circle <-> squircle morphing.
Item {
    id: root

    property string icon: ""
    property int size: 38
    property int iconSize: 20
    // "tonal" | "filled" | "standard" | "danger"
    property string variant: "tonal"
    property bool active: false
    property bool hasCustomInk: false
    property color customInk: M3Theme.m3OnSurfaceVariant
    property string tooltip: ""
    signal clicked()

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    readonly property bool hovered: hoverHandler.hovered
    readonly property bool pressed: mouseArea.pressed

    readonly property color _bgColor: {
        if (variant === "danger") return M3Theme.m3ErrorContainer;
        if (active || variant === "filled") return M3Theme.m3Primary;
        if (variant === "tonal") return M3Theme.m3SurfaceContainerHigh;
        return "transparent";
    }

    readonly property color _fgColor: {
        if (hasCustomInk && !active && variant !== "filled" && variant !== "danger") return customInk;
        if (variant === "danger") return M3Theme.m3OnErrorContainer;
        if (active || variant === "filled") return M3Theme.m3OnPrimary;
        return M3Theme.m3OnSurfaceVariant;
    }

    // Circle at rest -> tight squircle on press -> expressive rounded square when toggled active
    readonly property real _targetRadius: pressed
        ? Math.round(size * 0.28)
        : (active ? Math.round(size * 0.34) : size / 2)

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: root._targetRadius
        color: root._bgColor
        scale: root.pressed ? 0.93 : 1.0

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
        Behavior on color {
            ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) }
        }

        // Official M3 State Layer (8% hover, 10% press)
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: root._fgColor
            opacity: root.pressed ? M3Theme.statePressed : (root.hovered ? M3Theme.stateHover : 0.0)
            Behavior on opacity {
                NumberAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) }
            }
        }

        M3Icon {
            anchors.centerIn: parent
            name: root.icon
            size: root.iconSize
            filled: root.active || root.variant === "filled"
            color: root._fgColor
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
