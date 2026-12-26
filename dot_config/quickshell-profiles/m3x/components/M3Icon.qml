import QtQuick
import "../theme"

// Official Material Symbols Rounded variable icon with continuous FILL & weight morphing.
Text {
    id: root

    property string name: ""
    property int size: 20
    property bool filled: false
    property int weight: filled ? 600 : 400
    property int grade: M3Theme.opticalGrad

    property real _fillAnim: filled ? 1.0 : 0.0
    Behavior on _fillAnim {
        NumberAnimation {
            duration: M3Theme.dur(M3Theme.fastEffectsMs)
            easing.type: Easing.Bezier
            easing.bezierCurve: M3Theme.fastEffectsBezier
        }
    }

    text: name
    color: M3Theme.m3OnSurface
    font.family: M3Theme.fontIcon
    font.pixelSize: size
    font.variableAxes: ({
        "FILL": root._fillAnim,
        "wght": root.weight,
        "GRAD": root.grade,
        "opsz": Math.max(20, Math.min(48, root.size))
    })
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
}
