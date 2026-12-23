import qs.services
import qs.modules.common
import QtQuick
import Quickshell.Wayland
import qs
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Preserve existing shortcuts and IPC clients without creating a second window.
Scope {
        IpcHandler {
            target: "sidebarRight"

            function toggle(): void {
                GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen;
            }

            function close(): void {
                GlobalStates.sidebarRightOpen = false;
            }

            function open(): void {
                GlobalStates.sidebarRightOpen = true;
            }
        }

        CompositorGlobalShortcut {
            name: "sidebarRightToggle"
            description: "Toggles island controls on press"

            onPressed: {
                GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen;
            }
        }
        CompositorGlobalShortcut {
            name: "sidebarRightOpen"
            description: "Opens island controls on press"

            onPressed: {
                GlobalStates.sidebarRightOpen = true;
            }
        }
        CompositorGlobalShortcut {
            name: "sidebarRightClose"
            description: "Closes island controls on press"

            onPressed: {
                GlobalStates.sidebarRightOpen = false;
            }
        }
}
