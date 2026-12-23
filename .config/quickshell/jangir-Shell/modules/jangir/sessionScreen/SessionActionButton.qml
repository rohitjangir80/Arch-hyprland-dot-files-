import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

RippleButton {
    id: button

    property string buttonIcon
    property color accent: "#b5c2ff"
    property string caption: buttonText
    readonly property bool selected: focus || down
    Accessible.name: buttonText
    buttonRadius: 19
    border: true
    colBorder: selected ? accent : hovered ? Qt.alpha(accent, .65) : "#16ffffff"
    colBackground: selected ? accent : "#242638"
    colBackgroundHover: selected ? accent : Qt.tint("#242638", Qt.alpha(accent, .13))
    colRipple: Qt.alpha(accent, .4)
    Layout.preferredWidth: 137
    Layout.preferredHeight: 104
    scale: down ? .96 : 1
    Behavior on scale { NumberAnimation { duration: 110 } }

    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            button.clicked()
            event.accepted = true;
        }
    }

    contentItem: Item {
        Column {
            anchors.centerIn: parent
            spacing: 7
            MaterialSymbol {
                anchors.horizontalCenter: parent.horizontalCenter
                iconSize: 34
                text: button.buttonIcon
                color: button.selected ? "#191b30" : button.accent
            }
            StyledText {
                width: 129
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: 15
                font.weight: Font.Medium
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 10
                elide: Text.ElideRight
                color: button.selected ? "#191b30" : "#f0efff"
                text: button.caption
            }
        }
    }
    StyledToolTip {
        visible: button.hovered && button.caption !== button.buttonText
        text: button.buttonText
    }
}
