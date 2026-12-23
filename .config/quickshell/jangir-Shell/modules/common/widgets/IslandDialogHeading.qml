import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.island as Island

RowLayout {
    id: heading
    required property string icon
    required property string text
    required property color accent
    Layout.fillWidth: true
    spacing: 12
    Rectangle {
        implicitWidth: 38
        implicitHeight: 38
        radius: Math.min(19, Island.Theme.panelSkin?.badge ?? 14)
        color: heading.accent
        MaterialSymbol {
            anchors.centerIn: parent
            iconSize: 22
            fill: 1
            color: Island.Theme.panelInk
            text: heading.icon
        }
    }
    StyledText {
        Layout.fillWidth: true
        font.pixelSize: 20
        font.weight: Font.DemiBold
        color: Appearance.colors.colOnSurface
        text: heading.text
        elide: Text.ElideRight
    }
}
