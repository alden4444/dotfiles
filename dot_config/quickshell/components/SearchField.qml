import QtQuick
import "../theme"

// Official Material 3 Expressive Stadium Search Field.
// Exposes `input` and `text` aliases so existing callers can drive activeFocus seamlessly.
Rectangle {
    id: root

    property alias text: input.text
    property alias input: input
    property string placeholder: "Search"
    signal accepted()

    implicitHeight: 42
    radius: height / 2
    color: Theme.m3SurfaceContainerHigh
    border.width: input.activeFocus ? 2 : 1
    border.color: input.activeFocus ? Theme.m3PrimaryTone : Theme.alpha(Theme.m3OutlineVariant, 0.40)

    Behavior on border.color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

    Text {
        id: searchIcon
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: "search"
        color: input.activeFocus ? Theme.m3PrimaryTone : Theme.m3OnSurfaceVariant
        font.family: Theme.m3FontIcon
        font.pixelSize: 18
        font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
    }

    TextInput {
        id: input
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: searchIcon.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 14
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: Theme.m3OnSurface
        selectionColor: Theme.alpha(Theme.m3PrimaryTone, 0.35)
        font.family: Theme.m3FontSans
        font.pixelSize: 13
        onAccepted: root.accepted()
    }

    Text {
        anchors.left: input.left
        anchors.verticalCenter: parent.verticalCenter
        text: root.placeholder
        color: Theme.m3OnSurfaceVariant
        font.family: Theme.m3FontSans
        font.pixelSize: 13
        visible: input.text.length === 0
    }
}
