pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var entries: []

    function refresh() {
        if (!listProc.running) listProc.running = true;
    }

    Component.onCompleted: refresh()

    Process {
        id: listProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = [];
                for (const line of text.split("\n")) {
                    if (line.length === 0) continue;
                    const tab = line.indexOf("\t");
                    if (tab < 0) continue;
                    out.push({ id: line.slice(0, tab), preview: line.slice(tab + 1) });
                }
                root.entries = out;
            }
        }
    }

    function copy(entry) {
        if (!entry || !/^[0-9]+$/.test(String(entry.id))) return;
        decodeProc.command = ["sh", "-c", `cliphist decode ${entry.id} | wl-copy`];
        decodeProc.running = true;
    }
    Process { id: decodeProc }

    function setText(t) {
        setProc.command = ["wl-copy", "--", String(t)];
        setProc.running = true;
    }
    Process { id: setProc }
}
