import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import QtQuick
import qs.modules.island as Island
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell
import Quickshell.Wayland

WindowDialog {
    id: root
    cardAccent: Island.Theme.controlAccent(1)
    cardRadius: Math.min(30, (Island.Theme.panelSkin?.radius ?? 18) + 6)
    backgroundWidth: Math.min(416, Math.max(1, width - 16))
    backgroundHeight: 600

    IslandDialogHeading {
        icon: "bluetooth"
        accent: root.cardAccent
        text: Translation.tr("Bluetooth devices")
    }
    WindowDialogSeparator {
        color: Qt.alpha(root.cardAccent, 0.20)
        visible: !(Bluetooth.defaultAdapter?.discovering ?? false)
    }
    StyledIndeterminateProgressBar {
        visible: Bluetooth.defaultAdapter?.discovering ?? false
        Layout.fillWidth: true
        Layout.topMargin: -8
        Layout.bottomMargin: -8
        Layout.leftMargin: 12 - Appearance.rounding.large
        Layout.rightMargin: 12 - Appearance.rounding.large
    }
    StyledListView {
        id: devicesView
        Layout.fillHeight: true
        Layout.fillWidth: true
        Layout.topMargin: -6
        Layout.bottomMargin: -6
        Layout.leftMargin: 12 - Appearance.rounding.large
        Layout.rightMargin: 12 - Appearance.rounding.large

        clip: true
        spacing: 6
        animateAppearance: false

        StyledText {
            anchors.centerIn: parent
            visible: devicesView.count === 0
            text: Bluetooth.defaultAdapter?.discovering ? Translation.tr("Searching for devices…") : Translation.tr("No devices found")
            color: Appearance.colors.colSubtext
        }
        model: ScriptModel {
            values: BluetoothStatus.friendlyDeviceList
        }
        delegate: BluetoothDeviceItem {
            required property BluetoothDevice modelData
            device: modelData
            anchors {
                left: parent?.left
                right: parent?.right
            }
        }
    }
    WindowDialogSeparator {
        color: Qt.alpha(root.cardAccent, 0.20)
    }
    WindowDialogButtonRow {
        DialogButton {
            buttonText: Translation.tr("Details")
            onClicked: {
                Quickshell.execDetached(["bash", "-c", `${Config.options.apps.bluetooth}`]);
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
