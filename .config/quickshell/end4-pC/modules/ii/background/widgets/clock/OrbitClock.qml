pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
    id: face
    required property date now
    required property bool twelveHour
    required property bool showDate
    required property bool showDial
    property bool frosted: false
    property bool aurora: false
    property color auroraEnd: "#d34b4079"
    required property color surface
    required property color ink
    required property color accent
    required property color satellite

    implicitWidth: digits.width + (showDial ? 144 : 56)
    implicitHeight: 128
    radius: aurora ? 26 : 44
    border.width: 1
    border.color: Qt.alpha(ink, 0.15)
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: Qt.alpha(Qt.tint(face.surface, Qt.alpha(face.accent, 0.16)), face.frosted ? 0.72 : 1) }
        GradientStop { position: 1; color: face.aurora ? face.auroraEnd : Qt.alpha(face.surface, face.frosted ? 0.64 : 1) }
    }

    Item {
        id: dial
        visible: face.showDial
        anchors.verticalCenter: parent.verticalCenter
        x: 16
        width: 96
        height: width

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: Qt.alpha(face.surface, 0.52)
            border.color: Qt.alpha(face.accent, 0.32)
        }
        Repeater {
            model: face.aurora ? 60 : 12
            delegate: Item {
                required property int index
                anchors.fill: parent
                rotation: index * (face.aurora ? 6 : 30)
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 8
                    width: face.aurora ? 1.5 : 3
                    height: face.aurora ? (index % 5 ? 3 : 8) : index % 3 === 0 ? 7 : 3
                    radius: 2
                    color: face.ink
                    opacity: face.aurora ? (index % 5 ? 0.35 : 1) : index % 3 === 0 ? 0.85 : 0.38
                }
            }
        }
        component Hand: Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.verticalCenter
            transformOrigin: Item.Bottom
            radius: width / 2
        }
        Hand {
            width: 7
            height: 23
            color: face.ink
            rotation: face.now.getHours() * 30 + face.now.getMinutes() / 2
        }
        Hand {
            width: 4
            height: 31
            color: face.accent
            rotation: face.now.getMinutes() * 6
        }
        Rectangle {
            anchors.centerIn: parent
            width: 9
            height: width
            radius: width / 2
            color: face.satellite
        }
        Item {
            anchors.fill: parent
            rotation: face.now.getMinutes() * 6
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: -4
                width: 9
                height: width
                radius: width / 2
                color: face.satellite
            }
        }
    }

    Item {
        id: digits
        x: face.showDial ? 124 : 28
        width: face.twelveHour ? 202 : 166
        height: parent.height
        Text {
            id: timeLabel
            width: 161
            height: 76
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: face.showDate ? -12 : 0
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.family: "Outfit"
            font.pixelSize: 64
            font.weight: face.aurora ? Font.Light : Font.Medium
            font.features: ({ "tnum": 1 })
            fontSizeMode: Text.Fit
            color: face.ink
            text: Qt.locale().toString(face.now, face.twelveHour ? "hh:mm AP" : "hh:mm").split(" ")[0]
        }
        Text {
            visible: face.twelveHour
            anchors.left: timeLabel.right
            anchors.verticalCenter: timeLabel.verticalCenter
            anchors.verticalCenterOffset: 11
            font.family: "Outfit"
            font.pixelSize: 16
            font.bold: true
            color: face.satellite
            text: Qt.locale().toString(face.now, "AP")
        }
        Text {
            visible: face.showDate
            y: 82
            width: parent.width
            height: 24
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.family: "Outfit"
            font.pixelSize: 14
            font.letterSpacing: 2
            font.weight: Font.DemiBold
            fontSizeMode: Text.Fit
            color: face.accent
            text: Qt.locale().toString(face.now, "ddd  ·  dd MMM").toUpperCase()
        }
    }
}
