pragma ComponentBehavior: Bound
import "."
import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root
    signal pageExitRequested()
    // Keep the existing page IDs used by Island and wallpaper shortcuts.
    readonly property int homePage: 0
    readonly property int wallpapersPage: 1
    readonly property int settingsPage: 4
    readonly property var pages: [homePage, wallpapersPage, settingsPage]
    readonly property int currentPage: pages.includes(GlobalStates.dashboardPage) ? GlobalStates.dashboardPage : homePage
    readonly property int staggerMs: Math.round(17 / Math.max(0.5, Config.options.settings.animationSpeed))
    readonly property string searchQuery: search.text
    property var thumbsRequested: ({})
    readonly property color base: Appearance.m3colors.darkmode && DesktopWidgets.wallpaperPalette
        ? Qt.tint(Appearance.colors.colLayer0Base,Qt.alpha(DesktopWidgets.wallpaperPalette.base,0.68))
        : Appearance.colors.colLayer0Base
    readonly property color ink: Appearance.colors.colOnLayer0
    readonly property color muted: Appearance.colors.colSubtext
    readonly property color accent: DesktopWidgets.wallpaperPalette?.primary ?? Appearance.colors.colPrimary
    readonly property color secondary: DesktopWidgets.wallpaperPalette?.secondary ?? Appearance.colors.colTertiary
    readonly property color onAccent: accent.hslLightness > 0.58 ? "#151722" : "#fafaff"
    readonly property var sections: [
        {label: Translation.tr("All settings"), icon: "grid_view", group: ""},
        {label: Translation.tr("General"), icon: "tune"},
        {label: Translation.tr("Interface"), icon: "palette"},
        {label: Translation.tr("Island"), icon: "nest_wifi_pro"},
        {label: Translation.tr("Desktop"), icon: "desktop_windows"},
        {label: Translation.tr("Hyprland"), icon: "layers"},
        {label: Translation.tr("Services"), icon: "hub"}
    ]
    readonly property string heading: currentPage === homePage ? Translation.tr("Overview")
        : currentPage === wallpapersPage ? Translation.tr("Wallpapers")
        : search.text ? Translation.tr("Search results") : GlobalStates.dashboardGroup || Translation.tr("All settings")

    function navigate(page, group = "") {
        search.clear()
        if (page === settingsPage) GlobalStates.dashboardGroup = group
        GlobalStates.dashboardPage = page
        forceActiveFocus()
    }
    function findSetting(query) { navigate(settingsPage); search.text = query }
    function scrollSettingsBy(delta) { settingsLoader.item?.scrollBy(delta) }
    function focusSearch() {
        if (currentPage === homePage) GlobalStates.dashboardPage = settingsPage
        search.forceActiveFocus()
    }
    Component.onCompleted: { Wallpapers.load(); forceActiveFocus() }
    Keys.onPressed: event => {
        const key = event.key
        if (key === Qt.Key_Escape) {
            if (search.activeFocus || search.text) { search.clear(); root.forceActiveFocus() }
            else GlobalStates.settingsOpen = false
        } else if ((key === Qt.Key_F && (event.modifiers & Qt.ControlModifier)) || key === Qt.Key_Slash) {
            focusSearch()
        } else if (key === Qt.Key_Tab || key === Qt.Key_Backtab) {
            navigate(pages[(pages.indexOf(currentPage) + (key === Qt.Key_Tab ? 1 : 2)) % 3], GlobalStates.dashboardGroup)
        } else if (currentPage === wallpapersPage && [Qt.Key_Left,Qt.Key_Right,Qt.Key_Up,Qt.Key_Down].includes(key)) {
            wallpapersLoader.item?.moveSelection(Number(key===Qt.Key_Right)-Number(key===Qt.Key_Left),Number(key===Qt.Key_Down)-Number(key===Qt.Key_Up))
        } else if (currentPage === wallpapersPage && [Qt.Key_Return,Qt.Key_Enter,Qt.Key_Space].includes(key)) {
            wallpapersLoader.item?.activate()
        } else if (currentPage === wallpapersPage && key === Qt.Key_L && !wallpapersLoader.item?.synced) {
            wallpapersLoader.item?.activateLock()
        } else if (currentPage === settingsPage && [Qt.Key_Up,Qt.Key_Down,Qt.Key_PageUp,Qt.Key_PageDown].includes(key)) {
            scrollSettingsBy(key===Qt.Key_Up ? -120 : key===Qt.Key_Down ? 120 : key===Qt.Key_PageUp ? -420 : 420)
        } else if (!homeLoader.item?.typing && !search.activeFocus && !(event.modifiers & (Qt.ControlModifier|Qt.MetaModifier|Qt.AltModifier)) && event.text.length===1 && event.text.charCodeAt(0)>=32) {
            focusSearch()
            search.insert(search.length,event.text)
        } else return
        event.accepted = true
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.tint(root.base,Qt.alpha(root.accent,0.105)) }
            GradientStop { position: 0.6; color: root.base }
            GradientStop { position: 1; color: Qt.tint(root.base,Qt.alpha(root.secondary,0.07)) }
        }
    }
    Rectangle {
        id: sidebar
        anchors { top: parent.top; bottom: parent.bottom; left: parent.left; margins: 14 }
        width: root.width < 1050 ? 172 : 201
        radius: 24
        color: Qt.alpha(root.ink,0.045)
        border.color: Qt.alpha(root.ink,0.085)
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 12
            spacing: 4
            RowLayout {
                Layout.leftMargin: 9; Layout.bottomMargin: 14; Layout.topMargin: 6
                spacing: 10
                MaterialSymbol { text: "settings"; iconSize: 27; fill: 1; color: root.accent }
                Text { color: root.ink;  elide: Text.ElideRight; text: Translation.tr("Settings"); font.pixelSize: 21; font.weight: Font.DemiBold }
            }
            DashboardNavItem { theme: root; page: root.homePage; label: Translation.tr("Home"); symbol: "home" }
            DashboardNavItem { theme: root; page: root.wallpapersPage; label: Translation.tr("Wallpapers"); symbol: "wallpaper" }
            Text { elide: Text.ElideRight;
                Layout.leftMargin: 12; Layout.topMargin: 13; Layout.bottomMargin: 5
                text: Translation.tr("Preferences").toUpperCase(); font.letterSpacing: 1.6
                color: root.muted; font.pixelSize: 10; font.bold: true
            }
            Repeater {
                model: root.sections
                delegate: DashboardNavItem { theme: root;
                    required property var modelData
                    page: root.settingsPage
                    label: modelData.label
                    symbol: modelData.icon
                    group: modelData.group ?? modelData.label
                }
            }
            Item { Layout.fillHeight: true }
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Qt.alpha(root.ink,0.1) }
            RowLayout {
                Layout.fillWidth: true; Layout.topMargin: 8; Layout.leftMargin: 4
                spacing: 10
                UserAvatar { implicitWidth: 36; implicitHeight: 36; radius: 18; border.width: 1; border.color: root.accent }
                ColumnLayout {
                    spacing: 1
                    Text { color: root.ink; font.pixelSize: 14; elide: Text.ElideRight; Layout.fillWidth: true; text: Config.options.profile.displayName || SystemInfo.username; font.weight: Font.DemiBold }
                    Text { elide: Text.ElideRight; Layout.fillWidth: true; text: "Hyprland"; color: root.muted; font.pixelSize: 12 }
                }
                TapHandler { onTapped: root.navigate(root.homePage) }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
            }
        }
    }
    ColumnLayout {
        anchors { left: sidebar.right; leftMargin: 22; right: parent.right; rightMargin: 24; top: parent.top; topMargin: 19; bottom: parent.bottom; bottomMargin: 20 }
        spacing: 17
        RowLayout {
            Layout.fillWidth: true
            spacing: 9
            Text { color: root.ink;  elide: Text.ElideRight;
                Layout.fillWidth: true; text: root.heading
                font.pixelSize: 25; font.weight: Font.DemiBold
            }
            Rectangle {
                Layout.preferredWidth: Math.min(368,root.width*0.31)
                implicitHeight: 42; radius: 15
                color: Qt.alpha(root.ink,0.065)
                border.color: Qt.alpha(root.accent,search.activeFocus ? 0.85 : 0.15)
                MouseArea { anchors.fill: parent; onClicked: root.focusSearch() }
                MaterialSymbol { x: 13; anchors.verticalCenter: parent.verticalCenter; text: "search"; color: root.muted; iconSize: 20 }
                TextInput {
                    id: search
                    x: 42; width: parent.width-88
                    anchors.verticalCenter: parent.verticalCenter
                    font.pixelSize: 14; color: root.ink; clip: true
                    selectionColor: root.accent; selectedTextColor: root.onAccent
                    onTextEdited: if (root.currentPage === root.homePage && text) GlobalStates.dashboardPage = root.settingsPage
                    onAccepted: root.forceActiveFocus()
                    Text { font.pixelSize: 14; elide: Text.ElideRight;
                        visible: !search.text
                        text: root.currentPage === root.wallpapersPage ? Translation.tr("Search wallpapers") : Translation.tr("Search settings")
                        color: root.muted
                    }
                }
                Text { elide: Text.ElideRight;
                    anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
                    text: search.text ? "Clear" : "Ctrl F"; font.pixelSize: 11; color: root.muted
                    TapHandler { onTapped: { search.clear(); root.focusSearch() } }
                }
            }
            DashboardHeaderAction {
                theme: root

                symbol: "notifications"
                onClicked: GlobalStates.openIsland("notifications")
                Rectangle { visible: Notifications.unread > 0; x: 26; y: 6; width: 8; height: 8; radius: 4; color: root.accent }
            }
        }
        Loader {
            id: homeLoader
            Layout.fillWidth: true; Layout.fillHeight: true
            active: root.currentPage === root.homePage; visible: active
            sourceComponent: DashboardHomePage { pager: root; staggerMs: root.staggerMs }
        }
        Loader {
            id: wallpapersLoader
            Layout.fillWidth: true; Layout.fillHeight: true
            active: root.currentPage === root.wallpapersPage; visible: active
            sourceComponent: DashboardWallpapersPage { pager: root; staggerMs: root.staggerMs }
        }
        Loader {
            id: settingsLoader
            Layout.fillWidth: true; Layout.fillHeight: true
            active: root.currentPage === root.settingsPage; visible: active
            sourceComponent: DashboardSettingsPage { pager: root; staggerMs: root.staggerMs }
        }
    }
}
