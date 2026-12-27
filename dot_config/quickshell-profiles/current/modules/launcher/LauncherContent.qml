import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../../theme"
import "../../config"
import "../../services"
import "../../components"
import "Calculator.js" as Calc

// Material 3 Expressive Centre Launcher:
//   - Apps search (with automatic inline math evaluation for numeric expressions)
//   - "=" Calculator (Enter copies result)
//   - ":" or "cb " Clipboard history (with live decoded image thumbnails)
//   - ">" Quick desktop actions & shell runner (lock, sleep, glass toggle, reload, custom cmd)
//   - "@" Searchable emoji & symbols (Enter copies to clipboard)
Item {
    id: root

    property bool active: false
    implicitHeight: column.implicitHeight
    clip: true

    readonly property int rowH: Math.max(48, Config.launcherRowHeight)
    readonly property int rowGap: 3
    readonly property int listCap: rowH * Config.launcherMaxRows + rowGap * Math.max(0, Config.launcherMaxRows - 1)
    readonly property string thumbDir: `${Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"}/qs-clip-thumbs`

    // Track decoded clipboard image thumbnails by cliphist numeric id
    property var thumbMap: ({})
    property var thumbQueue: []

    readonly property string mode: {
        const t = field.text;
        if (t.startsWith("=")) return "calc";
        if (t.startsWith(":") || t.toLowerCase() === "cb" || t.toLowerCase().startsWith("cb ")) return "clip";
        if (t.startsWith(">")) return "cmd";
        if (t.startsWith("@")) return "emoji";
        return "apps";
    }
    readonly property string queryBody: {
        const t = field.text;
        if (mode === "apps") return t;
        if (mode === "clip" && !t.startsWith(":")) return t.slice(2).trim();
        return t.slice(1);
    }
    readonly property string modeLabel: mode === "calc" ? "Calculator"
                                      : mode === "clip" ? "Clipboard"
                                      : mode === "cmd" ? "Command"
                                      : mode === "emoji" ? "Emoji"
                                      : "Apps"
    readonly property string modeGlyph: mode === "calc" ? "calculate"
                                      : mode === "clip" ? "content_paste"
                                      : mode === "cmd" ? "terminal"
                                      : mode === "emoji" ? "mood"
                                      : "search"

    readonly property var quickCommands: [
        { id: "lock",        glyph: "lock",               title: "Lock Screen",           subtitle: "Lock session immediately",              run: () => GlobalState.requestLock() },
        { id: "sleep",       glyph: "bedtime",            title: "Sleep Displays",        subtitle: "Turn off monitors & RGB via sleep-guard", run: () => runShell("/home/alden/.local/bin/sleep-guard sleep") },
        { id: "glass",       glyph: "blur_on",            title: "Toggle M3X Glass",      subtitle: "Switch between M3X Glass and Matte M3X", run: () => runShell("python3 -c 'import json,pathlib; p=pathlib.Path.home()/\".config/quickshell/glass.json\"; d=json.loads(p.read_text()) if p.exists() else {\"enabled\":True}; d[\"enabled\"]=not d.get(\"enabled\",True); p.write_text(json.dumps(d,indent=4)+\"\\n\")'") },
        { id: "cc",          glyph: "tune",               title: "Quick Settings",        subtitle: "Open control centre",                   run: () => { GlobalState.launcherOpen = false; GlobalState.controlCenterOpen = true; } },
        { id: "settings",    glyph: "settings",           title: "Shell Settings",        subtitle: "Open Quickshell preferences",           run: () => { GlobalState.launcherOpen = false; GlobalState.settingsOpen = true; } },
        { id: "wallpaper",   glyph: "wallpaper",          title: "Wallpaper Picker",      subtitle: "Browse and switch wallpapers",          run: () => { GlobalState.launcherOpen = false; GlobalState.wallpaperPickerOpen = true; } },
        { id: "theme",       glyph: "palette",            title: "Theme Switcher",        subtitle: "Switch M3X palette",                    run: () => { GlobalState.launcherOpen = false; GlobalState.themeSwitcherOpen = true; } },
        { id: "calendar",    glyph: "calendar_month",     title: "Calendar",              subtitle: "Open monthly calendar",                 run: () => { GlobalState.launcherOpen = false; GlobalState.calendarOpen = true; } },
        { id: "nightlight",  glyph: "nightlight",         title: "Toggle Night Light",    subtitle: NightLight.enabled ? "Currently On" : "Currently Off", run: () => NightLight.toggle() },
        { id: "dnd",         glyph: "do_not_disturb_on",  title: "Toggle Do Not Disturb", subtitle: GlobalState.dnd ? "Currently On" : "Currently Off", run: () => { GlobalState.dnd = !GlobalState.dnd; } },
        { id: "hyprreload",  glyph: "refresh",            title: "Reload Hyprland",       subtitle: "hyprctl reload",                        run: () => runShell("hyprctl reload") },
        { id: "m3xapply",    glyph: "auto_awesome",       title: "Re-sync M3X Palette",   subtitle: "Run m3x-apply on current wallpaper",    run: () => runShell("/home/alden/.local/bin/m3x-apply") },
        { id: "clearclip",   glyph: "delete_sweep",       title: "Clear Clipboard History", subtitle: "cliphist wipe",                       run: () => { runShell("cliphist wipe && rm -rf " + root.thumbDir); root.thumbMap = ({}); Clipboard.refresh(); } },
        { id: "power",       glyph: "power_settings_new", title: "Power Menu",            subtitle: "Shutdown, reboot, or log out",          run: () => { GlobalState.launcherOpen = false; GlobalState.logoutOpen = true; } }
    ]

    readonly property var emojiCatalog: [
        { ch: "✓",  name: "check mark tick done yes" },
        { ch: "✕",  name: "cross cancel close no x" },
        { ch: "→",  name: "right arrow next to" },
        { ch: "←",  name: "left arrow back" },
        { ch: "↑",  name: "up arrow" },
        { ch: "↓",  name: "down arrow" },
        { ch: "—",  name: "em dash" },
        { ch: "·",  name: "middle dot bullet" },
        { ch: "£",  name: "pound sterling gbp currency" },
        { ch: "€",  name: "euro eur currency" },
        { ch: "°",  name: "degree temperature angle" },
        { ch: "±",  name: "plus minus approx" },
        { ch: "×",  name: "multiply times" },
        { ch: "÷",  name: "divide division" },
        { ch: "π",  name: "pi math" },
        { ch: "λ",  name: "lambda greek" },
        { ch: "👍", name: "thumbs up ok like approve" },
        { ch: "👎", name: "thumbs down dislike" },
        { ch: "🔥", name: "fire lit hot flame" },
        { ch: "😂", name: "laugh joy tears lol" },
        { ch: "😭", name: "cry sob sad laughing" },
        { ch: "💀", name: "skull dead Rip" },
        { ch: "🙏", name: "pray please thanks" },
        { ch: "👀", name: "eyes look watch" },
        { ch: "❤️", name: "red heart love" },
        { ch: "✨", name: "sparkles shine magic" },
        { ch: "🚀", name: "rocket launch ship" },
        { ch: "🎉", name: "party tada celebrate" },
        { ch: "🤔", name: "thinking hmm" },
        { ch: "😅", name: "sweat smile nervous" },
        { ch: "😎", name: "cool sunglasses" },
        { ch: "🫡", name: "salute yes sir" },
        { ch: "🤝", name: "handshake deal agree" },
        { ch: "⚡", name: "zap lightning fast bolt" },
        { ch: "🛠️", name: "tools wrench build fix" },
        { ch: "📌", name: "pin pushpin" },
        { ch: "📎", name: "paperclip attach" },
        { ch: "📁", name: "folder directory files" },
        { ch: "🔒", name: "lock secure private" },
        { ch: "🎵", name: "music note audio song" }
    ]

    Process { id: shellProc }
    function runShell(cmd) {
        if (!cmd || cmd.trim() === "") return;
        shellProc.command = ["sh", "-c", cmd];
        shellProc.running = true;
    }

    // Sequential thumbnail decoder for cliphist binary image rows
    Process {
        id: thumbProc
        property string currentId: ""
        property string currentPath: ""
        onExited: (code) => {
            if (code === 0 && currentId !== "") {
                const next = Object.assign({}, root.thumbMap);
                next[currentId] = "file://" + currentPath;
                root.thumbMap = next;
                root.syncResults();
            }
            currentId = "";
            root._pumpThumbQueue();
        }
    }

    function _queueThumb(id) {
        if (!/^[0-9]+$/.test(id)) return;
        if (thumbMap[id] || thumbProc.currentId === id) return;
        if (thumbQueue.indexOf(id) >= 0) return;
        thumbQueue = thumbQueue.concat([id]);
        _pumpThumbQueue();
    }

    function _pumpThumbQueue() {
        if (thumbProc.running || thumbQueue.length === 0) return;
        const id = thumbQueue[0];
        thumbQueue = thumbQueue.slice(1);
        if (thumbMap[id]) { _pumpThumbQueue(); return; }
        const outPath = `${root.thumbDir}/${id}.img`;
        thumbProc.currentId = id;
        thumbProc.currentPath = outPath;
        thumbProc.command = ["sh", "-c", `mkdir -p "${root.thumbDir}" && ([ -s "${outPath}" ] || cliphist decode ${id} > "${outPath}")`];
        thumbProc.running = true;
    }

    function isImageClip(preview) {
        return /^\[\[ binary data .*(png|jpg|jpeg|webp|bmp|gif)/i.test(preview || "");
    }

    readonly property var items: !active ? [] : buildItems()
    property int index: 0
    property bool animateTransitions: false

    function buildItems() {
        if (mode === "calc") return calcItems();
        if (mode === "clip") return clipItems();
        if (mode === "cmd") return cmdItems();
        if (mode === "emoji") return emojiItems();
        return appItems();
    }

    function appItems() {
        const out = [];
        const raw = queryBody.trim();
        // Automatic inline calculator when typing a numeric expression (contains an operator or parens)
        if (/^[0-9(.\-]/.test(raw) && /[+\-*/^%()]/.test(raw)) {
            const r = Calc.tryEval(raw);
            if (r.ok) {
                const val = formatNum(r.value);
                out.push({
                    key: "calc:val:" + val,
                    iconName: "",
                    glyph: "calculate",
                    thumbUrl: "",
                    emojiChar: "",
                    title: val,
                    subtitle: `= ${raw}  ·  Enter to copy`,
                    run: () => Clipboard.setText(val)
                });
            }
        }
        const apps = Apps.query(queryBody);
        for (let i = 0; i < apps.length; i++) {
            const e = apps[i];
            out.push({
                key: "app:" + (e.id || (e.name + "#" + i)),
                iconName: e.icon || "",
                glyph: "apps",
                thumbUrl: "",
                emojiChar: "",
                title: e.name,
                subtitle: e.genericName || e.comment || "",
                run: () => e.execute()
            });
        }
        return out;
    }

    function calcItems() {
        const expr = queryBody.trim();
        if (expr === "")
            return [{ key: "calc:empty", iconName: "", glyph: "calculate", thumbUrl: "", emojiChar: "", title: "Type an expression", subtitle: "e.g.  = 2+2 · sqrt(16) · pi*3", run: () => {} }];
        const r = Calc.tryEval(expr);
        if (!r.ok)
            return [{ key: "calc:err", iconName: "", glyph: "calculate", thumbUrl: "", emojiChar: "", title: "—", subtitle: "Invalid expression", run: () => {} }];
        const val = formatNum(r.value);
        return [{ key: "calc:val:" + val, iconName: "", glyph: "calculate", thumbUrl: "", emojiChar: "", title: val, subtitle: `= ${expr}  ·  Press Enter to copy`, run: () => Clipboard.setText(val) }];
    }

    function clipItems() {
        const q = queryBody.trim().toLowerCase();
        let list = Clipboard.entries;
        if (q !== "")
            list = list.filter(e => e.preview.toLowerCase().indexOf(q) >= 0);
        return list.slice(0, 40).map(e => {
            const isImg = isImageClip(e.preview);
            if (isImg) _queueThumb(String(e.id));
            return {
                key: "clip:" + e.id,
                iconName: "",
                glyph: isImg ? "image" : "content_paste",
                thumbUrl: isImg ? (thumbMap[String(e.id)] || "") : "",
                emojiChar: "",
                title: isImg ? e.preview.replace(/^\[\[\s*|\s*\]\]$/g, "") : e.preview,
                subtitle: isImg ? "Image · Press Enter to copy" : "",
                run: () => Clipboard.copy(e)
            };
        });
    }

    function cmdItems() {
        const q = queryBody.trim();
        const ql = q.toLowerCase();
        const out = [];
        for (let i = 0; i < quickCommands.length; i++) {
            const c = quickCommands[i];
            if (ql === "" || c.title.toLowerCase().indexOf(ql) >= 0 || c.subtitle.toLowerCase().indexOf(ql) >= 0 || c.id.indexOf(ql) >= 0) {
                out.push({
                    key: "cmd:" + c.id,
                    iconName: "",
                    glyph: c.glyph,
                    thumbUrl: "",
                    emojiChar: "",
                    title: c.title,
                    subtitle: c.subtitle,
                    run: c.run
                });
            }
        }
        if (q !== "") {
            out.push({
                key: "cmd:exec:" + q,
                iconName: "",
                glyph: "terminal",
                thumbUrl: "",
                emojiChar: "",
                title: `Run: ${q}`,
                subtitle: "Execute in background shell",
                run: () => runShell(q)
            });
        }
        return out;
    }

    function emojiItems() {
        const q = queryBody.trim().toLowerCase();
        const out = [];
        for (let i = 0; i < emojiCatalog.length; i++) {
            const e = emojiCatalog[i];
            if (q === "" || e.name.indexOf(q) >= 0 || e.ch === q) {
                out.push({
                    key: "emoji:" + i,
                    iconName: "",
                    glyph: "mood",
                    thumbUrl: "",
                    emojiChar: e.ch,
                    title: e.name.split(" ").slice(0, 2).join(" "),
                    subtitle: "Press Enter to copy  " + e.ch,
                    run: () => Clipboard.setText(e.ch)
                });
            }
        }
        return out;
    }

    function formatNum(v) {
        if (Number.isInteger(v)) return String(v);
        return String(parseFloat(v.toFixed(8)));
    }

    function close() { GlobalState.launcherOpen = false; }
    function activate() {
        const it = items[index];
        if (!it) return;
        const keepOpen = (it.key === "cmd:cc" || it.key === "cmd:settings" || it.key === "cmd:wallpaper" || it.key === "cmd:theme" || it.key === "cmd:calendar" || it.key === "cmd:power");
        it.run();
        if (!keepOpen) close();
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
                lm.append({
                    key: root.itKey(it),
                    iconName: it.iconName ?? "",
                    glyph: it.glyph ?? "apps",
                    thumbUrl: it.thumbUrl ?? "",
                    emojiChar: it.emojiChar ?? "",
                    title: it.title ?? "",
                    subtitle: it.subtitle ?? ""
                });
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
            const payload = {
                key: k,
                iconName: it.iconName ?? "",
                glyph: it.glyph ?? "apps",
                thumbUrl: it.thumbUrl ?? "",
                emojiChar: it.emojiChar ?? "",
                title: it.title ?? "",
                subtitle: it.subtitle ?? ""
            };
            if (cur === -1) lm.insert(i, payload);
            else {
                if (cur !== i) lm.move(cur, i, 1);
                if (lm.get(i).thumbUrl !== payload.thumbUrl) lm.setProperty(i, "thumbUrl", payload.thumbUrl);
            }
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
            border.width: field.activeFocus ? 2 : 0
            border.color: Theme.m3PrimaryTone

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
                    text: "Search apps  ·  = calc  ·  : clip  ·  > cmd  ·  @ emoji"
                    font.family: Theme.m3FontSans
                    font.pixelSize: 13
                    font.variableAxes: ({ "wght": 400, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                }
            }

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

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { field.text = ""; field.forceActiveFocus(); }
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
                    required property string glyph
                    required property string thumbUrl
                    required property string emojiChar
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

                    readonly property string iconSrc: row.iconName !== ""
                        ? Quickshell.iconPath(row.iconName, true)
                        : ""

                    Rectangle {
                        id: badge
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: 36
                        height: 36
                        radius: row.thumbUrl !== "" ? 10 : (row.selected ? 18 : 11)
                        color: row.selected ? Theme.m3PrimaryContainer : Theme.m3SurfaceContainerHigh

                        Behavior on radius {
                            NumberAnimation {
                                duration: Theme.dur(Theme.m3FastSpatialMs)
                                easing.type: Easing.Bezier
                                easing.bezierCurve: Theme.m3FastSpatialBezier
                            }
                        }
                        Behavior on color { ColorAnimation { duration: Theme.dur(Theme.m3FastEffectsMs) } }

                        // Clipboard decoded image thumbnail (rounded mask)
                        Image {
                            id: thumbImg
                            anchors.fill: parent
                            source: row.thumbUrl
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            sourceSize: Qt.size(72, 72)
                            visible: false
                            layer.enabled: row.thumbUrl !== ""
                        }
                        Rectangle {
                            id: thumbMask
                            anchors.fill: parent
                            radius: badge.radius
                            visible: false
                            layer.enabled: row.thumbUrl !== ""
                        }
                        MultiEffect {
                            anchors.fill: parent
                            source: thumbImg
                            maskEnabled: true
                            maskSource: thumbMask
                            maskThresholdMin: 0.5
                            maskSpreadAtMin: 1.0
                            visible: row.thumbUrl !== "" && thumbImg.status === Image.Ready
                        }

                        // Desktop App Icon
                        IconImage {
                            id: ic
                            anchors.centerIn: parent
                            width: 22
                            height: 22
                            mipmap: true
                            source: row.iconSrc
                            visible: row.thumbUrl === "" && row.emojiChar === "" && row.iconSrc !== "" && status === Image.Ready
                        }

                        // Emoji Character
                        Text {
                            anchors.centerIn: parent
                            visible: row.emojiChar !== ""
                            text: row.emojiChar
                            color: row.selected ? Theme.m3OnPrimaryContainer : Theme.m3OnSurface
                            font.pixelSize: 18
                        }

                        // Material Symbol fallback / mode glyph
                        Text {
                            anchors.centerIn: parent
                            visible: row.emojiChar === "" && !ic.visible && !(row.thumbUrl !== "" && thumbImg.status === Image.Ready)
                            text: row.glyph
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
                            font.family: (row.key.startsWith("calc:val:") || row.key.startsWith("cmd:exec:"))
                                ? "Google Sans Code"
                                : Theme.m3FontSans
                            font.pixelSize: 14
                            font.variableAxes: (row.key.startsWith("calc:val:") || row.key.startsWith("cmd:exec:"))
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
                    text: root.mode === "clip" ? "Clipboard is empty"
                        : root.mode === "emoji" ? "No matching emoji"
                        : root.mode === "cmd" ? "No matching commands"
                        : "No matching applications"
                    color: Theme.m3OnSurfaceVariant
                    font.family: Theme.m3FontSans
                    font.pixelSize: 13
                    font.variableAxes: ({ "wght": 500, "GRAD": Theme.m3OpticalGrad, "ROND": 0 })
                }
            }
        }
    }
}
