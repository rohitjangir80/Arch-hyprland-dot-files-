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

import qs.modules.jangir.equalizer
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
            anchors { top: true; bottom: true; left: true; right: true }
            mask: Region { item: card }
            exclusionMode: ExclusionMode.Ignore
            exclusiveZone: 0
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
                id: card
                readonly property var prefs: Config.options.sidebar
                width: Math.min(win.width-16, root.advanced ? 838 : 550)
                height: Math.min(win.height-16, root.advanced ? 656 : 510)
                readonly property real spanX: Math.max(0, win.width-width-16)
                readonly property real spanY: Math.max(0, win.height-height-16)
                property real dragX: 0
                property real dragY: 0
                x: Math.round(8 + Math.max(0, Math.min(spanX, grip.moving ? dragX : prefs.musicX < 0 ? 4 : prefs.musicX*spanX)))
                y: Math.round(8 + Math.max(0, Math.min(spanY, grip.moving ? dragY : prefs.musicY < 0 ? (Config.options.island.bottom ? 4 : 42) : prefs.musicY*spanY)))
                MouseArea {
                    id: grip
                    z: 10
                    anchors.top: parent.top
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width * 0.48
                    height: 24
                    hoverEnabled: true
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    property point grab
                    property bool moving: false
                    onCanceled: moving = false
                    onPressed: mouse => {
                        grab = Qt.point(mouse.x + x, mouse.y)
                    }
                    onPositionChanged: mouse => {
                        if (!pressed) return
                        const pt = mapToItem(win.contentItem, mouse.x, mouse.y)
                        card.dragX = pt.x - grab.x - 8
                        card.dragY = pt.y - grab.y - 8
                        moving = true
                    }
                    onReleased: {
                        if (!moving) return
                        if (card.spanX) card.prefs.musicX = Math.max(0, Math.min(1, card.dragX / card.spanX))
                        if (card.spanY) card.prefs.musicY = Math.max(0, Math.min(1, card.dragY / card.spanY))
                        moving = false
                    }
                    onDoubleClicked: {
                        card.prefs.musicX = -1
                        card.prefs.musicY = -1
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        height: 4; radius: 2
                        width: grip.containsMouse ? 76 : 50
                        color: root.advanced ? Appearance.colors.colPrimary : "#f4bdd8"
                        opacity: grip.containsMouse ? 1 : 0.52
                        Behavior on width { NumberAnimation { duration: 145; easing.type: Easing.OutCubic } }
                    }
                }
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
                        maskSource: Rectangle { width: card.width-4; height: card.height-4; radius: 18 }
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
                    scale: Math.min(1, (card.width-24)/width, (card.height-24)/height)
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
