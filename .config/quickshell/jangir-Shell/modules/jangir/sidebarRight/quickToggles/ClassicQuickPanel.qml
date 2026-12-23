import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import qs.modules.island as Island
import QtQuick.Layouts
import Quickshell.Bluetooth

import qs.modules.jangir.sidebarRight.quickToggles.classicStyle

AbstractQuickPanel {
    id: root
    Layout.alignment: Qt.AlignHCenter
    implicitWidth: buttonGroup.implicitWidth
    implicitHeight: buttonGroup.implicitHeight
    color: "transparent"

    ButtonGroup {
        id: buttonGroup
        spacing: 5
        padding: 5
        color: Island.Theme.panelSkin ? Island.Theme.tile : Config.options.background.widgets.glass.enable ? "transparent" : Appearance.colors.colLayer1

        NetworkToggle {
            altAction: () => {
                root.openWifiDialog();
            }
        }
        BluetoothToggle {
            altAction: () => {
                root.openBluetoothDialog();
            }
        }
        NightLight {}
        LiveWallpaperToggle {}
        GameMode {}
        IdleInhibitor {}
        EasyEffectsToggle {}
        CloudflareWarp {}
    }
}
