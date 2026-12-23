import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets
import qs.services

RowLayout {
    spacing: 8
    Layout.fillWidth: true
    Layout.leftMargin: 8
    Layout.rightMargin: 8
    MaterialSymbol {
        text: "water_drop"
        iconSize: 18
        color: Appearance.colors.colPrimary
    }
    StyledText {
        text: Translation.tr("Glass intensity")
        font.pixelSize: 13
        color: Appearance.colors.colOnLayer1
    }
    StyledSlider {
        id: level
        Layout.fillWidth: true
        Layout.minimumWidth: 54
        Layout.preferredWidth: 80
        configuration: StyledSlider.Configuration.XS
        from: 0
        to: 100
        stepSize: 1
        stopIndicatorValues: [20]
        value: Config.options.background.widgets.glassIntensity
        onMoved: Config.options.background.widgets.glassIntensity = Math.round(level.value)
    }
    StyledText {
        Layout.preferredWidth: 38
        horizontalAlignment: Text.AlignRight
        font.pixelSize: 12
        color: Appearance.colors.colPrimary
        text: Math.round(level.value) + "%"
    }
}
