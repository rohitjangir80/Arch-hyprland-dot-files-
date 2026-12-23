import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    required property real value
    required property string icon
    required property string name
    property bool rotateIcon: false
    property bool scaleIcon: false
    property bool muted: false
    // Keep the surface above Hyprland's 0.79 Quickshell blur threshold.
    property real surfaceOpacity: 0.82
    property real from: 0
    property real to: 1
    property color accent: Appearance.colors.colPrimary
    property color onAccent: Appearance.colors.colOnPrimary
    readonly property real level: muted ? 0 : Math.max(0, Math.min(1, (value - from) / Math.max(0.001, to - from)))
    readonly property color tone: muted ? Appearance.colors.colError : accent

    implicitWidth: 312 + 2 * Appearance.sizes.elevationMargin
    implicitHeight: 76 + 2 * Appearance.sizes.elevationMargin

    StyledRectangularShadow { target: card }

    Rectangle {
        id: card
        anchors.fill: parent
        anchors.margins: Appearance.sizes.elevationMargin
        radius: 26
        border.width: 1
        border.color: Qt.alpha(root.tone, 0.32)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(Qt.tint(Appearance.m3colors.m3surface, Qt.alpha(root.tone, 0.16)), root.surfaceOpacity) }
            GradientStop { position: 1; color: Qt.alpha(Appearance.m3colors.m3surfaceContainer, root.surfaceOpacity) }
        }
        Component.onCompleted: entrance.start()
        NumberAnimation {
            id: entrance
            target: card
            property: "scale"
            from: 0.93
            to: 1
            duration: 185
            easing.type: Easing.OutCubic
        }

        Rectangle {
            id: badge
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            width: 48
            height: width
            radius: 18
            color: root.tone
            MaterialSymbol {
                anchors.centerIn: parent
                text: root.icon
                color: root.muted ? Appearance.colors.colOnError : root.onAccent
                iconSize: 26
                fill: 1
                rotation: root.rotateIcon ? root.level * 120 : 0
                scale: root.scaleIcon ? 0.8 + root.level * 0.3 : 1
                Behavior on rotation { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            }
        }

        Column {
            anchors.left: badge.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            RowLayout {
                width: parent.width
                StyledText {
                    Layout.fillWidth: true
                    text: root.name
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    color: Appearance.colors.colOnSurface
                    elide: Text.ElideRight
                }
                StyledText {
                    text: Math.round(root.value * 100) + "%"
                    font.pixelSize: 19
                    font.weight: Font.DemiBold
                    font.features: ({ "tnum": 1 })
                    color: root.tone
                }
            }
            Rectangle {
                width: parent.width
                height: 8
                radius: 4
                color: Qt.alpha(root.tone, 0.18)
                Rectangle {
                    height: parent.height
                    radius: 4
                    width: parent.width * root.level
                    color: root.tone
                    Behavior on width { NumberAnimation { duration: 105; easing.type: Easing.OutCubic } }
                }
            }
        }
    }
}
