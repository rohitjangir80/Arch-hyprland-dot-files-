import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.widgets.widgetCanvas
import qs.modules.jangir.background.widgets

AbstractBackgroundWidget {
    id: root
    configEntryName: "gpu"
    implicitWidth: 276
    implicitHeight: 120
    property string intel: "-"
    property string nvidia: "-"
    readonly property color ink: Appearance.colors.colOnPrimaryContainer

    Process {
        running: root.visible
        command: ["python3", Quickshell.shellPath("scripts/gpu-usage.py")]
        stdout: SplitParser {
            onRead: data => {
                const values = data.trim().split(" ")
                root.intel = values[0]
                root.nvidia = values[1] ?? "-"
            }
        }
        onExited: {
            root.intel = "-"
            root.nvidia = "-"
        }
    }

    WidgetCard {
        anchors.fill: parent
        widget: root
        auroraAccent: (root.wallPalette?.secondary ?? "#a793ff")
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 17
            spacing: 6
            RowLayout {
                spacing: 8
                MaterialSymbol {
                    text: "developer_board"
                    iconSize: 21
                    color: root.ink
                }
                StyledText {
                    text: Translation.tr("GPU Usage")
                    font.pixelSize: 16
                    font.weight: Font.Bold
                    color: root.ink
                }
            }
            LoadRow { label: "Intel"; reading: root.intel; accent: (root.wallPalette?.secondary ?? "#a89aff") }
            LoadRow { label: "NVIDIA"; reading: root.nvidia; accent: (root.wallPalette?.primary ?? "#72dfbe") }
        }
    }

    component LoadRow: RowLayout {
        required property string label
        required property string reading
        required property color accent
        id: row
        spacing: 10
        StyledText {
            Layout.preferredWidth: 54
            text: row.label
            color: root.ink
            font.pixelSize: 13
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 6
            radius: 3
            color: Qt.alpha(root.ink, 0.16)
            Rectangle {
                width: parent.width * (Number(row.reading) || 0) / 100
                height: parent.height
                radius: 3
                color: row.accent
                Behavior on width { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
            }
        }
        StyledText {
            Layout.preferredWidth: 54
            horizontalAlignment: Text.AlignRight
            text: row.reading === "sleep" ? Translation.tr("Asleep") : row.reading === "-" ? "—" : row.reading + "%"
            color: root.ink
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
    }
}
