import QtQuick
import Quickshell.Widgets
import "../../theme"
import "../../services"
import "../../components"

// Android 16 / Pixel 9 Dynamic Wallpaper-Tinted Media Card.
// Uses M3Theme.m3SecondaryContainer tonal surface + circle-to-rounded-square morphing Play/Pause action.
Rectangle {
    id: root

    width: parent ? parent.width : 372
    height: 112
    radius: M3Theme.cornerExtraLarge
    color: M3Theme.m3SecondaryContainer
    clip: true

    Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.defaultEffectsMs) } }

    Row {
        anchors.fill: parent
        anchors.margins: M3Theme.s4
        spacing: 14

        // Album Art (16px cornerLarge rounded square)
        ClippingRectangle {
            width: 72
            height: 72
            anchors.verticalCenter: parent.verticalCenter
            radius: M3Theme.cornerLarge
            color: M3Theme.m3SurfaceContainerHighest

            Image {
                id: artImg
                anchors.fill: parent
                visible: MediaService.artUrl !== "" && status === Image.Ready
                source: MediaService.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            M3Icon {
                anchors.centerIn: parent
                visible: !artImg.visible
                name: "music_note"
                size: 28
                filled: true
                color: M3Theme.m3OnSurfaceVariant
            }
        }

        // Metadata Column
        Column {
            width: Math.max(0, parent.width - 72 - controlsRow.width - 28)
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            // Source Player Chip
            Rectangle {
                height: 20
                width: Math.min(parent.width, srcLabel.implicitWidth + 14)
                radius: 10
                color: M3Theme.m3TertiaryContainer

                M3Text {
                    id: srcLabel
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 10, implicitWidth)
                    role: "labelSmall"
                    emphasized: true
                    text: MediaService.sourceName
                    color: M3Theme.m3OnTertiaryContainer
                    elide: Text.ElideRight
                }
            }

            M3Text {
                width: parent.width
                role: "titleSmall"
                emphasized: true
                text: MediaService.title
                color: M3Theme.m3OnSecondaryContainer
                elide: Text.ElideRight
            }

            M3Text {
                visible: MediaService.artist !== ""
                width: parent.width
                role: "bodySmall"
                text: MediaService.artist
                color: M3Theme.withAlpha(M3Theme.m3OnSecondaryContainer, 0.80)
                elide: Text.ElideRight
            }
        }

        // Transport Controls + Signature Morphing Play/Pause Button
        Row {
            id: controlsRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            M3IconButton {
                anchors.verticalCenter: parent.verticalCenter
                size: 34
                iconSize: 19
                icon: "skip_previous"
                variant: "standard"
                hasCustomInk: true
                customInk: M3Theme.m3OnSecondaryContainer
                onClicked: MediaService.previous()
            }

            // Circle (22px radius) when paused -> Rounded Square (13px radius) when playing
            Item {
                width: 44
                height: 44
                anchors.verticalCenter: parent.verticalCenter

                HoverHandler { id: playHover; cursorShape: Qt.PointingHandCursor }

                Rectangle {
                    anchors.fill: parent
                    radius: playMouse.pressed ? 10 : (MediaService.isPlaying ? 13 : 22)
                    color: M3Theme.m3Primary
                    scale: playMouse.pressed ? 0.92 : 1.0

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

                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: M3Theme.m3OnPrimary
                        opacity: playHover.hovered ? M3Theme.stateHover : 0.0
                    }

                    M3Icon {
                        anchors.centerIn: parent
                        name: MediaService.isPlaying ? "pause" : "play_arrow"
                        size: 24
                        filled: true
                        color: M3Theme.m3OnPrimary
                    }
                }

                MouseArea {
                    id: playMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: MediaService.togglePlay()
                }
            }

            M3IconButton {
                anchors.verticalCenter: parent.verticalCenter
                size: 34
                iconSize: 19
                icon: "skip_next"
                variant: "standard"
                hasCustomInk: true
                customInk: M3Theme.m3OnSecondaryContainer
                onClicked: MediaService.next()
            }
        }
    }

    // Bottom Track Progress Hairline Bar
    Rectangle {
        visible: MediaService.positionRatio > 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 3
        color: M3Theme.withAlpha(M3Theme.m3OnSecondaryContainer, 0.16)

        Rectangle {
            height: parent.height
            width: parent.width * MediaService.positionRatio
            color: M3Theme.m3Primary
        }
    }
}
