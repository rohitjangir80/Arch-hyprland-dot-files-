pragma ComponentBehavior: Bound
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import qs.modules.island as Island
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

WindowDialog {
    id: root
    cardAccent: Island.Theme.controlAccent(1)
    cardRadius: Math.min(30, (Island.Theme.panelSkin?.radius ?? 18) + 6)
    backgroundWidth: Math.min(416, Math.max(1, width - 16))
    property bool isSink: true
    backgroundHeight: 600

    IslandDialogHeading {
        icon: root.isSink ? "volume_up" : "mic"
        accent: root.cardAccent
        text: root.isSink ? Translation.tr("Audio output") : Translation.tr("Audio input")
    }

    WindowDialogSeparator {
        color: Qt.alpha(root.cardAccent, 0.20)
        Layout.topMargin: -22
        Layout.leftMargin: 0
        Layout.rightMargin: 0
    }

    VolumeDialogContent {
        isSink: root.isSink
    }

    WindowDialogButtonRow {
        DialogButton {
            buttonText: Translation.tr("Details")
            onClicked: {
                Quickshell.execDetached(["bash", "-c", `${Config.options.apps.volumeMixer}`]);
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
