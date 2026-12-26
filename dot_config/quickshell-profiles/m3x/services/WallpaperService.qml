pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var wallpapers: []

    function refresh() {
        if (!scanProc.running) scanProc.running = true;
    }

    Component.onCompleted: refresh()

    Process {
        id: scanProc
        command: [
            "python3", "-c",
            "import glob, os\n" +
            "home = os.path.expanduser('~')\n" +
            "roots = [os.path.join(home, 'Pictures/wallpapers')] + sorted(glob.glob(os.path.join(home, '.config/colorschemes/*/wallpapers')))\n" +
            "exts = {'.jpg', '.jpeg', '.png', '.webp'}\n" +
            "seen = set()\n" +
            "out = []\n" +
            "for r in roots:\n" +
            "    if not os.path.isdir(r): continue\n" +
            "    for dirpath, _, files in os.walk(r):\n" +
            "        for fn in sorted(files):\n" +
            "            if os.path.splitext(fn)[1].lower() not in exts: continue\n" +
            "            full = os.path.join(dirpath, fn)\n" +
            "            real = os.path.realpath(full)\n" +
            "            if real in seen or not os.path.isfile(real): continue\n" +
            "            seen.add(real)\n" +
            "            label = os.path.splitext(fn)[0].replace('_', ' ').replace('-', ' ')\n" +
            "            out.append(f'{real}\\t{label}')\n" +
            "print('\\n'.join(out[:120]))\n"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const res = [];
                for (const line of text.trim().split("\n")) {
                    if (!line) continue;
                    const idx = line.indexOf("\t");
                    if (idx < 0) continue;
                    const p = line.slice(0, idx);
                    const lbl = line.slice(idx + 1);
                    res.push({ path: p, url: "file://" + p, label: lbl });
                }
                root.wallpapers = res;
            }
        }
    }
}
