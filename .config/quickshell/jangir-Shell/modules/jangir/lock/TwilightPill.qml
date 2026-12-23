import QtQuick

Rectangle {
    property bool failed: false
    property bool typing: false
    radius: height / 2
    border.color: failed ? "#ff908b" : typing ? "#cbdcff" : "#425987"
    Behavior on border.color { ColorAnimation { duration: 180 } }
    gradient: Gradient {
        GradientStop { position: 0; color: "#887786a6" }
        GradientStop { position: 0.8; color: "#aa24304b" }
        GradientStop { position: 1; color: "#99516284" }
    }
}
