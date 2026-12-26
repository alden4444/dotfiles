import QtQuick
import "../theme"

// Official Material 3 Expressive Tonal Stadium Pill.
Surface {
    id: root

    fill: Theme.m3SurfaceContainer
    radius: Theme.m3CornerFull
    hairline: true

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Theme.dur(Theme.m3DefaultSpatialMs)
            easing.type: Easing.Bezier
            easing.bezierCurve: Theme.m3DefaultSpatialBezier
        }
    }
    Behavior on implicitHeight {
        NumberAnimation {
            duration: Theme.dur(Theme.m3DefaultSpatialMs)
            easing.type: Easing.Bezier
            easing.bezierCurve: Theme.m3DefaultSpatialBezier
        }
    }
}
