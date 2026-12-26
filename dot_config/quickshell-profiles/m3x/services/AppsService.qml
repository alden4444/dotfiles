pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../config"

Singleton {
    id: root

    function asArray(m) {
        if (!m) return [];
        if (Array.isArray(m)) return m;
        if (m.values !== undefined) return Array.from(m.values);
        return [];
    }

    readonly property var all: asArray(DesktopEntries.applications)
        .filter(e => e && !e.noDisplay && (e.name || "") !== "")
        .slice()
        .sort((a, b) => a.name.localeCompare(b.name))

    readonly property var toplevels: asArray(ToplevelManager.toplevels)
    readonly property var activeToplevel: toplevels.find(t => t && t.activated) ?? null

    readonly property string activeAppName: {
        const t = activeToplevel;
        if (!t) return "";
        const de = findByAppId(t.appId || "");
        if (de && de.name) return de.name;
        return t.appId || t.title || "";
    }

    function query(text) {
        const q = (text || "").trim().toLowerCase();
        if (q === "") return all;

        const scored = [];
        for (const e of all) {
            const name = (e.name || "").toLowerCase();
            const gen = (e.genericName || "").toLowerCase();
            const comment = (e.comment || "").toLowerCase();
            let kw = "";
            try { kw = Array.from(e.keywords || []).join(" ").toLowerCase(); } catch (err) {}

            let score = -1;
            if (name === q) score = 0;
            else if (name.startsWith(q)) score = 1;
            else if (name.indexOf(" " + q) >= 0) score = 2;
            else if (name.indexOf(q) >= 0) score = 3;
            else if (gen.indexOf(q) >= 0) score = 4;
            else if (kw.indexOf(q) >= 0) score = 5;
            else if (comment.indexOf(q) >= 0) score = 6;

            if (score >= 0) scored.push({ e: e, score: score });
        }
        scored.sort((a, b) => (a.score - b.score) || a.e.name.localeCompare(b.e.name));
        return scored.map(s => s.e);
    }

    function findByAppId(appId) {
        if (!appId) return null;
        const needle = appId.toLowerCase().replace(/\.desktop$/, "");
        for (const e of all) {
            const id = (e.id || "").toLowerCase().replace(/\.desktop$/, "");
            const ic = (e.icon || "").toLowerCase();
            const nm = (e.name || "").toLowerCase();
            if (id === needle || ic === needle || nm === needle || id.endsWith("." + needle))
                return e;
        }
        try {
            const h = DesktopEntries.heuristicLookup(appId);
            if (h) return h;
        } catch (err) {}
        return null;
    }

    function matchesEntry(toplevel, entry, key) {
        if (!toplevel) return false;
        const cls = (toplevel.appId || "").toLowerCase();
        if (!cls) return false;
        if (entry) {
            const eid = (entry.id || "").toLowerCase().replace(/\.desktop$/, "");
            const eic = (entry.icon || "").toLowerCase();
            const enm = (entry.name || "").toLowerCase();
            if (cls === eid || cls === eic || cls === enm || eid.endsWith("." + cls) || cls.indexOf(eid) >= 0)
                return true;
        }
        if (key) {
            const fk = key.toLowerCase().replace(/\.desktop$/, "");
            if (cls === fk || cls.indexOf(fk) >= 0) return true;
        }
        return false;
    }

    readonly property var dockItems: {
        const pinnedKeys = ShellConfig.pinnedApps || [];
        const out = [];
        const matchedToplevels = [];

        for (let i = 0; i < pinnedKeys.length; i++) {
            const key = pinnedKeys[i];
            const de = findByAppId(key);
            if (!de) continue;
            const wins = toplevels.filter(t => matchesEntry(t, de, key));
            for (const w of wins) matchedToplevels.push(w);
            out.push({
                key: key,
                name: de.name || key,
                iconName: de.icon || "application-x-executable",
                pinned: true,
                runningCount: wins.length,
                focused: wins.some(w => w.activated),
                entry: de,
                windows: wins
            });
        }

        // Group remaining unpinned running windows by appId
        const groups = {};
        const order = [];
        for (const t of toplevels) {
            if (!t || matchedToplevels.indexOf(t) >= 0) continue;
            const aid = t.appId || t.title || "window";
            if (!groups[aid]) {
                groups[aid] = [];
                order.push(aid);
            }
            groups[aid].push(t);
        }

        for (const aid of order) {
            const wins = groups[aid];
            const de = findByAppId(aid);
            out.push({
                key: de && de.id ? de.id : aid,
                name: (de && de.name) ? de.name : (wins[0].title || aid),
                iconName: (de && de.icon) ? de.icon : (aid || "application-x-executable"),
                pinned: false,
                runningCount: wins.length,
                focused: wins.some(w => w.activated),
                entry: de,
                windows: wins
            });
        }
        return out;
    }

    function activateDockItem(item) {
        if (!item) return;
        ShellState.closeAllPanels();
        if (item.windows && item.windows.length > 0) {
            const activeIdx = item.windows.findIndex(w => w.activated);
            if (activeIdx >= 0 && item.windows.length > 1) {
                item.windows[(activeIdx + 1) % item.windows.length].activate();
            } else {
                item.windows[0].activate();
            }
        } else if (item.entry) {
            item.entry.execute();
        }
    }

    function togglePin(key) {
        if (!key) return;
        const cur = (ShellConfig.pinnedApps || []).slice();
        const idx = cur.indexOf(key);
        if (idx >= 0) cur.splice(idx, 1);
        else cur.push(key);
        ShellConfig.pinnedApps = cur;
    }
}
