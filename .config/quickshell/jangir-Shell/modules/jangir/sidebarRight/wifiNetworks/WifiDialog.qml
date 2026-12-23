import qs
import qs.services
import qs.services.network
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import qs.modules.island as Island
import QtQuick.Layouts
import Quickshell

WindowDialog {
    id: root
    cardAccent: Island.Theme.controlAccent(0)
    cardRadius: Math.min(30, (Island.Theme.panelSkin?.radius ?? 18) + 6)
    backgroundWidth: Math.min(416, Math.max(1, width - 16))
    backgroundHeight: 600

    IslandDialogHeading {
        icon: "wifi"
        accent: root.cardAccent
        text: Translation.tr("Connect to Wi-Fi")
    }
    WindowDialogSeparator {
        color: Qt.alpha(root.cardAccent, 0.20)
        visible: !Network.wifiScanning
    }
    StyledIndeterminateProgressBar {
        visible: Network.wifiScanning
        Layout.fillWidth: true
        Layout.topMargin: -8
        Layout.bottomMargin: -8
        Layout.leftMargin: 12 - Appearance.rounding.large
        Layout.rightMargin: 12 - Appearance.rounding.large
    }
    ListView {
        id: networksView
        Layout.fillHeight: true
        Layout.fillWidth: true
        Layout.topMargin: -6
        Layout.bottomMargin: -6
        Layout.leftMargin: 12 - Appearance.rounding.large
        Layout.rightMargin: 12 - Appearance.rounding.large

        clip: true
        spacing: 6

        StyledText {
            anchors.centerIn: parent
            visible: networksView.count === 0
            text: Network.wifiScanning ? Translation.tr("Searching for networks…") : Translation.tr("No networks found")
            color: Appearance.colors.colSubtext
        }
        model: ScriptModel {
            values: Network.friendlyWifiNetworks
        }

        TouchpadScrollArea { flickable: networksView }

        delegate: WifiNetworkItem {
            required property WifiAccessPoint modelData
            wifiNetwork: modelData
            width: ListView.view.width
        }
    }
    WindowDialogSeparator {
        color: Qt.alpha(root.cardAccent, 0.20)
    }
    WindowDialogButtonRow {
        DialogButton {
            buttonText: Translation.tr("Details")
            onClicked: {
                Quickshell.execDetached(["bash", "-c", `${Network.ethernet ? Config.options.apps.networkEthernet : Config.options.apps.network}`]);
                GlobalStates.sidebarRightOpen = false;
            }
        }

        Item {
            Layout.fillWidth: true
        }

        DialogButton {
            colBackground: root.cardAccent
            colBackgroundHover: Qt.lighter(root.cardAccent, 1.08)
            colRipple: Qt.darker(root.cardAccent, 1.12)
            colText: Island.Theme.panelInk
            buttonRadius: Math.min(18, Island.Theme.panelSkin?.radius ?? 18)
            buttonText: Translation.tr("Done")
            onClicked: root.dismiss()
        }
    }
}