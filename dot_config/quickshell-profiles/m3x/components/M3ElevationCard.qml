import QtQuick
import QtQuick.Effects
import "../theme"

// Pure opaque Material 3 Expressive tonal surface card.
// Casts its optional ambient elevation shadow strictly from the background shape alone.
Item {
    id: root

    property color fill: M3Theme.m3SurfaceContainer
    property real radius: M3Theme.cornerExtraLargeIncreased
    property bool outlined: true
    property color borderColor: M3Theme.floatingEdge
    property bool elevated: true
    property int shadowOffsetY: 6
    property int shadowSpread: 28

    default property alias content: contentHolder.data

    Rectangle {
        id: bgShape
        anchors.fill: parent
        radius: root.radius
        color: root.fill
        border.width: root.outlined ? 1 : 0
        border.color: root.borderColor
        antialiasing: true

        Behavior on color {
            ColorAnimation { duration: M3Theme.dur(M3Theme.defaultEffectsMs) }
        }
        Behavior on radius {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastSpatialBezier
            }
        }

        layer.enabled: root.elevated && M3Theme.shadowsEnabled
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: M3Theme.ambientShadow
            shadowBlur: 0.78
            shadowVerticalOffset: root.shadowOffsetY
            blurMax: root.shadowSpread
            autoPaddingEnabled: true
        }
    }

    Item {
        id: contentHolder
        anchors.fill: parent
    }
}
