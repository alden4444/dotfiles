pragma Singleton
import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: root

    function asArray(m) {
        if (!m) return [];
        if (Array.isArray(m)) return m;
        if (m.values !== undefined) return Array.from(m.values);
        return [];
    }

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter ? adapter.enabled : false
    readonly property var connectedDevices: asArray(Bluetooth.devices).filter(d => d && d.connected)
    readonly property bool hasConnection: connectedDevices.length > 0

    readonly property string sublabel: {
        if (!available) return "Unavailable";
        if (!enabled) return "Off";
        if (connectedDevices.length === 0) return "On";
        if (connectedDevices.length === 1) {
            const d = connectedDevices[0];
            return d.deviceName || d.name || "Connected";
        }
        return `${connectedDevices.length} connected`;
    }

    readonly property var pairedDevices: asArray(Bluetooth.devices)
        .filter(d => d && d.paired)
        .slice()
        .sort((a, b) => (b.connected ? 1 : 0) - (a.connected ? 1 : 0))

    function toggle() {
        if (adapter) adapter.enabled = !adapter.enabled;
    }

    function toggleDevice(dev) {
        if (!dev) return;
        dev.connected = !dev.connected;
    }
}
