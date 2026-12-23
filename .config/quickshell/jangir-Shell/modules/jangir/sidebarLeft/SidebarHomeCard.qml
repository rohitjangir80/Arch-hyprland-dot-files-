import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions

SidebarPop {
    id: root

    property string icon: "apps"
    property string title: ""
    property string subtitle: ""
    property var decoShape: MaterialShape.Shape.Cookie9Sided
    property color colContainer: Appearance.colors.colPrimaryContainer
    property color colOnContainer: Appearance.colors.colOnPrimaryContainer
    property color colAccent: Appearance.colors.colPrimary
    property color colOnAccent: Appearance.colors.colOnPrimary
    property bool live: false

    signal clicked()

    implicitHeight: 112

    ClippingRectangle {
        id: card
        anchors.fill: parent
        radius: 20
        color: mouse.containsMouse ? Qt.tint(root.colContainer, "#16ffffff") : root.colContainer
        border.color: Appearance.m3colors.darkmode ? "#32ffffff" : "#19000000"
        Behavior on color { ColorAnimation { duration: 140 } }

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.margins: 14
            width: 44
            height: width
            radius: 12
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.lighter(root.colAccent, 1.22) }
                GradientStop { position: 1; color: root.colAccent }
            }
            scale: mouse.containsMouse ? 1.06 : 1
            Behavior on scale { NumberAnimation { duration: 140 } }
            MaterialSymbol {
                anchors.centerIn: parent
                text: root.icon
                iconSize: 26
                color: "white"
                fill: 1
            }
        }

        Rectangle {
            visible: root.live
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 14
            width: 10
            height: 10
            radius: 5
            color: root.colAccent
        }

        ColumnLayout {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                margins: 14
            }
            spacing: 1

            StyledText {
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: Appearance.font.pixelSize.large
                font.weight: Font.DemiBold
                color: root.colOnContainer
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                text: root.subtitle
                font.pixelSize: Appearance.font.pixelSize.small
                color: root.colOnContainer
                opacity: 0.82
                elide: Text.ElideRight
                maximumLineCount: 2
                wrapMode: Text.Wrap
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
