import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import Quickshell.Services.Mpris
import Qt5Compat.GraphicalEffects
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland

import qs.modules.jangir.sidebarRight.quickToggles
import qs.modules.jangir.sidebarRight.quickToggles.classicStyle
import qs.modules.jangir.sidebarRight.bluetoothDevices
import qs.modules.jangir.sidebarRight.nightLight
import qs.modules.jangir.sidebarRight.volumeMixer
import qs.modules.jangir.sidebarRight.wifiNetworks
import qs.modules.jangir.sidebarRight.vpn
import qs.modules.jangir.sidebarRight.iconPicker

Item {
    id: root
    property int sidebarWidth: Appearance.sizes.sidebarWidth
    property int sidebarPadding: 10
    property bool showAudioOutputDialog: false
    property bool showAudioInputDialog: false
    property bool showBluetoothDialog: false
    property bool showNightLightDialog: false
    property bool showWifiDialog: false
    property bool showVpnDialog: false
    property bool editMode: false
    property string editTab: Config.options.sidebar.quickToggles.style === "android" ? "toggles" : "layout"
    readonly property var editTabs: Config.options.sidebar.quickToggles.style === "android"
        ? [
            { id: "toggles", name: Translation.tr("Toggles"), icon: "toggle_on" },
            { id: "layout", name: Translation.tr("Layout"), icon: "dashboard_customize" }
        ]
        : [{ id: "layout", name: Translation.tr("Layout"), icon: "dashboard_customize" }]
    property bool showIconPickerDialog: false

    readonly property bool animatedEntrance: WM.compositor !== "hyprland"
    readonly property bool sidebarOpen: GlobalStates.sidebarRightOpen

    readonly property MprisPlayer activePlayer: MprisController.activePlayer
    readonly property var realPlayers: MprisController.players
    readonly property var meaningfulPlayers: {
        const preferred = Config.options.bar.media.preferredPlayer.trim().toLowerCase()
        if (preferred.length === 0) return filterDuplicatePlayers(realPlayers)
        const filtered = realPlayers.filter(p =>
            (p.identity ?? "").toLowerCase().includes(preferred) ||
            (p.desktopEntry ?? "").toLowerCase().includes(preferred)
        )
        if (filtered.length === 0) return filterDuplicatePlayers(realPlayers)
        return filterDuplicatePlayers(filtered)
    }

    function filterDuplicatePlayers(players) {
        if (!players) return [];
        let filtered = [];
        let used = new Set();

        for (let i = 0; i < players.length; ++i) {
            if (used.has(i))
                continue;
            let p1 = players[i];
            let group = [i];

            // Find duplicates by trackTitle prefix
            for (let j = i + 1; j < players.length; ++j) {
                let p2 = players[j];
                if (p1.trackTitle && p2.trackTitle && (p1.trackTitle.includes(p2.trackTitle) || p2.trackTitle.includes(p1.trackTitle)) || (Math.abs(p1.position - p2.position) <= 2 && Math.abs(p1.length - p2.length) <= 2)) {
                    group.push(j);
                }
            }

            // Pick the one with non-empty trackArtUrl, or fallback to the first
            let chosenIdx = group.find(idx => players[idx]?.trackArtUrl && players[idx].trackArtUrl.length > 0);
            if (chosenIdx === undefined)
                chosenIdx = group[0];

            filtered.push(players[chosenIdx]);
            group.forEach(idx => used.add(idx));
        }
        return filtered;
    }

    Connections {
        target: Vpn
        function onDialogRequested() { root.showVpnDialog = true; }
    }

    Connections {
        target: GlobalStates
        function onRequestBluetoothDialog() {
            if (!BluetoothStatus.available) return;
            root.showBluetoothDialog = true;
            GlobalStates.sidebarRightOpen = true;
        }

        function onSidebarRightOpenChanged() {
            if (!GlobalStates.sidebarRightOpen) {
                root.editMode = false;
                root.showWifiDialog = false;
                root.showNightLightDialog = false;
                root.showIconPickerDialog = false;
                root.showVpnDialog = false;
                root.showBluetoothDialog = false;
                root.showAudioOutputDialog = false;
                root.showAudioInputDialog = false;
            }
        }
    }

    readonly property bool dialogOpen: showAudioOutputDialog || showAudioInputDialog ||
        showBluetoothDialog || showWifiDialog || showNightLightDialog || showVpnDialog || showIconPickerDialog
    readonly property real contentHeight: {
        const keys = sectionColumn.shownKeys()
        return keys.reduce((total, key) => total + sectionColumn.naturalHeight(key), 0)
            + (keys.length + 1) * sidebarPadding
    }

    implicitHeight: sidebarRightBackground.implicitHeight
    implicitWidth: sidebarRightBackground.implicitWidth

    Item {
        id: sidebarRightBackground
        anchors.fill: parent
        implicitWidth: sidebarWidth
        implicitHeight: 800
        ReorderableColumn {
            id: sectionColumn
            anchors.fill: parent
            anchors.margins: sidebarPadding
            itemSpacing: sidebarPadding
            order: root.sectionOrder
            editMode: root.editMode && root.editTab === "layout"
            onReordered: newOrder => Config.options.sidebar.sectionOrder = newOrder
            componentForKey: key => root.sectionComponents[key] ?? null
            isKeyActive: key => root.sectionActive(key)
        }
    }

    readonly property var sectionComponents: ({
        "banner": systemRow,
        "quickToggles": quickTogglesSection,
        "sliders": slidersSection
    })

    function sectionActive(key) {
        return key !== "sliders" || Config.options.sidebar.quickSliders.enable
    }

    readonly property var defaultSectionOrder: ["banner", "quickToggles", "sliders"]
    readonly property var sectionOrder: {
        const saved = Array.from(Config.options.sidebar.sectionOrder).filter(key => defaultSectionOrder.includes(key))
        const unique = saved.filter((key, i) => saved.indexOf(key) === i)
        return unique.concat(defaultSectionOrder.filter(key => !unique.includes(key)))
    }

    Component {
        id: systemRow
        SystemButtonRow {}
    }

    Component {
        id: quickTogglesSection
        Item {
            implicitHeight: (classicLoader.item?.implicitHeight ?? 0) + (androidLoader.item?.implicitHeight ?? 0)

            Rectangle {
                anchors.fill: parent
                radius: Appearance.rounding.normal
                color: Config.options.background.widgets.glass.enable ? Appearance.colors.colLayer1 : "transparent"

                WindowGlass {
                    anchors.fill: parent
                    glassEnabled: parent.color.a > 0
                    cardRadius: parent.radius
                    tint: parent.color
                }
            }

            Loader {
                id: classicLoader
                anchors.left: parent.left
                anchors.right: parent.right
                active: Config.options.sidebar.quickToggles.style === "classic"
                sourceComponent: ClassicQuickPanel {}
            }

            Loader {
                id: androidLoader
                anchors.left: parent.left
                anchors.right: parent.right
                active: Config.options.sidebar.quickToggles.style === "android"
                sourceComponent: AndroidQuickPanel {
                    editMode: root.editMode && root.editTab === "toggles"
                }
            }

            Connections {
                target: classicLoader.item
                function onOpenAudioOutputDialog() { root.showAudioOutputDialog = true; }
                function onOpenAudioInputDialog() { root.showAudioInputDialog = true; }
                function onOpenBluetoothDialog() { root.showBluetoothDialog = true; }
                function onOpenNightLightDialog() { root.showNightLightDialog = true; }
                function onOpenWifiDialog() { root.showWifiDialog = true; }
                function onOpenVpnDialog() { root.showVpnDialog = true; }
            }

            Connections {
                target: androidLoader.item
                function onOpenAudioOutputDialog() { root.showAudioOutputDialog = true; }
                function onOpenAudioInputDialog() { root.showAudioInputDialog = true; }
                function onOpenBluetoothDialog() { root.showBluetoothDialog = true; }
                function onOpenNightLightDialog() { root.showNightLightDialog = true; }
                function onOpenWifiDialog() { root.showWifiDialog = true; }
                function onOpenVpnDialog() { root.showVpnDialog = true; }
            }
        }
    }

    Component {
        id: slidersSection
        Loader {
            active: root.sectionActive("sliders")
            sourceComponent: QuickSliders {}
        }
    }

    Toolbar {
        id: editToolbar
        glass: true
        z: 60
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.editMode ? 22 : -height - 30
        opacity: root.editMode ? 1 : 0

        Behavior on anchors.bottomMargin {
            animation: Appearance.animation.elementMove.numberAnimation.createObject(this)
        }
        Behavior on opacity {
            animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
        }

        ToolbarTabBar {
            id: editTabBar
            tabButtonList: root.editTabs
            currentIndex: Math.max(0, root.editTabs.findIndex(tab => tab.id === root.editTab))
            onCurrentIndexChanged: root.editTab = root.editTabs[Math.max(0, currentIndex)]?.id ?? "layout"
        }

        IconToolbarButton {
            text: "check"
            onClicked: root.editMode = false
        }
    }

    ToggleDialog {
        shownPropertyString: "showAudioOutputDialog"
        dialog: VolumeDialog {
            isSink: true
        }
    }

    ToggleDialog {
        shownPropertyString: "showAudioInputDialog"
        dialog: VolumeDialog {
            isSink: false
        }
    }

    ToggleDialog {
        shownPropertyString: "showBluetoothDialog"
        dialog: BluetoothDialog {}
        onShownChanged: {
            const adapter = Bluetooth.defaultAdapter;
            if (!adapter) return;
            if (!shown) {
                adapter.discovering = false;
            } else {
                adapter.enabled = true;
                adapter.discovering = true;
            }
        }
    }

    ToggleDialog {
        shownPropertyString: "showNightLightDialog"
        dialog: NightLightDialog {}
    }

    ToggleDialog {
        shownPropertyString: "showWifiDialog"
        dialog: WifiDialog {}
        onShownChanged: {
            if (!shown) return;
            Network.enableWifi();
            Network.rescanWifi();
        }
    }

    ToggleDialog {
        shownPropertyString: "showVpnDialog"
        dialog: VpnDialog {}
        onShownChanged: if (shown) Vpn.refresh()
    }

    ToggleDialog {
        shownPropertyString: "showIconPickerDialog"
        dialog: IconPickerDialog {}
    }

    component ToggleDialog: Loader {
        id: toggleDialogLoader
        required property string shownPropertyString
        property alias dialog: toggleDialogLoader.sourceComponent
        readonly property bool shown: root[shownPropertyString]
        anchors.fill: parent

        onShownChanged: if (shown) toggleDialogLoader.active = true;
        active: shown
        onActiveChanged: {
            if (active) {
                item.show = true;
                item.forceActiveFocus();
            }
        }
        Connections {
            target: toggleDialogLoader.item
            function onDismiss() {
                toggleDialogLoader.item.show = false
                root[toggleDialogLoader.shownPropertyString] = false;
            }
            function onVisibleChanged() {
                if (toggleDialogLoader.item && !toggleDialogLoader.item.visible && !root[toggleDialogLoader.shownPropertyString])
                    toggleDialogLoader.active = false;
            }
        }
    }

    component SystemButtonRow: Item {
        implicitHeight: Math.max(uptimeContainer.implicitHeight, systemButtonsRow.implicitHeight)

        Rectangle {
            id: uptimeContainer
            anchors {
                top: parent.top
                bottom: parent.bottom
                left: parent.left
            }
            color: Appearance.colors.colLayer1
            radius: Appearance.rounding.normal
            implicitWidth: uptimeRow.implicitWidth + 24
            implicitHeight: uptimeRow.implicitHeight + 8

            Row {
                id: uptimeRow
                anchors.centerIn: parent
                spacing: 8
                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 25
                    height: 25

                    CustomIcon {
                        id: distroIcon
                        anchors.fill: parent
                        source: Config.options.custom.distroIcon || SystemInfo.distroIcon
                        customFolder: Config.options.custom.iconsPath
                        colorize: Config.options.custom.colorizeIcon
                        color: Appearance.colors.colOnLayer0
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.showIconPickerDialog = true
                    }
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    font.pixelSize: Appearance.font.pixelSize.normal
                    color: Appearance.colors.colOnLayer0
                    text: Translation.tr("Up • %1").arg(DateTime.uptime)
                    textFormat: Text.MarkdownText
                }
            }
        }

        ButtonGroup {
            id: systemButtonsRow
            anchors {
                top: parent.top
                bottom: parent.bottom
                right: parent.right
            }
            color: Appearance.colors.colLayer1
            padding: 4

            QuickToggleButton {
                toggled: root.editMode
                buttonIcon: "edit"
                onClicked: root.editMode = !root.editMode
                StyledToolTip {
                    text: Translation.tr("Edit controls")
                }
            }
            QuickToggleButton {
                toggled: false
                buttonIcon: "restart_alt"
                onClicked: {
                    if (WM.compositor === "niri") {
                        Quickshell.execDetached(["niri", "msg", "action", "reload-config"]);
                    } else {
                        Quickshell.execDetached(["hyprctl", "reload"]);
                    }
                    Quickshell.reload(true);
                }
                StyledToolTip {
                    text: WM.compositor === "niri"
                        ? Translation.tr("Reload Niri & Quickshell")
                        : Translation.tr("Reload Hyprland & Quickshell")
                }
            }
            QuickToggleButton {
                toggled: GlobalStates.settingsOpen
                buttonIcon: "settings"
                onClicked: {
                    GlobalStates.sidebarRightOpen = false;
                    GlobalStates.settingsOpen = !GlobalStates.settingsOpen
                }
                StyledToolTip {
                    text: Translation.tr("Settings")
                }
            }
            QuickToggleButton {
                toggled: false
                buttonIcon: "mode_off_on"
                onClicked: GlobalStates.sessionOpen = true
                StyledToolTip {
                    text: Translation.tr("Session")
                }
            }
        }
    }
}
