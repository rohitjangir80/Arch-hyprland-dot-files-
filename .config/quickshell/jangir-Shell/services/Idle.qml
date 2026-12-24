pragma Singleton
import qs.modules.common
import QtQuick
import Quickshell.Io
import Quickshell
import Quickshell.Wayland


Singleton {
    id: root

    readonly property bool inhibit: Persistent.ready && Persistent.states.idle.inhibit

    function toggleInhibit(active = null) {
        Persistent.states.idle.inhibit = active === null ? !root.inhibit : active;
    }

    // Closing stdin releases the logind idle lock even when the shell exits.
    Process {
        command: ["systemd-inhibit", "--what=idle", "--mode=block",
                  "--who=QuickShell", "--why=Keep system awake", "cat"]
        stdinEnabled: true
        running: root.inhibit
    }


    IdleInhibitor {
        enabled: root.inhibit
        window: PanelWindow {
            visible: root.inhibit
            implicitWidth: 1
            implicitHeight: 1
            exclusiveZone: 0
            color: "transparent"
            // Just in case...
            anchors {
                right: true
                bottom: true
            }
            // Make it not interactable
            mask: Region {
                item: null
            }
        }
    }
}
