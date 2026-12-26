pragma Singleton
import Quickshell
import Quickshell.Services.UPower
import "../config"

Singleton {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool available: device ? device.isLaptopBattery : false
    readonly property int percentage: device ? Math.round(device.percentage * 100) : 0
    readonly property bool charging: device ? device.state === UPowerDeviceState.Charging : false
    readonly property bool discharging: device ? device.state === UPowerDeviceState.Discharging : false
    readonly property bool low: available && discharging && percentage <= ShellConfig.batteryLowThreshold
}
