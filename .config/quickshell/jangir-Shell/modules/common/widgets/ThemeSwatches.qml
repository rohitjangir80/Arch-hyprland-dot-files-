import QtQuick
import qs.modules.common

Row {
    spacing: -3
    Repeater {
        model: [Appearance.colors.colPrimary, Appearance.colors.colSecondary,
                Appearance.colors.colTertiary, Appearance.colors.colPrimaryContainer]
        delegate: Rectangle {
            required property color modelData
            width: 16
            height: 16
            radius: 8
            color: modelData
            border.width: 1
            border.color: Appearance.m3colors.m3surface
        }
    }
}
