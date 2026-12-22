import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import QtQuick
import Quickshell.Io
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

import qs.modules.ii.equalizer
import Qt5Compat.GraphicalEffects

Scope {
    id: root
    property bool advanced: false
    Connections {
        target: GlobalStates
        function onSidebarLeftOpenChanged() {
            if (!GlobalStates.sidebarLeftOpen) root.advanced = false
        }
    }
    CompositorGlobalShortcut {
        name: "sidebarLeftToggleDetach"
        description: "Switch between player and advanced equalizer"
        onPressed: {
            root.advanced = !GlobalStates.sidebarLeftOpen || !root.advanced
            GlobalStates.sidebarLeftOpen = true
        }
    }
    IpcHandler {
        target: "equalizer"
        function toggle(): void { GlobalStates.sidebarLeftOpen = !GlobalStates.sidebarLeftOpen }
    }
    Loader {
        active: GlobalStates.sidebarLeftOpen && !GlobalStates.screenLocked
        sourceComponent: PanelWindow {
            id: win
            screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors { top: true; left: true }
            margins { top: Config.options.island.bottom ? 12 : 50; left: 12 }
            exclusionMode: ExclusionMode.Ignore
            exclusiveZone: 0
            implicitWidth: Math.min(screen.width-24, root.advanced ? 838 : 550)
            implicitHeight: Math.min(screen.height-74, root.advanced ? 656 : 510)
            color: "transparent"
            WlrLayershell.namespace: "quickshell:sidebarLeft"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
            Component.onCompleted: GlobalFocusGrab.addDismissable(win)
            Component.onDestruction: GlobalFocusGrab.removeDismissable(win)
            Connections {
                target: GlobalFocusGrab
                function onDismissed() { GlobalStates.sidebarLeftOpen = false }
            }
            Rectangle {
                anchors.fill: parent
                radius: 19
                color: root.advanced ? Appearance.colors.colLayer0 : "#f11a151e"
                border.color: "#56efb4d2"
                focus: true
                Keys.onEscapePressed: {
                    if (root.advanced) root.advanced = false
                    else GlobalStates.sidebarLeftOpen = false
                }
                Image {
                    id: backdrop
                    anchors.fill: parent
                    source: eq.player?.trackArtUrl ?? ""
                    sourceSize.width: 320
                    asynchronous: true
                    visible: false
                    fillMode: Image.PreserveAspectCrop
                }
                FastBlur {
                    anchors.fill: parent
                    anchors.margins: 2
                    source: backdrop
                    radius: 64
                    opacity: 0.14
                    layer.enabled: true
                    layer.effect: OpacityMask {
                        maskSource: Rectangle { width: win.width-4; height: win.height-4; radius: 18 }
                    }
                }
                EqualizerView {
                    id: eq
                    anchors.fill: parent
                    anchors.topMargin: 32
                    visible: root.advanced
                    player: MprisController.activePlayer
                    displayedArtFilePath: player?.trackArtUrl ?? ""
                    onCloseRequested: root.advanced = false
                }
                StyledText {
                    visible: root.advanced
                    x: 22; y: 10
                    text: "‹   Back to player"
                    color: Appearance.colors.colPrimary
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.advanced = false }
                }
                MusicDeck {
                    anchors.centerIn: parent
                    width: 506; height: 466
                    scale: Math.min(1, (win.width-24)/width, (win.height-24)/height)
                    visible: !root.advanced
                    eq: parent.eqController
                    onAdvanced: root.advanced = true
                }
                readonly property var eqController: eq
            }
        }
    }
    IpcHandler {
        target: "sidebarLeft"

        function toggle(): void {
            GlobalStates.sidebarLeftOpen = !GlobalStates.sidebarLeftOpen
        }

        function close(): void {
            GlobalStates.sidebarLeftOpen = false
        }

        function open(): void {
            GlobalStates.sidebarLeftOpen = true
        }
    }

    CompositorGlobalShortcut {
        name: "sidebarLeftToggle"
        description: "Toggles left sidebar on press"

        onPressed: {
            GlobalStates.sidebarLeftOpen = !GlobalStates.sidebarLeftOpen;
        }
    }

    CompositorGlobalShortcut {
        name: "sidebarLeftOpen"
        description: "Opens left sidebar on press"

        onPressed: {
            GlobalStates.sidebarLeftOpen = true;
        }
    }

    CompositorGlobalShortcut {
        name: "sidebarLeftClose"
        description: "Closes left sidebar on press"

        onPressed: {
            GlobalStates.sidebarLeftOpen = false;
        }
    }

}
