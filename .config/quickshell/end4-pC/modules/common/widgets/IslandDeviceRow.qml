import QtQuick
import qs.modules.common
import qs.modules.island as Island

DialogListItem {
    id: row
    property int tone: 0
    readonly property color accent: Island.Theme.controlAccent(tone)
    readonly property color statusInk: Appearance.m3colors.darkmode ? accent : Qt.darker(accent, 2.1)
    horizontalPadding: 14
    verticalPadding: 12
    buttonRadius: Math.min(22, Island.Theme.panelSkin?.radius ?? 16)
    colBackground: active ? Qt.alpha(accent, 0.18) : Qt.alpha(Appearance.colors.colOnSurface, 0.055)
    colBackgroundHover: Qt.alpha(accent, active ? 0.26 : 0.14)
    colRipple: Qt.alpha(accent, 0.32)
    border: active
    colBorder: active ? Qt.alpha(accent, 0.48) : "transparent"
}
