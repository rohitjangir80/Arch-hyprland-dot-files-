import QtQuick

Rectangle {
    id: caption
    required property string filename
    required property bool revealed
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    height: Math.min(72, parent.height * 0.6)
    opacity: revealed ? 1 : 0
    visible: opacity > 0
    gradient: Gradient {
        GradientStop { position: 0; color: "transparent" }
        GradientStop { position: 1; color: "#cf000000" }
    }
    Behavior on opacity { NumberAnimation { duration: 150 } }
    StyledText {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 14
        anchors.bottomMargin: 10
        color: "white"
        font.pixelSize: 14
        font.weight: Font.Medium
        elide: Text.ElideMiddle
        text: caption.filename
    }
}
