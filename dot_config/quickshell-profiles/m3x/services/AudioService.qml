pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import "../config"

Singleton {
    id: root

    function asArray(m) {
        if (!m) return [];
        if (Array.isArray(m)) return m;
        if (m.values !== undefined) return Array.from(m.values);
        return [];
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: (sink && sink.audio) ? sink.audio.volume : 0
    readonly property int volumePct: Math.round(volume * 100)
    readonly property bool muted: (sink && sink.audio) ? sink.audio.muted : false
    readonly property bool ready: sink !== null && sink.audio !== null

    readonly property var source: Pipewire.defaultAudioSource
    readonly property real sourceVolume: (source && source.audio) ? source.audio.volume : 0
    readonly property bool sourceMuted: (source && source.audio) ? source.audio.muted : false

    readonly property var sinks: asArray(Pipewire.nodes).filter(n => n && n.audio && n.isSink && !n.isStream)
    readonly property var sources: asArray(Pipewire.nodes).filter(n => n && n.audio && !n.isSink && !n.isStream)

    readonly property string iconName: {
        if (muted || volume <= 0.005) return "volume_off";
        if (volume < 0.45) return "volume_down";
        return "volume_up";
    }

    function nodeLabel(n) {
        if (!n) return "Audio Output";
        return n.description || n.nickname || n.name || "Audio Device";
    }

    readonly property string sinkLabel: nodeLabel(sink)

    property bool _primed: false
    property real _lastVol: -1
    property bool _lastMuted: false

    Timer {
        interval: 600
        running: true
        repeat: false
        onTriggered: {
            root._lastVol = root.volume;
            root._lastMuted = root.muted;
            root._primed = true;
        }
    }

    onVolumeChanged: {
        if (!_primed) return;
        if (Math.abs(volume - _lastVol) >= 0.008) {
            _lastVol = volume;
            if (!ShellState.quickSettingsOpen) {
                ShellState.showLevelOsd(iconName, "Volume", muted ? 0 : Math.min(1, volume), muted, Hyprland.focusedMonitor?.name ?? "");
            }
        }
    }

    onMutedChanged: {
        if (!_primed) return;
        if (muted !== _lastMuted) {
            _lastMuted = muted;
            if (!ShellState.quickSettingsOpen) {
                ShellState.showLevelOsd(iconName, muted ? "Muted" : "Volume", muted ? 0 : Math.min(1, volume), muted, Hyprland.focusedMonitor?.name ?? "");
            }
        }
    }

    function setVolume(v) {
        const clamped = Math.max(0, Math.min(1.0, v));
        if (sink && sink.audio) {
            sink.audio.volume = clamped;
            if (clamped > 0 && sink.audio.muted) sink.audio.muted = false;
        }
    }

    function stepVolume(deltaPct) {
        setVolume(volume + deltaPct / 100.0);
        ShellState.showLevelOsd(iconName, muted ? "Muted" : "Volume", muted ? 0 : Math.min(1, volume), muted, Hyprland.focusedMonitor?.name ?? "");
    }

    function toggleMute() {
        if (sink && sink.audio) {
            sink.audio.muted = !sink.audio.muted;
            ShellState.showLevelOsd(iconName, sink.audio.muted ? "Muted" : "Volume", sink.audio.muted ? 0 : Math.min(1, volume), sink.audio.muted, Hyprland.focusedMonitor?.name ?? "");
        }
    }

    function setSink(n) {
        if (n) Pipewire.preferredDefaultAudioSink = n;
    }

    PwObjectTracker {
        objects: {
            const o = [];
            if (root.sink) o.push(root.sink);
            if (root.source) o.push(root.source);
            for (const s of root.sinks) if (o.indexOf(s) < 0) o.push(s);
            return o;
        }
    }
}
