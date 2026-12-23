import QtQuick
import qs.modules.common

Rectangle {
    id: root
    required property var widget
    property bool blurred: Config.options.background.widgets.blurWidgets
    property bool shadowed: Config.options.background.widgets.shadow
    property color tint: Appearance.colors.colLayer1
    property real tintOpacity: 0.55
    property bool glass: true
    readonly property real strength: widget?.glassLevel ?? 0.2
    Rectangle {
        z: 4
        anchors.fill: parent
        radius: root.radius
        opacity: root.strength
        border.color: "#46ffffff"
        gradient: Gradient {
            GradientStop { position: 0; color: "#3cffffff" }
            GradientStop { position: 0.52; color: "transparent" }
        }
    }

    readonly property var paletteTints: widget?.wallPalette ?? null
    readonly property color cardAccent: paletteTints?.primary ?? auroraAccent
    readonly property bool aurora: widget?.auroraStyle ?? false
    property color auroraAccent: "#76c9ff"
    radius: aurora ? 24 : (Appearance.rounding?.verylarge ?? 30)
    color: Qt.alpha(Appearance.colors.colPrimaryContainer, 1 - strength)

    StyledRectangularShadow {
        target: root
        z: -2
        visible: root.shadowed
    }

    FrostedGlass {
        anchors.fill: parent
        blurSource: root.widget.wallpaperItem
        cardRadius: root.radius
        tint: Appearance.colors.colPrimaryContainer
        trackX: root.widget.x + root.x
        trackY: root.widget.y + root.y
        opacity: Math.min(1, root.strength * 5)
        visible: root.strength > 0 && root.glass && Config.options.background.widgets.glass.enable
    }

    FastBlurred {
        anchors.fill: parent
        anchors.margins: root.blurred ? -1 : 0
        blurSource: root.widget.wallpaperItem
        cardRadius: root.radius + (root.blurred ? 1 : 0)
        tint: root.aurora ? Appearance.colors.colLayer0 : root.tint
        tintOpacity: (root.aurora ? 0.69 : root.tintOpacity) * (1 - root.strength) / 0.8
        trackX: root.widget.x + root.x
        trackY: root.widget.y + root.y
        visible: root.strength > 0 && root.blurred && !(root.glass && Config.options.background.widgets.glass.enable)
    }

    Rectangle {
        anchors.fill: parent
        visible: root.aurora || root.paletteTints !== null
        radius: root.radius
        border.color: Qt.alpha(Appearance.colors.colOnLayer0, 0.22)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(root.cardAccent, 0.29) }
            GradientStop { position: 0.56; color: Qt.alpha(root.cardAccent, 0.06) }
            GradientStop { position: 1; color: root.paletteTints ? Qt.alpha(root.paletteTints.secondary, 0.15) : "#26a28aff" }
        }
    }
}
