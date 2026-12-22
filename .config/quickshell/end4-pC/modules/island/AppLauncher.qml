pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets as Widgets
import "."

PanelWindow {
    id: win
    readonly property bool opened: GlobalStates.appsOpen
    property real reveal: opened ? 1 : 0
    Behavior on reveal {
        NumberAnimation { duration: win.opened ? 210 : 125; easing.type: Easing.OutCubic }
    }
    visible: opened || reveal > 0
    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "lune-apps"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    color: Qt.rgba(0.016,0.025,0.065,0.31 * reveal)
    property var recent: []
    readonly property var results: {
        const q = input.text.trim()
        if (q) return AppSearch.fuzzyQuery(q)
        const order = recent.concat(["brave-browser","org.kde.dolphin","kitty","codium","spotify","cache-panel"])
        const rank = a => order.includes(a.id) ? order.indexOf(a.id) : 999
        return Array.from(AppSearch.list).sort((a,b) => rank(a)-rank(b) || a.name.localeCompare(b.name))
    }
    function launch(app) {
        if (!app) return
        GlobalStates.appsOpen = false
        recent = [app.id, ...recent.filter(id => id !== app.id)].slice(0,6)
        if (app.runInTerminal) Quickshell.execDetached([...Config.options.apps.terminal.split(" "), "-e", ...app.command])
        else app.execute()
    }
    onOpenedChanged: if (opened) {
        input.clear()
        list.currentIndex = 0
        list.positionViewAtBeginning()
        input.forceActiveFocus()

    }
    MouseArea { anchors.fill: parent; onClicked: GlobalStates.appsOpen = false }
    component Label: Text {
        color: Theme.foreground
        font.pixelSize: 13
        elide: Text.ElideRight
        textFormat: Text.PlainText
    }
    ShaderEffect {
        id: orbit
        anchors.fill: card
        anchors.margins: -18
        scale: card.scale
        opacity: 0.84 * win.reveal
        visible: win.visible && win.reveal > 0
        enabled: false
        z: 1
        readonly property vector2d extent: Qt.vector2d(width, height)
        readonly property real corner: card.radius
        readonly property color tint: Theme.launcherAccent
        readonly property color accent: Theme.launcherEnd
        property real phase: 0
        fragmentShader: Qt.resolvedUrl("orbit.frag.qsb")
        UniformAnimator {
            target: orbit
            uniform: "phase"
            from: 0
            to: 1
            duration: 10200
            loops: Animation.Infinite
            running: orbit.visible
        }
    }
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(456,parent.width-32)
        height: Math.min(390,parent.height-32)
        radius: 24
        anchors.verticalCenterOffset: 15 * (1 - win.reveal)
        scale: 0.945 + 0.055 * win.reveal
        opacity: win.reveal
        enabled: win.opened
        layer.enabled: win.reveal < 1
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.mix(Theme.background,Theme.launcherAccent,0.085) }
            GradientStop { position: 0.52; color: Theme.background }
            GradientStop { position: 1; color: Theme.mix(Theme.background,Theme.launcherEnd,0.045) }
        }
        border.color: Theme.alpha(Theme.launcherAccent,0.36)
        MouseArea { anchors.fill: parent }
        Rectangle {
            x: 11; y: 11; width: parent.width-22; height: 51; radius: 16
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {position: 0; color: Theme.alpha(Theme.launcherAccent,0.19)}
                GradientStop {position: 1; color: Theme.alpha(Theme.launcherEnd,0.09)}
            }
            Widgets.MaterialSymbol { x: 14; anchors.verticalCenter: parent.verticalCenter; text: "search"; iconSize: 23; color: Theme.launcherAccent }
            TextInput {
                id: input
                x: 48; width: parent.width-112; anchors.verticalCenter: parent.verticalCenter
                color: Theme.foreground; font.pixelSize: 17; clip: true; focus: true
                selectionColor: Theme.launcherAccent; selectedTextColor: Theme.launcherInk
                Label { visible: !input.text; text: "Search applications"; font.pixelSize: 17; color: Theme.muted }
                onTextChanged: { list.currentIndex = 0; list.positionViewAtBeginning() }
                Keys.onEscapePressed: GlobalStates.appsOpen = false
                Keys.onDownPressed: list.incrementCurrentIndex()
                Keys.onUpPressed: list.decrementCurrentIndex()
                Keys.onTabPressed: list.incrementCurrentIndex()
                onAccepted: win.launch(win.results[Math.max(0,list.currentIndex)])
            }
            Rectangle {
                width: 36; height: 23; radius: 8; color: Theme.tile
                anchors.right: parent.right; anchors.rightMargin: 13; anchors.verticalCenter: parent.verticalCenter
                Label { anchors.centerIn: parent; text: "Esc"; font.pixelSize: 12 }
                TapHandler { onTapped: GlobalStates.appsOpen = false }
            }
        }
        Label { x: 23; y: 72; text: input.text ? "RESULTS" : "APPLICATIONS"; color: Theme.launcherAccent; font.pixelSize: 10; font.letterSpacing: 1.6; font.bold: true }
        Label { anchors.right: parent.right; anchors.rightMargin: 24; y: 69; text: list.count; color: Theme.muted }
        ListView {
            id: list
            x: 11; y: 94; width: parent.width-22; height: parent.height-130
            clip: true; model: win.results; keyNavigationWraps: true
            highlightMoveDuration: 135
            highlightMoveVelocity: -1
            highlight: Rectangle {
                radius: 15
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.alpha(Theme.launcherAccent,0.22) }
                    GradientStop { position: 1; color: Theme.alpha(Theme.launcherEnd,0.10) }
                }
                Rectangle { x: 3; width: 3; height: 19; radius: 2; anchors.verticalCenter: parent.verticalCenter; color: Theme.launcherAccent }
            }
            boundsBehavior: Flickable.StopAtBounds
            Label { anchors.centerIn: parent; visible: !list.count; text: "No matching applications"; color: Theme.muted }
            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                width: list.width; height: 52; radius: 15
                readonly property bool active: ListView.isCurrentItem
                color: !active && hover.hovered ? Theme.tile : "transparent"
                Behavior on color { ColorAnimation { duration: 110 } }
                HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: win.launch(row.modelData) }
                IconImage {
                    x: 16; anchors.verticalCenter: parent.verticalCenter; implicitSize: 29
                    scale: row.active || hover.hovered ? 1.09 : 1
                    Behavior on scale { NumberAnimation { duration: 165; easing.type: Easing.OutBack } }
                    source: SystemAppearance.iconPath(row.modelData.icon || "application-x-executable","application-x-executable")
                }
                Column {
                    x: 57; width: parent.width-101; anchors.verticalCenter: parent.verticalCenter; spacing: 2
                    Label { width: parent.width; text: row.modelData.name; font.pixelSize: 15; font.weight: Font.DemiBold }
                    Label { width: parent.width; text: row.modelData.comment || row.modelData.genericName || ""; visible: !!text; color: Theme.alpha(Theme.foreground,0.68); font.pixelSize: 11 }
                }
                Widgets.MaterialSymbol { opacity: row.active ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 125 } } text: "keyboard_return"; iconSize: 21; color: Theme.launcherAccent; anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter }
            }
        }
        Label { x: 23; font.pixelSize: 12; y: parent.height-26; text: "↑  ↓   Navigate"; color: Theme.muted }
        Label { anchors.right: parent.right; anchors.rightMargin: 23; font.pixelSize: 12; y: parent.height-26; text: "Enter   Open"; color: Theme.muted }
    }
}
