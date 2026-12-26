import QtQuick
import Quickshell
import Quickshell.Widgets
import "../../theme"
import "../../config"
import "../../services"
import "../../components"
import "Calculator.js" as Calc

// Material 3 Expressive App Launcher, Calculator ("="), and Clipboard (":") surface.
// Hosted inside Bar.qml's morphHost:
//   - 48px stadium search pill in m3SurfaceContainerHigh with 2px m3PrimaryTone focus ring
//   - Connected grouped result list (20px outer / 4px inner corners -> full stadium pill on selection)
//   - Zero missing-icon warnings via Quickshell.iconPath(..., true) + Material Symbols Rounded fallbacks
Item {
    id: root

    property bool active: false
    implicitHeight: column.implicitHeight
    clip: true

    readonly property int rowH: Math.max(48, Config.launcherRowHeight)
    readonly property int rowGap: 3
    readonly property int listCap: rowH * Config.launcherMaxRows + rowGap * Math.max(0, Config.launcherMaxRows - 1)

    readonly property string mode: {
        const t = field.text;
        if (t.startsWith("=")) return "calc";
        if (t.startsWith(":")) return "clip";
        return "apps";
    }
    readonly property string queryBody: mode === "apps" ? field.text : field.text.slice(1)
    readonly property string modeLabel: mode === "calc" ? "Calculator"
                                      : mode === "clip" ? "Clipboard" : "Apps"
    readonly property string modeGlyph: mode === "calc" ? "calculate"
                                      : mode === "clip" ? "content_paste" : "search"

    readonly property var items: !active ? [] : buildItems()
    property int index: 0
    property bool animateTransitions: false

    function buildItems() {
        if (mode === "calc") return calcItems();
        if (mode === "clip") return clipItems();
        return appItems();
    }

    function appItems() {
        return Apps.query(queryBody).map((e, idx) => ({
            key: "app:" + (e.id || (e.name + "#" + idx)),
            iconName: e.icon || "",
            title: e.name,
            subtitle: e.genericName || e.comment || "",
            run: () => e.execute()
        }));
    }

    function calcItems() {
        const expr = queryBody.trim();
        if (expr === "")
            return [{ key: "calc:empty", iconName: "", title: "Type an expression", subtitle: "e.g.  = 2+2 · sqrt(16) · pi*3", run: () => {} }];
        const r = Calc.tryEval(expr);
        if (!r.ok)
            return [{ key: "calc:err", iconName: "", title: "—", subtitle: "Invalid expression", run: () => {} }];
        const val = formatNum(r.value);
        return [{ key: "calc:val:" + val, iconName: "", title: val, subtitle: `= ${expr}  ·  Press Enter to copy`, run: () => Clipboard.setText(val) }];
    }

    function clipItems() {
        const q = queryBody.trim().toLowerCase();
        let list = Clipboard.entries;
        if (q !== "")
            list = list.filter(e => e.preview.toLowerCase().indexOf(q) >= 0);
        return list.map(e => ({
            key: "clip:" + e.id, iconName: "", title: e.preview, subtitle: "", run: () => Clipboard.copy(e)
        }));
    }

    function formatNum(v) {
        if (Number.isInteger(v)) return String(v);
        return String(parseFloat(v.toFixed(8)));
    }

    function close() { GlobalState.launcherOpen = false; }
    function activate() {
        const it = items[index];
        if (!it) return;
        it.run();
        close();
    }

    onModeChanged: if (mode === "clip") Clipboard.refresh()
    onItemsChanged: {
        if (!active) return;
        index = 0;
        syncResults();
    }

    ListModel { id: resultModel }
    function itKey(it) { return it.key ?? ((it.title ?? "") + " " + (it.subtitle ?? "")); }
    function syncResults() {
        const items = root.items;
        const lm = resultModel;
        if (!root.animateTransitions || lm.count === 0) {
            lm.clear();
            for (let i = 0; i < items.length; i++) {
                const it = items[i];
                lm.append({ key: root.itKey(it), iconName: it.iconName ?? "", title: it.title ?? "", subtitle: it.subtitle ?? "" });
            }
            return;
        }
        const wanted = new Set(items.map(it => root.itKey(it)));
        for (let i = lm.count - 1; i >= 0; i--) {
            if (!wanted.has(lm.get(i).key)) lm.remove(i);
        }
        for (let i = 0; i < items.length; i++) {
            const it = items[i];
            const k = root.itKey(it);
            let cur = -1;
            for (let j = i; j < lm.count; j++) { if (lm.get(j).key === k) { cur = j; break; } }
            if (cur === -1) lm.insert(i, { key: k, iconName: it.iconName ?? "", title: it.title ?? "", subtitle: it.subtitle ?? "" });
            else if (cur !== i) lm.move(cur, i, 1);
        }
    }

    Connections {
        target: root.Window.window
        function onActiveChanged() {
            if (root.active && target && target.active)
                field.forceActiveFocus();
        }
    }

    onActiveChanged: {
        if (active) {
            animateTransitions = false;
            field.text = "";
            index = 0;
            syncResults();
            field.forceActiveFocus();
            Qt.callLater(() => {
                if (root.active) {
                    field.forceActiveFocus();
                    animateTransitions = true;
                }
            });
        } else {
            animateTransitions = false;
            field.focus = false;
        }
    }

    Column {
        id: column
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 12

        // 1. M3X 48px Stadium Search Pill
        Rectangle {
            id: searchBar
            width: parent.width
            height: 48
            radius: 24
            color: Theme.m3SurfaceContainerHigh
            border.width: field.activeFocus ? 2 : 1
            border.color: field.activeFocus
                ? Theme.m3PrimaryTone
                : Theme.alpha(Theme.m3OutlineVariant, 0.38)

            Behavior on border.color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

            Text {
                id: leadGlyph
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                text: root.modeGlyph
                color: (field.activeFocus || root.mode !== "apps")
                    ? Theme.m3PrimaryTone
                    : Theme.m3OnSurfaceVariant
                font.family: Theme.m3FontIcon
                font.pixelSize: 20
                font.variableAxes: ({
                    "FILL": root.mode !== "apps" ? 1 : 0,
                    "wght": 500,
                    "GRAD": 0,
                    "opsz": 20
                })
            }

            TextInput {
                id: field
                anchors.left: leadGlyph.right
                anchors.leftMargin: 12
                anchors.right: chip.visible ? chip.left : (clearBtn.visible ? clearBtn.left : parent.right)
                anchors.rightMargin: (chip.visible || clearBtn.visible) ? 10 : 16
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                color: Theme.m3OnSurface
                selectionColor: Theme.alpha(Theme.m3PrimaryTone, 0.35)
                font.family: Theme.m3FontSans
                font.pixelSize: 15
                font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })

                onAccepted: root.activate()
                Keys.onUpPressed: root.index = Math.max(0, root.index - 1)
                Keys.onDownPressed: root.index = Math.min(root.items.length - 1, root.index + 1)
                Keys.onEscapePressed: root.close()

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: field.text.length === 0
                    color: Theme.m3OnSurfaceVariant
                    text: "Search apps, = calc, : clipboard"
                    font.family: Theme.m3FontSans
                    font.pixelSize: 14
                    font.variableAxes: ({ "wght": 400, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                }
            }

            // Clear button when query is non-empty in Apps mode
            Rectangle {
                id: clearBtn
                visible: field.text.length > 0 && root.mode === "apps"
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                width: 28
                height: 28
                radius: 14
                color: clearHover.hovered ? Theme.alpha(Theme.m3OnSurface, Theme.m3StateHover) : "transparent"
                HoverHandler { id: clearHover; cursorShape: Qt.PointingHandCursor }
                Text {
                    anchors.centerIn: parent
                    text: "close"
                    color: Theme.m3OnSurfaceVariant
                    font.family: Theme.m3FontIcon
                    font.pixelSize: 16
                    font.variableAxes: ({ "FILL": 0, "wght": 500, "GRAD": 0, "opsz": 20 })
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { field.text = ""; field.forceActiveFocus(); }
                }
            }

            // Tonal mode capsule outside Apps mode
            Rectangle {
                id: chip
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                visible: root.mode !== "apps"
                width: chipLabel.implicitWidth + 20
                height: 28
                radius: 14
                color: Theme.m3SecondaryContainer

                Text {
                    id: chipLabel
                    anchors.centerIn: parent
                    text: root.modeLabel
                    color: Theme.m3OnSecondaryContainer
                    font.family: Theme.m3FontSans
                    font.pixelSize: 11
                    font.variableAxes: ({ "wght": 600, "GRAD": Theme.m3OpticalGrad, "ROND": 100 })
                }
            }
        }

        // 2. Expressive Connected Result List
        Column {
            id: resultsGroup
            width: parent.width
            spacing: 0

            opacity: root.active ? 1 : 0
            Behavior on opacity {
                SequentialAnimation {
                    PauseAnimation { duration: root.active ? Theme.dur(Theme.stagger) : 0 }
                    NumberAnimation {
                        duration: Theme.dur(Theme.m3FastEffectsMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3FastEffectsBezier
                    }
                }
            }

            ListView {
                id: list
                width: parent.width
                height: resultModel.count > 0
                    ? Math.min(resultModel.count * root.rowH + Math.max(0, resultModel.count - 1) * root.rowGap, root.listCap)
                    : 0
                visible: resultModel.count > 0
                clip: true
                spacing: root.rowGap
                model: resultModel
                currentIndex: root.index
                boundsBehavior: Flickable.StopAtBounds
                interactive: contentHeight > height
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

                add: Transition {
                    enabled: root.animateTransitions
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.dur(Theme.m3FastEffectsMs) }
                }
                remove: Transition {
                    enabled: root.animateTransitions
                    NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.dur(Theme.m3FastEffectsMs) }
                }
                displaced: Transition {
                    enabled: root.animateTransitions
                    NumberAnimation {
                        properties: "x,y"
                        duration: Theme.dur(Theme.m3FastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3FastSpatialBezier
                    }
                }
                move: Transition {
                    enabled: root.animateTransitions
                    NumberAnimation {
                        properties: "x,y"
                        duration: Theme.dur(Theme.m3FastSpatialMs)
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.m3FastSpatialBezier
                    }
                }

                delegate: ListRow {
                    id: row
                    required property string key
                    required property string iconName
                    required property string title
                    required property string subtitle
                    required property int index

                    width: ListView.view.width
                    implicitHeight: root.rowH
                    height: root.rowH
                    connectedGroup: true
                    isFirst: index === 0
                    isLast: index === resultModel.count - 1
                    baseColor: Theme.m3SurfaceContainerLowest
                    selected: index === root.index
                    onClicked: { root.index = index; root.activate(); }
                    onEntered: root.index = index

                    // Quiet lookup (`true` returns "" instead of logging a warning when no icon exists)
                    readonly property string iconSrc: row.iconName !== ""
                        ? Quickshell.iconPath(row.iconName, true)
                        : ""

                    Rectangle {
                        id: badge
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: 36
                        height: 36
                        radius: row.selected ? 18 : 11
                        color: row.selected ? Theme.m3PrimaryContainer : Theme.m3SurfaceContainerHigh

                        Behavior on radius {
                            NumberAnimation {
                                duration: Theme.dur(Theme.m3FastSpatialMs)
                                easing.type: Easing.Bezier
                                easing.bezierCurve: Theme.m3FastSpatialBezier
                            }
                        }
                        Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                        IconImage {
                            id: ic
                            anchors.centerIn: parent
                            width: 22
                            height: 22
                            mipmap: true
                            source: row.iconSrc
                            visible: row.iconSrc !== "" && status === Image.Ready
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !ic.visible
                            text: root.mode === "calc" ? "calculate"
                                : root.mode === "clip" ? "content_paste"
                                : "apps"
                            color: row.selected ? Theme.m3OnPrimaryContainer : Theme.m3PrimaryTone
                            font.family: Theme.m3FontIcon
                            font.pixelSize: 18
                            font.variableAxes: ({
                                "FILL": row.selected ? 1 : 0,
                                "wght": 500,
                                "GRAD": 0,
                                "opsz": 20
                            })
                        }
                    }

                    Column {
                        anchors.left: badge.right
                        anchors.leftMargin: 12
                        anchors.right: enterHint.visible ? enterHint.left : parent.right
                        anchors.rightMargin: enterHint.visible ? 10 : 4
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: row.title
                            color: row.selected ? Theme.m3OnSecondaryContainer : Theme.m3OnSurface
                            font.family: root.mode === "calc" && row.key.startsWith("calc:val:")
                                ? "Google Sans Code"
                                : Theme.m3FontSans
                            font.pixelSize: 14
                            font.variableAxes: root.mode === "calc" && row.key.startsWith("calc:val:")
                                ? ({})
                                : ({
                                    "wght": row.selected ? 600 : 500,
                                    "GRAD": Theme.m3OpticalGrad,
                                    "ROND": 100
                                })
                        }

                        Text {
                            width: parent.width
                            visible: row.subtitle !== ""
                            elide: Text.ElideRight
                            text: row.subtitle
                            color: row.selected
                                ? Theme.alpha(Theme.m3OnSecondaryContainer, 0.78)
                                : Theme.m3OnSurfaceVariant
                            font.family: Theme.m3FontSans
                            font.pixelSize: 11
                            font.variableAxes: ({ "wght": 400, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                        }
                    }

                    Text {
                        id: enterHint
                        visible: row.selected
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: "keyboard_return"
                        color: Theme.m3OnSecondaryContainer
                        opacity: 0.75
                        font.family: Theme.m3FontIcon
                        font.pixelSize: 17
                        font.variableAxes: ({ "FILL": 0, "wght": 600, "GRAD": 0, "opsz": 20 })
                    }
                }
            }

            Rectangle {
                visible: root.active && resultModel.count === 0
                width: parent.width
                height: 48
                radius: 20
                color: Theme.m3SurfaceContainerLow

                Text {
                    anchors.centerIn: parent
                    text: root.mode === "clip" ? "Clipboard is empty" : "No matching applications"
                    color: Theme.m3OnSurfaceVariant
                    font.family: Theme.m3FontSans
                    font.pixelSize: 13
                    font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                }
            }
        }
    }
}
