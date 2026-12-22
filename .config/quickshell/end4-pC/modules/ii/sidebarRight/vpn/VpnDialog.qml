import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import qs.modules.island as Island
import QtQuick.Layouts
import Quickshell

WindowDialog {
    id: root
    cardAccent: Island.Theme.controlAccent(2)
    cardRadius: Math.min(30, (Island.Theme.panelSkin?.radius ?? 18) + 6)
    backgroundWidth: Math.min(416, Math.max(1, width - 16))
    backgroundHeight: Vpn.profiles.length === 0 ? 330 : 480

    IslandDialogHeading {
        icon: "vpn_key"
        accent: root.cardAccent
        text: Translation.tr("VPN")
    }
    WindowDialogSeparator {
        color: Qt.alpha(root.cardAccent, 0.20)
        visible: !Vpn.busy
    }
    StyledIndeterminateProgressBar {
        visible: Vpn.busy
        Layout.fillWidth: true
        Layout.topMargin: -8
        Layout.bottomMargin: -8
        Layout.leftMargin: 12 - Appearance.rounding.large
        Layout.rightMargin: 12 - Appearance.rounding.large
    }

    ColumnLayout {
        visible: Vpn.profiles.length === 0
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 8

        Item { Layout.fillHeight: true }

        MaterialSymbol {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: "vpn_key_off"
            iconSize: 48
            color: Appearance.colors.colSubtext
        }
        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: Translation.tr("No VPN profiles yet")
            color: Appearance.colors.colOnSurfaceVariant
        }
        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: Translation.tr("Import a WireGuard or OpenVPN file")
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
        }

        Item { Layout.fillHeight: true }
    }

    ListView {
        id: profilesView
        visible: Vpn.profiles.length > 0
        Layout.fillHeight: true
        Layout.fillWidth: true
        Layout.topMargin: -6
        Layout.bottomMargin: -6
        Layout.leftMargin: 12 - Appearance.rounding.large
        Layout.rightMargin: 12 - Appearance.rounding.large

        clip: true
        spacing: 6

        model: ScriptModel {
            values: Vpn.profiles
        }

        TouchpadScrollArea { flickable: profilesView }

        delegate: VpnProfileItem {
            required property var modelData
            profile: modelData
            width: ListView.view.width
        }
    }

    WindowDialogSeparator {
        color: Qt.alpha(root.cardAccent, 0.20)
    }
    WindowDialogButtonRow {
        DialogButton {
            buttonText: Translation.tr("Import")
            onClicked: Vpn.pickAndImport()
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
