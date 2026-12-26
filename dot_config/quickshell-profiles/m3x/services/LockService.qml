pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import "../theme"

// Fail-closed PAM authentication singleton.
// IMPORTANT: PAM config MUST stay "su" on tempest (never "login", which fails open with nullok).
Singleton {
    id: root

    property bool locked: false
    property bool unlocking: false
    property bool authenticating: false
    property string errorMsg: ""
    readonly property bool prompting: pam.responseRequired

    onLockedChanged: {
        lockedHintProc.command = [
            "busctl", "call",
            "org.freedesktop.login1",
            "/org/freedesktop/login1/session/auto",
            "org.freedesktop.login1.Session",
            "SetLockedHint", "b", locked ? "true" : "false"
        ];
        lockedHintProc.running = true;
    }
    Process { id: lockedHintProc }

    function lock() {
        if (locked) return;
        errorMsg = "";
        authenticating = false;
        unlocking = false;
        locked = true;
        pam.start();
    }

    function submit(pw) {
        if (!pam.responseRequired || authenticating || pw.length === 0) return;
        errorMsg = "";
        authenticating = true;
        pam.respond(pw);
    }

    PamContext {
        id: pam
        config: "su"

        onCompleted: result => {
            root.authenticating = false;
            if (result === PamResult.Success) {
                root.unlocking = true;
                unlockTimer.restart();
            } else {
                root.errorMsg = result === PamResult.MaxTries ? "Too many attempts"
                              : result === PamResult.Error ? "Authentication error"
                              : "Incorrect password";
                pam.start();
            }
        }
        onError: root.errorMsg = "Authentication error"
    }

    Timer {
        id: unlockTimer
        interval: M3Theme.dur(M3Theme.defaultSpatialMs)
        repeat: false
        onTriggered: {
            root.locked = false;
            root.unlocking = false;
        }
    }
}
