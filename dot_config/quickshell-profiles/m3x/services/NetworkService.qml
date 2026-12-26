pragma Singleton
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    function asArray(m) {
        if (!m) return [];
        if (Array.isArray(m)) return m;
        if (m.values !== undefined) return Array.from(m.values);
        return [];
    }

    readonly property var devices: asArray(Networking.devices)
    readonly property var activeDevice: devices.find(d => d && d.connected) ?? null
    readonly property bool connected: activeDevice !== null
    readonly property bool wifiEnabled: Networking.wifiEnabled

    readonly property bool isWifi: activeDevice ? activeDevice.type === DeviceType.Wifi : false
    readonly property bool isWired: activeDevice ? activeDevice.type === DeviceType.Wired : false

    readonly property var wifiDevice: devices.find(d => d && d.type === DeviceType.Wifi) ?? null
    readonly property var activeWifi: {
        if (!wifiDevice) return null;
        return asArray(wifiDevice.networks).find(n => n && n.connected) ?? null;
    }

    readonly property string ssid: activeWifi ? (activeWifi.name || "") : ""
    readonly property real signalStrength: activeWifi ? (activeWifi.signalStrength || 0) : 0

    readonly property string iconName: {
        if (isWired) return "lan";
        if (!wifiEnabled) return "wifi_off";
        if (!connected) return "signal_wifi_0_bar";
        if (signalStrength > 0.66) return "wifi";
        if (signalStrength > 0.33) return "network_wifi_2_bar";
        return "network_wifi_1_bar";
    }

    readonly property string sublabel: {
        if (isWired) return "Connected";
        if (!wifiEnabled) return "Off";
        if (ssid !== "") return ssid;
        return connected ? "Connected" : "Disconnected";
    }

    readonly property var wifiNetworks: wifiDevice
        ? asArray(wifiDevice.networks)
            .filter(n => n && (n.name || "") !== "")
            .slice()
            .sort((a, b) => ((b.connected ? 2 : 0) + (b.signalStrength || 0)) - ((a.connected ? 2 : 0) + (a.signalStrength || 0)))
        : []

    function toggleWifi() {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }

    function setScanning(on) {
        if (wifiDevice) wifiDevice.scannerEnabled = on;
    }

    function connectNetwork(net) {
        if (!net || !net.name) return;
        if (typeof net.connect === "function") {
            net.connect();
        } else {
            Quickshell.execDetached(["nmcli", "device", "wifi", "connect", String(net.name)]);
        }
    }
}
