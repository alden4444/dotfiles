import QtQuick
import QtQuick.Effects
import "../theme"

// Official Material 3 Expressive Tonal Surface Container.
Item {
    id: root

    property color fill: Theme.m3SurfaceContainer
    property int radius: Theme.m3CornerLargeIncreased
    property bool hairline: true
    property color hairlineColor: Theme.alpha(Theme.m3OutlineVariant, 0.40)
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
            shadowColor: Theme.shadow
            shadowBlur: Theme.shadowBlur
            shadowVerticalOffset: Theme.shadowY
            blurMax: Theme.shadowBlurMax
            autoPaddingEnabled: true
        }
    }

    Item {
        id: holder
        anchors.fill: parent
    }
}
