pragma Singleton
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    function asArray(m) {
        if (!m) return [];
        if (Array.isArray(m)) return m;
        if (m.values !== undefined) return Array.from(m.values);
        return [];
    }

    readonly property var players: asArray(Mpris.players).filter(p => p && (!p.dbusName || p.dbusName.indexOf("playerctld") < 0))

    readonly property var player: {
        const isPreferred = p => /spotify|music|mpv|vlc/i.test((p.dbusName || "") + " " + (p.identity || ""));
        return players.find(p => p.isPlaying && isPreferred(p))
            ?? players.find(p => p.isPlaying)
            ?? players.find(isPreferred)
            ?? (players.length > 0 ? players[0] : null);
    }

    readonly property bool hasMedia: player !== null && ((player.trackTitle || "") !== "" || player.isPlaying)
    readonly property bool isPlaying: player ? player.isPlaying : false
    readonly property string title: player ? (player.trackTitle || "Not Playing") : ""
    readonly property string artist: player ? (player.trackArtist || player.identity || "") : ""
    readonly property string album: player ? (player.trackAlbum || "") : ""
    readonly property string artUrl: player ? (player.trackArtUrl || "") : ""
    readonly property string sourceName: player ? (player.identity || "Media") : "Media"

    readonly property real positionRatio: {
        if (!player || !player.length || player.length <= 0) return 0;
        return Math.max(0, Math.min(1, (player.position || 0) / player.length));
    }

    function togglePlay() { if (player && player.canTogglePlaying) player.togglePlaying(); }
    function next() { if (player && player.canGoNext) player.next(); }
    function previous() { if (player && player.canGoPrevious) player.previous(); }
}
