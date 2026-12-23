import QtQuick
import QtQuick.Layouts
import qs.modules.common.widgets as Widgets
import "."

Rectangle {
    id: button
    required property string label
    required property string icon
    property bool selected: false
    signal clicked()
    Layout.fillWidth: true
    implicitHeight: 34
    radius: Theme.panelSkin ? Math.min(17, Theme.panelSkin.radius) : Theme.style === "glacier" ? 10 : 17
    color: selected ? Theme.panelAccent : Theme.alpha(Theme.panelAccent, hover.hovered ? 0.19 : 0.065)
    Behavior on color { ColorAnimation { duration: 100 } }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: button.clicked() }
    Row {
        anchors.centerIn: parent
        spacing: button.label ? 6 : 0
        Widgets.MaterialSymbol {
            text: button.icon
            iconSize: 17
            color: caption.color
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            id: caption
            anchors.verticalCenter: parent.verticalCenter
            text: button.label
            color: button.selected ? (Theme.panelSkin || Theme.finish ? "#12202a" : Theme.on_primary) : Theme.foreground
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
    }
}
