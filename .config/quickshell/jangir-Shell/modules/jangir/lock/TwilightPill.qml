import QtQuick

Rectangle {
    id: pill
    required property color accent
    required property color base
    property bool failed: false
    property bool typing: false
    radius: height / 2
    border.color: failed ? "#ff908b" : typing ? accent : Qt.alpha(accent, 0.55)
    Behavior on border.color { ColorAnimation { duration: 180 } }
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.alpha(pill.base, 0.68) }
        GradientStop { position: 0.8; color: Qt.alpha(pill.base, 0.88) }
        GradientStop { position: 1; color: Qt.alpha(pill.base, 0.76) }
    }
}
