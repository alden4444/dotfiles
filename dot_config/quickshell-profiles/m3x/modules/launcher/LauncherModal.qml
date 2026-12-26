import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import "../../config"
import "../../theme"
import "../../services"
import "../../components"
import "Calculator.js" as Calc

// Pixel 9 / Googlebook OS Material 3 Expressive Launcher & Wallpaper Studio:
// - Clean stadium search pill (56px, surfaceContainerHighest)
// - Expressive grouped rounded result list (24px outer group corners, 6px connected inner corners,
//   morphing to a 26px stadium pill in secondaryContainer on the selected item!)
// - Fast keyboard navigation (Up/Down, Tab/Backtab, Ctrl+J/K/N/P, PageUp/Down, Enter, Esc)
// - Prefix modes: apps (default), `= expr` (Calculator), `: query` (Clipboard), `/w ` (M3X Wallpaper Studio)
PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    readonly property string screenName: modelData ? modelData.name : ""
    readonly property string focusedMonName: Hyprland.focusedMonitor?.name ?? ""
    readonly property bool isTargetScreen: {
        if (ShellState.activeScreenName !== "")
            return ShellState.activeScreenName === screenName;
        if (focusedMonName !== "")
            return focusedMonName === screenName;
        return Quickshell.screens.length === 0 || Quickshell.screens[0] === modelData;
    }
    readonly property bool open: ShellState.launcherOpen && isTargetScreen

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:launcher"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    visible: open || sheet.opacity > 0.01

    property int selectedIndex: 0

    readonly property string mode: {
        const t = searchInput.text;
        if (t.startsWith("/w")) return "wallpapers";
        if (t.startsWith("=")) return "calc";
        if (t.startsWith(":")) return "clip";
        return "apps";
    }

    readonly property string queryBody: {
        const t = searchInput.text;
        if (mode === "wallpapers") return t.slice(2).trim();
        if (mode === "calc" || mode === "clip") return t.slice(1).trim();
        return t.trim();
    }

    readonly property string modeIcon: mode === "wallpapers" ? "wallpaper"
                                     : mode === "calc" ? "calculate"
                                     : mode === "clip" ? "content_paste"
                                     : "search"

    readonly property var filteredWallpapers: {
        if (mode !== "wallpapers") return [];
        const q = queryBody.toLowerCase();
        if (q === "") return WallpaperService.wallpapers;
        return WallpaperService.wallpapers.filter(w => w.label.toLowerCase().indexOf(q) >= 0);
    }

    readonly property var listItems: {
        if (!open || mode === "wallpapers") return [];
        if (mode === "calc") {
            if (queryBody === "") {
                return [{
                    key: "calc:hint",
                    glyph: "calculate",
                    iconName: "",
                    title: "Type a mathematical expression",
                    subtitle: "Examples: = 1920 / 1.25 · = sqrt(144) + pi * 2",
                    action: () => {}
                }];
            }
            const r = Calc.tryEval(queryBody);
            if (!r.ok) {
                return [{
                    key: "calc:err",
                    glyph: "calculate",
                    iconName: "",
                    title: "…",
                    subtitle: `Expression incomplete (${queryBody})`,
                    action: () => {}
                }];
            }
            const formatted = Number.isInteger(r.value) ? String(r.value) : String(parseFloat(r.value.toFixed(8)));
            return [{
                key: "calc:ok",
                glyph: "content_copy",
                iconName: "",
                title: formatted,
                subtitle: `${queryBody}  ·  Press Enter to copy result`,
                action: () => ClipboardService.setText(formatted)
            }];
        }

        if (mode === "clip") {
            const q = queryBody.toLowerCase();
            const pool = q === ""
                ? ClipboardService.entries
                : ClipboardService.entries.filter(e => e.preview.toLowerCase().indexOf(q) >= 0);
            return pool.slice(0, 40).map(e => ({
                key: "clip:" + e.id,
                glyph: "content_paste",
                iconName: "",
                title: e.preview,
                subtitle: "Clipboard item · Press Enter to copy",
                action: () => ClipboardService.copy(e)
            }));
        }

        return AppsService.query(queryBody).slice(0, 50).map((e, idx) => ({
            key: "app:" + (e.id || (e.name + "#" + idx)),
            glyph: "apps",
            iconName: e.icon || "",
            title: e.name,
            subtitle: e.genericName || e.comment || "Application",
            pinKey: e.id || "",
            action: () => e.execute()
        }));
    }

    onOpenChanged: {
        if (open) {
            ClipboardService.refresh();
            WallpaperService.refresh();
            searchInput.text = ShellState.launcherSeed || "";
            selectedIndex = 0;
            focusDelay.restart();
        }
    }

    Connections {
        target: ShellState
        function onLauncherSeedChanged() {
            if (root.open && ShellState.launcherSeed !== "") {
                searchInput.text = ShellState.launcherSeed;
                searchInput.cursorPosition = searchInput.text.length;
                root.selectedIndex = 0;
            }
        }
    }

    Timer {
        id: focusDelay
        interval: 25
        repeat: false
        onTriggered: {
            if (root.open) {
                searchInput.forceActiveFocus();
                searchInput.cursorPosition = searchInput.text.length;
            }
        }
    }

    function moveSelection(delta) {
        const total = mode === "wallpapers" ? filteredWallpapers.length : listItems.length;
        if (total <= 0) {
            selectedIndex = 0;
            return;
        }
        selectedIndex = (selectedIndex + delta + total) % total;
        if (mode === "wallpapers") wpGrid.positionViewAtIndex(selectedIndex, GridView.Contain);
        else resultsList.positionViewAtIndex(selectedIndex, ListView.Contain);
    }

    function activateCurrent() {
        if (mode === "wallpapers") {
            const w = filteredWallpapers[selectedIndex];
            if (w) {
                SystemModesService.applyWallpaper(w.path);
                ShellState.closeAllPanels();
            }
            return;
        }
        const item = listItems[selectedIndex];
        if (!item) return;
        item.action();
        ShellState.closeAllPanels();
    }

    // Subtle M3 Scrim Backdrop
    Rectangle {
        anchors.fill: parent
        color: M3Theme.withAlpha(M3Theme.m3Scrim, root.open ? 0.34 : 0.0)
        Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.defaultEffectsMs) } }

        MouseArea {
            anchors.fill: parent
            enabled: root.open
            onClicked: ShellState.closeAllPanels()
        }
    }

    // Centered Floating M3 Expressive Modal Sheet
    M3ElevationCard {
        id: sheet
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 86
        width: 596
        height: sheetCol.implicitHeight + 32
        radius: M3Theme.cornerExtraLargeIncreased
        fill: M3Theme.m3SurfaceContainer
        shadowOffsetY: 12
        shadowSpread: 44

        opacity: root.open ? 1.0 : 0.0
        scale: root.open ? 1.0 : 0.94
        transformOrigin: Item.Top
        transform: Translate {
            y: root.open ? 0 : -14
            Behavior on y {
                NumberAnimation {
                    duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                    easing.type: Easing.Bezier
                    easing.bezierCurve: M3Theme.defaultSpatialBezier
                }
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastEffectsMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastEffectsBezier
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.defaultSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.defaultSpatialBezier
            }
        }
        Behavior on height {
            NumberAnimation {
                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                easing.type: Easing.Bezier
                easing.bezierCurve: M3Theme.fastSpatialBezier
            }
        }

        MouseArea {
            anchors.fill: parent
        }

        Column {
            id: sheetCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 16
            spacing: 12

            // ── 1. Clean M3X Stadium Search Pill (56px, surfaceContainerHighest) ──
            Rectangle {
                id: searchPill
                width: parent.width
                height: 56
                radius: 28
                color: M3Theme.m3SurfaceContainerHighest
                border.width: searchInput.activeFocus ? 2 : 0
                border.color: M3Theme.m3Primary

                Behavior on border.color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

                M3Icon {
                    id: leadIcon
                    anchors.left: parent.left
                    anchors.leftMargin: 18
                    anchors.verticalCenter: parent.verticalCenter
                    name: root.modeIcon
                    size: 22
                    filled: true
                    color: M3Theme.m3Primary
                }

                TextInput {
                    id: searchInput
                    anchors.left: leadIcon.right
                    anchors.leftMargin: 14
                    anchors.right: modeChips.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    height: 36
                    verticalAlignment: TextInput.AlignVCenter
                    color: M3Theme.m3OnSurface
                    selectionColor: M3Theme.m3SecondaryContainer
                    selectedTextColor: M3Theme.m3OnSecondaryContainer
                    font.family: M3Theme.fontSans
                    font.pixelSize: 16
                    clip: true

                    onTextChanged: root.selectedIndex = 0
                    onAccepted: root.activateCurrent()

                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Escape) {
                            if (searchInput.text !== "") searchInput.text = "";
                            else ShellState.closeAllPanels();
                            event.accepted = true;
                        } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab
                                   || ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_N || event.key === Qt.Key_J))) {
                            root.moveSelection(1);
                            event.accepted = true;
                        } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab
                                   || ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_P || event.key === Qt.Key_K))) {
                            root.moveSelection(-1);
                            event.accepted = true;
                        } else if (event.key === Qt.Key_PageDown) {
                            root.moveSelection(5);
                            event.accepted = true;
                        } else if (event.key === Qt.Key_PageUp) {
                            root.moveSelection(-5);
                            event.accepted = true;
                        }
                    }

                    M3Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: searchInput.text === ""
                        role: "bodyLarge"
                        text: "Search apps,  = math,  : clipboard,  /w wallpapers"
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                // Quick Mode Chips on Trailing Edge
                Row {
                    id: modeChips
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Repeater {
                        model: [
                            { id: "apps",       icon: "apps",          seed: "" },
                            { id: "clip",       icon: "content_paste", seed: ": " },
                            { id: "wallpapers", icon: "wallpaper",     seed: "/w " }
                        ]

                        delegate: M3IconButton {
                            required property var modelData
                            size: 36
                            iconSize: 18
                            icon: modelData.icon
                            variant: "tonal"
                            active: root.mode === modelData.id
                            onClicked: {
                                searchInput.text = modelData.seed;
                                searchInput.forceActiveFocus();
                                searchInput.cursorPosition = searchInput.text.length;
                            }
                        }
                    }
                }
            }

            // ── 2A. Expressive Grouped Rounded Result List (Apps / Calc / Clipboard) ──
            ListView {
                id: resultsList
                visible: root.mode !== "wallpapers" && root.listItems.length > 0
                width: parent.width
                height: Math.min(contentHeight, 396)
                clip: true
                spacing: 3
                model: root.listItems
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: rowCard
                    required property var modelData
                    required property int index

                    readonly property bool selected: index === root.selectedIndex
                    readonly property bool isFirst: index === 0
                    readonly property bool isLast: index === root.listItems.length - 1
                    readonly property bool pressed: rowMouse.pressed

                    width: resultsList.width
                    height: 54
                    color: selected ? M3Theme.m3SecondaryContainer : M3Theme.m3SurfaceContainerLow

                    // Expressive M3X Grouped List Morphing:
                    // - Group start/end get 22px outer corners & 6px connected inner corners
                    // - Active selected row morphs into a full 27px stadium pill!
                    topLeftRadius: pressed ? 12 : (selected ? 27 : (isFirst ? 22 : 6))
                    topRightRadius: pressed ? 12 : (selected ? 27 : (isFirst ? 22 : 6))
                    bottomLeftRadius: pressed ? 12 : (selected ? 27 : (isLast ? 22 : 6))
                    bottomRightRadius: pressed ? 12 : (selected ? 27 : (isLast ? 22 : 6))

                    Behavior on topLeftRadius { NumberAnimation { duration: M3Theme.dur(M3Theme.fastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: M3Theme.fastSpatialBezier } }
                    Behavior on topRightRadius { NumberAnimation { duration: M3Theme.dur(M3Theme.fastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: M3Theme.fastSpatialBezier } }
                    Behavior on bottomLeftRadius { NumberAnimation { duration: M3Theme.dur(M3Theme.fastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: M3Theme.fastSpatialBezier } }
                    Behavior on bottomRightRadius { NumberAnimation { duration: M3Theme.dur(M3Theme.fastSpatialMs); easing.type: Easing.Bezier; easing.bezierCurve: M3Theme.fastSpatialBezier } }
                    Behavior on color { ColorAnimation { duration: M3Theme.dur(M3Theme.fastEffectsMs) } }

                    HoverHandler {
                        id: rowHover
                        cursorShape: Qt.PointingHandCursor
                        onHoveredChanged: if (hovered) root.selectedIndex = rowCard.index
                    }

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 16
                        spacing: 14

                        // App Icon or Mode Glyph Badge
                        Item {
                            width: 36
                            height: 36
                            anchors.verticalCenter: parent.verticalCenter

                            readonly property string resolvedIcon: (rowCard.modelData.iconName || "") !== ""
                                ? Quickshell.iconPath(rowCard.modelData.iconName, true)
                                : ""

                            IconImage {
                                visible: parent.resolvedIcon !== ""
                                anchors.centerIn: parent
                                width: 32
                                height: 32
                                mipmap: true
                                source: parent.resolvedIcon
                            }

                            Rectangle {
                                visible: parent.resolvedIcon === ""
                                anchors.fill: parent
                                radius: rowCard.selected ? 12 : 18
                                color: rowCard.selected ? M3Theme.m3Primary : M3Theme.m3SurfaceContainerHighest

                                M3Icon {
                                    anchors.centerIn: parent
                                    name: rowCard.modelData.glyph || "apps"
                                    size: 18
                                    filled: rowCard.selected
                                    color: rowCard.selected ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                }
                            }
                        }

                        // Title + Subtitle
                        Column {
                            width: Math.max(0, parent.width - 96)
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1

                            M3Text {
                                width: parent.width
                                role: "bodyLarge"
                                emphasized: rowCard.selected
                                text: rowCard.modelData.title || ""
                                color: rowCard.selected ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                                elide: Text.ElideRight
                            }

                            M3Text {
                                visible: (rowCard.modelData.subtitle || "") !== ""
                                width: parent.width
                                role: "bodySmall"
                                text: rowCard.modelData.subtitle || ""
                                color: rowCard.selected
                                    ? M3Theme.withAlpha(M3Theme.m3OnSecondaryContainer, 0.78)
                                    : M3Theme.m3OnSurfaceVariant
                                elide: Text.ElideRight
                            }
                        }

                        // Trailing Return Badge on Selected Row
                        Rectangle {
                            visible: rowCard.selected
                            width: 28
                            height: 28
                            radius: 10
                            anchors.verticalCenter: parent.verticalCenter
                            color: M3Theme.m3Primary

                            M3Icon {
                                anchors.centerIn: parent
                                name: "keyboard_return"
                                size: 16
                                color: M3Theme.m3OnPrimary
                            }
                        }
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => {
                            root.selectedIndex = rowCard.index;
                            if (mouse.button === Qt.RightButton && rowCard.modelData.pinKey) {
                                AppsService.togglePin(rowCard.modelData.pinKey);
                            } else {
                                root.activateCurrent();
                            }
                        }
                    }
                }
            }

            // Empty search state
            Item {
                visible: root.mode !== "wallpapers" && root.listItems.length === 0
                width: parent.width
                height: 76

                M3Text {
                    anchors.centerIn: parent
                    role: "bodyMedium"
                    text: "No matching items"
                    color: M3Theme.m3OnSurfaceVariant
                }
            }

            // ── 2B. Inline M3X Wallpaper Studio Grid (`/w `) ──
            GridView {
                id: wpGrid
                visible: root.mode === "wallpapers"
                width: parent.width
                height: 368
                clip: true
                cellWidth: Math.floor(width / 3)
                cellHeight: 118
                model: root.filteredWallpapers
                boundsBehavior: Flickable.StopAtBounds

                delegate: Item {
                    id: wpCell
                    required property var modelData
                    required property int index

                    readonly property bool isCurrent: modelData.path === ShellConfig.wallpaper
                    readonly property bool isSelected: index === root.selectedIndex

                    width: wpGrid.cellWidth
                    height: wpGrid.cellHeight

                    HoverHandler {
                        id: wpHover
                        cursorShape: Qt.PointingHandCursor
                        onHoveredChanged: if (hovered) root.selectedIndex = wpCell.index
                    }

                    ClippingRectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        radius: wpCell.isCurrent || wpCell.isSelected ? 22 : 14
                        color: M3Theme.m3SurfaceContainerLow
                        border.width: (wpCell.isCurrent || wpCell.isSelected) ? 2 : 1
                        border.color: wpCell.isCurrent
                            ? M3Theme.m3Primary
                            : (wpCell.isSelected ? M3Theme.m3Secondary : M3Theme.floatingEdge)

                        Behavior on radius {
                            NumberAnimation {
                                duration: M3Theme.dur(M3Theme.fastSpatialMs)
                                easing.type: Easing.Bezier
                                easing.bezierCurve: M3Theme.fastSpatialBezier
                            }
                        }

                        Image {
                            anchors.fill: parent
                            source: wpCell.modelData.url
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize.width: 320
                            sourceSize.height: 200
                        }

                        // Active Wallpaper Checkmark Pill
                        Rectangle {
                            visible: wpCell.isCurrent
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.margins: 8
                            width: 24
                            height: 24
                            radius: 12
                            color: M3Theme.m3Primary

                            M3Icon {
                                anchors.centerIn: parent
                                name: "check"
                                size: 15
                                filled: true
                                weight: 700
                                color: M3Theme.m3OnPrimary
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.selectedIndex = wpCell.index;
                            root.activateCurrent();
                        }
                    }
                }
            }
        }
    }
}
