pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "../config"

Singleton {
    id: root

    property var ddcBuses: ({})
    property bool _primed: false

    Timer {
        interval: 1500
        running: true
        repeat: false
        onTriggered: root._primed = true
    }

    function forName(n) {
        for (let i = 0; i < controllers.count; i++) {
            const o = controllers.objectAt(i);
            if (o && o.name === n) return o;
        }
        return null;
    }

    function forScreen(s) { return s ? forName(s.name) : null; }

    function focused() {
        const fm = Hyprland.focusedMonitor;
        return fm ? forName(fm.name) : (controllers.count > 0 ? controllers.objectAt(0) : null);
    }

    readonly property int focusedPct: {
        const c = focused();
        return (c && c.percentage >= 0) ? c.percentage : 75;
    }

    readonly property bool focusedReady: {
        const c = focused();
        return c !== null && (c.internal || c.ddcBus >= 0);
    }

    function setFocusedBrightness(pct, showOsd) {
        const c = focused();
        if (!c) return;
        c.setBrightness(pct);
        if (showOsd) {
            const ratio = Math.max(0, Math.min(100, pct)) / 100.0;
            ShellState.showLevelOsd(ratio > 0.5 ? "light_mode" : "brightness_medium", "Brightness", ratio, false, c.name);
        }
    }

    function stepFocused(delta) {
        const c = focused();
        if (!c) return;
        const base = c.percentage >= 0 ? c.percentage : 75;
        setFocusedBrightness(base + delta, true);
    }

    function refreshAll() {
        for (let i = 0; i < controllers.count; i++) {
            const o = controllers.objectAt(i);
            if (o) o.refresh();
        }
    }

    Component.onCompleted: ddcDetect.running = true

    Connections {
        target: Quickshell
        function onScreensChanged() { redetect.restart(); }
    }

    Timer {
        id: redetect
        interval: 1000
        onTriggered: { if (ddcDetect.running) restart(); else ddcDetect.running = true; }
    }

    Process {
        id: ddcDetect
        command: ["ddcutil", "detect", "--terse"]
        stdout: StdioCollector {
            onStreamFinished: {
                const map = {};
                for (const blk of text.split(/\n(?=\S)/)) {
                    if (!blk.startsWith("Display ")) continue;
                    const bus = blk.match(/i2c-(\d+)/);
                    const conn = blk.match(/card\d+-(\S+)/);
                    if (bus && conn) map[conn[1]] = parseInt(bus[1]);
                }
                root.ddcBuses = map;
                root.refreshAll();
            }
        }
    }

    Instantiator {
        id: controllers
        model: Quickshell.screens

        delegate: Item {
            id: mon
            required property var modelData

            readonly property string name: modelData ? modelData.name : ""
            readonly property bool internal: /^(eDP|LVDS|DSI)/i.test(name)
            readonly property int ddcBus: root.ddcBuses[name] ?? -1
            property int percentage: -1
            property int extPending: -1

            function refresh() {
                if (internal) intGet.running = true;
                else if (ddcBus >= 0) ddcGet.running = true;
            }

            function flushExt() {
                if (extPending < 0 || ddcSet.running) return;
                const v = extPending;
                extPending = -1;
                ddcSet.command = ["ddcutil", "--bus", String(mon.ddcBus), "setvcp", "10", String(v)];
                ddcSet.running = true;
            }

            function setBrightness(pct) {
                const p = Math.max(0, Math.min(100, Math.round(pct)));
                if (internal) {
                    percentage = p;
                    intSet.command = ["brightnessctl", "set", `${p}%`];
                    intSet.running = true;
                } else if (ddcBus >= 0) {
                    percentage = p;
                    extPending = p;
                    flushExt();
                }
            }

            Process {
                id: intGet
                command: ["brightnessctl", "-m"]
                stdout: StdioCollector {
                    onStreamFinished: {
                        const f = text.trim().split(",");
                        if (f.length >= 4) mon.percentage = parseInt(f[3]);
                    }
                }
            }
            Process { id: intSet }

            Process {
                id: ddcGet
                command: ["ddcutil", "--bus", String(mon.ddcBus), "--brief", "getvcp", "10"]
                stdout: StdioCollector {
                    onStreamFinished: {
                        const p = text.trim().split(/\s+/);
                        if (p.length >= 5 && p[2] === "C") {
                            const cur = parseInt(p[3]);
                            const max = parseInt(p[4]);
                            if (max > 0) mon.percentage = Math.round(cur / max * 100);
                        }
                    }
                }
            }
            Process {
                id: ddcSet
                onRunningChanged: if (!running) mon.flushExt()
            }

            Timer {
                interval: ShellConfig.brightnessPoll
                running: mon.internal
                repeat: true
                onTriggered: mon.refresh()
            }
        }
    }
}
