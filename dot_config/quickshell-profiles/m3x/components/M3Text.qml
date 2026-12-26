import QtQuick
import "../theme"

// Official Material 3 Expressive Typography Scale powered by Google Sans Flex variable axes.
Text {
    id: root

    // displayLarge | displayMedium | displaySmall | headlineLarge | headlineMedium | headlineSmall |
    // titleLarge | titleMedium | titleSmall | bodyLarge | bodyMedium | bodySmall |
    // labelLarge | labelMedium | labelSmall
    property string role: "bodyMedium"
    property bool emphasized: false
    property bool tabular: false
    property bool mono: false

    readonly property var _spec: {
        switch (role) {
        case "displayLarge":   return { size: 57, weight: 400, emp: 600, tracking: -0.25, display: true };
        case "displayMedium":  return { size: 45, weight: 400, emp: 600, tracking: 0.0,   display: true };
        case "displaySmall":   return { size: 36, weight: 400, emp: 600, tracking: 0.0,   display: true };
        case "headlineLarge":  return { size: 32, weight: 400, emp: 600, tracking: 0.0,   display: false };
        case "headlineMedium": return { size: 28, weight: 400, emp: 600, tracking: 0.0,   display: false };
        case "headlineSmall":  return { size: 24, weight: 400, emp: 600, tracking: 0.0,   display: false };
        case "titleLarge":     return { size: 22, weight: 400, emp: 600, tracking: 0.0,   display: false };
        case "titleMedium":    return { size: 16, weight: 500, emp: 700, tracking: 0.15,  display: false };
        case "titleSmall":     return { size: 14, weight: 500, emp: 700, tracking: 0.1,   display: false };
        case "bodyLarge":      return { size: 16, weight: 400, emp: 500, tracking: 0.25,  display: false };
        case "bodySmall":      return { size: 12, weight: 400, emp: 500, tracking: 0.3,   display: false };
        case "labelLarge":     return { size: 14, weight: 500, emp: 700, tracking: 0.1,   display: false };
        case "labelMedium":    return { size: 12, weight: 500, emp: 700, tracking: 0.4,   display: false };
        case "labelSmall":     return { size: 11, weight: 500, emp: 700, tracking: 0.4,   display: false };
        default:               return { size: 14, weight: 400, emp: 500, tracking: 0.2,   display: false };
        }
    }

    readonly property int _resolvedWeight: emphasized ? _spec.emp : _spec.weight

    color: M3Theme.m3OnSurface
    font.family: mono ? M3Theme.fontMono : M3Theme.fontSans
    font.pixelSize: _spec.size
    font.weight: _resolvedWeight
    font.letterSpacing: _spec.tracking
    font.features: tabular ? ({ "tnum": 1 }) : ({})
    font.variableAxes: mono ? ({}) : ({
        "wght": root._resolvedWeight,
        "GRAD": M3Theme.opticalGrad,
        "ROND": (root.emphasized || root._spec.display) ? 100 : 25,
        "opsz": Math.max(8, Math.min(144, root._spec.size))
    })
    renderType: Text.QtRendering
    verticalAlignment: Text.AlignVCenter
}
