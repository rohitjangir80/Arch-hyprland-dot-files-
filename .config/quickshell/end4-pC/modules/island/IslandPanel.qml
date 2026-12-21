import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets as Widgets
import qs.modules.ii.bar as Bar
import qs.modules.ii.sidebarRight as Controls
import "."

PanelWindow {
    id: panel
    readonly property var prefs: Config.options.island
    readonly property bool expanded: GlobalStates.sidebarRightOpen
    readonly property bool showingOsd: GlobalStates.osdVolumeOpen &&
        ["volume", "brightness"].includes(GlobalStates.osdIndicatorType)
    readonly property bool revealed: expanded || !prefs.autoHide || pointer.hovered || linger.running || showingOsd
    readonly property var player: MprisController.activePlayer
    readonly property bool planner: GlobalStates.islandPage === "planner"
    readonly property bool inbox: GlobalStates.viewingNotifications
    readonly property int headerHeight: showingOsd ? 48 : 10
    readonly property int controlsHeight: Math.max(controls.dialogOpen ? 600 : 0,
        Math.ceil(controls.contentHeight) + (controls.editMode ? 94 : 0))
    readonly property int inboxHeight: Math.min(460, 184 + Notifications.appNameList.length * 90)
    readonly property int bodyHeight: Math.min(height, headerHeight + 52 +
        (planner ? (player ? 520 : 364) : inbox ? inboxHeight : controlsHeight))
    IpcHandler {
        target: "island"
        function planner(): void { GlobalStates.openIsland("planner") }
        function controls(): void { GlobalStates.openIsland("controls") }
        function notifications(): void { GlobalStates.openIsland("notifications") }
        function close(): void { panel.closeControls() }
    }
    readonly property int compactWidth: Math.ceil((bar.requiredWidth + 40) / 16) * 16
    readonly property int openWidth: Math.min(screen.width - 20, 488)
    // Keep the layer surface stable. Only the visible portion accepts pointer input.
    implicitWidth: Math.min(screen.width, Math.max(768, openWidth))
    implicitHeight: Math.min(screen.height - 16, 1040)
    anchors.top: !prefs.bottom
    anchors.bottom: prefs.bottom
    exclusiveZone: !prefs.autoHide && prefs.reserve ? 44 : 0
    color: "transparent"
    WlrLayershell.namespace: "end4-island"
    WlrLayershell.layer: showingOsd || expanded ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.keyboardFocus: expanded ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region { item: hit }
    Item {
        id: hit
        // Track the entire rail before child controls handle their own hover events.
        z: 100
        anchors.horizontalCenter: parent.horizontalCenter
        y: panel.prefs.bottom ? panel.height - height : 0
        width: panel.expanded ? panel.openWidth : panel.compactWidth
        height: panel.expanded ? surface.height : panel.revealed ? 44 : 4
        HoverHandler {
            id: pointer
            blocking: false
            onHoveredChanged: {
                if (hovered) linger.stop()
                else if (!panel.expanded) linger.restart()
            }
        }
    }
    Timer { id: linger; interval: 420 }
    onPlannerChanged: if (planner && plannerGroup.collapsed) plannerGroup.setCollapsed(false)
    function closeControls() { GlobalStates.sidebarRightOpen = false }
    function showSettings() {
        closeControls()
        GlobalStates.dashboardPage = 4
        GlobalStates.settingsOpen = true
    }
    onExpandedChanged: {
        if (expanded) {
            GlobalFocusGrab.addDismissable(panel)
            surface.forceActiveFocus()
        } else {
            GlobalFocusGrab.removeDismissable(panel)
        }
    }
    Connections {
        target: GlobalFocusGrab
        function onDismissed() { panel.closeControls() }
    }
    Connections {
        target: GlobalStates
        function onRequestBluetoothDialog() { GlobalStates.islandPage = "controls" }
    }
    Component.onDestruction: GlobalFocusGrab.removeDismissable(panel)
    Rectangle {
        id: surface
        anchors.horizontalCenter: parent.horizontalCenter
        y: panel.prefs.bottom ? panel.height - height : 0
        width: panel.expanded ? panel.openWidth : panel.compactWidth
        height: panel.expanded ? panel.bodyHeight
                               : panel.revealed ? 44 : 4
        opacity: panel.revealed ? 1 : 0
        visible: opacity > 0
        clip: true
        radius: panel.expanded ? 28 : 20
        color: Theme.alpha(Theme.background, panel.prefs.translucent ? (panel.expanded ? 0.97 : 0.92) : 1)
        border.width: 1
        border.color: Theme.alpha(Theme.primary, 0.42)
        Behavior on opacity { NumberAnimation { duration: 75 } }
        Behavior on height { NumberAnimation { duration: panel.expanded ? 145 : 90; easing.type: Easing.OutCubic } }
        Behavior on width { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
        Keys.onEscapePressed: panel.closeControls()
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: parent.radius
            gradient: Gradient {
                GradientStop { position: 0; color: Theme.alpha(Theme.primary, 0.12) }
                GradientStop { position: 0.45; color: Theme.alpha(Theme.primary, 0.015) }
                GradientStop { position: 1; color: Theme.alpha(Theme.secondary, 0.08) }
            }
        }
        TapHandler {
            acceptedButtons: Qt.RightButton
            enabled: !panel.expanded
            onTapped: panel.showSettings()
        }
        Bar.NetworkSpeed {
            id: speed
            visible: bar.islandStyle === "minimal_rail"
            opacity: 0
            enabled: false
        }
        CollapsedBar {
            id: bar
            width: panel.expanded ? panel.openWidth - 24 : requiredWidth
            visible: !panel.expanded || panel.showingOsd
            anchors.horizontalCenter: parent.horizontalCenter
            y: panel.prefs.bottom ? surface.height - 40 : 4
            isBottom: panel.prefs.bottom
            islandStyle: panel.prefs.style
            timeString: DateTime.time
            dateString: DateTime.shortDate
            ramString: ResourceUsage.kbToGbString(ResourceUsage.memoryUsed)
            netDownString: speed.formatRate(speed.downloadBytesPerSecond, true)
            netUpString: speed.formatRate(speed.uploadBytesPerSecond, true)
            notificationCount: Notifications.unread
            hasOsd: panel.showingOsd
            osdType: GlobalStates.osdIndicatorType
            osdValue: osdType === "brightness" ? (Brightness.getMonitorForScreen(panel.screen)?.brightness ?? 0)
                                              : isMuted ? 0 : Audio.value
            osdLabel: osdType === "volume" && isMuted ? "Muted" : ""
            currentVolume: Audio.value
            isMuted: Audio.sink?.audio?.muted ?? false
            hasBattery: Battery.available
            isLaptop: Battery.available
            isCharging: Battery.isCharging
            batteryPct: Battery.percentage * 100
            isAudioPlaying: MprisController.activePlayer?.isPlaying ?? false
            visualizerEnabled: panel.prefs.visualizer
            cavaBars: GlobalStates.visualizerPoints.slice(0, 8).map(v => Math.min(1, v / 1000))
            onClockClicked: GlobalStates.sidebarRightOpen = !panel.expanded
            onNotificationClicked: GlobalStates.openIsland("notifications")
        }
        Item {
            id: body
            width: panel.openWidth - 24
            height: panel.bodyHeight - panel.headerHeight - 10
            anchors.horizontalCenter: parent.horizontalCenter
            y: panel.prefs.bottom ? 10 : panel.headerHeight
            visible: panel.expanded
            enabled: panel.expanded
            RowLayout {
                id: tabs
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width - 16
                height: 38
                spacing: 5
                IslandAction { label: "Controls"; icon: "tune"; selected: !panel.planner && !panel.inbox; onClicked: GlobalStates.islandPage = "controls" }
                IslandAction {
                    label: Notifications.unread > 0 ? "Inbox · " + Notifications.unread : "Inbox"
                    icon: "notifications"
                    selected: panel.inbox
                    onClicked: GlobalStates.islandPage = "notifications"
                }
                IslandAction { label: "Planner"; icon: "event"; selected: panel.planner; onClicked: GlobalStates.islandPage = "planner" }
                IslandAction { label: ""; icon: "close"; Layout.fillWidth: false; implicitWidth: 34; onClicked: panel.closeControls() }
            }
            Controls.CenterWidgetGroup {
                anchors.fill: parent
                anchors.topMargin: 46
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                anchors.bottomMargin: 6
                visible: panel.inbox
            }
            Controls.SidebarRightContent {
                id: controls
                anchors.fill: parent
                anchors.topMargin: 42
                sidebarWidth: width
                visible: !panel.planner && !panel.inbox
            }
            Column {
                visible: panel.planner
                y: 48
                width: parent.width - 20
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10
                Loader {
                    width: parent.width
                    height: active ? 146 : 0
                    visible: active
                    active: panel.planner && !!panel.player
                    sourceComponent: Widgets.Player {
                        player: panel.player
                        allowLyrics: false
                        visualizerPoints: GlobalStates.visualizerPoints
                        radius: 20
                    }
                }
                Controls.BottomWidgetGroup { id: plannerGroup; width: parent.width }
            }
        }
    }
}
