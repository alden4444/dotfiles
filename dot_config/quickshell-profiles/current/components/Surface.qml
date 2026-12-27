import QtQuick
import QtQuick.Effects
import "../theme"

// Official Material 3 Expressive Borderless Tonal Surface Container.
// Separates layers purely through tonal elevation and soft ambient shadows (zero 1px hairlines).
Item {
    id: root

    property color fill: Theme.m3SurfaceContainer
    property int radius: Theme.m3CornerLargeIncreased
    property bool hairline: false
    property color hairlineColor: "transparent"
    property bool floating: false

    default property alias content: holder.data

    Rectangle {
        id: bgShape
        anchors.fill: parent
        radius: root.radius
        color: root.fill
        border.width: root.hairline ? 1 : 0
        border.color: root.hairlineColor
        antialiasing: true
        layer.enabled: root.floating && Theme.shadows
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.44)
            shadowBlur: 1.0
            shadowVerticalOffset: 4
            blurMax: 26
            autoPaddingEnabled: true
        }
    }

    Item {
        id: holder
        anchors.fill: parent
    }
}
