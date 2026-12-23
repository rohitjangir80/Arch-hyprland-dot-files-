import QtQuick
import qs.modules.common.widgets
import QtQuick.Layouts

Rectangle {
    required property var theme
    id: btn
    property string symbol
    signal clicked()
    implicitWidth: 40; implicitHeight: 40; radius: 14
    color: hover.hovered ? Qt.alpha(theme.accent,0.22) : Qt.alpha(theme.ink,0.06)
    MaterialSymbol { anchors.centerIn: parent; text: btn.symbol; iconSize: 21; color: theme.ink }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: btn.clicked() }
}
