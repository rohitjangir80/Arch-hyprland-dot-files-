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
    // Keep the outgoing tab until the close transition finishes.
    property string renderedPage: "controls"
    Binding on renderedPage {
        when: panel.expanded || panel.expansion === 0
        value: GlobalStates.islandPage
        restoreMode: Binding.RestoreNone
    }
    readonly property bool planner: renderedPage === "planner"
    readonly property bool screenTime: renderedPage === "screentime"
    readonly property bool inbox: renderedPage === "notifications"
    property real expansion: expanded ? 1 : 0
    property real reveal: revealed ? 1 : 0
    Behavior on expansion {
        NumberAnimation { duration: panel.expanded ? 170 : 135; easing.type: Easing.OutCubic }
    }
    Behavior on reveal {
        NumberAnimation { duration: panel.revealed ? 115 : 100; easing.type: Easing.OutQuad }
    }
    readonly property int headerHeight: showingOsd ? 48 : 10
    readonly property int controlsHeight: Math.max(controls.dialogOpen ? (controls.showNightLightDialog ? 720 : 620) : 0,
        Math.ceil(controls.contentHeight) + (controls.editMode ? 94 : 0))
    readonly property int inboxHeight: Math.min(460, 184 + Notifications.appNameList.length * 90)
    readonly property int bodyHeight: Math.min(height, headerHeight + 52 +
        (planner ? (player ? 520 : 364) : inbox ? inboxHeight : screenTime ? 450 : controlsHeight))
    property real pageHeight: bodyHeight
    Behavior on pageHeight {
        enabled: panel.expanded && panel.expansion === 1
        NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
    }
    IpcHandler {
        target: "island"
        function planner(): void { GlobalStates.openIsland("planner") }
        function controls(): void { GlobalStates.openIsland("controls") }
        function screentime(): void { GlobalStates.openIsland("screentime") }
        function toggleScreenTime(): void {
            if (panel.expanded && panel.screenTime) panel.closeControls()
            else GlobalStates.openIsland("screentime")
        }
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
        height: panel.expanded ? panel.bodyHeight : panel.revealed ? 44 : 4
        HoverHandler {
            id: pointer
            blocking: false
            onHoveredChanged: {
                if (hovered) linger.stop()
                else if (!panel.expanded) linger.restart()
            }
        }
    }
    Timer { id: linger; interval: 150 }
    onPlannerChanged: if (planner && plannerGroup.collapsed) plannerGroup.setCollapsed(false)
    function closeControls() { GlobalStates.sidebarRightOpen = false }
    function showSettings() {
        closeControls()
        GlobalStates.dashboardPage = 4
        GlobalStates.settingsOpen = true
    }
    onExpandedChanged: {
        if (expanded) {
            linger.stop()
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
    readonly property color rim: Theme.mix(Theme.edge, Theme.panelAccent, expansion)
    readonly property color rimEnd: Theme.mix(Theme.tail, Theme.panelEnd, expansion)
    // Draw outside the clipped card without extending its input region.
    ShaderEffect {
        id: orbit
        anchors.fill: surface
        anchors.margins: -18
        z: 1
        enabled: false
        visible: panel.prefs.orbitGlow && panel.reveal > 0
        opacity: surface.opacity
        readonly property vector2d extent: Qt.vector2d(width, height)
        readonly property real corner: Math.min(surface.radius, surface.height / 2)
        readonly property color tint: panel.rim
        readonly property color accent: panel.rimEnd
        property real phase: 0
        fragmentShader: Qt.resolvedUrl("orbit.frag.qsb")
        UniformAnimator {
            target: orbit
            uniform: "phase"
            from: 0
            to: 1
            duration: 9400
            loops: Animation.Infinite
            running: orbit.visible
        }
    }
    Rectangle {
        id: surface
        anchors.horizontalCenter: parent.horizontalCenter
        // Move a fixed-height rail at the edge. Only the panel morph changes its bounds.
        y: panel.prefs.bottom ? panel.height - height + offset : -offset
        readonly property real offset: (1 - panel.reveal) * 38
        width: panel.compactWidth + (panel.openWidth - panel.compactWidth) * panel.expansion
        height: 44 + (panel.pageHeight - 44) * panel.expansion
        opacity: panel.reveal
        visible: opacity > 0
        clip: true
        readonly property real restRadius: Theme.finish?.radius ?? 20
        radius: restRadius + panel.expansion * ((Theme.panelSkin ? Theme.panelSkin.radius + 7 : Theme.finish ? restRadius + 6 : 28) - restRadius)
        color: Theme.alpha(Theme.background, panel.prefs.translucent ? 0.92 + 0.05 * panel.expansion : 1)
        border.width: 1
        border.color: Theme.alpha(panel.rim, Theme.finish ? 0.57 : 0.42)
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: parent.radius
            visible: !!Theme.panelSkin
            opacity: panel.expansion
            gradient: Gradient {
                GradientStop { position: 0; color: Theme.alpha(Theme.panelAccent, Theme.panelSkin?.wash ?? 0) }
                GradientStop { position: 0.52; color: "transparent" }
                GradientStop { position: 1; color: Theme.alpha(Theme.panelEnd, Theme.panelSkin?.wash ?? 0) }
            }
        }
        Keys.onEscapePressed: panel.closeControls()
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: parent.radius
            opacity: Theme.panelSkin ? 1 - panel.expansion : 1
            gradient: Gradient {
                orientation: Theme.finish && Theme.style !== "glacier" ? Gradient.Horizontal : Gradient.Vertical
                GradientStop { position: 0; color: Theme.alpha(Theme.edge, Theme.finish ? 0.26 - panel.expansion * 0.12 : 0.12) }
                GradientStop { position: 0.45; color: Theme.alpha(Theme.primary, 0.015) }
                GradientStop { position: 1; color: Theme.finish ? Theme.alpha(Theme.tail, 0.24 - panel.expansion * 0.14) : Theme.alpha(Theme.secondary, 0.08) }
            }
        }
        Rectangle {
            visible: !!Theme.finish
            anchors.horizontalCenter: parent.horizontalCenter
            y: panel.prefs.bottom ? 1 : parent.height - height - 1
            width: parent.width * (Theme.style === "ember" ? 0.34 : 0.78)
            height: Theme.style === "ember" ? 2 : 1
            radius: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 0.32; color: panel.rim }
                GradientStop { position: 0.68; color: panel.rimEnd }
                GradientStop { position: 1; color: "transparent" }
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
            opacity: panel.showingOsd ? 1 : Math.max(0, 1 - panel.expansion * 3)
            visible: opacity > 0
            enabled: !panel.expanded
            anchors.horizontalCenter: parent.horizontalCenter
            y: panel.prefs.bottom ? surface.height - 40 : 4
            isBottom: panel.prefs.bottom
            islandStyle: Theme.finish?.layout ?? panel.prefs.style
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
            matrixStreamEnabled: panel.prefs.animatedDots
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
            opacity: Math.max(0, (panel.expansion - 0.25) / 0.75)
            visible: opacity > 0
            enabled: panel.expanded
            RowLayout {
                id: tabs
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width - 16
                height: 38
                spacing: 5
                IslandAction { label: "Controls"; icon: "tune"; selected: panel.renderedPage === "controls"; onClicked: GlobalStates.islandPage = "controls" }
                IslandAction {
                    label: Notifications.unread > 0 ? "Inbox · " + Notifications.unread : "Inbox"
                    icon: "notifications"
                    selected: panel.inbox
                    onClicked: GlobalStates.islandPage = "notifications"
                }
                IslandAction { label: "Planner"; icon: "event"; selected: panel.planner; onClicked: GlobalStates.islandPage = "planner" }
                IslandAction { label: "Time"; icon: "hourglass_top"; selected: panel.screenTime; onClicked: GlobalStates.islandPage = "screentime" }
                IslandAction { label: ""; icon: "close"; Layout.fillWidth: false; implicitWidth: 34; onClicked: panel.closeControls() }
            }
            ScreenTimePage {
                anchors.fill: parent
                anchors.topMargin: 46
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                visible: panel.screenTime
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
                visible: panel.renderedPage === "controls"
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
