pragma Singleton
import Quickshell
import Quickshell.Services.Polkit

Singleton {
    id: root

    readonly property var flow: agent.flow
    readonly property bool active: agent.isActive && agent.flow !== null
    readonly property bool registered: agent.isRegistered

    PolkitAgent {
        id: agent
    }
}
