import QtQuick

Rectangle {
    property bool failed: false
    property bool typing: false
    radius: height / 2
    border.width: 1
    border.color: failed ? "#ff908b" : typing ? "#ffcfac" : "#abafa0cc"
    Behavior on border.color { ColorAnimation { duration: 180 } }
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "#ee39304f" }
        GradientStop { position: 0.65; color: "#f0242037" }
        GradientStop { position: 1; color: "#ef4b3442" }
    }
}
