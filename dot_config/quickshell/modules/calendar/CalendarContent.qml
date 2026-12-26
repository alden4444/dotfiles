import QtQuick
import Quickshell
import "../../theme"
import "../../config"

// Material 3 Expressive Calendar Popover Surface (hosted inside Bar.qml's morphHost).
// Morphing chevron nav pills, clickable month/year capsule, and tabular day grid in m3SurfaceContainerLow.
Item {
    id: root

    property bool active: false
    implicitHeight: col.implicitHeight
    clip: true

    SystemClock { id: sysclock; precision: SystemClock.Minutes }
    readonly property date today: sysclock.date

    property int monthOffset: 0
    onActiveChanged: {
        if (active) Qt.callLater(() => keyCatcher.forceActiveFocus());
        else monthOffset = 0;
    }

    readonly property date shown: new Date(root.today.getFullYear(), root.today.getMonth() + root.monthOffset, 1)
    readonly property int shownYear: root.shown.getFullYear()
    readonly property int shownMonth: root.shown.getMonth()
    readonly property var monthNames: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]
    readonly property var baseDow: ["S", "M", "T", "W", "T", "F", "S"]
    readonly property int weekStart: Math.max(0, Math.min(6, Config.weekStartsOn))
    readonly property var dowLabels: {
        const out = [];
        for (let i = 0; i < 7; i++) out.push(baseDow[(i + weekStart) % 7]);
        return out;
    }

    function close() { GlobalState.calendarOpen = false; }

    readonly property var cells: {
        const y = root.shownYear, m = root.shownMonth;
        const startDow = (new Date(y, m, 1).getDay() - root.weekStart + 7) % 7;
        const daysInMonth = new Date(y, m + 1, 0).getDate();
        const daysInPrev = new Date(y, m, 0).getDate();
        const t = root.today;
        const curMonth = (t.getFullYear() === y && t.getMonth() === m);
        const out = [];
        for (let i = 0; i < 42; i++) {
            const dn = i - startDow + 1;
            let day, inMonth;
            if (dn < 1) { day = daysInPrev + dn; inMonth = false; }
            else if (dn > daysInMonth) { day = dn - daysInMonth; inMonth = false; }
            else { day = dn; inMonth = true; }
            out.push({ day: day, inMonth: inMonth, today: inMonth && curMonth && day === t.getDate() });
        }
        return out;
    }

    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: root.active
        Keys.onEscapePressed: root.close()
        Keys.onLeftPressed: root.monthOffset--
        Keys.onRightPressed: root.monthOffset++
    }

    Column {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 10

        // 1. Header Row: Morphing Prev/Next Circle Buttons + Month/Year Capsule
        Item {
            width: parent.width
            height: 36

            Rectangle {
                id: prevBtn
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 34
                height: 34
                radius: prevMa.pressed ? 10 : 17
                scale: prevMa.pressed ? 0.92 : 1.0
                color: Theme.m3SurfaceContainerHigh

                Behavior on radius {
                    NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
                }
                Behavior on scale {
                    NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: Theme.m3OnSurface
                    opacity: prevMa.pressed ? Theme.m3StatePressed : (prevMa.containsMouse ? Theme.m3StateHover : 0.0)
                }

                Text {
                    anchors.centerIn: parent
                    text: "chevron_left"
                    color: Theme.m3OnSurfaceVariant
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 20
                    font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                }

                MouseArea {
                    id: prevMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.monthOffset--
                }
            }

            Rectangle {
                id: titleBtn
                anchors.centerIn: parent
                width: titleText.implicitWidth + 24
                height: 32
                radius: titleMa.pressed ? 10 : 16
                color: root.monthOffset !== 0 ? Theme.m3SecondaryContainer : Theme.m3SurfaceContainerHigh

                Behavior on radius {
                    NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
                }
                Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: Theme.m3OnSurface
                    opacity: titleMa.pressed ? Theme.m3StatePressed : (titleMa.containsMouse ? Theme.m3StateHover : 0.0)
                }

                Text {
                    id: titleText
                    anchors.centerIn: parent
                    text: `${root.monthNames[root.shownMonth]} ${root.shownYear}`
                    color: root.monthOffset !== 0 ? Theme.m3OnSecondaryContainer : Theme.m3OnSurface
                    font.family: Theme.m3FontSans
                    font.pixelSize: 13
                    font.features: ({ "tnum": 1 })
                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                }

                MouseArea {
                    id: titleMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.monthOffset = 0
                }
            }

            Rectangle {
                id: nextBtn
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 34
                height: 34
                radius: nextMa.pressed ? 10 : 17
                scale: nextMa.pressed ? 0.92 : 1.0
                color: Theme.m3SurfaceContainerHigh

                Behavior on radius {
                    NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
                }
                Behavior on scale {
                    NumberAnimation { duration: Theme.dur(Theme.m3FastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: Theme.m3FastSpatialBezier }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: Theme.m3OnSurface
                    opacity: nextMa.pressed ? Theme.m3StatePressed : (nextMa.containsMouse ? Theme.m3StateHover : 0.0)
                }

                Text {
                    anchors.centerIn: parent
                    text: "chevron_right"
                    color: Theme.m3OnSurfaceVariant
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 20
                    font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                }

                MouseArea {
                    id: nextMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.monthOffset++
                }
            }
        }

        // 2. Grouped Tonal Month Grid Card
        Rectangle {
            width: parent.width
            height: gridInner.implicitHeight + 20
            radius: 22
            color: Theme.m3SurfaceContainerLow

            Column {
                id: gridInner
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 10
                spacing: 4

                // Weekday Header
                Row {
                    width: parent.width
                    Repeater {
                        model: root.dowLabels
                        delegate: Item {
                            required property var modelData
                            width: gridInner.width / 7
                            height: 22
                            Text {
                                anchors.centerIn: parent
                                text: modelData
                                color: Theme.m3OnSurfaceVariant
                                font.family: Theme.m3FontSans
                                font.pixelSize: 11
                                font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                            }
                        }
                    }
                }

                // 6-Week Day Grid
                Grid {
                    width: parent.width
                    columns: 7
                    rowSpacing: 2

                    Repeater {
                        model: root.cells
                        delegate: Item {
                            id: dayDel
                            required property var modelData
                            width: gridInner.width / 7
                            height: Math.max(30, Config.calendarCellHeight)

                            readonly property bool showCell: modelData.inMonth || Config.calendarShowAdjacent

                            Rectangle {
                                visible: dayDel.showCell
                                anchors.centerIn: parent
                                width: 30
                                height: 30
                                radius: modelData.today ? 15 : 10
                                color: modelData.today
                                    ? Theme.m3PrimaryTone
                                    : (dayHover.hovered && modelData.inMonth ? Theme.m3SurfaceContainerHigh : "transparent")

                                HoverHandler { id: dayHover }

                                Text {
                                    anchors.centerIn: parent
                                    text: dayDel.modelData.day
                                    color: dayDel.modelData.today
                                        ? Theme.m3OnPrimaryTone
                                        : (dayDel.modelData.inMonth
                                            ? Theme.m3OnSurface
                                            : Theme.alpha(Theme.m3OnSurfaceVariant, 0.38))
                                    font.family: Theme.m3FontSans
                                    font.pixelSize: 12
                                    font.features: ({ "tnum": 1 })
                                    font.variableAxes: ({
                                        "wght": dayDel.modelData.today ? 700 : 500,
                                        "GRAD": Theme.m3OpticalGrad,
                                        "ROND": 100
                                    })
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
