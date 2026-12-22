import QtQuick
import QtQuick.Layouts
import qs
import qs.modules.common.widgets

Rectangle {
    required property var theme
    id: nav
    required property string label
    required property string symbol
    required property int page
    property string group: ""
    readonly property bool chosen: page === theme.currentPage && (page !== theme.settingsPage || group === GlobalStates.dashboardGroup)
    Layout.fillWidth: true
    implicitHeight: Math.min(46, Math.max(37, theme.height/16))
    radius: 14
    color: chosen ? theme.accent : hover.hovered ? Qt.alpha(theme.ink,0.08) : "transparent"
    Behavior on color { ColorAnimation { duration: 145 } }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: theme.navigate(nav.page, nav.group) }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 13; anchors.rightMargin: 10
        spacing: 11
        MaterialSymbol {
            text: nav.symbol; iconSize: 21; fill: nav.chosen ? 1 : 0
            color: nav.chosen ? theme.onAccent : theme.muted
        }
        Text {
            font.pixelSize: 14; elide: Text.ElideRight
            Layout.fillWidth: true
            text: nav.label
            font.weight: nav.chosen ? Font.DemiBold : Font.Medium
            color: nav.chosen ? theme.onAccent : theme.ink
        }
    }
}
